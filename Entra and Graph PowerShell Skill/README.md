# Entra and Graph PowerShell Skill

A skill that writes and reviews PowerShell for Microsoft Entra ID and Microsoft Graph the way this repo's scripts are written.

Works in **Copilot Cowork** and **GitHub Copilot** (VS Code and the Copilot CLI). Both use the same skill file.

**Read-only unless you ask for a change script.** Change scripts support `-WhatIf`.

> The skill and its install scripts haven't been tested in Cowork, GitHub Copilot or a tenant yet. Test in your own tenant first.

## Short version

1. Pick where to run it: [Copilot Cowork](Cowork/readme.md) or [GitHub Copilot](GitHub%20Copilot/readme.md).
2. Install the skill. No connector, no MCP server, no tenant sign-in.
3. Ask for a script, for example: *"List guest users who haven't signed in for 90 days."*

## What it does

| Area | Rule |
| --- | --- |
| Graph calls | `Connect-MgGraph` and `Invoke-MgGraphRequest` only, beta endpoint, every page |
| Access | Least-privileged scopes and Entra roles |
| Clouds | Global, USGov, USGovDoD |
| Queries | `$select`, `$filter`, advanced queries, batching, throttling |
| Style | No `+=`, no custom objects, one function per step, script header |

[Read the skill](Cowork/plugin/skills/entra-graph-powershell/SKILL.md).
