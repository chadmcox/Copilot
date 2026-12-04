<#PSScriptInfo
.VERSION 2026.12
.GUID 6a0c2f4e-8d3b-4b71-9f5e-2c7d1e9a4b38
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
Registers (or updates) the Entra app that an MCP client uses to sign in to the Microsoft MCP Server for IT Admins, adds the read-only Graph permissions the solutions in this repo need, and grants admin consent.
url: Get started with Microsoft MCP Server for IT Admins - https://learn.microsoft.com/graph/mcp-server/get-started
#>

<#
.SYNOPSIS
    The one script that sets up the Microsoft MCP Server for IT Admins for the solutions in this repo.
    Run it any time: it creates the app if it's missing, then adds any permission that isn't there yet.
    Graph only (Invoke-MgGraphRequest).

.DESCRIPTION
    The IT Admins MCP server (https://mcp.svc.cloud.microsoft/admin) has no scopes of its own to turn on.
    Each MCP client signs in with its own Entra app, and the server calls Microsoft Graph with the
    delegated permissions you consent to on that app. This script:

      1. Finds the app (by -ApplicationId, or by name), or creates it as a single-tenant app with the
         redirect URI for -Client.
      2. Adds the three permissions every client needs (MCP.Server.Access, User.Read and
         EntitlementMgmt-SubjectAccess.ReadWrite) plus the read-only permissions for each -Solution.
      3. Creates the service principal if it's missing.
      4. Grants admin consent for all of them, keeping any consent the app already has.
      5. Prints the Application (client) ID to put in the MCP client.

    It only ever adds. It never removes a permission or a consent grant.

    HOW TO CHANGE THE DESIGN
      - New solution: add a line to $solutionScopes (and to the -Solution ValidateSet).
      - New permission for a solution: add it to that solution's list. The next run adds it.
      - New client: add a line to $clients.
    Permissions are the Microsoft Graph delegated names. The Enterprise MCP's MCP.<name> scopes map to <name>.

    The IT Admins MCP server is global cloud only (Microsoft Learn: Overview of Microsoft MCP Server for
    IT Admins), so this script connects to Global and has no -Environment switch.

    Least-privileged role: Cloud Application Administrator (or Application Administrator).
    Scopes: Application.ReadWrite.All and DelegatedPermissionGrant.ReadWrite.All
    (Microsoft Learn: Create oauth2PermissionGrant; Update application).

.PARAMETER Solution
    Which solutions to grant read permissions for. Default All. Use the same app for more than one.

.PARAMETER Client
    The MCP client that signs in with this app. Sets the redirect URI. Cowork is a server-hosted client:
    it gets a Web redirect URI and needs a client secret, which you add in the admin center.

.PARAMETER ApplicationId
    Update this existing app (by Application (client) ID) instead of looking one up by name.

.PARAMETER AppName
    Display name for a new app. Default "MCP Admin - <Client>".

.PARAMETER NoConsent
    Add the permissions to the app but don't grant admin consent (an admin can do it in the portal).

.EXAMPLE
    .\New-McpAdminApp.ps1 -Client VSCode -Solution EntraOperations, EntraSecurity
    .\New-McpAdminApp.ps1 -Client Cowork -Solution AgentToolsCleanup -AppName "Agent and Tools Cleanup - Cowork"
    .\New-McpAdminApp.ps1 -ApplicationId "<Application (client) ID>" -Solution BillingHealth
#>
[CmdletBinding()]
param(
    [ValidateSet("EntraOperations", "EntraSecurity", "AgentToolsHealth", "AgentToolsCleanup", "BillingHealth", "WhatsNew", "All")]
    [string[]]$Solution = "All",
    [ValidateSet("VSCode", "CopilotCLI", "ClaudeCode", "Claude", "Cowork")][string]$Client = "VSCode",
    [string]$ApplicationId,
    [string]$AppName,
    [switch]$NoConsent
)

$ErrorActionPreference = "Stop"

# Permissions every client needs (Microsoft Learn: Get started, Required permissions).
$required = "MCP.Server.Access", "User.Read", "EntitlementMgmt-SubjectAccess.ReadWrite"

# Read-only Graph delegated permissions per solution. Edit here to change the design.
$solutionScopes = @{
    EntraOperations   = "Organization.Read.All", "User.Read.All", "Group.Read.All", "Domain.Read.All",
                        "Application.Read.All", "DelegatedPermissionGrant.Read.All", "Policy.Read.All",
                        "Policy.Read.ConditionalAccess", "GroupSettings.Read.All", "AuditLog.Read.All",
                        "Reports.Read.All", "UserAuthenticationMethod.Read.All", "IdentityRiskyUser.Read.All",
                        "RoleManagement.Read.Directory", "RoleAssignmentSchedule.Read.Directory",
                        "RoleEligibilitySchedule.Read.Directory", "AccessReview.Read.All",
                        "EntitlementManagement.Read.All", "DirectoryRecommendations.Read.All",
                        "HealthMonitoringAlert.Read.All", "LicenseAssignment.Read.All"
    EntraSecurity     = "Organization.Read.All", "User.Read.All", "Group.Read.All", "Domain.Read.All",
                        "Application.Read.All", "DelegatedPermissionGrant.Read.All", "Policy.Read.All",
                        "Policy.Read.ConditionalAccess", "AuditLog.Read.All", "Reports.Read.All",
                        "UserAuthenticationMethod.Read.All", "IdentityRiskyUser.Read.All",
                        "IdentityRiskyServicePrincipal.Read.All", "RoleManagement.Read.Directory",
                        "RoleAssignmentSchedule.Read.Directory", "RoleEligibilitySchedule.Read.Directory",
                        "AccessReview.Read.All", "LicenseAssignment.Read.All"
    AgentToolsHealth  = "Application.Read.All", "AuditLog.Read.All", "User.Read.All", "Group.Read.All",
                        "GroupMember.Read.All", "DelegatedPermissionGrant.Read.All", "Policy.Read.All"
    AgentToolsCleanup = "Application.Read.All", "AuditLog.Read.All"
    BillingHealth     = "Group.Read.All", "GroupMember.Read.All", "User.Read.All", "AuditLog.Read.All",
                        "Organization.Read.All", "LicenseAssignment.Read.All", "AccessReview.Read.All",
                        "Reports.Read.All"
    WhatsNew          = "ServiceMessage.Read.All"
}

# Redirect URIs from Microsoft Learn: Get started, Supported clients. Public clients go under
# "Mobile and desktop applications"; Cowork is server-hosted, so it's a Web (confidential) client.
$clients = @{
    VSCode     = @{ Type = "publicClient"; Uri = "http://localhost" }
    CopilotCLI = @{ Type = "publicClient"; Uri = "http://127.0.0.1" }
    ClaudeCode = @{ Type = "publicClient"; Uri = "http://localhost/callback" }
    Claude     = @{ Type = "publicClient"; Uri = "https://claude.ai/api/mcp/auth_callback" }
    # Same redirect URI the repo's Teams Developer Portal OAuth registration uses. Microsoft's IT Admins MCP
    # docs don't list Cowork as a client yet, so test this path in your own tenant.
    Cowork     = @{ Type = "web"; Uri = "https://teams.microsoft.com/api/platform/v1.0/oAuthRedirect" }
}

# Entra rejects a consent grant whose scope string is over 8,000 characters. Observed in testing, not documented:
# it counts about twice the length written here, so stay under about 3,700 characters of permission names.
$maxScopeNameLength = 3700
$graphAppId = "00000003-0000-0000-c000-000000000000"

function Get-AllPages([string]$Uri) {
    while ($Uri) {
        $page = Invoke-MgGraphRequest -Method GET -Uri $Uri -OutputType PSObject
        $page.value
        $Uri = $page.'@odata.nextLink'
    }
}

function Get-ClientApp {
    $name = $AppName.Replace("'", "''")
    $filter = if ($ApplicationId) { "appId eq '$ApplicationId'" } else { "displayName eq '$name'" }
    @(Get-AllPages "$graph/applications?`$filter=$([uri]::EscapeDataString($filter))")
}

function New-ClientApp {
    $redirect = $clients[$Client]
    $body = @{ displayName = $AppName; signInAudience = "AzureADMyOrg" }
    $body[$redirect.Type] = @{ redirectUris = @($redirect.Uri) }
    Invoke-MgGraphRequest -Method POST -Uri "$graph/applications" -Body ($body | ConvertTo-Json -Depth 5) -OutputType PSObject
}

# Adds the Graph permissions to the app's requested permissions and keeps everything else it already asks for.
function Add-AppPermission($App, [object[]]$ScopeDefinition) {
    $others = @($App.requiredResourceAccess | Where-Object { $_.resourceAppId -ne $graphAppId })
    $current = @($App.requiredResourceAccess | Where-Object { $_.resourceAppId -eq $graphAppId } | ForEach-Object { $_.resourceAccess })
    $roles = @($current | Where-Object { $_.type -ne "Scope" } | ForEach-Object { @{ id = $_.id; type = $_.type } })
    $scopes = @($current | Where-Object { $_.type -eq "Scope" } | ForEach-Object { $_.id }) + @($ScopeDefinition | ForEach-Object { $_.id }) |
        Sort-Object -Unique | ForEach-Object { @{ id = $_; type = "Scope" } }
    $body = @{ requiredResourceAccess = @($others) + @{ resourceAppId = $graphAppId; resourceAccess = @($roles) + @($scopes) } }
    Invoke-MgGraphRequest -Method PATCH -Uri "$graph/applications/$($App.id)" -Body ($body | ConvertTo-Json -Depth 8) | Out-Null
}

function Grant-AdminConsent([string]$ClientSpId, [string]$ResourceSpId, [string[]]$Scope) {
    $filter = [uri]::EscapeDataString("clientId eq '$ClientSpId' and resourceId eq '$ResourceSpId' and consentType eq 'AllPrincipals'")
    $grant = @(Get-AllPages "$graph/oauth2PermissionGrants?`$filter=$filter") | Select-Object -First 1
    $all = @(@($grant.scope -split " " | Where-Object { $_ }) + $Scope | Sort-Object -Unique)
    $length = ($all -join " ").Length
    if ($length -gt $maxScopeNameLength) {
        Write-Warning "That's $length characters of permission names (about $maxScopeNameLength is the most that has worked). Entra may reject the grant. Use a second app for some of the solutions."
    }
    if ($grant) {
        Invoke-MgGraphRequest -Method PATCH -Uri "$graph/oauth2PermissionGrants/$($grant.id)" -Body (@{ scope = $all -join " " } | ConvertTo-Json) | Out-Null
    }
    else {
        $body = @{ clientId = $ClientSpId; consentType = "AllPrincipals"; resourceId = $ResourceSpId; scope = $all -join " " }
        Invoke-MgGraphRequest -Method POST -Uri "$graph/oauth2PermissionGrants" -Body ($body | ConvertTo-Json) | Out-Null
    }
}

if (-not $AppName) { $AppName = "MCP Admin - $Client" }

# The IT Admins MCP server is global cloud only, so there's no -Environment choice.
Connect-MgGraph -Environment Global -Scopes "Application.ReadWrite.All", "DelegatedPermissionGrant.ReadWrite.All" -NoWelcome | Out-Null
$graph = "$((Get-MgEnvironment | Where-Object Name -eq 'Global').GraphEndpoint)/beta"

# On the beta endpoint the permission list is publishedPermissionScopes (oauth2PermissionScopes is the v1.0 name).
$graphSp = Invoke-MgGraphRequest -Method GET -Uri "$graph/servicePrincipals(appId='$graphAppId')?`$select=id,publishedPermissionScopes" -OutputType PSObject

$chosen = if ($Solution -contains "All") { $solutionScopes.Keys } else { $Solution }
$wanted = @($required + @($chosen | ForEach-Object { $solutionScopes[$_] }) | Sort-Object -Unique)

$unknown = @($wanted | Where-Object { $_ -notin $graphSp.publishedPermissionScopes.value })
if ($unknown) { Write-Warning "Not a Microsoft Graph delegated permission, skipped: $($unknown -join ', ')" }
$definitions = @($graphSp.publishedPermissionScopes | Where-Object { $_.value -in $wanted })

$app = Get-ClientApp | Select-Object -First 1
if ($app) { Write-Host "Using the existing app $($app.displayName) ($($app.appId))." }
else { $app = New-ClientApp; Write-Host "Created the app $($app.displayName) ($($app.appId))." }

Add-AppPermission -App (Invoke-MgGraphRequest -Method GET -Uri "$graph/applications/$($app.id)" -OutputType PSObject) -ScopeDefinition $definitions

$sp = @(Get-AllPages "$graph/servicePrincipals?`$filter=$([uri]::EscapeDataString("appId eq '$($app.appId)'"))") | Select-Object -First 1
if (-not $sp) {
    $sp = Invoke-MgGraphRequest -Method POST -Uri "$graph/servicePrincipals" -Body (@{ appId = $app.appId } | ConvertTo-Json) -OutputType PSObject
    Start-Sleep -Seconds 10   # lets the new service principal replicate before the consent grant
}

if ($NoConsent) { Write-Warning "Skipped admin consent. In the admin center: API permissions > Grant admin consent." }
else { Grant-AdminConsent -ClientSpId $sp.id -ResourceSpId $graphSp.id -Scope @($definitions | ForEach-Object { $_.value }) }

Write-Host ""
Write-Host "Application (client) ID: $($app.appId)"
Write-Host "Permissions on the app: $($definitions.Count). Server URL: https://mcp.svc.cloud.microsoft/admin"
if ($Client -eq "Cowork") {
    Write-Host "Cowork next: add a client secret under Certificates & secrets, then register the OAuth client in the Teams Developer Portal (see Cowork\readme.md)."
}
else {
    Write-Host "Put the client ID in your MCP client (see the readme for the setting)."
}
Write-Host "Optional: set Assignment required to Yes on the enterprise app and assign the people who should sign in."
