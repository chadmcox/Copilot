---
name: data-cleanup-rules
description: Use when I ask you to tidy an Excel sheet. Trims spaces, fixes dates, flags duplicates and lists every change instead of overwriting.
---

# Data cleanup rules

## Inputs
- The workbook
- Columns that must be unique

## Steps
1. Work on a copy.
2. Profile the data: blanks, duplicates, mixed types, odd dates, trailing spaces.
3. Fix safe issues (spaces, date formats, case). List risky ones (duplicates, outliers) without changing them.
4. Add a Changes sheet: row, column, before, after, reason.
5. Save the copy in OneDrive.

## Rules
- Never overwrite the original.
- Never delete a row.
- Cite sources. Mark anything inferred as "to confirm".
- Cowork asks for approval before it sends or schedules. Keep that on.
