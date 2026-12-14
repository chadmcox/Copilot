---
name: entra-graph-powershell
description: "Write, change or review PowerShell for Microsoft Entra ID and Microsoft Graph (users, groups, apps, service principals, roles, Conditional Access, licenses, Microsoft 365 data) using Graph REST with Invoke-MgGraphRequest, least-privilege scopes and roles, US Government clouds, paging, advanced queries, batching and throttling. Use for any Entra or Graph script, report, query or .ps1 file."
---

# Entra and Microsoft Graph PowerShell

Follow every rule here for each script. Check each API's Microsoft Learn page before writing the call; do not take scopes, roles or properties from memory. If you cannot open Microsoft Learn, say which scopes, roles and properties are unverified.

## Graph calls

- Use only `Connect-MgGraph`, `Invoke-MgGraphRequest` and `Get-MgEnvironment` (module `Microsoft.Graph.Authentication`).
- No other Microsoft Graph PowerShell modules or cmdlets (`Get-Mg*`, `New-Mg*`, `Update-Mg*` and so on). They change too often between versions. `Get-MgEnvironment` is allowed.
- Use the beta endpoint for every call.
- Build every URL from the cloud's `GraphEndpoint`. Never hard-code `graph.microsoft.com`.
- Follow `@odata.nextLink` for every collection.
- Use `-OutputType PSObject` so `Select-Object` works on the results.
- For services other than Microsoft Graph, use that service's actual cmdlets:
  - Az modules only for Azure resources (subscriptions, Log Analytics, Sentinel and so on), never for Entra objects.
  - Microsoft.Entra modules only when Graph can't do it. Say why in a comment.
  - ExchangeOnlineManagement only for what Graph can't do. Use `Get-` cmdlets unless the script makes changes, and end with `Disconnect-ExchangeOnline -Confirm:$false`.

## Query Graph well

- Ask only for what you use: `$select` for properties, `$filter` to narrow on the server, `$top` for bigger pages (users allow 999).
- Advanced queries on directory objects (`ne`, `not`, `endsWith`, `$search`, `$count`) need the header `ConsistencyLevel: eventual`. All but `$search` also need `$count=true`. Send the header on every page.
- `$expand` on users and groups typically returns at most 20 related items with no next link, and does not work with advanced queries. Call the relationship URL when you need them all.
- Throttling: honor `Retry-After` on a 429. Some services, including Conditional Access and Identity Protection, do not send it, so back off and retry.

```powershell
"$graph/beta/users?`$filter=accountEnabled ne true&`$count=true&`$select=id,userPrincipalName" |
    Get-GraphCollection -Headers @{ ConsistencyLevel = "eventual" }
```

### Batching

Use `$batch` for many small calls. The limit is 20 requests per batch. Requests inside a batch are not retried for you, so check each `status`.

```powershell
# $ids is a non-empty array of user ids
0..([math]::Ceiling($ids.Count / 20) - 1) | ForEach-Object {
    $requests = @($ids | Select-Object -Skip ($_ * 20) -First 20 |
        ForEach-Object { @{ id = $_; method = "GET"; url = "/users/$($_)?`$select=id,displayName" } })
    $body = @{ requests = $requests } | ConvertTo-Json -Depth 5
    $result = Invoke-MgGraphRequest -Method POST -Uri "$graph/beta/`$batch" -Body $body -ContentType "application/json" -OutputType PSObject
    $result.responses | Where-Object status -ne 200 | ForEach-Object { Write-Warning "$($_.id): status $($_.status)" }
    $result.responses | Where-Object status -eq 200 | ForEach-Object body
}
```

## Scripts that change things

- Default to read-only. Write a change script only when asked.
- Use `SupportsShouldProcess` so `-WhatIf` and `-Confirm` work, and tell the user to run `-WhatIf` first.
- Put write scopes in the change script only.

```powershell
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = "High")]
param([Parameter(Mandatory)][string]$UserId)

# Scopes: User.EnableDisableAccount.All and User.Read.All
if ($PSCmdlet.ShouldProcess($UserId, "Disable account")) {
    Invoke-MgGraphRequest -Method PATCH -Uri "$graph/beta/users/$UserId" -Body (@{ accountEnabled = $false } | ConvertTo-Json) -ContentType "application/json"
}
```

## Bare minimum to run

- Modules: only the ones the script calls. Add `ExchangeOnlineManagement`, `Az` or `Microsoft.Entra` only for steps that need them, and import them only on the path that uses them. Do not list them in `#Requires`.
- Scopes: pass only the least-privileged scopes the calls need, as listed on each API's Learn page. Read-only scripts ask for `.Read` scopes only, never `ReadWrite`. If the Learn table shows a `ReadWrite` scope as least privileged for a GET, use the narrowest read scope from the same table that returns the needed data, and say why in a comment.
- Roles: name the least-privileged Entra role that works in `.NOTES` (a reader role for read-only scripts), not Global Administrator.
- Optional parts: anything that needs an extra license, module, role or scope goes behind a switch (like `-SkipDefender`), so the script still runs without it.

## Code style

- Keep it simple.
- Never use `+=`. Let the pipeline collect output, or wrap it in `@( )`.
- No custom objects (`[pscustomobject]@{}`, `New-Object PSObject`, classes). Keep data in the pipeline and shape it with `Select-Object` calculated properties.
- One function per step, pipeline-friendly (`process { }`) where it fits.
- Make one pass through the data.
- Set `$ErrorActionPreference = "Stop"` after `param()`, so a bad cloud name, failed sign-in or failed page stops the script instead of returning partial results.
- Never put tenant IDs, object IDs or email addresses in the repo. Use placeholders like `"<person UPN>"`. The `.GUID` in the header is the only GUID that belongs there.

