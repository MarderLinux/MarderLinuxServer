# Installing MarderLinux

> **Status: early development.** There is no public image yet, and neither edition is finished. Do not use it for data you cannot lose.

This page takes you from an image file to a running server or desktop. The same image contains both editions. The installer works with text. On a computer with a touchscreen, it shows a keyboard on the screen.

**The installer erases the whole disk you choose.** It cannot keep another system or shrink a partition. Save your data first.

## What you need

| | |
| --- | --- |
| Processor | 64-bit Intel or AMD (x86_64) |
| Start mode | UEFI or the old BIOS mode. An installed disk starts in both. |
| Secure Boot | Off. The boot files are not signed. |
| Disk | At least 4 GB for a server and 16 GB with the desktop, better 20 GB or more. NVMe, SATA and USB disks work without extra drivers, and so do virtio disks in virtual machines and many RAID controllers of servers, for example HPE Smart Array. Create the RAID volume in the menu of the controller first. |
| Memory | 2 GB for the server, better 4 GB or more for KDE Plasma. |
| Network | Not needed for the installation. Afterwards the server needs a cable, the desktop also supports [WiFi](https://github.com/MarderLinux/MarderLinuxLight/blob/main/docs/light.md#wifi). |
| USB stick | 8 GB. Everything on it is erased, except with [Ventoy](#using-a-stick-with-ventoy). |

The installer takes all packages from the stick, so it does not need the internet.

A virtual machine is the easiest way to try it. It can use UEFI or BIOS. With UEFI, turn Secure Boot off.

## Getting an image

There is no image to download yet. If you have built the packages yourself, the script `bootstrap/image.sh` from the source repository makes an image on a Linux system:

```sh
sudo env INSTALLER=1 sh bootstrap/image.sh PACKAGES marder.pem marderlinuxserver.img server installer
```

- `PACKAGES` is the directory with the packages and their signed index.
- `marder.pem` is the public key that belongs to it. The name must end with `.pem`.
- `INSTALLER=1` copies the packages into the image, where the installer looks for them.
- `server installer` are the packages the stick itself runs with.

The image is 4 GiB. If the packages need more room, add for example `SIZE=8192` (in MiB) after `env`.

A name that ends with `.iso` makes an ISO image instead. It needs `initramfs` as one more package for the stick, and `mksquashfs` and `xorriso` on your computer:

```sh
sudo env INSTALLER=1 sh bootstrap/image.sh PACKAGES marder.pem marderlinux.iso server installer initramfs
```

| Image | Use it for |
| --- | --- |
| `.img` | A stick of its own, written as described below |
| `.iso` | A stick with [Ventoy](https://www.ventoy.net), the CD drive of a virtual machine, or the virtual CD drive of a remote console such as iLO |

## Using a stick with Ventoy

A stick with Ventoy can hold several ISO images, and your other files on it stay.

1. Copy the `.iso` file onto the stick like a normal file.
2. Eject the stick in your system before you pull it out. A copy that is not complete fails with read errors later.
3. Start the computer from the stick, choose the ISO in the menu and then **Boot in normal mode**.

Leave the stick plugged in until the computer is off. The system runs from it, also during the installation. Continue with [Starting from the stick](#starting-from-the-stick) at step 4.

## Writing the image to a stick

Do not copy the file onto the stick like a normal file. It has to be written byte by byte.

### On Windows

1. Install [Rufus](https://rufus.ie) or [balenaEtcher](https://etcher.balena.io).
2. Plug in the stick and close all windows that show it.
3. Choose the image file and the stick. Check the size, so that you do not pick another disk.
4. Start. If Rufus asks for a mode, choose **DD**.
5. Windows may offer to format the stick afterwards. Say no.

### On Linux

1. Plug in the stick and find its name:

   ```sh
   lsblk -dpo NAME,SIZE,MODEL
   ```

2. Write the image. Replace `/dev/sdX` with the name of the stick, without a number at the end. **The wrong name destroys another disk.**

   ```sh
   sudo umount /dev/sdX?*
   sudo dd if=marderlinuxserver.img of=/dev/sdX bs=4M conv=fsync status=progress
   ```

   The first command may say that something is not mounted. That is fine.

3. When `dd` is finished, remove the stick.

## Starting from the stick

1. Plug in the stick and turn the computer on.
2. Open the boot menu of the computer. The key is often F8, F11, F12 or Esc.
3. Choose the stick. If it appears twice, take the entry with **UEFI**. Computers without UEFI show it once.
4. Log in as `marder`. The password is `marder` too, unless the image was made with another one.
5. Start the installer:

   ```sh
   sudo marder-install
   ```

   `sudo` asks for the password of `marder` again. You do not see anything while you type a password. This is normal.

Until you change it, the keyboard has the US layout.

The keyboard on the screen always has the US layout. If you choose another layout on a computer with a touchscreen, the installer asks whether you type on the screen, and then keeps the keys as they are labelled. If you encrypt the system, the question for the passphrase at the start has a keyboard on the screen as well. That works with the touchscreens whose driver is part of the kernel. For all others the installer warns you before you choose, and then you need a real keyboard at every start.

## The questions

The value in square brackets is used when you only press Enter. If an answer is not possible, the installer says why and asks again.

| Question | Default | What to type |
| --- | --- | --- |
| System | `server` | `server` installs MarderLinuxServer, `desktop` installs MarderLinuxOS with KDE Plasma, `light` installs MarderLinuxOS with a small desktop that needs much less memory. The question only appears when the stick contains the desktops. |
| Keyboard | `us` | Layout of your keyboard, for example `us`, `de-latin1` or `fr`. It is active at once. If the installer says that the layout is not known, stop with Ctrl+C and start again with another name. |
| Disk to install on | none | The name from the list above the question, for example `/dev/sda` or only `sda`. Disks that are in use, such as the stick, are refused. |
| Encrypt the system (yes or no) | `no` | `yes` encrypts everything except the boot files. The next question is the passphrase, at least 8 characters. |
| Name of this computer | `marder` | Small letters, digits and hyphens. |
| Your user name | none | Small letters, digits, hyphens and underscores, at most 31 characters. It cannot begin with a digit. |
| Password for NAME | none | At least 8 characters. You type it twice. |
| Language | `en_US.UTF-8` | `en_US.UTF-8`, `de_DE.UTF-8` or `C.UTF-8`. |
| Time zone | `UTC` | A region and city, for example `Europe/Berlin` or `America/New_York`. |
| Channel (rolling or stable) | `stable`, for the desktop `rolling` | Where updates come from later, see below. |
| Allow remote login with SSH (yes or no) | `no` | `yes` turns SSH on. You can also do this later. |
| Type /dev/... to continue or no to stop | none | The name of the disk once more, for example `sda`. After any other name the installer asks again, and `no` stops it. |
| Turn the computer off (yes or no) | `yes` | Appears after the installation. Remove the stick when the computer is off. |

Nothing on the disk changes before the last question. The installer shows once more what is on the disk. After you confirm, everything on it is deleted.

### Encryption

An encrypted disk protects your files when somebody steals the computer or the disk. It does not protect a computer that is running.

- Every start stops at the question `Enter passphrase for ...` and waits. The question appears on the screen and on the first serial port with 115200 baud, and you can answer on either. A server in another room needs one of them, or a remote console such as iLO or iDRAC.
- **Nobody can read the disk without the passphrase.** Write it down and keep it in a safe place.
- The question uses the keyboard layout that you chose during the installation. If you change it later with `localectl`, run `sudo marder-initramfs` afterwards.
- Updates renew the program that asks for the passphrase. The entry for the previous kernel keeps the old one, in case the new one does not work.
- You can change the passphrase later. Replace `/dev/sda2` with the partition that `lsblk -f` shows as `crypto_LUKS`:

  ```sh
  sudo cryptsetup luksChangeKey /dev/sda2
  ```

### Which channel

**stable** gets fewer, longer-tested updates and suits servers. **rolling** gets new versions as soon as they are tested. The packages on the stick are the same for both. You can change the channel later with `emperor channel`.

### MarderLinuxOS

The desktops are new. With `desktop` and with `light`, the computer starts with a login window. If you add the small desktop to a server with `sudo emperor install marder-desktop`, log in on the screen and type `marder-desktop` to start it.

Many WiFi, graphics and sound chips need firmware that is not free software. The installer looks at your hardware and adds only the packages that it needs: for network cards from Broadcom (NetXtreme II) and Realtek in both systems, for graphics, WiFi and sound with the desktop. It also adds the updates that Intel and AMD publish for your processor (`microcode-intel` or `microcode-amd`). It names each of them, and it also says when one is not on the stick.

## What the installer sets up

- One partition of 1 GiB for the boot files (`/boot`) and one ext4 partition for everything else. There is no swap. A third partition of 1 MiB is only used by computers without UEFI.
- The package `server`: the base system and OpenSSH.
- Your user, who may use `sudo`. The user `root` has no usable password.
- Automatic network settings (DHCP) on every wired connection.
- A firewall that blocks incoming connections. Ping and port 22 for SSH are open. As long as SSH is off, nothing answers on port 22. The desktop also opens UDP port 5353 to find printers and other devices in your network.
- The clock is set through the internet.

## First start

1. Wait for the message `MarderLinuxServer is installed.`
2. Press Enter to turn the computer off. Remove the stick only when it is off, because the running system still reads from it. If you answered `no`, type `sudo poweroff` later.
3. Turn the computer on again. Log in with your own user name and password.
4. Look for the address of the computer:

   ```sh
   ip address
   ```

5. Check that all services have started. The list should be empty:

   ```sh
   systemctl --failed
   ```

The installed system does not know any package server. [server.md](server.md#updates) explains how to enter one, and how to go on from here.

## The boot menu

At every start a menu is shown for 3 seconds. Then **MarderLinuxServer** starts by itself. Press an arrow key to stop the clock, and Enter to start the marked entry.

After the first kernel update there is a second entry, **MarderLinuxServer (previous kernel)**. Use it if the computer does not start any more after an update.

The previous kernel keeps its drivers until the next kernel update, so the network and the firewall work with it as before.

Only one previous kernel is kept. [troubleshooting.md](troubleshooting.md#the-system-does-not-start-after-an-update) shows how to use it.

## Installing without questions

You can write the answers into a file. This is useful for several machines or for tests.

```
system=server
keymap=us
disk=/dev/sda
hostname=marder
user=anna
password=a-long-password
locale=en_US.UTF-8
timezone=Europe/Berlin
channel=stable
ssh=yes
packages=server
confirm=/dev/sda
```

```sh
sudo marder-install --answers answers.txt
```

- Write `name=value` without spaces around `=` and without quotes.
- Better use a name from `/dev/disk/by-id` for `disk`. Names such as `/dev/sda` can belong to another disk after a restart.
- `encrypt=yes` needs `passphrase` too.
- `disk`, `user`, `password` and `confirm` are required. The others have the defaults from the table above.
- `confirm` must name the same disk as `disk`.
- `packages` exists only here. It is a list with spaces between the names, and the default is `server`, or `server` with `marder-plasma` for `system=desktop` and with `marder-light` for `system=light`. All of them must be on the stick. For example, `packages=server linux-firmware` adds firmware that some network cards need.
- **The installer erases the disk without asking again.** Wrong answers, damaged packages and names of packages that are not on the stick stop it before that.
- The file contains your password as plain text. Delete it afterwards.

## Other options

| Option | Meaning |
| --- | --- |
| `--repository DIR` | Take the packages from this directory instead of `/usr/share/marder/repository` |
| `--key FILE` | Check the packages with this public key. The name must end with `.pem`. Without the option the installer looks for the right one in `/etc/emperor/keys`. |
| `--help` | Show a short help |
