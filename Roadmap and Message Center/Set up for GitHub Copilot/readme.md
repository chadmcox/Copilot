# Roadmap and Message Center in GitHub Copilot

Updated Dec 4, 2026

Use GitHub Copilot in VS Code or the Copilot CLI (command line interface). You get the shared skill and a custom agent. Read-only.

## Set up (about 10 minutes)

1. **App and permission** (once). Needs Cloud Application Administrator or Application Administrator. Run from this folder:

   ```powershell
   & "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -Client VSCode -Solution WhatsNew
   ```

   For the Copilot CLI use `-Client CopilotCLI`. Copy the **Application (client) ID**.

2. **Install** the skill and agent:

   ```powershell
   # Into your profile (all workspaces)
   .\Install-GitHubCopilotSkill.ps1

   # Or into one folder, with the MCP configuration written for you
   .\Install-GitHubCopilotSkill.ps1 -Scope Workspace -WorkspacePath "C:\Microsoft News" -McpClientId "<Application (client) ID>"
   ```

3. **MCP servers** (profile install only). In VS Code run **MCP: Open User Configuration** and add the three entries from [mcp.json](mcp.json), with your client ID.

   Copilot CLI: add to `~/.copilot/mcp-config.json`:

   ```json
   {
     "mcpServers": {
       "mcp-admin": {
         "type": "http",
         "url": "https://mcp.svc.cloud.microsoft/admin",
         "headers": {},
         "tools": ["*"],
         "oauthClientId": "<REGISTERED_APP_CLIENT_ID>",
         "oauthPublicClient": true
       },
       "microsoft-release-communications": {
         "type": "http",
         "url": "https://www.microsoft.com/releasecommunications/mcp",
         "headers": {},
         "tools": ["*"]
       },
       "microsoft-learn": {
         "type": "http",
         "url": "https://learn.microsoft.com/api/mcp",
         "headers": {},
         "tools": ["*"]
       }
     }
   }
   ```

4. **Role:** sign in with an account that has **Message Center Reader** or another [role that can read the message center](https://learn.microsoft.com/microsoft-365/admin/manage/message-center).

## Run it

In VS Code, open Copilot Chat, pick the **whats-new** agent, and ask:

```text
What's new for Microsoft, and what do I need to do about it?
```

Or type `/whats-new` to use the skill in your current agent. The report is saved in your workspace. Don't commit it.

## Create your own skill

From [Use Agent Skills in VS Code](https://code.visualstudio.com/docs/agent-customization/agent-skills):

1. Make a folder: `.github/skills/<skill-name>/` (shared with the repo) or `~/.copilot/skills/<skill-name>/` (only you).
2. Add `SKILL.md`. The `name` is lowercase with hyphens and must match the folder:

   ```markdown
   ---
   name: copilot-weekly-actions
   description: Lists this week's Copilot admin actions. Use when asked what needs doing for Copilot this week.
   ---

   1. Read message center posts about Copilot changed in the last 7 days with microsoft_graph_get.
   2. List only posts that ask the admin to do something, with the date and MC ID.
   3. Read-only. Don't change or send anything.
   ```

3. Try it with `/copilot-weekly-actions`.

Other ways: **Chat: Open Customizations > Skills > New Skill**, or `/create-skill` followed by a description.

## Create your own agent

A custom agent is a Markdown file with a persona and a tool list ([VS Code reference](https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference), [GitHub reference](https://docs.github.com/en/copilot/reference/custom-agents-configuration)).

1. Create `.github/agents/<name>.agent.md` (repo) or `~/.copilot/agents/<name>.agent.md` (only you).
2. Add front matter and instructions:

   ```markdown
   ---
   name: copilot-news
   description: Answers what is changing in Copilot. Read-only.
   tools:
     - read
     - mcp-admin/microsoft_graph_get
     - microsoft-release-communications/*
   ---

   Answer from the message center and the roadmap only. Never change anything.
   ```

3. Pick it in the chat agent picker.

**Recommendation:** list only the tools the agent needs. Name `mcp-admin/microsoft_graph_get` instead of `mcp-admin/*`, so the agent doesn't get the write tools.

**Skill or agent?** A skill is a repeatable procedure any agent can load. An agent is a persona with a fixed tool list. This project uses both: the agent limits the tools, the skill holds the steps.

## If it doesn't work

| Symptom | Fix |
| --- | --- |
| 403 reading messages | Add `ServiceMessage.Read.All` (step 1), activate your role, then restart the MCP server and sign in again |
| Tools missing | Check the server names are `mcp-admin`, `microsoft-release-communications` and `microsoft-learn`, and that Agent mode is on |
| Roadmap tool name not found | Some clients show `get_recent_roadmaps` instead of `get_recent_m365_roadmaps`. The skill accepts both |

## Files

| File | What it is |
| --- | --- |
| [whats-new.agent.md](whats-new.agent.md) | The custom agent |
| [mcp.json](mcp.json) | All three MCP servers |
| [Install-GitHubCopilotSkill.ps1](Install-GitHubCopilotSkill.ps1) | Installs the skill and agent |
| [../Set up for Copilot Cowork/plugin/skills/](../Set%20up%20for%20Copilot%20Cowork/plugin/skills/whats-new/SKILL.md) | The one copy of the skill and its product profiles |
