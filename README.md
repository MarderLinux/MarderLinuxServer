# MarderLinuxServer

An independent Linux distribution for servers and everyday PCs. Every package is built from its original source with our own recipes. You install finished packages and do not have to compile anything.

> **Status: early development.** Both editions install and start in virtual machines, with UEFI and with the old BIOS. The small desktop also runs on a first real computer. The first packages are [online](https://github.com/MarderLinux/packages), an installation image is not public yet. The [roadmap](#roadmap) shows what works and what comes next.

## Repositories

| Repository | What is in it |
| --- | --- |
| MarderLinuxServer | The base system, the installer, the programs for servers and the tools for building |
| [MarderLinuxDesktop](https://github.com/MarderLinux/MarderLinuxDesktop) | KDE Plasma, the pictures, graphics, sound and programs with windows |
| [MarderLinuxLight](https://github.com/MarderLinux/MarderLinuxLight) | The light desktop for old computers and tablets |
| [emperor](https://github.com/MarderLinux/emperor) | The package manager |
| [packages](https://github.com/MarderLinux/packages) | The finished packages |

## Two editions, one base

| | MarderLinuxOS | MarderLinuxServer |
| --- | --- | --- |
| For | Desktop PCs and laptops | Servers and home servers |
| Interface | Graphical desktop | Text console and SSH |
| Default channel | rolling | stable |
| Installer | Text, graphical planned | Text |
| Focus | Everyday use, gaming, programming | Web, game servers, containers, storage |

Both editions use the same recipes, the same package manager and the same repositories. They differ in the packages they start with and in their default settings.

## What it is built on

| Part | Choice | Why |
| --- | --- | --- |
| C library | glibc | Runs existing Linux software, including games and graphics drivers |
| Init and services | systemd | What desktops and most server software expect |
| Package manager | emperor | Our own: small, readable, with signed binary packages |
| File layout | Merged `/usr` | One place for programs and libraries |
| First platform | 64-bit x86 with UEFI or BIOS | ARM boards such as the Raspberry Pi are planned after that |

[docs/design.md](docs/design.md) explains these decisions.

## Packages

emperor installs packages that are already built, so nobody has to compile anything. The packages come from [MarderLinux/packages](https://github.com/MarderLinux/packages):

```sh
emperor update            # get the current package list
emperor install nginx     # install a package and everything it needs
emperor upgrade           # bring the whole system up to date
emperor remove nginx      # remove it again
```

There are two channels, and you can switch between them:

- **rolling** gets new versions as soon as they are built and tested.
- **stable** gets fewer, longer-tested updates and security fixes.

[docs/emperor.md](docs/emperor.md) describes emperor, [docs/recipes.md](docs/recipes.md) how packages are built, and [docs/repositories.md](docs/repositories.md) how a repository is checked and released.

## Handbook

- [Installation](docs/install.md)
- [Running a server](docs/server.md): updates, users, network, SSH, firewall, web server, databases, containers, shared directories, disks, backup
- [Using KDE Plasma](https://github.com/MarderLinux/MarderLinuxDesktop/blob/main/docs/desktop.md): first steps, programs, Minecraft, printing
- [Using the light desktop](https://github.com/MarderLinux/MarderLinuxLight/blob/main/docs/light.md): keys, WiFi, sound, Bluetooth, own settings
- [Language models](docs/ai.md) with Ollama or llama.cpp, without the internet
- [Programs](docs/programs/README.md): one short page for each of 80 programs
- [Troubleshooting](docs/troubleshooting.md)

## Security

The defaults are meant to be safe: a password is required, the firewall is on, SSH is off and root cannot log in directly. The installer can encrypt the disk. An expert mode for those who want to decide everything themselves is planned.

Drivers and firmware that are not free software are allowed where hardware needs them. They live in separate, clearly marked packages.

## Roadmap

- [x] Package manager: binary packages, dependencies, signatures, repositories
- [x] Toolchain: our own GCC, binutils and glibc
- [x] Base system: boots to a login with systemd
- [x] Server edition: network, SSH, firewall, text installer
- [x] Server programs: nginx, PHP, PostgreSQL, Valkey, NFS, RAID, LVM, disk encryption
- [x] Containers: Podman
- [x] Package repository: public downloads for both channels
- [x] Small desktop for old computers: windows, WiFi, sound, Bluetooth
- [x] KDE Plasma: file manager, terminal, Firefox, settings, app store (tested in virtual machines)
- [ ] Graphical installer
- [ ] Gaming: 32-bit libraries, graphics drivers, Steam
- [ ] ARM: Raspberry Pi and other boards

## Origin

MarderLinuxServer grew out of [MothLinux](https://github.com/mothlinux2/mothlinux), a small source-based distribution. The idea of emperor comes from there. The two projects are developed separately. Until December 2026 this one was called MothLinuxServer and Moth OS.

This project is developed with the help of AI.

## License

MIT, see [LICENSE](LICENSE). This covers emperor, the recipes and the documentation. The software that the recipes build keeps its own license.
