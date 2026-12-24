# zsh

Shell with good completion.

```sh
sudo emperor install zsh
```

Try it first, then make it your shell:

```sh
zsh
sudo usermod -s /usr/bin/zsh ben
```

The change works from the next login on. At the first start, zsh asks a few questions and writes your answers to `~/.zshrc`. For the completion with the Tab key, that file needs these lines:

```
autoload -Uz compinit
compinit
```

To go back, type `sudo usermod -s /usr/bin/bash ben`.
