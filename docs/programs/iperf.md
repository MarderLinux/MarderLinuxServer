# iperf

Measures the speed of a network.

```sh
sudo emperor install iperf
```

The command is called `iperf3`. It needs two computers. On the first one:

```sh
iperf3 -s
```

Its firewall has to allow port 5201 as described in [Firewall](../server.md#firewall). On the second one, with the address of the first:

```sh
iperf3 -c 192.168.1.50
iperf3 -c 192.168.1.50 -R      # the other direction
```
