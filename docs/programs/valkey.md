# valkey

Fast store for data in memory, compatible with Redis.

```sh
sudo emperor install valkey
```

```sh
sudo systemctl enable --now valkey
valkey-cli ping
valkey-cli set greeting hello
valkey-cli get greeting
```

It answers only on this computer. The settings are in `/etc/valkey/valkey.conf`. Programs that expect Redis work too, and the old commands such as `redis-cli` exist as well.
