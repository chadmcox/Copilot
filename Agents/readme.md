# Copilot Agent Delegation Guide

Updated Dec 7, 2026 · @Chad Cox

> **Do the [Access Governance Guide](../Access%20Governance%20Guide/readme.md) first.** This guide is step 2 and uses the groups and admin roles its scripts create.

Who can **build**, **share**, **publish** and **receive** Copilot agents in Microsoft 365. Microsoft changes these settings often, so check each path in your own tenant before you rely on it.

## The big idea

**You can't fully stop people from building agents.** Anyone with a Microsoft Copilot license can open Agent Builder and Copilot Studio. What you can control is where an agent goes after it's built:

1. **Build.** Who can create agents, and with which tools.
2. **Share.** Who can share an agent with other people.
3. **Publish.** Which agents an admin approves for the whole organization.
4. **Assign.** Who sees each agent, who has it installed and who has it pinned.

Lock down steps 2 to 4, and a badly built agent stays with the one person who built it.

## Do these first

### Overdue: do now

| Where | What to do | Why |
| --- | --- | --- |
| M365 admin center → **Agents → Settings → Agent and plugin access** | Leave **Built by Microsoft** and **Built by your organization** on. Turn off **Built by external publishers** until you've reviewed them. **Save** | Since Oct 30, the Copilot Connectors page follows this setting. Docs also call it **Allowed agent types** (MC1454973) |
| M365 admin center → **Copilot → Settings → View all → Advanced package uploads** | **Specific users or groups** → add **Copilot Advanced Package Upload Access**. **Save** | Since Oct 25, everyone can upload agents and plugins that run actions or MCP servers unless you limit it (MC1472007) |
| Entra admin center → **Entra ID → Users → User settings** | Set **Users can register agent identity blueprints** to **No**. **Save**. Put agent developers in **Copilot Agent ID Developers** | Otherwise every user can create agent identities (MC1506733). Since Nov 4, agents that make their own identities need an admin grant (MC1506728) |

Docs call the blueprint switch **Users can create agent blueprints**. It's the same switch.

### No deadline: do now

| Where | What to do | Why |
| --- | --- | --- |
| M365 admin center → **Agents → Settings → Sharing** | **Specific users** → add **Copilot Agent Sharing Access**. **Save** | Stops everyone from sharing Agent Builder agents with the whole organization |
| M365 admin center → **Agents → Settings → Agent feedback sharing** | Pick **No agents** (default), **All agents** or **Selected agents**. **Save** | Decides whether agent owners see users' ratings and comments. Insights Agent usage analytics and feedback are now GA, and the Insights Agent V2 (Frontier) preview is retired. Owners add **Insights Agent** from the agent picker (MC1520901, updated Nov 30) |
| M365 admin center → **Agents → All agents → [agent] → Connected agents** | Check this tab before you approve an agent | Agents can now call Agent 365 agents over Agent2Agent. Only admins can install those (MC1478975) |
| M365 admin center → **Agents → Settings → Activity classification** and **AI value** (Frontier) | Leave on, or turn off if your privacy rules say so. To stop Cowork classification for some people, use a Feature access management policy | New and on by default for Frontier tenants from mid-November. It sorts agent sessions and Cowork work into use cases for reports. Users can opt out in their profile (MC1557759) |

### Dated: Nov 14, 2026 to January 2027

