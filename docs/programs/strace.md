# strace

Shows the system calls of a program.

```sh
sudo emperor install strace
```

strace helps when a program stops without a message. It shows which file the program looked for last.

```sh
strace -e trace=openat,execve ls
strace -f -o log.txt PROGRAM   # also its child processes, into a file
sudo strace -p 1234            # a program that is running already
```
