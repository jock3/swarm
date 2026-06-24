---
name: xlsx
description: Use this skill for any spreadsheet file operation — opening, reading, editing, or fixing .xlsx, .xlsm, .csv, or .tsv files. Triggers for tasks like adding columns, computing formulas, formatting, charting, cleaning messy data, creating new spreadsheets from scratch, or converting between tabular file formats. Also use when cleaning or restructuring messy tabular data (malformed rows, misplaced headers, junk data) into proper spreadsheets. The deliverable must be a spreadsheet file.
license: Proprietary. LICENSE.txt has complete terms
---

# XLSX Processing Guide

## Requirements for All Excel Files

- **Professional font:** Arial or Times New Roman unless user specifies otherwise
- **Zero formula errors:** Every Excel model must have zero #REF!, #DIV/0!, #VALUE!, #N/A, #NAME? errors
- **Preserve existing templates:** When modifying files, match existing format, style, and conventions exactly. Template conventions override these guidelines.

---

## Critical Rule: Use Formulas, Not Hardcoded Values

**WRONG:** Calculate values in Python and hardcode results into cells.

**CORRECT:** Use Excel formulas (`=SUM(B2:B9)`, `=(C4-C2)/C2`, `=AVERAGE(D2:D19)`) so spreadsheets recalculate when source data changes.

---

## Financial Model Standards

### Color Coding

| Color | RGB | Use For |
|-------|-----|---------|
| Blue | 0, 0, 255 | Hardcoded inputs — user-changeable numbers |
| Black | 0, 0, 0 | All formulas and calculations |
| Green | 0, 128, 0 | Links from other worksheets in same workbook |
| Red | 255, 0, 0 | External links to other files |
| Yellow background | 255, 255, 0 | Key assumptions needing attention |

### Number Formatting

- **Years:** Text strings ("2024" not "2,024")
- **Currency:** `$#,##0` with units in headers ("Revenue ($mm)")
- **Zeros:** Format as "-", including percentages
- **Percentages:** Default to `0.0%` (one decimal)
- **Multiples:** `0.0x` for EV/EBITDA, P/E
- **Negative numbers:** Parentheses `(123)` not minus `-123`

### Formula Construction

- Place all assumptions in separate cells; use cell references instead of hardcoded values
- Example: `=B5*(1+$B$6)` instead of `=B5*1.05`
- Comment hardcodes: "Source: [System/Document], [Date], [Reference]"
- Verify no circular references
- Test with edge cases (zero, negative, large values)

---

## Data Analysis with pandas

```python
import pandas as pd

# Read
df = pd.read_excel('file.xlsx')
all_sheets = pd.read_excel('file.xlsx', sheet_name=None)

# Analyze
df.head()
df.info()
df.describe()

# Write
df.to_excel('output.xlsx', index=False)

# Specific options
df = pd.read_excel('file.xlsx',
    dtype={'id': str},
    usecols=['A', 'C', 'E'],
    parse_dates=['date_column']
)
```

---

## Creating New Files with openpyxl

```python
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side

wb = Workbook()
ws = wb.active
ws.title = "Data"

# Values
ws['A1'] = 'Revenue'
ws['B1'] = 1000000
ws['B2'] = '=B1*1.1'  # Formula, not hardcoded

# Styling
ws['A1'].font = Font(bold=True, color='000000', name='Arial', size=11)
ws['A1'].fill = PatternFill('solid', start_color='FFFF00')
ws['A1'].alignment = Alignment(horizontal='left')

# Column width
ws.column_dimensions['A'].width = 20

# Border
thin = Side(style='thin')
ws['A1'].border = Border(bottom=thin)

wb.save('output.xlsx')
```

---

## Editing Existing Files with openpyxl

```python
from openpyxl import load_workbook

wb = load_workbook('existing.xlsx')
ws = wb.active

# Edit
ws['A1'] = 'New Value'
ws.insert_rows(2)
ws.delete_cols(3)

# New sheet
new_sheet = wb.create_sheet('Summary')

# Note: load with data_only=True to read calculated values (not formulas)
# WARNING: Saving with data_only=True permanently replaces formulas with values
wb_values = load_workbook('existing.xlsx', data_only=True)

wb.save('modified.xlsx')
```

---

## Formula Recalculation

After creating or modifying files with formulas, recalculate with LibreOffice:

```bash
python scripts/recalc.py output.xlsx 30
```

The script:
- Sets up LibreOffice macro on first run
- Recalculates all formulas in all sheets
- Scans all cells for Excel errors
- Returns JSON with error locations and counts

```json
{
  "status": "success",
  "total_errors": 0,
  "total_formulas": 42,
  "error_summary": {}
}
```

If `status` is `"errors_found"`, fix each error listed in `error_summary` before delivering.

---

## Formula Verification Checklist

- [ ] Test 2-3 sample references for correct values
- [ ] Confirm Excel columns match (column 64 = BL)
- [ ] Remember Excel rows are 1-indexed (DataFrame row 5 = Excel row 6)
- [ ] Check for null values with `pd.notna()` before division
- [ ] Verify all cell references exist (#REF!)
- [ ] Check denominators before division (#DIV/0!)
- [ ] Use correct cross-sheet reference format (`Sheet1!A1`)
- [ ] Test formulas on 2-3 cells before applying broadly

---

## Library Selection

| Library | Best For |
|---------|----------|
| **pandas** | Data analysis, bulk operations, simple data export |
| **openpyxl** | Complex formatting, formulas, Excel-specific features |

**openpyxl notes:**
- Cell indices are 1-based (row=1, col=1 = A1)
- For large files: `read_only=True` for reading, `write_only=True` for writing
- `data_only=True` reads values but permanently loses formulas on save

---

## Code Style

- Write minimal, concise code without unnecessary comments
- Avoid verbose variable names and redundant operations
- No unnecessary print statements
- Add cell comments for complex formulas or important assumptions
- Document data sources for hardcoded values
