# Build status

![Progress of the build](progress.png)

**Der erste Moth-OS-Desktop laeuft. Jetzt: WLAN, Ton und Programmsuche, danach Grafiktreiber**

| Stage | Progress | |
| --- | --- | --- |
| 1. Compiler and C library | `####################` | 7 of 7 |
| 2. Temporary system | `####################` | 34 of 34 |
| 3. Packages | `####################` | 187 of 187 |

Last check: 2026-12-23 11:55 (Germany). While the build runs, this page changes at least every 30 minutes. If it is older than an hour, the build computer is off or the watcher has stopped.

## New pictures

Real pictures of the system in a virtual machine and drawings for its look, newest first.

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

**2026-12-23 10:47** Design draft E: the lock screen

![Design draft E: the lock screen](pictures/2026-12-23-1047-draft-1-lock-screen.png)

**2026-12-23 09:43** fastfetch on MothLinuxServer

![fastfetch on MothLinuxServer](pictures/2026-12-23-0943-fastfetch.png)

**2026-12-23 09:39** An encrypted system refuses a wrong passphrase and asks again

![An encrypted system refuses a wrong passphrase and asks again](pictures/2026-12-23-0939-passphrase.png)

Older ones are in [pictures](pictures).

## Latest changes

| Time | Change |
| --- | --- |
| 23.12. 11:58 | Moth OS: backgrounds are a package of their own |
| 23.12. 11:49 | Plasma: add Union and what it needs |
| 23.12. 11:47 | Plasma: add NetworkManager, KWallet, manuals and 3D for Qt |
| 23.12. 11:14 | Add the look of Moth OS for Plasma |
| 23.12. 11:12 | Correct the build order |
| 23.12. 11:12 | Add recipes for Qt 6, KDE Frameworks and Plasma |
| 23.12. 11:05 | Containers: firewall rules and documentation |
| 23.12. 11:03 | Add recipes for X11, LLVM and Mesa |
| 23.12. 11:02 | Describe PHP, databases, NFS, disks and hardware |
| 23.12. 10:57 | Readable theme and the same prompt in every shell |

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
