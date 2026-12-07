# Access Governance Guide: change history

[Back to the guide](readme.md)

## What changed on Dec 1, 2026

| Change | What it means for you |
| --- | --- |
| New section **Model access and billing: keep them in step** under Model access groups | A model group only controls which models people see. For Cowork, people also need a spending policy that includes Cowork. Nothing in the admin center links the two, so check that the lists match |
| Two ways to keep model groups and spending policies in step: bundle the model groups in the Cowork access packages, or point the Anthropic and OpenAI settings at the groups your spending policies already use | Option B was set up in a test tenant on Dec 1, 2026. No script changed |
| Checked on Dec 1, 2026: the provider panels, the **Access requests to usage-based billing experiences** setting, spending policies and model templates | The old setting **AI experiences enabled by usage-based billing** was still on. No spending policy lists **Models with usage-based billing in Chat and Office** yet. The test tenant has one model template and no policy uses it |

## What changed on Oct 23, 2026

I checked each step against the admin centers. These are the differences from the earlier version:

| Old guide said | What the admin center shows |
| --- | --- |
| **Users can create agent blueprints** | **Users can register agent identity blueprints** |
| **Auto-apply new services** | **Allow new Agents and services as they become available**. On by default in a new policy, with every service checked |
| SpaceXAI is on the subprocessors page | SpaceXAI is on **AI providers operating as independent processors**. Still use Copilot SpaceXAI Models Access for it |
| **AI providers for other large language models** | **AI providers operating as independent processors** |
| **Copilot → Settings → View all → Cowork settings** → **Allow Cowork to use the Microsoft Edge browser** | **Browser use in Microsoft Copilot** → **Allow local browser use** |
| **Access to usage-based billing experiences** with a group picker | Couldn't find it. The closest is **AI experiences enabled by usage-based billing**, with one checkbox and no group picker |
| **Copilot → Cost Management → Configuration → Model profiles** | Not shown on the **Configuration** tab |
| **Copilot → Cost Management → Credit requests** | **Copilot → Cost management → Overview → View requests** |
| **Agents → Tools → \[plugin\] → Installed for** | Plugin has **Users** (**Available to**) and an **Install** button |
| Frontier: no user count | Panel shows an estimate of how many of 10,000 assignments you've used |

## Other Message Center changes

Every Copilot post that changes this guide. The newest ones are at the top. Rows above the line were checked on Oct 26, 2026; the rest come from earlier versions of this guide.

**New on Dec 7, 2026:**

| Change | Post | What it means for you |
| --- | --- | --- |
| The plugin registry reaches Copilot in Word and Excel, early December. People can use plugins there too | MC1578590 | Check **Available to** on each plugin. A plugin limited to the Cowork spend groups won't show in Word or Excel for others. See Cowork plugins |
| Cowork can make documents and decks with a brand kit. No Cowork admin switch | MC1579701 | Optional: limit who makes and publishes brand kits with two Cloud Policy settings and two mail-enabled groups. See Brand kits |
| The Copilot desktop app's built-in browser gets a **New tab** button, mid-December to early January | MC1574669 | Only where the built-in browser is on. See Do these first, step 21 |
| You can't turn off the Copilot welcome emails when you assign licenses in the admin center, early January | MC1575964 | Tell your help desk. Up to two emails per person. No group change |
| Power BI MCP server endpoint turns on by default if you never set it, early to mid-January | MC1579699 | Decide by Jan 15. See the Agent Delegation Guide |
| Power Platform starts cleaning up inactive environments: sandboxes from Feb 1, 2027. Review by Jan 31 | MC1575771 | Exclude environments that hold agents you need. See the Agent Delegation Guide |
| Agent 365 can collect activity from Amazon Bedrock, Google Vertex AI and Anthropic agents. Preview early December, GA March 2027 | MC1480873 (updated Dec 3) | Optional. Off for existing connections. See the Agent Delegation Guide |
| Copilot connectors in Work IQ APIs moved to early to end of January 2027 | MC1538999 (updated Dec 3) | No action. Existing connector controls still apply |
| Insights Agent usage analytics and feedback are GA. The Insights Agent V2 (Frontier) preview is retired | MC1520901 (updated Nov 30) | Agent feedback sharing still decides if owners see feedback. See the Agent Delegation Guide |
| SharePoint agent access heatmap in the SharePoint admin center, preview now, GA late December. Needs Microsoft 365 E7 or Agent 365 | MC1577171 | Copilot SharePoint Admin members can use it. No group change |
| Copilot Studio makers can share workflows with co-owners, GA by Dec 18 | MC1575196 | No admin switch. See the Agent Delegation Guide |
| Microsoft docs: Copilot Studio policies now pick **Specific resource** (one agent) or **Resource collection** (environments) | Microsoft docs | See Do these first, step 14 |
| Step 10 (App Builder retirement) is done | MC1505609 | Removed from the list |

