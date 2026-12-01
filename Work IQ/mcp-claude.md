# MCP setup: Claude

Last verified: Tue Dec 1, 2026

Connect the Work IQ MCP server to Claude Code and Claude Desktop. Do the [admin setup checklist](admin-setup-checklist.md) first.

## Security: read this first

> [!WARNING]
> Work IQ checks Microsoft 365 permissions before it returns data. Once the data reaches Claude, it is handled under your organization's agreement with Anthropic and Claude's data settings, not the Microsoft 365 compliance boundary. Disconnecting or revoking consent does not delete earlier conversations.

Before you connect Claude:

1. The customer confirms this is acceptable under its data-handling and AI policies.
2. Scope the access. Block the Work IQ MCP tools and workloads the customer does not need (see the checklist, **Agents** > **Tools**).
3. Keep Work IQ MCP tenant policy read-only unless you have a tested reason to allow writes.
4. Restrict sign-in to named users or groups on your app registration.
5. Review Claude's tool approval prompts. Do not set tools to auto-approve for writes.

## Which route to use

| Client | Route | Status | Use when |
| --- | --- | --- | --- |
| Claude Code | Local stdio (`npx -y @microsoft/workiq mcp`) | Documented by Microsoft for MCP clients | Default |
| Claude Desktop | Local stdio in `claude_desktop_config.json` | Same command, Claude's config format | Default for a single user |
| Claude (web or Desktop), organization or personal account | Remote custom connector to `https://workiq.svc.cloud.microsoft/mcp` with your own Entra app | Documented by Microsoft. Has a known compatibility issue, see Troubleshooting | You need a hosted connector, or the organization manages Claude centrally |
| Claude Code | Remote HTTP with your own Entra app | Verify. Not documented by Microsoft | Only after the connector route works |

Local stdio is the simplest and best-documented path. Use remote only when you need it.

## Prerequisites

Same as GitHub Copilot, plus the Claude-specific items:

| Need | Detail |
| --- | --- |
| Node.js | For the local route |
| Entra admin consent | For the Work IQ app (local route) or for your own app registration (remote route) |
| Billing | Usage-based billing with a spending policy covering the users and the service **Work IQ API for custom apps and agents** |
| EULA | `workiq accept-eula` on first local run |
| Claude plan | Remote route: access to custom remote MCP connectors. On Team or Enterprise, an Owner or other authorized role adds the connector |

## Claude Code (local stdio)

1. Add the server for yourself, in every project.

   ```bash
   claude mcp add --transport stdio --scope user workiq -- npx -y @microsoft/workiq mcp
   ```

   Everything after `--` is the server command. Options such as `--transport` and `--scope` go before the server name.

2. Or add it for one project and share it through version control.

   ```bash
   claude mcp add --transport stdio --scope project workiq -- npx -y @microsoft/workiq mcp
   ```

   This writes `.mcp.json` in the project root. Claude Code asks for approval before it uses a project-scoped server.

3. Check it.

   ```bash
   claude mcp list
   claude mcp get workiq
   ```

   Inside Claude Code, `/mcp` shows status.

4. Accept the EULA once, then ask a question.

   ```bash
   npx -y @microsoft/workiq accept-eula
   ```

Scopes:

| Scope | Visible in | Stored in |
| --- | --- | --- |
| `local` (default) | The current project, only for you | `~/.claude.json`, under the project path |
| `project` | The current project, shared | `.mcp.json` in the project root |
| `user` | All your projects | `~/.claude.json` |

If the same server is defined in more than one scope, local wins, then project, then user.

To remove it: `claude mcp remove workiq`.

> [!NOTE]
> Verify: on native Windows (not WSL), Claude Code may need `npx` wrapped as `cmd /c npx ...`. I could not confirm the exact current wording in Claude's docs. Test on Windows before you publish a Windows instruction.

Sample project file: [claude-code.mcp.json](examples/claude-code.mcp.json).

## Claude Desktop (local stdio)

