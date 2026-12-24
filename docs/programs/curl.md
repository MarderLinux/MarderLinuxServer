# curl

Transfers files over the network.

```sh
sudo emperor install curl
```

```sh
curl -LO https://example.org/file.zip   # save under the same name
curl -I https://example.org             # only the answer of the server
curl -sS https://example.org/data.json | jq .
```

`-L` follows when an address leads to another one.