**New on Nov 30, 2026:**

| Change | Post | What it means for you |
| --- | --- | --- |
| Device policies for the Copilot desktop app's built-in browser are out now: sites, downloads, cookies, sign-in, network. Microsoft docs say links open in the default browser for work accounts unless you turn on `BrowsingEnabled` | MC1568702 | See Do these first, step 21. Set `BrowsingEnabled` yourself, on or off, so the January change can't surprise you |
| Copilot Studio agents on **GPT Chat Latest (October)** move to the November version on Dec 23. **GPT-6 Luna** is new and gives up to 60 days' notice before a model change | MC1566261 | See the Agent Delegation Guide. Find the agents and tell their owners |
| Sales skills in PowerPoint become a **Sales** plugin for PowerPoint and Cowork, late November | MC1558023 | Set **Available to** on the Sales plugin to your sellers. See Cowork plugins |
| **Pin Microsoft Copilot to the Windows taskbar** can now send a one-time "Copilot was pinned" notice to the groups you pin it for. Off unless you pick it. Late November to late December | MC1567263 | Optional. If you pin by group, use **Copilot Access**. Needs Intune |
| GitHub Copilot metrics turn on by default in the Viva Insights consumption dashboard, mid-December to mid-January. The opt-in setting goes away | MC1523085 (updated Nov 24) | Check who can see consumption insights. No group change |
| Making a video from a prompt in Clipchamp moved to Clipchamp Home. A better version comes by end of February 2027 | MC1566260 | Update training. The Clipchamp spending policy service doesn't change |
| New thumbs-down feedback form with categories, mid-November to early December | MC1530595 (updated Nov 23) | Uses your existing **Allow users to submit feedback to Microsoft** policy. No group change |
| Microsoft docs now list **Opal** and **Models with usage-based billing in Copilot Chat and Office** as spending policy services. Autopilot docs add an admin export for privacy requests and say Autopilot stops without a message when credits run out | Microsoft docs | See Do these first, steps 15 and 19 |

**New on Nov 23, 2026:**

| Change | Post | What it means for you |
| --- | --- | --- |
| Autopilot rolls out to Frontier from Nov 17. Off by default. Needs a Copilot license, Frontier, a spending policy with **Autopilot**, and activation in **Agents → All agents → Autopilot (Frontier)** | MC1557730 | See Do these first, step 19. Copilot + Autopilot Access now has a real setting |
| People who hit a model limit in Chat and Office can keep going with Copilot Credits. New service **Models with usage-based billing in Chat and Office**. Frontier early December, everyone mid-December | MC1557754 | See Do these first, step 20. New group: Copilot Usage-Based Models Access |
| Copilot Managed Runtime is GA, mid-November to mid-December. Cowork app building no longer needs Frontier. Microsoft says to make an all-users Managed Runtime policy before GA | MC1558033 | See Do these first, step 18. Limit **Build apps in Copilot** to Copilot App Builder Access |
| Copilot Code: local Sandbox is on and locked from late November unless you set a policy. GitHub Copilot CLI sign-in with a work account (off by default). Mac and mobile | MC1519871 (updated Nov 17) | See Do these first, step 7 |
| Release preferences become one panel for Standard, Deferred and Frontier by end of November | MC1556082 | See Do these first, step 11. Nothing to redo |
| In-app browsing in the Copilot desktop app turns on by default in January 2027 | MC1560922 | See Do these first, step 21. Use the `BrowsingEnabled` device policy to keep it off |
| Microsoft renamed model profiles to **model templates** | Microsoft docs | See Model templates (Cowork) |
| Plugins come to Copilot in PowerPoint, late November | MC1556104 | Check **Available to** on each plugin. See Cowork plugins |
| GPT-6.2 Sol and GPT-6.2 Astra roll out. Astra needs the OpenAI subprocessor setting | MC1560916 | Copilot OpenAI Models Access decides who gets Astra. No group change |
| Copilot video creation in Clipchamp Video Hub (Frontier). Needs Anthropic models and a spending policy with **Clipchamp: Copilot video creation** | MC1560920, MC1518034 (updated Nov 20) | Optional. If you want it, add the service to a small policy. The Clipchamp admin control is off by default |
| Use case classification for agent sessions and Cowork (Frontier), on by default | MC1557759 | See the Agent Delegation Guide: **Agents → Settings → Activity classification** and **AI value** |
| Teams AI meeting policies: new **Who can manage AI** option replaces **Allow Copilot and Facilitator**. Dates unchanged (Targeted Release early December, everyone January) | MC1532253 (updated Nov 19) | See Do these first, step 13 |
| Copilot Workspaces reach Standard release in December, Deferred by January | MC1535647 (updated Nov 20), MC1559638 | Update training. No group change |

