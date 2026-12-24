# nmap

Finds computers and open ports in your network.

```sh
sudo emperor install nmap
```

Scan only networks that are yours or that you are allowed to test.

```sh
nmap 192.168.1.50              # open ports of one computer
nmap -sn 192.168.1.0/24        # which computers are there
sudo nmap -sV 192.168.1.50     # which programs answer
```
