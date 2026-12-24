# cifs-utils

Mounts shared directories of Windows and Samba.

```sh
sudo emperor install cifs-utils
```

Mount a shared directory of Windows, a NAS or [Samba](samba.md):

```sh
sudo mkdir -p /mnt/nas
sudo mount -t cifs //192.168.1.60/photos /mnt/nas -o username=ben,uid=ben
sudo umount /mnt/nas
```

It asks for the password. `uid=ben` makes the files belong to your user.
