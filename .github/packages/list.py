"""Prints the recipes that a push has to build, as groups for the jobs.

    list.py BEFORE

BEFORE is the commit before the push. New recipes that need a changed one are
built again too.
"""
import json
import os
import re
import subprocess
import sys

LIMIT = 200


def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True, check=True).stdout


def lines(path):
    if not os.path.isfile(path):
        return []
    with open(path, encoding="utf-8") as file:
        return [line.strip() for line in file if line.strip()]


def main_recipe(name):
    return (lines(f"recipes/{name}/part-of") or [name])[0]


def changed(since):
    names = set()
    for path in git("diff", "--name-only", since, "HEAD", "--", "recipes").splitlines():
        name = path.split("/")[1]
        if os.path.isdir(f"recipes/{name}"):
            names.add(main_recipe(name))
    return names - set(lines(".github/packages/known"))


base = git("merge-base", "origin/main", "HEAD").strip()
new = changed(base)
before = sys.argv[1]
known = subprocess.run(["git", "merge-base", "--is-ancestor", before, "HEAD"], capture_output=True).returncode == 0
build = changed(before) & new if known else set(new)

build |= {main_recipe(n) for n in lines(".github/packages/again")} & new

needs = {}
for name in new:
    parts = [name] + [part for part in os.listdir("recipes") if lines(f"recipes/{part}/part-of") == [name]]
    found = set()
    for part in parts:
        for file in ("depends", "builddepends"):
            found.update(main_recipe(other) for other in lines(f"recipes/{part}/{file}"))
    needs[name] = found
while True:
    more = {name for name in new - build if needs[name] & build}
    if not more:
        break
    build |= more

for name in build:
    if not re.fullmatch(r"[a-z0-9][a-z0-9+._-]*", name):
        sys.exit(f"not a valid name: {name}")

names = sorted(build)
size = max(1, -(-len(names) // LIMIT))
groups = [" ".join(names[i:i + size]) for i in range(0, len(names), size)]
print("groups=" + json.dumps(groups))
print(f"{len(names)} recipes to build: {' '.join(names)}", file=sys.stderr)
