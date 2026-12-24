# podman

Runs containers, also without root.

```sh
sudo emperor install podman
```

podman knows the same commands as docker and does not need root:

```sh
podman run --rm docker.io/library/alpine echo hello
podman run -d --name web -p 8080:80 docker.io/library/nginx
podman ps
podman logs web
podman stop web
podman rm web
```

Containers that start with the system are explained in [Containers](../server.md#containers).
