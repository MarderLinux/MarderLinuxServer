# wireguard-tools

Fast and simple VPN.

```sh
sudo emperor install wireguard-tools
```

WireGuard connects computers through an encrypted tunnel. Every computer has a pair of keys:

```sh
wg genkey | tee private.key | wg pubkey > public.key
```

On the server, write `/etc/wireguard/wg0.conf` as root:

```
[Interface]
Address = 10.0.0.1/24
ListenPort = 51820
PrivateKey = PRIVATE KEY OF THE SERVER

[Peer]
PublicKey = PUBLIC KEY OF THE OTHER COMPUTER
AllowedIPs = 10.0.0.2/32
```

Open the port and start the tunnel:

```sh
echo 'add element inet filter open_udp { 51820 }' | sudo tee /etc/nftables.d/wireguard.nft
sudo systemctl reload nftables
sudo systemctl enable --now wg-quick@wg0
sudo wg
```

On the other computer the file has `Address = 10.0.0.2/24`, its own private key, and the server as its peer, with `Endpoint = ADDRESS:51820`. Only root may read these files: `sudo chmod 600 /etc/wireguard/wg0.conf`.
