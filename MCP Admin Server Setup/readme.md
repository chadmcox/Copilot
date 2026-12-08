# Set up the Microsoft MCP Server for IT Admins

The Microsoft MCP Server for IT Admins (`https://mcp.svc.cloud.microsoft/admin`) replaces the Microsoft MCP Server for Enterprise (`/enterprise`), which Microsoft has deprecated. The old endpoint keeps working for a few months ([Overview](https://learn.microsoft.com/graph/mcp-server/overview)).

**What changed for this repo's solutions**

| Before (Enterprise MCP) | Now (IT Admins MCP) |
| --- | --- |
| `Grant-EntraBetaMCPServerPermission` provisioned the server and granted `MCP.<name>` scopes | Nothing to provision. Each client signs in with its own Entra app that holds Microsoft Graph delegated permissions (`<name>`) |
| VS Code used Microsoft's built-in app | VS Code needs its own app registration |
| Cowork scope `api://e8c77dc2-.../.default` | Three scopes written as the server URL plus the permission name (see the [Cowork readme](Cowork/readme.md)) |
| Read-only server | Read and write in clients that confirm writes. claude.ai, Claude Desktop and Claude mobile deny writes. The apps here hold only `.Read` permissions, so they can't change the tenant |

**Using Copilot Cowork?** Follow [Shared connectors for Copilot Cowork](Cowork/readme.md): one app and one OAuth client registration for every skill in this repo.

## Run it

You need **Cloud Application Administrator** or **Application Administrator**. The script is Graph only. It never removes a permission or a consent grant.

```powershell
# VS Code, for the Entra ID Checkup (both parts)
.\New-McpAdminApp.ps1 -Client VSCode -Solution EntraOperations, EntraSecurity

# Cowork: one app for every solution (see Cowork/readme.md for the rest of the setup)
.\New-McpAdminApp.ps1 -Client Cowork -Solution All -AppName "Microsoft Admin MCP - Cowork"

# Add another solution's permissions to an app you already made
.\New-McpAdminApp.ps1 -ApplicationId "<Application (client) ID>" -Solution BillingHealth
```

It prints the **Application (client) ID**. Put it in your MCP client. The solution readmes say where.

| Parameter | Values |
| --- | --- |
| `-Client` | VSCode, CopilotCLI, ClaudeCode, Claude, Cowork. Sets the redirect URI. Cowork is a Web (confidential) client, the others are public clients |
| `-Solution` | EntraOperations, EntraSecurity, AgentToolsHealth, AgentToolsCleanup, BillingHealth, WhatsNew, All |
| `-ApplicationId` | Update an existing app instead of creating one |
| `-NoConsent` | Add the permissions, but let an admin grant consent in the portal |

## Known limits

- **Grant size.** Entra rejects a consent grant whose scope string is over 8,000 characters. In testing it counted about twice the length of the permission names, so keep one app to about 3,700 characters of names. The script warns. Use a second app if you need more. This is observed, not documented.
- **Blocked areas.** Some Microsoft Graph areas return 403 even when the permission is consented. On Nov 30, 2026, the Agent 365 catalog (`/copilot/admin/catalog/packages`) and Copilot policy settings returned `AccessDenied: MCP app is not allowed to make a downstream call for workload ...`. The server blocks those workloads.
- **Microsoft 365 APIs** (mail, files, Teams) aren't supported. Microsoft points to Work IQ MCP for those.
- **Global cloud only.** The IT Admins MCP isn't available in GCC High, DoD or China.
- **Cowork.** Microsoft's setup page lists Copilot Studio and Microsoft Foundry as the server-hosted clients, not Copilot Cowork. The Cowork setup here is the Enterprise-era one with the new URL and scopes. Test it in your tenant.
- **Tested once.** On Nov 30, 2026 it ran against an existing app (`-ApplicationId`) in one tenant: it added 25 permissions and the consent grant read back correct. The create-new-app path and the Cowork, Claude and CopilotCLI clients haven't been run. Test those in a non-production tenant first.

## Sources

- [Get started with Microsoft MCP Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/get-started)
- [Overview of Microsoft MCP Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/overview)
- [Use Microsoft MCP Server for IT Admins from Copilot Studio](https://learn.microsoft.com/graph/mcp-server/use-it-admins-mcp-server-copilot-studio)
