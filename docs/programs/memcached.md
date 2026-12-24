# memcached

Data store in memory for websites.

```sh
sudo emperor install memcached
```

```sh
sudo systemctl enable --now memcached
```

It answers only on this computer at port 11211 and uses up to 64 MB. To change this, write `/etc/memcached.conf`:

```
OPTIONS="-l 127.0.0.1,::1 -m 256 -c 1024"
```

`-m` is the memory in MB. Restart it with `sudo systemctl restart memcached`. All data is gone after a restart.
