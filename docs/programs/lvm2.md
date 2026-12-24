# lvm2

Logical volumes that span several disks.

```sh
sudo emperor install lvm2
```

```sh
sudo pvs                           # disks
sudo vgs                           # groups of disks
sudo lvs                           # volumes
sudo lvextend -r -L +20G /dev/data/files
```

The last command makes a volume 20 GB larger, together with its file system, while it is in use. See [Volumes that can grow](../server.md#volumes-that-can-grow).
