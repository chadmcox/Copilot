# What's New in Defender

Updated Dec 4, 2026

Two questions for a security admin: **what do I have to do**, and **what is coming**. A skill reads:

- Your tenant's **message center**, through the [Microsoft MCP (Model Context Protocol) Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/overview)
- The public **Microsoft 365 Roadmap** and **Azure Updates**, through the [Microsoft Release Communications MCP server](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp)

Each feature is listed once, and admin actions come **only** from your message center posts. Read-only. Same design as [What's New in Copilot](../What%27s%20New%20in%20Copilot/README.md).

## What it covers

Message center posts for **Microsoft Defender XDR** (extended detection and response), plus posts about any Defender product. Roadmap products **Microsoft Defender**, **Microsoft 365 Defender** and **Microsoft Defender for Office 365**. **Azure Updates** for Defender.

- The public roadmap is thin for Defender (nothing dated in the next 3 months on Dec 4, 2026), so most content comes from the message center.
- Not every Defender change is posted to the message center. See [What's new in Microsoft Defender XDR](https://learn.microsoft.com/defender-xdr/whats-new) and the per-product pages linked there. This project doesn't read them.
- Microsoft Sentinel is not covered.
- A message center post tagged for two products shows up in both products' reports.

## Run it

1. **Give the app the permission** (once for all the What's New projects). Needs Cloud Application Administrator or Application Administrator. Run from this folder:

   ```powershell
   & "..\MCP Admin Server Setup\New-McpAdminApp.ps1" -ApplicationId "<Application (client) ID>" -Solution WhatsNew
   ```

   No app yet? Replace `-ApplicationId "..."` with `-Client VSCode`.

2. **Sign in with a role that can read the message center**, such as Message Center Reader ([Message center](https://learn.microsoft.com/microsoft-365/admin/manage/message-center)).
3. **Pick where to run it:**

| Where | Guide |
| --- | --- |
| GitHub Copilot (VS Code, Copilot CLI) | [GitHub Copilot](GitHub%20Copilot/readme.md). Fastest to try |
| Copilot Cowork | [Cowork](Cowork/readme.md) |
| Microsoft 365 Copilot (Copilot Studio, Agent Builder, Copilot Chat) | [Microsoft 365 Copilot](Microsoft%20365%20Copilot/readme.md) |

## What you get

An HTML report: **Act by a date**, **Act before it rolls out**, **Check these**, what is coming by month, and what has no message center post. Open the [template](Cowork/plugin/skills/whats-new-in-defender/assets/report-template.html) in a browser to see it with made-up data. The merge and action rules are in [rules.md](Cowork/plugin/skills/whats-new-in-defender/references/rules.md); they are this project's choices, not Microsoft's.

## Before you deploy

| Item | Detail |
| --- | --- |
| **Prerequisites** | An Entra app for your MCP client with the [three required IT Admins MCP permissions](https://learn.microsoft.com/graph/mcp-server/get-started#required-permissions) plus `ServiceMessage.Read.All` |
| **Licensing** | IT Admins MCP: [no extra license](https://learn.microsoft.com/graph/mcp-server/overview). Release Communications MCP: [no license, no sign-in](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp). The Copilot you run it in needs its own license |
| **Permissions** | Delegated `ServiceMessage.Read.All` ([List messages](https://learn.microsoft.com/graph/api/serviceannouncement-list-messages)) |
| **Security** | The IT Admins MCP also offers [write tools](https://learn.microsoft.com/graph/mcp-server/overview). Keep the app to `.Read` permissions apart from the three required ones, and set **Assignment required** |
| **Governance** | Name an owner. Reports hold tenant message center content, so keep them out of source control and shared channels |
| **Known limits** | The IT Admins MCP is [global cloud only](https://learn.microsoft.com/graph/mcp-server/overview), so GCC High and DoD get public data only. 100 requests a minute per user |
| **Unsupported** | Marking posts read, creating tasks, or sending notices |

Design options (skill, Copilot Studio agent, Power Automate, script) are compared in [What's New in Copilot](../What%27s%20New%20in%20Copilot/README.md#design-choices).

## What's verified and what isn't

Checked on Dec 4, 2026.

**Tested:** the roadmap product names and the Azure Updates queries, against the live Release Communications MCP server.

**Not tested:**

- **Reading the message center through the IT Admins MCP.** Microsoft's pages for this server don't name the message center, and the test app lacked the permission.
- This project's skill run from start to finish, the scripts, and the plugin, Copilot Studio, Agent Builder and Copilot Chat uploads.
- Installing more than one What's New plugin in Cowork. Each declares the same two connectors.
