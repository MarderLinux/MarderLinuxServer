# ripgrep

Searches text in many files, very fast.

```sh
sudo emperor install ripgrep
```

The command is called `rg`.

```sh
rg error               # in all files below this directory
rg -i error            # upper and lower case do not matter
rg -l error            # only the names of the files
rg -C 2 error log.txt  # with two lines before and after
```
