# Build status

![Progress of the build](progress.png)

**Neu dabei: App-Store Discover mit Flathub (Steam, Spotify, Discord). KDE-Bibliotheken und Plasma werden gebaut**

| Stage | Progress | |
| --- | --- | --- |
| 1. Compiler and C library | `####################` | 7 of 7 |
| 2. Temporary system | `####################` | 34 of 34 |
| 3. Packages | `####################` | 576 of 576 |

Last check: 2026-12-24 13:35 (Germany). While the build runs, this page changes at least every 30 minutes. If it is older than an hour, the build computer is off or the watcher has stopped.

## New pictures

Real pictures of the system in a virtual machine and drawings for its look, newest first.

**2026-12-24 09:01** The light design.

![The light design.](pictures/2026-12-24-0901-plasma-8-light.png)

**2026-12-24 09:01** The splash screen while KDE Plasma starts.

![The splash screen while KDE Plasma starts.](pictures/2026-12-24-0901-plasma-7-splash.png)

**2026-12-24 09:01** The terminal of MarderLinuxOS with fastfetch.

![The terminal of MarderLinuxOS with fastfetch.](pictures/2026-12-24-0901-plasma-6-terminal.png)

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

Older ones are in [pictures](pictures).

## Latest changes

| Time | Change |
| --- | --- |
| 24.12. 13:09 | freerdp: name every library that it uses |
| 24.12. 11:47 | krdp: the desktop of KDE Plasma on another computer through SSH, with freerdp and openh264; marder-view as a package of its own |
| 24.12. 10:51 | runuser: runuser and setpriv as a package of their own, part of base |
| 24.12. 10:01 | readme: KDE Plasma runs |
| 24.12. 09:01 | plasma: preview of the light design |
| 24.12. 09:00 | plasma: warm colours in the light design |
| 24.12. 08:29 | plasma: terminal, splash screen and preview in our colours, fastfetch; discover finds its libraries |
| 24.12. 07:13 | recipes: name every library that a package uses, with a test that finds missing ones; vim: no parts of a desktop |
| 24.12. 07:11 | zram, avahi, networkmanager: start without errors on an installed Plasma |
| 24.12. 06:51 | foot: only one entry in the program search |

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
