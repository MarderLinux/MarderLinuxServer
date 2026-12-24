# mtr

Shows every step to a server and its delay.

```sh
sudo emperor install mtr
```

mtr asks every station on the way to a server again and again. The column `Loss%` shows where packets get lost.

```sh
mtr example.org
mtr -rwc 50 example.org        # a report after 50 rounds
```

Loss at one station in the middle does not matter if the stations after it have none.
