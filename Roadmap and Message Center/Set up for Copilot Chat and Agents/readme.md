# Roadmap and Message Center in Microsoft 365 Copilot

Updated Dec 4, 2026

How to create the skill and the agent in Copilot Studio, Agent Builder and Copilot Chat. None of these steps have been tested in a tenant by this project.

## Pick one

| Rank | Option | Reads the message center live? | Tradeoff |
| --- | --- | --- | --- |
| 1 (recommended) | [Copilot Studio agent](#create-the-agent-in-copilot-studio) | Yes. Microsoft [documents this connection](https://learn.microsoft.com/graph/mcp-server/use-it-admins-mcp-server-copilot-studio) | Most setup: custom connector and federated credential |
| 2 | Declarative agent with MCP actions ([build](https://learn.microsoft.com/plugins/build-mcp-plugins)) | Possible. I found no Microsoft article pairing it with the IT Admins MCP | Pro-code; test authentication yourself |
| 3 | [Agent Builder agent](#create-the-agent-in-agent-builder) | No. I found no Agent Builder article for adding an MCP server | No code, minutes. Works on posts you paste or attach |
| 4 | [Copilot Chat skill](#upload-the-skill-to-copilot-chat) | No, unless an enabled connector provides it | Fastest. Personal only, Microsoft Copilot (Premium) |

## Get the skill file

From the [Set up for Copilot Cowork](../Set%20up%20for%20Copilot%20Cowork) folder:

```powershell
.\New-CoworkPluginPackage.ps1 -SkillOnly
```

This writes **whats-new.zip** with `SKILL.md` at the root.

## Upload the skill to Copilot Chat

From [Build skills for Copilot Chat](https://learn.microsoft.com/plugins/build-copilot-chat-skills):

1. Open [Copilot Chat](https://copilot.cloud.microsoft/chat) > **Agents > More agents**.
2. Select the drop-down beside **Add**, then **Upload skill**.
3. Choose the zip, then ask *"What's new for Entra?"* and paste or attach message center posts.

Needs Microsoft Copilot (Premium). Not supported in tenants that use Purview Information Barriers.

## Create the agent in Agent Builder

1. In [Copilot chat](https://m365.cloud.microsoft), select **Agents & Skills > New agent**.
2. **Configure** tab: name it *What's New* and paste [agent-instructions.md](agent-instructions.md) into the instructions (the limit is 8,000 characters).
3. Expand **Skills > Add** and upload the zip ([Add skills in Agent Builder](https://learn.microsoft.com/plugins/agent-builder-add-skills)). Up to 8 skills per agent, 50 MB per zip.
4. Test on **Try it** with pasted message center posts. Share it only with admins.

## Create the agent in Copilot Studio

Copilot Studio has two agent types today, and Microsoft's articles cover different parts of each:

| Agent type | IT Admins MCP | Skill upload |
| --- | --- | --- |
| Standard | [Documented](https://learn.microsoft.com/graph/mcp-server/use-it-admins-mcp-server-copilot-studio) | Not used here. The instructions file carries the rules |
| New experience (preview, usage-based billing) | [Any MCP server by URL](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/tools-add-mcp-server). IT Admins sign-in not documented there | [Documented](https://learn.microsoft.com/microsoft-copilot-studio/agents-experience/skills-add-existing) |

**Recommendation:** start with a standard agent, because its sign-in steps are documented.

### Before you start

- A **Developer** or **Sandbox** environment where data loss prevention (DLP) policies allow the custom connector.
- Your own app registration with the three required permissions and `ServiceMessage.Read.All`. Follow Microsoft's article to register it, then run:

  ```powershell
  & "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -ApplicationId "<Application (client) ID>" -Solution WhatsNew
  ```

### Standard agent

1. Create an agent in [Copilot Studio](https://copilotstudio.microsoft.com). Paste [agent-instructions.md](agent-instructions.md) as the instructions.
2. Add the **IT Admins MCP**: follow [Microsoft's article](https://learn.microsoft.com/graph/mcp-server/use-it-admins-mcp-server-copilot-studio) end to end (OAuth 2.0 manual, redirect URI, Power Apps connector security, federated credential).
3. Add the **Release Communications MCP**: **Tools > Add a tool > Model Context Protocol** ([how](https://learn.microsoft.com/microsoft-copilot-studio/mcp-add-existing-server-to-agent)). URL `https://www.microsoft.com/releasecommunications/mcp`, authentication **None**.
4. Add the **Microsoft Learn MCP** the same way. URL `https://learn.microsoft.com/api/mcp`, authentication **None**.
5. **Test** with *"What's new for Microsoft and what do I need to do?"* and check the tool calls.
6. Publish: **Channels > Microsoft Copilot and Microsoft Teams**. An admin then [approves it](https://learn.microsoft.com/copilot/manage/copilot-agent-store).

### New experience agent (preview)

1. Create the agent and paste the instructions.
2. **Build > Tools > Add > Model Context Protocol** for each server.
3. **Build > Skills > Add skill > Upload a skill**, and choose the zip.
4. Test in **Preview**, then publish from **Channels**.

## Authentication, authorization, scale, upkeep

| Topic | Detail |
| --- | --- |
| Authentication | IT Admins MCP: delegated OAuth 2.0 with your app. Release Communications MCP: [none](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp). Learn MCP: [none](https://learn.microsoft.com/training/support/mcp) |
| Authorization | Each user reads only what their own roles allow. They need [message center access](https://learn.microsoft.com/microsoft-365/admin/manage/message-center) |
| Scale | The IT Admins MCP [limits each user to 100 requests a minute](https://learn.microsoft.com/graph/mcp-server/overview). A 30-day run can read hundreds of posts, so keep the window short |
| Upkeep | Change the rules in the skill and in agent-instructions.md together |
| Licensing | Standard agents: see [Copilot Studio licensing](https://learn.microsoft.com/microsoft-copilot-studio/billing-licensing) and [billing rates](https://learn.microsoft.com/microsoft-copilot-studio/requirements-messages-management), including what Microsoft 365 Copilot users aren't charged for |
| Governance | Share with admins only. Answers contain tenant message center content |

## Create your own skill or agent: the short version

- **Skill:** a `SKILL.md` with `name`, `description` and numbered steps, plus optional files. For Copilot Chat and Agent Builder, keep it under 20,000 characters and zip it with `SKILL.md` at the root. You can also [create one by describing it to Copilot](https://support.microsoft.com/en-us/microsoft-365-copilot/create-edit-skills-copilot).
- **Agent:** a name, instructions (who it helps, what it may do, how to answer), then tools or knowledge, then test, then share. Start in Agent Builder; move to Copilot Studio when it needs to call an MCP server or connector.
