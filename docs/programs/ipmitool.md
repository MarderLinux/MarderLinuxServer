# ipmitool

Controls the remote management of servers.

```sh
sudo emperor install ipmitool
```

For servers with remote management such as iLO or iDRAC:

```sh
sudo ipmitool sdr                  # temperatures, fans, voltages
sudo ipmitool sel list             # events that the server has stored
sudo ipmitool chassis status
sudo ipmitool lan print            # address of the remote management
```
