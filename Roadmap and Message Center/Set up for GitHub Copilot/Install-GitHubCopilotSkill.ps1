<#PSScriptInfo
.VERSION 2026.12
.GUID 23d51a3c-3598-4c48-a4f3-99b2eb49a99d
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
Installs the What's New skill and custom agent for GitHub Copilot in VS Code and the Copilot CLI.
url: Use Agent Skills in VS Code - https://code.visualstudio.com/docs/agent-customization/agent-skills
#>

<#
.SYNOPSIS
    Installs the What's New skill and custom agent for GitHub Copilot in VS Code and the
    Copilot CLI.

.DESCRIPTION
    Copies the skill (the same one Copilot Cowork uses) and the custom agent into folders GitHub
    Copilot reads. Both read live through three MCP servers, so there's no data script to install.

      - User (default): ~/.copilot/skills and ~/.copilot/agents. Works in every VS Code workspace
        and in the Copilot CLI.
      - Workspace: <folder>/.github/skills and <folder>/.github/agents, plus <folder>/.vscode/mcp.json
        with all three MCP servers (unless -NoMcpConfig). Everyone who opens that folder gets them.

    Running it again updates the files. If they aren't next to this script (for example, you
    downloaded only this script), it downloads them from the GitHub repo. That's the only network
    call it makes. It doesn't sign in to anything or change your tenant.

.EXAMPLE
    .\Install-GitHubCopilotSkill.ps1
    .\Install-GitHubCopilotSkill.ps1 -Scope Workspace -WorkspacePath "C:\Microsoft News" -McpClientId "<Application (client) ID>"
#>
[CmdletBinding()]
param(
    [ValidateSet("User", "Workspace")][string]$Scope = "User",
    [string]$WorkspacePath = (Get-Location).Path,
    [switch]$NoMcpConfig,
    [string]$McpClientId = "<REGISTERED_APP_CLIENT_ID>",
    [string]$GitHubBaseUrl = "https://raw.githubusercontent.com/chadmcox/Copilot/main/Roadmap%20and%20Message%20Center"
)

# Stop at the first error, so a failed download never leaves a half-installed skill.
$ErrorActionPreference = "Stop"

$skillName = "whats-new"

# Every file to install: where it is in this solution folder, and where it goes under the root folder.
$files = @(
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/SKILL.md"; Target = "skills/whats-new/SKILL.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/references/rules.md"; Target = "skills/whats-new/references/rules.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/references/products/microsoft.md"; Target = "skills/whats-new/references/products/microsoft.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/references/products/copilot.md"; Target = "skills/whats-new/references/products/copilot.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/references/products/entra.md"; Target = "skills/whats-new/references/products/entra.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/references/products/defender.md"; Target = "skills/whats-new/references/products/defender.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/references/products/exchange-online.md"; Target = "skills/whats-new/references/products/exchange-online.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/references/products/sharepoint.md"; Target = "skills/whats-new/references/products/sharepoint.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/references/products/dynamics-365.md"; Target = "skills/whats-new/references/products/dynamics-365.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/references/products/ai-finops-observability.md"; Target = "skills/whats-new/references/products/ai-finops-observability.md" },
    @{ Source = "Set up for Copilot Cowork/plugin/skills/whats-new/assets/report-template.html"; Target = "skills/whats-new/assets/report-template.html" },
    @{ Source = "Set up for GitHub Copilot/whats-new.agent.md"; Target = "agents/whats-new.agent.md" }
)

function Get-RootFolder {
    if ($Scope -eq "User") { Join-Path $HOME ".copilot" }
    else { Join-Path $WorkspacePath ".github" }
}

# Copies one file from this solution folder, or downloads it from GitHub when it isn't here.
function Install-SolutionFile([string]$RootFolder) {
    process {
        $local = Join-Path (Split-Path $PSScriptRoot) $_.Source
        $target = Join-Path $RootFolder $_.Target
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

# Adds all three MCP servers to the workspace's .vscode/mcp.json, or says how to add them.
function Set-WorkspaceMcpConfig {
    $path = Join-Path $WorkspacePath ".vscode/mcp.json"
    $config = @"
{
  "servers": {
    "mcp-admin": {
      "type": "http",
      "url": "https://mcp.svc.cloud.microsoft/admin",
      "oauth": { "clientId": "$McpClientId" }
    },
    "microsoft-release-communications": {
      "type": "http",
      "url": "https://www.microsoft.com/releasecommunications/mcp"
    },
    "microsoft-learn": {
      "type": "http",
      "url": "https://learn.microsoft.com/api/mcp"
    }
  }
}
"@
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Path (Split-Path $path) -Force | Out-Null
        # UTF-8 without a byte order mark; Windows PowerShell 5.1 adds one with Set-Content.
        [System.IO.File]::WriteAllText($path, $config, [System.Text.UTF8Encoding]::new($false))
        Write-Host "Wrote $path with all three MCP servers."
        if ($McpClientId -like "<*") { Write-Warning "Put your app's Application (client) ID in $path (oauth > clientId), or delete the file and rerun with -McpClientId. Set the app up with MCP Admin Server Setup/New-McpAdminApp.ps1 -Solution WhatsNew." }
    }
    else {
        Write-Warning "$path already exists, so it wasn't changed. Make sure its ""servers"" section has all of these:"
        Write-Host '    "mcp-admin": { "type": "http", "url": "https://mcp.svc.cloud.microsoft/admin", "oauth": { "clientId": "<REGISTERED_APP_CLIENT_ID>" } },'
        Write-Host '    "microsoft-release-communications": { "type": "http", "url": "https://www.microsoft.com/releasecommunications/mcp" },'
        Write-Host '    "microsoft-learn": { "type": "http", "url": "https://learn.microsoft.com/api/mcp" }'
    }
}

$rootFolder = Get-RootFolder

# Start clean, so files removed from the skill don't linger after an update.
$skillFolder = Join-Path $rootFolder "skills/$skillName"
if (Test-Path $skillFolder) { Remove-Item $skillFolder -Recurse -Force }

$files | Install-SolutionFile $rootFolder

if ($Scope -eq "Workspace" -and -not $NoMcpConfig) { Set-WorkspaceMcpConfig }

Write-Host ""
Write-Host "Installed the skill and the agent under $rootFolder."
if ($Scope -eq "User") {
    Write-Host "Add all three MCP servers once: run MCP: Open User Configuration in VS Code and copy the entries from mcp.json (see the readme)."
}
Write-Host "In VS Code, open Copilot Chat, pick the $skillName agent, and ask: What's new for Microsoft and what do I need to do?"