1. In Claude Desktop open **Settings** > **Developer** > **Edit Config**. This opens `claude_desktop_config.json`.

   | OS | File location |
   | --- | --- |
   | macOS | `~/Library/Application Support/Claude/claude_desktop_config.json` |
   | Windows | `%APPDATA%\Claude\claude_desktop_config.json` |

   Claude Desktop's own documentation lists macOS and Windows. It says Claude Desktop is available for Linux, but does not give a Linux path. Use **Edit Config** there.

2. Add the server.

   ```json
   {
     "mcpServers": {
       "workiq": {
         "command": "npx",
         "args": ["-y", "@microsoft/workiq", "mcp"]
       }
     }
   }
   ```

   If the file already has `mcpServers`, add only the `workiq` entry.

3. Quit Claude Desktop completely and start it again.
4. Open the connectors menu in the chat box and confirm `workiq` is listed.
5. Ask: `Use Work IQ to show my meetings for today. Don't create or change anything.`

If the server does not start, logs are in `~/Library/Logs/Claude` (macOS) or `%APPDATA%\Claude\logs` (Windows). `mcp.log` covers connection errors and `mcp-server-workiq.log` has the server's output.

Sample file: [claude_desktop_config.json](examples/claude_desktop_config.json).

## Remote custom connector (Claude web and Desktop)

Microsoft documents this route. It uses an Entra app that your organization owns.

Values you need:

