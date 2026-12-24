# mdadm

Manages software RAID.

```sh
sudo emperor install mdadm
```

```sh
cat /proc/mdstat                   # state of all RAID arrays
sudo mdadm --detail /dev/md0
```

[Two disks as a mirror](../server.md#two-disks-as-a-mirror) shows how to create one. If a disk is broken:

```sh
sudo mdadm /dev/md0 --fail /dev/sdb1 --remove /dev/sdb1
sudo mdadm /dev/md0 --add /dev/sdc1
```

A RAID does not replace a backup.
