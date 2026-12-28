# ntfs-3g

Disks of Windows: check, repair and create NTFS.

```sh
sudo emperor install ntfs-3g
```

The kernel mounts these disks by itself. This package is only for:

```sh
sudo ntfsfix -n /dev/sdX1          # only look
sudo ntfsfix /dev/sdX1
sudo mkntfs -Q -L data /dev/sdX1   # erases the partition
```

If Windows was not shut down completely, start it once and choose **Restart**. This is better than repairing.
