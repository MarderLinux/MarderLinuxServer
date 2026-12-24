"""Checks the handbook of the programs: every page has a recipe, is listed once, and all links lead somewhere."""
import re, sys
from pathlib import Path
top = Path(__file__).resolve().parent.parent
pages = top / "docs/programs"
listed = re.findall(r"^\| \[([^\]]+)\]\(([^)]+)\.md\) \|", (pages / "README.md").read_text(encoding="utf-8"), re.M)
errors = [f"{a} leads to {b}" for a, b in listed if a != b]
names = [a for a, _ in listed]
for page in sorted(pages.glob("*.md")):
    text = page.read_text(encoding="utf-8")
    for link in re.findall(r"\]\((?!https?:)([^)#]*)(?:#([^)]*))?\)", text):
        target = (pages / link[0]).resolve() if link[0] else page
        if not target.is_file():
            errors.append(f"{page.name}: no file {link[0]}")
        elif link[1]:
            heads = re.findall(r"^#+ (.*)$", target.read_text(encoding="utf-8"), re.M)
            if link[1] not in [re.sub(r"[^a-z0-9 -]", "", h.lower()).replace(" ", "-") for h in heads]:
                errors.append(f"{page.name}: no heading {link[1]}")
    if page.stem == "README":
        continue
    if not (top / "recipes" / page.stem / "version").is_file():
        errors.append(f"{page.name}: there is no such package")
    if names.count(page.stem) != 1:
        errors.append(f"{page.name}: has to be listed once")
    if f"sudo emperor install {page.stem}\n" not in text:
        errors.append(f"{page.name}: does not say how to install it")
errors += [f"{n}: is listed without a page" for n in names if not (pages / f"{n}.md").is_file()]
print("\n".join(errors + [f"{len(names)} pages, {len(errors)} problems"]))
sys.exit(bool(errors))