# Entra ID Checkup

Updated Dec 8, 2026

A read-only checkup of your Microsoft Entra tenant, with a score per area and a fix for every finding. It replaces the **Entra ID Security Review** and the **Entra ID Operations Report**, which are now two parts of one skill. Run both, or ask for one.

| Part | Based on |
| --- | --- |
| **Security** | CISA SCuBA Entra ID baseline (including BOD 25-01), CIS Microsoft 365 Foundations Benchmark v7.0.0 (Entra sections), the [Attack and Defense Playbook for Microsoft Entra](https://github.com/Cloud-Architekt/AzureAD-Attack-Defense), and Microsoft, NSA and Mandiant incident guidance |
| **Operations** | Microsoft's [Microsoft Entra operations reference guide](https://learn.microsoft.com/entra/architecture/ops-guide-intro) |

A skill reads the tenant live through the **Microsoft MCP Server for IT Admins**, so there's no script to run. The IT Admins MCP server is [global cloud only](https://learn.microsoft.com/graph/mcp-server/overview), so this doesn't run in GCC High or DoD. For PowerShell, see the [Entra ID Checkup module](https://github.com/chadmcox/Entra-ID-Check-Up).

## Run it

| Way | How |
| --- | --- |
| **Copilot Cowork** (recommended) | Set up the plugin once, activate the reader group in PIM, paste the prompt. See **[Cowork/readme.md](Cowork/readme.md)** |
| **GitHub Copilot** (VS Code) | Install the skill with one script, add the IT Admins MCP server, then ask. See **[GitHub Copilot/readme.md](GitHub%20Copilot/readme.md)** |

**Moving from the two old skills:** upload this plugin, then remove the Entra ID Security Review and Entra ID Operations Report plugins. In VS Code, delete `~/.copilot/skills/entra-id-security-review` and `entra-id-operations`.

## What it checks: security

| Area | Checks |
| --- | --- |
| **Privileged access** | Two to eight Global Administrators (CISA) and two to four (CIS). Finer-grained roles. Synced admins and cloud admins with an ImmutableID. Permanent highly privileged assignments, PIM approval, MFA on activation and alert recipients. Phishing-resistant MFA for admins and registered passkeys. Admin sessions. Admins with mailboxes. Emergency access accounts. Service principals in privileged roles, owners of privileged apps and role-assignable groups, guests with roles |
| **Authentication** | MFA and phishing-resistant MFA for everyone. Methods migration. SMS, voice and email OTP. Authenticator context, Authenticator Lite, system-preferred MFA, suspicious activity reports. FIDO2 attestation, TAP lifetime. Banned passwords, on-premises password protection, smart lockout, password expiry. MFA capable members, per-user MFA |
| **Conditional Access and risk** | Legacy authentication block and recent legacy sign-ins. Device code flow and authentication transfer. User, sign-in, service principal and agent risk. Managed devices. Protecting MFA registration and device enrollment. Token protection, sign-in frequency, locations, trusted-location MFA skips. Lockout safety. The sync account restricted to its server |
| **Applications and consent** | Users registering apps and agent blueprints. User consent, risky-app consent, group owner consent, admin consent workflow. App management policy (block secrets, secret and certificate lifetime). Secrets, long-lived credentials and credentials on service principals. App instance lock, redirect URIs. Risky delegated grants, high-privilege Graph permissions, Exchange `full_access_as_app`. Old Run As apps (CVE-2021-42306) |
| **Hybrid and federation** | Federated domains. Old sync accounts. The Entra Connect application-based authentication app's owners and secrets. Hybrid Identity Administrator. On-premises attributes in privileged dynamic groups |
| **External identities** | Guest access level, who can invite, email-verified join, cross-tenant MFA trust and inbound cross-tenant sync, inactive guests, guest access reviews |
| **Tenant and devices** | Tenant creation, group creation, BitLocker key reads, device join, device limit, local admins on join, LAPS, MFA to register devices |
| **Recent changes** | The last 30 days of the audit log for the signs the sources describe: federation changes, role assignments outside PIM, credentials and owners added to privileged apps, new Graph permissions, sync feature changes, TAPs and password resets on admins and sync accounts, Conditional Access changes |

Full rules: [security-rules.md](Cowork/plugin/skills/entra-id-checkup/references/security-rules.md). Sources and coverage tables: [guidance.md](Cowork/plugin/skills/entra-id-checkup/references/guidance.md).

## What it checks: operations

| Area | Checks |
| --- | --- |
| **Identity and access** ([guide](https://learn.microsoft.com/entra/architecture/ops-guide-iam)) | Sync has stopped or runs slower than the 30-minute delta cycle. Sync errors older than 100 days. Groups with license errors, licenses assigned directly instead of through groups. "All users" dynamic groups that include guests |
| **Authentication** ([guide](https://learn.microsoft.com/entra/architecture/ops-guide-auth)) | No MFA for everyone, admins without MFA (High), per-user MFA. Passwordless methods, phone methods, legacy MFA and SSPR policy migration. Password protection, password expiry, federated domains. App secrets and expiring credentials. Named locations, risk policies and high-risk users (P2), device and app protection grants. Legacy authentication: no block policy (High) and recent legacy sign-ins. Conditional Access hygiene: All apps plus block with no exclusions, policies assigned to people instead of groups. Consent: user consent, admin consent workflow, risky delegated grants and Graph application permissions. User settings: app registration, group creation, guest invitations |
| **Governance** ([guide](https://learn.microsoft.com/entra/architecture/ops-guide-govern)) | Fewer than two emergency access accounts (High). Five or more Global Administrators. Permanent privileged role assignments instead of PIM, synced or mailbox-enabled admin accounts, apps holding privileged roles. PIM activation without MFA or approval. Access reviews for apps, privileged roles, guests and Conditional Access exclusion groups. Inactive guests. Entitlement management |
| **Operations** ([guide](https://learn.microsoft.com/entra/architecture/ops-guide-ops)) | Active Microsoft Entra recommendations (the Identity Secure Score list), active Entra Health alerts, fewer than two technical notification contacts |

Full rules: [operations-rules.md](Cowork/plugin/skills/entra-id-checkup/references/operations-rules.md).

**Scores:** each check is an item. A passing check scores 100; a failing one loses 25 for each High, 10 for each Medium and 3 for each Low finding. An area's score is the average of its checks. Green 80+, Amber 50–79, Red under 50. A problem both parts find is reported once. Checks that need a license the tenant doesn't have are skipped and listed in the notes.

**Severities, scores and the mapping of checks to sources are this repo's choices.**

**People aren't named.** The report gives counts for users, guests and admins. Apps, policies, groups and roles are named.

## Not readable through the IT Admins MCP

These go on a manual checklist in the report: federation settings, Entra Connect sync features and version, hybrid agents and connectors, Secure Score, partner (GDAP and DAP) relationships, risky agents, and process checks such as task owners, privileged access workstations, break-glass handling, SIEM and recovery plans.

## Who runs it: Copilot Entra ID Operations Reader

Put the people who run the checkup in one group: **Copilot Entra ID Operations Reader**.

1. **Create it as a role-assignable security group, and put it under PIM.** `New-CopilotGroups.ps1` and `New-CopilotAdminPim.ps1` in the [Access Governance Guide](../Access%20Governance%20Guide/readme.md#copilot-entra-id-operations-reader) do both. The role sits on the group, so Groups Administrators and User Administrators can't change its members (only Global Administrators, Privileged Role Administrators and the group's owners can; give it no owners). People activate it for 8 hours with MFA, a reason and approval instead of holding the role all the time.
2. **Give the group Global Reader** (table below), and nothing that can make changes.
3. **Scope the Cowork plugin to the group** when you upload it: Agents > Tools > Registry > Upload > Scope users > Specific users or groups > Copilot Entra ID Operations Reader.
4. Members also need a Microsoft 365 Copilot license and Cowork access, or a GitHub Copilot plan for VS Code. The IT Admins MCP server acts as the signed-in person, so they see only what their activated role allows.

| Entra role | What the report reads with it |
| --- | --- |
| **Global Reader** | Everything the report reads: users, groups, domains, licenses, apps and their credentials, consent grants, authentication methods policy, guest invite settings, Conditional Access and named locations, sign-in logs, MFA registration, risky users, role assignments and PIM settings, access reviews, entitlement management, recommendations and health alerts |

**Why Global Reader and not a narrower set.** Microsoft documents Global Reader as the reader for the authentication methods policy and external collaboration settings, and it covers every other read too. Microsoft labels it a privileged role because it reads everything a Global Administrator can, which is why the group needs PIM with approval. Security Reader plus Reports Reader covers most of the report if you'd rather not use Global Reader; the authentication methods and guest invite checks may then be skipped. See the [Access Governance Guide](../Access%20Governance%20Guide/readme.md#copilot-entra-id-operations-reader) for the full comparison.

**Making the fixes** isn't part of the report. Use the matching admin role through its own PIM group, for the change only.

## What's in this folder

| File | What it is |
| --- | --- |
| [Cowork/](Cowork/readme.md) | Cowork setup guide, plugin, skill, rules, sources and report template |
| [GitHub Copilot/](GitHub%20Copilot/readme.md) | GitHub Copilot setup guide (VS Code), and the script that installs the skill |

The report describes your tenant's weak spots. Keep it private; the `.gitignore` here excludes the report and CSV files.

## References

- CISA SCuBA: [M365 Secure Configuration Baseline for Microsoft Entra ID](https://github.com/cisagov/ScubaGear/blob/main/PowerShell/ScubaGear/baselines/aad.md)
- CIS: [Microsoft 365 Foundations Benchmark](https://www.cisecurity.org/benchmark/microsoft_365)
- [Microsoft Entra operations reference guide](https://learn.microsoft.com/entra/architecture/ops-guide-intro)
- [Get started with the Microsoft MCP Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/get-started)
- [Microsoft Entra built-in roles: Global Reader](https://learn.microsoft.com/entra/identity/role-based-access-control/permissions-reference#global-reader)

## What's verified and what isn't

**The merged skill hasn't been run against a tenant yet** (Dec 8, 2026). Its Graph calls and rules come from the two earlier skills, which were checked on Nov 1 and Nov 2, 2026.

### Security part

Checked against the sources and a live test tenant on Nov 2, 2026.

**Tested through the IT Admins MCP:** the authorization, consent, app management, authentication methods (including the Authenticator feature settings), authentication strength, device registration and cross-tenant policies; directory settings; Conditional Access with session controls; role definitions, role assignments with `onPremisesImmutableId`, PIM policy rules with notification recipients; app registrations with owners and app instance lock; service principals with owners; role-assignable groups with owners; members' MFA capability; risky service principals; and the audit log filters for every Recent changes check. The calls that return 403 are listed above.

**From the published baselines:** CISA policy IDs and BOD 25-01 marks from the ScubaGear baseline on GitHub (Oct 29, 2026). CIS v7.0.0 numbers from Prowler's public CIS 7.0 mapping, not the CIS PDF itself; check them against your copy.

**This repo's own choices:** severities and scores, the mapping of each check to its sources and attack, adding four roles to CISA's highly privileged list, the 90-day inactivity and 30-day lookback, the high-privilege permission list, the Run As name match, and the guess at emergency access accounts.

**Not tested in a live tenant:** the federated-domain and Entra Connect application-based authentication checks (the test tenant is cloud-only), and whether Global Reader alone reads every call in every tenant.

### Operations part

Checked against Microsoft Learn and a live tenant on Nov 1, 2026.

**Tested through the IT Admins MCP:** every Graph call in the skill returned data or an empty list (not an error), including role assignment schedules, PIM policies, access reviews, recommendations, health alerts, sign-in log filters and the authentication methods policy. The calls that return 403 are listed above.

**Confirmed in Microsoft docs:** the guide's recommendations and numbers, the Graph permissions each check needs, Global Reader's reach and privileged label, and the least-privileged readers for each area.

**This repo's own choices, not Microsoft's:** severities and scores, the 90-day inactivity threshold, the "more than 30 policies" and "five or more Global Administrators" lines, the high-privilege permission list, the guess at emergency access accounts when you don't name them, and the mailbox heuristic for day-to-day admin accounts.

**Not confirmed:** whether Global Reader alone reads every call in every tenant (test it with the group activated), and whether the narrower Security Reader plus Reports Reader pair skips more than the two checks named above.
