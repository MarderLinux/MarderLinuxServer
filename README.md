# Build status

![Progress of the build](progress.png)

**Building nodejs**

| Stage | Progress | |
| --- | --- | --- |
| 1. Compiler and C library | `####################` | 7 of 7 |
| 2. Temporary system | `####################` | 34 of 34 |
| 3. Packages | `###################.` | 573 of 574 |

Last check: 2026-12-24 08:51 (Germany). While the build runs, this page changes at least every 30 minutes. If it is older than an hour, the build computer is off or the watcher has stopped.

## New pictures

Real pictures of the system in a virtual machine and drawings for its look, newest first.

**2026-12-24 08:26** The lock screen.

![The lock screen.](pictures/2026-12-24-0826-plasma-5-lock.png)

**2026-12-24 08:26** The system settings.

![The system settings.](pictures/2026-12-24-0826-plasma-4-settings.png)

**2026-12-24 08:26** The file manager Dolphin.

![The file manager Dolphin.](pictures/2026-12-24-0826-plasma-3-files.png)

**2026-12-24 08:26** The start menu of KDE Plasma.

![The start menu of KDE Plasma.](pictures/2026-12-24-0826-plasma-2-menu.png)

**2026-12-24 08:26** The desktop of MarderLinuxOS with KDE Plasma.

![The desktop of MarderLinuxOS with KDE Plasma.](pictures/2026-12-24-0826-plasma-1-desktop.png)

**2026-12-24 06:21** The login screen of MarderLinuxOS with KDE Plasma, first try.

![The login screen of MarderLinuxOS with KDE Plasma, first try.](pictures/2026-12-24-0621-plasma-login.png)

**2026-12-24 05:51** Program search and a notification on the small desktop.

![Program search and a notification on the small desktop.](pictures/2026-12-24-0551-small-desktop-search.png)

**2026-12-24 05:51** Another background, chosen with marder-background Pixel.

![Another background, chosen with marder-background Pixel.](pictures/2026-12-24-0551-small-desktop-pixel.png)

**2026-12-24 05:51** The small desktop of MarderLinuxOS with fastfetch.

![The small desktop of MarderLinuxOS with fastfetch.](pictures/2026-12-24-0551-small-desktop.png)

**2026-12-24 00:41** Draft of the new background with the marten

![Draft of the new background with the marten](pictures/2026-12-24-0041-marten-background-draft.png)

**2026-12-23 12:20** Typing the password on the lock screen of Moth OS

![Typing the password on the lock screen of Moth OS](pictures/2026-12-23-1220-lock-typing.png)

**2026-12-23 12:20** Draft: the next lock screen of Moth OS

![Draft: the next lock screen of Moth OS](pictures/2026-12-23-1220-lock-new.png)

Older ones are in [pictures](pictures).

## Latest changes

| Time | Change |
| --- | --- |
| 24.12. 08:29 | plasma: terminal, splash screen and preview in our colours, fastfetch; discover finds its libraries |
| 24.12. 07:13 | recipes: name every library that a package uses, with a test that finds missing ones; vim: no parts of a desktop |
| 24.12. 07:11 | zram, avahi, networkmanager: start without errors on an installed Plasma |
| 24.12. 06:51 | foot: only one entry in the program search |
| 24.12. 06:48 | docs: the packages are online |
| 24.12. 06:38 | emperor-build: take a source from our copies when the download is gone or has changed |
| 24.12. 06:26 | plasma: login screen in our colours, nothing covers the login any more |
| 24.12. 05:52 | base: access lists, so that users reach their game controllers, cameras and the log |
| 24.12. 05:27 | readme: what works now |
| 24.12. 04:49 | gnupg: without its manual; appstream: the archive has one more directory |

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
