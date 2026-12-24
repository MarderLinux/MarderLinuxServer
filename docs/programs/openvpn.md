# openvpn

Encrypted network between computers.

```sh
sudo emperor install openvpn
```

Most providers give you a file that ends with `.ovpn`. Copy it with the ending `.conf` and start it by its name:

```sh
sudo cp provider.ovpn /etc/openvpn/client/provider.conf
sudo systemctl start openvpn-client@provider
sudo journalctl -u openvpn-client@provider
```

`sudo systemctl enable openvpn-client@provider` connects at every start. The files of a server belong in `/etc/openvpn/server` and are started with `openvpn-server@NAME`.
