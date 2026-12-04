<#PSScriptInfo
.VERSION 2026.12
.GUID 36392e13-aaf4-4f85-9e25-0809299d96fe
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
Builds the What's New plugin .zip, or the skill-only .zip, for Copilot Cowork.
url: Build plugins for Copilot Cowork - https://learn.microsoft.com/copilot/cowork/cowork-plugin-development
#>

<#
.SYNOPSIS
    Builds the What's New plugin .zip for Copilot Cowork, or the skill-only .zip.

.DESCRIPTION
    Copies the plugin folder, puts your OAuth client registration ID (from the Teams Developer
    Portal) and a new app ID into manifest.json, and zips it.

    If the plugin folder isn't next to this script (for example, you downloaded only this
    script), it downloads the plugin files from the GitHub repo instead. That's the only
    network call it makes. It doesn't sign in to anything or change your tenant.

    Two kinds of zip:
      - Plugin (default): the skill plus the three MCP connectors. Upload it in Cowork under
        Plugins > Add > Upload, or in the admin center under Agents > Tools > Registry.
      - Skill only (-SkillOnly): just the skill, with SKILL.md at the root of the zip. Upload the
        same zip in Cowork, in Copilot Chat, or in Agent Builder. No connectors come with it.

.EXAMPLE
    .\New-CoworkPluginPackage.ps1 -ReferenceId "<OAuth client registration ID>"
    .\New-CoworkPluginPackage.ps1 -SkillOnly
#>

[CmdletBinding(DefaultParameterSetName = "Plugin")]
param(
    [Parameter(Mandatory, ParameterSetName = "Plugin")][string]$ReferenceId,
    [Parameter(Mandatory, ParameterSetName = "Skill")][switch]$SkillOnly,
    [string]$AppId = [guid]::NewGuid().ToString(),
    [string]$OutputFile = $(if ($SkillOnly) { ".\whats-new.zip" } else { ".\WhatsNew-Cowork.zip" }),
    [string]$GitHubBaseUrl = "https://raw.githubusercontent.com/chadmcox/Copilot/main/Roadmap%20and%20Message%20Center/Set%20up%20for%20Copilot%20Cowork/plugin"
)

# Stop at the first error, so a failed download never produces a broken zip.
$ErrorActionPreference = "Stop"

# Every file in the plugin, relative to the plugin folder.
$pluginFiles = @(
    "manifest.json",
    "color.png",
    "outline.png",
    "skills/whats-new/SKILL.md",
    "skills/whats-new/references/rules.md",
    "skills/whats-new/references/products/microsoft.md",
    "skills/whats-new/references/products/copilot.md",
    "skills/whats-new/references/products/entra.md",
    "skills/whats-new/references/products/defender.md",
    "skills/whats-new/references/products/exchange-online.md",
    "skills/whats-new/references/products/sharepoint.md",
    "skills/whats-new/references/products/dynamics-365.md",
    "skills/whats-new/references/products/ai-finops-observability.md",
    "skills/whats-new/assets/report-template.html"
)

function Copy-PluginFolder([string]$Destination) {
    Copy-Item (Join-Path $PSScriptRoot "plugin") $Destination -Recurse
}

# Downloads each plugin file from GitHub into the same folder layout.
function Get-PluginFromGitHub([string]$Destination) {
    process {
        $file = $_
        $target = Join-Path $Destination $file
        New-Item -ItemType Directory -Path (Split-Path $target) -Force | Out-Null
        try { Invoke-WebRequest -Uri "$GitHubBaseUrl/$file" -OutFile $target -UseBasicParsing }
        catch { throw "Couldn't download $GitHubBaseUrl/$file. Check your internet connection, or download the whole 'Set up for Copilot Cowork' folder from GitHub and run the script from there. $($_.Exception.Message)" }
        Write-Host "Downloaded $file"
    }
}

function Test-PluginFolder {
    $folder = Join-Path $PSScriptRoot "plugin"
    -not ($pluginFiles | Where-Object { -not (Test-Path (Join-Path $folder $_)) })
}

function Set-ManifestValues([string]$ManifestPath) {
    $text = Get-Content $ManifestPath -Raw
    $text = $text.Replace("00000000-0000-0000-0000-000000000000", $AppId)
    $text = $text.Replace("REPLACE-WITH-OAUTH-CLIENT-REGISTRATION-ID", $ReferenceId)
    # Write UTF-8 without a byte order mark; Windows PowerShell 5.1 adds one with Set-Content.
    [System.IO.File]::WriteAllText($ManifestPath, $text, [System.Text.UTF8Encoding]::new($false))
}

# Zips a folder with forward slashes in every path. Compress-Archive in Windows PowerShell 5.1
# writes backslashes, and Microsoft 365 then can't find the files the manifest points to.
function New-ZipFile([string]$Source, [string]$Destination) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $root = (Resolve-Path $Source).Path.TrimEnd("\", "/")
    $zipPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
    Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
    $zip = [System.IO.Compression.ZipFile]::Open($zipPath, "Create")
    try {
        Get-ChildItem $root -Recurse -File | ForEach-Object {
            $entry = $_.FullName.Substring($root.Length + 1).Replace("\", "/")
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $_.FullName, $entry) | Out-Null
        }
    }
    finally { $zip.Dispose() }
}

$work = Join-Path ([System.IO.Path]::GetTempPath()) "WhatsNew-Cowork"
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue

if (Test-PluginFolder) {
    Copy-PluginFolder $work
}
else {
    Write-Host "The plugin folder isn't next to this script. Downloading it from GitHub."
    $pluginFiles | Get-PluginFromGitHub $work
}

if ($SkillOnly) {
    # Skill uploads want SKILL.md at the root of the zip, with its companion folders beside it.
    New-ZipFile (Join-Path $work "skills/whats-new") $OutputFile
    Write-Host "Saved $OutputFile. Upload it as a skill: Cowork (Plugins > Add > Upload), Copilot Chat or Agent Builder. See the readmes."
}
else {
    Set-ManifestValues (Join-Path $work "manifest.json")
    # Everything sits at the root of the zip: manifest.json, icons and skills/.
    New-ZipFile $work $OutputFile
    Write-Host "Saved $OutputFile (app ID $AppId). Upload it in Cowork under Plugins > Add > Upload, or in the Microsoft 365 admin center under Agents > Tools > Registry > Upload."
}
Remove-Item $work -Recurse -Force
