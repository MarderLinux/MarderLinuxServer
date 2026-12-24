# logrotate

Keeps log files from filling the disk.

```sh
sudo emperor install logrotate
```

logrotate starts new log files every week and deletes old ones. It runs by itself. Your own program gets a file in `/etc/logrotate.d`, for example `/etc/logrotate.d/shop`:

```
/var/log/shop/*.log {
	weekly
	rotate 4
	copytruncate
}
```

```sh
sudo logrotate -d /etc/logrotate.conf      # only show what would happen
```
