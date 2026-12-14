<#PSScriptInfo
.VERSION 2026.12
.GUID 43cc0513-1598-44b1-9336-ce112934f64c
.AUTHOR Chad Cox
    https://blogs.technet.microsoft.com/chadcox/
    https://github.com/chadmcox
.COMPANYNAME
.COPYRIGHT This Sample Code is provided for the purpose of illustration only and is not
intended to be used in a production environment.  THIS SAMPLE CODE AND ANY
RELATED INFORMATION ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND, EITHER
EXPRESSED OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE IMPLIED WARRANTIES OF
MERCHANTABILITY AND/OR FITNESS FOR A PARTICULAR PURPOSE.  We grant You a
nonexclusive, royalty-free right to use and modify the Sample Code and to
reproduce and distribute the object code form of the Sample Code, provided
that You agree: (i) to not use Our name, logo, or trademarks to market Your
software product in which the Sample Code is embedded; (ii) to include a valid
copyright notice on Your software product in which the Sample Code is embedded;
and (iii) to indemnify, hold harmless, and defend Us and Our suppliers from and
against any claims or lawsuits, including attorneys` fees, that arise or result
from the use or distribution of the Sample Code..
.description
Installs the Entra and Graph PowerShell skill for GitHub Copilot in VS Code and the Copilot CLI.
url: Use Agent Skills in VS Code - https://code.visualstudio.com/docs/agent-customization/agent-skills
#>

<#
.SYNOPSIS
    Installs the Entra and Graph PowerShell skill for GitHub Copilot in VS Code and the Copilot CLI.

.DESCRIPTION
    Copies the skill (the same one Copilot Cowork uses) into a folder GitHub Copilot reads. There's
    no script to install and no MCP server to set up.

      - User (default): ~/.copilot/skills. Works in every VS Code workspace and in the Copilot CLI.
      - Workspace: <folder>/.github/skills. Everyone who opens that folder gets the skill.

    Running it again updates the skill. If the files aren't next to this script (for example, you
    downloaded only this script), it downloads them from the GitHub repo. That's the only network
    call it makes. It doesn't sign in to anything or change your tenant.

.EXAMPLE
    .\Install-GitHubCopilotSkill.ps1
    .\Install-GitHubCopilotSkill.ps1 -Scope Workspace -WorkspacePath "C:\Entra Scripts"
#>
[CmdletBinding()]
param(
    [ValidateSet("User", "Workspace")][string]$Scope = "User",
    [string]$WorkspacePath = (Get-Location).Path,
    [string]$GitHubBaseUrl = "https://raw.githubusercontent.com/chadmcox/Copilot/main/Entra%20and%20Graph%20PowerShell%20Skill"
)

# Stop at the first error, so a failed download never leaves a half-installed skill.
$ErrorActionPreference = "Stop"

$skillNames = @("entra-graph-powershell")

# Every file to install: where it is in this solution folder, and where it goes under the skills folder.
$files = @(
    @{ Source = "Cowork/plugin/skills/entra-graph-powershell/SKILL.md"; Target = "entra-graph-powershell/SKILL.md" }
)

function Get-SkillsFolder {
    if ($Scope -eq "User") { Join-Path $HOME ".copilot/skills" }
    else { Join-Path $WorkspacePath ".github/skills" }
}

# Copies one file from this solution folder, or downloads it from GitHub when it isn't here.
function Install-SkillFile([string]$SkillsFolder) {
    process {
        $local = Join-Path (Split-Path $PSScriptRoot) $_.Source
        $target = Join-Path $SkillsFolder $_.Target
        New-Item -ItemType Directory -Path (Split-Path $target) -Force | Out-Null
        if (Test-Path $local) {
            Copy-Item $local $target -Force
        }
        else {
            $url = "$GitHubBaseUrl/$($_.Source.Replace(' ', '%20'))"
            try { Invoke-WebRequest -Uri $url -OutFile $target -UseBasicParsing }
            catch { throw "Couldn't download $url. Check your internet connection, or download the whole solution folder from GitHub and run the script from there. $($_.Exception.Message)" }
        }
        Write-Host "Installed $($_.Target)"
    }
}

$skillsFolder = Get-SkillsFolder

# Start clean, so files removed from the skill don't linger after an update.
$skillNames | ForEach-Object { Join-Path $skillsFolder $_ } | Where-Object { Test-Path $_ } |
    ForEach-Object { Remove-Item $_ -Recurse -Force }

$files | Install-SkillFile $skillsFolder

Write-Host ""
Write-Host "Installed the skill in $skillsFolder."
Write-Host "In VS Code, open Copilot Chat in Agent mode and type /$($skillNames[0]), or ask for a script, such as: List guest users who have not signed in for 90 days."
