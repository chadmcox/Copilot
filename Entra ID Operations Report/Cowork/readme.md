# Run the Entra ID operations report in Copilot Cowork

Ask **Microsoft Copilot Cowork** to check your Microsoft Entra tenant against Microsoft's [Microsoft Entra operations reference guide](https://learn.microsoft.com/entra/architecture/ops-guide-intro), with no PowerShell needed after setup. Cowork reads Entra live through the **Microsoft MCP Server for IT Admins**, applies the rules in the skill, and gives you an interactive HTML report with a score per area.

**Read-only.** The app holds only read permissions, so Cowork can't change your tenant.

Use GitHub Copilot in VS Code instead? The same skill works there, with a much shorter setup. See [GitHub Copilot/readme.md](../GitHub%20Copilot/readme.md).

> Microsoft changes Cowork, plugins and the IT Admins MCP server often, and parts are in preview. Test this in your own tenant first.

## Short version

1. Pick a way. **A:** an admin sets up the plugin once and Cowork runs the whole report live. **B:** skill only, about 2 minutes per person; Cowork explains findings you exported from an earlier report.
2. Set it up: [Way A](#way-a-admin-setup-once-per-tenant) (admin, once per tenant) or [Way B](#way-b-skill-only).
3. Paste [the prompt](#the-prompt) into Cowork.
4. Open the HTML report. Start with the lowest-scoring area; every finding has a fix tied to the guide section.

## What Cowork can read

Everything comes live from the IT Admins MCP. No files to attach. Tested against a live tenant on Nov 1, 2026:

| Data | Where Cowork gets it |
| --- | --- |
| Sync status, sync errors, license errors, direct license assignments, dynamic groups | IT Admins MCP, live |
| Security defaults, authentication methods policy, admins' MFA and passwordless registration, per-user MFA for admins, password protection, domains | IT Admins MCP, live |
| App registration and service principal secrets, delegated grants, Microsoft Graph application permissions, user consent, admin consent workflow, user settings | IT Admins MCP, live |
| Conditional Access policies and named locations, risky users (P2), legacy authentication sign-ins (P1) | IT Admins MCP, live |
| Role assignments, PIM eligibility and activation settings, access reviews, guests, access packages | IT Admins MCP, live |
| Microsoft Entra recommendations (the Identity Secure Score list) and Entra Health alerts | IT Admins MCP, live |
| Secure Score, registration counts, pass-through authentication agents, private network connectors | IT Admins MCP, live (tested Nov 30, 2026) |
| Password hash sync and Entra Connect features | **Not readable**: 403 because the app has no on-premises synchronization permission. Manual checklist |
| Process checks: task owners, SIEM, staging server, Entra Connect version, AD FS, Tier 0 | No API. Manual checklist, or Cowork reads the admin center in the browser if you turn that on |

## Pick a way

| Way | Setup | What Cowork can do |
| --- | --- | --- |
| **A. Plugin with the IT Admins MCP** (recommended) | An admin does it once (below) | Runs the whole report live, then helps with follow-ups |
| **B. Skill only** | Each person, about 2 minutes | Explains the findings you exported from an earlier report (the report's **Export CSV** button), and drafts follow-ups |

## The prompt

Activate **Copilot Entra ID Operations Reader** in PIM first, then paste this:

```text
Run the Entra ID operations report. Count anything unused for 90 days as inactive, and look back 30 days in the sign-in logs. My emergency access accounts are <first account UPN> and <second account UPN>.

Use the Microsoft MCP Server for IT Admins to read the tenant: sync and licensing, authentication methods and registration, password protection, app credentials and consent grants, user settings, Conditional Access and named locations, legacy authentication sign-ins, risky users, privileged roles and PIM settings, access reviews, guests, access packages, Entra recommendations and health alerts.

This is read-only. Don't change anything in the tenant, and don't send any email or Teams message. Don't list people's names or email addresses; counts are enough.

Apply the entra-id-operations rules and give me:
1. A scorecard: one row per area (Identity and access, Authentication, Governance, Operations) with a score out of 100 and Green 80+, Amber 50-79, Red under 50.
2. A findings table sorted High, Medium, Low, with the item, what's wrong, the fix and the section of the operations guide.
3. The top 3 fixes to do first.
4. The well-protected admins funnel: MFA registered, cloud-only, just in time, passwordless capable.
5. The manual checks, including who owns each key task.
6. The Microsoft Graph calls you ran, and the checks you skipped and why.
7. The HTML report from the skill's report template, named Entra ID Operations Report.html.
```

Leave out the emergency access sentence if you don't want to name them; Cowork then guesses from permanent cloud-only Global Administrators and says so. The prompt is also kept in the report, so you can run it again next month.

For **way B**, attach the findings CSV from an earlier report's **Export CSV** button and ask: *"Explain these Entra ID operations results and give me the top 3 fixes."*

## What you get back

An example with made-up names:

**Scorecard**

| Area | Score | Rating | High | Medium | Low |
| --- | --- | --- | --- | --- | --- |
| Authentication | 62 | Amber | 2 | 2 | 0 |
| Governance | 68 | Amber | 2 | 1 | 0 |
| Operations | 78 | Amber | 0 | 1 | 1 |
| Identity and access | 90 | Green | 0 | 1 | 0 |

**Findings** (first rows)

| Area | Topic | Severity | Item | Check | Fix |
| --- | --- | --- | --- | --- | --- |
| Authentication | Legacy authentication | High | Conditional Access | No enabled policy blocks legacy authentication | Block it with Conditional Access, starting in report-only |
| Authentication | Strong credentials | High | 2 admins | Not registered for MFA | Register them now |
| Governance | Privileged account usage | High | Global Administrator | 4 users hold it permanently | Make them eligible in PIM |
| Governance | Emergency access accounts | High | Global Administrator | Only one cloud-only account holds it permanently | Create two cloud-only emergency access accounts |
| Authentication | Consent grants | Medium | Admin consent workflow | Turned off | Turn it on |
| Authentication | Programmatic credentials | Medium | Contoso Payroll Sync | Uses a client secret | Use a certificate or managed identity |

You also get **Entra ID Operations Report.html** in your OneDrive **Cowork** folder: one self-contained file that works offline, with a score dial, a card per area, the well-protected admins funnel, findings you can filter by severity, area or search, **Export CSV** and **Print** buttons, light and dark themes, and the manual checklist. Open [assets/report-template.html](plugin/skills/entra-id-operations/assets/report-template.html) in a browser to see it with sample data.

Good follow-ups:

- *"Draft a note to the owners of the apps with client secrets."* Cowork drafts it and asks before sending.
- *"Which Conditional Access gaps should I close first?"*
- *"Turn the key tasks into a table with an Owner column."*
- *"Compare this with last month's findings CSV."*
- *"Schedule this report for the first Monday of every month."*

## Way A: admin setup (once per tenant)

**Already set up another plugin from this repo**, such as the [Agent and Tools Health Check](../../Agent%20and%20Tools%20Health%20Check/Cowork/readme.md)? Reuse that app registration and OAuth client registration. Run step 1 with `-ApplicationId "<Application (client) ID>"` instead of `-AppName` to add the permissions below to that app (the script only adds), then go to step 3 with the same registration ID.

You need **Application Administrator** or **Cloud Application Administrator** for step 1, and a Microsoft 365 admin for step 3. The people who run the report go in **Copilot Entra ID Operations Reader**: a role-assignable group under PIM that holds **Global Reader**. They also need a Microsoft 365 Copilot license and Cowork access. The MCP server acts as the signed-in person, so it can't see more than their activated roles allow. See [Who runs it](../README.md#who-runs-it-copilot-entra-id-operations-reader).

### 1. Register the app and give it read-only permissions

Run this once in PowerShell. It's Graph only (module Microsoft.Graph.Authentication) and needs **Cloud Application Administrator** or **Application Administrator**. It creates a single-tenant app with the Cowork redirect URI (`https://teams.microsoft.com/api/platform/v1.0/oAuthRedirect`) as a **Web** platform, adds the three permissions the IT Admins MCP server requires plus the read-only ones below, and grants admin consent. Run it again any time to add permissions. It only adds; it never removes one.

```powershell
& "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -Client Cowork -Solution EntraOperations -AppName "Entra ID Operations - Cowork"
```

It prints the **Application (client) ID**. Copy it. Then in the **Microsoft Entra admin center > App registrations**, open the app:

1. **Overview**: copy the **Directory (tenant) ID**.
2. **Certificates & secrets > New client secret**. Copy the secret value, and note when it expires.

(Yes, the report flags app secrets. The Teams Developer Portal OAuth registration in step 2 needs one. Keep it short-lived and put a reminder on its expiry.)

The permissions the script adds are Microsoft Graph delegated permissions. The IT Admins MCP server calls Graph with whatever you consent to here, so the app holds only `.Read` permissions and can't change your tenant. The older `MCP.<name>` scopes map to `<name>` (see Microsoft's [migration steps](https://learn.microsoft.com/graph/mcp-server/get-started#migrate-from-microsoft-mcp-server-for-enterprise)). Every app also gets `MCP.Server.Access`, `User.Read` and `EntitlementMgmt-SubjectAccess.ReadWrite`.

| Scope | Why |
| --- | --- |
| Organization.Read.All | Sync status, notification addresses, licenses (subscribed SKUs) |
| User.Read.All, LicenseAssignment.Read.All | Sync errors, direct license assignments, guests, privileged users' accounts |
| Group.Read.All | License errors, dynamic group rules |
| Domain.Read.All | Federated domains, password expiry |
| Application.Read.All | App registration and service principal credentials, Graph application permissions |
| DelegatedPermissionGrant.Read.All | Delegated consent grants |
| Policy.Read.All, Policy.Read.ConditionalAccess | Security defaults, authentication methods, authorization and consent policies, PIM policies, Conditional Access, named locations |
| GroupSettings.Read.All | Password protection and group creation settings |
| AuditLog.Read.All, Reports.Read.All | Sign-in logs, admins' registration details, guests' last sign-in |
| UserAuthenticationMethod.Read.All | Per-user MFA state for admins |
| IdentityRiskyUser.Read.All | Users at high risk |
| RoleManagement.Read.Directory, RoleAssignmentSchedule.Read.Directory, RoleEligibilitySchedule.Read.Directory | Privileged roles, permanent and eligible assignments |
| AccessReview.Read.All, EntitlementManagement.Read.All | Access reviews and access packages |
| DirectoryRecommendations.Read.All, HealthMonitoringAlert.Read.All | Entra recommendations and health alerts |

### 2. Register the OAuth client in the Teams Developer Portal

> Microsoft's [IT Admins MCP setup](https://learn.microsoft.com/graph/mcp-server/get-started#supported-clients) lists Copilot Studio and Microsoft Foundry as the server-hosted clients, not Copilot Cowork. These values keep the Cowork setup this repo used for the Enterprise server, with the new URL and scopes. Test them in your tenant and tell me what you see.

Open [Teams Developer Portal](https://dev.teams.microsoft.com/tools) > **Tools > OAuth client registration > Register client**:

| Field | Value |
| --- | --- |
| Registration name | Entra ID Operations - IT Admins MCP |
| Base URL | `https://mcp.svc.cloud.microsoft/admin` |
| Restrict usage by org | Your organization |
| Restrict usage by app | **Any Teams app** (a specific app makes every tool call fail with 404) |
| Client ID and secret | From step 1 |
| Authorization endpoint | `https://login.microsoftonline.com/TENANT-ID/oauth2/v2.0/authorize`, with **TENANT-ID replaced by your Directory (tenant) ID** |
| Token endpoint and refresh endpoint | `https://login.microsoftonline.com/TENANT-ID/oauth2/v2.0/token`, with TENANT-ID replaced the same way |
| Scope | `https://mcp.svc.cloud.microsoft/admin/MCP.Server.Access https://mcp.svc.cloud.microsoft/admin/User.Read https://mcp.svc.cloud.microsoft/admin/EntitlementMgmt-SubjectAccess.ReadWrite offline_access` |
| PKCE | On |

Save, then copy the **OAuth client registration ID**. (The scope is the three required permissions, written as the server URL plus the permission name, as Microsoft's [Get started](https://learn.microsoft.com/graph/mcp-server/get-started#required-permissions) lists them. Don't add the read-only permissions here; the MCP server uses what you consented to on the app.)

> **AADSTS90013: Invalid input received from the user** when Cowork connects means an endpoint still has the placeholder in it. Edit the registration, put in your real tenant ID, and save. The registration ID stays the same.

### 3. Build and upload the plugin

```powershell
.\New-CoworkPluginPackage.ps1 -ReferenceId "<OAuth client registration ID>"
```

This writes **EntraIdOperations-Cowork.zip**. If the `plugin` folder isn't next to the script, it downloads the plugin files from this repo on GitHub.

In the **Microsoft 365 admin center > Agents > Tools > Registry**, select **Upload**, choose the zip, and on **Scope users** pick **Specific users or groups**. Choose **Copilot Entra ID Operations Reader** from the [Access Governance Guide](../../Access%20Governance%20Guide/readme.md#copilot-entra-id-operations-reader). Don't pick all users.

### 4. Test it

1. Activate **Copilot Entra ID Operations Reader** in PIM.
2. In Copilot Cowork, select **+ > Customize > Plugins** and add **Entra ID Operations**.
3. Start a task and ask: *"How many Global Administrators are in my tenant, and how many are permanent?"* Sign in when asked.
4. If that works, paste the prompt above.

If tool calls fail, check that the base URL, the "Any Teams app" setting and the registration ID all match. Microsoft's [plugin authentication troubleshooting](https://learn.microsoft.com/microsoft-365/copilot/extensibility/plugin-authentication-troubleshooting) lists the common causes.

### Optional: let Cowork read the manual checks in the browser

Many of the guide's checks have no API (SSPR, Entra Connect version, diagnostic settings, Restrict access to Microsoft Entra admin center). With browser access on, Cowork can open those admin center pages and report what they're set to; the skill tells it to read only. Turn it on in **Microsoft 365 admin center > Copilot > Settings > View all > Cowork settings > Allow browser access**, limited to the admins who run this report. The person needs Cowork in a browser, Edge 152 or later signed in with the same work account, and the group activated in PIM.

## Way B: skill only

1. Build the skill zip: `.\New-CoworkPluginPackage.ps1 -SkillOnly`. It writes **entra-id-operations.zip**, which holds one folder with SKILL.md and its references.
2. In Copilot Cowork, open **Customize > Skills**, select the arrow next to **Add**, then **Upload skill**, and choose the zip.
3. Start a new Cowork task. The skill loads on its own when you ask about the Entra ID operations report.

> **"That archive has files outside the folder containing SKILL.md"** means you uploaded the plugin zip under Skills. The plugin zip goes under **Customize > Plugins > Upload plugin** (way A). The skills box only takes the `-SkillOnly` zip.

Without the IT Admins MCP connector, Cowork works only from the files you attach.

## What's in this folder

| File | What it is |
| --- | --- |
| [plugin/manifest.json](plugin/manifest.json) | Plugin manifest: the skill plus the IT Admins MCP connector |
| [plugin/skills/entra-id-operations/SKILL.md](plugin/skills/entra-id-operations/SKILL.md) | The steps Cowork follows, with the exact Graph calls |
| [plugin/skills/entra-id-operations/references/rules.md](plugin/skills/entra-id-operations/references/rules.md) | The rules, severities, scoring and manual checks, each tied to a section of Microsoft's guide |
| [plugin/skills/entra-id-operations/assets/report-template.html](plugin/skills/entra-id-operations/assets/report-template.html) | The HTML report template. Cowork fills in its data block |
| [New-CoworkPluginPackage.ps1](New-CoworkPluginPackage.ps1) | Builds the zip with your registration ID |

## Privacy

The plugin collects nothing. Cowork calls Microsoft Graph as the signed-in person, and results stay in that person's Cowork session and OneDrive. The report describes your tenant's weak spots, so share it only with the people who need it.

## Terms

Provided as is, with no warranty. Test in your own tenant before relying on it.

## Sources

- [Microsoft Entra operations reference guide](https://learn.microsoft.com/entra/architecture/ops-guide-intro)
- [Build plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development) and [Manage plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-manage-plugins)
- [Get started with the Microsoft MCP Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/get-started) (app registration, permissions and migration from the Enterprise server)
- [Use the local browser with Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-local-browser)
