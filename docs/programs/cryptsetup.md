# cryptsetup

Encrypts disks with LUKS.

```sh
sudo emperor install cryptsetup
```

Encrypt a USB stick or a second disk. **The first command erases it**, so check the name twice:

```sh
sudo cryptsetup luksFormat /dev/sdX1
sudo cryptsetup open /dev/sdX1 secret
sudo mkfs.ext4 /dev/mapper/secret
sudo mount /dev/mapper/secret /mnt
```

When you are done:

```sh
sudo umount /mnt
sudo cryptsetup close secret
```

Nobody can open the disk without the passphrase, not even you. For the disk of the system, choose encryption in the installer.
