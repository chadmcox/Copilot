---
name: agent-tools-review
description: Read-only review of unused Copilot agents and tools, stale Entra agent identities and stale agent identity blueprints, through the Microsoft MCP Server for IT Admins. Use when asked which agents, plugins or tools nobody uses, which agent identities or blueprints are stale, or to explain Packages.csv, AgentIdentities.csv or Blueprints.csv from Get-AgentToolsReport.ps1.
license: MIT
metadata:
  author: Chad Cox
  version: "1.2"
---

# Agent and tools review

Find agents and tools nobody uses, agent identities that haven't signed in and blueprints with nothing active under them, then say what to block or disable.

**Read-only.** Never create, change, disable, block or delete anything. Never send an email or Teams message unless the user asks and approves it. For changes, point the user to `Invoke-AgentToolsCleanup.ps1` in the `Agent and Tools Cleanup` folder of the Copilot repo and tell them to run it with `-WhatIf` first.

For standalone MCP servers, skills and admin center pages with no API, use the **admin-center-tools-review** skill (browser).

## If you're running in GitHub Copilot (VS Code or Copilot CLI)

Everything below works the same, with these differences:

- **You can run the repo's PowerShell script.** If `scripts/Get-AgentToolsReport.ps1` is in this
  skill's folder (the GitHub Copilot installer puts it there), offer it first: it reads the Agent
  365 catalog and Defender, which the IT Admins MCP server can't. Ask which cloud to use (Global,
  USGov or USGovDoD) and pass `-Environment` so the script doesn't stop at a question. Run it in the
  terminal: `pwsh -File scripts/Get-AgentToolsReport.ps1 -Environment <cloud> -OutFolder <folder>`
  (or `powershell -File` on Windows without PowerShell 7). It signs in through a browser window;
  tell the user to finish the sign-in (and activate **Copilot Health Check Users** in PIM first).
  Then read Packages.csv, AgentIdentities.csv and Blueprints.csv and give the **Report** below.
- **Never run `Invoke-AgentToolsCleanup.ps1` without `-WhatIf`**, even if the user asks. Run it
  with `-WhatIf` if they want to see what would change, then give them the command to run themselves.
- The rule against scripts calling Graph is about scripts **you** write. The repo's own script
  signs in by itself, so it's the exception. Only run it when the user agrees.
- The IT Admins MCP tools (`microsoft_graph_get` and the rest) show up only if the user added the
  **Microsoft MCP Server for IT Admins** server in VS Code. If they're missing, use the script, or
  the files the user has in the workspace.
- For **admin-center-tools-review**, VS Code's browser tools stand in for the Cowork browser.
- Remind the user not to commit the results: they name agents and tenant objects.

## What the IT Admins MCP server can and can't read

In Copilot Cowork, `microsoft_graph_get` comes from the **Microsoft Admin Connectors** plugin. If you
don't have the tool, tell the user to turn that plugin on and sign in.

Use the Microsoft MCP Server for IT Admins `microsoft_graph_get` tool on the **beta** endpoint. Follow `@odata.nextLink` until it's gone.

| Data | GET | Through the MCP |
| --- | --- | --- |
| Agent identities and sponsors | `/beta/servicePrincipals/graph.agentIdentity?$select=id,appId,displayName,accountEnabled,agentIdentityBlueprintId,createdDateTime&$expand=sponsors($select=id)` | Yes (MCP.Application.Read.All) |
| Blueprint principals | `/beta/servicePrincipals/microsoft.graph.agentIdentityBlueprintPrincipal?$select=id,appId,displayName,accountEnabled` | Yes (MCP.Application.Read.All) |
| Blueprints registered here | `/beta/applications/microsoft.graph.agentIdentityBlueprint?$select=id,appId,displayName,createdDateTime` | Yes (MCP.Application.Read.All) |
| Last sign-in of one identity or blueprint | `/beta/reports/servicePrincipalSignInActivities?$filter=appId eq '{appId}'` | Yes (AuditLog.Read.All) |
| All sign-in activity | `/beta/reports/servicePrincipalSignInActivities` | Yes, but large. Prefer the per-appId filter when there are fewer than about 200 identities |
| Agents and tools in the Agent 365 catalog | `/beta/copilot/admin/catalog/packages` | **No.** Returns 403 (the server blocks the Microsoft.CopilotPackage workload; tested Nov 30, 2026) |
| Copilot audit records | `/beta/security/auditLog/queries` | Existing queries: yes, with `AuditLogsQuery.Read.All` (tested Nov 30, 2026). Running a new query is a POST, which needs a client that can confirm writes. This review doesn't add that permission |

