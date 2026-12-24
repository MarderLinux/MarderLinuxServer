# openssh

Remote login.

```sh
sudo emperor install openssh
```

`ssh` connects to other computers right away. The server is off at first:

```sh
sudo systemctl enable --now sshd
```

Port 22 is open in the firewall as soon as the package is installed. From another computer:

```sh
ssh ben@192.168.1.50
scp file.txt ben@192.168.1.50:
```

Keys instead of passwords are explained in [SSH](../server.md#ssh).
