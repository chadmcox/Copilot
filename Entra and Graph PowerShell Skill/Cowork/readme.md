# Use the Entra and Graph PowerShell skill in Copilot Cowork

Ask Copilot Cowork for Entra ID or Microsoft Graph scripts. It writes them for you to run; it doesn't run them against your tenant.

## Set up: skill only

1. Build the skill zip: `.\New-CoworkPluginPackage.ps1 -SkillOnly`. It writes **entra-graph-powershell.zip**.
2. In Copilot Cowork, open **Plugins**, select the arrow next to **Add**, then **Upload**, and choose the zip.
3. Start a new task and ask for a script.

You can also upload [SKILL.md](plugin/skills/entra-graph-powershell/SKILL.md) by itself.

## Admin rollout (optional)

Run `.\New-CoworkPluginPackage.ps1` with no parameters. It writes **EntraGraphPowerShell-Cowork.zip**. Upload it in the **Microsoft 365 admin center > Agents > Tools > Registry** and scope it to specific users or groups.

## Privacy

The skill collects nothing and makes no calls to your tenant.

## Terms

Provided as is, with no warranty. Test in your own tenant before relying on it.

## Sources

- [Customize Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-customize#upload-a-skill-or-plugin)