For an agent identity, `appId` equals `id`. Use it in the sign-in filter.

For agents and tools, use **Packages.csv** from `Get-AgentToolsReport.ps1` if the user attached it. It has a `kind` column (Agent, Tool, App), last use from the catalog's own usage fields, status and recommendation. If it isn't attached, review identities and blueprints only, and offer the browser skill for the rest.

If a call fails with 403, say which scope or role is missing and carry on with the other sections. The MCP server acts as the signed-in person, so they also need read roles: the Copilot Health Check Users group (AI Reader, Security Reader, Reports Reader), activated in PIM. If calls fail with 403, ask whether they activated it.

## Steps

1. Ask how many days without use counts as stale, unless the user said. Default 90.
2. **Agent identities.** Read them all. For each, read its last sign-in (`lastSignInActivity.lastSignInDateTime`). Status:
   - **Active**: signed in within the window.
   - **Stale**: last signed in before the window.
   - **New**: created within the window, never signed in.
   - **NoActivity**: older than the window, no sign-in recorded.
   Recommend **Disable** for Stale identities that are still enabled. Recommend **Review** for NoActivity: in testing, some Copilot Studio agent identities that were in use had no recorded sign-in of their own (observed, not documented), so check with the sponsor first. Already disabled: **AlreadyDisabled**. Flag any identity with no sponsor.
3. **Blueprints.** For each blueprint principal, count child identities (`agentIdentityBlueprintId` = the principal's `appId`) and how many are enabled and Active or New. Recommend **Disable** for the principal only when it has no active children and its last sign-in is before the window. Otherwise **Keep**, or **Review** if there's no sign-in at all. A blueprint principal with no matching blueprint registered in this tenant belongs to Microsoft or another publisher (for example the Copilot Studio agent identity blueprint): always **Review**, never Disable, because disabling it stops every agent built on it in this tenant. A blueprint registered here with no principal is **NoPrincipal**: recommend **Review**, because it may be used in other tenants.
4. **Agents and tools.** If Packages.csv is attached, use its kind, status and recommendation. Never recommend Block for Microsoft-published packages (`type` firstParty) or for kind App. Rows with `deploymentScope` NotDeployed and recommendation RestrictAvailability are catalog entries nobody deployed: report them as a count by kind rather than one by one, and suggest limiting who can install third-party agents. `hasSkills` and `hasMCP` show which packages carry skills or MCP servers. If an identity's `packageLastUsed` is recent, its agent is in use even with no sign-in.
5. If sign-in activity can't be read at all, mark every identity and blueprint **Review**, not Disable, and say why.

## Report

Give four short tables (agents, tools, agent identities, blueprints) with name, status, days since last use and recommendation. Then the counts per recommendation, and the Graph calls you ran. Don't list sponsor or owner names or object IDs unless the user asks.

End with:
- Guidance: CIS Controls v8.1 safeguard 5.3 disables dormant accounts after 45 days (this review defaults to 90; offer 45 to match CIS), 6.2 asks for an access revoking process, and 5.5 for a reviewed inventory of non-human accounts. CISA's Careful Adoption of Agentic AI Services (May 2026) puts unused agents with standing access under its privilege and accountability risks.
- Disable or block first; don't delete. Deleting a blueprint deletes all its agent identities.
- Turn on the Entra Agent ID default inactivity policy (Entra admin center > ID Governance > Lifecycle Workflows > Lifecycle Policies > Agent ID). It notifies at 60 days inactive, disables at 90 and deletes at 455.
- To make the changes, run `Get-AgentToolsReport.ps1`, review the CSVs, then `Invoke-AgentToolsCleanup.ps1 -WhatIf`.
