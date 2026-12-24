# jq

Reads and changes JSON.

```sh
sudo emperor install jq
```

```sh
jq . data.json                 # easy to read, with colors
jq .name data.json             # one field
jq '.items[].id' data.json     # one field of every entry
ip -j address | jq -r '.[].ifname'
```

`-r` leaves out the quotes.
