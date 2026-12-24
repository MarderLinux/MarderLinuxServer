# btrfs-progs

Tools for Btrfs file systems.

```sh
sudo emperor install btrfs-progs
```

```sh
sudo btrfs filesystem usage /srv
sudo btrfs subvolume list /srv
sudo btrfs subvolume snapshot -r /srv /srv/snapshot-1
sudo btrfs scrub start /srv        # read everything and check it
sudo btrfs scrub status /srv
```
