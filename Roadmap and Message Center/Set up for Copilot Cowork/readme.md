# Roadmap and Message Center in Copilot Cowork

Updated Dec 4, 2026

Ask Copilot Cowork what is new for any Microsoft product and what you have to do about it. Cowork reads your message center through the Microsoft MCP Server for IT Admins the roadmap through the Microsoft Release Communications MCP server, and "What's new" pages through the Microsoft Learn MCP server. Read-only.

> Microsoft changes Cowork, plugins and these servers often. Test in your own tenant first.

## Short version

1. [Set up the shared connectors](#1-set-up-the-shared-connectors) (admin, once).
2. [Build and upload the plugin](#2-build-and-upload-the-plugin).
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

## 1. Set up the shared connectors

Follow [Shared connectors for Copilot Cowork](../../MCP%20Admin%20Server%20Setup/Cowork/readme.md) once per tenant: one app, one OAuth client registration, one secret and the **Microsoft Admin Connectors** plugin. It holds the three MCP servers this report reads.

This report needs `ServiceMessage.Read.All`. An app set up with `-Solution All` already has it. If not, run from this folder:

```powershell
& "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -ApplicationId "<Application (client) ID>" -Solution WhatsNew
```

People who run the report need **Message Center Reader** or another [role that can read the message center](https://learn.microsoft.com/microsoft-365/admin/manage/message-center), a Microsoft 365 Copilot license and Cowork access.

## 2. Build and upload the plugin

```powershell
.\New-CoworkPluginPackage.ps1
```

This writes **WhatsNew-Cowork.zip**: the skill only, with no connector. Upload it in **Microsoft 365 admin center > Agents > Tools > Registry > Upload**, then scope it to your Copilot admins.

Then in Cowork, open **Plugins**, turn on **Microsoft Admin Connectors** (sign in) and **Roadmap and Message Center**. Test with: *"List the 3 newest message center posts."* If that works, paste the prompt.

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

**Upload this project's skill without the plugin:** run `.\New-CoworkPluginPackage.ps1 -SkillOnly`, then **Plugins > Add > Upload** and pick **whats-new.zip** ([upload a skill](https://learn.microsoft.com/copilot/cowork/cowork-customize#upload-a-skill-or-plugin)). A skill brings no connection of its own, so add the **Microsoft Admin Connectors** plugin too.

## Agents in Cowork

I found no Microsoft documentation for adding your own agent file to Cowork. A Cowork [plugin](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development) holds skills, remote MCP connectors or both. This project packages the skill and takes its connections from the shared connectors plugin. For a named agent, use [Set up for Copilot Chat and Agents](../Set%20up%20for%20Copilot%20Chat%20and%20Agents/readme.md) or [Set up for GitHub Copilot](../Set%20up%20for%20GitHub%20Copilot/readme.md).

Custom skills and plugins aren't available in Cowork on mobile.

## Files

| File | What it is |
| --- | --- |
| [plugin/manifest.json](plugin/manifest.json) | The skill. Connections come from the shared connectors plugin |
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
