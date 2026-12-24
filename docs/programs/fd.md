# fd

Finds files, simpler than find.

```sh
sudo emperor install fd
```

```sh
fd invoice             # names that contain this word
fd -e pdf              # all files that end with .pdf
fd -e jpg . /home/ben/Pictures
fd -H config           # also hidden files
```

fd leaves out hidden files and everything that a `.gitignore` names. `-H` and `-I` include them.
