---
name: project-status-dashboard
description: Use when I ask for a status view across several projects. Builds a table of owner, stage, risks, next milestone and last update.
---

# Project status dashboard

## Inputs
- Projects to include
- Where updates live (Planner, SharePoint list, mail)

## Steps
1. For each project, read the latest updates from the named sources.
2. Fill: project, owner, stage, status (on track, at risk, blocked), top risk, next milestone and date, last update date.
3. Mark any project with no update in 14 days as stale.
4. Save as an Excel sheet and show the three most at-risk projects in chat.

## Rules
- Status must come from a source, not from you.
- Say "no update found" instead of guessing.
- Cite sources. Mark anything inferred as "to confirm".
- Cowork asks for approval before it sends or schedules. Keep that on.
