# Copilot

Guides, scripts and Copilot Cowork and GitHub Copilot skills for running Microsoft 365 Copilot. Start with step 1 below. Each folder's readme has the full steps.

## Set up Copilot access

Do these in order.

| # | Folder | What it is | What you get |
| --- | --- | --- | --- |
| 1 | [Access Governance Guide](Access%20Governance%20Guide/readme.md) | Scripts and steps that create the Copilot groups, access packages and PIM admin groups, and say which admin center setting each group goes in | Copilot access managed through groups, so you add or remove people in one place |
| 2 | [Agents](Agents/readme.md) | The Agent Delegation Guide: who can build, share, publish and receive agents, using the groups from step 1 | Agent creation and sharing limited to the right people |

## Check that it's set up right

| Folder | What it is | What you get |
| --- | --- | --- |
| [MCP Admin Server Setup](MCP%20Admin%20Server%20Setup/readme.md) | One script that registers the Entra app the Microsoft MCP Server for IT Admins needs and grants the read-only Graph permissions for each solution below. Replaces the old Enterprise MCP setup | An app (client ID) for VS Code, the Copilot CLI, Claude or Cowork |
| [Billing Health Check](Billing%20Health%20Check/README.md) | Read-only check of Copilot spending policies, their groups and members. PowerShell, Cowork or GitHub Copilot | A scored HTML report with a fix for every finding |
| [Agent and Tools Health Check](Agent%20and%20Tools%20Health%20Check/README.md) | Read-only check of agents, tools, Entra agent identities and blueprints: groups, sponsors, least privilege, names, stale items. PowerShell, Cowork or GitHub Copilot | A scored HTML report with a fix for every finding, mapped to CIS and CISA guidance |
| [Entra ID Operations Report](Entra%20ID%20Operations%20Report/README.md) | Read-only check of your Entra tenant against Microsoft's Entra operations reference guide. Cowork or GitHub Copilot through the IT Admins MCP | A scored HTML report with a fix for every finding, tied to the guide section it comes from |
| [Entra ID Security Review](Entra%20ID%20Security%20Review/README.md) | Read-only security review of your Entra tenant against CISA SCuBA, the CIS Microsoft 365 benchmark, the Entra Attack and Defense Playbook, and Microsoft, NSA and Mandiant incident guidance. Cowork or GitHub Copilot through the IT Admins MCP | A scored HTML report with the CISA BOD 25-01 count, the attack each finding helps stop, and a fix tied to its CISA, CIS or Playbook source |

## Keep up with changes

| Folder | What it is | What you get |
| --- | --- | --- |
| [What's New in Copilot](What%27s%20New%20in%20Copilot/README.md) | What is coming in Copilot, from your message center and the Microsoft 365 Roadmap, with how to create the skill and agent in Microsoft 365 Copilot, Cowork and GitHub Copilot. Read-only | Admin actions first, then coming features, each listed once |
| [What's New in Entra](What%27s%20New%20in%20Entra/README.md) | What is coming in Microsoft Entra, from your message center and Microsoft's public release data. Read-only | Admin actions first, then coming features, each listed once |
| [What's New in Exchange Online](What%27s%20New%20in%20Exchange%20Online/README.md) | What is coming in Exchange Online, from your message center and the Microsoft 365 Roadmap. Read-only | Admin actions first, then coming features, each listed once |
| [What's New in SharePoint](What%27s%20New%20in%20SharePoint/README.md) | What is coming in SharePoint and OneDrive, from your message center and the Microsoft 365 Roadmap. Read-only | Admin actions first, then coming features, each listed once |
| [What's New in Defender](What%27s%20New%20in%20Defender/README.md) | What is coming in Microsoft Defender, from your message center and Microsoft's public release data. Read-only | Admin actions first, then coming features, each listed once |
| [What's New in Dynamics 365](What%27s%20New%20in%20Dynamics%20365/README.md) | What is coming in Microsoft Dynamics 365, from your message center and the Microsoft 365 Roadmap. Read-only | Admin actions first, then coming features, each listed once |

## Clean up what isn't used

| Folder | What it is | What you get |
| --- | --- | --- |
| [Agent and Tools Cleanup](Agent%20and%20Tools%20Cleanup/README.md) | Finds unused agents, plugins, skills and MCP servers, plus stale agent identities and blueprints. Can block or disable them. PowerShell, Cowork or GitHub Copilot | A list of what to remove, and an undo file for anything it changes |

## Copilot Cowork prompts

| Folder | What it is | What you get |
| --- | --- | --- |
| [Daily Summary](Daily%20Summary/readme.md) | Cowork prompts you schedule to run every day, a few minutes apart, each emailing you its result | Daily summary emails that arrive in a predictable order |
| [Second Brain Project](Second%20Brain%20Project/readme.md) | Scheduled Cowork prompts that read your meetings, Teams, email and public sources | A personal "second brain" of Markdown notes in OneDrive that Copilot can search |

## Connect Copilot to business apps

| Folder | What it is | What you get |
| --- | --- | --- |
| [Work IQ](Work%20IQ/readme.md) | What Work IQ is, how it brings Dynamics 365 and Dataverse data into Copilot without a Copilot connector, every admin setting, and how to set up the Work IQ MCP server in GitHub Copilot and Claude | A setup checklist by admin center and role, MCP steps for the Copilot CLI, VS Code, Claude Code and Claude Desktop, and troubleshooting |

## Make Copilot work your way

| Folder | What it is | What you get |
| --- | --- | --- |
| [Personalization](Personalization/readme.md) | How to set Copilot custom instructions, with examples for different roles (Copilot admin, identity admin, students, HOA board member) | Better answers without repeating your role and preferences in every prompt |
| [Entra ID SME Skill](Entra%20ID%20SME%20Skill/README.md) | A skill that answers Entra ID questions and checks every setting, property and date against Microsoft Learn and the Graph reference first. Cowork or GitHub Copilot | Entra ID answers with sources and a confidence line, plus read-only KQL and Graph PowerShell |
| [Copilot AI SME Skill](Copilot%20AI%20SME%20Skill/README.md) | A skill that answers Copilot, Cowork, Autopilot, Copilot Studio, agent governance and Copilot FinOps questions, checked against Microsoft Learn, the Copilot Roadmap and official blogs, and maps agents to CISA, NIST, CIS and OWASP guidance. Cowork or GitHub Copilot | Copilot answers with sources, status and a confidence line, plus credit estimates, threat models and framework mappings |

## About this repo

Each of the five check and cleanup folders has a **Cowork** folder (Microsoft 365 Copilot Cowork) and a **GitHub Copilot** folder (GitHub Copilot in VS Code and the Copilot CLI). Both use the same skill files, so the rules and reports match.

Scripts use `Connect-MgGraph` and `Invoke-MgGraphRequest` against Microsoft Graph beta, not the other Microsoft Graph PowerShell modules (they change too often). Exchange Online PowerShell is used where Graph can't reach. The coding rules for people and AI coding agents are in [AGENTS.md](AGENTS.md). Reports the scripts write can name people and groups, so keep them out of source control.
