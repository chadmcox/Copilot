# Use the Entra ID SME skill in Copilot Cowork

Ask **Microsoft Copilot Cowork** Entra ID questions and get answers checked against Microsoft Learn and the Microsoft Graph API reference, with source tags and a confidence line.

Use GitHub Copilot in VS Code instead? The same skill works there. See [GitHub Copilot/readme.md](../GitHub%20Copilot/readme.md).

> Microsoft changes Cowork and plugins often, and parts are in preview. Test this in your own tenant first.

## Short version

1. Build the skill zip and upload it to Cowork (each person, about 2 minutes). There's no connector and no admin setup.
2. Ask a question, for example: *"We're still on the legacy ID Protection user risk policy. What now?"*

It works from Microsoft Learn, the Graph API reference and files you attach (CA policy JSON, sign-in exports). It doesn't read your tenant: it writes the Graph GET call, KQL or PowerShell for you to run.

## Set up: skill only

1. Build the skill zip: `.\New-CoworkPluginPackage.ps1 -SkillOnly`. It writes **entra-id-sme.zip**, which holds one folder with SKILL.md and its references.
2. In Copilot Cowork, open **Customize > Skills**, select the arrow next to **Add**, then **Upload skill**, and choose the zip.
3. Start a new Cowork task and ask an Entra ID question. The skill loads on its own.

> **"That archive has files outside the folder containing SKILL.md"** means you uploaded the plugin zip under Skills. The skills box only takes the `-SkillOnly` zip.

## Admin rollout (optional)

To hand it to a group from the admin center instead, run `.\New-CoworkPluginPackage.ps1` (no parameters). It writes **EntraIdSme-Cowork.zip**. In the **Microsoft 365 admin center > Agents > Tools > Registry**, select **Upload**, choose the zip, and on **Scope users** pick **Specific users or groups**. It has no connector, so nothing else needs to be registered.

## Good questions to try

- *"Can I require token protection for guests in Conditional Access?"*
- *"Review this CA policy JSON for gaps against CISA SCuBA."* (attach the export)
- *"Map CMMC IA.L2-3.5.3 to Entra configuration."*
- *"Design cross-tenant access for two subsidiaries sharing Teams."*
- *"Write a read-only KQL query that finds device code flow sign-ins."*
- *"Where do I turn off SMS for MFA?"*

## What's in this folder

| File | What it is |
| --- | --- |
| [plugin/manifest.json](plugin/manifest.json) | Plugin manifest for the admin rollout (the skill only, no connector) |
| [plugin/skills/entra-id-sme/SKILL.md](plugin/skills/entra-id-sme/SKILL.md) | The skill: anti-hallucination rules, verification workflow, modes, output format, change safety |
| [plugin/skills/entra-id-sme/references/](plugin/skills/entra-id-sme/references) | Per-area pointers, author wiki guidance, script and KQL index, gotchas, test prompts |
| [New-CoworkPluginPackage.ps1](New-CoworkPluginPackage.ps1) | Builds the skill-only zip, or the plugin zip for admin rollout |

## Privacy

The skill collects nothing and makes no calls to your tenant. The skill doesn't put tenant IDs, UPNs, object IDs or secrets in shareable output.

## Terms

Provided as is, with no warranty. Test in your own tenant before relying on it.

## Sources

- The skill's source list: [sources.md](plugin/skills/entra-id-sme/references/sources.md)
- [Build plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development) and [Manage plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-manage-plugins)
