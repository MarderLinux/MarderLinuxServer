# nfs-utils

Shares directories in the network with NFS 4.

```sh
sudo emperor install nfs-utils
```

NFS shares directories between Linux computers. What is shared is in `/etc/exports`:

```
/srv/data 192.168.1.0/24(rw)
```

[Shared directories with NFS](../server.md#shared-directories-with-nfs) explains the server. On another computer:

```sh
sudo mount -t nfs4 192.168.1.50:/srv/data /mnt
```
