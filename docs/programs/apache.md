# apache

Web server with .htaccess.

```sh
sudo emperor install apache
```

The service is called `httpd`.

```sh
sudo systemctl enable --now httpd
```

The ports 80 and 443 are open in the firewall as soon as the package is installed. The pages are in `/usr/share/httpd/htdocs`. Put your own site into a directory such as `/srv/www` and describe it in a file in `/etc/httpd/conf.d`, for example `/etc/httpd/conf.d/site.conf`:

```
<VirtualHost *:80>
	ServerName example.org
	DocumentRoot /srv/www
	<Directory /srv/www>
		AllowOverride All
		Require all granted
	</Directory>
</VirtualHost>
```

`AllowOverride All` makes files called `.htaccess` work.

```sh
sudo httpd -t
sudo systemctl reload httpd
```

Only one program can use port 80, so turn off nginx first.
