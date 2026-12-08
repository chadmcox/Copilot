---
name: action-item-extraction
description: Use when I paste notes or point you at a meeting, thread or document and ask for action items. Returns a clean list with owner and date.
---

# Action item extraction

## Inputs
- The notes, transcript or thread

## Steps
1. Read the source in full.
2. List each action as: task, owner, due date, source line.
3. Items without an owner or date go in a second list called "Needs an owner or date".
4. Merge duplicates. Keep the clearest wording.
5. Offer to save the list as an Excel sheet or a Planner plan. Do nothing until I say yes.

## Rules
- Only list actions someone agreed to or was asked to do.
- Do not assign owners yourself.
- Cite sources. Mark anything inferred as "to confirm".
- Cowork asks for approval before it sends or schedules. Keep that on.
