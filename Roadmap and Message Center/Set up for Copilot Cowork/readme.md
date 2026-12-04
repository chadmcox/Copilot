# Roadmap and Message Center in Copilot Cowork

Updated Dec 4, 2026

Ask Copilot Cowork what is new for any Microsoft product and what you have to do about it. Cowork reads your message center through the Microsoft MCP Server for IT Admins the roadmap through the Microsoft Release Communications MCP server, and "What's new" pages through the Microsoft Learn MCP server. Read-only.

> Microsoft changes Cowork, plugins and these servers often. Test in your own tenant first.

## Short version

1. [Set up the app](#1-set-up-the-app-and-permission) and [register the OAuth client](#2-register-the-oauth-client) (admin, once).
2. [Build and upload the plugin](#3-build-and-upload-the-plugin).
3. Paste [the prompt](#the-prompt).

## The prompt

```text
What's new for Microsoft, and what do I need to do about it?

Worldwide cloud.
Put admin actions first, with dates. List each feature once.

This is read-only. Don't change anything, don't mark posts read, and don't send any email or Teams
message. Give me the HTML report from the skill's template and a short summary in chat.
```

Swap **Microsoft** for any [report name](../README.md#pick-a-report). Follow-ups: *"Only Entra and Defender."* *"Draft a note to the help desk for the items that need no admin action."* *"Make a task list with owners and due dates."*

To run it every week, ask Cowork to [schedule the prompt](https://learn.microsoft.com/copilot/cowork/use-cowork), for example every Monday at 8:00 AM.

## 1. Set up the app and permission

You need **Cloud Application Administrator** or **Application Administrator**. Run from this folder:

```powershell
# New app for Cowork
& "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -Client Cowork -Solution WhatsNew -AppName "Roadmap and Message Center - Cowork"

# Or add the permission to the app another plugin from this repo already uses
& "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -ApplicationId "<Application (client) ID>" -Solution WhatsNew
```

It adds `MCP.Server.Access`, `User.Read`, `EntitlementMgmt-SubjectAccess.ReadWrite` and `ServiceMessage.Read.All`. For a new app, then add a client secret under **Certificates & secrets** and copy the **Directory (tenant) ID**.

People who run the plugin need **Message Center Reader** or another [role that can read the message center](https://learn.microsoft.com/microsoft-365/admin/manage/message-center), a Microsoft 365 Copilot license and Cowork access.

## 2. Register the OAuth client

Skip this if you reuse a registration from another plugin in this repo that uses the same app.

> Microsoft's [IT Admins MCP setup](https://learn.microsoft.com/graph/mcp-server/get-started#supported-clients) lists Copilot Studio and Microsoft Foundry as server-hosted clients, not Copilot Cowork. Test this in your tenant.

[Teams Developer Portal](https://dev.teams.microsoft.com/tools) > **Tools > OAuth client registration > Register client**:

| Field | Value |
| --- | --- |
| Registration name | Roadmap and Message Center - IT Admins MCP |
| Base URL | `https://mcp.svc.cloud.microsoft/admin` |
| Restrict usage by org | Your organization |
| Restrict usage by app | Any Teams app |
| Client ID and secret | From step 1 |
| Authorization endpoint | `https://login.microsoftonline.com/<tenant ID>/oauth2/v2.0/authorize` |
| Token and refresh endpoint | `https://login.microsoftonline.com/<tenant ID>/oauth2/v2.0/token` |
| Scope | `https://mcp.svc.cloud.microsoft/admin/MCP.Server.Access https://mcp.svc.cloud.microsoft/admin/User.Read https://mcp.svc.cloud.microsoft/admin/EntitlementMgmt-SubjectAccess.ReadWrite offline_access` |
| PKCE | On |

Copy the **OAuth client registration ID**. The roadmap and Learn servers need no registration: the manifest sets their authorization to `None`.

## 3. Build and upload the plugin

```powershell
.\New-CoworkPluginPackage.ps1 -ReferenceId "<OAuth client registration ID>"
```

This writes **WhatsNew-Cowork.zip**. Upload it one of two ways:

- **For a group:** Microsoft 365 admin center > **Agents > Tools > Registry > Upload**, then scope it to your Copilot admins.
- **For yourself:** Cowork > **Plugins > Add > Upload**.

Test with: *"List the 3 newest message center posts."* Sign in when asked. If that works, paste the prompt.

## Create your own skill in Cowork

From [Use Copilot Cowork](https://learn.microsoft.com/copilot/cowork/use-cowork#cowork-skills), three ways:

| Way | Steps |
| --- | --- |
| Guided | **Plugins > Add > New skill**, then answer the questions |
| Chat | Ask: *"Help me create a skill that ..."*, then **Save** |
| File | Create `Documents/Cowork/skills/<skill-name>/SKILL.md` in your OneDrive |

A `SKILL.md` is a name, a description and the steps:

```markdown
---
name: copilot-weekly-actions
description: Lists this week's Copilot admin actions. Use when I ask "what do I need to do for Copilot this week".
---

1. Read message center posts about Copilot changed in the last 7 days.
2. List only the posts that ask the admin to do something, with the date and MC ID.
3. Don't send or change anything.
```

Tips:

- Write the description as **when to use it**. Cowork picks skills from it.
- Put long rules in a `references` subfolder and tell the skill when to read them.
- Test in a new conversation.
- Limits: 50 custom skills, 1 MB per `SKILL.md`, 20 companion files, 10 MB per skill.

**Upload this project's skill without the plugin:** run `.\New-CoworkPluginPackage.ps1 -SkillOnly`, then **Plugins > Add > Upload** and pick **whats-new.zip** ([upload a skill](https://learn.microsoft.com/copilot/cowork/cowork-customize#upload-a-skill-or-plugin)). The skill alone brings no connectors, so it can only read what another added plugin or your attachments provide.

## Agents in Cowork

I found no Microsoft documentation for adding your own agent file to Cowork. A Cowork [plugin](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development) is skills plus remote MCP connectors, and that is how this project packages the agent behavior. For a named agent, use [Set up for Copilot Chat and Agents](../Set%20up%20for%20Copilot%20Chat%20and%20Agents/readme.md) or [Set up for GitHub Copilot](../Set%20up%20for%20GitHub%20Copilot/readme.md).

Custom skills and plugins aren't available in Cowork on mobile.

## Files

| File | What it is |
| --- | --- |
| [plugin/manifest.json](plugin/manifest.json) | The skill plus the three MCP connectors |
| [plugin/skills/whats-new/SKILL.md](plugin/skills/whats-new/SKILL.md) | The steps and queries |
| [plugin/skills/whats-new/references/](plugin/skills/whats-new/references/rules.md) | Merge and action rules, and one profile per product |
| [plugin/skills/whats-new/assets/report-template.html](plugin/skills/whats-new/assets/report-template.html) | Report template |
| [New-CoworkPluginPackage.ps1](New-CoworkPluginPackage.ps1) | Builds the zip |

## Privacy

The plugin collects nothing. Cowork reads the message center as the signed-in person and reads public release data and documentation. Results stay in that person's Cowork session and OneDrive.

## Terms

Provided as is, with no warranty. Test in your own tenant before relying on it. The Release Communications MCP server is covered by the [Microsoft APIs Terms of Use](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp).

## Sources

- [Use Copilot Cowork](https://learn.microsoft.com/copilot/cowork/use-cowork) and [Customize Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-customize)
- [Build plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development)
- [Get started with the Microsoft MCP Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/get-started)
- [Microsoft Release Communications MCP server](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp)
- [Microsoft Learn MCP Server](https://learn.microsoft.com/training/support/mcp)
