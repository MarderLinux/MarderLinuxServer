# socat

Connects two data streams.

```sh
sudo emperor install socat
```

```sh
socat - TCP:example.org:80                       # talk to a port by hand
socat TCP-LISTEN:8080,fork TCP:192.168.1.60:80   # pass a port on to another computer
sudo socat - UNIX-CONNECT:/run/haproxy/admin.sock
```
