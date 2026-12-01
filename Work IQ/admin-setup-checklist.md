# Admin setup checklist

Last verified: Tue Dec 1, 2026

Every setting that has to be configured for Business Applications in Work IQ and the Work IQ MCP server, grouped by admin center and role. Work through the sections in order.

Turning these on never grants new data access. Existing permissions decide what each user or agent can see.

## Settings by admin center

### Microsoft 365 admin center (role: AI Administrator)

| Where | Setting | Role | Purpose |
| --- | --- | --- | --- |
| **Copilot** > **Settings** | **Business Applications in Work IQ available to Copilot**. Options: All users, Specific groups, No users | AI Administrator | Sets who can use business app data in Microsoft 365 Copilot. On for all users by default for most tenants. **GA** |
| **Agents** > **Tools** > **Work IQ MCP** | **Block** / **Unblock** for the whole server | AI Administrator | Allows or blocks the Work IQ MCP server for governed use. See the note below |
| **Agents** > **Tools** > **Work IQ MCP** > **Policy** tab | Tenant policy on or off. Changes are blocked unless the policy allows them | AI Administrator (**Verify** role) | Controls what MCP tool requests are allowed, including writes. Takes up to 24 hours to apply |
| **Agents** > **Tools** > **Registry** > Work IQ MCP > **Tools** tab | Allow or block individual tools | AI Administrator | Keeps high-risk tools (write, delete) off while leaving read tools on. Rolling out, and works only for supported servers |
| **Agents** > **Tools** | Per-workload Work IQ MCP servers (Mail, Calendar, Teams, SharePoint, OneDrive, Word, User, Copilot): allow or block each | AI Administrator | Scopes which Microsoft 365 workloads an MCP client can reach |
| **Agents** > **Settings** > **Agent and plugin access** | Publisher categories users can install from: Microsoft, your organization, certified external publishers | AI Administrator | Plugin availability. Separate from MCP governance |
| **Agents** > **Tools** > **Plugins** | Per-plugin availability: All users, No users, Specific users and groups | AI Administrator | Plugin availability for one plugin, such as the Cowork Business Applications plugin |
| Copilot connector controls | Allow or block connectors | AI Administrator | These controls also apply when connector data is reached through Work IQ |
| Billing, Copilot Credits | Billing method and an identity-based spending policy for the service **Work IQ API for custom apps and agents**, plus Cowork where used | Billing Administrator or Global Administrator | Cost limits and alerts. **Verify** exact menu path in your tenant |

> [!NOTE]
> Blocking Work IQ MCP in **Agents** > **Tools** blocks use through the governed Agent 365 and Microsoft 365 admin center path. It does not by itself turn off the underlying API or service endpoint. Do not tell a customer "blocked" means "off everywhere".

> [!NOTE]
> Verify: the per-workload server row (Mail, Calendar, Teams, SharePoint, OneDrive, Word, User, Copilot) comes from the planning brief. The Learn pages I could read describe blocking Work IQ MCP as a whole and tool-level control inside a server. They call the separate workload tools in Copilot Studio "legacy". Confirm the per-workload list in your own **Agents** > **Tools** registry.

> [!NOTE]
> Verify: Learn names the **AI Administrator** and **Global Administrator** roles for approving MCP server requests in **Agents** > **Tools**. It does not name the role for the **Policy** tab. It says "an account that can manage tenant-level Work IQ or Copilot settings".

### Power Platform admin center (role: Power Platform Administrator)

| Where | Setting | Role | Purpose |
| --- | --- | --- | --- |
| **Manage** > pick environment > **Settings** > **Product** > **Features** | Turn on **Work IQ** | Power Platform Administrator | Lets the environment take part in Business Applications in Work IQ. This is the old "Dataverse intelligence (preview)" setting |
| Same page, **Dataverse search** | Turn on **Show global search bar in all model-driven apps and turn on search indexing to support search-only experiences** | Power Platform Administrator | Search indexing that Work IQ relies on |
| **Security** > **Identity & access** > **App Access Control** | Pick the environment, **Enable**, **Save**, then select the apps to block | Power Platform Administrator | Controls which apps, including Copilot Cowork, can reach environment data. Work IQ participation settings do not stop agent access. App Access does |
| Copilot Studio environment capacity and agent limits | Capacity and agent limits per environment | Power Platform Administrator | Separate from the Microsoft 365 spending policy. Configure both |

Third-party apps never have preauthorized access to Dataverse data.

### Power Apps (role: maker with edit and publish rights on the app)

