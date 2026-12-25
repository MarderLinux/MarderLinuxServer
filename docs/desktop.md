# Using MarderLinuxOS

MarderLinuxOS has two desktops. Both start with a login window, and both are new and not finished.

- **KDE Plasma** (package `marder-plasma`, `desktop` in the installer) is the full one. All settings are in System Settings. With an open terminal it uses about 750 MB of memory.
- The **light desktop** (package `marder-light`, `light` in the installer) is for old computers and for everybody who wants more memory for programs.

## First steps in Plasma

- The marten at the bottom left opens the start menu. Type there to search for programs, files and settings.
- The dark design is active at first. System Settings under Colors & Themes also has **Marder Light**.
- Right-click the desktop and choose Desktop and Wallpaper to change the picture. Ten pictures of martens are included.
- On a touchscreen, tap a text field and a keyboard appears, also in the login window. Hold a key for its second character. System Settings under Keyboard, On-Screen Keyboard, has the languages.
- The clock and the symbols for network, sound and brightness are at the bottom right.

Useful keys:

| Key | Action |
| --- | --- |
| Super | Start menu |
| Super + E | File manager |
| Super + L | Lock the screen |
| Super + arrow keys | Window on one half of the screen |
| Alt + Tab | Switch between windows |
| Print | Picture of the screen |

All keys are in System Settings under Keyboard, and you can change them there.

## More programs

