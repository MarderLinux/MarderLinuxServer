# Build status

![Progress of the build](progress.png)

**BIOS-Start fertig und auf main. Jetzt: neue Server-Pakete**

| Stage | Progress | |
| --- | --- | --- |
| 1. Compiler and C library | `####################` | 7 of 7 |
| 2. Temporary system | `####################` | 34 of 34 |
| 3. Packages | `####################` | 166 of 166 |

Last check: 2026-12-23 10:52 (Germany). While the build runs, this page changes at least every 30 minutes. If it is older than an hour, the build computer is off or the watcher has stopped.

## New pictures

Real pictures of the system in a virtual machine and drawings for its look, newest first.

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

**2026-12-23 09:09** The background of Moth OS

![The background of Moth OS](pictures/2026-12-23-0909-background.png)

## Latest changes

| Time | Change |
| --- | --- |
| 23.12. 10:57 | Readable theme and the same prompt in every shell |
| 23.12. 10:55 | Describe the desktop |
| 23.12. 10:53 | Moth OS: search, lock screen, screenshots, notifications, WiFi and sound |
| 23.12. 10:51 | Copy the desktop files for the build |
| 23.12. 10:50 | Add recipes for WiFi, sound, Bluetooth and small desktop programs |
| 23.12. 10:00 | Installer: choose between server and desktop, find the firmware |
| 23.12. 09:58 | Call the system Moth OS when the desktop is installed |
| 23.12. 09:54 | Build the WiFi rules before the firmware |
| 23.12. 09:53 | Add firmware for sound of Intel laptops and the rules for WiFi |
| 23.12. 09:52 | Split the firmware into packages for each kind of device |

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
