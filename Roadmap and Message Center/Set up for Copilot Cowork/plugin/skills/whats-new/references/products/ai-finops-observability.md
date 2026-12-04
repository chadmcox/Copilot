# Profile: AI FinOps and Observability

- **Report name:** AI FinOps and Observability
- **Reader:** admin who owns AI cost and monitoring
- **Areas:** `Pricing and billing`, `Credits and spending limits`, `Cost reporting`, `Usage and adoption analytics`, `Agent monitoring`, `Audit and logs`, `Other`

## Message center

**Don't use the 30-day list.** Search inside the posts. This returns every current post that matches,
whatever its age. Page with `$skip=100` until you have `@odata.count`.

Cost:

`GET /beta/admin/serviceAnnouncement/messages?$count=true&$filter=contains(body/content,'FinOps') or contains(body/content,'Copilot Credit') or contains(body/content,'usage-based billing') or contains(body/content,'pay-as-you-go') or contains(body/content,'cost management') or contains(body/content,'cost control') or contains(body/content,'spending') or contains(body/content,'consumption') or contains(body/content,'metered') or contains(body/content,'credit pool')&$select=id,title,services,category,isMajorChange,actionRequiredByDateTime,lastModifiedDateTime,details&$top=100`

Observability:

`GET /beta/admin/serviceAnnouncement/messages?$count=true&$filter=contains(body/content,'observability') or contains(body/content,'telemetry') or contains(body/content,'usage report') or contains(body/content,'usage insights') or contains(body/content,'activity log') or contains(body/content,'audit log') or contains(body/content,'UnifiedAuditLog') or contains(body/content,'Copilot Analytics') or contains(body/content,'Copilot Dashboard') or contains(body/content,'agent usage')&$select=id,title,services,category,isMajorChange,actionRequiredByDateTime,lastModifiedDateTime,details&$top=100`

Drop repeats between the two, then read the bodies of the rest, up to 8 per call. Keep a post only when
**both** are true:

- It is about AI: Copilot, Cowork, Autopilot, agents, Copilot Studio, Agent 365, Work IQ, Foundry or AI
  models. An audit or reporting API change that affects how AI activity is monitored counts too.
- It changes cost, billing, credits or limits, or how usage is measured, monitored or audited. A passing
  mention such as "no change to billing" doesn't count.

List the IDs of dropped pay-as-you-go posts that aren't about AI in `notes`.

If a search returns an error, list posts as in SKILL.md, filter on title and Summary, and say in
`notes` that post bodies were not searched.

## Roadmap

`{since}` is 3 months ago, `YYYY-MM`. Run one call per search word (`cost`, `credit`, `billing`,
`usage`, `analytics`, `monitor`, `audit`, `observability`), each with this filter. Both spellings of the
admin center are in use.

`(products/any(p: p eq 'Microsoft Copilot (Microsoft 365)') or products/any(p: p eq 'Microsoft Copilot Studio') or products/any(p: p eq 'Work IQ') or products/any(p: p eq 'Microsoft Viva') or products/any(p: p eq 'Microsoft Purview') or products/any(p: p eq 'Microsoft Power Platform governance and administration') or products/any(p: p eq 'Microsoft 365 admin center') or products/any(p: p eq 'Microsoft 365 Admin Center')) and (status eq 'In development' or status eq 'Rolling out') and cloudInstances/any(ci: ci eq '{cloud}') and (generalAvailabilityDate ge '{since}' or previewAvailabilityDate ge '{since}')`

The search can match descriptions, so drop repeats and keep only entries that pass the two tests above.

## Azure Updates

`{since}` is 180 days ago, ISO 8601. One call per search word (`cost`, `billing`, `token`,
`observability`, `tracing`, `monitor`), each with this filter, then drop repeats:

`productCategories/any(pc: pc eq 'AI + machine learning') and modified ge {since}`

## Microsoft Learn

Fetch these pages and no others:

| What | Page |
| --- | --- |
| Microsoft 365 Copilot release notes | https://learn.microsoft.com/microsoft-365/copilot/release-notes |
| Copilot Cowork | https://learn.microsoft.com/copilot/cowork/whats-new |
| Copilot Studio | https://learn.microsoft.com/microsoft-copilot-studio/whats-new |

Keep only entries that pass the two tests under Message center.

## Extra rules

- A change that can create new charges and is on by default, or has no action statement, is `check`.
- Set the `Extra cost` flag on anything that can add charges, and list those first in the chat summary.
- This report shows announced changes, not the tenant's actual spend. Say so if asked about spend.
