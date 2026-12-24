# emperor

emperor installs finished packages. It consists of three shell scripts in [`emperor/`](../emperor):

| Script | Task |
| --- | --- |
| `emperor` | Installs, upgrades and removes packages |
| `emperor-build` | Builds a package from a recipe |
| `emperor-index` | Writes and signs the index of a repository |

## Using it

```sh
emperor update             # fetch the current package index
emperor upgrade            # upgrade everything
emperor install NAME       # install with all dependencies
emperor remove NAME
emperor autoremove         # remove dependencies nobody needs any more
emperor search TEXT
emperor check              # find changed or missing files
emperor history            # what was changed, and when
emperor channel stable     # follow another channel
```

`emperor --help` lists all commands and options.

emperor follows its channel exactly. If the channel contains an older version than the one installed, for example after a change from rolling to stable, `upgrade` installs the older version.

## Settings

`/etc/emperor/emperor.conf`:

```
channel=rolling
server=https://example.org/{channel}/{arch}
```

`{channel}` and `{arch}` are replaced. Public keys of trusted repositories are in `/etc/emperor/keys` and end with `.pem`.

## What it protects against

- The index is signed with Ed25519 and contains the SHA-256 checksum of every package. Nothing is unpacked before both are verified.
- An index for another channel or processor type, or one older than the known one, is refused.
- All packages are unpacked and checked for conflicts before the first file of the system changes.
- Each file is replaced in one step, so a program is either old or new. An interrupted installation is completed by running the same command again, or by `emperor upgrade`.
- Files and links in `/etc` that were changed on the machine stay as they are.
- Packages contain no scripts of their own. emperor itself updates the library cache, system users, temporary files, kernel modules and systemd when a package touches them. With UEFI, a new version of the boot loader is copied to `/boot` as well. A new kernel is copied to `/boot/marder`, and the previous one stays in the boot menu together with its drivers.

## Building packages

```sh
emperor-build recipes/NAME OUTPUT
emperor-index OUTPUT rolling x86_64 PRIVATE_KEY
```

The `build` script starts in the unpacked first source with `sh -e` and installs into `$1`. It can use `$SOURCES` (all downloads), `$recipe` (directory of the recipe), `$version`, `$JOBS` and `$options` (the usual arguments for `configure`). The programs it starts do not see these names, because many Makefiles use the same ones.

Besides the [normal files](design.md#packages) a recipe can contain:

| File | Meaning |
| --- | --- |
| `essential` | The package cannot be removed |
| `nostrip` | Debugging information stays in the programs |
| `empty` | The package only has dependencies |
| `arch` | Processor type if it differs from the building machine, `any` for all |

One build can produce several packages. A part has its own directory with `about`, `depends`, `part-of` (the recipe that builds it) and `paths` (the files it gets, one pattern per line). `gcc-libs` for example is a part of `gcc`.

The same recipe and the same tools give the same archive.

A new signing key:

```sh
openssl genpkey -algorithm ed25519 -out marder.key
openssl pkey -in marder.key -pubout -out marder.pem
```

## Tests

`tests/emperor.sh` runs as root and works only in a temporary directory.
