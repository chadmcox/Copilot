---
name: entra-id-checkup
description: |
  Read-only Microsoft Entra ID checkup with two parts. Security: CISA SCuBA Entra ID baseline, CIS
  Microsoft 365 Foundations Benchmark (Entra sections), the Attack and Defense Playbook for
  Microsoft Entra and Microsoft, NSA and Mandiant incident guidance. Operations: Microsoft's Entra
  operations reference guide (sync, licensing, authentication, governance, recommendations, health
  alerts). Reads the tenant through the Microsoft MCP Server for IT Admins, scores each area and
  builds one HTML report. Use when the user asks to "run the Entra ID checkup", "run the Entra ID
  security review", "check Entra against CISA SCuBA or CIS", "run the Entra ID operations report",
  "check Entra against the operations guide", "how healthy or exposed is my Entra tenant", or
  attaches the findings CSV exported from an earlier checkup or report.
license: MIT
metadata:
  author: Chad Cox
  version: "2.0"
---

# Entra ID checkup

Check a Microsoft Entra tenant for security gaps and day-to-day operations problems, then say how to
fix each finding. **Read-only.** Never create, change, disable or delete anything in the tenant.
Never send an email or Teams message unless the user asks and approves it.

## Choose the parts

| The user asks for | Run | Rules |
| --- | --- | --- |
| The checkup, or nothing specific | Both parts | Both rules files |
| Security review, CISA, CIS, attacks | Security only | references/security-rules.md |
| Operations report, operations guide, health | Operations only | references/operations-rules.md |

Read each thing from the tenant once, even when both parts use it.

## If you're running in GitHub Copilot (VS Code or Copilot CLI)

Everything below works the same, with these differences:

- The IT Admins MCP tools (`microsoft_graph_get` and the rest) show up only if the user added the
  **Microsoft MCP Server for IT Admins** server in VS Code, in Agent mode. If they're missing, say
  so and point the user to the GitHub Copilot readme in the Copilot repo. Don't fall back to
  writing a Graph script.
- In the Copilot CLI, the IT Admins MCP works only if the user added it to `~/.copilot/mcp-config.json`
  with their app's client ID (see the GitHub Copilot readme). If its tools are missing, you can only
  explain a findings CSV the user exported from an earlier checkup (Step 6, way B).
- There's no OneDrive output folder. Save the report in the folder the user names, or the open
  workspace folder, and remind the user not to commit it: it describes the tenant's weak spots.
- VS Code's browser tools stand in for the Cowork browser for the manual checks.

## Step 1: Test the connection

In Copilot Cowork, `microsoft_graph_get` comes from the **Microsoft Admin Connectors** plugin. If you
don't have the tool, tell the user to turn that plugin on and sign in.

**Call the IT Admins MCP connector's `microsoft_graph_get` tool directly, one call per request.
Never write or run a script to call Microsoft Graph.** Scripts run in a sandbox that isn't signed
in to the tenant, so every read from a script fails. Scripts are fine afterwards, for scoring the
data you already read or writing the report file.

Start with `GET /beta/organization?$select=id,onPremisesSyncEnabled,onPremisesLastSyncDateTime`.
If it fails, stop and tell the user the connector can't read the tenant, with the error.

Then read the licenses once: `GET /beta/subscribedSkus?$select=skuPartNumber,capabilityStatus,servicePlans`.
The rules files say which checks need P1, P2 or ID Governance.

Ask the user which accounts are the **emergency access (break glass) accounts**, unless they already
said, and whether any recent changes (federation, new apps, role changes) were planned. If they
don't know or don't answer, carry on and use the guess in the rules files.

## Step 2: Read the tenant

Use `$select`, and follow every `@odata.nextLink` with another `microsoft_graph_get` call. Only one
`$expand` is allowed per call. The server allows about 100 calls a minute, so read collections
rather than one object at a time where you can. Calls with `$count=true`, or `$filter` on
`onPremisesProvisioningErrors`, need the header `ConsistencyLevel: eventual`. Use literal ISO 8601 dates for the lookback (today minus 30 days).

