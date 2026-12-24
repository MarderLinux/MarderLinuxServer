# xfsprogs

Tools for XFS file systems.

```sh
sudo emperor install xfsprogs
```

```sh
sudo mkfs.xfs -L data /dev/sdX1    # erases the partition
sudo xfs_growfs /srv               # use the new size of the partition
sudo xfs_repair -n /dev/sdX1       # only look for errors
```

An XFS file system can grow, but not shrink.
