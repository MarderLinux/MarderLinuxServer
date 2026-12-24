# parted

Changes the partitions of a disk.

```sh
sudo emperor install parted
```

```sh
sudo parted -l                     # all disks and partitions
lsblk
```

This creates one partition over a whole new disk. **It erases the disk**, so check the name twice:

```sh
sudo parted /dev/sdX mklabel gpt mkpart data ext4 1MiB 100%
sudo mkfs.ext4 -L data /dev/sdX1
```