**New on Nov 16, 2026:**

| Change | Post | What it means for you |
| --- | --- | --- |
| New setting **Access requests to usage-based billing experiences** is ready mid-November. A custom "Learn more" link comes mid-December. From the end of January 2027, Cowork, Code and Autopilot show for every Copilot user and the old discovery setting retires | MC1546354 | See Do these first, step 6. Set it to **Copilot Access** now |
| Microsoft now suggests one all-users Managed Runtime policy with a small limit (100 credits), so shared apps open for everyone | Microsoft docs (Managed Runtime licensing) | See Do these first, step 18. Optional. Copilot Managed Runtime Access stays for heavy users |
| Scheduled prompts in Copilot move to **Tasks → Scheduled**. The old Power Platform scheduled prompts retire Dec 31, 2026 | MC1550533 | Tell users to check their schedules. See the Agent Delegation Guide |
| Workforce Intelligence plugin for Cowork (Frontier, from Nov 16) | MC1552389 | Make it available to leaders and managers only. See Cowork plugins |
| New Copilot Pages and Notebooks are saved in OneDrive, late November. The Pages and Notebooks Cloud Policy will retire later | MC1449182 (updated Nov 13) | OneDrive DLP and retention now apply. Keep Copilot Cloud Policy Exceptions for now |
| Researcher and Analyst are no longer pinned by default. Admins can pin them | MC1479277 (updated Nov 9) | See the Agent Delegation Guide |
| Workspaces (was Notebooks) drop the Researcher, Analyst and Designer picker, Frontier from December | MC1550540 | Update training. No group change |
| Agent 365 connected agents: rollout now ends late December | MC1478975 (updated Nov 9) | No change. Keep checking the **Connected agents** tab |
| Copilot desktop app's built-in browser can read open tabs, mid to late November | MC1552386 | Only when the built-in browser is on. No group change |
| Copilot Studio: people set up third-party connections inside the chat, by Dec 31 | MC1548034 | Your connector rules still apply. Custom web UIs need a code change |
| Power BI standalone Copilot (preview) retires Dec 8 | MC1546429 | Tell Power BI users. No group change |

**New on Nov 9, 2026:**

| Change | Post | What it means for you |
| --- | --- | --- |
| Opal needs usage-based billing and a spending policy, from Nov 9 | MC1540330 | See Do these first, step 15 |
| Intelligent call delegation moves to public preview and uses Copilot Credits, as early as Nov 17 | MC1537490 | See Do these first, step 16. New group: Copilot Intelligent Call Delegation Access |
| Power Platform connectors work in Cowork. Power Platform DLP doesn't apply to Cowork. Rollout done by mid-November | MC1542062 | See Do these first, step 17 and the Agent Delegation Guide |
| Standalone Word, Excel and PowerPoint agents go away, mid-November to late December. People ask Chat instead | MC1536062 | Tell users and the help desk. Copilot Anthropic Models Access is no longer tied to those agents |
| Workforce Insights custom data moves to the Microsoft 365 profile endpoint by Nov 18 | MC1542066 | Only if you send custom data. See the Agent Delegation Guide |
| Work IQ MCP can read a person's memory profile, early December. A new policy is on by default | MC1539004 | See the Agent Delegation Guide |
| Copilot connectors can be used through Work IQ APIs, late November to late December | MC1538999 | Existing connector controls still apply. No action |
| Planner plugin for Cowork, GA in November. Assign it like any other plugin | MC1540339 | See Cowork plugins |
| Accounting capabilities in Excel and Cowork. GA Nov 13, Frontier not required after that | MC1536053 | No group change. Tell finance teams |
| Notebooks are renamed Workspaces. Projects added to Home | MC1535647 | Check who is in a Cowork spending policy. Update training |
| Older models in prompts (including Anthropic and Grok) move to newer GPT models on Dec 2. Applies to Copilot Studio, Power Automate and Power Apps prompts | MC1536101 | Tell makers to test prompts before Dec 2. Your model groups don't change |
| Teams AI meeting policies moved later: Targeted Release in December, everyone in January 2027 | MC1532253 (updated Nov 3) | See Do these first, step 13 |
| Usage-based models in Chat and Office apps: everyone moved to early to mid-December | MC1519122 (updated Nov 4) | People still need a Copilot license, usage-based billing and credits |
| Copilot Studio replacement models changed for the Nov 12 retirement | MC1506318 (updated Nov 3) | Tell agent owners to test before Nov 12 |

