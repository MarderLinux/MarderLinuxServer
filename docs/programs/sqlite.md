# sqlite

Small SQL database.

```sh
sudo emperor install sqlite
```

The command is called `sqlite3`. A database is one file, a server is not needed.

```sh
sqlite3 test.db "create table people (name text, age int)"
sqlite3 test.db "insert into people values ('Anna', 30)"
sqlite3 -header -column test.db "select * from people"
sqlite3 test.db ".backup copy.db"
```

`sqlite3 test.db` without a command opens a prompt. `.tables` lists the tables, `.quit` leaves it.
