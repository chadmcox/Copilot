# Profile: Defender

- **Report name:** Defender
- **Reader:** security admin
- **Areas:** `Defender for Office 365`, `Defender for Endpoint`, `Defender for Identity`, `Defender for Cloud Apps`, `Defender for Cloud`, `Defender XDR portal and APIs`, `Other`

## Message center

Read with the standard steps in SKILL.md (posts changed in the last 30 days, plus open deadlines).
Keep a post when **either** is true:

- A name in `services` contains "Defender".
- Its title or Summary mentions Microsoft Defender, Defender XDR, any "Defender for" product, or Advanced Hunting.

## Roadmap

Look ahead: this month plus the next 3. Product filter:

`(products/any(p: p eq 'Microsoft Defender') or products/any(p: p eq 'Microsoft 365 Defender') or products/any(p: p eq 'Microsoft Defender for Office 365'))`

## Azure Updates

`{since}` is 180 days ago, ISO 8601. Run both, then drop repeats:

1. filter: `products/any(p: p eq 'Microsoft Defender for Cloud') and modified ge {since}`
2. search: `Defender`, filter: `modified ge {since}`

Keep entries about a Microsoft Defender product.