| What | Graph call |
| --- | --- |
| Domains | `GET /beta/domains?$select=id,authenticationType,passwordValidityPeriodInDays,isVerified` |
| Security defaults | `GET /beta/policies/identitySecurityDefaultsEnforcementPolicy?$select=isEnabled` |
| Authorization policy (user, consent and guest settings) | `GET /beta/policies/authorizationPolicy?$select=allowInvitesFrom,guestUserRoleId,allowedToSignUpEmailBasedSubscriptions,allowEmailVerifiedUsersToJoinOrganization,allowUserConsentForRiskyApps,defaultUserRolePermissions,permissionGrantPolicyIdsAssignedToDefaultUserRole` |
| Directory settings (password rules, consent policy, group creation) | `GET /beta/settings?$select=displayName,values` (look for **Password Rule Settings**, **Consent Policy Settings** and **Group.Unified**) |
| Admin consent workflow | `GET /beta/policies/adminConsentRequestPolicy?$select=isEnabled,notifyReviewers,reviewers` |
| App management policies | `GET /beta/policies/defaultAppManagementPolicy` and `GET /beta/policies/appManagementPolicies?$select=id,displayName,isEnabled,restrictions` |
| Authentication methods policy | `GET /beta/policies/authenticationMethodsPolicy` (no `$select`). It has the method states, `policyMigrationState`, `systemCredentialPreferences` and `reportSuspiciousActivitySettings` |
| Microsoft Authenticator, FIDO2 and TAP settings | `GET /beta/policies/authenticationMethodsPolicy/authenticationMethodConfigurations/MicrosoftAuthenticator`, then `.../Fido2` and `.../TemporaryAccessPass`. The full policy above doesn't include their `featureSettings` |
| Authentication strengths | `GET /beta/policies/authenticationStrengthPolicies?$select=id,displayName,policyType,allowedCombinations` |
| Conditional Access | `GET /beta/identity/conditionalAccess/policies?$select=id,displayName,state,conditions,grantControls,sessionControls`. `conditions.authenticationFlows` and `agentIdRiskLevels` appear only when they're set |
| Named locations | `GET /beta/identity/conditionalAccess/namedLocations?$select=id,displayName,isTrusted` |
| Device registration policy | `GET /beta/policies/deviceRegistrationPolicy` |
| Cross-tenant access | `GET /beta/policies/crossTenantAccessPolicy/default` and `GET /beta/policies/crossTenantAccessPolicy/partners?$select=tenantId,inboundTrust,isServiceProvider,identitySynchronization` |
| Role definitions | `GET /beta/roleManagement/directory/roleDefinitions?$filter=isPrivileged eq true&$select=id,displayName` (add Exchange and SharePoint Administrator from rules.md) |
| Active role assignments | `GET /beta/roleManagement/directory/roleAssignmentSchedules?$filter=assignmentType eq 'Assigned'&$select=principalId,roleDefinitionId,memberType,scheduleInfo&$expand=principal($select=id,userType,onPremisesSyncEnabled,onPremisesImmutableId)`. Without P2, use `GET /beta/roleManagement/directory/roleAssignments?$select=principalId,roleDefinitionId&$expand=principal($select=id,userType,onPremisesSyncEnabled,onPremisesImmutableId)`: every assignment there is permanent |
| Eligible role assignments | `GET /beta/roleManagement/directory/roleEligibilitySchedules?$select=principalId,roleDefinitionId,memberType&$expand=principal($select=id,userType,onPremisesSyncEnabled,onPremisesImmutableId)` |
| Sync account role | `GET /beta/roleManagement/directory/roleAssignments?$filter=roleDefinitionId eq 'd29b2b05-8046-44ba-8758-1e26182fcf32'&$select=principalId&$expand=principal($select=id,displayName)` |
| Admins' registration | `GET /beta/reports/authenticationMethods/userRegistrationDetails?$filter=isAdmin eq true&$select=id,isMfaRegistered,isPasswordlessCapable,methodsRegistered` |
| Members' MFA capability (P1) | `GET /beta/reports/authenticationMethods/userRegistrationDetails?$filter=userType eq 'member'&$select=id,isMfaCapable&$top=999`. Stop after 20 pages in a large tenant and say the count is from a sample |
| Privileged users' licenses | `GET /beta/users/{id}?$select=id,assignedPlans` for each highly privileged user (Exchange, SharePoint or Teams with `capabilityStatus` Enabled means a day-to-day account) |
| Per-user MFA for an admin | `GET /beta/users/{id}/authentication/requirements` (only for highly privileged users, at most 50) |
| Owners of role-assignable groups | `GET /beta/groups?$filter=isAssignableToRole eq true&$select=id,displayName&$expand=owners($select=id)` |
| PIM settings for a role | `GET /beta/policies/roleManagementPolicyAssignments?$filter=scopeId eq '/' and scopeType eq 'DirectoryRole' and roleDefinitionId eq '{role id}'&$expand=policy($expand=rules)`, for each highly privileged role. Read the approval, enablement, authentication context and notification rules |
| Risky users (P2) | `GET /beta/identityProtection/riskyUsers?$filter=riskState eq 'atRisk' and riskLevel eq 'high'&$select=id` |
| Risky service principals (P2, Workload ID) | `GET /beta/identityProtection/riskyServicePrincipals?$filter=riskState eq 'atRisk'&$select=id,displayName,riskLevel` |
| Legacy sign-ins (P1) | `GET /beta/auditLogs/signIns?$filter=createdDateTime ge {30 days ago} and status/errorCode eq 0 and (clientAppUsed eq 'Exchange ActiveSync' or clientAppUsed eq 'IMAP4' or clientAppUsed eq 'POP3' or clientAppUsed eq 'Authenticated SMTP' or clientAppUsed eq 'Other clients')&$select=clientAppUsed&$top=999`. Read at most 5 pages and say "at least" when there's more |
| App registrations | `GET /beta/applications?$select=id,appId,displayName,signInAudience,passwordCredentials,keyCredentials,servicePrincipalLockConfiguration,web,spa,publicClient&$expand=owners($select=id)&$top=999` |
| Service principals | `GET /beta/servicePrincipals?$filter=servicePrincipalType eq 'Application'&$select=id,appId,displayName,appOwnerOrganizationId,publisherName,passwordCredentials,keyCredentials&$expand=owners($select=id)&$top=999` |
| Delegated grants | `GET /beta/oauth2PermissionGrants?$select=clientId,consentType,principalId,resourceId,scope` (count principals; don't report them), then for each client not yet seen `GET /beta/servicePrincipals/{clientId}?$select=displayName,appOwnerOrganizationId,publisherName` |
| Graph application permissions | `GET /beta/servicePrincipals(appId='00000003-0000-0000-c000-000000000000')?$select=id,appOwnerOrganizationId,appRoles` once (its `appOwnerOrganizationId` is Microsoft's), then `GET /beta/servicePrincipals(appId='00000003-0000-0000-c000-000000000000')/appRoleAssignedTo?$select=principalId,principalDisplayName,principalType,appRoleId&$top=999` and match `appRoleId` to `appRoles[].id` → `value` |
| Exchange application permissions | The same two calls for `appId='00000002-0000-0ff1-ce00-000000000000'` (look for `full_access_as_app`) |
| Guests | `GET /beta/users?$filter=userType eq 'Guest'&$select=id,createdDateTime,signInActivity&$top=999`. No `signInActivity` means no sign-in recorded |
| Access reviews (P2 or ID Governance) | `GET /beta/identityGovernance/accessReviews/definitions?$select=id,displayName,status,scope,instanceEnumerationScope` |
| Dynamic groups | `GET /beta/groups?$filter=groupTypes/any(g:g eq 'DynamicMembership')&$select=id,displayName,membershipRule,isAssignableToRole&$top=999` |
| Recent changes (audit log) | `GET /beta/auditLogs/directoryAudits?$filter=activityDateTime ge {30 days ago} and (activityDisplayName eq 'Set domain authentication' or activityDisplayName eq 'Set federation settings on domain' or activityDisplayName eq 'Add service principal credentials' or activityDisplayName eq 'Add app role assignment to service principal' or activityDisplayName eq 'Add owner to application' or activityDisplayName eq 'Add owner to service principal' or activityDisplayName eq 'Set DirSync feature')&$select=activityDateTime,activityDisplayName,loggedByService,initiatedBy,targetResources&$top=999` |
| Direct role assignments (audit log) | `GET /beta/auditLogs/directoryAudits?$filter=activityDateTime ge {30 days ago} and activityDisplayName eq 'Add member to role' and loggedByService eq 'Core Directory'&$select=activityDateTime,initiatedBy,targetResources&$top=999` |
| App credential changes (audit log) | `GET /beta/auditLogs/directoryAudits?$filter=activityDateTime ge {30 days ago} and activityDisplayName eq 'Update application – Certificates and secrets management '&$select=activityDateTime,initiatedBy,targetResources&$top=999` (the activity name has an en dash and a trailing space; keep both) |
| Conditional Access changes (audit log) | `GET /beta/auditLogs/directoryAudits?$filter=activityDateTime ge {30 days ago} and (activityDisplayName eq 'Update conditional access policy' or activityDisplayName eq 'Delete conditional access policy')&$select=activityDateTime,targetResources&$top=999` |
| TAPs and password resets (audit log) | `GET /beta/auditLogs/directoryAudits?$filter=activityDateTime ge {30 days ago} and (activityDisplayName eq 'Reset user password' or activityDisplayName eq 'Admin registered security info')&$select=activityDateTime,activityDisplayName,resultReason,targetResources&$top=999`, then keep only targets that are admins or sync accounts (a TAP shows as `Admin registered security info` with `resultReason` "Admin registered temporary access pass method for user") |
| Sync status and notification addresses (operations) | `GET /beta/organization?$select=onPremisesSyncEnabled,onPremisesLastSyncDateTime,technicalNotificationMails` (count the addresses; don't report them) |
| Sync errors (operations) | `GET /beta/users?$filter=onPremisesProvisioningErrors/any(e:e/category eq 'PropertyConflict')&$count=true&$select=id,onPremisesProvisioningErrors` with `ConsistencyLevel: eventual`. Use `occurredDateTime` for the 100-day rule |
| License errors (operations) | `GET /beta/groups?$filter=hasMembersWithLicenseErrors eq true&$select=id,displayName` |
| Direct license assignments (operations) | `GET /beta/users?$filter=assignedLicenses/$count ne 0&$count=true&$select=id,licenseAssignmentStates&$top=999` with `ConsistencyLevel: eventual`. Stop after 20 pages in a large tenant and say the count is from a sample |
| Access packages (operations) | `GET /beta/identityGovernance/entitlementManagement/accessPackages?$select=id&$top=1` |
| Entra recommendations (operations) | `GET /beta/directory/recommendations?$filter=status eq 'active'&$select=displayName,priority,featureAreas,impactType,currentScore,maxScore,actionSteps` |
| Entra Health alerts (operations) | `GET /beta/reports/healthMonitoring/alerts?$filter=state eq 'active'&$select=alertType,scenario,state,createdDateTime` |

**Not readable through the IT Admins MCP** (tested on the Enterprise MCP: it returned 403 "not authorized by the
available scopes". Not re-tested on the IT Admins MCP, where a 403 can also mean the app lacks the Graph permission): domain federation configuration (`/domains/{id}/federationConfiguration`),
Entra Connect sync features (`/directory/onPremisesSynchronization`), partner relationships
(`/tenantRelationships/delegatedAdminRelationships`) and risky agents
(`/identityProtection/riskyAgents`), Secure Score (`/security/secureScores`; use recommendations
instead) and pass-through authentication agents and private network connectors
(`/onPremisesPublishingProfiles/...`). They go on the manual checklist.

If a call returns 403, say which part was skipped and carry on. The person running the checkup
should be an activated member of **Copilot Entra ID Operations Reader** (Global Reader, through
PIM). If many calls return 403, ask whether they activated the group in PIM (My roles > Groups)
before going on. A 403 that mentions a license (for example on sign-in logs or risky users) means
the tenant doesn't have P1 or P2: skip those checks and say why.

**Don't put people's names, UPNs or email addresses in the results** unless the user asks. Counts
are enough ("3 Global Administrators are synced from on-premises"). Apps, policies, groups and
roles can be named.

## Step 3: Apply the rules

Use the rules file for each part you're running. Each finding has an Area, Item, Topic, Severity
(High, Medium, Low, Info), Check (what's wrong), Fix and source.

- Security findings: the topic is the attack scenario. Put the sources in brackets at the end of the
  fix, like "[CISA MS.AAD.1.1v1 · CIS 5.2.2.3 · Playbook: Password spray]". **references/guidance.md**
  has the full name and link for every source.
- Operations findings: the topic is the guide heading. Put the reference in brackets, like
  "[Ops guide: Authentication > Consent grants]".
- **Wording.** **references/finding-text.csv** has plain-language wording for 274 checks (the same
  checks as the Entra ID Checkup PowerShell module and Maester pack): Title, Description, Action,
  Reference (a Microsoft Learn link) and Baselines. When a finding matches a row, use that row's Title
  as the Check, its Description to say why it matters, its Action as the Fix, and its Reference as the
  link. The rules files still decide what to test and the severity. When no row matches, write the
  wording yourself in the same plain style, and don't invent a link.
- When both parts raise the same problem, report it **once**: use the security area, the higher
  severity and both sources. Count that check once in the scores.

## Step 4: Score, BOD 25-01 and funnel

Score each area the way the rules files say (each check is an item; passing checks score 100). Both
parts have an **Authentication** area: score it once, from the checks of both. For the security part,
count the CISA BOD 25-01 policies met out of those you could check.

Build one funnel: the phishing-resistant admins funnel from security-rules.md, or, for an
operations-only run, the well-protected admins funnel from operations-rules.md.

## Step 5: Manual checks

List the manual checks from the rules files you used, grouped by area, without repeats. Operations
includes **Assign owners to key tasks**. If the browser is available and the user allows it, open
each admin center page, read the setting and say what it's set to. Read only: never select Save,
Delete or any button that changes a setting.

## Step 6: Report

The main result is an **HTML report** built from **assets/report-template.html**, a companion file
of this skill. **Always use that template. Never write your own report layout, Markdown report or
document instead**, even a short one. If you can't read the template, say so and stop.

1. Copy assets/report-template.html to the output folder as **Entra ID Checkup.html**.
2. Replace only the JSON inside `<script id="report-data" type="application/json">` with this run's
   data. Don't change anything else in the file. Fill it like this:
   - `title`: "Entra ID Checkup"; `generated`: the date and time; `source`: "Copilot Cowork" (or
     "GitHub Copilot"); `subjectLabel`: "Area"; `areaLabel`: "Topic"; `sample`: false.
   - `tiles`: for a run with the security part,
     `[ { "value": "16 of 22", "label": "CISA BOD 25-01 policies met" } ]` with this run's numbers;
     otherwise leave it out.
   - `funnelTitle`: "Phishing-resistant admins: {percent}%" or "Well-protected admins: {percent}%",
     and `funnel`: its steps, each `{ "label", "count", "note" }`.
   - `scorecard`: one entry per area run. Security: Privileged access, Authentication, Conditional
     Access and risk, Applications and consent, Hybrid and federation, External identities, Tenant
     and devices, Recent changes. Operations: Identity and access, Authentication, Governance,
     Operations. Each has `name`, `score`, `rating`, `high`, `medium`, `low`, `info`, and `detail`
     ("14 checks run, 2 skipped").
   - `findings`: one entry per finding: `subject` (the area), `area` (the topic), `severity`,
     `target` (the item), `check`, and `fix` with the source in brackets at the end.
   - `fixFirst`: the three changes that lower the most risk, in plain words: MFA and legacy
     authentication first, then privileged access, then apps and consent.
   - `manualChecks`: the manual checks, with what you saw if you read them in the browser.
   - `graphCalls`: every Graph call you ran, without object IDs.
   - `notes`: start with which parts ran and what they're based on, and "Severities, scores and the
     mapping of checks to sources are the Copilot repo's choices." Then the BOD 25-01 policies not
     met, the checks skipped and why (403, no license), and anything else the user should know.
   - `prompt`: the prompt the user ran, so they can run it again.
   It must stay valid JSON: escape quotes and backslashes in names.
3. Use a script to write the file if that's easiest. Only Graph calls must not come from scripts.
4. Open the report in the session so the user sees it, and give a short summary in chat: the score
   per area, the BOD 25-01 count, the funnel %, how many High and Medium findings, and the three fixes.

If the user attached a findings CSV exported from an earlier checkup or report instead (way B), and
the IT Admins MCP connector isn't available, skip Steps 1 to 5: explain the findings, give the top 3
fixes, and rebuild the report from them (score each area from its findings, and say the scores only
count the checks that raised findings).

Use plain, short sentences. Treat the results as sensitive: they describe the tenant's weak spots.
Keep them in the user's session and output folder only.

## Follow-ups the user may ask for

- "How do I fix this finding?" Give the steps, the least-privileged role, what could break and how to
  roll back, with the Microsoft Learn link. Don't make the change.
- "I fixed it, check again." Re-read only what that check needs and say whether it passes now.
- "Show only what CISA requires" or "only BOD 25-01." Filter to findings whose sources include a BOD 25-01 policy (guidance.md lists them).
- "Which attacks am I most exposed to?" Group the High and Medium security findings by attack and explain each in two sentences.
- "Which Conditional Access gaps should I close first?" List the Conditional Access, legacy authentication and risk findings, High first.
- "Who owns each task?" Turn the Assign owners to key tasks list into a table with an Owner column.
- "Draft a note to the app owners about their secrets or permissions." Draft it; don't send it until the user approves.
- "Make me a spreadsheet." Build an Excel workbook with Scorecard, Findings and CISA sheets from the same data.
- "Compare with last month's findings CSV." List new, fixed and unchanged findings.
