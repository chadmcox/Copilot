# MCP setup: GitHub Copilot

Last verified: Tue Dec 1, 2026

Connect the Work IQ MCP server to the GitHub Copilot CLI and to GitHub Copilot in VS Code. Do the [admin setup checklist](admin-setup-checklist.md) first.

## Prerequisites

| Need | Detail |
| --- | --- |
| Node.js | Needed for the local `npx` route. The `microsoft/work-iq` README says Node.js 18 or later |
| Entra admin consent | For the Work IQ app. See the checklist |
| Billing | A usage-based billing plan in Copilot Studio, with an Azure subscription and resource group, and the user assigned to it |
| EULA | Accept the End User License Agreement on first run: `workiq accept-eula` |
| Microsoft 365 Copilot license | Some sources require it, some do not. See the note below |
| Supported version | Preview builds released before Tue Jun 16, 2026 (0.4.x and 0.5.x) are not supported. Upgrade to GA |

> [!NOTE]
> The license requirement differs by source. The Work IQ CLI page lists billing, not a license. The Work IQ API pages say usage is independent of Microsoft 365 Copilot licensing. The `microsoft/work-iq` README still says "Public Preview" while the Learn CLI page says GA on Tue Jun 16, 2026. Treat Learn as current and confirm with your Microsoft contact.

## Two ways to connect

| Option | Runs where | Use when |
| --- | --- | --- |
| Local (stdio) | `npx -y @microsoft/workiq mcp` on your machine | Default. Works in the CLI and VS Code |
| Remote (hosted) | `https://workiq.svc.cloud.microsoft/mcp` with Microsoft Entra OAuth | The client supports OAuth for remote servers. The Copilot CLI plugin uses this endpoint |

## GitHub Copilot CLI

1. Start the CLI.

   ```bash
   copilot
   ```

2. If prompted, sign in.

   ```text
   /login
   ```

3. Add the marketplace (one time).

   ```text
   /plugin marketplace add microsoft/work-iq
   ```

4. Install the plugin.

   ```text
   /plugin install workiq@work-iq
   ```

5. Restart the CLI. A browser window opens and shows **Authorization Successful**.
6. Check it loaded.

   ```text
   /mcp
   /skills
   ```

   You should see `workiq` in both. `/mcp` shows the endpoint `https://workiq.svc.cloud.microsoft/mcp`.

> [!NOTE]
> Two Learn pages give different marketplace commands. The Copilot CLI quickstart uses `microsoft/work-iq` and `workiq@work-iq` (above). The Work IQ CLI page uses `github/copilot-plugins` and `workiq@copilot-plugins`. If the first fails, try:
>
> ```text
> /plugin marketplace add github/copilot-plugins
> /plugin install workiq@copilot-plugins
> ```
>
> Verify which one your CLI version accepts, and tell your Microsoft contact if the pages still disagree.

### Or install the CLI with npm

1. Install.

   ```bash
   npm install -g @microsoft/workiq
   ```

2. Accept the license.

   ```bash
   workiq accept-eula
   ```

3. Test from the terminal.

   ```bash
   workiq ask -q "What meetings do I have tomorrow?"
   ```

4. To update later: `npm update -g @microsoft/workiq`.

To run the MCP server without installing it: `npx -y @microsoft/workiq mcp`.

## GitHub Copilot in VS Code

### Quickest: the install link

Microsoft publishes an install link on the [Work IQ CLI page](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/cli#install-in-vs-code). It adds a local server named `workiq` that runs `npx -y @microsoft/workiq mcp`.

### Manual: `.vscode/mcp.json`

1. In your workspace, create `.vscode/mcp.json`. To make it available in every workspace, run **MCP: Open User Configuration** from the Command Palette instead.
2. Add the server.

   ```json
   {
     "servers": {
       "workiq": {
         "type": "stdio",
         "command": "npx",
         "args": ["-y", "@microsoft/workiq", "mcp"]
       }
     }
   }
   ```

3. Select **Start** above the server entry. Sign in when prompted.
4. Open Copilot Chat, switch to **Agent** mode, select **Configure tools** and confirm `workiq` is on.

> [!NOTE]
> The planning brief and the Learn CLI page show this entry with `"tools": ["*"]` and no `type`. That is the portable `mcpServers` style that the Copilot CLI and `.mcp.json` files use. VS Code's `.vscode/mcp.json` uses a top-level `servers` key and, per VS Code's configuration reference, does not list `tools` as a field. Use the version above for VS Code. The same VS Code page labels the `servers` format as deprecated for the Local harness, which it says is being removed in February 2027. Verify before you standardize on it.

Portable form (for the Copilot CLI config file or a `.mcp.json`):

```json
{
  "mcpServers": {
    "workiq": {
      "command": "npx",
      "args": ["-y", "@microsoft/workiq", "mcp"],
      "tools": ["*"]
    }
  }
}
```

> [!NOTE]
> Verify: the exact file path for the Copilot CLI's own MCP config. The marketplace plugin writes it for you, so prefer the plugin.

### Remote endpoint in VS Code

Microsoft says GitHub Copilot in VS Code supports a remote connection to the Work IQ MCP server. It does not publish a ready-made config for it.

> [!NOTE]
> Verify: the entry below follows VS Code's HTTP server format. I did not test it. The server advertises its sign-in settings through its `/.well-known/oauth-protected-resource` address, so clients that support OAuth discovery can sign in. If VS Code asks for a client ID, ask your Microsoft contact which Microsoft-published client to use. Do not reuse another app's client ID.

```json
{
  "servers": {
    "workiq-remote": {
      "type": "http",
      "url": "https://workiq.svc.cloud.microsoft/mcp"
    }
  }
}
```

## Try it

| Prompt | What it tests |
| --- | --- |
| What meetings do I have tomorrow? | Calendar |
| Summarize emails from `<name>` about the budget | Mail |
| Show my highest-priority open cases | Dynamics 365 Customer Service |
| How many opportunities close next month? | Dynamics 365 Sales |

The first request can ask you to sign in with Microsoft Entra.

If no Dynamics 365 data comes back, go to [Troubleshooting](admin-setup-checklist.md#troubleshooting).

## Write access

Reads work out of the box. Creating, updating or deleting records, or sending mail, is blocked by default by Work IQ MCP tenant policy. Ask the AI Administrator before you test writes, and use test data. For exact reads or bulk changes, use the source API or the Dataverse MCP server instead.

## Before you deploy

| Area | What to confirm |
| --- | --- |
| Prerequisites | Node.js, Entra admin consent, EULA accepted |
| Licensing | Usage-based billing plan and user assignment. License question confirmed with Microsoft |
| Permissions | Dataverse security role for each user. The tool never gets more than the user has |
| Security | Work IQ MCP policy set. Write operations decided. App Access Control reviewed |
| Governance | Microsoft 365 admin center **Agents** > **Tools** reviewed. Spending policy in place |
| Known limits | No retrieval-only mode. `retrieve` does not search Dataverse. Preview builds before Jun 16, 2026 are unsupported |

## References

- [Microsoft Work IQ CLI](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/cli)
- [Connect GitHub Copilot CLI to the Work IQ MCP server](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/mcp/quickstart/github-copilot-cli)
- [Work IQ MCP overview](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/mcp/overview)
- [Work IQ MCP tool reference](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/mcp/tool-reference)
- [Work IQ API overview](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/api-overview)
- [VS Code MCP configuration reference](https://code.visualstudio.com/docs/agents/reference/mcp-configuration)
- [microsoft/work-iq on GitHub](https://github.com/microsoft/work-iq)
- [Sample config files](examples/)
