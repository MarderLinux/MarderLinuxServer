# git

Version control.

```sh
sudo emperor install git
```

Tell git once who you are:

```sh
git config --global user.name "Anna Example"
git config --global user.email anna@example.org
```

The daily work:

```sh
git clone https://example.org/project.git
git status
git add file.txt
git commit -m "Describe the change"
git push
git log --oneline
```
