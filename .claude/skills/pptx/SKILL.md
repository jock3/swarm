---
name: pptx
description: Use this skill any time a .pptx file is involved in any way — as input, output, or both. This includes creating slide decks, pitch decks, or presentations; reading, parsing, or extracting text from any .pptx file (even if the extracted content will be used elsewhere, like in an email or summary); editing, modifying, or updating existing presentations; combining or splitting slide files; working with templates, layouts, speaker notes, or comments. Trigger whenever the user mentions "deck," "slides," "presentation," or references a .pptx filename, regardless of what they plan to do with the content afterward. If a .pptx file needs to be opened, created, or touched, use this skill.
license: Proprietary. LICENSE.txt has complete terms
---

# PPTX Processing Guide

## Quick Reference

| Task | Command |
|------|---------|
| Extract text | `python -m markitdown presentation.pptx` |
| Visual preview | `python scripts/thumbnail.py presentation.pptx` |
| Access XML | `python scripts/office/unpack.py presentation.pptx unpacked/` |

---

## Workflow

### Reading an Existing Presentation

```bash
# Extract all text content
python -m markitdown presentation.pptx

# Check for placeholder text or issues
python -m markitdown presentation.pptx | grep -iE "xxxx|lorem|ipsum|this.*(page|slide).*layout"
```

### Editing an Existing Presentation

1. **Analyze** the template visually using `thumbnail.py`
2. **Unpack** the slides to access XML:
   ```bash
   python scripts/office/unpack.py presentation.pptx unpacked/
   ```
3. **Edit** XML files in `unpacked/ppt/slides/`
4. **Repack:**
   ```bash
   python scripts/office/pack.py unpacked/ output.pptx --original presentation.pptx
   ```

### Creating a New Presentation

Use **pptxgenjs** when no template exists:

```bash
npm install -g pptxgenjs
```

```javascript
const pptx = require("pptxgenjs");
const pres = new pptx();

const slide = pres.addSlide();

// Title
slide.addText("Slide Title", {
  x: 0.5, y: 0.5, w: 9, h: 1.2,
  fontSize: 36, bold: true, color: "1a1a1a"
});

// Body text
slide.addText("Body content here", {
  x: 0.5, y: 2, w: 9, h: 4,
  fontSize: 18, color: "333333"
});

// Image
slide.addImage({ path: "image.png", x: 5, y: 2, w: 4, h: 3 });

pres.writeFile({ fileName: "output.pptx" });
```

---

## Design Principles

### Color Strategy

Select palettes reflecting your topic's identity. One color should dominate (60-70% visual weight), with 1-2 supporting tones and one sharp accent.

**Curated Palettes:**

| Name | Colors |
|------|--------|
| Midnight Executive | Navy, ice blue, white |
| Forest & Moss | Forest green, moss, cream |
| Coral Energy | Coral, gold, navy |
| Warm Terracotta | Terracotta, sand, sage |
| Ocean Gradient | Deep blue, teal, midnight |
| Charcoal Minimal | Charcoal, off-white, black |
| Teal Trust | Teal, seafoam, mint |
| Berry & Cream | Berry, dusty rose, cream |
| Sage Calm | Sage, eucalyptus, slate |
| Cherry Bold | Cherry, off-white, navy |

### Every Slide Needs Visuals

Every slide requires visual content — images, charts, icons, or shapes. Avoid text-only layouts.

Layout options:
- Two-column (text + image)
- Icon + text rows
- Grid layouts
- Half-bleed image with content overlay

### Typography

| Header Font | Body Font |
|-------------|-----------|
| Georgia | Calibri |
| Arial Black | Arial |
| Calibri | Calibri Light |
| Cambria | Calibri |
| Trebuchet MS | Calibri |

**Sizing:**
- Slide titles: 36-44pt bold
- Section headers: 20-24pt bold
- Body text: 14-16pt
- Captions: 10-12pt muted

### Spacing
- Minimum 0.5" margins
- 0.3-0.5" between content blocks
- Prioritize breathing room

---

## Critical Mistakes to Avoid

- **Don't repeat the same layout** across slides
- Left-align body text; center only titles
- Maintain dramatic size contrast between elements
- Avoid generic color defaults (blue gradient on white = boring)
- **Never use accent lines under titles** — these are a hallmark of AI-generated slides
- Don't forget text box padding
- Avoid low-contrast elements

---

## Quality Assurance

### Content Verification

```bash
# Check all text is correct
python -m markitdown output.pptx

# Check for leftover placeholder text
python -m markitdown output.pptx | grep -iE "xxxx|lorem|ipsum|this.*(page|slide).*layout"
```

### Visual Inspection

```bash
# Convert to images for visual review
python scripts/office/soffice.py --headless --convert-to pdf output.pptx
pdftoppm -jpeg -r 150 output.pdf slide
```

Inspect for: overlapping elements, text overflow, misaligned lines, low contrast, insufficient margins, uneven spacing.

### Verification Loop

Generate → Convert to images → Inspect → Document issues → Fix → Re-verify → Repeat until clean.

---

## Dependencies

```bash
pip install "markitdown[pptx]" Pillow
npm install -g pptxgenjs

# System tools
apt-get install libreoffice poppler-utils
brew install --cask libreoffice && brew install poppler
```