Plasma contains the app store **Discover**. It installs programs from [Flathub](https://flathub.org), for example Steam, Discord, Spotify or LibreOffice. In a terminal the same works with:

```sh
flatpak search steam
flatpak install flathub com.valvesoftware.Steam
flatpak update
```

These programs come from Flathub. Each one runs in a sandbox. What it may use is in System Settings under Application Permissions.

Programs for the terminal come from our own packages. [Programs](programs/README.md) has a short page for each of them.

Discover does not update the system itself, that is still `sudo emperor upgrade`.

## Minecraft, OBS and Discord

These programs come from Flathub too. Search for them in Discover, or install them all in a terminal:

```sh
flatpak install flathub org.prismlauncher.PrismLauncher gg.norisk.NoRiskClientLauncherV3
flatpak install flathub com.obsproject.Studio com.discordapp.Discord
```

| Program | For |
| --- | --- |
| Prism Launcher | Minecraft Java Edition, with or without mods. It downloads the right Java by itself. |
| NoRisk Client | Minecraft with the mods of NoRisk |
| OBS Studio | Recording and streaming. Choose **Screen Capture (PipeWire)** as the source, then Plasma asks what OBS may see. |
| Discord | Voice, chat and screen sharing |

Both launchers need a Microsoft account that owns Minecraft. Together, the four programs and their libraries use about 6 GB.

The programs start in a new installation, and OBS records. Playing itself depends on the graphics card: AMD and Intel work with the drivers that are included. For NVIDIA there is only the free driver nouveau so far, which is much slower with many cards.

Playing works on real hardware: Minecraft 26.3, 1.21.11 and 1.21.5 use the graphics chip of a computer from 2014 (Intel HD 4400).

If a game is slow, press F3 in Minecraft and look for the name of your graphics card. `llvmpipe` means that the processor draws everything. Then update the system (`sudo emperor update`, `sudo emperor upgrade`) and restart. On an old computer it also helps to set the render distance to 8, to turn off shaders and to minimize the launcher while you play.

If Minecraft closes shortly after you join one certain server, the resource pack of that server may contain effects that the driver cannot handle. This happens with Intel graphics from about 2013 to 2015. Try an older version of Minecraft that the server also accepts. For example, HugoSMP brings such effects for Minecraft 1.21.6 and newer, and 1.21.5 works there without them.
The launchers need X11. Plasma supports it. On the small desktop, add it with `sudo emperor install xwayland` and start the desktop again.

## The light desktop

The panel at the bottom has the start menu with the marten, a search, the file manager, the open windows, the network, the clock and a menu to lock, restart or shut down. A right click on the background opens a menu too.

It comes with Firefox, the file manager Dolphin, the editor Kate, a program for pictures, mpv for videos and Discover for more programs. The panel, the windows, the background and the messages together need less than 100 MB of memory. X11 programs such as the Minecraft launchers work.

When a program such as OBS or Discord wants to record or share the screen, a list opens. Choose the screen or the window there, or press Esc to refuse.

On a computer with a touchscreen, the login window has a keyboard on the screen. In the desktop, the button with the keyboard in the panel shows and hides it, and so does the command `marder-keyboard`. Hold a letter for its accents. Locking the screen shows the login window there, your programs stay open.

A tablet with a sensor for its position turns the picture when you turn it. The button next to the keyboard in the panel keeps the picture as it is, tap it again to let it turn. The command is `marder-rotate`. In Plasma, the setting is in System Settings under Display & Monitor.

To change the panel, copy `/etc/xdg/sfwbar/sfwbar.config` to `~/.config/sfwbar/sfwbar.config` and edit your copy.

The keys and the sections about WiFi, sound, Bluetooth and screens below are for the light and the small desktop.
## The small desktop

The **small desktop** (package `marder-desktop`) is the light desktop without the panel, the login window and most of the programs. If you have Plasma, add it with `sudo emperor install marder-desktop`. Log in on the screen and type:

```sh
marder-desktop
```

A right click on the background opens the menu.

## Keys

| Key | Action |
| --- | --- |
| Super + Space, Super + D | Search and start programs |
| Super + Enter | Terminal |
| Super + Left, Super + Right | Window on one half of the screen |
| Super + Up | Maximize the window and back |
| Super + Q | Close the window |
| Super + L | Lock the screen |
| Print | Picture of the screen |
| Super + Shift + S | Picture of a part of the screen |

Pictures of the screen are saved in `Pictures` in your home directory and can be pasted right away. The keys for volume and brightness work as printed on the keyboard.

The screen locks after ten minutes and before the computer sleeps. Type your password and press Enter to unlock it. The ring in the middle lights up with every key and turns red if the password was wrong.

## WiFi

```sh
iwctl device list
iwctl station wlan0 scan
iwctl station wlan0 get-networks
iwctl station wlan0 connect "Name of the network"
```

Use the name from the first command instead of `wlan0`. The password is asked once, after that the computer connects by itself. `iwctl station wlan0 show` tells whether you are connected, and `iwctl known-networks "Name of the network" forget` removes a network with its password. `iwctl` alone starts an interactive mode with help.

If no device is shown, the firmware may be missing. `sudo emperor install firmware-wireless firmware-wireless-intel` adds it for most cards.

## Sound

```sh
wpctl status
wpctl set-default NUMBER
wpctl set-volume @DEFAULT_AUDIO_SINK@ 50%
```

The first command lists all devices with their numbers, the second one selects the device for playback.

## Bluetooth

```sh
bluetoothctl
```

Then type `power on`, `scan on`, and with the address that appears `pair ADDRESS`, `trust ADDRESS` and `connect ADDRESS`. Headphones appear in `wpctl status` afterwards.

## Screens

`wlr-randr` lists the screens and their modes. For example:

```sh
wlr-randr --output HDMI-A-1 --mode 1920x1080 --scale 1.25
```

This lasts until you log out. To keep it, copy `/etc/xdg/labwc/autostart` to `~/.config/labwc/autostart` and add the command at the end. Your file replaces the one of the system, so the lines that are there have to stay.

## Seeing the desktop from another computer

You have to be logged in on the desktop already, and SSH must be on (`sudo systemctl enable --now sshd`). The picture only goes through SSH. Nothing else can connect to it from the network.

**KDE Plasma:** on the other computer, type this with your user name and the address:

```sh
ssh -t -L 3390:127.0.0.1:3390 USER@ADDRESS marder-view
```

It shows a password that is only valid until you end it. Leave it open and connect a program for remote desktops (RDP) to `127.0.0.1:3390`. Log in with your user name and that password. On Linux, for example:

```sh
xfreerdp3 /v:127.0.0.1:3390 /u:USER
```

On Windows, start the program that is already there with `mstsc /v:127.0.0.1:3390 /prompt`. A warning about the certificate is normal, because it is made new every time.
System Settings also has a page called Remote Desktop. It opens the desktop without SSH and is off. The firewall blocks it until you open its port.

**The small desktop:** install the program once on the computer that you want to see:

```sh
sudo emperor install wayvnc
```

On the other computer, type this. `1000` is the number that `id -u` shows for your user:

```sh
ssh -t -L 5900:/run/user/1000/marder-view USER@ADDRESS marder-view
```

Leave it open and connect a VNC viewer, for example [TigerVNC](https://tigervnc.org), to `localhost:5900`.

With both desktops you can use mouse and keyboard, and Ctrl+C in the SSH window ends it.

## Printing

In Plasma, open System Settings and then Printers. The small desktop does not contain printing, so install it first:

```sh
sudo emperor install cups cups-filters nss-mdns
sudo systemctl enable --now cups.socket avahi-daemon
```

Most printers since about 2012 work without a driver. Connect the printer to the same network or with a USB cable, then look for it:

```sh
lpinfo -v
```

Printers in the network appear by themselves in the print window of programs. To set one up in the terminal, use the address that `lpinfo` has shown:

```sh
sudo lpadmin -p office -E -v ipp://printer.local/ipp/print -m everywhere
sudo lpadmin -d office
lp letter.pdf
```

`lpstat -t` shows printers and waiting pages, `cancel -a` deletes the waiting pages.

## Your own settings

Copy a file to your home directory and change it there. Updates do not touch it.

| Settings | From | To |
| --- | --- | --- |
| Keys, window frames | `/etc/xdg/labwc/rc.xml` | `~/.config/labwc/rc.xml` |
| Menu | `/etc/xdg/labwc/menu.xml` | `~/.config/labwc/menu.xml` |
| Programs at the start, background | `/etc/xdg/labwc/autostart` | `~/.config/labwc/autostart` |
| Terminal | `/etc/xdg/foot/foot.ini` | `~/.config/foot/foot.ini` |
| Search | `/etc/xdg/fuzzel/fuzzel.ini` | `~/.config/fuzzel/fuzzel.ini` |
| Notifications | `/etc/xdg/mako/config` | `~/.config/mako/config` |
| Lock screen | `/etc/swaylock/config` | `~/.config/swaylock/config` |

`labwc --reconfigure` loads the settings of the windows again without logging out.
