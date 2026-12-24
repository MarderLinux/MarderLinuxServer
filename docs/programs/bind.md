# bind

Name server, and dig to ask name servers.

```sh
sudo emperor install bind
```

The package contains the name server `named` and the tools `dig`, `host` and `nslookup`. To ask a name server you do not have to turn on anything:

```sh
dig example.org
dig +short example.org AAAA
dig @1.1.1.1 example.org       # ask a certain server
dig -x 192.0.2.10              # name of an address
```

[Your own name server](../server.md#your-own-name-server) explains the server.
