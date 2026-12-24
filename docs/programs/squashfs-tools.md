# squashfs-tools

Packs directories into compressed read-only images.

```sh
sudo emperor install squashfs-tools
```

```sh
mksquashfs Pictures/ pictures.sqfs -comp zstd
unsquashfs -l pictures.sqfs        # show what is inside
unsquashfs -d copy pictures.sqfs   # unpack
sudo mount pictures.sqfs /mnt      # use it without unpacking
```
