# What's New in Copilot

Updated Dec 4, 2026

Two questions for a Copilot admin: **what do I have to do**, and **what is coming**. A skill reads:

- Your tenant's **message center**, through the [Microsoft MCP (Model Context Protocol) Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/overview)
- The public **Microsoft 365 Roadmap**, through the [Microsoft Release Communications MCP server](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp)

It merges the two so **each feature is listed once**, and takes admin actions **only** from your message center posts. It is read-only.

## Run it

| Where | Skill | Agent | Message center read live? | Guide |
| --- | --- | --- | --- | --- |
| **GitHub Copilot** (VS Code, Copilot CLI) | Yes, one script | Yes, custom agent | Yes | [GitHub Copilot](GitHub%20Copilot/readme.md) |
| **Copilot Cowork** | Yes, plugin | No custom agent file documented | Yes, test the IT Admins MCP sign-in | [Cowork](Cowork/readme.md) |
| **Microsoft 365 Copilot** (Copilot Studio, Agent Builder, Copilot Chat) | Yes | Yes | Copilot Studio only | [Microsoft 365 Copilot](Microsoft%20365%20Copilot/readme.md) |

Fastest to try: GitHub Copilot.

**First, give the app the one permission it needs.** Reading the message center takes `ServiceMessage.Read.All` ([List messages](https://learn.microsoft.com/graph/api/serviceannouncement-list-messages)).

```powershell
cd "..\MCP Admin Server Setup"
# New app
.\New-McpAdminApp.ps1 -Client VSCode -Solution WhatsNew
# Or add the permission to an app you already have
.\New-McpAdminApp.ps1 -ApplicationId "<Application (client) ID>" -Solution WhatsNew
```

The person signing in also needs a role that can read the message center, such as **Message Center Reader** ([Message center](https://learn.microsoft.com/microsoft-365/admin/manage/message-center)).

## What you get

An HTML report (or a chat answer where files can't be created):

| Section | What's in it |
| --- | --- |
| **Act by a date** | What Microsoft says to do, the date, the MC (message center) ID |
| **Act before it rolls out** | Settings to choose, access to review, apps to update |
| **Check these** | Posts that contradict themselves, passed dates, post and roadmap dates that differ |
| **Coming, no admin action required** | By month |
| **Roadmap only** | Public roadmap features with no message center post found in the window |
| **Coverage and notes** | Posts read, posts matched, roadmap entries read, anything skipped |

The report has search, an area filter (Cowork, Copilot Studio, agents and so on), CSV export and print. Open the [template](Cowork/plugin/skills/whats-new-in-copilot/assets/report-template.html) in a browser to see it with made-up data.

## How duplicates are prevented

1. Everything is keyed on **Roadmap ID**. Message center posts and roadmap entries that share an ID become one item.
2. Roadmap IDs named in a post are looked up one by one, even when the product or status filter missed them.
3. A post without an ID is merged only when it is clearly the same feature, and labeled "Matched by title".
4. One summary per item. Status comes from the roadmap; tenant timing and actions come from the message center.
5. When the two disagree on dates, both are shown.
6. The report shows a red warning if any ID appears in two items.

The full rules are in [rules.md](Cowork/plugin/skills/whats-new-in-copilot/references/rules.md). They are this project's choices, not Microsoft's.

## Design choices

**Recommended:** one shared skill, two Microsoft-hosted MCP servers, run by the admin on demand.

| Rank | Option | Authentication and authorization | Scale and upkeep | Tradeoff |
| --- | --- | --- | --- | --- |
| 1 | **Skill + 2 MCP servers** (this project) | IT Admins MCP: delegated, your own Entra app, signed-in admin's roles. Roadmap: none | 100 requests per minute per user for the IT Admins MCP. Edit Markdown to change rules | Reads the action wording well; two runs can differ slightly |
| 2 | Copilot Studio agent | Custom connector with OAuth 2.0 and a federated credential | Shared with a team; connector and environment to maintain | Most setup; check Copilot Credits |
| 3 | Power Automate flow on a schedule (Graph through a custom connector or HTTP with Entra ID) | Delegated, or app-only `ServiceMessage.Read.All` | Runs unattended; you maintain the flow | Predictable, but can't judge free-text actions without an AI step; premium connector licensing |
| 4 | PowerShell script with Graph | Delegated or app-only | Simple to run and diff | Lists posts well; sorting actions would be keyword rules. Not built here |

Options 3 and 4 are not in this project.

## Before you deploy

| Item | Detail |
| --- | --- |
| **Prerequisites** | An Entra app for your MCP client with the [three required IT Admins MCP permissions](https://learn.microsoft.com/graph/mcp-server/get-started#required-permissions) plus `ServiceMessage.Read.All` |
| **Licensing** | IT Admins MCP: [no extra license](https://learn.microsoft.com/graph/mcp-server/overview). Release Communications MCP: [no license, no sign-in](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp). The Copilot you run it in needs its own license |
| **Permissions** | Delegated `ServiceMessage.Read.All`. Setting up the app needs Cloud Application Administrator or Application Administrator |
| **Security** | The IT Admins MCP also offers [write tools](https://learn.microsoft.com/graph/mcp-server/overview). Keep the app to `.Read` permissions apart from the three required ones, and set **Assignment required** on the enterprise app. MCP calls show in [Microsoft Graph activity logs](https://learn.microsoft.com/graph/mcp-server/overview) |
| **Governance** | Name an owner. Reports hold tenant message center content, so keep them out of source control and shared channels |
| **Known limits** | The IT Admins MCP is [global cloud only](https://learn.microsoft.com/graph/mcp-server/overview) (GCC High and DoD get a roadmap-only report). The roadmap data [refreshes daily](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp). Message center posts expire, so older ones may be gone |
| **Unsupported** | Marking posts read, creating tasks, or sending notices. This project only reads and reports |

## Same pattern for other products

One app, one permission (`-Solution WhatsNew`) and one Cowork OAuth registration cover all of them.

| Product | Skill |
| --- | --- |
| [Entra](../What%27s%20New%20in%20Entra/README.md) | `whats-new-in-entra` |
| [Exchange Online](../What%27s%20New%20in%20Exchange%20Online/README.md) | `whats-new-in-exchange-online` |
| [SharePoint](../What%27s%20New%20in%20SharePoint/README.md) | `whats-new-in-sharepoint` |
| [Defender](../What%27s%20New%20in%20Defender/README.md) | `whats-new-in-defender` |
| [Dynamics 365](../What%27s%20New%20in%20Dynamics%20365/README.md) | `whats-new-in-dynamics-365` |

## Overlap with the Copilot AI SME Skill

The [Copilot AI SME Skill](../Copilot%20AI%20SME%20Skill/README.md) has a lighter "what's new" digest that also reads blogs. Use this project when you want the admin action list.

## What's in this folder

| Folder or file | What it is |
| --- | --- |
| [Cowork/](Cowork/readme.md) | Plugin, skill, rules, report template and packaging script |
| [GitHub Copilot/](GitHub%20Copilot/readme.md) | Custom agent, MCP configuration and install script |
| [Microsoft 365 Copilot/](Microsoft%20365%20Copilot/readme.md) | Steps for Copilot Studio, Agent Builder and Copilot Chat, plus agent instructions |

## What's verified and what isn't

Checked on Dec 4, 2026.

**Tested:**

- The roadmap queries, against the live Release Communications MCP server.
- The message center queries and paging, against a live tenant, **through the older Microsoft MCP Server for Enterprise** (deprecated).

**Not tested:**

- **Reading the message center through the IT Admins MCP.** The test app lacked `ServiceMessage.Read.All` and got 403. Microsoft's pages describe this server for Entra, Intune and service availability and don't name the message center. Grant the permission and try one read before you rely on it.
- The plugin upload, the Copilot Studio, Agent Builder and Copilot Chat steps, and the install and packaging scripts in a real tenant.

## References

- [Microsoft MCP Server for IT Admins: overview](https://learn.microsoft.com/graph/mcp-server/overview) and [get started](https://learn.microsoft.com/graph/mcp-server/get-started)
- [Microsoft Release Communications MCP server](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp)
- [List serviceAnnouncement messages](https://learn.microsoft.com/graph/api/serviceannouncement-list-messages)
- [Message center in the Microsoft 365 admin center](https://learn.microsoft.com/microsoft-365/admin/manage/message-center)
- [Microsoft Copilot Roadmap](https://www.microsoft.com/microsoft-365/roadmap)
