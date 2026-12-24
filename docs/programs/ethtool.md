# ethtool

Shows and changes settings of network cards.

```sh
sudo emperor install ethtool
```

```sh
sudo ethtool enp3s0            # speed and state of the cable
sudo ethtool -i enp3s0         # driver and firmware
sudo ethtool -S enp3s0         # counters, also for errors
sudo ethtool -p enp3s0 10      # let the light blink for ten seconds
```

`ip link` shows the names of your network cards.