## Cloud selection

- Declare `[ValidateSet("Global", "USGov", "USGovDoD")][string]$Environment`.
- If empty, list those clouds from `Get-MgEnvironment`, ask with `Read-Host` into a separate variable (ValidateSet rejects an empty answer), and default to Global.
- Pass `-Environment $Environment` to `Connect-MgGraph`.
- Exception: if the service is global only (like the IT Admins MCP server), skip the question, connect to Global and say why in a comment.

## Script header

Every script starts with this block, above the comment-based help and `param()`.

- `.VERSION`: year and month, like `2026.12`. Change it whenever you change the script.
- `.GUID`: a new one for each new script (`[guid]::NewGuid()`). Keep it on updates. Never copy one from another script.
- `.AUTHOR`: as shown. No email address.
- `.COPYRIGHT`: word for word. Do not fix, rewrap or reword it.
- `.description`: one line on what the script does, then the Learn page it is based on.

```powershell
<#PSScriptInfo
.VERSION <yyyy.MM>
.GUID <new GUID>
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
<What the script does, in one line.>
url: <Microsoft Learn page title> - <https://learn.microsoft.com/...>
#>
```

## Skeleton

Place this under the header. It is a read-only example (app registrations); replace the report step, scopes and role.

```powershell
<#
.SYNOPSIS
List app registrations with their secret and certificate counts.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scope: Application.Read.All
Entra role: Directory Readers
.EXAMPLE
.\Get-AppRegistrationReport.ps1 -Environment USGov | Export-Csv .\apps.csv -NoTypeInformation
#>
#Requires -Modules Microsoft.Graph.Authentication

param(
    [ValidateSet("Global", "USGov", "USGovDoD")]
    [string]$Environment
)

$ErrorActionPreference = "Stop"

function Select-Cloud {
    if ($Environment) { return $Environment }
    Get-MgEnvironment | Where-Object Name -in "Global", "USGov", "USGovDoD" |
        Format-Table Name, GraphEndpoint | Out-Host
    $answer = Read-Host "Cloud name (Enter = Global; GCC uses Global)"
    if ($answer) { $answer } else { "Global" }
}

function Get-GraphCollection {
    param(
        [Parameter(Mandatory, ValueFromPipeline)][string]$Uri,
        [hashtable]$Headers = @{}
    )
    process {
        $next = $Uri
        do {
            $page = Invoke-MgGraphRequest -Method GET -Uri $next -Headers $Headers -OutputType PSObject
            $page.value
            $next = $page.'@odata.nextLink'
        } while ($next)
    }
}

function Select-AppRegistration {
    param([Parameter(ValueFromPipeline)]$App)
    process {
        $App | Select-Object displayName, appId, createdDateTime,
            @{ n = "SecretCount"; e = { @($_.passwordCredentials).Count } },
            @{ n = "CertificateCount"; e = { @($_.keyCredentials).Count } }
    }
}

$Environment = Select-Cloud   # an invalid answer fails the ValidateSet and stops here
$graph = (Get-MgEnvironment -Name $Environment).GraphEndpoint
Connect-MgGraph -Environment $Environment -Scopes "Application.Read.All" -NoWelcome

"$graph/beta/applications?`$select=displayName,appId,createdDateTime,passwordCredentials,keyCredentials" |
    Get-GraphCollection |
    Select-AppRegistration
```

## Optional parts

Extra scope behind a switch:

```powershell
# param: [switch]$SkipDefender
$scopes = @(
    "Application.Read.All"
    if (-not $SkipDefender) { "ThreatHunting.Read.All" }
)
Connect-MgGraph -Environment $Environment -Scopes $scopes -NoWelcome
if (-not $SkipDefender) { Get-HuntingResult }   # your function for that step
```

Extra module, loaded only on the path that uses it:

```powershell
# param: [switch]$SkipExchange
function Connect-Exchange {
    Import-Module ExchangeOnlineManagement
    $name = @{ Global = "O365Default"; USGov = "O365USGovGCCHigh"; USGovDoD = "O365USGovDoD" }[$Environment]
    Connect-ExchangeOnline -ExchangeEnvironmentName $name -ShowBanner:$false
}
if (-not $SkipExchange) { Connect-Exchange }
```

Cloud names in other modules:

| $Environment | Connect-ExchangeOnline -ExchangeEnvironmentName | Connect-AzAccount -Environment | Connect-Entra -Environment |
|---|---|---|---|
| Global | O365Default | AzureCloud | Global |
| USGov | O365USGovGCCHigh | AzureUSGovernment | USGov |
| USGovDoD | O365USGovDoD | AzureUSGovernment | USGovDoD |

## Before you hand over a script

1. Search it for `+=`, `pscustomobject`, `New-Object`, `-Mg` cmdlets other than the three allowed, `graph.microsoft.com` as a call target, GUIDs outside `.GUID`, and email addresses.
2. Confirm each scope and role against the API's Learn page, and that the API is available in USGov and USGovDoD. If not, say so in the help.
3. Confirm `.VERSION` is this month and `.GUID` is new (new script) or unchanged (update).
4. Run it if PowerShell and a test tenant are available. If not, say it is untested.
5. Tell the user the script uses Graph beta, which Microsoft does not support for production use.

## References

- https://learn.microsoft.com/graph/aad-advanced-queries
- https://learn.microsoft.com/graph/json-batching
- https://learn.microsoft.com/graph/throttling
- https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
- https://learn.microsoft.com/graph/api/application-list?view=graph-rest-beta
- https://learn.microsoft.com/powershell/exchange/connect-to-exchange-online-powershell
- https://learn.microsoft.com/azure/azure-government/documentation-government-get-started-connect-with-ps