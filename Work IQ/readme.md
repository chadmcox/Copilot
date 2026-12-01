# Work IQ

Last verified: Tue Dec 1, 2026

A guide for Microsoft 365 and Power Platform admins and makers. It explains what Work IQ is, how it brings Dynamics 365 and Dataverse data into Copilot without a Copilot connector, every admin setting you have to configure, and how to connect the Work IQ MCP server to GitHub Copilot and Claude.

## Start here

| # | Page | What it covers | Who needs it |
| --- | --- | --- | --- |
| 1 | [Business apps in Work IQ](business-apps-d365.md) | What Work IQ is, how Dynamics 365 and Dataverse data reaches Copilot, supported apps, read vs. write | Everyone |
| 2 | [Admin setup checklist](admin-setup-checklist.md) | Every setting, by admin center and role, plus billing and troubleshooting | AI, Power Platform and Entra admins |
| 3 | [MCP setup: GitHub Copilot](mcp-github-copilot.md) | Work IQ MCP in the Copilot CLI and VS Code | Developers, makers |
| 4 | [MCP setup: Claude](mcp-claude.md) | Work IQ MCP in Claude Code and Claude Desktop, with the data-boundary warning | Developers, makers, security reviewers |
| | [examples](examples/) | Sample MCP config files. Placeholders only | Developers |

Do the pages in order. Page 2 must be done before pages 3 and 4 work.

## What Work IQ is, in four lines

- Work IQ is Microsoft's context layer for Copilot and agents. It reads mail, meetings, files, Teams messages, people data, Planner, enterprise search and Copilot connector data.
- **Business Applications in Work IQ** adds Dynamics 365 and Power Apps (Dataverse) data and processes. It reached general availability (GA) on Tue Nov 18, 2026.
- It does not need a Copilot connector for Dataverse-based apps. The data stays in Dataverse.
- Turning it on never widens access. Users and agents see only what their existing permissions already allow.

## Status labels used in this guide

| Label | Meaning |
| --- | --- |
| **GA** | Generally available. Supported for production |
| **PREVIEW** | Preview. No service-level agreement. Microsoft can change or remove it |
| **Verify** | Could not be confirmed in Microsoft documentation on the date above. Check before you give it to a customer |

## Customer safety notes

- Nothing here contains tenant IDs, secrets or customer names. Placeholders look like `{tenant-id}`.
- Work IQ MCP can send Microsoft 365 data to a non-Microsoft AI client. Read the [security callout](mcp-claude.md#security-read-this-first) before you connect Claude.

## References

- [Business Applications in Work IQ documentation (Power Platform)](https://learn.microsoft.com/en-us/power-platform/business-applications-work-iq/)
- [Business Applications in Work IQ administration](https://learn.microsoft.com/en-us/power-platform/admin/business-applications-work-iq/)
- [Work IQ overview](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/)
- [Business Applications in Work IQ is generally available (Dynamics 365 blog, Nov 18, 2026)](https://www.microsoft.com/en-us/dynamics-365/blog/it-professional/2026/11/18/business-applications-work-iq-generally-available/)

Each page has its own References section.