**New on Nov 2, 2026:**

| Change | Post | What it means for you |
| --- | --- | --- |
| Frontier now gives public previews in Teams, new Outlook, OneDrive and SharePoint. A Copilot license isn't needed to enroll. Targeted release retires in January 2027 | MC1529472, MC1490899 | See Do these first, step 11 |
| **MeetingAI** and **TranscriptionWithMeetingAI** replace the Copilot meeting policy, Targeted Release in December, everyone in January 2027 | MC1532253 | See Do these first, step 13. Keep using Copilot Teams Policy Exceptions |
| Copilot Studio spending can move to Cost management, by agent or environment. GA by Nov 20 | MC1530368 | See Do these first, step 14 |
| Grok 4.6 comes to Chat as a usage-based model in early November, for Frontier tenants with the SpaceXAI subprocessor setting on | MC1474124 (updated Oct 28) | Copilot SpaceXAI Models Access decides who gets it. People also need credits |
| Copilot Code post updated. Cloud sessions are on, local sessions are off, and policies with the new-services setting already include Code | MC1519871 (updated Oct 28) | Matches this guide. See Do these first, step 7 |
| Engage plugin for Cowork and Autopilot, GA Nov 16, off by default | MC1530609 | See Cowork plugins |
| AI Builder credits are retiring. New or renewed licenses have none from Nov 1. Usage then falls back to Copilot Credits, and runs stop if neither is left | MC1526652 | Check your contracts in the Power Platform admin center. Buy Copilot Credits before yours run out |
| The taskbar pin setting adds a paid Copilot license option, early to mid-December | MC1530612 | It makes its own license group, so the admin needs rights to create groups. Or use **Pin for selected groups** with Copilot Access |
| Office in the Copilot app, mid-November | MC1530611 | No admin action. Tell users |
| DSPM classic and DSPM for AI classic retire in March 2027 | MC1481315 (updated Oct 30) | Move to Purview → **Solutions** → **DSPM**. Affects Copilot Compliance Admin |
| Authoritative sources for Copilot Search, up to 100 SharePoint sites | MC1526676 | Only Global Administrator and Global Reader see it. Nothing to change in your groups |
| Teams meeting memory files move to January 2027. On by default, kept 5 years | MC1429018 (updated Oct 30) | Review **Meeting Memory** in Teams meeting policies when it appears |
| People can see which memories shaped a Copilot answer | MC1530959 | No new setting. You can still turn memory off by group with Enhanced Personalization |
| Scheduled prompts in Agent Builder, connected agents, and the Evaluation Viewer role | MC1302906, MC1478975, MC1532073 | See the Agent Delegation Guide |

**Earlier:**

