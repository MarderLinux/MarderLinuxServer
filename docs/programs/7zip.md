# 7zip

Packs and unpacks 7z, zip and many other archives.

```sh
sudo emperor install 7zip
```

```sh
7z a photos.7z Pictures/      # pack
7z x photos.7z                # unpack
7z l photos.zip               # show what is inside
7z a -p secret.7z notes.txt   # with a password
```

`-p` asks for the password. With `-mhe=on` the names of the files are encrypted too.
