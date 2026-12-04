# What's New in Exchange Online in Microsoft 365 Copilot

Updated Dec 4, 2026

None of these steps have been tested in a tenant by this project.

**Recommendation:** a standard Copilot Studio agent, because Microsoft [documents its IT Admins MCP connection](https://learn.microsoft.com/graph/mcp-server/use-it-admins-mcp-server-copilot-studio). Agent Builder and Copilot Chat work only on posts you paste or attach, unless an enabled connector reads them.

## Steps

1. **Get the skill file.** From the [Cowork](../Cowork) folder run `.\New-CoworkPluginPackage.ps1 -SkillOnly`. It writes **whats-new-in-exchange-online.zip**.
2. **Follow the steps for your option**, using this folder's [agent-instructions.md](agent-instructions.md), that zip, and the name *What's New in Exchange Online*:
   - [Copilot Studio](../../What%27s%20New%20in%20Copilot/Microsoft%20365%20Copilot/readme.md#create-the-agent-in-copilot-studio)
   - [Agent Builder](../../What%27s%20New%20in%20Copilot/Microsoft%20365%20Copilot/readme.md#create-the-agent-in-agent-builder)
   - [Copilot Chat skill](../../What%27s%20New%20in%20Copilot/Microsoft%20365%20Copilot/readme.md#upload-the-skill-to-copilot-chat)
3. **Add the permission** to the agent's app: `New-McpAdminApp.ps1 -ApplicationId "<Application (client) ID>" -Solution WhatsNew`.
4. **Test** with *"What's new in Exchange Online and what do I need to do?"* and check the tool calls.

Ranked options, authentication, scale and licensing are in [What's New in Copilot](../../What%27s%20New%20in%20Copilot/Microsoft%20365%20Copilot/readme.md).
