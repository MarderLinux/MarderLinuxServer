# poppler

Shows PDF files.

```sh
sudo emperor install poppler
```

```sh
pdftotext invoice.pdf              # text into invoice.txt
pdftoppm -png -r 150 plan.pdf page # one picture per page
pdfimages -all brochure.pdf image  # the pictures inside
pdfinfo invoice.pdf
```
