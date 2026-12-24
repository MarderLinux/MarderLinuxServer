# traceroute

Shows the way of packets to a server.

```sh
sudo emperor install traceroute
```

```sh
traceroute example.org
traceroute -n example.org      # without names, faster
sudo traceroute -T -p 443 example.org
```

Stars mean that a station does not answer. The last line of commands uses TCP, which more firewalls let through.
