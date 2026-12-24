# qpdf

Changes and checks PDF files.

```sh
sudo emperor install qpdf
```

```sh
qpdf --empty --pages one.pdf two.pdf -- both.pdf       # put together
qpdf in.pdf --pages . 1-3 -- first.pdf                 # only the pages 1 to 3
qpdf in.pdf out.pdf --rotate=+90:1                     # turn page 1
qpdf --decrypt --password=SECRET in.pdf open.pdf       # remove a password that you know
```
