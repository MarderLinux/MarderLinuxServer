# tmux

Several terminals in one window.

```sh
sudo emperor install tmux
```

A session goes on when the connection ends. That is useful for long work over SSH.

```sh
tmux new -s work       # start a session
tmux ls                # list sessions
tmux attach -t work    # come back to it
```

All keys begin with Ctrl+B:

| Keys | Action |
| --- | --- |
| Ctrl+B, then `d` | Leave the session, it goes on |
| Ctrl+B, then `%` | Split into left and right |
| Ctrl+B, then `"` | Split into top and bottom |
| Ctrl+B, then an arrow key | Go to another part |
| Ctrl+B, then `c` | New window |
