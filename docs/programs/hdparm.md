# hdparm

Settings and tests of disks.

```sh
sudo emperor install hdparm
```

```sh
sudo hdparm -I /dev/sda            # model and functions
sudo hdparm -t /dev/sda            # reading speed
sudo hdparm -S 120 /dev/sda        # sleep after ten minutes
```
