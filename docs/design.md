# Design

This document records the decisions behind MothLinuxServer and Moth OS. It describes the goal. The [roadmap](../README.md#roadmap) shows how much of it exists.

## Goals

- Independent: packages are built from the original sources, not taken from another distribution.
- Ready to use: users install finished packages and never have to compile.
- One base for servers and PCs.
- Safe defaults that an experienced user can change.
- Small, readable tools.

## C library: glibc

Steam, many games, the NVIDIA driver and most commercial Linux programs are built for glibc. A desktop without them would be too limited for normal PCs.

## Init: systemd

The large desktops rely on systemd for logins, sessions and power management, and most server software ships service files for it.

## File layout

`/bin`, `/sbin`, `/lib` and `/lib64` are links into `/usr`.

| Path | Content |
| --- | --- |
| `/usr/bin` | All programs, also those for administrators |
| `/usr/lib` | 64-bit libraries |
| `/usr/lib32` | 32-bit libraries, optional, mainly for games |
| `/etc` | Settings of this machine |
| `/var/lib/emperor` | Records of installed packages |

## Platforms

`x86_64` comes first and runs on nearly every Intel and AMD PC with a 64-bit processor. Packages are built for the baseline instruction set, so older PCs work too. `aarch64` follows once the base system is stable. Recipes must not assume a processor type.

## Channels

Every package is built once and goes to **rolling** after its tests pass. **stable** receives packages later, together with security fixes. A machine follows one channel at a time.

## Packages

A recipe is a directory with small text files, close to the format of MothLinux:

| File | Content |
| --- | --- |
| `version` | Version of the software |
| `release` | Number of our build of that version |
| `about` | One line that describes the package |
| `sources` | Download addresses, one per line |
| `checksums` | SHA-256 of each source, in the same order |
| `depends` | Packages needed to run it, one per line |
| `builddepends` | Packages needed only to build it |
| `build` | Script that installs into the directory given as `$1` |

The result is one archive per package. A repository is a directory with these archives and a signed index. emperor checks the signature of the index and the checksum of every package before it installs anything.

## Settings in /etc

Updates never overwrite a file in `/etc` that was changed on the machine. The new version is saved next to it with the ending `.new`.

## Bootstrapping

The first system is built in stages:

1. A cross toolchain on another Linux system: binutils, GCC and glibc for the target `x86_64-moth-linux-gnu`.
2. A small temporary system built with that toolchain.
3. The final packages, built inside the temporary system with their recipes.

After stage 3 nothing from the first machine remains, and the system can rebuild itself.