| Change | Post | What it means for you |
| --- | --- | --- |
| Graph APIs for Copilot cost management (beta) | MC1521616 | New. See Set spending policies with Graph, and run `New-CopilotSpendingPolicies.ps1` |
| Copilot Code is rolling out in Frontier. Code is now a usage-based service | MC1519871 | See Copilot Code: turn it on, and Do these first, step 7 |
| From Oct 30 the Copilot Connectors page follows **Agent and plugin access** (Allowed agent types). The old CLI switch is gone | MC1454973 (updated Oct 23) | See Do these first, step 1 |
| The Cowork settings panel is now called **Browser use in Microsoft Copilot** | MC1515930 | Only a name change. See Copilot + Cowork Browser Access |
| Critique and Council retire from Researcher by mid-November | MC1515927 | Tell Frontier users. Nothing to change in your groups. Action by Nov 14, 2026 |
| Admin controls for Business Applications in Work IQ, preview by Nov 17 | MC1518036 | Review which Power Platform environments Work IQ can read. Affects Copilot Work IQ API Access |
| Usage-based models in Chat and Word, Excel and PowerPoint, Frontier early to mid-November, everyone early to mid-December (updated Nov 4). GPT-6 Astra and Claude Fable 5.1 become usage-based models | MC1519122 | People need a Copilot license, usage-based billing on and credits. Your model groups still decide which providers they get |
| Insights Agent V2 in Frontier adds **Agents** → **Settings** → **Agent feedback sharing** (default **No agents**) | MC1520901 | Decide whether agent owners see user feedback. See the Agent Delegation Guide |
| Clipchamp "Create a video" gets a Cloud Policy control, late November to early December | MC1518034 | A new policy to scope with Copilot Cloud Policy Exceptions |
| Teams admin center gets a simpler app enablement flow (**Teams apps** → **Manage apps** → **Manage access**) | MC1515931 | Your settings don't change. Update your runbook |
| Teams Phone Agent GA guidance: one security group and one spending policy per budget | MC1482800 (updated Oct 23) | Matches this design. Keep resource accounts in Copilot Teams Phone Agent Accounts |
| Copilot Studio adds topics, connected agents, evaluations and monitoring for Copilot Chat agents (GA Oct 26) | MC1518233 | For makers. Nothing to change in your groups |
| Outlook Copilot Prioritize retires from Oct 26 | MC1519861 | Tell users. Nothing to change in your groups |
| Agents that create their own Entra agent identities need an admin grant from Nov 4 | MC1506728 | See Do these first, step 9 |
| App Builder agent and vibe.powerapps.com retire on Nov 30. New apps there are already blocked | MC1505609 | Makers build apps in Cowork or Copilot Studio. Copilot App Builder Access still limits Copilot Studio |
| Copilot Studio app building can be limited to groups in the M365 admin center | MC1469329 | See Copilot App Builder Access |
| The Copilot Studio app in Teams goes away: no editing from January 2027, removed in February 2027 | MC1511056 | Tell makers to use copilotstudio.microsoft.com. Nothing to change in your groups |
| Researcher and Analyst are no longer pinned by default in the Copilot app | MC1479277 | If you want them pinned, pin them yourself. See the Agent Delegation Guide |
| Usage numbers for Microsoft-built agents no longer need an Agent 365 license (late November) | MC1506727 | Copilot AI Reader members can see agent activity in **Agents** → **All agents** |
| Sensitivity labels can be put on Entra security groups (mid-November) | MC1508238 | Don't label the Copilot groups yet. A label can't be changed or removed once it's on a security group |
| Older GPT models in Copilot Studio move to GPT Chat Latest on Nov 12 | MC1506318 | Tell agent owners to test their agents. Your model groups don't change |
| Spending policies can use a model profile (Cowork only) | MC1479276 | See Model profiles |
| Credit requests can go to your own approval process | MC1470425 | See Credit requests |
| Credits follow a person when they move between policies | MC1470425 | Test the 30-day temporary tier with one person first |
| Autopilot (formerly Scout) uses a spending policy; admin settings not out yet | MC1479277, MC1332811 | Keep the Autopilot group |
| Cowork browser use can be limited to groups | MC1474461 | See Copilot + Cowork Browser Access |
| SpaceXAI setting can be limited to groups | MC1474124 | See Copilot SpaceXAI Models Access |
| GPT-6.1 Sol and Claude Sonnet 5.5 follow the OpenAI and Anthropic settings | MC1483844 | Your model groups still decide who gets them |
| A **Plugins** button replaces the Agents, Agents & Skills and Customize buttons | MC1484008 | Admins still deploy plugins from **Agents** → **Tools**. Update user training |
| The **Microsoft Copilot with Graph-grounded chat** service plan now controls full vs basic Copilot | MC1405498 | Don't turn that plan off in the Copilot Access license |
| Legal plugins in Word and Cowork; the Legal Agent is retiring | MC1509799 | You can only turn these on or off for everyone |
| Advanced package uploads can be limited to groups | MC1472007 | See Do these first, step 2 |
