# flatpak

Programs from Flathub, each in a sandbox of its own.

```sh
sudo emperor install flatpak
```

Flathub has many programs that we do not package ourselves, such as Steam, Discord and Spotify. In Plasma, the app store Discover uses it too.

```sh
flatpak search spotify
flatpak install flathub com.spotify.Client
flatpak run com.spotify.Client
flatpak list --app
flatpak update
flatpak uninstall --unused
```
