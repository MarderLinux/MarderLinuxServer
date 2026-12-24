# lsof

Lists open files and connections.

```sh
sudo emperor install lsof
```

```sh
sudo lsof -i :80               # which program uses port 80
sudo lsof +D /mnt/usb          # which program still uses this directory
lsof -u ben                    # everything that this user has opened
```
