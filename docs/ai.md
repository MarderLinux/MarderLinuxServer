# Language models on your own computer

MarderLinux has two programs that run language models without the internet. They calculate with the processor and need no graphics card.

| Program | Good for |
| --- | --- |
| `ollama` | The easy way. It downloads models by name and has a chat in the terminal. |
| `llama-cpp` | One model file of your choice, with all settings. |

How much memory has to be free depends on the model. A model with 1 billion parameters needs about 2 GB, one with 4 billion about 4 GB. `free -m` shows what is available.

## Ollama

```sh
sudo emperor install ollama
sudo systemctl enable --now ollama
ollama run gemma3:1b
```

The last command downloads the model at the first start and opens a chat. `/bye` ends it. The models are in `/var/lib/ollama/models`.

## llama.cpp

Download a model that ends in `.gguf` and put it in the folder of the service:

```sh
sudo emperor install llama-cpp
sudo mkdir -p /var/lib/llama-server
sudo cp model.gguf /var/lib/llama-server/model.gguf
sudo systemctl enable --now llama-server
curl http://127.0.0.1:8080/health
```

The name of the file and the other settings are in `/etc/llama-server.conf`. After a change, type `sudo systemctl restart llama-server`. Programs that can talk to the interface of OpenAI use the address `http://127.0.0.1:8080/v1`. The package has no page for the browser.

## Use it from another computer

Both services only answer on the computer itself, because they do not ask for a password. The safe way from another computer is SSH:

```sh
ssh -L 8080:127.0.0.1:8080 USER@SERVER
```

As long as this window is open, the server answers on your computer at `http://127.0.0.1:8080`. For Ollama use the port 11434.

## Tailscale

Tailscale connects your computers through a private network, also when you are not at home. You need an account there.

```sh
sudo emperor install tailscale
sudo systemctl enable --now tailscaled
sudo tailscale up
```

The last command shows an address. Open it in a browser and log in. After that, `ssh USER@SERVER` works from your other computers with Tailscale, and so does the command with `-L` above.

The firewall still blocks every other service for the computers in your Tailscale network. To allow all of them, remove the `#` in the last line of `/etc/nftables.d/tailscale.nft` and type `sudo systemctl restart nftables tailscaled`.