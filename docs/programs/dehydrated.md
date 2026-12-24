# dehydrated

Gets free certificates for HTTPS from Let's Encrypt.

```sh
sudo emperor install dehydrated
```

dehydrated gets free certificates from Let's Encrypt. The domains are in `/etc/dehydrated/domains.txt`, one certificate per line:

```
example.org www.example.org
```

```sh
sudo dehydrated --register --accept-terms
sudo systemctl start dehydrated
sudo systemctl enable --now dehydrated.timer
```

The timer renews them. The web server has to serve one directory for this, see [HTTPS](../server.md#https).
