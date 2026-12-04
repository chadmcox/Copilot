# Roadmap and Message Center

Updated Dec 4, 2026

How to get Microsoft's roadmap and your tenant's message center, and turn them into **what you have to do** and **what is coming**. Read-only.

## Pick a report

| Report | Ask |
| --- | --- |
| [What's New for Microsoft](What%27s%20New%20for%20Microsoft/README.md) | *What's new for Microsoft?* |
| [What's New for Copilot, Cowork and Autopilot](What%27s%20New%20for%20Copilot%2C%20Cowork%20and%20Autopilot/README.md) | *What's new for Copilot, Cowork and Autopilot?* |
| [What's New for Entra](What%27s%20New%20for%20Entra/README.md) | *What's new for Entra?* |
| [What's New for Defender](What%27s%20New%20for%20Defender/README.md) | *What's new for Defender?* |
| [What's New for Exchange Online](What%27s%20New%20for%20Exchange%20Online/README.md) | *What's new for Exchange Online?* |
| [What's New for SharePoint](What%27s%20New%20for%20SharePoint/README.md) | *What's new for SharePoint?* |
| [What's New for Dynamics 365](What%27s%20New%20for%20Dynamics%20365/README.md) | *What's new for Dynamics 365?* |
| [What's New for AI FinOps and Observability](What%27s%20New%20for%20AI%20FinOps%20and%20Observability/README.md) | *What's new for AI FinOps and observability?* |

All of them use one skill, one report layout and one setup.

## Where the information comes from

| Source | What it tells you | How it's read | Sign-in |
| --- | --- | --- | --- |
| **Message center** (your tenant) | What affects you, when, and what to do | [Microsoft MCP (Model Context Protocol) Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/overview), through Microsoft Graph | Yes |
| **Microsoft 365 Roadmap** (public) | Features in development and rolling out | [Microsoft Release Communications MCP server](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp) | No |
| **Azure Updates** (public) | Azure announcements and retirements | Same server | No |
| **Microsoft Learn** (public) | "What's new" pages, which can list changes the others don't | [Microsoft Learn MCP server](https://learn.microsoft.com/training/support/mcp) | No |

To look by hand: the [message center](https://learn.microsoft.com/microsoft-365/admin/manage/message-center) is in the Microsoft 365 admin center, and the [roadmap](https://www.microsoft.com/microsoft-365/roadmap) is on microsoft.com.

## How to retrieve it

1. **Give your app the permission** (once). Needs Cloud Application Administrator or Application Administrator. Run from this folder:

   ```powershell
   & "..\MCP Admin Server Setup\New-McpAdminApp.ps1" -ApplicationId "<Application (client) ID>" -Solution WhatsNew
   ```

   No app yet? Replace `-ApplicationId "..."` with `-Client VSCode`.

2. **Sign in with a role that can read the message center**, such as Message Center Reader.
3. **Set up one of these:**

| Where | Guide | Includes how to create your own |
| --- | --- | --- |
| GitHub Copilot (VS Code, Copilot CLI). Fastest to try | [Set up for GitHub Copilot](Set%20up%20for%20GitHub%20Copilot/readme.md) | Skill and agent |
| Copilot Cowork | [Set up for Copilot Cowork](Set%20up%20for%20Copilot%20Cowork/readme.md) | Skill |
| Microsoft 365 Copilot (Copilot Studio, Agent Builder, Copilot Chat) | [Set up for Copilot Chat and Agents](Set%20up%20for%20Copilot%20Chat%20and%20Agents/readme.md) | Skill and agent |

4. **Ask** with a line from the table above.

### Why Microsoft Learn

Checked on Dec 4, 2026, for Entra: the [What's new page](https://learn.microsoft.com/entra/fundamentals/whats-new) had 41 entries for November 2026, while the roadmap had 1 Entra entry for the next 3 months. This was a count, not an item-by-item match. Each product report reads a short, fixed list of pages. The report for Microsoft as a whole skips them unless you ask.

### The calls behind it

Message center, posts changed in the last 30 days (page with `$skip`):

```text
GET https://graph.microsoft.com/beta/admin/serviceAnnouncement/messages?$count=true&$filter=lastModifiedDateTime ge 2026-11-04T00:00:00Z&$orderby=lastModifiedDateTime desc&$top=40
```

Roadmap, as a filter for `get_recent_m365_roadmaps`:

```text
products/any(p: p eq 'Microsoft Entra') and status eq 'In development'
```

## What you get

An HTML report (or a chat answer where files can't be created):

| Section | What's in it |
| --- | --- |
| **Act by a date** | What Microsoft says to do, the date, the MC (message center) ID |
| **Act before it rolls out** | Settings to choose, access to review, apps to update |
| **Check these** | Posts that contradict themselves, passed dates, sources that disagree |
| **Coming, no admin action required** | By month |
| **Public only** | Roadmap, Azure Updates or Learn entries with no message center post found |
| **Not opened** | Posts listed from their summary only, in the Microsoft report |

Open the [template](Set%20up%20for%20Copilot%20Cowork/plugin/skills/whats-new/assets/report-template.html) in a browser to see it with made-up data. The [merge and action rules](Set%20up%20for%20Copilot%20Cowork/plugin/skills/whats-new/references/rules.md) are this project's choices, not Microsoft's. Everything is keyed on Roadmap ID, so a post and its roadmap entry are one item, and a post that fits two products appears once in a combined report.

## Design choices

**Recommended:** one skill with a profile per product, three Microsoft-hosted MCP servers, run on demand.

| Rank | Option | Authentication and authorization | Scale and upkeep | Tradeoff |
| --- | --- | --- | --- | --- |
| 1 | **Skill + 3 MCP servers** (this project) | Delegated, your own Entra app and the signed-in admin's roles. Public servers: none | 100 requests a minute per user. Add a product by adding one profile file | Reads action wording well; two runs can differ slightly |
| 2 | Copilot Studio agent | Custom connector with OAuth 2.0 | Shared with a team; connector and environment to maintain | Most setup; check Copilot Credits |
| 3 | Power Automate flow on a schedule | Delegated, or app-only `ServiceMessage.Read.All` | Runs unattended | Can't judge free-text actions without an AI step |
| 4 | PowerShell script with Graph | Delegated or app-only | Simple to run and compare | Lists posts well; sorting actions would be keyword rules. Not built here |

## Before you deploy

| Item | Detail |
| --- | --- |
| **Prerequisites** | An Entra app for your MCP client with the [three required IT Admins MCP permissions](https://learn.microsoft.com/graph/mcp-server/get-started#required-permissions) plus `ServiceMessage.Read.All` |
| **Licensing** | IT Admins MCP: [no extra license](https://learn.microsoft.com/graph/mcp-server/overview). Release Communications MCP: [no license, no sign-in](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp). Learn MCP: [no charge, no sign-in](https://learn.microsoft.com/training/support/mcp). The Copilot you run it in needs its own license |
| **Permissions** | Delegated `ServiceMessage.Read.All` ([List messages](https://learn.microsoft.com/graph/api/serviceannouncement-list-messages)) |
| **Security** | The IT Admins MCP also offers [write tools](https://learn.microsoft.com/graph/mcp-server/overview). Keep the app to `.Read` permissions apart from the three required ones, and set **Assignment required**. IT Admins MCP calls show in [Microsoft Graph activity logs](https://learn.microsoft.com/graph/mcp-server/overview). Learn use is under the [Microsoft Learn Terms of Use](https://learn.microsoft.com/legal/termsofuse), and only fixed page addresses are fetched, so no tenant text goes into a search |
| **Governance** | Name an owner. Reports hold tenant message center content, so keep them out of source control and shared channels |
| **Known limits** | The IT Admins MCP is [global cloud only](https://learn.microsoft.com/graph/mcp-server/overview), so GCC High and DoD get public data only. The Learn server has [rate limits](https://learn.microsoft.com/training/support/mcp-faq) and [refreshes fully once a day](https://learn.microsoft.com/training/support/mcp). Learn pages can be too long for a client to read whole. The roadmap [refreshes daily](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp). Old posts expire |
| **Unsupported** | Marking posts read, creating tasks, or sending notices |

The [Copilot AI SME Skill](../Copilot%20AI%20SME%20Skill/README.md) has a lighter "what's new" digest that also reads blogs.

## What's verified and what isn't

Checked on Dec 4, 2026.

**Tested:**

- Learn pages for Entra, Copilot Cowork, the Exchange Online PowerShell module and Defender XDR, Endpoint, Identity and Cloud Apps were fetched whole through the Learn MCP server. Copilot release notes, Copilot Studio and Defender for Office 365 pages were confirmed current from search results or a date check, not fetched whole.
- Roadmap product names and filters, and Azure Updates queries, against the live Release Communications MCP server.
- Message center listing, paging and searching inside post bodies, against a live tenant, **through the older Microsoft MCP Server for Enterprise** (deprecated).

**Not tested:**

- **Reading the message center through the IT Admins MCP.** Microsoft's pages for this server don't name the message center, and the test app lacked the permission. Try one read before you rely on it.
- The skill run from start to finish, the scripts, and the plugin, Copilot Studio, Agent Builder and Copilot Chat uploads.
