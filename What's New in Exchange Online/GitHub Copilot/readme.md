# What's New in Exchange Online in GitHub Copilot

Updated Dec 4, 2026

## Set up (about 10 minutes)

1. **App and permission** (once). Needs Cloud Application Administrator or Application Administrator. Run from this folder, then copy the **Application (client) ID**:

   ```powershell
   & "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -Client VSCode -Solution WhatsNew
   ```

   Use `-Client CopilotCLI` for the Copilot CLI. Already have an app? Use `-ApplicationId "<Application (client) ID>"` instead of `-Client`.

2. **Install** the skill and agent:

   ```powershell
   # Into your profile (all workspaces)
   .\Install-GitHubCopilotSkill.ps1

   # Or into one folder, with the MCP configuration written for you
   .\Install-GitHubCopilotSkill.ps1 -Scope Workspace -WorkspacePath "C:\Exchange Online News" -McpClientId "<Application (client) ID>"
   ```

3. **MCP servers** (profile install only). VS Code: **MCP: Open User Configuration**, add the two entries from [mcp.json](mcp.json). Copilot CLI: see the [config in What's New in Copilot](../../What%27s%20New%20in%20Copilot/GitHub%20Copilot/readme.md#set-up-about-10-minutes). Skip this if you already added them.
4. **Role:** sign in with an account that has Message Center Reader or another [role that can read the message center](https://learn.microsoft.com/microsoft-365/admin/manage/message-center).

## Run it

In VS Code, open Copilot Chat, pick the **whats-new-in-exchange-online** agent, and ask:

```text
What's new in Exchange Online, and what do I need to do about it?
```

Or type `/whats-new-in-exchange-online`. The report is saved in your workspace. Don't commit it.

## If it doesn't work

| Symptom | Fix |
| --- | --- |
| 403 reading messages | Add `ServiceMessage.Read.All` (step 1), activate your role, restart the MCP server and sign in again |
| Tools missing | Server names must be `mcp-admin` and `microsoft-release-communications`, with Agent mode on |

## Create your own skill or agent

See [Create your own skill](../../What%27s%20New%20in%20Copilot/GitHub%20Copilot/readme.md#create-your-own-skill) and [Create your own agent](../../What%27s%20New%20in%20Copilot/GitHub%20Copilot/readme.md#create-your-own-agent).
