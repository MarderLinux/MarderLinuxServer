# samba

Shares directories with Windows, Linux and macOS.

```sh
sudo emperor install samba
```

Samba shares directories with Windows, Linux and macOS. The service is called `smb`.

```sh
sudo smbpasswd -a ben          # password for the shared directories
sudo testparm -s               # check the settings
sudo systemctl enable --now smb
```

[Share a directory of this server](../server.md#share-a-directory-of-this-server) has a complete example.
