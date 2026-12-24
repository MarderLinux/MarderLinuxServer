# fail2ban

Locks out computers that guess passwords.

```sh
sudo emperor install fail2ban
```

```sh
sudo systemctl enable --now fail2ban
sudo fail2ban-client status
sudo fail2ban-client status sshd
sudo fail2ban-client set sshd unbanip 192.0.2.7
```

SSH is protected at once. Own settings belong in `/etc/fail2ban/jail.local`, see [Lock out computers that guess passwords](../server.md#lock-out-computers-that-guess-passwords).
