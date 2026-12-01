# Use the Copilot AI SME skill in Copilot Cowork

Ask **Microsoft Copilot Cowork** about Copilot, Cowork, Autopilot, Copilot Studio, agent governance, Copilot FinOps and AI security, and get answers checked against Microsoft Learn, the Copilot Roadmap and official blogs, with source tags, a status label and a confidence line.

Use GitHub Copilot in VS Code instead? The same skill works there. See [GitHub Copilot/readme.md](../GitHub%20Copilot/readme.md).

> Microsoft changes Cowork and plugins often, and parts are in preview. Test this in your own tenant first.

## Short version

1. Build the skill zip and upload it to Cowork (each person, about 2 minutes). There's no connector and no admin setup.
2. Ask a question, for example: *"Our Autopilot users say it stopped answering. What do I check?"*

It works from Microsoft Learn, the roadmap, official blogs and files you attach (cost exports, policy screenshots). It doesn't read your tenant: it writes the Graph GET call or script for you to run.

## Set up: skill only

1. Build the skill zip: `.\New-CoworkPluginPackage.ps1 -SkillOnly`. It writes **copilot-ai-sme.zip**, which holds one folder with SKILL.md and its references.
2. In Copilot Cowork, open **Customize > Skills**, select the arrow next to **Add**, then **Upload skill**, and choose the zip.
3. Start a new Cowork task and ask a Copilot question. The skill loads on its own.

> **"That archive has files outside the folder containing SKILL.md"** means you uploaded the plugin zip under Skills. The skills box only takes the `-SkillOnly` zip.

## Admin rollout (optional)

To hand it to a group from the admin center instead, run `.\New-CoworkPluginPackage.ps1` (no parameters). It writes **CopilotAiSme-Cowork.zip**. In the **Microsoft 365 admin center > Agents > Tools > Registry**, select **Upload**, choose the zip, and on **Scope users** pick **Specific users or groups**, such as your Copilot admins. It has no connector, so nothing else needs to be registered.

## Good questions to try

- *"How do I stop a group from using Cowork?"*
- *"Estimate monthly Copilot Credits for a Copilot Studio agent used by 500 unlicensed users."*
- *"Why doesn't the Azure invoice match Copilot Cost Management?"*
- *"Should this be a Cowork plugin or a Copilot Studio agent?"*
- *"What changed for Copilot Studio in the last 30 days?"*
- *"Map our Autopilot rollout to CISA's Careful Adoption of Agentic AI Services guidance."*
- *"Threat model our HR agent against the OWASP Agentic Top 10."*

## What's in this folder

| File | What it is |
| --- | --- |
| [plugin/manifest.json](plugin/manifest.json) | Plugin manifest for the admin rollout (the skill only, no connector) |
| [plugin/skills/copilot-ai-sme/SKILL.md](plugin/skills/copilot-ai-sme/SKILL.md) | The skill |
| [plugin/skills/copilot-ai-sme/references/](plugin/skills/copilot-ai-sme/references) | Area references, frameworks, threat model, gotchas, tests |
| [New-CoworkPluginPackage.ps1](New-CoworkPluginPackage.ps1) | Builds the skill-only zip, or the plugin zip for admin rollout |

## Privacy

The skill collects nothing and makes no calls to your tenant. The skill doesn't put tenant IDs, UPNs, contract prices or secrets in shareable output.

## Terms

Provided as is, with no warranty. Test in your own tenant before relying on it.

## Sources

- The skill's source list: [sources.md](plugin/skills/copilot-ai-sme/references/sources.md)
- [Build plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development) and [Manage plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-manage-plugins)
