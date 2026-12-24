# make

Build tool.

```sh
sudo emperor install make
```

```sh
make
make -j4                           # four jobs at the same time
make clean
```

Many projects are built with `./configure`, `make` and `sudo make install`. Give them a directory of their own with `./configure --prefix=/usr/local`, so that they do not replace files of the system.
