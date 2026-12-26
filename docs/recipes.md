# Writing recipes

A recipe describes how a package is made. It is a directory with small text files. Three tools use it:

| Tool | Task |
| --- | --- |
| `emperor-build` | Builds a package from a recipe |
| `emperor-index` | Writes and signs the list of all packages in a directory |
| `emperor` | Installs the finished packages |

All three are in the package `emperor`. The compiler and other build tools come with `sudo emperor install development`.

## A complete small example

This package has a program and a setting, and it needs no download. The directory is `recipes/greeting`. The name of the directory is the name of the package.

`version`:

```
1.0
```

`release`:

```
1
```

`about`:

```
Prints a greeting
```

`arch`:

```
any
```

`depends`:

```
bash
```

`greeting`, the program itself:

```sh
#!/usr/bin/bash
. /etc/greeting.conf
echo "$text"
```

`build`:

```sh
install -D -m 755 "$recipe/greeting" "$1/usr/bin/greeting"
mkdir -p "$1/etc"
echo 'text="Hello from MarderLinuxServer"' > "$1/etc/greeting.conf"
```

Build and install it:

```sh
export SOURCES=$HOME/build/sources WORK=$HOME/build/work
emperor-build recipes/greeting packages
sudo emperor --unsigned install packages/greeting-1.0-1-any.emperor.tar.zst
greeting
```

## An example with a download

Most packages are built from a source archive. This is the recipe `libmnl`:

| File | Content |
| --- | --- |
| `version` | `1.0.5` |
| `release` | `1` |
| `about` | `Library for netlink` |
| `sources` | `https://www.netfilter.org/pub/libmnl/libmnl-1.0.5.tar.bz2` |
| `checksums` | `274b9b919ef3152bfb3da3a13c950dd60d6e2bcd54230ffeca298d03b40d0525` |
| `depends` | `glibc` |

`build`:

```sh
./configure $options
make
make DESTDIR="$1" install
```

Do not forget `DESTDIR="$1"`. Without it, the files go into the running system.

## The files of a recipe

These four are required and cannot be empty:

| File | Content |
| --- | --- |
| `version` | Version of the software. Letters, digits and `+ . _ ~` are allowed, hyphens are not. |
| `release` | Number of our build of this version. Begin with `1`. |
| `about` | One line that describes the package. Only the first line is used. |
| `build` | Shell script that puts the files into the directory `$1` |

These are optional:

| File | Content |
| --- | --- |
| `sources` | Addresses of the downloads, one per line. Only `https` works. |
| `checksums` | SHA-256 of every source, one per line in the same order |
| `depends` | Packages needed to run it, one name per line. emperor installs them too. |
| `builddepends` | Packages needed only to build it, one name per line. This is information for people. `emperor-build` does not install or check them. |
| `licenses` | Files of the source with a licence text that has another name or is deeper in the source, one path per line. |
| `arch` | `any` if the package works on every processor. Without the file, it is the type of the machine that builds. |
| `essential` | The package cannot be removed. The file can be empty. |
| `nostrip` | Debugging information stays in the programs. The file can be empty. Needed for example for kernels and firmware. |
| `empty` | The package may contain no files at all, only dependencies. The file can be empty. |

A recipe can have more files of its own, for example a patch or a configuration. The build script finds them in `$recipe`.

The name of a package has only small letters, digits and `+ . _ -`, and it begins with a letter or a digit.

Do not write comments into the lists. Every line counts as a name or an address.

## The build script

The script runs with `sh -e`, so it stops at the first command that fails.

It starts in the unpacked **first** source. This works for names with `.tar.` or `.tgz`. The top directory of the archive is left out. All other sources, and first sources of another kind, are only downloaded. Without a source the script starts in an empty directory.

It can use:

| Variable | Content |
| --- | --- |
| `$1` | Directory that becomes the package. A file for `/usr/bin/x` goes to `$1/usr/bin/x`. |
| `$name` | Name of the package |
| `$version` | Content of `version` |
| `$recipe` | Directory of the recipe |
| `$SOURCES` | Directory with all downloads, for example `$SOURCES/tzdata$version.tar.gz`. All recipes share it. |
| `$JOBS` | Number of parallel jobs |
| `$options` | The usual arguments for `configure`. Write it without quotes. |
| `$MAKEFLAGS` | Set to `-j$JOBS`, so `make` uses all jobs by itself |
| `$CFLAGS`, `$CXXFLAGS` | Set to `-O2 -pipe` unless you set them before |
| `$SOURCE_DATE_EPOCH` | A fixed date, so that two builds give the same result |

`$options` is:

```
--prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --libexecdir=/usr/lib --sysconfdir=/etc --localstatedir=/var --disable-static
```

## Rules for the content

- Programs go to `/usr/bin`, libraries to `/usr/lib`, settings to `/etc`.
- Nothing may be in `/bin`, `/sbin`, `/lib`, `/lib64`, `/usr/sbin`, `/usr/lib64`, `/usr/local`, `/var/run` or `/var/lock`. `emperor-build` refuses such packages. Only `filesystem` is an exception.
- Only files, directories and links are possible. File names cannot contain tabs or line breaks.
- All files belong to root. The rights, for example 755, are kept.
- Two packages cannot contain the same file.
- `emperor-build` removes debugging information, `.la` files in `/usr/lib` and the file `/usr/share/info/dir`.
- `emperor-build` copies the licence texts from the top of the first source (`COPYING`, `LICENSE`, `LICENSES/` and similar names) to `/usr/share/licenses/NAME`. The file `licenses` names more of them. A package without a source gets the file `LICENSE` from beside the directory of the recipes. If the recipe creates the directory itself, its content is used.
- Changed settings in `/etc` survive updates by themselves. The recipe has nothing to do for that.

