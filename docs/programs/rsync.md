# rsync

Copies and synchronises files.

```sh
sudo emperor install rsync
```

Only what has changed is copied. That makes rsync good for backups.

```sh
rsync -a Pictures/ /mnt/backup/Pictures/
rsync -a --delete Pictures/ /mnt/backup/Pictures/
rsync -a Pictures/ ben@192.168.1.60:Pictures/
rsync -an --delete -v Pictures/ /mnt/backup/Pictures/   # only show what would happen
```

`--delete` removes files from the copy that no longer exist in the original. The slash at the end of the first directory matters: with it, the contents are copied, without it the directory itself.

A complete backup of a server is described in [Backup](../server.md#backup).
