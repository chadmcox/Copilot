# Copilot Access Governance Guide

Updated Dec 7, 2026 · @Chad Cox

This guide shows where to use each Copilot group. The scripts in this folder create the groups. You add each group to its admin center setting one time. After that, you add or remove people with access packages, not in the admin centers.

> **Next step: the Agent Delegation Guide.** After you set up these groups, follow the [Copilot Agent Delegation Guide](../Agents/readme.md). It covers who can build, share, publish and receive agents.

## Short version

1. Run `New-CopilotGroups.ps1 -WhatIf`, then without `-WhatIf`.
2. Do the same with `New-CopilotAdminPim.ps1 -ApproverGroupName "<group>"`, then `New-CopilotAccessPackages.ps1`.
3. Work through [Do these first](#do-these-first), overdue items at the top.
4. Point each admin center setting at its group, using the sections below. You do this once.
5. From then on, add and remove people with access packages, not in the admin centers.

## How to read the labels

Every step has one of these labels:

- **Checked in the admin center on Oct 23, 2026.** I opened the page and saw this menu path, setting name and options. I only looked. I didn't save anything.
- **From Microsoft docs (link).** I couldn't see it in the admin center, but this Microsoft Learn page says it.
- **Not checked.** I didn't check this in the admin center or re-read Microsoft docs for this version. Check it yourself before you rely on it.

Admin centers change often, and some options only appear in some tenants. If your screen doesn't match, trust your screen.

**About defaults.** An admin center shows your tenant's *current* value, not Microsoft's default. So this guide only lists a default when the page or Microsoft docs clearly says what it is.

## Scripts in this folder

All the scripts use only Microsoft Graph (the Microsoft.Graph.Authentication module). Run each one that makes changes with `-WhatIf` first to see what it will do. `Get-CopilotSpendingReport.ps1` only reads.

There are three setup scripts, one for each job. Each one checks the tenant against the design in the script and creates or fixes only what is missing or wrong, so you can run it again any time. Run them in order the first time; after that, run only the one you changed. When this guide changes (a new group, a new description, a new package), the change goes into one of these three scripts, not into a new dated script.

| Order | Script | What it checks and fixes |
| --- | --- | --- |
| 1 | `New-CopilotGroups.ps1` | **Groups.** Every group in the table below, including Copilot Platform Admin. Creates missing groups (admin groups as role-assignable), renames groups listed under an old name, and updates descriptions that don't match. Warns about admin groups that aren't role-assignable. Reports retired groups that are still in the tenant; `-RemoveRetiredGroups` deletes them after exporting members and owners to CSV. `-IncludeCodeGroups` adds the Copilot Code groups. `-SkipAdminGroups` leaves out the admin groups so Groups Administrator is enough |
| 2 | `New-CopilotAdminPim.ps1` | **Admin roles and PIM.** Assigns any missing Entra roles to the admin groups and reports extra ones (never removes them). Sets each group's PIM for Groups policy. Needs `-ApproverGroupName`. `-SkipPimPolicy` checks only the roles, for tenants without PIM licensing. It doesn't create groups: run script 1 first |
| 3 | `New-CopilotAccessPackages.ps1` | **Access packages.** Stops and lists any group it needs that isn't in the tenant. Creates the catalog and adds missing groups to it. Creates missing packages, updates their descriptions, adds missing groups and reports extra ones, creates the tier request policy and the incompatible links. `-IncludeAdminPackages`, `-IncludeCodePackages` and `-CreateAdminGroupReviews` are optional |
| 4 | `New-CopilotSpendingPolicies.ps1` | **Preview.** Creates the spending policies with the new Graph cost management API (beta). Add `-UpdateExisting` to fix policies that already exist: it sets their limits, turns on missing services and links missing groups. It never turns anything off |
| 5 | `Get-CopilotSpendingReport.ps1` | **Preview, read-only.** Shows the credit balance and every spending policy with its groups, services, limits and alerts, and flags problems. Add `-UserPrincipalName` to see which policy covers a person and how much they have left |
| 6 | (by hand) | Point each admin center setting at its group, using the steps below |

**Cloud:** each script asks for **Global** (also GCC), **USGov** (GCC High) or **USGovDoD**. Press Enter for Global, or pass `-Environment`. China isn't offered, and not every Copilot API exists in every national cloud. Check Microsoft's docs for yours.

```powershell
.\New-CopilotGroups.ps1 -WhatIf
.\New-CopilotGroups.ps1
.\New-CopilotAdminPim.ps1 -ApproverGroupName "<approver group>" -WhatIf
.\New-CopilotAdminPim.ps1 -ApproverGroupName "<approver group>"
.\New-CopilotAccessPackages.ps1 -ApproverGroupName "<approver group>" -WhatIf
.\New-CopilotAccessPackages.ps1 -ApproverGroupName "<approver group>"
.\New-CopilotSpendingPolicies.ps1 -WhatIf
.\New-CopilotSpendingPolicies.ps1 -UpdateExisting -WhatIf
.\Get-CopilotSpendingReport.ps1
```

**How to change the design.** Each script has its tables at the top, with a short "How to change the design" note in its help:

- New group, new description, renamed group or retired group: `$groups` and `$retiredGroups` in `New-CopilotGroups.ps1`.
- Roles, activation hours or approval for an admin group: `$adminGroups` in `New-CopilotAdminPim.ps1`.
- New package, or another group in a package: `$packages` in `New-CopilotAccessPackages.ps1`.

Permissions you need: Group.ReadWrite.All for the groups. Privileged Role Administrator (or Global Administrator) to create and update role-assignable groups and set up PIM. Identity Governance Administrator for access packages.

**Before you delete retired groups:** check that no admin center setting still points at them. For example, an AI provider can still be assigned to Copilot Preview Models Access. Move the setting to the new group first, then run `New-CopilotGroups.ps1 -RemoveRetiredGroups -WhatIf`.

## Every group the scripts create

This is the full list from `New-CopilotGroups.ps1`, in the same order. Each row says where you assign the group and which access package from `New-CopilotAccessPackages.ps1` adds people to it.

You set each admin center setting once. After that, people join through the access package, not the admin center.

### Access package tiers

The access package script puts every package in a catalog named **Copilot Access Catalog** and gives each package one of these tiers. The approver group is whatever you pass as `-ApproverGroupName` (default: **Copilot Delegated Admin**). Admin packages use `-AdminApproverGroupName`.

| Tier | Approval | Access ends after | Access review |
| --- | --- | --- | --- |
| Standard | Manager | 365 days | Every 6 months |
| Elevated | Manager, then the approver group | 180 days | Every 3 months |
| Admin | Manager, then the admin approver group | 90 days | Every 3 months |
| Temporary | Manager, then the approver group | 30 days, can't be extended | None. Removed at the end |

### Feature access

| Group | Where you assign it | Access package (tier) · also adds |
| --- | --- | --- |
| Copilot Access | Entra → **Groups** → this group → **Licenses** (Copilot license) | Copilot Access (Standard) |
| Copilot + Opal Access | Copilot → Settings → **Opal (Frontier)** | Copilot + Opal Access (Elevated) · Copilot Access, Copilot Frontier Access |
| Copilot + Autopilot Access | Agents → All agents → **Autopilot (Frontier)** → **Activate** → **Select users**, and the **Autopilot Frontier** spending policy | Copilot + Autopilot Access (Elevated) · Copilot Access, Copilot Frontier Access |
| Copilot Studio Access | Entra licenses (Copilot Studio) and the Power Platform environment security group | Copilot Studio Access (Standard) |
| Copilot App Builder Access | Copilot → Settings → **Build apps in Copilot** (Cowork), and the pac command (Copilot Studio) | Copilot App Builder Access (Elevated) · Copilot Studio Access |
| Copilot Frontier Access | Copilot → Settings → **Copilot Frontier** | Copilot Frontier Access (Elevated) · Copilot Access |
| Copilot Pilot Ring | Copilot New Services Pilot spending policy | Copilot Pilot Ring (Elevated) |

### Spend groups (spending policies)

| Group | Where you assign it | Access package (tier) · also adds |
| --- | --- | --- |
| Copilot + Cowork Spend Limit | Cowork Limited spending policy | Copilot + Cowork Access (Limited) (Standard) · Copilot Access. Can't be held with Unlimited |
| Copilot + Cowork Spend Unlimited | Cowork Unlimited spending policy | Copilot + Cowork Access (Unlimited) (Elevated) · Copilot Access |
| Copilot + Cowork Spend Unlimited Temp | Cowork Temporary Unlimited spending policy | Copilot + Cowork Access (Temporary Unlimited, 30 days) (Temporary). Only Spend Limit members can ask |
| Copilot SharePoint OneDrive Advanced Access | SharePoint OneDrive Advanced Work spending policy | Copilot SharePoint OneDrive Advanced Access (Standard) · Copilot Access |
| Copilot Work IQ API Access | Work IQ API spending policy | Copilot Work IQ API Access (Elevated) |
| Copilot Managed Runtime Access | Managed Runtime spending policy (heavy app users). See Do these first, step 18, for an optional all-users policy | Copilot Managed Runtime Access (Standard). No Copilot license needed, so it doesn't add Copilot Access |
| Copilot Teams Phone Agent Accounts | Teams Phone Agent spending policy | None. Members are resource accounts, not people |

**New on Nov 9, 2026: Copilot Intelligent Call Delegation Access.** Assign it to the **Intelligent Call Delegation** spending policy. Its access package is Standard tier and also adds Copilot Access. See Do these first, step 16.

**New on Nov 23, 2026: Copilot Usage-Based Models Access.** Assign it to the **Chat and Office Models** spending policy (service **Models with usage-based billing in Chat and Office**, from December). Its access package is Elevated tier and also adds Copilot Access. See Do these first, step 20.

### Copilot Code (only with `-IncludeCodeGroups`)

| Group | Where you assign it | Access package (tier) · also adds |
| --- | --- | --- |
| Copilot + Code Spend Limit | Code Limited spending policy (check Code is in your wizard) | Copilot + Code Access (Limited) (Elevated) · Copilot Access, Copilot Frontier Access. Can't be held with Unlimited |
| Copilot + Code Spend Unlimited | Code Unlimited spending policy (check Code is in your wizard) | Copilot + Code Access (Unlimited) (Elevated) · Copilot Access, Copilot Frontier Access |
| Copilot + Code Secure Execution Exemption | Copilot Code secure local execution, the Policy exemption group setting | Copilot + Code Secure Execution Exemption (Admin) |

### Models

A model group doesn't give anyone a paid service. For Cowork, people also need a spending policy. See [Model access and billing: keep them in step](#model-access-and-billing-keep-them-in-step).

| Group | Where you assign it | Access package (tier) · also adds |
| --- | --- | --- |
| Copilot Anthropic Models Access | AI providers operating as Microsoft subprocessors → **Anthropic** | Copilot Anthropic Models Access (Standard) |
| Copilot OpenAI Models Access | AI providers operating as Microsoft subprocessors → **OpenAI** | Copilot OpenAI Models Access (Standard) |
| Copilot SpaceXAI Models Access | The **SpaceXAI** row under AI providers operating as Microsoft subprocessors (Word, Excel, PowerPoint) | Copilot SpaceXAI Models Access (Elevated) · Copilot Access, Copilot Frontier Access |
| Copilot Independent Processor Models Access | AI providers operating as independent processors → every provider, including SpaceXAI for Cowork and Copilot Studio (for example **Mistral AI**, **Anthropic Models with Data Retention**) | Copilot Independent Processor Models Access (Admin) |

### Capability and exceptions

| Group | Where you assign it | Access package (tier) |
| --- | --- | --- |
| Copilot + Cowork Browser Access | Copilot → Settings → **Browser use in Microsoft Copilot**, and the Intune Edge profile | Copilot + Cowork Browser Access (Elevated) |
| Copilot Advanced Package Upload Access | Copilot → Settings → **Advanced package uploads** | Copilot Advanced Package Upload Access (Elevated) |
| Copilot Agent Sharing Access | Agents → Settings → **Sharing** | Copilot Agent Sharing Access (Standard) |
| Copilot Teams Policy Exceptions | Teams → Meeting policies → **Group policy assignment** | Copilot Teams Policy Exceptions (Elevated) |
| Copilot Cloud Policy Exceptions | config.office.com → the exception policy's **Scope** | Copilot Cloud Policy Exceptions (Elevated) |

### Admin groups (role-assignable, under PIM)

These get roles through PIM, not through an admin center setting. The roles and activation times are in the Admin groups section below. Access packages for them are only made with `-IncludeAdminPackages` (Admin tier).

Copilot Platform Admin, Copilot Delegated Admin, Copilot Agent Management Admin, Copilot Agent Registry Admin, Copilot AI Reader, Copilot Billing Admin, Copilot Cost Reader, Copilot Agent ID Admin, Copilot Agent ID Developers, Copilot Office Apps Admin, Copilot Compliance Admin, Copilot Teams Admin, Copilot SharePoint Admin, Copilot Studio Environment Admin, Copilot Plugin Approvers, Copilot Health Check Users, Copilot Entra ID Operations Reader.

Copilot Platform Admin is made by `New-CopilotGroups.ps1`, gets its roles from `New-CopilotAdminPim.ps1`, and has no access package.

## Do these first

**At a glance, as of Dec 7, 2026:**

- **Overdue:** [1. Agent and plugin access](#1-check-agent-and-plugin-access-date-passed-do-it-now), [2. Advanced package uploads](#2-limit-who-can-upload-advanced-agent-and-plugin-packages), [3. Agent blueprints](#3-stop-every-user-from-creating-agent-blueprints-in-entra), [8. SharePoint](#8-sharepoint), [9. Agents that create their own identities](#9-find-agents-that-create-their-own-entra-agent-identities-date-passed-do-it-now), [12. Work IQ transcript access (Nov 14, only if apps need it)](#12-turn-on-work-iq-transcript-access-if-apps-need-it-date-passed), [15. Opal spending policy](#15-give-opal-users-a-spending-policy-from-nov-9-2026), [16. Intelligent call delegation](#16-keep-intelligent-call-delegation-working-as-early-as-nov-17-2026), [17. Power Platform connectors for Cowork](#17-review-power-platform-connectors-for-cowork-by-mid-november)
- **This week:** [Plugins now show in Copilot in Word and Excel (new)](#cowork-plugins): check **Available to** on each plugin (MC1578590), [21. In-app browsing: decide before January](#21-decide-on-in-app-browsing-in-the-copilot-desktop-app-by-jan-3-2027), [19. Autopilot (Frontier)](#19-turn-on-autopilot-for-a-small-group-frontier-from-nov-17-2026), [7. Copilot Code: Sandbox is now on and locked](#7-set-the-copilot-code-controls-frontier), [6. Who can ask for Cowork, Code and Autopilot](#6-choose-who-can-ask-for-usage-based-billing-experiences-new-setting-mid-november), [11. Frontier members and the new Release preferences panel](#11-check-who-is-in-frontier-do-it-this-week), [20. Create Copilot Usage-Based Models Access now (Frontier tenants get the service in early December)](#20-choose-who-can-keep-using-a-model-after-the-license-limit-december)
- **Before mid-December:** [14. Copilot Studio spending (from Nov 20)](#14-decide-if-copilot-studio-spending-moves-to-cost-management-from-nov-20-2026), [18. Managed Runtime is GA: let shared apps run, and choose who builds apps](#18-decide-who-can-run-shared-apps-managed-runtime)
- **No date, do once:** [4. Auto-apply new services](#4-turn-off-automatic-new-services-in-your-spending-policies), [5. Spending minimums](#5-check-your-spending-limits-meet-microsofts-new-minimums), [Brand kits: choose who can create and publish them (new, optional)](#brand-kits-optional-not-in-the-scripts)
- **December:** [20. Usage-based models in Chat and Office (Frontier early Dec, everyone mid-Dec)](#20-choose-who-can-keep-using-a-model-after-the-license-limit-december), [13. Teams AI meeting policies](#13-get-ready-for-the-new-teams-ai-meeting-policies-december), [6. Custom "Learn more" link (mid-Dec)](#6-choose-who-can-ask-for-usage-based-billing-experiences-new-setting-mid-november), Copilot Studio agents on **GPT Chat Latest (October)** move to the November version on **Dec 23** (MC1566261, see the [Agent Delegation Guide](../Agents/readme.md)), scheduled prompts move to **Tasks → Scheduled**, old ones retire Dec 31 (MC1550533, see the [Agent Delegation Guide](../Agents/readme.md))
- **January 2027:** [21. In-app browsing in the Copilot desktop app (decide by Jan 3)](#21-decide-on-in-app-browsing-in-the-copilot-desktop-app-by-jan-3-2027). Early January: you can no longer turn off the Copilot welcome emails when you assign licenses, so tell your help desk (MC1575964). By **Jan 15**: decide who can use the Power BI MCP server, or it turns on for everyone (MC1579699, see the [Agent Delegation Guide](../Agents/readme.md)). By **Jan 31**: keep Power Platform environments with agents from being cleaned up (MC1575771, see the [Agent Delegation Guide](../Agents/readme.md)). At the end of January, Cowork, Code and Autopilot show for every Copilot user, and the old discovery setting retires. Step 6 must be done by then (MC1546354)

### 1. Check Agent and plugin access (date passed, do it now)

Since Oct 30, 2026, the Copilot Connectors page follows this setting. The old `setFederatedConnectors` command is gone (MC1454973, updated Oct 23, 2026).

*Checked in the admin center on Nov 10, 2026.*

1. Go to M365 admin center → **Agents** → **Settings** → **Agent and plugin access**. Microsoft docs and Message Center also call this page **Allowed agent types**.
2. Leave **Allow apps, agents, and plugins built by Microsoft** on.
3. Leave **Allow apps, agents, and plugins built by your organization** on.
4. Turn off **Allow apps, agents, and plugins built by external publishers** until you have reviewed them. When you turn it back on, it asks for **All external publishers** or **Only certified external publishers**; pick certified.
5. Select **Save**.

Why: this one setting now decides connector and agent access. If it is wrong, your connectors are wrong too. This is the same setting as step 1 in the Agent Delegation Guide.

### 2. Limit who can upload advanced agent and plugin packages

*Checked in the admin center on Oct 23, 2026.*

1. Go to M365 admin center → **Copilot** → **Settings** → **View all**.
2. Select **Advanced package uploads**.
3. Under **Select who can upload advanced packages**, select **Specific users or groups**. The other options are **All users** and **No users**.
4. Add **Copilot Advanced Package Upload Access**. You can add up to 50 users or groups.
5. Select **Save**.

Why: if you do nothing, everyone can upload agents and plugins that run actions or MCP servers (MC1472007). **The Oct 25, 2026 date has passed.** Do this now.

### 3. Stop every user from creating agent blueprints in Entra

*Checked in the admin center on Oct 23, 2026.*

1. Go to Entra admin center → **Entra ID** → **Users** → **User settings**.
2. Under **Default user role permissions**, find **Users can register agent identity blueprints**. It's a **Yes** / **No** switch.
3. Set it to **No**.
4. Select **Save**.
5. Add the people who build agents to **Copilot Agent ID Developers**.

Note: the admin center calls it **Users can register agent identity blueprints**. Microsoft docs call it **Users can create agent blueprints**. It's the same switch.

*From Microsoft docs ([Restrict who can create applications and agents](https://learn.microsoft.com/entra/identity/role-based-access-control/delegate-app-roles#restrict-who-can-create-applications-and-agents)):* by default, users can create agent identity blueprints. When it's set to **No**, only admins and people with the **Agent ID Developer** role can create them.

### 4. Turn off automatic new services in your spending policies

*Checked in the admin center on Oct 23, 2026.*

The admin center calls this setting **Allow new Agents and services as they become available**. Microsoft docs call it **Auto-apply new services**. It's the first step of the spending policy wizard.

- **In a new policy it's on by default.** When I opened **Add spending policy**, this switch was on, and every service was already checked. Turn it off and uncheck what the policy doesn't need.
- **For an existing policy:** go to **Copilot** → **Cost management** → **Configuration**, and select the policy name. Microsoft docs say the details panel lets you change **Agents and services**, the billing method, the limits and the alerts. Select **Save changes** when you are done.
- **Copilot Code is a live example.** Any policy with this switch on has already picked up Code (MC1519871).

Leave it on only in **Copilot New Services Pilot** (see below).

*From Microsoft docs ([Set up usage-based billing](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-copilot-credits-setup)):* the default spending policy also has this setting turned on by default.

### 5. Check your spending limits meet Microsoft's new minimums

*From Microsoft docs ([Managing AI experiences enabled by usage-based billing](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-manage-copilot-credits)):* Microsoft now asks for a minimum on every policy.

- **Per user, per month:** at least 2,000 credits.
- **Per policy, per month:** at or above the minimum for the number of users the policy covers.

A policy below the minimum won't save. If your limit meets the minimum but is still low, Microsoft shows a suggested higher limit and lets you save.

1. Go to **Copilot** → **Cost management** → **Configuration**.
2. Open each policy and check the per-user limit.
3. Raise any limit under 2,000 credits a month. Select **Save changes**.

This changes the **Cowork Limited** tier: a "small" limit now starts at 2,000 credits a month per person.

### 6. Choose who can ask for usage-based billing experiences (new setting, mid-November)

*Checked in the admin center on Nov 10, 2026.* This setting decides what people see when they try Cowork (or another paid service) without a spending policy.

**Dates (MC1546354, Nov 9, 2026):**

- **Mid-November 2026:** the new setting is ready to use. Set it now.
- **Mid-December 2026:** you can add a link to your own guidance. People who can't ask for access see it under **Learn more**. The link only shows if you pick **Specific users and groups** or **No users**.
- **End of January 2027:** **Cowork**, **Code** and **Autopilot** show for every person with a Copilot license, even without a spending policy. The old setting, **Allow users to discover and use AI experiences enabled by usage-based billing**, retires. Deferred release tenants get this at the end of February 2027.

Showing the entry points doesn't turn on billing. People still need a spending policy and credits to use them.

*From Microsoft docs ([Access requests to usage-based billing experiences](https://learn.microsoft.com/copilot/implement/request-access-usage-based-billing-experiences)):*

1. Go to M365 admin center → **Copilot** → **Settings** → **All settings**.
2. Select **Access requests to usage-based billing experiences**. Microsoft docs now call it **Access to usage-based billing experiences**. It's the same setting.
3. Under **Choose who can request a spending policy**, select **Specific users and groups**. The default is **All users**. The other option is **No users**.
4. Add **Copilot Access**.
5. Select **Save**. You need Global Administrator. It can take up to 24 hours.
6. **From mid-December:** open the setting again. Paste the link to your Copilot request page (for example, the My Access link for **Copilot + Cowork Access (Limited)**). Select **Save**.

**Why I couldn't find it on Oct 23, 2026.** Microsoft docs now say the old setting, **AI experiences enabled by usage-based billing**, is **deprecated**. It is being replaced by **Access requests to usage-based billing experiences**, the setting above. The old page has one checkbox and no group picker; the new page has the group picker. On Nov 10, 2026 both settings were still in the list, and the old one was still on. Leave the old one alone; the new one decides who can ask. See [Discovery setting for AI experiences enabled by usage-based billing](https://learn.microsoft.com/microsoft-365/copilot/discovery-setting-ai-experiences).

### 7. Set the Copilot Code controls (Frontier)

Copilot Code started rolling out to Frontier tenants in late October 2026 (MC1519871). Code is now a usage-based service, so anyone in a spending policy that includes Code can use it. The Microsoft 365 roadmap now shows general availability in December 2026 (roadmap 571887).

**New on Nov 17, 2026 (MC1519871, updated):**

- **Local Sandbox on Windows.** It limits the files and network that Code can reach on a person's PC. Today it's off and people can turn it on. **Since late November 2026, it's on and people can't turn it off**, unless you set your own Sandbox policy. Leave it on. Only set a policy if you need it off for a few developers.
- **GitHub Copilot CLI with a Microsoft 365 account (Frontier).** People can sign in to GitHub Copilot CLI with their work account and pay with Copilot Credits. It's **off by default**. You turn it on in **Copilot** → **Settings**. It needs a spending policy that includes Code. Leave it off until you decide.
- **Mac and mobile.** Code now runs in the Copilot app on Mac, iOS and Android. Mobile only runs cloud sessions.

*Checked in the admin center on Nov 10, 2026.* Each Code control is its own row in **Copilot** → **Settings** → **View all**, marked **(Frontier)**. **Copilot** → **Code** shows a readiness checklist for the same settings.

1. Go to M365 admin center → **Copilot** → **Settings** → **View all**.
2. Leave **Code execution location (Frontier)** on **Cloud only** unless people must run code on their own device. **User devices and in the cloud** turns on local coding.
3. Leave **GitHub account connection in Code (Frontier)** on **No users** until you decide which GitHub services to allow. The Code page also lists **Add allowed domains for GitHub**.
4. Decide on **Automatic approval in Code (Frontier)** (**All users** by default; you can also pick **Disabled for specific groups**) and **Organization data in local Code sessions (Frontier)** (**No users** by default; it covers only local sessions).
5. Check your spending policies: if **Allow new Agents and services as they become available** is on, those users already have Code.

See Copilot Code: turn it on (Frontier) below for the full table and the groups to run.

### 8. SharePoint

*Not checked.* If you used PowerShell to turn off Copilot in SharePoint, use the SharePoint & OneDrive spending policy and the site AI settings instead. The earlier version of this guide says the PowerShell opt-out stopped working on Nov 1, 2026 (MC1479277). Do this now.

### 9. Find agents that create their own Entra agent identities (date passed, do it now)

Since Nov 4, 2026, Entra no longer gives agents this permission on its own. Agents that create their own identities without a user will fail with error 403 (MC1506728). If you have none, there's nothing to do.

*Checked in the admin center on Oct 23, 2026:* Entra admin center → **Audit logs** has **Category** and **Activity** filters.

*Not checked* (from the earlier version of this guide):

1. Go to Entra admin center → **Entra ID** → **Audit logs**.
2. Set **Category** to **ApplicationManagement** and **Activity** to **Add service principal**.
3. Look for rows started by an **Application** that created an agent identity.
4. For each of those agents, grant the Graph permission **AgentIdentity.CreateAsManager** (admin consent). Test it. On Nov 9, 2026 I couldn't find this permission name on that Microsoft docs page, so check it in your tenant first.

See [Grant agents access to Microsoft 365 resources](https://learn.microsoft.com/entra/agent-id/grant-agent-access-microsoft-365).

### 10. (Done) App Builder retired on Nov 30, 2026

App Builder and vibe.powerapps.com retired on Nov 30, 2026 (MC1505609). Apps that weren't moved must be rebuilt in Cowork or Copilot Studio. Nothing left to do here. The step numbers below stay the same so links keep working.

### 11. Check who is in Frontier (do it this week)

From November 2026, people in Frontier also get public previews in Teams, new Outlook, OneDrive and SharePoint, not only Copilot (MC1529472). You can't change Targeted release enrollment after November, and it retires in January 2027 (MC1490899).

1. Go to M365 admin center → **Copilot** → **Settings** → **View all** → **Copilot Frontier**.
2. If it says **All users**, select **Specific users and groups**. Add **Copilot Frontier Access**. Select **Save**.
3. Go to **Settings** → **Org settings** → **Organization profile** → **Release preferences**. See who is in Targeted release.
4. Add the people who still need early features to **Copilot Frontier Access**. Targeted release users aren't moved for you.
5. Tell your help desk that enrolled users will see preview features in more apps.

In November the admin center also adds one page for Frontier, Standard release and Deferred release. *From Microsoft docs ([Plan for the retirement of Targeted release](https://learn.microsoft.com/microsoft-365/admin/manage/targeted-release-retirement)).*

**New on Nov 16, 2026 (MC1556082):** by the end of November, **Settings** → **Org settings** → **Release preferences** is one panel for Standard, Deferred and Frontier. The **Copilot Frontier** setting opens the same panel. Your settings carry over, so you don't need to redo them. You can see Targeted release there, but you can't change it or add people. You can now give a group the opposite of your org's release choice (Standard or Deferred) with a security group.

### 12. Turn on Work IQ transcript access if apps need it (date passed)

*From Microsoft docs ([Manage transcript API access for Teams meetings](https://learn.microsoft.com/microsoftteams/meeting-transcript-api-access)):* a new setting decides if agents and apps can get live meeting transcripts through Work IQ. It's off by default and took effect on Nov 14, 2026. If an app owner reports that live transcripts stopped working, do the steps below. If an app uses this today, it stops working unless you turn the setting on. If no app uses it, leave it off.

1. Ask the owners of your Work IQ apps if they read live meeting transcripts.
2. Go to Teams admin center → **Meetings** → **Meeting settings**.
3. Under **Transcript API access**, turn **WorkIQ access** to **On**.
4. Select **Save**.

Turning it off doesn't affect Copilot, Facilitator or intelligent recap.

### 13. Get ready for the new Teams AI meeting policies (December)

Two new settings replace the **Copilot** meeting policy, Targeted Release in early to mid-December 2026 and everyone in early to mid-January 2027 (MC1532253, updated Nov 3). Microsoft moves your values for you. Scripts that change the old policy will stop working.

1. Search your scripts and runbooks for the Copilot setting in `Set-CsTeamsMeetingPolicy`.
2. Change them to `-MeetingAI` and `-TranscriptionWithMeetingAI`. Microsoft docs say these aren't fully released yet, so test after rollout.
3. After rollout, go to Teams admin center → **Meetings** → **Meeting policies**.
4. Open your default policy and your Copilot exception policy. Check **Allow AI in all meetings** and **Start transcription when AI is turned on**.

### 14. Decide if Copilot Studio spending moves to Cost management (from Nov 20, 2026)

This is optional. You can now set a spending policy on an agent or an environment, not only on people (MC1530368). Nothing moves until you create one of these policies.

*From Microsoft docs ([Manage Copilot Studio costs](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-manage-copilot-studio-costs)):*

1. Find the Copilot Studio environments you want to move. Skip any that use AI Builder: these policies don't cover it.
2. Go to **Copilot** → **Cost management** → **Configuration** → **Add spending policy**.
3. Enter a name. Under **Policy scope**, select **Resources**.
4. Select **Resource collection**, then **Specific environments**, and pick one environment. Don't start with **All environments**: it moves every environment. (To cover one agent, pick **Specific resource** instead. Apps and workflows can't be picked one by one; cover them with their environment.)
5. Set the limits and alerts, then finish the wizard. Allow up to 12 minutes.

- **Order of rules:** a Microsoft 365 admin center policy beats a Power Platform policy. A policy on an agent or environment beats a policy on a person.
- **To undo it:** remove the environment from the policy. The Power Platform settings come back by themselves.
- **Reports:** new usage for that environment shows in the Microsoft 365 admin center, not the Power Platform admin center (MC1530368).
- **Who does it:** people in **Copilot Studio Environment Admin** also need AI Administrator to manage these policies. Use **Copilot Delegated Admin** for that step.

### 15. Give Opal users a spending policy (from Nov 9, 2026)

From Nov 9, 2026, Opal needs usage-based billing and a spending policy (MC1540330). People without a policy may lose access.

1. Go to **Copilot** → **Cost management** → **Configuration**.
2. Select **Add spending policy**. Look for **Opal** under **Agents and services**.
3. If it's there, name the policy **Opal Frontier**. Scope it to **Copilot + Opal Access**. Check only **Opal**. Turn the per-user limit on (at least 2,000 credits a month). Finish the wizard.
4. If it isn't there yet, select **Cancel** and check again next week.

*From Microsoft docs, Nov 30, 2026 ([Understand usage-based billing](https://learn.microsoft.com/copilot/plan/usage-based-billing-overview-copilot-credits#services-managed-by-usage-based-billing)):* **Opal** is now on Microsoft's list of usage-based services. If it still isn't in your wizard, check again next week.

### 16. Keep Intelligent call delegation working (as early as Nov 17, 2026)

Intelligent call delegation screens incoming calls with AI. It leaves Frontier and moves to public preview, starting as early as Nov 17, 2026, and it now uses Copilot Credits (MC1537490). Tenants coming from Frontier stop screening calls if no spending is set up. If you don't use it, skip this.

1. Run `New-CopilotGroups.ps1 -WhatIf`, then `New-CopilotGroups.ps1`. It creates **Copilot Intelligent Call Delegation Access**.
2. Run `New-CopilotAccessPackages.ps1 -ApproverGroupName "<approver group>" -WhatIf`, then run it again without `-WhatIf`.
3. Go to **Copilot** → **Cost management** → **Configuration** → **Add spending policy**.
4. Name it **Intelligent Call Delegation**. Scope it to the new group.
5. Under **Agents and services**, select only **Intelligent call delegation**. Finish the wizard.

### 17. Review Power Platform connectors for Cowork (by mid-November)

Cowork can now use Power Platform connectors published as plugins (MC1542062). You allow or block them in the Microsoft 365 admin center. **Power Platform data loss prevention (DLP) policies do not apply to Cowork.**

1. Go to M365 admin center → **Agents** → **Tools**.
2. Open **Connectors**. Review each Power Platform connector.
3. Block the ones your data policies would block in Power Platform.
4. Check again later. Microsoft keeps adding connectors, and they show up in Cowork as they're added.

Blocking also stops connections people already made, and Cowork Automations. *From Microsoft docs ([federated connectors](https://learn.microsoft.com/microsoft-365/copilot/connectors/federated-connectors-overview)):* **Installed for** and agent sharing settings don't apply to federated connectors.

### 18. Decide who can run shared apps (Managed Runtime)

**Copilot Managed Runtime is generally available, mid-November to mid-December 2026 (MC1558033).** App building in Cowork no longer needs Frontier. Microsoft asks you to make the all-users policy below **before** the rollout ends. So this guide now suggests the second option, **Let shared apps just work**.

**Also choose who can build apps.** Cowork app building is on for **All users** by default. To limit it, go to **Copilot** → **Settings** → **View all** → **Build apps in Copilot**. Select **Specific users and groups**. Add **Copilot App Builder Access**. Select **Save**. See Copilot App Builder Access below.

*From Microsoft docs ([Manage licensing and Copilot Credits for apps on Copilot Managed Runtime](https://learn.microsoft.com/microsoft-365/admin/manage/apps/licensing-credits)):* every person who **runs** an app built in Cowork, Code or Copilot Studio needs a Power Apps Premium license or a spending policy that includes **Copilot Managed Runtime**. Sharing an app doesn't pay for running it. A Copilot license, E3 or E5 doesn't cover it either.

This guide scopes the **Managed Runtime** policy to **Copilot Managed Runtime Access**. That blocks anyone a maker shares an app with who isn't in the group. Pick one:

- **Keep it small.** Leave the policy on the group. Tell makers that only group members can open their apps. People ask for access with the access package.
- **Let shared apps just work (Microsoft's suggestion, and this guide's choice from Nov 23, 2026).** Add a second policy for everyone with a small limit:
  1. Go to **Copilot** → **Cost management** → **Configuration** → **Add spending policy**.
  2. Name it **Managed Runtime All Users**. Leave the scope on **All users**.
  3. Turn off **Allow new Agents and services as they become available**. Check only **Copilot Managed Runtime**.
  4. Set the per-user limit to **100 credits** a month (about US$1). Microsoft says that covers several hundred app launches. If the wizard asks for more, use the lowest number it accepts.
  5. Set a policy limit and an alert. Finish the wizard.
  6. Keep **Copilot Managed Runtime Access** for heavy users. Give its policy a higher per-user limit (Microsoft's example is 1,000 credits), so it wins for them.

People with Power Apps Premium don't use credits for normal app use, so you don't need to leave them out.

### 19. Turn on Autopilot for a small group (Frontier, from Nov 17, 2026)

Autopilot is an always-on agent that works for one person. It has its own Entra identity, mailbox and cloud computer. It started rolling out to Frontier tenants on Nov 17, 2026, in the United States first. **It's off by default.** Microsoft tells you 24 hours before it reaches your tenant (MC1557730). If you don't want it, do nothing.

*From Microsoft docs ([Configure Autopilot (Frontier)](https://learn.microsoft.com/copilot/autopilot/admin-configure)):* a person needs all four: a Copilot license, Frontier, a spending policy with **Autopilot**, and the activation below.

1. Run `New-CopilotGroups.ps1 -WhatIf`, then without `-WhatIf`. Do the same with `New-CopilotAccessPackages.ps1`. People ask for the **Copilot + Autopilot Access** package. It also adds Copilot Access and Copilot Frontier Access.
2. Go to **Copilot** → **Cost management** → **Configuration** → **Spending policies**. Select **Add spending policy**.
3. Name it **Autopilot Frontier**. Choose **Identity**, then **Specific groups**. Add **Copilot + Autopilot Access**.
4. Turn off **Allow new Agents and services as they become available**. Under **Microsoft Copilot**, check only **Autopilot**.
5. Turn the per-user limit on (at least 2,000 credits a month). Add an alert. Finish the wizard.
6. Go to **Agents** → **All agents**. Search for **Autopilot**. Select **Autopilot (Frontier)**, then **Activate**.
7. **Select users:** pick **Copilot + Autopilot Access**. Don't pick **All users**.
8. **Spending policy:** pick **Autopilot Frontier**.
9. Read **Security policy**, **Accept permissions** and **Memory & personalization**. Select **Activate agent**.

`New-CopilotSpendingPolicies.ps1` can make step 2 to 5 for you, but its Autopilot service ID is a guess. Check it with `-ShowServiceIds` first.

**Know this before you turn it on:**

- **Memory is always on.** Your Copilot personalization settings don't apply to Autopilot.
- **No eDiscovery, retention or legal hold** for Autopilot chats yet. Keep people on legal hold out of the group.
- **Conditional Access:** policies that target **All users** don't cover the Autopilot's agent identity. Add agent identities to the policies you rely on.
- **Model:** it uses GPT-6.1 Sol from OpenAI as a Microsoft subprocessor. If you turned OpenAI off, it uses GPT-5.6 Sol in Azure OpenAI instead. There's no model picker for Autopilot.
- **It stops without a message.** If a person isn't in a spending policy with Autopilot, or the policy runs out of credits, Autopilot just stops. It doesn't tell them why. Tell users to contact the help desk if their Autopilot stops answering. Add an alert to the **Autopilot Frontier** policy.
- **Labeled files aren't skipped.** Autopilot can read email and files with sensitivity labels. Use permissions and encryption to keep content away from it.
- **Edge on the person's PC:** where it's turned on, Autopilot can work in Microsoft Edge on the person's device, and asks before payments or account changes. Your Edge policies and DLP still apply.
- **Privacy and legal requests:** an admin can export one person's Autopilot memory and sessions with Microsoft's export script. Admins can't delete that data for the person. For bulk or leaver deletion, open a Microsoft support case. *From Microsoft docs ([Export a user's Autopilot data](https://learn.microsoft.com/copilot/autopilot/admin-configure#export-a-users-autopilot-data)).*
- **To stop one person's Autopilot:** take them out of **Copilot + Autopilot Access**. Then go to **Agents** → **All agents** → **Autopilot (Frontier)** → **Instances**, and block or delete their Autopilot. Removing them from the group alone doesn't remove an Autopilot they already have. Blocking can take about an hour.
- **Who does it:** *Not checked.* Use **Copilot Agent Management Admin** (AI Administrator) to activate it, and **Copilot Billing Admin** (Billing Administrator) to create the policy.

### 20. Choose who can keep using a model after the license limit (December)

From early December (Frontier) and mid-December 2026 (everyone), people who hit a model limit in Chat, Word, Excel or PowerPoint get two choices: switch to **Auto** for free, or keep their model and spend Copilot Credits (MC1557754). This needs a new spending policy service, **Models with usage-based billing in Chat and Office**. The model picker will also show models a person can't use, greyed out.

1. Run `New-CopilotGroups.ps1 -WhatIf`, then without `-WhatIf`. It creates **Copilot Usage-Based Models Access**.
2. Run `New-CopilotAccessPackages.ps1 -ApproverGroupName "<approver group>" -WhatIf`, then without `-WhatIf`. The package is Elevated tier, because it spends credits.
3. When the service shows up, go to **Copilot** → **Cost management** → **Configuration** → **Add spending policy**.
4. Name it **Chat and Office Models**. Scope it to **Copilot Usage-Based Models Access**.
5. Turn off **Allow new Agents and services as they become available**. Check only **Models with usage-based billing in Chat and Office**.
6. Turn the per-user limit on (at least 2,000 credits a month). Add an alert. Finish the wizard.
7. Check your other policies. Any policy with **Allow new Agents and services as they become available** on gets this service by itself (see step 4).
8. Tell your help desk about the new credits icon and the `/cost` prompt, which shows what a session cost.

People still need the AI provider group for the model they want, like **Copilot Anthropic Models Access**.

### 21. Decide on in-app browsing in the Copilot desktop app (by Jan 3, 2027)

From early January 2027, links in Copilot chat can open inside the Copilot desktop app on Windows and Mac, next to the chat (MC1560922). This isn't Cowork browser use, so **Copilot + Cowork Browser Access** doesn't control it. It's a device policy, not a group setting.

**New on Nov 30, 2026 (MC1568702):** the device policies for the built-in browser are out now. They cover allowed and blocked sites, downloads, cookies, pop-ups, sign-in and network.

**New on Dec 7, 2026 (MC1574669):** from mid-December to early January, the built-in browser gets a **New tab** button. People can type any web address or search, not only open links from Copilot. This only shows where the built-in browser is on. If you allow it, your site block and allow lists matter more.

**Microsoft's posts and docs don't agree on the default.** MC1560922 says it turns on by default in January. MC1568702 and Microsoft docs say it's off for work accounts unless you turn on `BrowsingEnabled`. So set the policy yourself. Then the default doesn't matter.

*From Microsoft docs ([Configure Microsoft Copilot policies](https://learn.microsoft.com/windows/client-management/configure-microsoft-copilot-policies)):*

1. Download the Microsoft Copilot policy templates and import `copilotapp.admx` into Intune. (On Mac, use the domain `com.microsoft.Copilot`.)
2. Create a policy under **Microsoft Copilot** → **Browsing**. Set **Enable browsing capabilities** (`BrowsingEnabled`):
   - **To keep it off:** set it to **Disabled**. Links open in the person's default browser.
   - **To allow it:** set it to **Enabled**. Then, under **Microsoft Copilot**, also set **URLBlocklist** (and **URLAllowlist** if you use one), **DownloadRestrictions**, and **EdgeEntraCopilotPageContext** (whether Copilot can read the open page) to match your Edge policies.
3. Assign the policy to your devices. Test sign-in to your main sites with a small group first.

`BrowsingEnabled` doesn't stop Cowork from opening websites to finish a task. To control that, use `CopilotCoworkToolActionsEnabled` (see Copilot + Cowork Browser Access).

## Feature access groups

### Copilot Access

*Not checked.*

1. Go to Entra admin center → **Groups** → **Copilot Access** → **Licenses**.
2. Assign the Microsoft Copilot license.
3. Keep the **Microsoft Copilot with Graph-grounded chat** service plan turned on (MC1405498).

E7 includes Copilot, so E7 users can skip the license but should stay in the group. E5 doesn't include Copilot. Groups inside this group don't get licenses. See [License options for Microsoft Copilot](https://learn.microsoft.com/microsoft-365/copilot/microsoft-365-copilot-licensing).

### Copilot Frontier Access

*Checked in the admin center on Oct 23, 2026.*

1. Go to M365 admin center → **Copilot** → **Settings** → **View all**.
2. Select **Copilot Frontier**. The panel title is **Turn on Frontier features**.
3. Select **Specific users and groups**. The other options are **No access** and **All users**.
4. Add **Copilot Frontier Access**.
5. Select **Save**. The page says changes can take up to 3 hours.

The page also says:

- People need a Microsoft 365 Copilot license for Copilot Frontier features. Since MC1529472, they don't need one to enroll. They need a license for each product they preview.
- People in Microsoft's Technology Adoption Program (TAP) get Frontier early but don't show up here.
- It shows an estimate of how many of 10,000 assignments you've used.

*Not checked:* the earlier version of this guide said to add people directly and not put other groups inside this group.

### Copilot + Opal Access

*Checked in the admin center on Oct 23, 2026.*

1. Go to M365 admin center → **Copilot** → **Settings** → **View all**.
2. Select **Opal (Frontier)**.
3. Under **Choose who can access Opal**, select **Specific user groups**. The other option is **No users**.
4. Add **Copilot + Opal Access**.
5. Select **Save**.
6. Finish setup in the Opal admin portal. The page says Opal needs this one-time setup, needs Global Administrator, and won't work until you do it.

*Not checked:* the earlier version of this guide said the group owner must also be a member. See [Get started with Opal](https://learn.microsoft.com/microsoft-365/copilot/opal-settings-manage).

### Copilot Studio Access

*Not checked.*

1. In Entra admin center, assign the Copilot Studio license to this group.
2. In Power Platform admin center, go to **Environments** → \[environment\] → **Edit** → **Security group**. Set this group.

### Copilot Pilot Ring

Add it next to the main group when you test a new setting. It's also the only group in the **Copilot New Services Pilot** spending policy.

### Groups we removed

`New-CopilotGroups.ps1` reports these while they're still in your tenant, and deletes them when you add `-RemoveRetiredGroups`:

- **Copilot + Cowork Access.** Cowork access now comes from the Cowork spend groups. To give people a Cowork plugin, see Cowork plugins below.
- **Copilot + Code Access.** Code access will come from a Code spending policy, the same way as Cowork.
- **Copilot Preview Models Access.** Use **Copilot Independent Processor Models Access** instead. Move any AI provider setting that still uses it before you delete it.

### Copilot Code: turn it on (Frontier)

**This changed on Oct 21, 2026.** Copilot Code began rolling out to Frontier tenants (MC1519871), and Microsoft docs now list **Code (Copilot license required)** as a usage-based service. So Code is no longer on hold: it belongs in a spending policy like Cowork. On Oct 23, 2026 **Code** wasn't in my spending policy wizard yet, so check your own wizard first.

To use Code, a person needs a Microsoft Copilot license and a spending policy that includes Code. Do this:

1. Deploy the unified Microsoft Copilot app. On Windows devices in Frontier, set the Copilot update channel to **Beta**.
2. Run `New-CopilotGroups.ps1 -IncludeCodeGroups` and `New-CopilotAccessPackages.ps1 -IncludeCodePackages`. This creates **Copilot + Code Spend Limit**, **Copilot + Code Spend Unlimited** and **Copilot + Code Secure Execution Exemption**, and their packages.
3. Create the Code spending policies in the policy table below.
4. Set the Code controls. The table below shows each one and its default.
5. Assign **Copilot + Code Secure Execution Exemption** to the **Policy exemption group** setting in secure local execution. Keep that group very small. On Nov 10, 2026 this setting wasn't in the admin center yet (it only matters once local execution is on), so check again when you turn on local coding.

**The Code controls** (*from Microsoft docs: [Manage Copilot Code for your organization](https://learn.microsoft.com/copilot/code/code-admin)*). These are set for the whole organization, not per group.

| Control | Default | What it does |
| --- | --- | --- |
| Pre-install Copilot Code components | Off | Installs the Code parts when the Copilot app starts |
| Automatic approval in Code (Frontier) | All users | Lets people allow Copilot to approve its own actions instead of confirming each one |
| Code execution location (Frontier) | Cloud only | Where sessions run: **Cloud only**, or **User devices and in the cloud**, which turns on local coding |
| GitHub account connection in Code (Frontier) | No users | Whether people can connect a GitHub account |
| Allowed GitHub connections | Both | Which GitHub services are allowed: Both, GitHub.com only, GitHub Enterprise only, or None |
| Organization data in local Code sessions (Frontier) | No users | Whether Code running on a person's device can use Microsoft 365, Work IQ and plugin data as context. The admin center has no separate setting for cloud sessions |

**Secure local execution** (*from Microsoft docs: [Secure local execution in Copilot Code](https://learn.microsoft.com/copilot/code/code-secure-local-execution)*). Only for people using local coding, on Windows 11 version 24H2 or later. Mac is planned.

| Control | Default | What it does |
| --- | --- | --- |
| Secure local execution | On for local mode | Runs local projects inside a protected environment |
| Policy exemption group | None | Lets the people in one group run local projects outside the protected environment. Use **Copilot + Code Secure Execution Exemption** |
| Allowed folders | Project folder and build tool files | Gives read or read/write access to more folders |
| Blocked file paths | None | Blocks folders. A blocked path always wins over an allowed one |
| Outbound network access | Allow approved hosts | Whether Code can reach all hosts, approved hosts only, or none |

## Spend groups and spending policies

A spending policy decides two things: who can use a paid Copilot service, such as Cowork, and how many credits they can spend. Anyone in a policy can use its services, even if the limit is tiny. To keep someone out of a service, take them out of every policy that includes it.

### Create a spending policy

*Checked in the admin center on Oct 23, 2026* (I opened the wizard and selected **Cancel**).

1. Go to M365 admin center → **Copilot** → **Cost management** → **Configuration**.
2. Select **Add spending policy**.
3. Microsoft docs now list five steps: **policy scope** → **agents and services** → **limits and alerts** → **billing method** → **review and add**. My wizard on Oct 23, 2026 showed five too. For **policy scope**, use **Identity** for people, or **Resources** for Copilot Studio agents and environments (see Do these first, step 14).
4. On **Agents and services**:
   - Turn off **Allow new Agents and services as they become available** (unless this is the pilot policy).
   - Uncheck every service the policy doesn't need. In a new policy, all of them start checked.
5. Pick the group on the scope step. You can only pick security groups, not single people, so put people and resource accounts in a group first.
6. Set the limits. The per-user limit must be at least 2,000 credits a month (see Do these first, step 5). Set a policy threshold alert, and user alerts if the policy has a per-user limit.
7. Pick the billing method, then finish the wizard.

The **Cost management** page has three tabs: **Overview**, **Configuration** and **Consumption**.

**Check the default policy first.** If it covers all users and has services checked, everyone can use those services. Uncheck the services and turn off the new-services setting. *Not checked.*

### Services in the wizard

*Checked in the admin center on Oct 23, 2026.*

| Service in the wizard | What's inside | Who uses the credits |
| --- | --- | --- |
| **Microsoft Copilot** (select the arrow to expand it) | **Cowork**, **Advanced work in OneDrive**, **Advanced work in SharePoint**. Each says "Copilot license required" | Licensed Copilot users |
| **Code** (new) | Copilot Code. Microsoft docs list it as "Code (Copilot license required)" | Licensed Copilot users in Frontier (MC1519871) |
| **Work IQ API for custom apps and agents** |  | *Not checked:* people using custom agents or apps that read Microsoft 365 data through Work IQ |
| **Copilot Managed Runtime** |  | *Not checked:* people running apps built in Cowork, Copilot Studio or the command line |
| **Teams Phone Agent** |  | Teams Phone Agent resource accounts, not people |

*From Microsoft docs, Nov 23, 2026 ([Understand usage-based billing](https://learn.microsoft.com/copilot/plan/usage-based-billing-overview-copilot-credits#services-managed-by-usage-based-billing)):* Microsoft's list of services now also has **Copilot Agents with Work IQ**, **Autopilot** (group: Copilot + Autopilot Access), **Models with usage-based billing in Copilot Chat and Office** (group: Copilot Usage-Based Models Access), **Opal** (group: Copilot + Opal Access), **Clipchamp: Copilot video creation**, **Teams: Consecutive interpretation**, **Teams: Intelligent Call Delegation** (group: Copilot Intelligent Call Delegation Access), **Microsoft Copilot Studio**, **Microsoft Customer Center Intelligence** and **Windows 365 Agent**. Your wizard may not show all of them yet. Only add a service to a policy when you've decided who should get it.

*Not checked:* the credit details from the earlier version of this guide (0.1 credit per Managed Runtime call; Work IQ used inside Cowork is billed to Cowork; Teams Phone Agent acts like a plain auto attendant when credits run out).

### Policy layout

| Policy name | Check these services | Group | Per-user limit | Owner |
| --- | --- | --- | --- | --- |
| Cowork Limited | Cowork | Copilot + Cowork Spend Limit | On, at least 2,000 credits | Copilot program owner |
| Cowork Unlimited | Cowork | Copilot + Cowork Spend Unlimited | Off | Copilot program owner |
| Cowork Temporary Unlimited | Cowork | Copilot + Cowork Spend Unlimited Temp | Off. Set a policy limit and an alert | Copilot program owner |
| SharePoint OneDrive Advanced Work | Advanced work in SharePoint, Advanced work in OneDrive | Copilot SharePoint OneDrive Advanced Access | On | Copilot program owner |
| Work IQ API | Work IQ API for custom apps and agents | Copilot Work IQ API Access | On | App platform / Power Platform team |
| Managed Runtime | Copilot Managed Runtime | Copilot Managed Runtime Access | On, higher than the all-users policy (for example 1,000 credits) | App platform / Power Platform team |
| Managed Runtime All Users (optional, by hand) | Copilot Managed Runtime | All users | On, 100 credits (see Do these first, step 18) | App platform / Power Platform team |
| Teams Phone Agent | Teams Phone Agent | Copilot Teams Phone Agent Accounts (resource accounts only) | Optional | Teams voice admins |
| Copilot New Services Pilot | As few as the wizard allows. New-services setting **on** | Copilot Pilot Ring | On | Copilot program owner |
| Code Limited | Code | Copilot + Code Spend Limit | On, at least 2,000 credits | Copilot program owner |
| Code Unlimited | Code | Copilot + Code Spend Unlimited | Off | Copilot program owner |
| Autopilot Frontier | Autopilot | Copilot + Autopilot Access | On, at least 2,000 credits | Copilot program owner |
| Chat and Office Models | Models with usage-based billing in Chat and Office | Copilot Usage-Based Models Access | On, at least 2,000 credits | Copilot program owner |

**Two more policies, by hand for now.** **Opal Frontier** (service Opal, group Copilot + Opal Access) and **Intelligent Call Delegation** (service Intelligent call delegation, group Copilot Intelligent Call Delegation Access). `New-CopilotSpendingPolicies.ps1` doesn't create them yet, because Microsoft hasn't published their Graph service IDs. Microsoft docs now list both services by name, so look for them in your wizard.

**Policy names changed in this version.** They used to have a dash in the middle, like Cowork – Limited. The new Graph API only accepts letters, digits and spaces in a policy name (10 to 64 characters), so the names above work in both the admin center and the API.

Need different budgets for different phone agents? Make one group and one policy per budget. Keep the Teams Phone Agent group's owners to a few people, and don't put it in an access package, because its members are resource accounts.

### New services pilot (Copilot Pilot Ring)

The new-services setting adds each new paid service Microsoft releases to that policy. Use it in one small policy only, so a few testers see new services first.

1. Create a policy named **Copilot New Services Pilot**.
2. Scope it to **Copilot Pilot Ring** (a few IT and power users).
3. Check as few services as the wizard allows.
4. Leave **Allow new Agents and services as they become available** on.
5. Turn the per-user limit on. Set a small monthly policy limit and an alert to the Copilot program owner.

When Message Center announces a new paid service, test it with the pilot ring. If it works, add it to the main policies yourself.

- **The pilot ring gets new services before anyone reviews them.** Keep the group small and review it every quarter.
- **Some new services are for resource accounts, not people,** like Teams Phone Agent. Check what was added after each release.

If you don't want anything added automatically, skip this policy.

### Temporary unlimited Cowork (30 days)

People in the Limited group can ask for unlimited Cowork for 30 days. Entra removes it on day 30. Only Limited group members can see the request. This is set up by `New-CopilotAccessPackages.ps1`.

| Piece | Setting |
| --- | --- |
| Group | Copilot + Cowork Spend Unlimited Temp |
| Spending policy | **Cowork Temporary Unlimited**: Cowork only; this group; per-user limit **off**; a monthly policy limit and an alert to the Copilot program owner; new-services setting **off** |
| Access package | Copilot + Cowork Access (Temporary Unlimited, 30 days). It adds people to the Temp group only |
| Who can ask | Members of **Copilot + Cowork Spend Limit** only |
| Approval | Manager, then the approver group |
| How long | 30 days. People can't extend it or pick dates |
| Can't be combined with | Copilot + Cowork Access (Unlimited) |

- **They stay in Limited, but only one policy applies.** Microsoft docs now say a person in more than one policy for the same service is put on **one** policy, and the other policies' settings are not added together. The Temp policy has no per-user limit, so Microsoft compares its policy limit. Set that limit higher than the Limited per-user limit, or the Temp policy won't win. After 30 days they are back on Limited.
- **Only the Temp group is removed** at the end.
- **Credits they already spent still count.** Moving between groups or policies does not reset a person's spending for the month (MC1470425). Someone who spends a lot during the 30 days may hit their Limited limit as soon as the Temp access ends.
- **They can ask again.** If someone asks often, move them to Unlimited.
- **The policy limit and the alert are your safety net,** because there is no per-user limit for those 30 days.
- **Test this with one person first.** Run `Get-CopilotSpendingReport.ps1 -UserPrincipalName <person>` before, during and after their 30 days. It shows which policy covers them for Cowork, how much they've used this month and how much is left.

### Model templates (Cowork)

A model template is a list of models. Attach one to a Cowork spending policy to control which models those users can pick. **Microsoft renamed model profiles to model templates.** On Nov 2, 2026 the docs dropped model profiles; on Nov 23, 2026 they describe model templates.

*From Microsoft docs ([Configure model templates](https://learn.microsoft.com/copilot/implement/usage-based-billing-copilot-credits-setup#configure-model-templates)):*

1. Go to **Copilot** → **Cost management** → **Configuration**.
2. Select **Model templates**, then **Add model template**.
3. Enter a name. You can't rename a template later.
4. Under **Platforms and models**, pick at least two models. Keep the models marked **Required**.
5. Optional: under **Apply to spending policies**, pick the Cowork policies. Select **Add**.

In a policy, the step only shows when **Cowork** is checked. Pick **Apply model selection automatically** to let Microsoft choose, or **Customize model selection** to use a template.

- A template sets which models Cowork uses for **Auto** and which show in the model picker. Models left out can't be used by people in that policy.
- If you pick every model, new models are added to the template by themselves.
- You can't delete a template that a policy still uses.
- A template can't use a provider that's turned off in your AI provider settings.

*Not checked in the admin center.* On Oct 23, 2026 the **Configuration** tab only showed **Spending policies**.

| Policy | Template to use |
| --- | --- |
| Cowork Limited | Lower-cost models |
| Cowork Unlimited | Apply model selection automatically |
| Cowork Temporary Unlimited | Same as Limited, unless the person asked for a specific model |

### Credit requests

People without a spending policy see a request option on Cowork and other paid services.

**1. Choose who can ask.** See Do these first, step 6.

**2. Send requests to your access package.**

*Checked in the admin center on Oct 23, 2026* (up to the **Add request policy** button):

1. Go to **Copilot** → **Cost management** → **Overview**.
2. Under **Users requesting credit increases**, select **View requests**. This opens **Credit requests**.
3. Select the **Request policies** tab.
4. Select **Add request policy**.

*From Microsoft docs ([Monitor Copilot Credit spending](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-copilot-credits-monitor-spending)), the rest of the steps:*

5. Choose **All products and services**, or **Specific product or service** and pick the service. A service policy wins over an all-services policy.
6. Enter the **redirect URL** and the **message** people see. Paste the My Access link for **Copilot + Cowork Access (Limited)** as the redirect URL.
7. Optional: add a **Learn more** link and name the system that handles requests.
8. Select **Save**.

Requests that match your policy still show in **All requests**, labelled **Handled externally**. You can still approve, reject or mark them as done. The label does not tell you what your own system decided.

### Who can manage the policies

*From Microsoft docs ([Set up usage-based billing](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-copilot-credits-setup)):*

| Task | Roles |
| --- | --- |
| Create a spending policy, add or change a billing method | Global Administrator, Billing Administrator |
| Edit policies, limits, alerts and billing methods (can't create policies) | AI Administrator, License Administrator |
| View spending only | AI Reader, Global Reader, other reader roles |

### When a person is in more than one policy

- **Only one policy applies.** *From Microsoft docs:* when a person is in more than one policy for the same service, Microsoft picks one policy in this order: highest per-user limit, then largest policy limit, then the policy created most recently. The settings from the other policies are **not** combined. A policy with no per-user limit is compared using its policy limit.
- **Access:** they can use a service if any policy they're in selects that service (Microsoft docs, How access to Copilot Cowork is determined, Nov 9, 2026). The order above picks the limits, not the access.
- **Removing access:** take them out of every policy that includes that service. Lowering a limit does not remove access.
- **Hitting the limit does not move them.** When someone runs out of credits they stay on that policy and can request more. Microsoft does not move them to another policy.
- **Spending follows the person.** Credits used under an old policy still count under the new one in the same month.
- **A task already running can finish.** *From Microsoft docs:* if a running task goes over a per-user limit, the extra usage is not billed and is not shown as used credits.

Keep each person in only Limited or Unlimited for a service. The access packages enforce this.

### Set spending policies with Graph (new, preview)

Microsoft released Microsoft Graph APIs for Copilot cost management in mid-October 2026 (MC1521616). They are on the **beta** endpoint, so Microsoft can change them and they are not supported in production.

What you can do with them: read the tenant credit balance, create, change and delete spending policies, pick the groups a policy applies to, turn services on or off in a policy, set email threshold alerts and their recipients, and read one person's credit balance.

What you still do by hand: the **Allow new Agents and services as they become available** switch is not in the API. Model templates are not in the API either.

`New-CopilotSpendingPolicies.ps1` in this folder uses these APIs to create the policies in the table above. Run it with `-WhatIf` first.

- **Already made your policies in the admin center?** Run `New-CopilotSpendingPolicies.ps1 -UpdateExisting -WhatIf`. It matches policies by name. Then it sets their limits, turns on missing services and links the right group. It only adds: extra services or groups are listed, not removed.
- **Cowork Temporary Unlimited has no per-user limit,** so give it a smaller monthly limit with `-TempPeriodLimit`.
- **Check the result** with `Get-CopilotSpendingReport.ps1`. It flags policies that aren't on, have no group, cover all users, have no alert, or aren't in this guide.

Things to know before you run it:

- A new policy is created **disabled**. It turns itself on after you add a group and it passes Microsoft's checks.
- A policy name must be 10 to 64 characters and only letters, digits and spaces.
- Every change to a policy needs the policy's current ETag, so run the script again rather than editing a policy at the same time in the admin center.
- Two policies can't cover the same group and the same service. Microsoft refuses the second one.
- Microsoft only documents a few service names (`cowork`, `workIQ`). Microsoft's create example now also shows `researcherCritiqueAndCouncil`. For the others, read the service names off a policy you made in the admin center, then pass them to the script.
- You need **CopilotCostManagement-Policy.ReadWrite.All** and **CopilotCostManagement-Assignment.ReadWrite.All**, and the Billing Administrator or Global Administrator role to create policies. AI Administrator and License Administrator can manage policies that already exist.

See [Microsoft 365 Copilot Cost Management API overview](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/admin-settings/cost-management/overview).

## Model access groups

*Checked in the admin center on Oct 23, 2026.* There are three pages under **Copilot** → **Settings** → **View all**:

- **AI providers operating as Microsoft subprocessors.** Lists **Anthropic** and **OpenAI**.
- **AI providers operating as independent processors.** Lists **SpaceXAI**, **Mistral AI** and **Anthropic Models with Data Retention**. These run under the provider's own terms.
- **Experimental and preview AI models.** This list was empty when I checked.

The provider lists can differ by tenant and region.

### Copilot Anthropic Models Access and Copilot OpenAI Models Access

*Checked in the admin center on Oct 23, 2026.*

1. Go to **Copilot** → **Settings** → **View all** → **AI providers operating as Microsoft subprocessors**.
2. Select the arrow next to **Anthropic** to expand it.
3. Under **Choose which users can access Anthropic models**, select **Specific users and groups**. The other options are **All users** and **No users**.
4. Add **Copilot Anthropic Models Access**. Select **Save**.
5. Do the same for **OpenAI** with **Copilot OpenAI Models Access**.

*Not checked:* for Copilot Studio, also allow external models in the Power Platform admin center.

### Copilot SpaceXAI Models Access

The scripts make a separate group for SpaceXAI. Its access package also adds Copilot Access and Copilot Frontier Access, because SpaceXAI is Frontier only.

*From Microsoft docs ([SpaceXAI as a subprocessor](https://learn.microsoft.com/microsoft-365/copilot/spacexai-subprocessor)):*

1. Go to **Copilot** → **Settings** → **View all** → **AI providers operating as Microsoft subprocessors**.
2. Under **Available subprocessors for your organization**, select **SpaceXAI**.
3. Under **Choose which users can access SpaceXAI operated models**, choose specific users and groups. The other options are **All users** and **No users**.
4. Add **Copilot SpaceXAI Models Access**. Select **Save**. You need AI Administrator or Global Administrator.

**SpaceXAI has two separate settings.** The setting above covers Word, Excel and PowerPoint. From early November it also covers Chat for people with usage-based billing (MC1474124). Cowork and Copilot Studio use the **SpaceXAI** row under **AI providers operating as independent processors**. Use **Copilot Independent Processor Models Access** there, and get legal and privacy sign-off first. One setting doesn't carry over to the other. See [Connect to SpaceXAI models](https://learn.microsoft.com/microsoft-365/copilot/connect-to-ai-models). *Checked in the admin center on Oct 23, 2026:* SpaceXAI showed only on the independent processors page, so check that the subprocessor row is in your tenant.

*From Microsoft docs:* the subprocessor setting is off by default, is Frontier only, and isn't available in the EU, EFTA, UK or government clouds.

### Copilot Independent Processor Models Access

Use this group for every independent-processor provider, including SpaceXAI for Cowork and Copilot Studio. Its access package is Admin tier, because data leaves Microsoft's terms.

*Checked in the admin center on Oct 23, 2026.*

1. Get legal and privacy sign-off first. These providers use their own terms, not Microsoft's.
2. Go to **Copilot** → **Settings** → **View all** → **AI providers operating as independent processors**.
3. Select the arrow next to the provider (for example **Mistral AI** or **Anthropic Models with Data Retention**).
4. Under **Choose which users can access ...**, select **Specific users and groups**. The other options are **All users** and **No users**.
5. Add **Copilot Independent Processor Models Access**. Select **Save**.

- **Models that keep your data** appear as **Anthropic Models with Data Retention** on this page. Use this group for them.
- *Not checked:* accepting the provider's terms. Microsoft docs say SpaceXAI needs Global Administrator and a terms checkbox. The providers I saw were already allowed, so I didn't see that step.

Don't use the Pilot Ring for these providers. Sending data outside Microsoft's terms is a legal decision.

### Model access and billing: keep them in step

**Short answer:** a model group says which models a person can see. A spending policy says whether they can run the paid service at all. For Cowork you need both, and nothing in the admin center links them. You line them up yourself.

*Checked in the admin center on Dec 1, 2026* (provider scopes, spending policy services, model templates). *From Microsoft docs* ([Manage Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-admin-governance#manage-models), [Assign AI provider access to users and groups](https://learn.microsoft.com/copilot/implement/copilot-ai-provider-user-sec-group-access)): provider assignments apply to the provider, not to one model, and are enforced across Microsoft Copilot and Copilot Studio.

| Where people use the model | Model group alone | Needs a spending policy too? |
| --- | --- | --- |
| **Cowork** | Doesn't give access. It only changes which models show. | **Yes.** A policy that includes **Cowork** gives access. Without one, the model group does nothing for Cowork |
| **Chat and Office, models past the license limit** | Doesn't cover it | **Yes.** The **Models with usage-based billing in Chat and Office** service (step 20 in Do these first) |
| **Chat and Office, models included in the license** | Enough | No |
| **Copilot Studio** | Not enough | Studio billing is separate. A Power Platform admin must also allow the provider in each environment |
| **Independent processors** (SpaceXAI, Mistral AI) | Gives access | Not a billing question. It's a legal sign-off |

What this means in practice:

- A person in a model group but in no Cowork spending policy can't use Cowork.
- A person in a Cowork spending policy but not in the model group still gets Cowork. They just don't see that provider's models, and **Auto** picks from the rest.
- A model template (see Model templates (Cowork)) narrows the models further, for Cowork only.
- *Not checked:* how a model template behaves for a person who is in the policy but not in the provider's group. Microsoft docs only say a template can't use a provider that's turned off.

**Two ways to keep them in step**

| Option | When to use it | Tradeoff |
| --- | --- | --- |
| **A. Bundle in access packages** | You use this guide's groups (**Copilot + Cowork Spend Limit** and **Copilot + Cowork Spend Unlimited**). Add **Copilot Anthropic Models Access** and **Copilot OpenAI Models Access** to the `Groups` list of the two Cowork packages in `New-CopilotAccessPackages.ps1`. Don't add **Copilot Independent Processor Models Access**: it's Admin tier and needs legal sign-off | Easy to review, and you can remove one group without the other. Everyone who gets Cowork gets both providers. Someone who needs Cowork without Anthropic needs a separate package |
| **B. Point the provider settings at the groups your spending policies already use** | Your Cowork spending policies are scoped to their own groups (for example, one group per department and tier) and you don't want a second set of groups | No new groups. You must keep the two lists in step by hand |

*Option B was set up in a test tenant on Dec 1, 2026.* Steps:

1. Go to **Copilot** → **Settings** → **View all** → **AI providers operating as Microsoft subprocessors**. You need AI Administrator or Global Administrator.
2. Select the arrow next to **Anthropic**. Keep **Specific users and groups** and keep **Copilot Anthropic Models Access** in the box.
3. Add every group that a spending policy with **Cowork** uses. Leave out groups whose policies don't include Cowork, for example a tier that only covers the Work IQ API.
4. Select **Save**. The panel shows "Changes saved".
5. Do the same for **OpenAI**.
6. Leave **AI providers operating as independent processors** alone.

Picker tips (checked Dec 1, 2026): type the group's name up to the tier's first two letters, wait about 3 seconds for the list to filter, then press Enter. If you press Enter too early, the picker adds the first group in the unfiltered list. Check every group in the box before you select **Save**.

When you add a group to a Cowork spending policy, add it to both providers too. Microsoft docs say each provider takes up to 999 users and groups.

**Before you deploy**

| Item | What to check |
| --- | --- |
| Permissions | AI Administrator or Global Administrator to change provider settings (Microsoft docs). *Not checked:* the least role for spending policies |
| Prerequisites | A spending policy that includes Cowork and has a billing method. Provider settings turned on |
| Known gaps | Chat and Office models past the license limit need their own policy (step 20). Copilot Studio needs the Power Platform admin center setting |
| Check each month | Compare the groups in your Cowork spending policies with the groups in the Anthropic and OpenAI boxes |

## Capability and exception groups

### Copilot + Cowork Browser Access

*Checked in the admin center on Oct 23, 2026.*

1. Go to **Copilot** → **Settings** → **View all** → **Browser use in Microsoft Copilot**. (It's also under **Copilot** → **Cowork** → **Settings**.)
2. Turn on **Allow local browser use**. The page says this lets Copilot experiences such as Cowork and Chat use the local Microsoft Edge browser for people.
3. Under **Choose who can use browser access**, select **Specific users and groups**. The other option is **All users**.
4. Add **Copilot + Cowork Browser Access**. Select **Save**.

*Not checked:* the device side. In Intune admin center → **Devices** → **Configuration** → \[Edge profile\] → **Assignments**, set the Edge policy `CopilotCoworkToolActionsEnabled` and assign the profile to this group. Needs Edge 152 or later.

### Copilot Advanced Package Upload Access

See Do these first, step 2.

### Copilot Agent Sharing Access

*Checked in the admin center on Oct 23, 2026.*

1. Go to M365 admin center → **Agents** → **Settings** → **Sharing**.
2. Under **Choose who can share agents with anyone in the organization**, select **Specific users**. The other options are **All users** and **No users**.
3. Add **Copilot Agent Sharing Access**. Select **Save**.

The page says this affects agents built with Agent Builder, and people who can't share with everyone can still share with named people and security groups. The same choice also appears in **Copilot** → **Settings** → **View all** → **Agents**.

### Cowork plugins

*Checked in the admin center on Oct 23, 2026.*

1. Go to **Agents** → **Tools**. The **Registry** tab lists **Plugins**, **Skills**, **MCP servers** and **Connectors**.
2. Select the plugin. It has an **Overview** tab and a **Users** tab, plus **Install** and **Block** buttons.
3. To limit who can find it: on **Users**, under **Available to**, select **Specific users and groups** (other options: **All users**, **No users**). Add the Cowork spend groups (Limited, Unlimited and Temp). Select **Save**.

*From Microsoft docs ([Manage plugins for Copilot Cowork](https://learn.microsoft.com/microsoft-365/copilot/cowork/cowork-manage-plugins)):* to install it for people automatically, select the plugin, then **Installed for** → **Specific users/groups**, then **Next** and install. I didn't open **Install** in the admin center.

*From Microsoft docs:* no single tenant setting turns off plugin sharing.

**New: Engage plugin (Nov 16, 2026).** It's off by default. To offer it, use the steps above (MC1530609). It only does what each person can already do in Engage.

**New: Workforce Intelligence plugin (Frontier, from Nov 16, 2026).** It answers questions about org structure and skills for leaders and managers (MC1552389). It needs Frontier and a configured Workforce Insights agent. Make it available only to your leaders and managers group, not to all Cowork users. It doesn't give anyone more access to people data.

**New: plugins in PowerPoint (late November 2026).** Copilot in PowerPoint can use plugins too (MC1556104). It uses the same plugin settings above, so check **Available to** on each plugin before the rollout.

**New: plugins in Copilot in Word and Excel (early December 2026).** The plugin registry now reaches Copilot in Word and Excel, so people can use plugins there too (MC1578590). It uses the same **Available to** setting. A plugin you limited to the Cowork spend groups won't show in Word or Excel for anyone else. That's fine for most plugins. If a plugin is useful in Word or Excel for all Copilot users, add **Copilot Access** to its **Available to** list. Not every plugin works in every app. *From Microsoft docs ([Manage plugins, skills, and MCP servers](https://learn.microsoft.com/microsoft-agent-365/admin/manage-plugins-skills-mcp-servers)):* **Agents** → **Tools** → **Plugins** → \[plugin\] → **Users**, then **All users**, **No users** or **Specific users and groups**.

**New: Sales plugin (late November 2026).** Sales skills in PowerPoint become a **Sales** plugin that people turn on from **Choose plugins** in Copilot or **Plugins** in Cowork (MC1558023). Go to **Agents** → **Tools** → **Plugins**, select **Sales**, and set **Available to** to your sellers group, not all users.

### Brand kits (optional, not in the scripts)

**New on Dec 7, 2026 (MC1579701):** Cowork can now make documents and decks with a brand kit. People name the kit in the prompt or pick it with **+**. Cowork only uses kits a person can already see. There's no Cowork admin switch for it.

Who can **make** and **publish** brand kits is set with two Cloud Policy settings. Each one points at a **mail-enabled** security group. The scripts don't make these groups, because Microsoft Graph can't create mail-enabled security groups. Make them by hand if you want to limit brand kits. Suggested names: **Copilot Brand Kit Creators** and **Copilot Brand Managers**.

*From Microsoft docs ([Configure brand kit governance and organizational assets](https://learn.microsoft.com/microsoft-365/copilot/copilot-restrict-brand-kit-creation)):*

1. Go to M365 admin center → **Teams and groups** → **Active teams and groups** → **Security groups**. Select **Add a mail-enabled security group**. Make **Copilot Brand Kit Creators**, then **Copilot Brand Managers**. Give each an email address.
2. Go to config.office.com → **Customization** → **Policy Management**. Open your policy that applies to **all users**.
3. Search for **Restrict brand kit creation**. Set it to **Enabled**. Enter the email address of **Copilot Brand Kit Creators**. Select **Apply**.
4. Search for **Elevated role for Brand Managers**. Set it to **Enabled**. Enter the email address of **Copilot Brand Managers**. Select **Apply**.
5. Finish the wizard. Check the policy scope is **Tenant** and its priority is **0**. It can take up to 24 hours.

Brand managers must be in **both** groups to publish an official kit. People in neither group can still use official kits and kits shared with them.

### Copilot Teams Policy Exceptions

*Checked in the admin center on Oct 23, 2026.*

1. Go to Teams admin center → **Meetings** → **Meeting policies**.
2. Create or open the special Copilot policy on the **Manage policies** tab. The setting is in the **Copilot and other AI** section, named **Copilot**. Its options are **On**, **On with saved transcript required**, **On with transcript saved by default** and **Off**.
3. On the **Group policy assignment** tab, assign that policy to this group.

**Changing from mid-November (MC1532253).** **Allow AI in all meetings** and **Start transcription when AI is turned on** replace the **Copilot** setting. Your values move over by themselves. See Do these first, step 13.

*Not checked:* **Voice** → **Calling policies**, and whether groups inside this group are ignored. Add people directly to be safe.

### Copilot Cloud Policy Exceptions

*Not checked.* Microsoft 365 Apps admin center (config.office.com) → **Customization** → **Policy Management** → \[new policy\] → **Scope**. Scope the policy to this group. Give it a lower priority number than the all-users policy, so it wins.

From late November 2026, new Copilot Pages and new Notebooks are saved in each person's OneDrive, so your OneDrive DLP and retention rules apply to them (MC1449182). The **Create and view Copilot Pages and Copilot Notebooks** policy still works, but Microsoft plans to retire it later.

Related: *Checked in the admin center on Oct 23, 2026:* **Web search for Microsoft Copilot** in **Copilot** → **Settings** → **View all** says to manage it in the Microsoft 365 Apps admin center.

### Copilot App Builder Access

This limits who can build apps in Cowork and in Copilot Studio.

**Cowork (new on Nov 23, 2026).** *From Microsoft docs ([Build apps in Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-build-apps#enable-or-disable-app-building)):* app building is on for **All users** by default, and no longer needs Frontier (MC1558033).

1. Go to M365 admin center → **Copilot** → **Settings** → **View all**.
2. Search for **Build apps in Copilot** and select it.
3. Select **Specific users and groups**. Add **Copilot App Builder Access**. The other options are **All users** and **No users**.
4. Select **Save**.

People who lose access can still open, share and delete apps they already built. Copilot Code has no separate app setting: the Code spending policy decides who builds there.

**Copilot Studio.**

*Checked in the admin center on Oct 23, 2026* (up to the **Set up** button):

1. Go to M365 admin center → **Apps** → **Overview**. The page is marked **Preview**.
2. Find the **App creation paths** card and select **Set up**.

*Not checked* (I didn't open **Set up**; from the earlier version of this guide):

3. Find **Copilot Studio** app creation. Limit it to **Copilot App Builder Access**.
4. Select **Save**. You need Global Administrator or Power Platform Administrator. Open Copilot Studio tabs can keep the old setting for up to 15 minutes.

You can also use the Power Platform command line (pac). *Not checked:*

```powershell
pac admin update-tenant-settings --setting-name powerPlatform.powerapps.enabledGroupsManagedAppsMcsPreview --setting-value '<group object ID>'
```

- Building an app in Cowork also needs the Cowork spending policy, because it spends Cowork credits.
- *Not checked:* Copilot Studio app building uses the environment's credits in the Power Platform admin center, not a spending policy. From Nov 20, 2026 you can change that per environment. See Do these first, step 14.
- *Checked in the admin center on Oct 23, 2026:* **Apps** → **Settings** only had **Environment groups**.

See [Environment routing for Copilot Managed Runtime](https://learn.microsoft.com/power-platform/admin/default-environment-routing-copilot-managed-runtime#frequently-asked-questions).

Set up Copilot + Code Secure Execution Exemption with the other Code groups. See Copilot Code: turn it on.

For agent settings (who can build, share, publish and receive agents), see the [Copilot Agent Delegation Guide](../Agents/readme.md).

## Admin groups

*Not checked.* Admin groups use **PIM for Groups** (`New-CopilotAdminPim.ps1`). The group always holds the role. People are *eligible* members: they turn the role on when they need it, for a few hours, with MFA and a reason. To give roles without PIM, run `New-CopilotAdminPim.ps1 -SkipPimPolicy`: it assigns the roles to the groups and leaves membership permanent.

| Group | Entra role(s) | How long it stays on | What it's for |
| --- | --- | --- | --- |
| Copilot Platform Admin | AI Administrator, Billing Administrator, Agent ID Administrator, Agent Registry Administrator, Office Apps Administrator, Compliance Administrator, Teams Administrator, SharePoint Administrator, Power Platform Administrator, Message Center Reader, Service Support Administrator | 4 hours, needs approval | Every Copilot admin center, Message Center and support tickets |
| Copilot Delegated Admin | AI Administrator | 8 hours, needs approval | M365 admin center → Copilot settings |
| Copilot Agent Management Admin | AI Administrator | 8 hours, needs approval | M365 admin center → Agents |
| Copilot Agent Registry Admin | Agent Registry Administrator | 8 hours, needs approval | **New.** The Entra Agent Registry: agent metadata, collections and who can see which agents |
| Copilot AI Reader | AI Reader | 8 hours | Read-only view of agents, Copilot settings and spending |
| Copilot Billing Admin | Billing Administrator | 4 hours, needs approval | Creating spending policies in Copilot → Cost management |
| Copilot Cost Reader | None | 8 hours | See the next section |
| Copilot Agent ID Admin | Agent ID Administrator | 4 hours, needs approval | Entra → Agent ID |
| Copilot Agent ID Developers | Agent ID Developer | 8 hours | Creating agent blueprints after **Users can register agent identity blueprints** is **No** |
| Copilot Office Apps Admin | Office Apps Administrator | 8 hours | Cloud Policy in config.office.com |
| Copilot Compliance Admin | Compliance Administrator | 4 hours, needs approval | Purview DLP, audit, eDiscovery, DSPM |
| Copilot Teams Admin | Teams Administrator | 8 hours, needs approval | Teams admin center |
| Copilot SharePoint Admin | SharePoint Administrator | 8 hours, needs approval | SharePoint admin center |
| Copilot Studio Environment Admin | Power Platform Administrator (or a smaller environment admin role) | 8 hours, needs approval | Power Platform admin center |
| Copilot Plugin Approvers | None | 8 hours | See the next section |
| Copilot Health Check Users | AI Reader, Security Reader, Reports Reader | 8 hours, needs approval | **New.** Running the [Billing](../Billing%20Health%20Check/README.md) and [Agent and Tools](../Agent%20and%20Tools%20Health%20Check/README.md) health checks, read-only. Also the scope of their Cowork plugins. See [Copilot Health Check Users](#copilot-health-check-users) |
| Copilot Entra ID Operations Reader | Global Reader | 8 hours, needs approval | **New.** Running the [Entra ID Operations Report](../Entra%20ID%20Operations%20Report/README.md) and the [Entra ID Security Review](../Entra%20ID%20Security%20Review/README.md), read-only. Also the scope of their Cowork plugins. See [Copilot Entra ID Operations Reader](#copilot-entra-id-operations-reader) |

I checked every role name above in the tenant on Nov 2, 2026. They all exist.

## Copilot Health Check Users

One group for the people who run the two Copilot health checks: the [Copilot Billing Health Check](../Billing%20Health%20Check/README.md) and the [Agent and Tools Health Check](../Agent%20and%20Tools%20Health%20Check/README.md). Both are read-only, so the group holds only reader roles.

**Make it role-assignable, and put it under PIM.** Both scripts here do that: `New-CopilotGroups.ps1` creates it as role-assignable, and `New-CopilotAdminPim.ps1` gives it the roles and makes people *eligible* members.

Why role-assignable:
- The Entra roles go on the **group**, not on each person, so adding or removing someone is one change, and an access review covers it.
- Groups Administrators, User Administrators and Exchange Administrators can't change who's in it. Global Administrators, Privileged Role Administrators **and the group's owners** can, so give the group no owners (or only people who already hold Privileged Role Administrator).
- With PIM for Groups, nobody holds the readers all the time: they activate for 8 hours with MFA, a reason and approval, and every activation is logged. `New-CopilotAdminPim.ps1` turns approval on, because Microsoft recommends approval for groups used to activate Entra roles, and Microsoft labels AI Reader a privileged role. Turn it off only if you accept that trade-off.
- Rules that come with it: it can't be dynamic, other groups can't be nested in it, and you can only set role-assignable when you create the group.

| Role | Why the health checks need it |
| --- | --- |
| **AI Reader** | Reads Copilot settings and agents ("read all aspects of Microsoft Copilot" in the roles reference), users, groups, owners, licenses, agent identities, blueprints, their permissions and role assignments. Two gaps to test: the Graph pages for listing agent identities and blueprints name only Agent ID Administrator for non-owners, and the Copilot cost management API (spending policies) documents Global Reader and Billing Administrator for reads, not AI Reader. Microsoft labels AI Reader a privileged role |
| **Security Reader** | Reads sign-in activity, Conditional Access policies, and Microsoft Defender (the advanced hunting queries for agents) |
| **Reports Reader** | Reads the Microsoft 365 Copilot usage report (the Cowork readiness funnel), where it's a listed role, and service principal sign-in activity |

**Broader option:** Global Reader covers almost all of this in one role, including the documented readers for spending policies, advanced hunting and Conditional Access, but it can read the whole tenant. Start with the three readers above; if a read returns 403, Global Reader for that run is the documented fallback.

Not covered by these readers, by design:
- **Agent 365 catalog** (`copilot/admin/catalog/packages`, used for agents and tools): Microsoft documents AI Administrator or Global Administrator. AI Reader reads "all aspects of Copilot", so test it first; if the catalog returns 403, activate **Copilot Agent Management Admin** for that run, or use `-SkipPackages` and let the Agent and Tools Health Check use Defender's agent list.
- **Per-person credit balances** in the Billing Health Check (`userBalances`): if a reader gets 403, run with `-SkipBalances`.
- **Purview audit search** (`-AuditDays` in the cleanup report): needs a Purview role such as **Audit Reader**, which is assigned in the Purview portal, not Entra.
- **Making changes** (blocking agents, disabling agent identities): not for this group. Use **Copilot Agent Management Admin** and **Copilot Agent ID Admin**.

Members also need a Microsoft 365 Copilot license and Cowork access (one of the Cowork spend groups) to run the checks in Copilot Cowork. Scope both health check plugins to this group when you upload them (**Agents > Tools > Registry > Upload > Scope users > Specific users or groups**).

## Copilot Entra ID Operations Reader

One group for the people who run the [Entra ID Operations Report](../Entra%20ID%20Operations%20Report/README.md), which checks the tenant against Microsoft's [Microsoft Entra operations reference guide](https://learn.microsoft.com/entra/architecture/ops-guide-intro), and the [Entra ID Security Review](../Entra%20ID%20Security%20Review/README.md), which checks it against CISA, CIS and attack guidance. Both are read-only and read the same things, so the group holds one reader role: **Global Reader**.

**Make it role-assignable, and put it under PIM.** Both scripts here do that, the same way as [Copilot Health Check Users](#copilot-health-check-users): `New-CopilotGroups.ps1` creates it as role-assignable, and `New-CopilotAdminPim.ps1` gives it Global Reader and makes people *eligible* members, active for 8 hours with MFA, a reason and approval.

- The role sits on the group, so Groups Administrators, User Administrators and Exchange Administrators can't add themselves. Only Global Administrators, Privileged Role Administrators and the group's owners can change who's in it. Give the group no owners.
- Approval is on because Global Reader reads everything a Global Administrator can, and Microsoft labels it a privileged role. Microsoft also recommends approval for groups used to activate Entra roles.
- Role-assignable groups can't be dynamic, can't have other groups nested in them, and can only be made role-assignable when they're created.

**Why Global Reader.** The report reads every part of Entra the operations guide covers. Global Reader is the one role that reads all of it, and for some reads it's the only reader role Microsoft documents:

| What the report reads | Least-privileged reader Microsoft documents | Covered by Global Reader |
| --- | --- | --- |
| Authentication methods policy, external collaboration (guest invite) settings | Global Reader | Yes |
| Conditional Access, named locations, Identity Protection risky users | Security Reader | Yes |
| Sign-in logs, admins' MFA registration, Entra recommendations, Entra Health alerts | Reports Reader | Yes |
| PIM role settings, role assignments, eligible assignments | Security Reader (PIM) | Yes |
| Access reviews, entitlement management, consent grants, app credentials, domains, licenses | Directory reads | Yes |

**Narrower option (test it).** Security Reader plus Reports Reader covers most of the report. They don't cover the authentication methods policy or the guest invite settings, where Microsoft documents Global Reader, so those checks may be skipped. If a few reads return 403 with the narrower pair, either accept the skipped checks or use Global Reader. Don't add an administrator role to make a read work.

**Not for this group:**
- **Making the fixes.** Use the matching admin role through its own PIM group (Conditional Access Administrator, Authentication Policy Administrator, Privileged Role Administrator and so on), for the change only.
- **Entra Connect, hybrid agents and Secure Score.** Tested through the Enterprise MCP, which returned 403 whatever the role. Not re-tested through the IT Admins MCP (it may now read some of them if the app holds the permission), so they stay on the report's manual checklist.

Members also need a Microsoft 365 Copilot license and Cowork access to run the report in Copilot Cowork, or a GitHub Copilot plan to run it in VS Code. Scope the Entra ID Operations and Entra ID Security Review plugins to this group when you upload them (**Agents > Tools > Registry > Upload > Scope users > Specific users or groups**). Review the group's eligible members with an access review, like the report itself recommends.

## Groups with no setting yet

| Group | Why | What to do for now |
| --- | --- | --- |
| Copilot Cost Reader | No role can view spending without also seeing other things | Give it AI Reader, or delete it and use Copilot AI Reader |
| Copilot Plugin Approvers | Plugin requests are under **Agents** → **Tools** → **Requests (preview)** (checked Oct 23, 2026). I didn't see an approver setting | Use it as a mailing or ticket queue, or give it AI Administrator |

## Audit logs

*Checked in the admin center on Oct 23, 2026:* Entra admin center → **Audit logs** lets you filter by **Date range**, **Service**, **Category** and **Activity**. Use it to see who changed **User settings**, such as the agent blueprint switch.

*From Microsoft docs ([Manage plugins for Copilot Cowork](https://learn.microsoft.com/microsoft-365/copilot/cowork/cowork-manage-plugins)):* Copilot and Cowork plugin activity is in Microsoft Purview audit, under **Copilot activities**, not in Entra audit logs.

## Change history

What changed in the admin centers on Oct 23, 2026, and every Message Center post that changed this guide: [changes.md](changes.md).

## Sources

Microsoft docs I read for this version (Dec 7, 2026):

- [Manage plugins, skills, and MCP servers](https://learn.microsoft.com/microsoft-agent-365/admin/manage-plugins-skills-mcp-servers)
- [Configure brand kit governance and organizational assets](https://learn.microsoft.com/microsoft-365/copilot/copilot-restrict-brand-kit-creation)
- [Configure access and governance for Brand Kits](https://support.microsoft.com/microsoft-365-copilot/configure-brand-kit-access-and-governance)
- [Manage Copilot Studio costs: choose what the policy covers](https://learn.microsoft.com/copilot/implement/usage-based-billing-manage-copilot-studio-costs#choose-what-the-policy-covers)
- [Manage Copilot Code for your organization (Frontier)](https://learn.microsoft.com/copilot/code/code-admin)
- Message Center, Dec 7: MC1578590, MC1579701, MC1574669, MC1575964, MC1579699, MC1575771, MC1480873 (updated Dec 3), MC1538999 (updated Dec 3), MC1520901 (updated Nov 30), MC1577171, MC1575196

From Nov 30, 2026:

- [Configure Microsoft Copilot policies (BrowsingEnabled and in-app browsing policies)](https://learn.microsoft.com/windows/client-management/configure-microsoft-copilot-policies)
- [Manage Copilot Code for your organization: device policy](https://learn.microsoft.com/copilot/code/code-admin#device-policy)
- [Configure Autopilot (Frontier): export a user's Autopilot data](https://learn.microsoft.com/copilot/autopilot/admin-configure#export-a-users-autopilot-data)
- [Access requests to usage-based billing experiences](https://learn.microsoft.com/copilot/implement/request-access-usage-based-billing-experiences)
- Message Center, Nov 30: MC1568702, MC1566261, MC1558023, MC1567263, MC1523085, MC1566260, MC1530595

From Nov 23, 2026:

- [Configure Autopilot (Frontier) for your organization](https://learn.microsoft.com/copilot/autopilot/admin-configure)
- [Understand usage-based billing: services managed by usage-based billing](https://learn.microsoft.com/copilot/plan/usage-based-billing-overview-copilot-credits#services-managed-by-usage-based-billing)
- [Configure model templates](https://learn.microsoft.com/copilot/implement/usage-based-billing-copilot-credits-setup#configure-model-templates)
- [Build apps in Copilot Cowork: enable or disable app building](https://learn.microsoft.com/copilot/cowork/cowork-build-apps#enable-or-disable-app-building)
- [Copilot Managed Runtime overview for admins: app building options](https://learn.microsoft.com/microsoft-365/admin/manage/apps/#app-building-options)
- [spendingPolicyServiceSetting resource type](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/admin-settings/cost-management/resources/spendingpolicyservicesetting)
- Message Center: MC1557730, MC1557754, MC1558033, MC1519871 (updated Nov 17), MC1556082, MC1560922, MC1556104, MC1560916, MC1560920, MC1557759, MC1532253 (updated Nov 19)
- Microsoft 365 roadmap: 571887 (Copilot Code, GA December 2026)

Microsoft docs I read for the Nov 16, 2026 version:

- [Access requests to usage-based billing experiences (new address)](https://learn.microsoft.com/copilot/implement/request-access-usage-based-billing-experiences)
- [Manage licensing and Copilot Credits for apps on Copilot Managed Runtime](https://learn.microsoft.com/microsoft-365/admin/manage/apps/licensing-credits)
- [Managing AI experiences enabled by usage-based billing (new address)](https://learn.microsoft.com/copilot/implement/usage-based-billing-manage-copilot-credits)
- Message Center: MC1546354, MC1552389, MC1449182, MC1550533, MC1550540, MC1479277 (updated Nov 9)

Microsoft moved many Copilot admin pages from `learn.microsoft.com/microsoft-365/copilot/...` to `learn.microsoft.com/copilot/...`. The old links still redirect.

Microsoft docs I read for the Nov 9, 2026 version:

- [How access to Copilot Cowork is determined](https://learn.microsoft.com/copilot/cowork/cowork-access)
- [Federated connectors overview](https://learn.microsoft.com/microsoft-365/copilot/connectors/federated-connectors-overview)
- [Manage policies for Work IQ MCP](https://learn.microsoft.com/microsoft-365/copilot/extensibility/work-iq/mcp/policy-governance-mcp)
- [Manage Copilot Studio costs](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-manage-copilot-studio-costs)
- Message Center: MC1540330, MC1537490, MC1542062, MC1536062, MC1542066, MC1539004, MC1538999, MC1540339, MC1536053, MC1535647, MC1536101

Microsoft docs I read for this version (Nov 2, 2026):

- [Manage Copilot Studio costs in the Microsoft 365 admin center](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-manage-copilot-studio-costs)
- [Manage transcript API access for Teams meetings](https://learn.microsoft.com/microsoftteams/meeting-transcript-api-access)
- [Plan for the retirement of Targeted release](https://learn.microsoft.com/microsoft-365/admin/manage/targeted-release-retirement)
- [Set-CsTeamsMeetingPolicy](https://learn.microsoft.com/powershell/module/microsoftteams/set-csteamsmeetingpolicy)
- [Pin Microsoft Copilot to the Windows taskbar](https://learn.microsoft.com/microsoft-365/copilot/pin-copilot-taskbar)

Microsoft docs I read for this version (Oct 26, 2026):

- [Microsoft 365 Copilot Cost Management API overview](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/admin-settings/cost-management/overview)
- [Create spendingPolicy (Graph beta)](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/admin-settings/cost-management/spendingpolicy-create)
- [spendingPolicy resource type](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/admin-settings/cost-management/resources/spendingpolicy)
- [spendingPolicyServiceSetting resource type](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/admin-settings/cost-management/resources/spendingpolicyservicesetting)
- [costManagementAlertSetting resource type](https://learn.microsoft.com/microsoft-365/copilot/extensibility/api/admin-settings/cost-management/resources/costmanagementalertsetting)
- [Managing AI experiences enabled by usage-based billing](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-manage-copilot-credits)
- [Monitor Copilot Credit spending](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-copilot-credits-monitor-spending)
- [Understand usage-based billing and cost management for Copilot Credits](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-overview-copilot-credits)
- [Set up usage-based billing for Copilot Credits](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-copilot-credits-setup)
- [Access requests to usage-based billing experiences](https://learn.microsoft.com/microsoft-365/copilot/request-access-usage-based-billing-experiences)
- [Discovery setting for AI experiences enabled by usage-based billing (deprecated setting)](https://learn.microsoft.com/microsoft-365/copilot/discovery-setting-ai-experiences)
- [Manage Copilot Code for your organization](https://learn.microsoft.com/copilot/code/code-admin)
- [Secure local execution in Copilot Code](https://learn.microsoft.com/copilot/code/code-secure-local-execution)
- [Agent settings in the Microsoft 365 admin center](https://learn.microsoft.com/microsoft-365/admin/manage/agent-settings)
- [Microsoft Entra built-in roles (Agent Registry Administrator)](https://learn.microsoft.com/entra/identity/role-based-access-control/permissions-reference)
- [Manage plugins for Copilot Cowork](https://learn.microsoft.com/microsoft-365/copilot/cowork/cowork-manage-plugins)
- [Restrict who can create applications and agents in Entra](https://learn.microsoft.com/entra/identity/role-based-access-control/delegate-app-roles#restrict-who-can-create-applications-and-agents)
- [Create an agent identity blueprint](https://learn.microsoft.com/entra/agent-id/create-blueprint)

Other sources from the earlier version (not re-read for this version):

- [Get started with the Microsoft Frontier Program](https://learn.microsoft.com/microsoft-365/admin/manage/get-started-frontier)
- [Get started with Opal in Microsoft Copilot](https://learn.microsoft.com/microsoft-365/copilot/opal-settings-manage)
- [Manage Copilot Cowork for your organization](https://learn.microsoft.com/microsoft-365/copilot/cowork/cowork-admin-governance)
- [Use the local browser with Copilot Cowork](https://learn.microsoft.com/microsoft-365/copilot/cowork/cowork-local-browser)
- [Managing AI experiences enabled by usage-based billing](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-manage-copilot-credits)
- [Custom request policies](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-copilot-credits-monitor-spending#configure-custom-request-policies)
- [Manage Copilot Code for your organization](https://learn.microsoft.com/copilot/code/code-admin)
- [Secure local execution in Copilot Code](https://learn.microsoft.com/copilot/code/code-secure-local-execution)
- [Anthropic models in Microsoft Online Services](https://learn.microsoft.com/microsoft-365/copilot/connect-to-ai-subprocessor)
- [OpenAI as a subprocessor](https://learn.microsoft.com/microsoft-365/copilot/openai-subprocessor)
- [Manage preview AI models](https://learn.microsoft.com/microsoft-365/copilot/manage-preview-ai-models)
- [Connect to SpaceXAI models (as an independent processor)](https://learn.microsoft.com/microsoft-365/copilot/connect-to-ai-models)
- [SpaceXAI as a subprocessor in Microsoft Online Services](https://learn.microsoft.com/microsoft-365/copilot/spacexai-subprocessor)
- [Assign AI provider access to users and groups](https://learn.microsoft.com/microsoft-365/copilot/copilot-ai-provider-user-sec-group-access)
- [Manage Microsoft Copilot settings in the M365 admin center](https://learn.microsoft.com/microsoft-365/copilot/microsoft-365-copilot-page)
- [Agent settings in Microsoft 365 admin center](https://learn.microsoft.com/microsoft-365/admin/manage/agent-settings)
- [Manage Copilot in Teams meetings](https://learn.microsoft.com/microsoftteams/copilot-teams-transcription)
- [Admin policies for Copilot Pages and Notebooks (Cloud Policy scoping)](https://learn.microsoft.com/microsoft-365/loop/cpcn-admin-configuration)
- [Understand usage-based billing and cost management for Copilot Credits](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-overview-copilot-credits)
- [Understand costs for Business Applications in Work IQ](https://learn.microsoft.com/power-platform/admin/business-applications-work-iq/understand-costs)
- [Copilot Managed Runtime licensing FAQ](https://learn.microsoft.com/microsoft-365/admin/manage/apps/licensing-faq)
- [Copilot Managed Runtime: scope app creation](https://learn.microsoft.com/microsoft-365/admin/manage/apps/?view=o365-worldwide#enable-copilot-managed-runtime-for-your-tenant)
- [Setup – Teams Phone Agent – Usage-based billing](https://learn.microsoft.com/microsoftteams/aa-cq-setup-teams-phone-agent-ubb)
- [License options for Microsoft Copilot](https://learn.microsoft.com/microsoft-365/copilot/microsoft-365-copilot-licensing)
- [Create assignmentPolicies (specificAllowedTargets)](https://learn.microsoft.com/graph/api/entitlementmanagement-post-assignmentpolicies)
- [Environment routing for Copilot Managed Runtime (app creation spaces)](https://learn.microsoft.com/power-platform/admin/default-environment-routing-copilot-managed-runtime#frequently-asked-questions)
- [Grant agents access to Microsoft 365 resources](https://learn.microsoft.com/entra/agent-id/grant-agent-access-microsoft-365)
- Message Center: MC1470425, MC1479276, MC1479277, MC1472007, MC1506733, MC1506728, MC1505609, MC1511056, MC1506727, MC1508238, MC1506318, MC1474461, MC1474124, MC1469329, MC1483844, MC1405498, MC1484008, MC1454973, MC1509799, MC1332811, MC1529472, MC1490899, MC1532253, MC1530368, MC1530609, MC1526652, MC1530612, MC1481315, MC1526676, MC1429018