| By | Where | What to do | Why |
| --- | --- | --- | --- |
| **Now (Frontier, from Nov 17)** | M365 admin center → **Agents → All agents → Autopilot (Frontier) → Activate** | Only if you want Autopilot: **Select users** → **Copilot + Autopilot Access**, and pick the **Autopilot Frontier** spending policy. Never **All users** | Autopilot is an always-on agent with its own Entra identity. Off by default. Memory is always on, and its chats aren't covered by eDiscovery or legal hold yet. Full steps: step 19 in the Access Governance Guide (MC1557730) |
| **Before mid-Dec** | M365 admin center → **Copilot → Settings → View all → Build apps in Copilot** | **Specific users and groups** → add **Copilot App Builder Access**. **Save** | Managed Runtime is GA. App building in Cowork is on for all users and no longer needs Frontier (MC1558033) |
| **Nov 14 (passed)** | Teams admin center → **Meetings → Meeting settings → Transcript API access** | Turn **WorkIQ access** **On** only if an agent or app reads live meeting transcripts through Work IQ | Off by default since Nov 14. Apps that use it stopped working until you turn it on |
| **Mid-Nov** | M365 admin center → **Agents → Tools → Connectors** | Block the Power Platform connectors your data policies would block. **Save** | Cowork can now use them, and Power Platform DLP doesn't apply to Cowork. Blocks also stop existing connections and Cowork Automations (MC1542062) |
| **Nov 18 (passed)** | Microsoft 365 Organizational Data Service (MODS) | Only if you send custom data to the Workforce Insights endpoint: switch to the **Microsoft 365 profile** endpoint. For non-public data, join the private preview first | That endpoint is retiring and your old selection doesn't carry over (MC1542066) |
| **Before Dec 23** | Power Platform admin center → **Manage → Copilot Studio** | Sort agents by harness and model. Find the ones on **GPT Chat Latest (October)** and tell their owners to test on **GPT Chat Latest (November)**. Owners who need more time can switch to **GPT-6 Luna** | On Dec 23, agents on the October version move to the November version by themselves. GPT Chat Latest now updates often, with only 30 days to test each time. GPT-6 Luna gives 30 days' notice, or 60 with **Continue using retired models** (MC1566261) |
| **Late Nov** | M365 admin center → **Agents → Tools → Plugins → Sales** | **Available to** → **Specific users and groups** → your sellers group. **Save** | Sales skills in PowerPoint become a Sales plugin for PowerPoint and Cowork (MC1558023) |
| **Early Dec (new)** | M365 admin center → **Agents → Tools → Plugins** → [plugin] → **Users** | Check **Available to** on each plugin. If a plugin should work in Word or Excel for every Copilot user, add **Copilot Access** | Plugins now also show in Copilot in Word and Excel, using the same setting. A plugin limited to the Cowork spend groups won't show there for anyone else (MC1578590) |
| **Early Dec** | M365 admin center → **Agents → Tools → Registry → Work IQ MCP → Policies** | Turn the memory read policy off if agents shouldn't read a person's memory | On by default (MC1539004) |
| **January 2027** | Agent 365 Business Analytics (was Copilot Analytics) → **Access management** | If you changed the Viva feature access settings for identifiable output, report publishing, dashboard export, report customization or agent metrics export, make matching access policies within 30 days | Access moves into the product. Global, AI and Viva Insights admins manage it. Managers see team cost insights by default (MC1557764) |
| **By Jan 15, 2027 (new)** | Fabric admin portal → **Tenant settings** → **Users can use the Power BI Model Context Protocol server endpoint** | Turn it off, or limit it to a security group, such as **Copilot Studio Access**. **Apply** | If you never set it, it turns on for everyone in early to mid-January. Then any AI client, such as GitHub Copilot, can create and edit Power BI semantic models through MCP. If you already set it, your choice stays (MC1579699) |
| **By Jan 31, 2027 (new)** | Power Platform admin center → **Manage → Environments** | Check the **Last activity** column. Open **Environment retention policies**. Exclude environments that hold Copilot Studio agents, flows or apps you need, even if they're quiet | Inactive sandbox environments are deleted from Feb 1, 2027 (after 180 days by default), production no earlier. The agents in them go too (MC1575771) |
| **Before end of Jan 2027** | M365 admin center → **Copilot → Settings → All settings → Access requests to usage-based billing experiences** | **Specific users and groups** → add **Copilot Access**. **Save**. From mid-December, add a link to your own guidance | From the end of January, Cowork, Code and Autopilot show for every Copilot user. This decides who can ask for them. See step 6 in the Access Governance Guide (MC1546354) |

### Tell people