| Setting | Value |
| --- | --- |
| Remote MCP server URL | `https://workiq.svc.cloud.microsoft/mcp` (include `/mcp`) |
| Work IQ resource application ID | `fdcc1f02-fc51-4226-8753-f668596af7f7` (Microsoft's API, not your client ID) |
| Work IQ application ID URI | `api://workiq.svc.cloud.microsoft` |
| Scopes to check | `offline_access` and `api://workiq.svc.cloud.microsoft/WorkIQAgent.Ask` |
| Redirect URI | `https://claude.ai/api/mcp/auth_callback` |
| Redirect platform | **Web** |
| Client credential | The client secret **Value**, not the secret ID |

Steps:

1. **Register the client app.** Microsoft Entra admin center > **App registrations** > **New registration**. Name it clearly (for example "Work IQ custom connector for Claude"). Choose single tenant. Add the **Web** redirect URI above. Record the Application (client) ID as `{client-id}` and assign an owner.
2. **Add the permission.** On your app, **API permissions** > **Add a permission** > **APIs my organization uses**. Search for the Work IQ resource application ID. Choose **Delegated permissions** > `WorkIQAgent.Ask`. Do not add Microsoft Graph mail, file or chat permissions.
3. **Grant admin consent.** A Cloud Application Administrator or higher selects **Grant admin consent** and checks the permission list.
4. **Create a client secret.** Use the shortest expiry your rotation process allows. Copy the **Value** into your secret store. Do not paste it in chat, a ticket or a repository.
5. **Restrict sign-in.** Enterprise applications > your app > **Properties** > **Assignment required** = **Yes**. Assign the approved users or groups. Review Conditional Access.
6. **Set up billing.** Add an identity-based spending policy for **Work IQ API for custom apps and agents** covering those users.
7. **Add the connector in Claude.** For Team or Enterprise, an admin goes to **Organization settings** > **Connectors** > **Add** > **Custom** > **Web**. For an eligible individual account, go to **Customize** > **Connectors** > **Add custom connector**. Enter the URL. For authentication choose sign-in, not "No sign in". Choose **Use your own OAuth client** and enter `{client-id}` and the secret Value. Do not put a token or secret in request headers.
8. **Connect and test.** Each user opens **Customize** > **Connectors**, selects the connector and signs in. Confirm the app name on the Microsoft sign-in page is yours. Test with a read-only prompt.
9. **Check the logs.** Look for the sign-in in your app's Entra sign-in logs. Test again after the access token expires, and with an unassigned user to confirm they are blocked.

`WorkIQAgent.Ask` is not read-only. It covers read and write access to what the user can reach. Limit writes with Work IQ MCP tenant policy and Claude's tool approvals.

Claude says editing a custom connector means removing and re-adding it. Plan for that when you rotate the secret.

### Remote from Claude Code (not documented by Microsoft)

> [!NOTE]
> Verify: Claude Code supports remote HTTP servers with pre-registered OAuth credentials (`--client-id`, `--client-secret`, `--callback-port`). Microsoft documents only the claude.ai redirect URI for Work IQ. Claude Code uses a `http://localhost:{port}/callback` redirect, which would also have to be registered on your Entra app. I did not test this. Try it only in a non-production tenant, and never as a replacement for a documented route.

```bash
claude mcp add --transport http \
  --client-id {client-id} --client-secret --callback-port 8080 \
  workiq https://workiq.svc.cloud.microsoft/mcp
```

The `--client-secret` flag prompts for the secret. Do not put it on the command line.

## Try it

| Prompt | What it tests |
| --- | --- |
| What meetings do I have tomorrow? | Calendar |
| Summarize emails from `<name>` about the budget | Mail |
| Show my highest-priority open cases | Dynamics 365 Customer Service |
| How many opportunities close next month? | Dynamics 365 Sales |

## Troubleshooting

See the shared table in the [admin setup checklist](admin-setup-checklist.md#troubleshooting). Claude-specific:

| Symptom | What to check |
| --- | --- |
| Redirect URI mismatch | The URI must be exactly `https://claude.ai/api/mcp/auth_callback` under the **Web** platform. Check scheme, case and trailing slash |
| Invalid client or secret | Use the secret **Value**, not the ID. Check expiry |
| `AADSTS9010010` or `invalid_target` | Claude sends the server URL as the OAuth `resource` value. Entra can reject it when it is not registered on the API. This is a Microsoft-owned API. Collect the error, time and correlation ID and contact Microsoft support. Do not change your app's Application ID URI |
| Discovery picks `/organizations` or `/common` for a single-tenant app | Stop. Confirm support with Microsoft and Anthropic. Do not loosen tenant restrictions |
| Sign-in works but a tool is denied | Check that `WorkIQAgent.Ask` was granted and appears in the token, then tenant policy and the user's own access |
| Works, then fails later | Secret expired, consent changed, or the user must reconnect |
| Local server will not start | Run `npx -y @microsoft/workiq mcp` in a terminal. Check Node.js, the EULA, and consent (`AADSTS650052` means run Microsoft's tenant scripts) |

## Before you deploy

| Area | What to confirm |
| --- | --- |
| Prerequisites | Node.js (local), Entra consent, EULA, your own app registration (remote) |
| Licensing | Usage-based billing and a spending policy. Claude subscription is separate and is not covered by Microsoft billing |
| Permissions | Dataverse roles per user. Assignment required on the Entra app |
| Security | Data-handling approval for Claude. Read-only policy. Tool-level blocks. No secrets in headers, prompts or repos |
| Governance | Microsoft 365 admin center **Agents** > **Tools** reviewed. App Access Control for Dataverse reviewed |
| Known limits | `invalid_target` issue on the remote route. Claude connectors are re-created to edit. No retrieval-only mode. `retrieve` does not search Dataverse |

## References

- [Connect and use Work IQ in Claude](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/claude)
- [Microsoft Work IQ CLI](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/cli)
- [Work IQ API permissions reference](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/permissions)
- [Enable your tenant for Work IQ](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/enable-work-iq)
- [Dynamics 365 ERP in Work IQ (preview)](https://learn.microsoft.com/en-us/dynamics365/fin-ops-core/dev-itpro/copilot/erp-in-work-iq)
- [Claude Code: connect to tools via MCP](https://code.claude.com/docs/en/mcp)
- [Claude Desktop: connect to local MCP servers](https://modelcontextprotocol.io/docs/develop/connect-local-servers)
- [Claude: custom connectors using remote MCP](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp)
- [Sample config files](examples/)