| Where | Setting | Role | Purpose |
| --- | --- | --- | --- |
| [make.powerapps.com](https://make.powerapps.com/) > **Apps** > edit the model-driven app > **Settings** > **Features** | **Enable Microsoft 365 Copilot in model-driven apps** = **On**, then **Save** and **Publish** | Maker | Makes the app's tables, forms and views available to Microsoft 365 Copilot. The environment toggle alone is not enough |

Repeat for every app you want in scope. Maker work also covers business skills and semantic model tuning.

### Microsoft Entra admin center

| Where | Setting | Role | Purpose |
| --- | --- | --- | --- |
| Enterprise applications, **Work IQ CLI** | Tenant-wide admin consent for the Work IQ app | Global Administrator, Privileged Role Administrator, Cloud Application Administrator or Application Administrator. See notes | Needed for the CLI and the local MCP server. Use just-in-time activation in Privileged Identity Management (PIM) for this one-time step |
| Work IQ service principal | Provision the Work IQ resource in your tenant (one time) | Global Administrator | Needed before an app can request Work IQ tokens. Created automatically on first use in most tenants |
| Your own client app registration (Claude remote connector, custom apps) | Add delegated permission **WorkIQAgent.Ask**, grant admin consent, require user assignment | Application Developer to register, Cloud Application Administrator to consent | Required for the hosted Work IQ endpoint with Claude. See [Claude page](mcp-claude.md) |

Consent notes:

- The Work IQ admin instructions say Cloud Application Administrator and Application Administrator cannot consent to Microsoft Graph application roles. They list delegated Graph permissions (such as `Sites.Read.All`, `Mail.Read`, `Chat.Read`, `ChannelMessage.Read.All`, `People.Read.All`, `OnlineMeetingTranscript.Read.All`, `ExternalItem.Read.All`). If consent fails for that reason, use Privileged Role Administrator or Global Administrator.
- Work IQ has three delegated permissions: `WorkIQAgent.Ask`, `WorkIQ.Read` and `WorkIQ.Act`. `WorkIQAgent.Ask` is not read-only. It includes read and write access to what the user can reach.
- The Work IQ resource application ID is `fdcc1f02-fc51-4226-8753-f668596af7f7` (Microsoft's, not yours). To provision it, see [Enable your tenant for Work IQ](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/enable-work-iq).

**Known issue: `AADSTS650052` on the consent URL.** The consent URL fails because the Work IQ Tools MCP server service principal is not provisioned in the tenant. Microsoft's `microsoft/work-iq` repo has two scripts for this. Link to them, do not copy them:

- `Verify-WorkIQTenant.ps1`: read-only. Reports what is missing.
- `Enable-WorkIQToolsForTenant.ps1`: creates the missing service principals and grants consent. Needs Global Administrator, Cloud Application Administrator or Application Administrator.

Both are described in [ADMIN-INSTRUCTIONS.md](https://github.com/microsoft/work-iq/blob/main/ADMIN-INSTRUCTIONS.md). The instructions point to the repo's `scripts` folder.

> [!NOTE]
> Verify: I confirmed the script names and the `scripts` folder from ADMIN-INSTRUCTIONS.md. I could not open the folder listing directly. Click through once before you send the link to a customer.

## Billing

| Experience | What it costs |
| --- | --- |
| Native grounding in Microsoft 365 Copilot (Copilot Chat) | Included with the Microsoft 365 Copilot license |
| Copilot Cowork | Uses Copilot Credits, even for licensed users |
| Copilot Studio agents that use the Work IQ MCP tool | Use Copilot Credits, even for licensed users |
| Custom clients and the Work IQ API (including coding agents calling Work IQ) | Use Copilot Credits. Appear under **Work IQ API** in cost reports |

For the Work IQ CLI and MCP server, Microsoft lists these prerequisites:

- A usage-based billing plan in Copilot Studio, with an Azure subscription and resource group assigned.
- The user assigned to that billing plan.

> [!NOTE]
> Sources differ on the license. The Work IQ API pages say usage is independent of Microsoft 365 Copilot licensing. The CLI page lists billing as a prerequisite and does not require a license. Some community material says Cowork needs a license plus billing. For the CLI and MCP, plan on billing first. Confirm the license question with the customer's Microsoft account team.

Configure two things, because they do not talk to each other:

1. Microsoft 365 admin center: spending policy for Work IQ and Cowork.
2. Power Platform admin center: Copilot Studio environment capacity and agent limits.

## Workloads with no Work IQ switch

| Workload | Work IQ-specific setting | What to do |
| --- | --- | --- |
| Exchange | None found | Work IQ follows existing mailbox permissions |
| SharePoint | None found | Follows existing site and file permissions |
| Teams | None found | Follows existing chat and channel permissions |
| OneDrive | None found | Follows existing permissions |
| Planner | None found | Follows existing plan permissions |
| Viva | No Work IQ setting or data source found in the docs | State this as "not documented", not "not supported" |

The usual Microsoft 365 Copilot data governance controls apply. This is general Copilot guidance, not a Work IQ setting:

- SharePoint oversharing controls (find and fix sites open to everyone).
- Microsoft Purview sensitivity labels and data loss prevention (DLP).
- Review of who holds Dataverse security roles.

## Setup order

- [ ] 1. Pick the pilot scenario, environment, app and users.
- [ ] 2. Microsoft 365 admin center: confirm **Business Applications in Work IQ available to Copilot** includes the pilot users.
- [ ] 3. Power Platform admin center: turn on **Work IQ** and **Dataverse search** for the environment.
- [ ] 4. Power Apps: turn on **Enable Microsoft 365 Copilot in model-driven apps**, save and publish.
- [ ] 5. Confirm each pilot user has a Dataverse security role that can read the data.
- [ ] 6. Billing: set up usage-based billing and a spending policy. Assign users to the plan.
- [ ] 7. If using MCP: Entra admin consent (and your own app registration for Claude remote).
- [ ] 8. If using MCP: decide the Work IQ MCP policy, tool-level blocks and App Access scope.
- [ ] 9. Test with one pilot user. Review the answer against the app's data.
- [ ] 10. Review usage and cost, then add users or environments.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| `AADSTS650052` or "Access Denied" on consent | The Work IQ Tools MCP service principal is missing. Run `Verify-WorkIQTenant.ps1`, then `Enable-WorkIQToolsForTenant.ps1` (links above) |
| Copilot features missing after assigning a license | Copilot features can take up to 24 hours to appear |
| No Dynamics 365 data returned | Check all three switches: the Microsoft 365 audience, the Power Platform environment (**Work IQ** and **Dataverse search**) and the app-level Copilot toggle (saved and published). Then check the user's Dataverse security role |
| MCP blocked | **Agents** > **Tools** in the Microsoft 365 admin center. Check the server, the tool-level toggles and the **Policy** tab |
| Write request denied | Tenant policy blocks changes by default. Check the **Policy** tab and wait up to 24 hours after a change |
| Unexpected Copilot Credits charges | Check the spending policy (Microsoft 365 admin center) and environment capacity (Power Platform admin center). A Cowork policy covers everyone in its scope, so check exclusions |
| App can reach data you wanted blocked | Use **App Access Control** in the Power Platform admin center. Work IQ participation settings do not block agent access |

## References

- [Business Applications in Work IQ administration](https://learn.microsoft.com/en-us/power-platform/admin/business-applications-work-iq/)
- [Quickstart: set up for a pilot](https://learn.microsoft.com/en-us/power-platform/admin/business-applications-work-iq/quickstart)
- [Manage AI experience access](https://learn.microsoft.com/en-us/power-platform/admin/business-applications-work-iq/manage-ai-experience-access)
- [Manage participation](https://learn.microsoft.com/en-us/power-platform/admin/business-applications-work-iq/manage-participation)
- [Review user, agent and application access](https://learn.microsoft.com/en-us/power-platform/admin/business-applications-work-iq/review-data-access)
- [Understand costs](https://learn.microsoft.com/en-us/power-platform/admin/business-applications-work-iq/understand-costs)
- [Manage plugins, skills and MCP servers (Agent 365)](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/manage-plugins-skills-mcp-servers)
- [Policy governance for Work IQ MCP](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/mcp/policy-governance-mcp)
- [Work IQ API permissions reference](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/permissions)
- [Enable your tenant for Work IQ](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/enable-work-iq)
- [Work IQ overview](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/)
- [Work IQ CLI](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/cli)
- [Work IQ API overview](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/api-overview)
- [Connect agents to Microsoft 365 with Work IQ (Foundry)](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/tools/work-iq)
- [microsoft/work-iq ADMIN-INSTRUCTIONS.md](https://github.com/microsoft/work-iq/blob/main/ADMIN-INSTRUCTIONS.md)
- [Work IQ: the context layer you already have](https://microsoft.github.io/mcscatblog/posts/work-iq-context-layer-you-already-have/)
