# Profile: Entra

- **Report name:** Entra
- **Reader:** Entra admin
- **Areas:** `Authentication`, `Conditional Access`, `Identity Protection`, `Governance`, `Apps and agent identities`, `Global Secure Access`, `Devices and hybrid`, `External ID`, `Other`

## Message center

Read with the standard steps in SKILL.md (posts changed in the last 30 days, plus open deadlines).
Keep a post when **either** is true:

- A name in `services` contains "Entra".
- Its title or Summary mentions Microsoft Entra, Conditional Access, multifactor authentication, passkeys, authentication methods, self-service password reset, Global Secure Access, app registrations or consent, or ID Governance.

## Roadmap

Look ahead: this month plus the next 3. Product filter:

`(products/any(p: p eq 'Microsoft Entra'))`

## Azure Updates

`{since}` is 180 days ago, ISO 8601. Run both, then drop repeats:

1. filter: `products/any(p: p eq 'Microsoft Entra ID (formerly Azure AD)') and modified ge {since}`
2. search: `Entra`, filter: `modified ge {since}`

Keep entries about Microsoft Entra itself, and retirements that make you move something to Entra ID. Skip entries that only say an Azure service now supports Entra sign-in.

## Microsoft Learn

Fetch these pages and no others:

| What | Page |
| --- | --- |
| Microsoft Entra | https://learn.microsoft.com/entra/fundamentals/whats-new |
