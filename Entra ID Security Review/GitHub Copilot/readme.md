# Run the Entra ID security review in GitHub Copilot

Run the Entra ID security review from **GitHub Copilot in VS Code** (agent mode). It uses the same skill as the [Cowork setup](../Cowork/readme.md), so you get the same rules, scores, attack mapping and HTML report. Copilot reads your tenant live through the **Microsoft MCP Server for IT Admins**.

**Read-only.** The skill never changes your tenant, and VS Code asks you before it runs any tool.

> GitHub Copilot, VS Code and the IT Admins MCP server change often, and parts are in preview. Test this in your own tenant first.

## Short version

1. [Set up](#set-up-each-person-about-5-minutes) (about 5 minutes): get the files and run `Install-GitHubCopilotSkill.ps1` from this folder.
2. For the live review, add the IT Admins MCP server. An admin does the [tenant setup](#tenant-setup-for-the-it-admins-mcp-admin-once-per-tenant) once.
3. Open VS Code agent mode or the Copilot CLI and [ask Copilot to run it](#run-it). Copilot reads the tenant live through the IT Admins MCP.
4. Open the HTML report. Fix the BOD 25-01 items first; every finding names the attack it helps stop.

## Why use GitHub Copilot instead of Cowork

| | GitHub Copilot | Copilot Cowork |
| --- | --- | --- |
| IT Admins MCP setup | One script per tenant. VS Code needs its own app registration | App registration, Teams Developer Portal, plugin upload |
| Where results go | A folder on your computer | Your OneDrive Cowork folder |
| Licenses | A GitHub Copilot plan | A Microsoft 365 Copilot license with Cowork |
| Manual checks (admin center settings) | VS Code's browser tools can read them | Cowork's Edge browser access |
| Clouds | Global only (the IT Admins MCP is global only) | Global only |

## VS Code, the CLI, or something else?

| Where | Works? | Notes |
| --- | --- | --- |
| **VS Code** with GitHub Copilot, agent mode | **Yes (recommended)** | The skill and the IT Admins MCP both work |
| **GitHub Copilot CLI** (`copilot` in a terminal) | Explain, and live reads if you add the server | It reads the same `~/.copilot/skills` folder. For live reads, register the app with `-Client CopilotCLI` and add `mcp-admin` to `~/.copilot/mcp-config.json` with `oauthClientId` and `oauthPublicClient` set to `true` ([Microsoft's steps](https://learn.microsoft.com/graph/mcp-server/get-started#supported-clients)). Not tested here. Without it, the CLI can only explain a findings CSV you already have |
| Visual Studio | Not covered | Use VS Code |
| Copilot on github.com (cloud agent) | No | It runs in GitHub's cloud and can't sign in to your tenant |

## What you need

- **VS Code** with the **GitHub Copilot** extension, signed in to a GitHub account with Copilot, and Chat in **Agent** mode.
- **PowerShell** to run the installer (Windows PowerShell 5.1 or PowerShell 7). No modules needed.
- Membership in **Copilot Entra ID Operations Reader**, activated in PIM before you run the review. See [Who runs it](../README.md#who-runs-it-copilot-entra-id-operations-reader).
- The tenant setup below, done once by an admin.
- On **Copilot Business or Enterprise**, your GitHub org or enterprise must allow the **MCP servers in Copilot** policy.

## Set up (each person, about 5 minutes)

### 1. Get the files

Clone or download this repo, or download just the **Entra ID Security Review** folder. If you download only `Install-GitHubCopilotSkill.ps1`, it downloads the rest from GitHub.

### 2. Install the skill

```powershell
cd "Entra ID Security Review\GitHub Copilot"
.\Install-GitHubCopilotSkill.ps1                     # for you, in every workspace
.\Install-GitHubCopilotSkill.ps1 -Scope Workspace -WorkspacePath "C:\Entra Security Review"   # for one folder
```

| Scope | Installs to | Use when |
| --- | --- | --- |
| **User** (default) | `~/.copilot/skills/entra-id-security-review` | Just you. Works in any folder you open |
| **Workspace** | `<folder>/.github/skills/entra-id-security-review` and `<folder>/.vscode/mcp.json` | A shared folder your team opens in VS Code |

The skill folder holds SKILL.md, the rules, the source list and the report template. Run the installer again to update it.

### 3. Add the IT Admins MCP server

- **Workspace scope:** the installer already wrote `.vscode/mcp.json`. Open the folder in VS Code and start the server when asked.
- **User scope:** in VS Code run **MCP: Open User Configuration** and add the entry from [mcp.json](mcp.json) in this folder. Put your app's **Application (client) ID** in `oauth.clientId`. VS Code can't use the IT Admins MCP server without it.

VS Code opens a browser to sign in. Use your admin account, the one in Copilot Entra ID Operations Reader.

### 4. Test it

In Copilot Chat (Agent mode), type `/entra-id-security-review`. You should see the skill. Then ask *"Is SMS turned on as an authentication method in my tenant?"* Copilot should call `microsoft_graph_get`.

## Tenant setup for the IT Admins MCP (admin, once per tenant)

You need **Cloud Application Administrator** or **Application Administrator**. Microsoft's default Visual Studio Code app isn't supported by the IT Admins MCP server, so VS Code signs in with an app registration of your own ([Get started](https://learn.microsoft.com/graph/mcp-server/get-started#migrate-from-microsoft-mcp-server-for-enterprise)). Run this once in PowerShell:

```powershell
& "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -Client VSCode -Solution EntraSecurity
```

It creates a single-tenant app with the `http://localhost` redirect URI under **Mobile and desktop applications** (a public client, so no secret), adds the read-only Graph permissions this solution needs plus the three the server requires, and grants admin consent. It prints the **Application (client) ID**. Put it in `oauth.clientId` in mcp.json, or pass it to the installer with `-McpClientId`.

Already set up another solution in this repo for VS Code? Run the script again with `-ApplicationId "<Application (client) ID>"` and this solution's name to add its permissions to the same app. The MCP server acts as the signed-in person, so people still see only what their activated roles allow. The Copilot CLI uses the same app with `http://127.0.0.1` added to its manifest (`-Client CopilotCLI` does that).

## Run it

1. Activate **Copilot Entra ID Operations Reader** in PIM (My roles > Groups).
2. In Copilot Chat (Agent mode), paste [the prompt](../Cowork/readme.md#the-prompt), and add *"Save the report to C:\Entra Security Review."*
3. Approve the tool calls as they come. Copilot reads the tenant, applies the rules and builds **Entra ID Security Review.html** from the template, then gives you the score per area, the CISA BOD 25-01 count, the phishing-resistant admins %, the counts and the top 3 fixes.

To explain an earlier review, add the findings CSV from its **Export CSV** button to the chat and ask: *"Explain these Entra ID security review results and give me the top 3 fixes."* This also works in the Copilot CLI.

### Optional: read the manual checks in the browser

Several checks have no API through the MCP (federation settings, Entra Connect sync features, legacy MFA settings, SSPR, Restrict access to Microsoft Entra admin center, partner relationships). VS Code's browser tools let Copilot open those admin center pages and report what they're set to; the skill tells it to read only. Ask *"Also read the manual checks in the admin center."* Copilot opens the page in VS Code's integrated browser; sign in there yourself (with the group activated in PIM first). If Copilot has no browser tools, check that the VS Code setting **workbench.browser.enableChatTools** is on. To keep it to Microsoft sites, set **chat.agent.networkFilter** and list `entra.microsoft.com`, `portal.azure.com` and `admin.microsoft.com` in **chat.agent.allowedNetworkDomains**.

## Keep it read-only

- Approve each tool call yourself. Don't turn on auto-approve for this workspace.
- Copilot drafts notes to app owners but doesn't send them.
- The review changes nothing. Make the fixes yourself, with the right admin role activated in PIM.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `/entra-id-security-review` doesn't show up | Run **Developer: Reload Window**. Check the folder is `~/.copilot/skills/entra-id-security-review` (or `.github/skills/...` in the folder you opened) and has SKILL.md. Run **Chat: Open Customizations** to see the skills VS Code found |
| No `microsoft_graph_get` tool | Use Agent mode, not Ask. Run **MCP: List Servers** and start the server. Check the tools picker in Chat. On Copilot Business or Enterprise, ask your GitHub admin about the MCP servers policy |
| Sign-in says the app needs permission or admin approval | The tenant setup above hasn't been done |
| Many 403s | Activate Copilot Entra ID Operations Reader in PIM (My roles > Groups), sign out of the MCP server and back in, then try again |
| 403 "not authorized by the available scopes" on a few calls | Expected for federation settings, Entra Connect sync features, partner relationships and risky agents: the app doesn't hold the Graph permission, or the IT Admins MCP blocks that area. They're on the manual checklist |
| 403 that mentions a license on sign-in logs, risky users or risky service principals | The tenant doesn't have Entra ID P1, P2 or Workload ID. The review skips those checks and says so |

## What's in this folder

| File | What it is |
| --- | --- |
| [Install-GitHubCopilotSkill.ps1](Install-GitHubCopilotSkill.ps1) | Installs the skill for GitHub Copilot, and writes `.vscode/mcp.json` for a workspace |
| [mcp.json](mcp.json) | The IT Admins MCP entry for `.vscode/mcp.json`, if you'd rather copy it by hand |

The skill itself lives in [../Cowork/plugin/skills/entra-id-security-review](../Cowork/plugin/skills/entra-id-security-review/SKILL.md), so Cowork and GitHub Copilot always use the same rules.

## Privacy

The review describes your tenant's weak spots. Keep the output folder out of source control (this repo's `.gitignore` already skips the report and CSV files) and share it only with the people who need it. GitHub Copilot sends what it reads to its model to answer you, so follow your organization's rules for GitHub Copilot and tenant data.

## Sources

- [Use Agent Skills in VS Code](https://code.visualstudio.com/docs/agent-customization/agent-skills)
- [MCP configuration reference for VS Code](https://code.visualstudio.com/docs/agents/reference/mcp-configuration)
- [Extending GitHub Copilot Chat with MCP (the MCP servers policy)](https://docs.github.com/copilot/how-tos/context/model-context-protocol/extending-copilot-chat-with-mcp)
- [Get started with the Microsoft MCP Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/get-started)
- [Browser tools for GitHub Copilot in VS Code are generally available](https://github.blog/changelog/2026-07-01-browser-tools-for-github-copilot-in-vs-code-are-generally-available)
