# Use the Entra and Graph PowerShell skill in GitHub Copilot

It's the same skill as the [Cowork setup](../Cowork/readme.md).

## Install

```powershell
cd "Entra and Graph PowerShell Skill\GitHub Copilot"
.\Install-GitHubCopilotSkill.ps1                                                # for you, in every workspace
.\Install-GitHubCopilotSkill.ps1 -Scope Workspace -WorkspacePath "C:\Entra Scripts"   # for one folder
```

Then open Copilot Chat in **Agent** mode and type `/entra-graph-powershell`, or just ask for a script.

## Sources

- [Use Agent Skills in VS Code](https://code.visualstudio.com/docs/agent-customization/agent-skills)
