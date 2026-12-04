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

## Microsoft Learn

Fetch these pages and no others:

| What | Page |
| --- | --- |
| Defender XDR | https://learn.microsoft.com/defender-xdr/whats-new |
| Defender for Office 365 | https://learn.microsoft.com/defender-office-365/defender-for-office-365-whats-new |
| Defender for Endpoint | https://learn.microsoft.com/defender-endpoint/whats-new-in-microsoft-defender-endpoint |
| Defender for Identity | https://learn.microsoft.com/defender-for-identity/whats-new |
| Defender for Cloud Apps | https://learn.microsoft.com/defender-cloud-apps/release-notes |

Skip routine build, platform and sensor version rows unless they retire or change something an admin
relies on.
