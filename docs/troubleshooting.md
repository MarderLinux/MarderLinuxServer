# Troubleshooting

First steps that help with most problems:

```sh
systemctl --failed          # services with errors
sudo journalctl -b -p err   # errors since the last start
df -h                       # free space
```

## Installation

### The computer does not start from the stick

- Choose the stick in the boot menu of the computer. If it appears twice, take the entry with UEFI.
- Turn off Secure Boot in the settings of the computer.
- If the computer has UEFI, turn off legacy mode, also called CSM.
- Write the image again. On Windows use the mode **DD** in Rufus. A copied file only works on a stick with [Ventoy](install.md#using-a-stick-with-ventoy), and only the `.iso`.

### Read errors while the stick starts

The copy on the stick is not complete or the stick is worn out. Compare the checksum of the file on the stick with the one of the original, copy it again and eject the stick before you pull it out. On Windows, this shows the checksum:

```powershell
Get-FileHash F:\marderlinux.iso
```

### Messages of the installer

| Message | What to do |
| --- | --- |
| `this needs root rights` | Start it with `sudo marder-install`. |
| `no packages in /usr/share/marder/repository` | The image was made without `INSTALLER=1`. Use another image or name the directory with `--repository`. |
| `no public key for the packages` | None of the keys in `/etc/emperor/keys` belongs to the packages. Name the right one with `--key FILE`. |
| `/dev/... is in use` | Something on this disk is mounted, or a volume of an old system (LVM) is open: close it with `sudo vgchange -an` and start again. This is also the answer when you choose the stick itself. |
| `/dev/... is smaller than 4 GB` | Choose a larger disk. The desktop needs 16 GB. |
| `/dev/... is not a disk` | Type the name of the whole disk, `/dev/sda` and not `/dev/sda1`. |
| `the packages in ... cannot be used` | The image is damaged or the key does not belong to the packages. The disk was not changed. Write the image again. |
| `damaged packages on this medium` | The stick or the image on it is damaged. The disk was not changed. Compare the checksum of the image, write it again or use another stick. |
| `answer for ... is not usable` | Correct this line in the answers file. |
| `Nothing was changed.` | The name at the last question was not the chosen disk. Start again. |

If the installer stops after you confirmed the disk, start it again from the beginning. It repeats everything.

### My disk is not in the list

Look at all disks with `lsblk`. If it is missing there too, check the cable. In the settings of the computer, change the mode of the disk controller from RAID or RST to AHCI. This can stop another installed system from starting.

## Starting

### The installed system does not start

- Remove the stick.
- Choose the disk with the new system in the boot menu of the computer. The installer adds no entry of its own there, so the disk may be listed with its model name.
- Secure Boot must be off.
- Without UEFI, disks with sectors of 4096 bytes cannot start the system. `cat /sys/block/sda/queue/logical_block_size` shows the size.

### The system does not start after an update

1. Turn the computer on and press an arrow key when the menu appears.
2. Choose **MarderLinuxServer (previous kernel)**. This entry exists only after the first kernel update.
3. Log in as usual. The previous kernel still has its own drivers, so the network works too.
4. Look for the reason. This shows the messages of the start before, if they were kept:

   ```sh
   sudo journalctl -b -1 -p err
   ```

To start the previous kernel every time until the problem is solved, open the file `/boot/loader/loader.conf` with `sudo nano` and change the first line:

```
default marder-previous.conf
```

Older computers that start with BIOS do not read this file. There, change the second line of `/boot/grub/grub.cfg` instead:

```
set default=marder-previous
```

Change it back to `default marder.conf`, or to `set default=marder` with BIOS, right after the next kernel update, **before you restart**. The update makes the broken kernel the previous one, so the old setting would start it again.

### Repairing from the stick

If nothing starts any more, start from the stick and open the installed system from there:

```sh
lsblk -po NAME,SIZE,FSTYPE,LABEL
sudo mount /dev/sda2 /mnt
sudo mount /dev/sda1 /mnt/boot
for dir in dev proc sys; do sudo mount --bind /$dir /mnt/$dir; done
sudo chroot /mnt
```

Replace `/dev/sda2` with the partition that has the label `marder-root`, and `/dev/sda1` with the one that has the label `MARDER-EFI`. On NVMe disks they are called `/dev/nvme0n1p2` and `/dev/nvme0n1p1`. If you see each label twice, one of them is on the stick. Check the size.

If you encrypted the disk, there is no label `marder-root` yet. Open the partition that `lsblk` shows as `crypto_LUKS` with your passphrase first:

```sh
sudo cryptsetup open /dev/sda2 marder-root
sudo mount /dev/mapper/marder-root /mnt
```

The second line replaces the first `mount` above. The other commands stay the same.

Now you work as root in the installed system. For example, correct a file in `/etc` with nano. When you are done:

```sh
exit
sudo umount -R /mnt
sudo reboot
```

### A computer from HP says `Boot Device Not Found` after the installation

Many computers from HP only start a built-in disk with the file name of Windows. The installer takes care of this since version 1.0-26. On a system that was installed before, start from the stick, log in and find the first partition of the disk with `lsblk`, it has 1 GB. Here it is `/dev/mmcblk2p1`:

```sh
sudo mount /dev/mmcblk2p1 /mnt
sudo mkdir -p /mnt/EFI/Microsoft/Boot
[ "$(cat /sys/firmware/efi/fw_platform_size)" = 32 ] && file=BOOTIA32.EFI || file=BOOTX64.EFI
sudo cp /mnt/EFI/BOOT/$file /mnt/EFI/Microsoft/Boot/bootmgfw.efi
sudo umount /mnt
```

Turn the computer off, remove the stick and start again.
### A tablet asks for the passphrase, but there are no keys on the screen

The start asks with text when it finds no touchscreen. Connect a USB keyboard, enter the passphrase and look at the system:

```sh
emperor list | grep unl0kr
```

- **No line appears:** the program with the keys is missing, because the system is older or was installed without a touchscreen. `sudo emperor install unl0kr` adds it, and the next start uses it.
- **A line appears:** the driver of your touchscreen is a module, and the start only knows drivers that are part of the kernel. Keep the USB keyboard for the start. After the login the touchscreen works as usual.

The keys have the layout of the system. Another one can be chosen in the list at the top left.

### I forgot my password

Open the installed system from the stick as described above. After `chroot`, type `passwd` and your user name, for example `passwd anna`. If you do not remember the name, look into `/home`.

### The system asks for the root password or says that root is locked

This happens when an important part of the start fails, often because of a mistake in `/etc/fstab`. The user `root` has no password, so you cannot log in there. Open the system from the stick and correct the file. For additional disks, use the option `nofail` in `/etc/fstab`, so that a missing disk does not stop the start.

It also happens when the file system of `/` has errors that the start cannot repair. Then start from the stick, do not mount the disk, and run `e2fsck -f` with its partition, for example `e2fsck -f /dev/sda2`. On an encrypted system, open the disk first and use `/dev/mapper/marder-root`.

### The screen stays black after the login

Wait a minute. On a slow computer or without a driver for the graphics card, Plasma needs that long for its first start, and its splash screen may not appear. If nothing comes, press Ctrl+Alt+F3, log in there and look for errors:

```sh
journalctl --user -b -p err
```

### The screen turns black for a moment every few minutes

Some monitors do not handle their highest refresh rate well, especially with an adapter or a long cable. In Plasma, open System Settings, then Display & Monitor, and choose 60 Hz. If it still happens, try another cable.
## Network

### No connection

```sh
networkctl
ip address
sudo journalctl -b -u systemd-networkd
```

- **Only `lo` is listed:** the driver or its firmware is missing. Look with `sudo dmesg | grep -i firmware`. Some network cards need the package `linux-firmware`, which is not installed by default. If the computer has no connection, take the packages from the stick and install them as files, see below.
- **`no-carrier`:** the cable is not connected, or the device at the other end is off.
- **`configuring` for a long time:** no router answers with an address. Check the cable and the router, or set a [fixed address](server.md#a-fixed-address).
- **WiFi:** the desktop supports it, see [WiFi](https://github.com/MarderLinux/MarderLinuxLight/blob/main/docs/light.md#wifi). The server edition does not set it up.

On a stick with the installer the packages are in `/usr/share/marder/repository`. Packages from files are installed like this, all in one command because they need each other:

```sh
cd /usr/share/marder/repository
sudo emperor --unsigned install ./linux-firmware-*.zst ./firmware-*.zst ./microcode*.zst ./wireless-regdb-*.zst
```

`--unsigned` skips the check of the signature. Use it only with files whose origin you know.

### The computer finds no WiFi

Most WiFi chips need firmware. Look for a message about it:

```sh
sudo dmesg | grep -i firmware
```

If a line ends with `failed with error -2`, the firmware is missing. Connect the computer with a cable, or share the connection of a phone over USB, and install it:

```sh
sudo emperor update
sudo emperor install firmware-wireless
```

Then restart, or unplug a WiFi stick and plug it in again.
### Addresses work, names do not

If `ping -c 3 1.1.1.1` works but `ping -c 3 example.org` does not, no name server is set or it does not answer:

```sh
resolvectl status
```

With a fixed address, check the line `DNS=` in your file in `/etc/systemd/network`.

### My own network file is ignored

- The file must be in `/etc/systemd/network` and end with `.network`.
- Its name must come before `80-marder-ethernet.network`, for example `20-lan.network`.
- `Name=` must be the name that `networkctl` shows.
- Run `sudo networkctl reload` after every change.

## SSH

| Problem | What to do |
| --- | --- |
| `Connection refused` | SSH is off. On the server: `sudo systemctl enable --now sshd` |
| The connection waits and then fails | Wrong address, or a firewall in between. Compare with `ip address`. On the server, `sudo nft list set inet filter open_tcp` must show 22. |
| `Permission denied` for root | This is intended. Log in as your user and use `sudo`. |
| `Permission denied (publickey)` | Passwords are turned off and the key does not match. Check that the public key is in `~/.ssh/authorized_keys` of the right user on the server. |
| The key is ignored | On the server: `chmod 700 ~/.ssh` and `chmod 600 ~/.ssh/authorized_keys`. Your home directory must not be writable for others. |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | Normal after a new installation. Then remove the old entry with `ssh-keygen -R ADDRESS`. If you did not reinstall, find out why before you connect. |

More details on the server: `sudo journalctl -u sshd`

## Firewall

### A port stays closed

```sh
sudo nft list set inet filter open_tcp
sudo nft list set inet filter open_udp
ss -tuln
```

- The port must be in the right list. Web and SSH use TCP, many games use UDP.
- The file must be in `/etc/nftables.d` and end with `.nft`.
- `ss` must show the program. An address of `127.0.0.1` means that it only accepts connections from the server itself.
- From the internet, the router needs port forwarding too.

### nftables failed

One of the files in `/etc/nftables.d` has a mistake. The ports in this file are closed. Find the line, correct it and load the firewall again:

```sh
sudo journalctl -b -u nftables
sudo systemctl restart nftables
```

## nginx

| Problem | What to do |
| --- | --- |
| nginx does not start | `sudo nginx -t` names the file and line with the mistake. |
| `Address already in use` | Another program uses the port. `sudo ss -tlnp` shows which one. |
| The page works on the server but not from outside | Open port 80 or 443 in the firewall. |
| The welcome page appears instead of my site | `server_name` does not match the address in the browser. `default.conf` answers in this case. |
| `403 Forbidden` | There is no `index.html`, or the user `nginx` may not read the files. All directories above them must be readable too. |

## emperor

| Message | What to do |
| --- | --- |
| `this needs root rights` | Use `sudo`. |
| `no server is set in /etc/emperor/emperor.conf` | Add a line with `server=`, see [server.md](server.md#updates). |
| `cannot fetch the package index` | Check the network and the address in `server=`. |
| `The index and its signature do not belong together` | New packages are being published right now. emperor tries again by itself, you only have to wait. |
| `the signature of the package index is not valid` | The public key of this repository is missing in `/etc/emperor/keys`, or the index was changed. Do not go around this. |
| `the index is for ..., expected ...` | The server offers another channel or processor type. Check `emperor channel` and the address. |
| `the server sent an older index than the one already known` | The server is not up to date. Try again later. |
| `package not found: NAME` | Run `sudo emperor update` and check the name with `emperor search`. If the name begins with `-`, you wrote an option after the command. Options come first. |
| `cannot fetch NAME` | Check that a server is set. Run `sudo emperor update`, then try again. The list may be older than the server. |
| `wrong checksum: NAME` | The download was damaged. Try again. |
| `another emperor is running` | Wait until the other one is finished. |
| `PATH belongs to A and B` | The two packages contain the same file and cannot be installed together. |
| `PATH exists but belongs to no package` | You or another program created this file. Move it away, or let emperor replace it: `sudo emperor --overwrite install NAME` |
| `NAME is essential` | The system needs this package. It cannot be removed. |
| `A needs B` | Remove A first, or both together. |
| `PATH was changed here, the new version is PATH.new` | Not an error. Your file was kept. Compare both files. |
| `NAME is not signed` | Packages from a file need the option `--unsigned` before the command. |

### An installation was interrupted

Run the same command again, for example `sudo emperor upgrade`. emperor completes the rest.

### A file of a package is damaged or missing

```sh
sudo emperor check NAME
```

To restore it, remove the package and install it again. Changed settings in `/etc` stay. This does not work for essential packages or for packages that others need.

Changed files in `/etc` in this list are normal.

## Other questions

### The disk is full

```sh
df -h
sudo du -xh --max-depth=2 / | sort -h | tail -n 20
sudo emperor clean
sudo journalctl --vacuum-size=200M
```

`emperor clean` deletes downloaded packages.

### The time is wrong

```sh
timedatectl
sudo timedatectl set-timezone Europe/Berlin
```

The clock is set through the internet, so it needs a network connection.

If Windows on the same computer shows a wrong time afterwards, use `sudo timedatectl set-local-rtc 1`.

### The keyboard has the wrong layout

```sh
sudo loadkeys de-latin1
```

This works until the next start. To keep it, also for the login window and the desktop:

```sh
sudo localectl set-keymap de-latin1
```

### Messages about the locale

The system contains `en_US.UTF-8`, `de_DE.UTF-8` and `C.UTF-8`. Set one of them in `/etc/locale.conf`, for example `LANG=en_US.UTF-8`, and restart the computer.

### The command `man` is missing

Install it with `sudo emperor install man-db man-pages`. Most programs also explain themselves with `--help`.

### A program says that python3 or perl is missing

Some packages contain a few extra tools written in Python or Perl, for example `mariadb-dumpslow`, `nfsdclnts` and `routel`. The packages do not install these languages, because most systems never use the tools. Install what the message names:

```sh
sudo emperor install python   # or perl
```

## Reporting a problem

Write to <https://github.com/MarderLinux/MarderLinuxServer/issues>. Say what you did, what you expected and what happened instead. Add the exact message and the output of these commands:

```sh
uname -r
cat /etc/os-release
emperor channel
emperor list
```

Remove passwords, addresses and names that nobody else should see.
