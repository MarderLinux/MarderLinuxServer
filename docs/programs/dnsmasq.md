# dnsmasq

Small DNS and DHCP server.

```sh
sudo emperor install dnsmasq
```

dnsmasq gives names and addresses to the computers in a home network. Own settings are files in `/etc/dnsmasq.d` that end with `.conf`, for example `/etc/dnsmasq.d/home.conf`:

```
domain=home.arpa
address=/nas.home.arpa/192.168.1.60
dhcp-range=192.168.1.100,192.168.1.200,12h
dhcp-option=option:router,192.168.1.1
```

Two DHCP servers in one network disturb each other. Leave out the two lines with `dhcp` if your router does this already.

```sh
echo 'add element inet filter open_udp { 53, 67 }' | sudo tee /etc/nftables.d/dnsmasq.nft
echo 'add element inet filter open_tcp { 53 }' | sudo tee -a /etc/nftables.d/dnsmasq.nft
sudo systemctl reload nftables
sudo systemctl enable --now dnsmasq
```

All settings are explained in `/usr/share/doc/dnsmasq/example.conf`.
