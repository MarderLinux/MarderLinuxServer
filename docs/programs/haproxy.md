# haproxy

Shares connections between several servers.

```sh
sudo emperor install haproxy
```

haproxy stands in front of several web servers and shares the visitors between them. The end of `/etc/haproxy/haproxy.cfg` has an example. Remove the `#` and put in your addresses:

```
frontend web
	bind :80
	default_backend servers
backend servers
	server one 192.168.1.11:80 check
	server two 192.168.1.12:80 check
```

With `check`, a server that does not answer gets no visitors.

```sh
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
sudo systemctl enable --now haproxy
```

After a change, use `sudo systemctl reload haproxy`. Connections that are open stay open.
