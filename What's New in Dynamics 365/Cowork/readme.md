# What's New in Dynamics 365 in Copilot Cowork

Updated Dec 4, 2026

> Microsoft changes Cowork, plugins and these servers often. Test in your own tenant first.

## Short version

1. **Set up the app.** From this folder (needs Cloud Application Administrator or Application Administrator):

   ```powershell
   # New app
   & "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -Client Cowork -Solution WhatsNew -AppName "Whats New - Cowork"
   # Or reuse an app from another plugin in this repo
   & "..\..\MCP Admin Server Setup\New-McpAdminApp.ps1" -ApplicationId "<Application (client) ID>" -Solution WhatsNew
   ```

2. **Register the OAuth client** in the Teams Developer Portal, using the [table in What's New in Copilot](../../What%27s%20New%20in%20Copilot/Cowork/readme.md#2-register-the-oauth-client). One registration works for every What's New plugin.
3. **Build the plugin:**

   ```powershell
   .\New-CoworkPluginPackage.ps1 -ReferenceId "<OAuth client registration ID>"
   ```

4. **Upload WhatsNewInDynamics365-Cowork.zip:** Cowork > **Plugins > Add > Upload**, or for a group, admin center > **Agents > Tools > Registry > Upload**.
5. **Test:** *"List the 3 newest message center posts about Dynamics 365."* Then paste the prompt.

## The prompt

```text
What's new in Dynamics 365, and what do I need to do about it?

Look back 30 days in the message center and look ahead 2 months on the roadmap, Worldwide cloud.
Put admin actions first, with dates. List each feature once.

This is read-only. Don't change anything, don't mark posts read, and don't send any email or Teams
message. Give me the HTML report from the skill's template and a short summary in chat.
```

Follow-ups: *"Only Finance and Supply Chain Management."* *"Draft a note to the help desk."* *"Make a task list with owners and due dates."*

## Skill only

`.\New-CoworkPluginPackage.ps1 -SkillOnly` writes **whats-new-in-dynamics-365.zip** with `SKILL.md` at the root. The skill alone brings no connectors.

## Create your own skill or agent

See [Create your own skill in Cowork](../../What%27s%20New%20in%20Copilot/Cowork/readme.md#create-your-own-skill-in-cowork) and [Agents in Cowork](../../What%27s%20New%20in%20Copilot/Cowork/readme.md#agents-in-cowork).

## Privacy

The plugin collects nothing. Cowork reads the message center as the signed-in person and reads public release data. Results stay in that person's Cowork session and OneDrive.

## Terms

Provided as is, with no warranty. Test in your own tenant before relying on it. The Release Communications MCP server is covered by the [Microsoft APIs Terms of Use](https://learn.microsoft.com/microsoft-365/admin/manage/mrc-mcp).

## Sources

- [Customize Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-customize) and [Build plugins for Copilot Cowork](https://learn.microsoft.com/copilot/cowork/cowork-plugin-development)
- [Get started with the Microsoft MCP Server for IT Admins](https://learn.microsoft.com/graph/mcp-server/get-started)
