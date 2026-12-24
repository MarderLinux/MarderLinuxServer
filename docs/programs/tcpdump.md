# tcpdump

Shows network packets.

```sh
sudo emperor install tcpdump
```

```sh
sudo tcpdump -i any port 53
sudo tcpdump -n host 192.168.1.50
sudo tcpdump -w trace.pcap port 80   # save for later
tcpdump -r trace.pcap
```

Stop it with Ctrl+C. A saved file may contain passwords and private data, so be careful whom you give it to.
