# nginx

Web server.

```sh
sudo emperor install nginx
```

```sh
sudo systemctl enable --now nginx
```

The ports 80 and 443 are open in the firewall as soon as the package is installed. After every change of the settings:

```sh
sudo nginx -t
sudo systemctl reload nginx
```

[A website with nginx](../server.md#a-website-with-nginx) shows the whole way to your own page with HTTPS and PHP.
