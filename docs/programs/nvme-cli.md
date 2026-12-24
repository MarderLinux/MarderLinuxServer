# nvme-cli

State, updates and settings of NVMe disks.

```sh
sudo emperor install nvme-cli
```

```sh
sudo nvme list
sudo nvme smart-log /dev/nvme0     # temperature, wear, errors
sudo nvme id-ctrl /dev/nvme0 | less
```

`percentage_used` shows how much of its planned life the disk has used up. Commands such as `format` and `sanitize` erase the disk without asking twice.
