# Shared connectors for Copilot Cowork

Updated Dec 4, 2026

Set up sign-in **once** for every Cowork skill in this repo: one Entra app, one OAuth client registration, one secret and one connectors plugin. The solution plugins carry skills only.

| Connector in this plugin | What it reads | Sign-in |
| --- | --- | --- |
| Microsoft MCP Server for IT Admins | Microsoft Graph, as the signed-in admin | The shared app |
| Microsoft Release Communications MCP server | Public Microsoft 365 Roadmap and Azure Updates | None |
| Microsoft Learn MCP server | Public Microsoft documentation | None |

Microsoft documents [connector-only and skills-only plugins](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development#packaging-patterns). It doesn't describe, that I found, a skill using a connector that another plugin added. That worked in one test on Dec 4, 2026. Test it in your tenant.

> Microsoft's [IT Admins MCP setup](https://learn.microsoft.com/graph/mcp-server/get-started#supported-clients) lists Copilot Studio and Microsoft Foundry as the server-hosted clients, not Copilot Cowork. This setup hasn't completed a sign-in test yet.

## 1. Register one app

You need **Cloud Application Administrator** or **Application Administrator**. Run from this folder:

```powershell
& "..\New-McpAdminApp.ps1" -Client Cowork -Solution All -AppName "Microsoft Admin MCP - Cowork"
```

The script is Graph only. It signs in with `Application.ReadWrite.All` and `DelegatedPermissionGrant.ReadWrite.All`, creates a single-tenant app with the Cowork redirect URI as a **Web** platform, adds the permissions and grants admin consent. It only adds; it never removes one.

**Already have an app from an earlier setup?** Reuse it. Pass `-ApplicationId "<Application (client) ID>"` instead of `-AppName`, and check that it has the **Web** redirect URI `https://teams.microsoft.com/api/platform/v1.0/oAuthRedirect`.

Then in the **Microsoft Entra admin center > App registrations**, open the app:

1. **Overview**: copy the **Directory (tenant) ID**.
2. **Certificates & secrets > New client secret**. Copy the secret **Value**, not the Secret ID. Note when it expires.

## 2. Register one OAuth client

[Teams Developer Portal](https://dev.teams.microsoft.com/tools) > **Tools > OAuth client registration > Register client**:

| Field | Value |
| --- | --- |
| Registration name | Microsoft Admin MCP - Cowork |
| Base URL | `https://mcp.svc.cloud.microsoft/admin` |
| Restrict usage by org | Your organization |
| Restrict usage by app | **Any Teams app** (a specific app made every tool call fail with 404). The portal describes this choice as meant for testing |
| Client ID and secret | From step 1 |
| Authorization endpoint | `https://login.microsoftonline.com/TENANT-ID/oauth2/v2.0/authorize`, with **TENANT-ID replaced by your Directory (tenant) ID** |
| Token and refresh endpoint | `https://login.microsoftonline.com/TENANT-ID/oauth2/v2.0/token`, with TENANT-ID replaced the same way |
| Scope | `https://mcp.svc.cloud.microsoft/admin/MCP.Server.Access https://mcp.svc.cloud.microsoft/admin/User.Read https://mcp.svc.cloud.microsoft/admin/EntitlementMgmt-SubjectAccess.ReadWrite offline_access` |
| PKCE | On |

Save, then copy the **OAuth client registration ID**. The scope is only the three [required permissions](https://learn.microsoft.com/graph/mcp-server/get-started#required-permissions). Don't add the read permissions here; the server uses what you consented to on the app.

## 3. Build and upload the plugin

```powershell
.\New-CoworkPluginPackage.ps1 -ReferenceId "<OAuth client registration ID>"
```

This writes **AdminConnectors-Cowork.zip**. In the **Microsoft 365 admin center > Agents > Tools > Registry**, select **Upload**, choose the zip, and scope it to **specific users or groups**: the admins who run these skills. Don't pick all users.

## 4. Test it

1. In Copilot Cowork, open **Plugins**, turn on **Microsoft Admin Connectors** and sign in.
2. Start a task and ask: *"List the 3 newest message center posts."*
3. Then set up the solution you want: [Agent and Tools Health Check](../../Agent%20and%20Tools%20Health%20Check/Cowork/readme.md), [Agent and Tools Cleanup](../../Agent%20and%20Tools%20Cleanup/Cowork/readme.md), [Billing Health Check](../../Billing%20Health%20Check/Cowork/readme.md), [Entra ID Operations Report](../../Entra%20ID%20Operations%20Report/Cowork/readme.md), [Entra ID Security Review](../../Entra%20ID%20Security%20Review/Cowork/readme.md) or [Roadmap and Message Center](../../Roadmap%20and%20Message%20Center/Set%20up%20for%20Copilot%20Cowork/readme.md).

| If sign-in or tool calls fail with | Check |
| --- | --- |
| **AADSTS7000215** invalid client secret (in the Entra sign-in logs) | The registration holds the secret **Value** of this app, not the Secret ID or another app's secret |
| **AADSTS90013** | An endpoint still has `TENANT-ID` in it |
| 404 on every tool call | **Restrict usage by app** is **Any Teams app** |

Microsoft's [plugin authentication troubleshooting](https://learn.microsoft.com/microsoft-365/copilot/extensibility/plugin-authentication-troubleshooting) lists other causes.

## Security: what one app means

- **One permission set.** `-Solution All` puts every solution's Graph delegated permissions on one app (27 on Dec 4, 2026), and any skill that can use the connector can use all of them. They're read permissions, except `EntitlementMgmt-SubjectAccess.ReadWrite`, which the server requires so a user can request an access package.
- **Delegated only.** A person can't read more than their own roles allow.
- **Only want some solutions?** List them: `-Solution BillingHealth, WhatsNew`.
- **Recommended:** on the enterprise app set **Assignment required** to **Yes** and assign only your admins, apply Conditional Access, watch the sign-in logs, and give the secret an owner and an expiry reminder.

## Moving from one app per solution

1. Do steps 1 to 4 above, reusing one of your apps if you like.
2. Rebuild each solution plugin and upload it as an update. The new packages have no connector.
3. When every solution works, remove the old OAuth client registrations, client secrets and app registrations you no longer use.

## Files

| File | What it is |
| --- | --- |
| [plugin/manifest.json](plugin/manifest.json) | The three connectors, no skills |
| [New-CoworkPluginPackage.ps1](New-CoworkPluginPackage.ps1) | Builds the zip with your registration ID |

## Privacy

The plugin collects nothing. Cowork calls Microsoft Graph as the signed-in person, and results stay in that person's Cowork session and OneDrive.

## Terms

Provided as is, with no warranty. Test in your own tenant before relying on it. The Release Communications MCP server is covered by the [Microsoft APIs Terms of Use](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp).

## Sources

- [Build plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development)
- [Get started with Microsoft MCP Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/get-started)
- [Configure OAuth 2.0 authentication for MCP plugins](https://learn.microsoft.com/microsoft-365/copilot/extensibility/plugin-authentication-oauth)
