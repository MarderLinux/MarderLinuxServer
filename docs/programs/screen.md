# screen

Keeps programs running when the connection ends.

```sh
sudo emperor install screen
```

screen does the same as [tmux](tmux.md) with fewer functions.

```sh
screen -S work         # start a session
screen -ls             # list sessions
screen -r work         # come back to it
```

Leave a session with Ctrl+A and then `d`. It goes on in the background.