| When | Who | Message |
| --- | --- | --- |
| Mid-Nov 2026 | SharePoint site owners | New SharePoint agents use Agent Builder, and `.agent` files stop working in April 2027. See [SharePoint agents are changing](#sharepoint-agents-are-changing) (MC1511052) |
| Mid-Nov 2026 | Agent Builder makers | Scheduled prompts are on by default and run for the person who made them, on published agents only. There's no admin switch yet (MC1302906) |
| Mid-Nov to late Dec 2026 | Everyone | The standalone Word, Excel and PowerPoint agents are leaving. Ask Chat instead. Old chats stay readable but can't continue (MC1536062) |
| Nov 30 to Dec 31, 2026 | People who use scheduled prompts in Copilot Chat | Schedules move to **Tasks → Scheduled** in the Copilot app. Check your schedules there. Make again any that didn't move before Dec 31, when the old Power Platform scheduled prompts stop. Limit: 10 active and 50 total per person (MC1550533) |
| By Dec 18, 2026 | Copilot Studio makers | You can share a workflow with co-owners who can edit and run it. Check the connections it uses before you share. There's no admin switch (MC1575196) |
| December 2026 | Cowork users | Cowork can make documents and decks with a brand kit. Name the kit in your prompt, or pick it with **+**. You can only use kits you can already see. To limit who makes and publishes kits, see Brand kits in the Access Governance Guide (MC1579701) |
| December 2026 (Frontier) | Workspaces users | Workspaces (was Notebooks) no longer let you pick Researcher, Analyst or Designer. Just ask in the chat. The agents are still in the Copilot app (MC1550540) |
| Nov 30, 2026 and Feb 15, 2027 | Copilot Studio makers | Some models retire on the Microsoft Copilot harness: Mistral Medium 3.5 on Nov 30; Claude Opus 4.8 and 5, Claude Sonnet 4.6 and 5, and Chat GPT Sol 6 on Feb 15, 2027. Agents move to the newer model by themselves. Test them first. Find them in the Power Platform admin center → **Manage → Copilot Studio** (MC1559394) |
| Mid-Nov 2026 to Mar 2027 | SharePoint page authors | The new **Agent Chat** web part puts an agent on a SharePoint page. Adding it doesn't give people access to the agent, and the agent doesn't read the page (MC1559633) |
| Late Nov 2026 | PowerPoint users | Copilot in PowerPoint can use plugins. Only plugins made available to them show up (MC1556104) |
| Dec 8, 2026 | Copilot Studio makers who use Dataverse | Agents can run as a Dataverse agent user tied to an Entra agent identity, with their own least-privilege security role (MC1560996) |
| By Dec 31, 2026 | Copilot Studio makers with a custom web chat | People can now connect third-party services inside the chat. Custom web UIs on the Standard harness need a code change (MC1548034) |

## 1. Who can build agents

| Tool | Who can use it by default | How to control it | Group to use |
| --- | --- | --- | --- |
| **Agent Builder** (in the Copilot app) | Everyone with a Microsoft Copilot license | You can't turn off building for some people. Control sharing (step 2) and who can use agents at all (**Agents → Settings → User access**) | Copilot Agent Sharing Access (for sharing) |
| **Copilot Studio** | Everyone with a Copilot license, a Copilot Studio license or a trial | 1. Assign the Copilot Studio user license to a group. 2. In the Power Platform admin center, go to **Manage → Tenant settings → Copilot Studio authors** and add the group. 3. Turn off self-service trials. 4. Limit each environment to a security group. 5. Use data policies to block channels and connectors | Copilot Studio Access |
| **Apps in Copilot Studio and Cowork** | On by default in both. Since Managed Runtime went GA (mid-Nov to mid-Dec 2026), Cowork app building doesn't need Frontier (MC1558033) | Cowork: **Copilot → Settings → View all → Build apps in Copilot** → **Specific users and groups**. Copilot Studio: run `pac admin update-tenant-settings --setting-name powerPlatform.powerapps.enabledGroupsManagedAppsMcsPreview --setting-value '<group object ID>'`. Copilot Code: only people in a Code spending policy can build | Copilot App Builder Access |
| **Autopilot** (Frontier) | Nobody. Off by default (MC1557730) | **Agents → All agents → Autopilot (Frontier) → Activate**, plus a spending policy with **Autopilot** | Copilot + Autopilot Access |
| **SharePoint agents** | Anyone who can edit a site and has a Copilot license | Turn off agents on sensitive sites with **Restricted content discovery**. Turn off the **Microsoft Copilot for SharePoint** service plan for people who shouldn't use them | None (site-level setting) |
| **Agents with actions or MCP servers** (uploaded packages) | Everyone, unless you limit it. The Oct 25, 2026 date has passed | **Copilot → Settings → Advanced package uploads** | Copilot Advanced Package Upload Access |
| **Teams custom apps** (sideloading) | Depends on your Teams app setup policy | Teams admin center → **Teams apps → Setup policies → Upload custom apps**. Turn it on only in a policy for developers | Your developer group |
| **Teams apps and agents** (who gets them) | Depends on your Teams app settings | Teams admin center → **Teams apps → Manage apps → Manage access**. From mid-October to mid-November 2026 this is one guided flow: who can use the app, who gets it installed, the permissions, and allow or block (MC1515931). Nothing changes until you select **Apply** | Your audience group |
| **Entra agent identities** (blueprints) | Every user, unless you change it | Set **Users can register agent identity blueprints** to **No**. Give the **Agent ID Developer** role to people who need it | Copilot Agent ID Developers |
| **Agent Builder scheduled prompts** | Everyone who can use Agent Builder, from mid-November | Microsoft doesn't list a separate switch. They run only for the person who made them, and aren't shared with the agent. They don't run on draft agents (MC1302906) | None |
| **Copilot Studio evaluations** | Agent authors | Give the **Evaluation Viewer** role to people who only review results, so they don't need authoring rights (MC1532073) | Your review group |
| **MCP servers and tools** | Developers register them, then an admin approves | M365 admin center → **Agents → Tools → Requests**. Needs AI Administrator | Copilot Agent Management Admin |

**Copilot Studio can't be turned off.** Microsoft says to use data policies so nobody can chat with agents you haven't approved. Even with **Copilot Studio authors** set, people with a Copilot license can still open Copilot Studio.

## 2. Who can share agents

How far an agent can go depends on the tool that built it.

| Built with | How far it can be shared | Setting |
| --- | --- | --- |
| Agent Builder | With specific people, or with the whole organization | **Agents → Settings → Sharing**. With **Specific users**, only Copilot Agent Sharing Access members can share broadly. Everyone can still share with named people |
| Copilot Studio | A small group, for testing only. Reaching everyone needs admin approval | Publish request (see step 3) |
| SharePoint | People who already have access to the `.agent` file, in Teams | SharePoint file permissions |
| Agents Toolkit (developers) | Through a Teams app package | Teams setup policies and admin approval |

**Sharing never gives access to data.** An agent only shows each person what that person can already open.

## 3. Publishing to the whole organization

When a maker publishes an agent to the organization, it goes to a request queue. An admin must approve it before anyone else can find it.

1. Go to M365 admin center → **Agents → All agents → Requests**.
2. Open the request. Check the owner, what data it reads and what actions it can take.
3. Select **Publish to store**.
4. Pick who can install it. **Start with a small group**, like Copilot Pilot Ring.
5. Optional: pick who gets it installed for them.
6. Pick a policy template. Review the permissions. Grant consent only if they make sense.
7. Select **Publish**.

Check the **Connected agents** tab too, if the agent has one (MC1478975). *From Microsoft docs ([Manage agent requests](https://learn.microsoft.com/microsoft-365/admin/manage/agent-requests)):* a request can also show **Pending activate**, and people can ask to install a blocked Microsoft agent with **Allow user to install**.

To reject it, select **Reject submission**. To clear out old requests, go to **Agents → Settings → Agent management rules** and add a rule that rejects requests older than a set number of days.

**Who approves:** people in **Copilot Agent Management Admin** (AI Administrator, turned on through PIM). **Copilot Plugin Approvers** can be your review queue, because there's no separate approver setting.

## 4. Giving agents to people

Every agent has three separate settings. They're under M365 admin center → **Agents → All agents → [agent] → Users**.

| Setting | What it does | When to use it |
| --- | --- | --- |
| **Available to** | Who can find the agent and install it themselves | Most agents. People add it when they need it |
| **Installed for** | Who has it installed for them automatically | Agents a team needs every day |
| **Pinned** | Who sees it at the top of their agent list. Admins get 3 pin slots | The one or two agents everyone should notice |

Rules of thumb:

- **Use groups, never single people.** Pick a group you already have for that audience, like a department group, instead of making a new one.
- **Start small.** Make a new agent available to Copilot Pilot Ring first. Then widen it.
- **Install only what people need.** If you install an agent for the entire organization, everyone gets it, whatever **Available to** says.
- **Pin sparingly.** Pin only agents that are deployed. Pins can take up to 6 hours to show up.
- **Need a group just for one agent?** Name it `Copilot <Agent name> Agent Access`, like the other groups in this repo. Give it through an access package so it gets reviewed.

**Cowork plugins are assigned elsewhere:** go to **Agents → Tools → [plugin] → Installed for**. Pick the Cowork spend groups (Limited, Unlimited and Temp), because those are the people who can use Cowork. No single tenant setting turns off plugin sharing. **New in early December:** plugins also show in Copilot in Word and Excel and use the same **Available to** setting (MC1578590). If a plugin should work there for every Copilot user, add **Copilot Access** too. New Microsoft plugins are assigned the same way: Planner (MC1540339), Engage (GA Nov 16, off by default, MC1530609) and Workforce Intelligence (Frontier, from Nov 16, MC1552389). Give Workforce Intelligence only to **Copilot Workforce Insights Agent Access**, not to every Cowork user.

**One place for installs.** Microsoft made unified app and agent installation GA on Nov 18, 2026 (MC796790). If your tenant's availability is unified, installs you set in the Microsoft 365 admin center and the Teams admin center stay in sync. Teams app setup policies no longer install apps, and installs made through them aren't carried over. Check your important installs in **Agents → All agents → [agent] → Users → Installed for**.

**Plugins replace the Agents button.** From late October to late November 2026, users see a **Plugins** button instead of **Agents**, **Agents & Skills** or **Customize** (MC1484008). You still manage agents in the same admin pages.

## 5. Examples: setting up Microsoft's own agents

**Not every agent should go to every user.** Before you assign an agent, ask four questions:

1. **What data can it see?** People data, HR data and customer data need a smaller audience.
2. **What can it do?** Agents that send email, change records or call other systems need a smaller audience.
3. **Who actually needs it?** If only one team uses it, only that team gets it.
4. **Does it cost extra?** Some agents use Copilot Credits or need another license.

Here's how Microsoft's own agents should look in **Agents → All agents → [agent] → Users**:

| Agent | Who should get it | Available to | Installed for | Pinned | Why |
| --- | --- | --- | --- | --- | --- |
| **Researcher** and **Analyst** | Everyone with a Copilot license | Can't be changed | Everyone (Microsoft installs them) | No longer pinned by default. Pin them yourself under **Manage pinned agents** if you want (MC1479277) | You can't limit these to a group. Your only choice is to leave them on or block them for everyone |
| **Workforce Insights** (Frontier) | Leaders, managers and their delegates | **Copilot Workforce Insights Agent Access** | Same group | Same group | It shows people data about a leader's organization. Microsoft says to pilot it with specific groups. Members also need Copilot Frontier Access |
| **Sales** | Sellers who use Dynamics 365 Sales or Salesforce | **Copilot Sales Agent Access** | Same group | Optional | It only works for people connected to a CRM. Also add a Teams app setup policy for the same group |
| **Employee Self-Service** (HR and IT) | Everyone, after a pilot | Pilot group first (about 5 to 10% of staff), then **Entire organization** | Same as Available to | Everyone, once it's live | Your team builds it from Microsoft's template in Copilot Studio, so it arrives as a publish request. Microsoft suggests a pilot of 5 to 10% |
| **Legal** (Cowork for Legal plugin, Legal Skills in Word) | Your legal team | Can't be limited to a group today | Can't be limited to a group today | n/a | You can only turn these on or off for everyone. Turn them off if most people shouldn't use them (MC1509799) |

### How to limit an agent to a group

This example uses the Workforce Insights agent and a group called **Copilot Workforce Insights Agent Access**.

1. **Create the group.** Name it `Copilot <Agent name> Agent Access`. Give it through an access package with manager approval, so it's reviewed.
2. **Check the baseline.** Go to **Agents → Settings → User access**. Make sure the group's members can use agents at all, for example with **All users** or a group that includes them.
3. **Open the agent.** Go to **Agents → All agents** and select the agent. Select the **Users** tab.
4. **Set Available to.** Select **Specific users or groups can install**. Add the group. Don't pick **All users in the organization can install**.
5. **Set Installed for.** Select **Specific users or groups**. Add the same group. Never pick **Entire organization** here: it installs the agent for everyone, whatever **Available to** says.
6. Select **Update**.
7. **Pin it (optional).** Go to **Agents → All agents → ... → Manage pinned agents → Pin agent**. Pick the agent, choose **Specific users or groups the agent is deployed to**, and add the group. Select **Save**. Pins can take up to 6 hours to appear.
8. **Test it.** Sign in as someone who isn't in the group. They shouldn't be able to find or open the agent.
9. **Review it.** Add the group to your quarterly access review.

**For agents your own team builds** (Copilot Studio or Agents Toolkit), the maker picks an audience when they submit the agent. You set the final audience when you approve it under **Agents → All agents → Requests → Publish to store**. Use the same rules: start with a group, never the whole organization, until the pilot has worked.

## 6. Keeping agents tidy

Do these every month:

1. **Find agents with no owner.** Go to **Agents → All agents** and filter on **Missing an owner** (Microsoft docs also call it **Agents without owners**). Add a rule under **Agents → Settings → Agent management rules** to:
   - give Agent Builder agents to the old owner's manager
   - block ownerless agents nobody uses

   Rules can now do these jobs in bulk:

   | Rule action | What it does |
   | --- | --- |
   | Install Microsoft agents | Installs Microsoft's own agents for everyone, in one action |
   | Reassign ownerless agents to manager | Gives Agent Builder agents to the manager of the person who left |
   | Block ownerless agents without usage | Blocks ownerless agents nobody uses |
   | Apply a template | Puts a set of security policies on agents you already published. One-time action, not a schedule. It doesn't apply to agent blueprints or AI teammates |
   | Reject agent publish requests older than N days | Clears out old requests |
2. **Block risky agents.** Open the agent and select **Block**. This removes it from everyone who installed it. Blocking a SharePoint or Foundry agent only removes it from Copilot Chat.
3. **Review who can share and publish.** Include the Copilot Agent Sharing Access, Copilot Advanced Package Upload Access and Copilot Agent ID Developers groups in your access reviews.
4. **Check the logs.** Copilot Studio and agent admin actions are logged in Microsoft Purview audit.
5. **For Entra agent identities:** every blueprint and agent needs a sponsor, which is the person accountable for it. Turning off a blueprint stops every agent made from it.
6. **See where agents read SharePoint (new).** SharePoint admin center → **Agent access heatmap** shows which sites and OneDrive accounts agents use most, and odd spikes. From there you can turn on Restricted Site Access or Restricted Content Discovery. Preview now, GA late December. It needs Microsoft 365 E7 or Agent 365 (MC1577171).
7. **Agents from other clouds (optional).** If you sync agents from Amazon Bedrock, Google Vertex AI or Anthropic into Agent 365 (**Connected platforms**), a new **Collect agent observability data** setting shows their runs and tool calls on the agent's **Activity** tab. It's off for existing connections and on for new ones. The other provider may charge for logging. Preview early December, GA March 2027 (MC1480873).

## SharePoint agents are changing

From mid-November 2026, **Create an agent** in SharePoint and OneDrive opens Agent Builder, and the agent shows up in the Plugin store (MC1511052). `.agent` files stop working in SharePoint, Teams and the Copilot app in April 2027.

1. Find the teams that own `.agent` agents. Tell them about the April 2027 deadline.
2. For each agent, pick one:
   - **Simple questions about one site:** use Copilot in SharePoint instead.
   - **One task for one site:** turn the `.agent` file into a site skill.
   - **A chat agent used across Microsoft 365:** select **Upgrade to M365 Agent** in the SharePoint builder.
3. Upgraded agents must be added to Teams chats and channels again.

## What's on the Agent settings page now

*From Microsoft docs ([Agent settings in the Microsoft 365 admin center](https://learn.microsoft.com/microsoft-365/admin/manage/agent-settings)).* Go to M365 admin center → **Agents** → **Settings**.

| Setting | What it does | This guide |
| --- | --- | --- |
| **Agent management rules** | Bulk actions on agents | See Keeping agents tidy |
| **Agent and plugin access** | Which kinds of agents and plugins people can install: Microsoft, your organization, external publishers. Also called **Allowed agent types** | Do these first: overdue |
| **Security templates** (policy templates) | A set of security policies you put on new agents | Use one, then apply it to old agents with a rule |
| **Sharing** | Who can share Agent Builder agents with the whole organization | Do these first: no deadline |
| **User access** | Which users or groups can use agents and plugins at all | Set this before you limit one agent to a group |
| **Agent feedback sharing** | Whether agent owners see user ratings and comments. Default **No agents** | Do these first: no deadline (MC1520901) |
| **Activity classification** (Frontier) | Sorts agent sessions into use cases for the **Activity** tab and Agent Map. On by default. Not shown to users or makers | Do these first: no deadline (MC1557759) |
| **AI value** (Frontier) | Turns AI value numbers on or off for Cowork, and sets the inputs | Same as above |
| **Tags** | Labels for finding and sorting agents. Up to 50. Deleting a tag removes it from every agent | Tag agents by owner team and by data they read |

## Admin roles for agents

| Task | Role | Group |
| --- | --- | --- |
| Approve, publish, deploy, pin, block and set agent settings | AI Administrator | Copilot Agent Management Admin |
| View agents and settings only | AI Reader | Copilot AI Reader |
| Manage Entra agent identities and blueprints | Agent ID Administrator | Copilot Agent ID Admin |
| Manage the Entra Agent Registry: agent metadata, collections and who can see which agents | Agent Registry Administrator | Copilot Agent Registry Admin (new) |
| Create agent blueprints | Agent ID Developer | Copilot Agent ID Developers |
| Copilot Studio environments, data policies, **Copilot Studio authors** | Power Platform Administrator | Copilot Studio Environment Admin |
| Spending policies on agents and environments (from Nov 20, 2026, MC1530368) | AI Administrator. See step 14 in the Group Assignment Guide | Copilot Delegated Admin |
| Teams app setup and permission policies | Teams Administrator | Copilot Teams Admin |
| Restricted content discovery for SharePoint sites | SharePoint Administrator | Copilot SharePoint Admin |

All of these groups use PIM, so people turn the role on only when they need it. See `New-CopilotAdminPim.ps1` in the Access Governance Guide folder.

## Sources

- [Manage plugins, skills, and MCP servers (Agent 365)](https://learn.microsoft.com/microsoft-agent-365/admin/manage-plugins-skills-mcp-servers)
- [Agent access heatmap overview (preview)](https://learn.microsoft.com/sharepoint/agent-access-heatmap-overview)
- [Configure brand kit governance and organizational assets](https://learn.microsoft.com/microsoft-365/copilot/copilot-restrict-brand-kit-creation)
- [Agent settings in the Microsoft 365 admin center](https://learn.microsoft.com/microsoft-365/admin/manage/agent-settings)
- [Understand agent details: availability and installation](https://learn.microsoft.com/microsoft-365/admin/manage/agent-details)
- [Manage the agent registry and pinned agents](https://learn.microsoft.com/microsoft-365/admin/manage/agent-registry)
- [Manage agent requests](https://learn.microsoft.com/microsoft-365/admin/manage/agent-requests)
- [Governance and lifecycle actions for agents](https://learn.microsoft.com/microsoft-365/admin/manage/agent-actions)
- [Agents admin guide for Microsoft 365](https://learn.microsoft.com/microsoft-365/copilot/agent-essentials/m365-agents-admin-guide)
- [Manage plugins, skills and MCP servers](https://learn.microsoft.com/microsoft-365/admin/manage/manage-plugins-skills-mcp-servers)
- [Copilot Studio security FAQ (agent creation can't be turned off)](https://learn.microsoft.com/microsoft-copilot-studio/security-faq)
- [Users outside the Copilot Studio authors group can still use Copilot Studio](https://learn.microsoft.com/troubleshoot/power-platform/copilot-studio/licensing/authors-access)
- [Secure your Copilot Studio projects](https://learn.microsoft.com/microsoft-copilot-studio/guidance/sec-gov-phase3)
- [Manage access to agents in SharePoint](https://learn.microsoft.com/sharepoint/manage-access-agents-in-sharepoint)
- [Restrict who can create applications and agents in Entra](https://learn.microsoft.com/entra/identity/role-based-access-control/delegate-app-roles#restrict-who-can-create-applications-and-agents)
- [Best practices for Microsoft Entra Agent ID](https://learn.microsoft.com/entra/agent-id/best-practices-agent-id)
- [Copilot Managed Runtime: scope app creation](https://learn.microsoft.com/microsoft-365/admin/manage/apps/)
- [Set availability of agents (Available to)](https://learn.microsoft.com/microsoft-365/copilot/agent-essentials/agent-lifecycle/agent-availability)
- [Agent installation in Microsoft Copilot (Researcher and Analyst)](https://learn.microsoft.com/microsoft-365/copilot/copilot-agent-install)
- [Workforce Insights agent: admin controls](https://learn.microsoft.com/microsoft-365/copilot/workforce-insights-agent)
- [Install the Sales agent](https://learn.microsoft.com/microsoft-sales-copilot/install-sales-as-an-integrated-app)
- [Publish the Employee Self-Service agent](https://learn.microsoft.com/microsoft-365/copilot/employee-self-service/declarative-agent-publish)
- [Manage Copilot for legal](https://learn.microsoft.com/microsoft-365/admin/manage/manage-copilot-for-legal)
- [Agent management roles and permissions](https://learn.microsoft.com/microsoft-365/admin/manage/agent-roles-perms)
- [Microsoft Entra built-in roles (Agent Registry Administrator)](https://learn.microsoft.com/entra/identity/role-based-access-control/permissions-reference)
- [Agent Registry convergence with Microsoft Agent 365](https://learn.microsoft.com/entra/agent-id/agent-registry-convergence)
- Message Center: MC1472007 (advanced package uploads), MC1506733 (agent blueprints), MC1506728 (agents that make their own identities, Nov 4), MC1484008 (plugin registry), MC1511052 (SharePoint agents), MC1469329 (app building), MC1509799 (legal plugins)
- [Manage transcript API access for Teams meetings](https://learn.microsoft.com/microsoftteams/meeting-transcript-api-access)
- [Manage Copilot Studio costs in the Microsoft 365 admin center](https://learn.microsoft.com/microsoft-365/copilot/usage-based-billing-manage-copilot-studio-costs)
- [Access requests to usage-based billing experiences](https://learn.microsoft.com/copilot/implement/request-access-usage-based-billing-experiences)
- [Configure Autopilot (Frontier) for your organization](https://learn.microsoft.com/copilot/autopilot/admin-configure)
- [Build apps in Copilot Cowork: enable or disable app building](https://learn.microsoft.com/copilot/cowork/cowork-build-apps#enable-or-disable-app-building)
- [Copilot Managed Runtime overview for admins: app building options](https://learn.microsoft.com/microsoft-365/admin/manage/apps/#app-building-options)
- [Understand business use cases for agents (Frontier)](https://learn.microsoft.com/microsoft-agent-365/admin/business-use-case-for-agents)
- [Copilot Studio: model retirement dates and extension availability](https://learn.microsoft.com/microsoft-copilot-studio/authoring-select-agent-model#model-retirement-dates-and-extension-availability)
- [Copilot Studio model lifecycle guidance](https://learn.microsoft.com/microsoft-copilot-studio/guidance/plan-agent-model-lifecycle)
- Message Center, new Dec 7, 2026: MC1578590 (plugins in Word and Excel), MC1579699 (Power BI MCP server on by default in January), MC1575771 (Power Platform environment cleanup), MC1480873 (Agent 365 observability for other clouds, updated Dec 3), MC1577171 (SharePoint agent access heatmap), MC1575196 (Copilot Studio workflow co-owners), MC1579701 (brand kits in Cowork), MC1520901 (Insights Agent GA, updated Nov 30), MC1538999 (connectors in Work IQ APIs, now January)
- Message Center, new Nov 30, 2026: MC1566261 (GPT Chat Latest update on Dec 23, GPT-6 Luna), MC1558023 (Sales plugin for PowerPoint and Cowork), MC1568702 (in-app browsing policies in the Copilot desktop app)
- Message Center, new Nov 23, 2026: MC1557730 (Autopilot in Frontier), MC1558033 (Managed Runtime GA), MC1557759 (activity classification and AI value), MC796790 (unified installs GA), MC1557764 (Agent 365 Business Analytics access management), MC1559394 (Copilot Studio model retirements), MC1559633 (Agent Chat web part), MC1556104 (PowerPoint plugins), MC1560996 (Dataverse agent users with Entra agent identity)
- Message Center, new Nov 16, 2026: MC1546354 (usage-based experiences shown to everyone from end of January), MC1550533 (scheduled prompts move to Tasks), MC1550540 (Workspaces agent picker removed), MC1548034 (Copilot Studio connections in chat), MC1552389 (Workforce Intelligence plugin), MC1479277 (Researcher and Analyst no longer pinned), MC1478975 (connected agents, rollout ends late December)
- Message Center, new Nov 9, 2026: MC1542062 (Power Platform connectors in Cowork), MC1542066 (Workforce Insights custom data), MC1539004 (Work IQ MCP memory policy), MC1538999 (connectors in Work IQ APIs), MC1536062 (standalone Office agents replaced), MC1540339 (Planner plugin)
- Message Center, new Nov 2, 2026: MC1302906 (scheduled prompts in Agent Builder), MC1478975 (connected agents), MC1532073 (Evaluation Viewer role), MC1530609 (Engage plugin), MC1530368 (Copilot Studio spending in Cost management)
- Message Center, Oct 26, 2026: MC1454973 (Agent and plugin access decides connector access from Oct 30), MC1520901 (Agent feedback sharing), MC1515931 (Teams app enablement flow), MC1518233 (Copilot Studio support for Copilot Chat agents), MC1518036 (admin controls for Business Applications in Work IQ, preview by Nov 17)
