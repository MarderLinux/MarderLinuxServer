# cmake

Build tool.

```sh
sudo emperor install cmake
```

```sh
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j4
sudo cmake --install build
```

Without `-DCMAKE_INSTALL_PREFIX`, the program goes to `/usr/local`.
