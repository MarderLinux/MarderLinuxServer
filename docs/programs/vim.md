# vim

Text editor.

```sh
sudo emperor install vim
```

vim starts in a mode for commands. Press `i` to write and Esc to go back.

| Keys | Action |
| --- | --- |
| `:w` | Save |
| `:q` | Leave |
| `:q!` | Leave without saving |
| `dd` | Delete a line |
| `u` | Undo |
| `/word` | Search |

```sh
vim notes.txt
vimdiff old.txt new.txt
```

Your own settings belong in `~/.vimrc`, for example `set number` for line numbers.
