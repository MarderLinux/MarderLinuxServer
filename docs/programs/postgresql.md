# postgresql

Database server.

```sh
sudo emperor install postgresql
```

[Databases](../server.md#databases) explains the first start. Then these commands help every day:

```sh
sudo -u postgres createuser ben
sudo -u postgres createdb -O ben shop
psql shop
pg_dump shop > shop.sql        # backup
```

In `psql`, `\dt` lists the tables, `\q` leaves it.
