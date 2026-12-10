<#PSScriptInfo
.VERSION 2026.12
.GUID ad235369-a0ab-4bd4-a7c8-925d6d6efed1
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
Installs the Entra ID Checkup skill for GitHub Copilot in VS Code and the Copilot CLI.
url: Use Agent Skills in VS Code - https://code.visualstudio.com/docs/agent-customization/agent-skills
#>

<#
.SYNOPSIS
    Installs the Entra ID Checkup skill for GitHub Copilot in VS Code and the Copilot CLI.

.DESCRIPTION
    Copies the skill (the same one Copilot Cowork uses) into a folder GitHub Copilot reads. The skill
    reads Entra through the Microsoft MCP Server for IT Admins, so there's no script to install.

      - User (default): ~/.copilot/skills. Works in every VS Code workspace and in the Copilot CLI.
      - Workspace: <folder>/.github/skills, plus <folder>/.vscode/mcp.json with the Microsoft MCP
        Server for IT Admins (unless -NoMcpConfig). Everyone who opens that folder gets both.

    Running it again updates the skill. If the files aren't next to this script (for example, you
    downloaded only this script), it downloads them from the GitHub repo. That's the only network
    call it makes. It doesn't sign in to anything or change your tenant.

.EXAMPLE
    .\Install-GitHubCopilotSkill.ps1
    .\Install-GitHubCopilotSkill.ps1 -Scope Workspace -WorkspacePath "C:\Entra Checkup"
#>
[CmdletBinding()]
param(
    [ValidateSet("User", "Workspace")][string]$Scope = "User",
    [string]$WorkspacePath = (Get-Location).Path,
    [switch]$NoMcpConfig,
    [string]$McpClientId = "<REGISTERED_APP_CLIENT_ID>",
    [string]$GitHubBaseUrl = "https://raw.githubusercontent.com/chadmcox/Copilot/main/Entra%20ID%20Checkup"
)

# Stop at the first error, so a failed download never leaves a half-installed skill.
$ErrorActionPreference = "Stop"

$skillNames = @("entra-id-checkup")
$mcpUrl = "https://mcp.svc.cloud.microsoft/admin"

# Every file to install: where it is in this solution folder, and where it goes under the skills folder.
$files = @(
    @{ Source = "Cowork/plugin/skills/entra-id-checkup/SKILL.md"; Target = "entra-id-checkup/SKILL.md" },
    @{ Source = "Cowork/plugin/skills/entra-id-checkup/references/security-rules.md"; Target = "entra-id-checkup/references/security-rules.md" },
    @{ Source = "Cowork/plugin/skills/entra-id-checkup/references/operations-rules.md"; Target = "entra-id-checkup/references/operations-rules.md" },
    @{ Source = "Cowork/plugin/skills/entra-id-checkup/references/guidance.md"; Target = "entra-id-checkup/references/guidance.md" },
    @{ Source = "Cowork/plugin/skills/entra-id-checkup/references/finding-text.csv"; Target = "entra-id-checkup/references/finding-text.csv" },
    @{ Source = "Cowork/plugin/skills/entra-id-checkup/assets/report-template.html"; Target = "entra-id-checkup/assets/report-template.html" }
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

# Adds the IT Admins MCP server to the workspace's .vscode/mcp.json, or says how to add it.
function Set-WorkspaceMcpConfig {
    $path = Join-Path $WorkspacePath ".vscode/mcp.json"
    $config = @"
{
  "servers": {
    "mcp-admin": {
      "type": "http",
      "url": "https://mcp.svc.cloud.microsoft/admin",
      "oauth": { "clientId": "$McpClientId" }
    }
  }
}
"@
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Path (Split-Path $path) -Force | Out-Null
        # UTF-8 without a byte order mark; Windows PowerShell 5.1 adds one with Set-Content.
        [System.IO.File]::WriteAllText($path, $config, [System.Text.UTF8Encoding]::new($false))
        Write-Host "Wrote $path with the Microsoft MCP Server for IT Admins."
        if ($McpClientId -like "<*") { Write-Warning "Put your apps Application (client) ID in $path (oauth > clientId), or rerun with -McpClientId. Set the app up with MCP Admin Server Setup/New-McpAdminApp.ps1." }
    }
    elseif ((Get-Content $path -Raw) -match [regex]::Escape($mcpUrl)) {
        Write-Host "$path already has the Microsoft MCP Server for IT Admins."
    }
    else {
        Write-Warning "$path already exists, so it wasn't changed. Add this server to its ""servers"" section:"
        Write-Host '    "mcp-admin": { "type": "http", "url": "https://mcp.svc.cloud.microsoft/admin", "oauth": { "clientId": "<REGISTERED_APP_CLIENT_ID>" } }'
    }
}

$skillsFolder = Get-SkillsFolder

# Start clean, so files removed from the skill don't linger after an update.
$skillNames | ForEach-Object { Join-Path $skillsFolder $_ } | Where-Object { Test-Path $_ } |
    ForEach-Object { Remove-Item $_ -Recurse -Force }

$files | Install-SkillFile $skillsFolder

if ($Scope -eq "Workspace" -and -not $NoMcpConfig) { Set-WorkspaceMcpConfig }

Write-Host ""
Write-Host "Installed the skill in $skillsFolder."
if ($Scope -eq "User") {
    Write-Host "The skill needs the IT Admins MCP in VS Code. Add it once: run MCP: Open User Configuration and add 'mcp-admin' with url $mcpUrl and oauth clientId set to your app's Application (client) ID (see the readme)"
}
Write-Host "In VS Code, open Copilot Chat in Agent mode and type /$($skillNames[0]), or ask: Run the Entra ID checkup."