### Users, directories and services

A package has no scripts that run during the installation. It contains small files instead, and emperor starts the right tool. These come from `nginx`:

| File in the package | Content | Effect |
| --- | --- | --- |
| `usr/lib/sysusers.d/nginx.conf` | `u nginx - "Web server" /var/lib/nginx` | Creates the user `nginx` |
| `usr/lib/tmpfiles.d/nginx.conf` | `d /var/lib/nginx 0750 root nginx` | Creates a directory that this group can read |
| `usr/lib/systemd/system/nginx.service` | | Describes the service |
| `usr/lib/systemd/system-preset/80-nginx.preset` | `disable nginx.service` | The service stays off after a new installation of the system |

A package can open a port in the firewall with a file in `etc/nftables.d`. `openssh` does this with `etc/nftables.d/ssh.nft`:

```
add element inet filter open_tcp { 22 }
```

## Several packages from one build

One build can give more than one package. The additional ones are called parts. A part has its own directory next to the main recipe:

| File | Content |
| --- | --- |
| `about` | One line that describes the part |
| `part-of` | Name of the recipe that builds it |
| `paths` | The files it gets, one pattern per line |
| `depends` | What the part needs, optional |

`essential` and `empty` work here too. Version, release and processor type come from the main recipe.

For example, `recipes/gcc-libs` has `part-of` with the content `gcc`, and these `paths`:

```
usr/lib/libgcc_s.so*
usr/lib/libstdc++.so*
usr/lib/libatomic.so*
usr/lib/libgomp.so*
usr/lib/libquadmath.so*
```

- Patterns have no `/` at the beginning. `*` and `?` work as in the shell.
- A directory moves with everything in it.
- A pattern without a match is not an error, but a part without any file is.
- If the main package needs the part, write the part into its `depends`.
- Build the main recipe. `emperor-build recipes/gcc-libs packages` only says that it is built together with `gcc`.

## emperor-build

```sh
emperor-build RECIPE OUTPUT
```

`RECIPE` is the directory of the recipe, `OUTPUT` the directory for the finished packages. A package is called `NAME-VERSION-RELEASE-ARCH.emperor.tar.zst`.

These variables change how it works:

| Variable | Meaning | Default |
| --- | --- | --- |
| `SOURCES` | Directory for downloads | `/var/cache/emperor-build` |
| `WORK` | Directory for building | `/var/tmp/emperor-build` |
| `MIRROR` | Address with copies of the sources, used when a download is missing or has changed | Not set |
| `JOBS` | Number of parallel jobs | Number of processors |
| `KEEP` | Any value keeps the build directory | Not set, it is deleted after success |
| `CFLAGS`, `CXXFLAGS` | Arguments for the compiler | `-O2 -pipe` |

We keep a copy of every source, because some servers delete or repack their archives. The checksum in the recipe still has to match:

```sh
export MIRROR=https://github.com/MarderLinux/packages/releases/download/sources
```

You do not need root rights if you may write to all these directories. Set `SOURCES` for that, as in the first example.

Build only recipes that you trust. The script runs with all your rights and is not locked in.

If a build fails, the directory `WORK/NAME` stays. The source is in `build` and the installed files are in `stage`. The next build of the same recipe deletes it.

On another Linux system, start the tool with bash: `bash emperor/emperor-build ...`.

### The checksum of a new source

Download the file, check that it is the right one, for example with the checksum on the website of the project, and then:

```sh
sha256sum libmnl-1.0.5.tar.bz2
```

Only the long number goes into `checksums`.

### Changing a recipe

- New version of the software: change `version`, `sources` and `checksums`, and set `release` back to `1`.
- Any other change: increase `release` by one.

Without one of these, emperor sees the same version and does not install the new package.

## emperor-index

`emperor update` needs a signed list of all packages. Create a key pair once:

```sh
openssl genpkey -algorithm ed25519 -out marder.key
openssl pkey -in marder.key -pubout -out marder.pem
```

`marder.key` is secret. Whoever has it can give your machines any package. `marder.pem` is public.

Write the index after every change of the packages:

```sh
emperor-index packages rolling x86_64 marder.key
```

The arguments are the directory, the channel (`rolling` or `stable`), the processor type and the secret key. The tool writes the files `index` and `index.sig` into the directory. If there are several versions of a package, only the newest is in the index. Packages for other processors are left out, and those with `any` are included.

### Using your repository

Put the public key on the machine:

```sh
sudo cp marder.pem /etc/emperor/keys/
```

Write the place into `/etc/emperor/emperor.conf`. The directory can be on the same machine or on a web server:

```
channel=rolling
server=file:///srv/packages
```

The channel must be the same as in the index. Then:

```sh
sudo emperor update
sudo emperor install greeting
```

For a web server with several channels, use one directory for each, such as `rolling/x86_64` and `stable/x86_64`, and this setting:

```
server=https://example.org/{channel}/{arch}
```

## Building the whole system

The recipes are in three repositories: this one, [MarderLinuxDesktop](https://github.com/MarderLinux/MarderLinuxDesktop) and [MarderLinuxLight](https://github.com/MarderLinux/MarderLinuxLight). Clone them next to each other and put them together:

```sh
sh MarderLinuxServer/bootstrap/collect.sh marderlinux
```

The new directory `marderlinux` has all recipes and `bootstrap/packages.list` with the order for building them. Without the desktops, this repository is enough.

A new recipe belongs into

- **MarderLinuxServer** if a server or the base system can use it,
- **MarderLinuxDesktop** if it needs a screen or is for sound, pictures or video,
- **MarderLinuxLight** if only the light desktop uses it.

Add its name to `bootstrap/packages.list` of the same repository, after everything it needs. A recipe of the server never needs one of the desktops.
