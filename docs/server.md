# Running a server

> **Status: early development.** Do not use it for data you cannot lose.

This page covers the daily work on an installed system. See [install.md](install.md) for the installation.

Commands that begin with `sudo` change the system. `sudo` asks for your own password. To edit a file, use nano: save with Ctrl+O and Enter, leave with Ctrl+X.

[Programs](programs/README.md) has a short page for every important program.

Example values such as `anna` or `192.168.1.50` have to be replaced with your own.

## Updates

The package manager is called emperor. The address of the packages and the public keys are set during the installation. The packages come from [MarderLinux/packages](https://github.com/MarderLinux/packages).

To use another repository, open the settings:

```sh
sudo nano /etc/emperor/emperor.conf
```

```
channel=rolling
server=https://example.org/{channel}/{arch}
```

emperor replaces `{channel}` and `{arch}` itself. A directory on the same machine works too, for example `server=file:///srv/packages`. The public key of the repository must be in `/etc/emperor/keys` and its name must end with `.pem`.

Bring the system up to date:

```sh
sudo emperor update
sudo emperor upgrade
```

`update` only fetches the list of packages. `upgrade` shows what will change and asks before it installs anything.

After an upgrade:

- **Restart the computer after a kernel update** (package `linux`). The drivers of the running kernel are replaced by the update.
- emperor does not restart services. Restart them yourself, for example `sudo systemctl restart nginx`, or restart the computer with `sudo reboot`.
- If you changed a file in `/etc`, it stays as it is. The new version is next to it and ends with `.new`. Find such files with:

  ```sh
  sudo find /etc -name '*.new'
  ```

  Compare both with `diff OLD NEW`, take over what you need and delete the `.new` file.

### Updates by themselves

This is off at first. Turn it on, and the computer gets all updates every night between 4 and 5 o'clock:

```sh
sudo systemctl enable --now emperor-upgrade.timer
```

If the computer was off at that time, it catches up after the next start. It never restarts by itself, so the notes above still apply. See what happened:

```sh
emperor history
sudo journalctl -u emperor-upgrade
```

Turn it off again with `sudo systemctl disable --now emperor-upgrade.timer`.

### More commands

| Command | What it does |
| --- | --- |
| `emperor search TEXT` | Search names and descriptions |
| `emperor info NAME` | Show details of a package |
| `emperor list` | List installed packages |
| `sudo emperor install NAME` | Install a package with everything it needs |
| `sudo emperor remove NAME` | Remove a package |
| `sudo emperor autoremove` | Remove packages that were only installed for others and are no longer needed |
| `emperor files NAME` | List the files of a package |
| `emperor owns PATH` | Show which package a file belongs to |
| `sudo emperor check` | Compare the contents of all files with the packages |
| `emperor history` | Show what was installed, changed and removed, and when. With a name only for this package |
| `sudo emperor clean` | Delete downloaded packages, which otherwise stay on the disk |
| `sudo emperor channel stable` | Follow another channel, `rolling` or `stable` |

Options come before the command: `sudo emperor -y upgrade` does not ask.

After a change of the channel, run `update` and `upgrade`. emperor follows the channel exactly. If the other channel has an older version, it installs the older one.

`emperor check` also lists settings in `/etc` that you or the installer changed. That is normal.

## Users and sudo

The user from the installation is in the group `wheel`. Members of this group may run every command with `sudo`. The user `root` cannot log in with a password. If you need a root shell, type `sudo -i`, and `exit` to leave it.

Add a user:

```sh
sudo useradd -m -s /usr/bin/bash ben
sudo passwd ben
```

Other users cannot look into the new home directory.

Allow this user to use `sudo`. It works from the next login on:

```sh
sudo usermod -aG wheel ben
```

Take the right away again:

```sh
sudo gpasswd -d ben wheel
```

Change your own password with `passwd`.

Delete a user together with the home directory:

```sh
sudo userdel -r ben
```

Rules for `sudo` are in `/etc/sudoers.d`. Always edit them with `visudo`, which refuses files with mistakes:

```sh
sudo visudo -f /etc/sudoers.d/ben
```

## Network

The network is managed by systemd-networkd. Wired connections get an address from your router (DHCP) without any settings. See what is connected:

```sh
networkctl
ip address
```

### Find the server by its name

With Avahi, the other computers at home find the server by its name, for example `ssh ben@marder.local`. You do not need its address then.

```sh
sudo emperor install avahi
sudo systemctl enable --now avahi-daemon
sudo systemctl restart nftables
```

The name is the one from the installation. `hostnamectl` shows it, `sudo hostnamectl hostname NAME` changes it.

### A fixed address

1. Find the name of the connection in the output of `networkctl`, for example `enp1s0`.
2. Create a file:

   ```sh
   sudo mkdir -p /etc/systemd/network
   sudo nano /etc/systemd/network/20-lan.network
   ```

3. Enter your own values:

   ```
   [Match]
   Name=enp1s0

   [Network]
   Address=192.168.1.50/24
   Gateway=192.168.1.1
   DNS=192.168.1.1
   ```

   `Address` is the address of this computer with the size of the network, in most homes `/24`. `Gateway` and `DNS` are usually the address of the router. Choose an address that the router does not give to other devices.

4. Use the new settings:

   ```sh
   sudo networkctl reload
   ```

   If you are connected through SSH, the connection breaks when the address changes. Connect again with the new address.

5. Check the result:

   ```sh
   networkctl status enp1s0
   ping -c 3 192.168.1.1
   resolvectl query example.org
   ```

Only the first matching file is used, in the order of the file names. The setting for DHCP is in `/usr/lib/systemd/network/80-marder-ethernet.network`, so a name that begins with `20` comes first. Do not edit files in `/usr`, because updates replace them.

To go back to DHCP, delete your file and run `sudo networkctl reload`.

### NetworkManager

A desktop such as Plasma uses NetworkManager instead of systemd-networkd. Only one of them may manage the network. As soon as NetworkManager is turned on, systemd-networkd no longer starts:

```sh
sudo emperor install networkmanager
sudo systemctl enable NetworkManager
sudo systemctl reboot
```

Files in `/etc/systemd/network` are then ignored. Set a fixed address with `nmcli` or in the settings of the desktop. To go back, run `sudo systemctl disable NetworkManager` and restart.

## SSH

SSH lets you work on the server from another computer. It is off unless you turned it on during the installation. Root can never log in through SSH.

### Turn it on

```sh
sudo systemctl enable --now sshd
```

The firewall already allows port 22. Now connect from your own computer:

```sh
ssh anna@192.168.1.50
```

At the first connection SSH shows a fingerprint. Compare it with the one of the server:

```sh
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

### Use a key instead of a password

Do this especially when the server can be reached from the internet.

1. **On your own computer**, make a key. Skip this if you already have one:

   ```sh
   ssh-keygen -t ed25519
   ```

   The file `id_ed25519` is secret and stays there. Only `id_ed25519.pub` goes to the server.

2. **Copy the public key.** On Linux and macOS:

   ```sh
   ssh-copy-id anna@192.168.1.50
   ```

   On Windows in PowerShell:

   ```powershell
   type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh anna@192.168.1.50 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
   ```

3. **Test it.** Log in again. You are no longer asked for the password of the server. If you gave your key a passphrase, SSH asks for that.

4. **Turn off passwords, on the server.** Do this only if step 3 worked. Create the file `/etc/ssh/sshd_config.d/keys.conf`:

   ```sh
   echo 'PasswordAuthentication no' | sudo tee /etc/ssh/sshd_config.d/keys.conf
   sudo sshd -t && sudo systemctl reload sshd
   ```

   `sshd -t` checks the settings. No output means that they are fine.

5. Leave the old connection open and log in once more in a second window. If this does not work, delete `keys.conf` in the first window and run `sudo systemctl reload sshd`.

### Turn it off

```sh
sudo systemctl disable --now sshd
```

The firewall still allows port 22, but nothing answers there. To close it as well, put a `#` at the beginning of the line in `/etc/nftables.d/ssh.nft` and run `sudo systemctl reload nftables`.

### Lock out computers that guess passwords

`fail2ban` reads the journal. After five wrong passwords in ten minutes it blocks the other computer for ten minutes:

```sh
sudo emperor install fail2ban
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd
```

The last command shows who is locked out. Let someone in again with their address:

```sh
sudo fail2ban-client set sshd unbanip 192.0.2.7
```

Put your own settings into `/etc/fail2ban/jail.local`. This blocks for an hour and never blocks your own network:

```ini
[DEFAULT]
bantime = 1h
ignoreip = 127.0.0.1/8 ::1 192.168.1.0/24
```

Use them with `sudo systemctl reload fail2ban`. A key instead of a password is still the better protection.
## Firewall

The firewall blocks every new connection from outside, except ping and the ports in two lists:

| Name | Content |
| --- | --- |
| `open_tcp` | Open TCP ports, for example for web and SSH |
| `open_udp` | Open UDP ports, for example for many games |

Both are in the table `inet filter`. Connections that the server itself opens are always allowed.

Open ports with your own file in `/etc/nftables.d`. The name must end with `.nft`. For example, create `/etc/nftables.d/database.nft`:

```
add element inet filter open_tcp { 5432 }
```

An example with UDP and a range of ports:

```
add element inet filter open_udp { 27015, 30000-30010 }
```

Use the settings and look whether they were accepted:

```sh
sudo systemctl reload nftables
sudo systemctl status nftables
```

See what is open:

```sh
sudo nft list set inet filter open_tcp
sudo nft list set inet filter open_udp
```

To open a port for one network only, use a rule instead of the list:

```
add rule inet filter input ip saddr 192.168.1.0/24 tcp dport 5432 accept
```

To close a port, delete the file or the line and reload the firewall.

If one of your files has a mistake, the ports in it stay closed and the status names the file and the line. The other files still work. **Look at the status after every change**, especially when you are connected through SSH.

If the status says `failed` after a start of the computer, a reload is refused. Correct the file and use `sudo systemctl restart nftables` once. This also removes the rules of containers that root has started, `sudo podman network reload --all` brings them back.

Do not edit `/etc/nftables.conf` for this. Your own files in `/etc/nftables.d` are easier to keep during updates.

If the server is behind a router at home, the router also needs port forwarding before anybody can reach it from the internet.

## A website with nginx

1. Install and start the web server. It does not start by itself after the installation:

   ```sh
   sudo emperor install nginx
   sudo systemctl enable --now nginx
   ```

2. The firewall opens ports 80 and 443 with the file `/etc/nftables.d/nginx.nft`, which comes with nginx. Use it once:

   ```sh
   sudo systemctl reload nftables
   ```

3. Put your pages into a directory:

   ```sh
   sudo mkdir -p /srv/www/example
   echo '<h1>Hello</h1>' | sudo tee /srv/www/example/index.html
   ```

   nginx runs as the user `nginx`, so everybody must be allowed to read the files. Home directories are not a good place for them.

4. Create `/etc/nginx/conf.d/example.conf`:

   ```nginx
   server {
   	listen 80;
   	listen [::]:80;
   	server_name example.org www.example.org;
   	root /srv/www/example;
   }
   ```

5. Check and use the settings:

   ```sh
   sudo nginx -t && sudo systemctl reload nginx
   ```

nginx uses every file in `/etc/nginx/conf.d` that ends with `.conf`. The file `default.conf` answers all requests that match no `server_name`, for example when you type the address `192.168.1.50` into the browser. If you have no domain, change `root` in `default.conf` to your directory instead.

### HTTPS

`dehydrated` gets free certificates from Let's Encrypt and renews them. Your domain has to lead to this computer, and port 80 has to be reachable from the internet.

1. Install it and enter your domain. All names in one line share a certificate:

   ```sh
   sudo emperor install dehydrated
   echo 'example.org www.example.org' | sudo tee /etc/dehydrated/domains.txt
   ```

2. Let's Encrypt asks for a file on your website. Add this to the `server` block with `listen 80`:

   ```nginx
   location /.well-known/acme-challenge/ {
   	alias /var/lib/dehydrated/acme/;
   }
   ```

3. Read the [terms of Let's Encrypt](https://letsencrypt.org/repository/). If you agree, get the certificate:

   ```sh
   sudo systemctl reload nginx
   sudo dehydrated --register --accept-terms
   sudo systemctl start dehydrated
   sudo ls /var/lib/dehydrated/certs/example.org
   ```

   If the last command shows no files, look at `sudo journalctl -u dehydrated`.

4. Add a second `server` block to the file of your site:

   ```nginx
   server {
   	listen 443 ssl;
   	listen [::]:443 ssl;
   	server_name example.org www.example.org;
   	ssl_certificate /var/lib/dehydrated/certs/example.org/fullchain.pem;
   	ssl_certificate_key /var/lib/dehydrated/certs/example.org/privkey.pem;
   	root /srv/www/example;
   }
   ```

5. Check the file, use it, and renew the certificate by itself from now on:

   ```sh
   sudo nginx -t
   sudo systemctl reload nginx
   sudo systemctl enable --now dehydrated.timer
   ```

If you already have a certificate from somewhere else, enter the paths of its files instead. Protect the key with `sudo chmod 600`.

### PHP

```sh
sudo emperor install nginx php
sudo systemctl enable --now php-fpm nginx
```

nginx may use the socket of PHP already. Create `/etc/nginx/conf.d/site.conf` and replace the name and the directory. Only one file may use each name, so delete `example.conf` from above first if it has the same one:

```
server {
	listen 80;
	server_name example.org;
	root /srv/site;
	index index.php index.html;
	location ~ \.php$ {
		try_files $uri =404;
		include fastcgi_params;
		fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
		fastcgi_pass unix:/run/php/php.sock;
	}
}
```

```sh
sudo nginx -t
sudo systemctl reload nginx
```

## Databases

**PostgreSQL** creates its files at the first start:

```sh
sudo emperor install postgresql
sudo systemctl enable --now postgresql
sudo -u postgres createuser --pwprompt shop
sudo -u postgres createdb --owner=shop shop
```

**MariaDB** speaks the protocol of MySQL. It creates its files at the first start and answers only on this computer:

```sh
sudo emperor install mariadb
sudo systemctl enable --now mariadb
sudo mariadb
```

Create a database and a user for your program, with your own password:

```sql
CREATE DATABASE shop;
CREATE USER shop@localhost IDENTIFIED BY 'your password';
GRANT ALL ON shop.* TO shop@localhost;
```

Leave it with `exit`. Programs connect through `/run/mysqld/mysqld.sock`.

After an update to a new version of MariaDB, run `sudo mariadb-upgrade` once. It adapts the tables of the system.

**Valkey** keeps data in memory and speaks the protocol of Redis. It answers only on this computer:

```sh
sudo emperor install valkey
sudo systemctl enable --now valkey
valkey-cli ping
```

## Containers

Podman runs containers without a permanent service, and also for normal users:

```sh
sudo emperor install podman
sudo systemctl reload nftables
podman run --rm docker.io/library/alpine echo hello
```

A web server in the background that can be reached on port 8080:

```sh
mkdir -p ~/website
echo Hello > ~/website/index.html
podman run -d --name web -p 8080:80 -v ~/website:/usr/share/nginx/html:ro docker.io/library/nginx
podman logs web
podman stop web
```

Normal users can only use ports from 1024 on. Containers of a user stop when the user logs out. To keep them running:

```sh
sudo loginctl enable-linger NAME
```

### Start with the system

systemd starts containers that are described in a file. The directories in it must exist, Podman does not create them. Run `sudo mkdir -p /etc/containers/systemd` first, then create for example `/etc/containers/systemd/web.container`:

```
[Container]
Image=docker.io/library/nginx:stable
PublishPort=8080:80
Volume=/srv/website:/usr/share/nginx/html:ro

[Install]
WantedBy=multi-user.target
```

```sh
sudo mkdir -p /srv/website
sudo systemctl daemon-reload
sudo systemctl start web
sudo journalctl -u web
```

Files of a normal user belong in `~/.config/containers/systemd`, which you also have to create, with `systemctl --user` and `WantedBy=default.target`.

### Containers and the firewall

- **Containers of root:** a port that is published with `-p` can be reached from outside at once. `-p 127.0.0.1:8080:80` offers it only on the server itself.
- **Containers of a normal user:** the port stays closed until you open it, see [Firewall](#firewall).
- Use `systemctl reload nftables` after changes, not `restart`. A reload also brings back the rules of running containers.

New versions of an image do not come with `emperor upgrade`. Fetch them with `podman pull` and start the container again.

## Shared directories with NFS

NFS shares a directory with other Linux computers in the same network. There is no password: everybody who can use an allowed address gets in. Do not open it to the internet.

On the server, allow the addresses of your network in `/etc/exports`:

```
/srv/files 192.168.1.0/24(rw)
```

```sh
sudo emperor install nfs-utils
sudo mkdir -p /srv/files
sudo chown "$USER": /srv/files
sudo systemctl enable --now nfsv4-server
sudo exportfs -ra
```

Open port 2049 in the [firewall](#firewall) for the same addresses. Run `sudo exportfs -ra` again after every change of the file. Only NFS 4 is supported.

The owner of a directory decides who may write. NFS only knows the numbers of the users, so `id -u` must show the same number on both computers. root of another computer has no special rights.

On the other computer:

```sh
sudo emperor install nfs-utils   # on Debian and Ubuntu: sudo apt install nfs-common
sudo mkdir -p /mnt/files
sudo mount -t nfs4 192.168.1.50:/srv/files /mnt/files
```

## Shared directories of Windows and Samba

This opens a directory that another computer shares, for example a NAS:

```sh
sudo emperor install cifs-utils
sudo mkdir -p /mnt/nas
sudo mount -t cifs //192.168.1.20/files /mnt/nas -o username=you,uid=$(id -u),gid=$(id -g)
```

It asks for the password of the share. Close it with `sudo umount /mnt/nas`.

### Share a directory of this server

Windows, macOS, Linux and phones can open directories that Samba shares:

```sh
sudo emperor install samba
sudo mkdir -p /srv/files
sudo chown "$USER": /srv/files
```

Add the directory to `/etc/samba/smb.conf`, with your own name:

```
[files]
    path = /srv/files
    read only = no
    valid users = anna
```

Samba has its own passwords. The user must exist on the server already:

```sh
sudo smbpasswd -a anna
testparm -s
sudo systemctl enable --now smb
sudo systemctl reload nftables
```

`testparm` shows mistakes in the file. After later changes, use `sudo systemctl reload smb`.

In Windows, type `\\192.168.1.10\files` into the address bar of the Explorer, with the address of your server. On macOS and Linux it is `smb://192.168.1.10/files`.

The package opens port 445. Do not make it reachable from the internet. To allow only your own network, replace the line in `/etc/nftables.d/samba.nft`:

```
add rule inet filter input ip saddr 192.168.1.0/24 tcp dport 445 accept
```

The port stays open for everybody until you load the rules again:

```sh
sudo systemctl reload nftables
```

Guests without a password and the old versions 1 and 2 of the protocol are turned off. Windows 7 and older cannot connect.

## Your own name server

`bind` answers questions for names, and `dig` asks them:

```sh
sudo emperor install bind
dig example.org
```

The server itself is off. Turn it on with:

```sh
sudo systemctl enable --now named
dig @127.0.0.1 example.org
```

At first it answers only programs on the same computer. Change `listen-on` and `allow-query` in `/etc/named.conf` for your network, and open port 53 for UDP and TCP in the firewall. Never let the whole internet ask it, or it will be used for attacks on others.

For names in a home network, `dnsmasq` is easier.

## Disks

### Two disks as a mirror

With RAID 1 the server keeps running when one disk fails. It does not replace a backup. **Everything on both disks is deleted.**

```sh
sudo emperor install mdadm
lsblk -po NAME,SIZE,MODEL
sudo mdadm --create /dev/md/data --level=1 --raid-devices=2 /dev/sdb /dev/sdc
sudo mkfs.ext4 /dev/md/data
sudo mdadm --detail --scan | sudo tee -a /etc/mdadm.conf
cat /proc/mdstat
```

The last command shows the state. `[UU]` means that both disks work, `[U_]` that one is missing. A failed disk is also written to the journal: `journalctl -u mdmonitor`.

### Volumes that can grow

LVM joins disks and divides the space again. You can add space while the system is running:

```sh
sudo emperor install lvm2
sudo pvcreate /dev/sdb
sudo vgcreate data /dev/sdb
sudo lvcreate -L 100G -n files data
sudo mkfs.ext4 /dev/data/files
sudo lvextend -r -L +50G /dev/data/files
```

`pvcreate` deletes the disk. The last line adds 50 GB later, together with the file system.

## Hardware

```sh
sudo emperor install smartmontools lm-sensors ipmitool lsof
```

| Command | Shows |
| --- | --- |
| `sudo smartctl -a /dev/sda` | Health of a disk. Look at the number of reallocated sectors. |
| `sensors` | Temperatures and fans, if the drivers are loaded. `sudo sensors-detect` looks for them. |
| `sudo ipmitool sdr` | Sensors of a server with remote management, such as iLO or iDRAC |
| `sudo ipmitool sel list` | Its log, with failed power supplies and memory errors |
| `sudo lsof -i` | Programs that use the network |

## Services

Programs that run in the background are called services.

| Command | What it does |
| --- | --- |
| `systemctl status nginx` | Show whether it runs, with the last messages |
| `sudo systemctl start nginx` | Start it now |
| `sudo systemctl stop nginx` | Stop it now |
| `sudo systemctl restart nginx` | Stop and start it |
| `sudo systemctl reload nginx` | Read the settings again without a stop |
| `sudo systemctl enable --now nginx` | Start it now and at every start of the computer |
| `sudo systemctl disable --now nginx` | Stop it and do not start it any more |
| `systemctl --failed` | List services with errors |
| `systemctl list-units --type=service` | List running services |

### A service of your own

As an example, this runs a program that belongs to the user `ben`. Create `/etc/systemd/system/myapp.service`:

```
[Unit]
Description=My program
After=network-online.target
Wants=network-online.target

[Service]
User=ben
WorkingDirectory=/srv/myapp
ExecStart=/srv/myapp/myapp
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

```sh
sudo systemctl daemon-reload
sudo systemctl enable --now myapp
```

## Logs

Services write their messages to one place, the journal.

```sh
sudo journalctl -b                 # everything since the last start
sudo journalctl -b -p err          # only errors
sudo journalctl -u sshd            # one service
sudo journalctl -u nginx -f        # follow new messages, stop with Ctrl+C
sudo journalctl --since "1 hour ago"
```

In the list, the space bar goes forward and `q` ends the program.

`sudo journalctl --list-boots` shows from which starts messages exist. To be sure that they are kept after a restart, and to limit their size, run `sudo mkdir -p /etc/systemd/journald.conf.d` and create `/etc/systemd/journald.conf.d/keep.conf`:

```
[Journal]
Storage=persistent
SystemMaxUse=500M
```

```sh
sudo systemctl restart systemd-journald
sudo journalctl --flush
```

### Log files of web servers

nginx and Apache write every visit into files in `/var/log/nginx` and `/var/log/httpd`. `logrotate` starts a new file every week, compresses the old ones and keeps eight of them. It is installed together with the web servers and needs no settings.

To keep more or fewer files, change `rotate` in `/etc/logrotate.conf`. A program of your own gets its own file in `/etc/logrotate.d`.

## Backup

The tool for this is rsync. It copies only what has changed.

```sh
sudo emperor install rsync
```

What to save:

| Directory | Content |
| --- | --- |
| `/etc` | Settings |
| `/home` and `/root` | Files of the users |
| `/srv` | Your websites and other data |
| `/var/lib` | Data of services |

Stop a database before you copy its files, or use its own export. Otherwise the copy may be damaged.

### To a second disk

1. Find the disk with `lsblk -f`. A new disk needs a file system first. **This erases the disk:**

   ```sh
   sudo mkfs.ext4 -L backup /dev/sdX
   ```

2. Let the system mount it at every start. Add this line to `/etc/fstab`:

   ```
   LABEL=backup  /mnt/backup  ext4  defaults,nofail  0 2
   ```

   ```sh
   sudo mkdir -p /mnt/backup
   sudo systemctl daemon-reload
   sudo mount /mnt/backup
   ```

3. Copy:

   ```sh
   sudo rsync -aHR --numeric-ids --delete /etc /home /root /srv /var/lib /mnt/backup/
   ```

   `--delete` removes files from the backup that you deleted on the server. Older versions of a file are not kept.

### To another computer

rsync must be installed on both sides. Without `--rsync-path` or root rights on the other side, the original owners of the files are not kept, so this is best for data such as websites:

```sh
rsync -aH --delete /srv/ ben@192.168.1.60:/home/ben/backup-srv/
```

### Every day by itself

Create `/etc/systemd/system/backup.service`:

```
[Unit]
Description=Backup
ConditionPathIsMountPoint=/mnt/backup

[Service]
Type=oneshot
ExecStart=/usr/bin/rsync -aHR --numeric-ids --delete /etc /home /root /srv /var/lib /mnt/backup/
SuccessExitStatus=24
```

The condition makes sure that nothing is written when the disk is missing. The last line accepts that files disappear during the copy.

Create `/etc/systemd/system/backup.timer`:

```
[Unit]
Description=Daily backup

[Timer]
OnCalendar=daily
Persistent=true

[Install]
WantedBy=timers.target
```

```sh
sudo systemctl daemon-reload
sudo systemctl enable --now backup.timer
sudo systemctl start backup.service
systemctl list-timers
sudo journalctl -u backup
```

### Getting files back

Copy them to another place first and look at them:

```sh
sudo rsync -aH /mnt/backup/etc/nginx/ /root/nginx-from-backup/
```

Try this once before you need it.

Do not copy a whole old `/etc` over a new installation. Files such as `/etc/fstab` belong to the old disk.
