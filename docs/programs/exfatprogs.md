# exfatprogs

Creates and checks exFAT on USB sticks and memory cards.

```sh
sudo emperor install exfatprogs
```

exFAT is the usual format of large USB sticks and memory cards. Windows, macOS and Linux can use it.

```sh
sudo mkfs.exfat -L STICK /dev/sdX1 # erases the partition
sudo fsck.exfat /dev/sdX1
sudo exfatlabel /dev/sdX1
```
