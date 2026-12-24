# php

Language for web pages.

```sh
sudo emperor install php
```

```sh
php -v
php -r 'echo date("Y-m-d"), "\n";'
php -S localhost:8000          # small web server for trying things out
```

For real websites the service `php-fpm` works together with nginx, see [PHP](../server.md#php). Own settings are files in `/etc/php/conf.d`.
