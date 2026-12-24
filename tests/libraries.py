"""Finds programs whose libraries do not come with the package or its dependencies: libraries.py ROOT

ROOT is a system in which all packages are installed, such as the one of bootstrap/packages.sh.
"""
import os, struct, sys, collections
if len(sys.argv) != 2: sys.exit('usage: libraries.py ROOT, "" for the running system')
root = sys.argv[1]; db = f"{root}/var/lib/emperor/installed"
def elf(path):
    """Returns (NEEDED, SONAME, RUNPATH) of a 64-bit file"""
    with open(path, "rb") as f:
        head = f.read(64)
        if len(head) < 64 or head[:4] != b"\x7fELF" or head[4] != 2: return None
        phoff = struct.unpack_from("<Q", head, 32)[0]; size, count = struct.unpack_from("<HH", head, 54)
        f.seek(phoff); table = f.read(size * count); loads = []; dyn = None
        for i in range(count):
            kind, _, off, va, _, fs, ms, _ = struct.unpack_from("<IIQQQQQQ", table, i * size)
            if kind == 1: loads.append((va, off, fs))
            if kind == 2: dyn = (off, fs)
        if not dyn: return [], None, ""
        f.seek(dyn[0]); data = f.read(dyn[1]); tags = [struct.unpack_from("<qQ", data, i) for i in range(0, len(data) - 15, 16)]
        end = next((i for i, t in enumerate(tags) if t[0] == 0), len(tags)); tags = tags[:end]
        va = next((v for t, v in tags if t == 5), None); n = next((v for t, v in tags if t == 10), 0)
        if va is None: return [], None, ""
        off = next((o + va - a for a, o, z in loads if a <= va < a + z), None)
        if off is None: return [], None, ""
        f.seek(off); st = f.read(n); s = lambda v: st[v:st.index(b"\0", v)].decode()
        return [s(v) for t, v in tags if t == 1], next((s(v) for t, v in tags if t == 14), None), ":".join(s(v) for t, v in tags if t in (15, 29))
packages = sorted(os.listdir(db)); depends = {}; files = {}
for p in packages:
    info = open(f"{db}/{p}/info", encoding="utf-8").read().splitlines()
    depends[p] = [x for l in info if l.startswith("depends:") for x in l[8:].split()] + [l[7:].strip() for l in info if l.startswith("depend:")]
    files[p] = []
    for l in open(f"{db}/{p}/files", encoding="utf-8"):
        at = l.find("/usr/"); at = at if at >= 0 else l.find("usr/")
        if at >= 0: files[p].append("/" + l[at:].split("\t")[0].rstrip("\n").lstrip("/"))
def closure(p):
    seen = set(); todo = [p]
    while todo:
        x = todo.pop()
        if x in seen: continue
        seen.add(x); todo += depends.get(x, [])
    return seen
owner = collections.defaultdict(set); places = collections.defaultdict(set); needs = {}; paths = {}
for p in packages:
    for f in files[p]:
        full = root + f
        if "/lib" in f and ".so" in f: owner[os.path.basename(f)].add(p); places[os.path.basename(f)].add(os.path.dirname(f))
        if os.path.islink(full) or not os.path.isfile(full): continue
        try: r = elf(full)
        except (OSError, struct.error, ValueError, StopIteration): continue
        if r:
            needs[(p, f)] = r[0]; paths[f] = [os.path.normpath(d.replace("$ORIGIN", os.path.dirname(f)).replace("${ORIGIN}", os.path.dirname(f))) for d in r[2].split(":") if d]
            if r[1]: owner[r[1]].add(p)
print(len(packages), "packages,", len(needs), "programs and libraries, dependencies read:", sum(map(len, depends.values())))
bad = collections.defaultdict(set)
for (p, f), libs in needs.items():
    c = closure(p)
    for l in libs:
        if not owner[l] & c: bad[(p, l, ",".join(sorted(owner[l])) or "NOBODY")].add(f)
# The loader looks in /usr/lib, in the directories of ld.so.conf and in those that the program names itself
standard = {"/usr/lib"}
for conf in [f"{root}/etc/ld.so.conf"] + sorted(os.path.join(f"{root}/etc/ld.so.conf.d", c) for c in (os.listdir(f"{root}/etc/ld.so.conf.d") if os.path.isdir(f"{root}/etc/ld.so.conf.d") else [])):
    if os.path.isfile(conf): standard |= {l.strip() for l in open(conf) if l.startswith("/")}
lost = collections.defaultdict(set)
for (p, f), libs in needs.items():
    for l in libs:
        if places[l] and not places[l] & (standard | set(paths[f])): lost[(p, l, ",".join(sorted(places[l])))].add(f)
for (p, l, d), fs in sorted(lost.items()):
    # A program loads such a library before its plugins, only programs themselves have to find it
    programs = sorted(f for f in fs if ".so" not in os.path.basename(f))
    print(f"{p}: {l} is in {d}, {len(fs)} files do not look there, {len(programs)} of them programs: {(programs or sorted(fs))[0]}")
    if programs: bad[(p, l, "another directory")] |= set(programs)
for (p, l, o), fs in sorted(bad.items()): print(f"{p}: {l} (in {o}) needed by {len(fs)}: {sorted(fs)[0]}")
print(len(bad), "problems")
sys.exit(bool(bad))