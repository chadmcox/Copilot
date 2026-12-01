# Use the Entra ID SME skill in GitHub Copilot

Ask **GitHub Copilot in VS Code** (agent mode) or the **Copilot CLI** Entra ID questions and get answers checked against Microsoft Learn and the Microsoft Graph API reference. It's the same skill as the [Cowork setup](../Cowork/readme.md).

**Read-only.** The skill never changes your tenant, and VS Code asks you before it runs any tool.

> GitHub Copilot and VS Code change often, and parts are in preview. Test this in your own tenant first.

## Short version

1. Get the files and run `Install-GitHubCopilotSkill.ps1` from this folder (about 2 minutes).
2. Open Copilot Chat in **Agent** mode and type `/entra-id-sme`, or just ask an Entra ID question.

## Where it works

| Where | Works? | Notes |
| --- | --- | --- |
| **VS Code** with GitHub Copilot, agent mode | **Yes (recommended)** | Doc checks, plus scripts and queries for you to run |
| **GitHub Copilot CLI** | Yes | Reads the same `~/.copilot/skills` folder |
| Copilot on github.com (cloud agent) | Not covered | It can't sign in to your tenant |

The skill checks every claim against Microsoft Learn. If the session has no web search or fetch tool, it marks answers **Unverified** and lists the pages to check rather than answering from memory.

## Set up (each person)

### 1. Get the files

Clone or download this repo, or just the **Entra ID SME Skill** folder. If you download only `Install-GitHubCopilotSkill.ps1`, it downloads the rest from GitHub.

### 2. Install the skill

```powershell
cd "Entra ID SME Skill\GitHub Copilot"
.\Install-GitHubCopilotSkill.ps1                                               # for you, in every workspace
.\Install-GitHubCopilotSkill.ps1 -Scope Workspace -WorkspacePath "C:\Entra ID SME"   # for one folder
```

| Scope | Installs to | Use when |
| --- | --- | --- |
| **User** (default) | `~/.copilot/skills/entra-id-sme` | Just you. Works in any folder you open |
| **Workspace** | `<folder>/.github/skills/entra-id-sme` | A shared folder your team opens in VS Code |

Run it again to update the skill.

## Ask it

- *"Is there a Graph property to block device code flow?"*
- *"Review the CA policies in this folder for missing break-glass exclusions."*
- *"Write a read-only Graph PowerShell script that lists stale guests."*
- *"Which Defender for Identity posture assessments cover AD CS?"*

Scripts it writes go in the open workspace folder. Don't commit output that holds tenant data.

## What's in this folder

| File | What it is |
| --- | --- |
| [Install-GitHubCopilotSkill.ps1](Install-GitHubCopilotSkill.ps1) | Copies the skill from `Cowork/plugin/skills/` (or downloads it) into a folder GitHub Copilot reads |

## Sources

- [Use Agent Skills in VS Code](https://code.visualstudio.com/docs/agent-customization/agent-skills)
