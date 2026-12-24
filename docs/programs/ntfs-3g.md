# ntfs-3g

Disks of Windows: check, repair and create NTFS.

```sh
sudo emperor install ntfs-3g
```

Disks of Windows are mounted by the kernel. This package checks, repairs and creates them:

```sh
sudo ntfsfix -n /dev/sdX1          # only look
sudo ntfsfix /dev/sdX1
sudo mkntfs -Q -L data /dev/sdX1   # erases the partition
```

If Windows was not shut down completely, start it once and choose **Restart**. This is better than repairing.
