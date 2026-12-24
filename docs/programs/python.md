# python

Programming language.

```sh
sudo emperor install python
```

```sh
python3
python3 program.py
python3 -m http.server 8000        # share this directory in the browser
```

Install packages from PyPI into an environment of their own, not into the system:

```sh
python3 -m venv env
. env/bin/activate
pip install requests
```

`deactivate` leaves the environment.
