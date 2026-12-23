# Build status

![Progress of the build](progress.png)

**BIOS-Start fertig und auf main. Jetzt: neue Server-Pakete**

| Stage | Progress | |
| --- | --- | --- |
| 1. Compiler and C library | `####################` | 7 of 7 |
| 2. Temporary system | `####################` | 34 of 34 |
| 3. Packages | `####################` | 137 of 137 |

Last check: 2026-12-23 09:53 (Germany). While the build runs, this page changes at least every 30 minutes. If it is older than an hour, the build computer is off or the watcher has stopped.

## New pictures

Real pictures of the system in a virtual machine and drawings for its look, newest first.

**2026-12-23 09:43** fastfetch on MothLinuxServer

![fastfetch on MothLinuxServer](pictures/2026-12-23-0943-fastfetch.png)

**2026-12-23 09:39** An encrypted system refuses a wrong passphrase and asks again

![An encrypted system refuses a wrong passphrase and asks again](pictures/2026-12-23-0939-passphrase.png)

**2026-12-23 09:09** The background of Moth OS

![The background of Moth OS](pictures/2026-12-23-0909-background.png)

## Latest changes

| Time | Change |
| --- | --- |
| 23.12. 10:00 | Installer: choose between server and desktop, find the firmware |
| 23.12. 09:58 | Call the system Moth OS when the desktop is installed |
| 23.12. 09:54 | Build the WiFi rules before the firmware |
| 23.12. 09:53 | Add firmware for sound of Intel laptops and the rules for WiFi |
| 23.12. 09:52 | Split the firmware into packages for each kind of device |
| 23.12. 09:48 | Add recipes for Podman, Go and Rust |
| 23.12. 09:38 | Avoid a warning while the initramfs is built |
| 23.12. 09:28 | Kernel: NFS 4.2 and drivers for desktop PCs and laptops |
| 23.12. 09:15 | Add keyutils for NFS |
| 23.12. 09:13 | Add libnl and build ipmitool without a download |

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
