# Build status

![Progress of the build](progress.png)

**Building qt6-graphs**

| Stage | Progress | |
| --- | --- | --- |
| 1. Compiler and C library | `####################` | 7 of 7 |
| 2. Temporary system | `####################` | 34 of 34 |
| 3. Packages | `##############......` | 406 of 570 |

Last check: 2026-12-23 21:23 (Germany). While the build runs, this page changes at least every 30 minutes. If it is older than an hour, the build computer is off or the watcher has stopped.

## New pictures

Real pictures of the system in a virtual machine and drawings for its look, newest first.

**2026-12-23 12:20** Typing the password on the lock screen of Moth OS

![Typing the password on the lock screen of Moth OS](pictures/2026-12-23-1220-lock-typing.png)

**2026-12-23 12:20** Draft: the next lock screen of Moth OS

![Draft: the next lock screen of Moth OS](pictures/2026-12-23-1220-lock-new.png)

**2026-12-23 12:12** A notification in Moth OS

![A notification in Moth OS](pictures/2026-12-23-1212-notification.png)

**2026-12-23 11:57** The lock screen of Moth OS

![The lock screen of Moth OS](pictures/2026-12-23-1157-wave-4-lock.png)

**2026-12-23 11:57** Searching for programs in Moth OS

![Searching for programs in Moth OS](pictures/2026-12-23-1157-wave-3-search.png)

**2026-12-23 11:57** Moth OS with its own window colors, 123 MB of memory in use

![Moth OS with its own window colors, 123 MB of memory in use](pictures/2026-12-23-1157-wave-2-terminal.png)

**2026-12-23 10:56** Moth OS with a terminal and fastfetch: 120 MB of memory in use

![Moth OS with a terminal and fastfetch: 120 MB of memory in use](pictures/2026-12-23-1056-real-2-terminal.png)

**2026-12-23 10:56** The first real desktop of Moth OS, running in a virtual machine

![The first real desktop of Moth OS, running in a virtual machine](pictures/2026-12-23-1056-real-1-desktop.png)

**2026-12-23 10:47** Design draft A: one floating bar with the start menu

![Design draft A: one floating bar with the start menu](pictures/2026-12-23-1047-draft-5-floating-bar.png)

**2026-12-23 10:47** Design draft B: three islands with the calendar and the focus timer

![Design draft B: three islands with the calendar and the focus timer](pictures/2026-12-23-1047-draft-4-three-islands.png)

**2026-12-23 10:47** Design draft C: a dock on the side and the search

![Design draft C: a dock on the side and the search](pictures/2026-12-23-1047-draft-3-side-dock.png)

**2026-12-23 10:47** Design draft D: light mode and the page for updates

![Design draft D: light mode and the page for updates](pictures/2026-12-23-1047-draft-2-light-updates.png)

Older ones are in [pictures](pictures).

## Latest changes

| Time | Change |
| --- | --- |
| 23.12. 21:15 | zxing-cpp: leave out the interface for C, it needs stb |
| 23.12. 21:14 | zxing-cpp: new package, prison and spectacle need it to read barcodes |
| 23.12. 19:27 | Correct the handbook and shorten descriptions |
| 23.12. 19:27 | plasma: keep the default favorites in the start menu |
| 23.12. 19:27 | publish: allow ~ in versions, remove what a failed promotion leaves |
| 23.12. 19:27 | postgresql: do not create an empty database next to one of another version |
| 23.12. 19:27 | installer: check the partition table and all dependencies before the disk is erased, keyboard for Plasma |
| 23.12. 19:27 | emperor: upgrade all packages when an installation needs a newer library, keep file capabilities |
| 23.12. 19:02 | Name libraries that programs need: liburing for Qt, popt for rsync and others; Qt without drivers for database servers |
| 23.12. 18:55 | image.sh: copy only current packages to the installation medium |

## Screenshots

Real pictures of the system in a virtual machine.

The installer asks its questions, nothing is changed before the last answer:

![Questions of the installer](install.png)

The installed system after its first start, without failed services:

![Installed system](installed.png)

Packages of emperor and the rules of the firewall:

![Packages and firewall](packages.png)

The menu on a computer without UEFI, and the system started this way:

![Menu of GRUB](bios-menu.png)

![System started by the BIOS](bios.png)
