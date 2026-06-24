---
name: pdf
description: Use this skill whenever the user wants to do anything with PDF files. This includes reading or extracting text/tables from PDFs, combining or merging multiple PDFs into one, splitting PDFs apart, rotating pages, adding watermarks, creating new PDFs, filling PDF forms, encrypting/decrypting PDFs, extracting images, and OCR on scanned PDFs to make them searchable. If the user mentions a .pdf file or asks to produce one, use this skill.
license: Proprietary. LICENSE.txt has complete terms
---

# PDF Processing Guide

## Quick Reference

| Task | Tool | Notes |
|------|------|-------|
| Extract text | `pdfplumber` or `pdftotext` | pdfplumber better for tables |
| Extract tables | `pdfplumber` | Use `.extract_table()` |
| Merge PDFs | `pypdf` or `qpdf` | qpdf for CLI, pypdf for Python |
| Split PDFs | `pypdf` or `qpdf` | |
| Rotate pages | `pypdf` or `qpdf` | |
| Create new PDF | `reportlab` | Full layout control |
| Add watermark | `pypdf` (page merge) | |
| Password protect | `pypdf` | `.encrypt()` |
| OCR scanned PDF | `pytesseract` + `pdf2image` | |
| Extract images | `pdfimages` (poppler) | |
| Fill forms | `pypdf` | `.update_page_form_field_values()` |

---

## Python Libraries

### pypdf — Basic Operations

```python
from pypdf import PdfReader, PdfWriter

# Read
reader = PdfReader("input.pdf")
print(len(reader.pages))
print(reader.pages[0].extract_text())

# Merge
writer = PdfWriter()
for pdf_path in ["a.pdf", "b.pdf"]:
    reader = PdfReader(pdf_path)
    for page in reader.pages:
        writer.add_page(page)
with open("merged.pdf", "wb") as f:
    writer.write(f)

# Split — extract pages 2-4
writer = PdfWriter()
reader = PdfReader("input.pdf")
for page in reader.pages[1:4]:  # 0-indexed
    writer.add_page(page)
with open("split.pdf", "wb") as f:
    writer.write(f)

# Rotate
reader = PdfReader("input.pdf")
writer = PdfWriter()
for page in reader.pages:
    page.rotate(90)
    writer.add_page(page)
with open("rotated.pdf", "wb") as f:
    writer.write(f)

# Encrypt
writer = PdfWriter()
writer.clone_reader_document_root(PdfReader("input.pdf"))
writer.encrypt("user_password", "owner_password")
with open("encrypted.pdf", "wb") as f:
    writer.write(f)
```

### pdfplumber — Text and Table Extraction

```python
import pdfplumber

# Extract text
with pdfplumber.open("input.pdf") as pdf:
    for page in pdf.pages:
        text = page.extract_text()
        print(text)

# Extract tables
with pdfplumber.open("input.pdf") as pdf:
    for page in pdf.pages:
        tables = page.extract_tables()
        for table in tables:
            for row in table:
                print(row)

# Crop a region before extracting
with pdfplumber.open("input.pdf") as pdf:
    page = pdf.pages[0]
    # Crop to bounding box (x0, top, x1, bottom)
    cropped = page.crop((0, 0, page.width, page.height / 2))
    print(cropped.extract_text())
```

### reportlab — Creating New PDFs

```python
from reportlab.lib.pagesizes import letter
from reportlab.pdfgen import canvas
from reportlab.lib import colors

c = canvas.Canvas("output.pdf", pagesize=letter)
width, height = letter

# Text
c.setFont("Helvetica", 12)
c.drawString(72, height - 72, "Hello, World!")

# Rectangle
c.setFillColor(colors.lightblue)
c.rect(72, height - 200, 200, 100, fill=True)

# New page
c.showPage()

c.save()
```

**CRITICAL — Subscripts and Superscripts in ReportLab:**
Never use Unicode subscript/superscript characters (₀₁₂₃₄₅₆₇₈₉, ⁰¹²³⁴⁵⁶⁷⁸⁹). Built-in fonts lack these glyphs and will render as blank or error. Use ReportLab's XML markup tags instead:

```python
from reportlab.platypus import Paragraph
from reportlab.lib.styles import getSampleStyleSheet

styles = getSampleStyleSheet()
# Use <sub> and <super> tags
p = Paragraph("H<sub>2</sub>O and E=mc<super>2</super>", styles['Normal'])
```

---

## Command-Line Tools

### pdftotext (poppler-utils)

```bash
# Install
apt-get install poppler-utils   # Linux
brew install poppler             # macOS

# Extract text
pdftotext input.pdf output.txt

# Extract with layout preserved
pdftotext -layout input.pdf output.txt

# Specific pages
pdftotext -f 2 -l 5 input.pdf output.txt
```

### qpdf

```bash
# Install
apt-get install qpdf
brew install qpdf

# Merge
qpdf --empty --pages a.pdf b.pdf c.pdf -- merged.pdf

# Split (extract pages 2-4, 1-indexed)
qpdf input.pdf --pages input.pdf 2-4 -- output.pdf

# Rotate all pages 90 degrees
qpdf input.pdf --rotate=+90 -- rotated.pdf

# Remove password
qpdf --password=secret --decrypt encrypted.pdf decrypted.pdf
```

### pdftk

```bash
# Install
apt-get install pdftk

# Merge
pdftk a.pdf b.pdf cat output merged.pdf

# Split
pdftk input.pdf cat 2-4 output split.pdf

# Fill form
pdftk form.pdf fill_form data.fdf output filled.pdf flatten
```

---

## Watermarks

```python
from pypdf import PdfReader, PdfWriter

watermark = PdfReader("watermark.pdf")
watermark_page = watermark.pages[0]

reader = PdfReader("input.pdf")
writer = PdfWriter()

for page in reader.pages:
    page.merge_page(watermark_page)
    writer.add_page(page)

with open("watermarked.pdf", "wb") as f:
    writer.write(f)
```

---

## OCR on Scanned PDFs

```python
from pdf2image import convert_from_path
import pytesseract

# Convert PDF pages to images
pages = convert_from_path("scanned.pdf", dpi=300)

# OCR each page
full_text = []
for page_image in pages:
    text = pytesseract.image_to_string(page_image)
    full_text.append(text)

print("\n".join(full_text))
```

---

## Extract Images

```bash
# Extract all images from PDF
pdfimages -all input.pdf output_prefix

# List images without extracting
pdfimages -list input.pdf
```

---

## Dependencies

```bash
pip install pypdf pdfplumber reportlab pdf2image pytesseract Pillow

# System tools
apt-get install poppler-utils pdftk tesseract-ocr
brew install poppler pdftk-java tesseract
```
