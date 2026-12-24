# smartmontools

Watches the health of disks.

```sh
sudo emperor install smartmontools
```

```sh
sudo smartctl -H /dev/sda          # healthy or not
sudo smartctl -a /dev/sda          # everything
sudo smartctl -t short /dev/sda    # test for about two minutes
sudo smartctl -l selftest /dev/sda # its result
```

`smartd` watches all disks and writes problems into the log:

```sh
sudo systemctl enable --now smartd
sudo journalctl -u smartd
```
