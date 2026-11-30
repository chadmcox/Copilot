# Run the agent and tools health check in Copilot Cowork

Ask **Microsoft Copilot Cowork** to check your agents, tools, agent identities and blueprints, with no PowerShell needed after setup. Cowork reads Entra live through the **Microsoft MCP Server for IT Admins**, applies the same rules as `Get-AgentToolsHealth.ps1`, and gives you an interactive HTML report with a score per area.

**Read-only.** The app holds only read permissions, so Cowork can't change your tenant.

Use GitHub Copilot in VS Code instead? The same skill works there, with a much shorter setup. See [GitHub Copilot/readme.md](../GitHub%20Copilot/readme.md).

> Microsoft changes Cowork, plugins, Agent 365 and the IT Admins MCP server often, and parts are in preview. Test this in your own tenant first.

## Short version

1. Pick a way. **A:** an admin sets up the plugin once and Cowork runs the whole check live. **B:** skill only, about 2 minutes per person; Cowork explains the CSVs from `Get-AgentToolsHealth.ps1`.
2. Set it up: [Way A](#way-a-admin-setup-once-per-tenant) (admin, once per tenant) or [Way B](#way-b-skill-only).
3. Attach `Packages.csv` and `DefenderAgents.csv` (see [Get Packages.csv and DefenderAgents.csv](#get-packagescsv-and-defenderagentscsv)) and paste [the prompt](#the-prompt) into Cowork.
4. Open the HTML report. Start with the lowest-scoring area; every finding has a fix.

## What you need to know first

The IT Admins MCP server **can't read the Agent 365 catalog**: a request to `/copilot/admin/catalog/packages` returns 403 ("MCP app is not allowed to make a downstream call for workload Microsoft.CopilotPackage"), even with `CopilotPackages.Read.All` consented (tested Nov 30, 2026). So you give Cowork the agents and tools as a file, **Packages.csv**, and Defender's agent inventory as **DefenderAgents.csv**, and Cowork reads everything else live. Tested against a live tenant on Oct 31, 2026 through the Enterprise MCP (not yet re-tested on the IT Admins MCP):

| Data | Where Cowork gets it |
| --- | --- |
| Agents and tools: availability, install scope, groups, description, last used | **Packages.csv**, which you attach |
| Agent identities, sponsors, owners, permissions, sign-ins, agent users | IT Admins MCP, live |
| Blueprints: sponsors, owners, inheritable permissions, secrets, description | IT Admins MCP, live |
| Groups the agents are assigned to: owners, description | IT Admins MCP, live (group IDs come from Packages.csv) |
| Conditional Access policies for agents | IT Admins MCP, live |
| Agents without Agent ID (older agents running as classic service principals, found by tag) | IT Admins MCP, live |
| Agents Microsoft Defender found (AgentsInfo), their MCP servers, skills and tools, and their Agent 365 activity (CloudAppEvents) | **DefenderAgents.csv**, which you attach. The script runs the KQL through Graph advanced hunting; the MCP can't (403) |
| Synced Copilot connectors and the apps that can write into them | **Connectors.csv**, which you attach; the apps' service principals through the IT Admins MCP, live |
| Attestation date, admin center settings (blueprint creation, inactivity policy, external publishers, sharing) | Not readable through the MCP. Manual checklist, or Cowork reads them in the browser if you turn that on |

## Pick a way

| Way | Setup | What Cowork can do |
| --- | --- | --- |
| **A. Plugin with the IT Admins MCP** (recommended) | An admin does it once (below) | Runs the whole check live, then helps with follow-ups |
| **B. Skill only** | Each person, about 2 minutes | Explains and prioritizes the CSV files from `Get-AgentToolsHealth.ps1`, and drafts follow-ups |

## The prompt

Attach **Packages.csv**, **DefenderAgents.csv** and **Connectors.csv** and paste this. It's also printed at the bottom of every `Report.html`.

```text
Run the agent and tools health check. Count anything unused for 90 days as stale.

Use the attached Packages.csv for agents and tools (including the mcpServers, mcpAuth, mcpRiskyTools, mcpSteeringTools and mcpUnannotatedTools columns), the attached DefenderAgents.csv for agents Microsoft Defender found, and the attached Connectors.csv for synced Copilot connectors if there is one. Use the Microsoft MCP Server for IT Admins to read: service principals tagged as agents that aren't agent identities (agents without Agent ID); every agent identity with its sponsors, owners, Microsoft Graph permissions and last sign-in; every agent identity blueprint with its sponsors, owners, inheritable permissions, credentials and description; agent user accounts; the groups listed in Packages.csv (owners and description); the Conditional Access policies; the active assignments of the AI Administrator, Agent ID Administrator and Agent Registry Administrator roles; the Copilot web search policy setting; and, for each authorized app in Connectors.csv, its service principal (display name and owning organization).

This is read-only. Don't change anything in the tenant, and don't send any email or Teams message.

Apply the agent-tools-health rules and give me:
1. A scorecard: one row per area (Agents, Tools, Agent identities, Blueprints, Tenant, Copilot adoption, Discovered agents, Agents without Agent ID, Connectors) with a score out of 100 and Green 80+, Amber 50-79, Red under 50.
2. A findings table sorted High, Medium, Low, with the item, what's wrong and the fix.
3. The top 3 fixes to do first.
4. The well-governed funnel for agent identities: with an active sponsor, a clear name, least privilege, in use.
5. The Microsoft Graph calls you ran.
6. The HTML report from the skill's report template, named Agent and Tools Health.html.
```

No Packages.csv or DefenderAgents.csv? Leave out that part. Cowork checks identities, blueprints and Conditional Access, and says agents and tools were skipped.

For **way B**, attach `Findings.csv` and `Scorecard.csv` instead and ask: *"Explain these agent and tools health results and give me the top 3 fixes."*

## What you get back

An example with made-up names:

**Scorecard**

| Area | Score | Rating | High | Medium | Low |
| --- | --- | --- | --- | --- | --- |
| Tenant | 65 | Amber | 1 | 1 | 0 |
| Agent identities | 74 | Amber | 2 | 3 | 1 |
| Agents | 81 | Green | 1 | 2 | 0 |
| Blueprints | 85 | Green | 0 | 2 | 0 |
| Tools | 93 | Green | 0 | 1 | 0 |

**Findings** (first rows)

| Area | Category | Severity | Item | Check | Fix |
| --- | --- | --- | --- | --- | --- |
| Tenant | Security | High | Conditional Access | No Conditional Access policy targets agent identities | Create agent policies, starting in report-only |
| Agents | Access | High | Contoso HR Agent | Available to all users | Make it available to specific groups |
| Agent identities | Ownership | High | Invoice Bot | No sponsor | Add a sponsor |
| Agent identities | Permissions | High | Mail Helper | High-privilege Graph permissions: Mail.Send | Replace with narrower permissions |
| Agents | Naming | Medium | Test agent 2 | Unclear name | Rename it |
| Tools | Usage | Medium | Old Jira Plugin | Not used in 90 days | Block it, or run Agent and Tools Cleanup |

You also get **Agent and Tools Health.html** in your OneDrive **Cowork** folder: one self-contained file that works offline, with a score dial, a card per area, the well-governed funnel, findings you can filter by severity, area or search, **Export CSV** and **Print** buttons, light and dark themes, and the manual checklist. Open [assets/report-template.html](plugin/skills/agent-tools-health/assets/report-template.html) in a browser to see it with sample data.

Good follow-ups:

- *"Draft a note to each sponsor listing what to fix on their agents."* Cowork drafts it and asks before sending.
- *"Which agents are stale?"* Then block or disable them with [Agent and Tools Cleanup](../../Agent%20and%20Tools%20Cleanup/README.md).
- *"Compare this with last month's Findings.csv."*
- *"Schedule this check for the first Monday of every month."* Attach a fresh Packages.csv each time.

## Get Packages.csv and DefenderAgents.csv

Run `.\Get-AgentToolsHealth.ps1 -PackagesOnly` (a few minutes; one call per package). It writes all three files.

- Packages.csv needs the **AI Administrator** role and a **Microsoft Agent 365** license (included in Microsoft 365 E7).
- Connectors.csv needs **ExternalConnection.Read.All** and the **AI Administrator** role. Add `-SkipConnectors` to leave it out.
- DefenderAgents.csv needs **Security Reader** (it runs a Defender advanced hunting query on the `AgentsInfo` table). Add `-SkipDefender` if you don't have Defender.

No PowerShell? With browser access on, Cowork can run the read-only AgentsInfo query in the Defender portal's advanced hunting instead.

The files have group IDs and agent names. Keep it private and out of source control.

## Way A: admin setup (once per tenant)

**Already set up the [Billing Health Check plugin](../../Billing%20Health%20Check/Cowork/readme.md) or the [Agent and Tools Cleanup plugin](../../Agent%20and%20Tools%20Cleanup/Cowork/readme.md)?** Reuse that app registration and OAuth client registration. Run step 1 with `-ApplicationId "<Application (client) ID>"` instead of `-AppName` to add the permissions below to that app (the script only adds), then go to step 3 with the same registration ID.

You need **Application Administrator** or **Cloud Application Administrator** for step 1, and a Microsoft 365 admin for step 3. The people who run the check go in **Copilot Health Check Users**: a role-assignable group under PIM that holds **AI Reader**, **Security Reader** and **Reports Reader**. They also need a Microsoft 365 Copilot license and Cowork access. The MCP server acts as the signed-in person, so it can't see more than their activated roles allow. See [Who runs it](../README.md#who-runs-it-copilot-health-check-users).

### 1. Register the app and give it read-only permissions

Run this once in PowerShell. It's Graph only (module Microsoft.Graph.Authentication) and needs **Cloud Application Administrator** or **Application Administrator**. It creates a single-tenant app with the Cowork redirect URI (`https://teams.microsoft.com/api/platform/v1.0/oAuthRedirect`) as a **Web** platform, adds the three permissions the IT Admins MCP server requires plus the read-only ones below, and grants admin consent. Run it again any time to add permissions. It only adds; it never removes one.

```powershell
& "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -Client Cowork -Solution AgentToolsHealth -AppName "Agent and Tools Health - Cowork"
```

It prints the **Application (client) ID**. Copy it. Then in the **Microsoft Entra admin center > App registrations**, open the app:

1. **Overview**: copy the **Directory (tenant) ID**.
2. **Certificates & secrets > New client secret**. Copy the secret value, and note when it expires.



The permissions the script adds are Microsoft Graph delegated permissions. The IT Admins MCP server calls Graph with whatever you consent to here, so the app holds only `.Read` permissions and can't change your tenant. The older `MCP.<name>` scopes map to `<name>` (see Microsoft's [migration steps](https://learn.microsoft.com/graph/mcp-server/get-started#migrate-from-microsoft-mcp-server-for-enterprise)). Every app also gets `MCP.Server.Access`, `User.Read` and `EntitlementMgmt-SubjectAccess.ReadWrite`.

| Scope | Why |
| --- | --- |
| Application.Read.All | Agent identities, blueprints, principals, sponsors, owners, permissions, inheritable permissions |
| AuditLog.Read.All | Service principal sign-in activity |
| User.Read.All | Whether sponsors and owners are still active; agent user accounts |
| Group.Read.All, GroupMember.Read.All | Owners and descriptions of the groups agents are assigned to |
| DelegatedPermissionGrant.Read.All | Delegated grants to agents |
| Policy.Read.All | Conditional Access policies |

### 2. Register the OAuth client in the Teams Developer Portal

> Microsoft's [IT Admins MCP setup](https://learn.microsoft.com/graph/mcp-server/get-started#supported-clients) lists Copilot Studio and Microsoft Foundry as the server-hosted clients, not Copilot Cowork. These values keep the Cowork setup this repo used for the Enterprise server, with the new URL and scopes. Test them in your tenant and tell me what you see.

Open [Teams Developer Portal](https://dev.teams.microsoft.com/tools) > **Tools > OAuth client registration > Register client**:

| Field | Value |
| --- | --- |
| Registration name | Agent and Tools Health - IT Admins MCP |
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

This writes **AgentToolsHealth-Cowork.zip**. If the `plugin` folder isn't next to the script, it downloads the plugin files from this repo on GitHub.

In the **Microsoft 365 admin center > Agents > Tools > Registry**, select **Upload**, choose the zip, and on **Scope users** pick **Specific users or groups**. Choose **Copilot Health Check Users** from the [Access Governance Guide](../../Access%20Governance%20Guide/readme.md#copilot-health-check-users). Don't pick all users.

### 4. Test it

1. In Copilot Cowork, select **+ > Customize > Plugins** and add **Agent and Tools Health**.
2. Start a task and ask: *"How many agent identities are in my tenant, and how many have no sponsor?"* Sign in when asked.
3. If that works, attach Packages.csv and paste the prompt above.

If tool calls fail, check that the base URL, the "Any Teams app" setting and the registration ID all match. Microsoft's [plugin authentication troubleshooting](https://learn.microsoft.com/microsoft-365/copilot/extensibility/plugin-authentication-troubleshooting) lists the common causes.

### Optional: let Cowork read the manual checks in the browser

Some settings have no API (blueprint creation, the inactivity policy, external publishers, sharing). With browser access on, Cowork can open those admin center pages and report what they're set to; the skill tells it to read only. Turn it on in **Microsoft 365 admin center > Copilot > Settings > View all > Cowork settings > Allow browser access**, limited to the admins who run this check. The person needs Cowork in a browser, Edge 152 or later signed in with the same work account, and an admin role activated in PIM.

## Way B: skill only

1. Build the skill zip: `.\New-CoworkPluginPackage.ps1 -SkillOnly`. It writes **agent-tools-health.zip**, which holds one folder with SKILL.md and its references.
2. In Copilot Cowork, open **Customize > Skills**, select the arrow next to **Add**, then **Upload skill**, and choose the zip.
3. Start a new Cowork task. The skill loads on its own when you ask about the agent and tools health check.

> **"That archive has files outside the folder containing SKILL.md"** means you uploaded the plugin zip under Skills. The plugin zip goes under **Customize > Plugins > Upload plugin** (way A). The skills box only takes the `-SkillOnly` zip.

Without the IT Admins MCP connector, Cowork works only from the files you attach.

## What's in this folder

| File | What it is |
| --- | --- |
| [plugin/manifest.json](plugin/manifest.json) | Plugin manifest: the skill plus the IT Admins MCP connector |
| [plugin/skills/agent-tools-health/SKILL.md](plugin/skills/agent-tools-health/SKILL.md) | The steps Cowork follows, with the exact Graph calls |
| [plugin/skills/agent-tools-health/references/rules.md](plugin/skills/agent-tools-health/references/rules.md) | The rules, severities, scoring and manual checks |
| [plugin/skills/agent-tools-health/assets/report-template.html](plugin/skills/agent-tools-health/assets/report-template.html) | The HTML report template. Cowork and the PowerShell script fill in its data block |
| [New-CoworkPluginPackage.ps1](New-CoworkPluginPackage.ps1) | Builds the zip with your registration ID |

## Privacy

The plugin collects nothing. Cowork calls Microsoft Graph as the signed-in person, and results stay in that person's Cowork session and OneDrive. The results name agents, groups and permissions, so share them only with the people who need them.

## Terms

Provided as is, with no warranty. Test in your own tenant before relying on it.

## Sources

- [Best practices for Microsoft Entra Agent ID](https://learn.microsoft.com/entra/agent-id/best-practices-agent-id)
- [Inheritable permissions in Microsoft Entra Agent ID](https://learn.microsoft.com/entra/agent-id/concept-inheritable-permissions)
- [Conditional Access for agents](https://learn.microsoft.com/entra/identity/conditional-access/agent-id)
- [Understand agent details (availability and installation)](https://learn.microsoft.com/microsoft-agent-365/admin/agent-details)
- [Build plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development) and [Manage plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-manage-plugins)
- [Get started with the Microsoft MCP Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/get-started)
- [Use the local browser with Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-local-browser)
