# Business apps in Work IQ

Last verified: Tue Dec 1, 2026

How Dynamics 365 and Dataverse data reaches Copilot through Work IQ, what is supported, and what can read or write.

## What Work IQ is

Work IQ is Microsoft's context and intelligence layer for Copilot and agents. It reads:

- Mail and meetings (calendar)
- OneDrive and SharePoint files
- Teams messages
- People and organization data
- Planner plans
- Enterprise search results
- Copilot connector data

**Business Applications in Work IQ** (**GA**, Tue Nov 18, 2026) adds data and business processes from Dynamics 365 and Power Apps. It works in Copilot Chat, Agent Builder and Copilot Studio. Developers reach it through the Work IQ MCP server, the Work IQ CLI and the Dataverse Ask API.

## How Dataverse data gets in without a Copilot connector

| Question | Answer |
| --- | --- |
| Do I need a Copilot connector for Dynamics 365 or Power Apps? | No, for Dataverse-based apps. Work IQ reads the data where it lives. No copy or index sync |
| What does Work IQ use to understand the data? | A semantic model it generates from the app's existing views, forms and relationships. Makers can fine-tune it |
| How do I teach it business rules? | Business skills. These are written instructions for a business process that agents reuse |
| Does it give anyone new access? | No. Existing Dataverse security roles and app permissions still decide what each user or agent can see |
| What happened to "Dataverse intelligence (preview)"? | It was folded in. The old setting is now the **Work IQ** setting in the Power Platform admin center |

Copilot connectors still matter for sources that are not in Dataverse. Work IQ also reads connector data, and the existing allow and block controls for connectors apply there.

## Supported apps

| System of record | Status | Notes |
| --- | --- | --- |
| Dynamics 365 Sales | **GA** | Sales MCP tools through Work IQ |
| Dynamics 365 Customer Service | **GA** | Customer Service MCP tools through Work IQ |
| Custom model-driven Power Apps | **GA** | Uses the app's tables, forms and views |
| Dynamics 365 ERP (finance and operations) | **PREVIEW** | Through the Dynamics 365 ERP MCP server. Not available as MCP tools in Copilot Chat |
| Dynamics 365 Business Central | Not listed | Not in Microsoft's supported list. Plan on a connector or another integration |

> [!NOTE]
> Business Central: absence from the Learn table is not a statement that it will never work. Say "not listed" to customers, not "not supported".

## Where you can use it

| Experience | Status | What it does |
| --- | --- | --- |
| Copilot Chat | **GA** | Ask, summarize and analyze business data. Read-focused. Answers link back to source records |
| Agent Builder | **GA** | Add Dynamics 365 and Power Apps data as a knowledge source for an agent |
| Copilot Studio agents | **GA** | Work IQ comes with new agents built on the Microsoft Copilot harness. Agents can update records within each user's permissions |
| Copilot Cowork, Business Applications plugin | **PREVIEW** | Business context plus governed actions in Dynamics 365 and Power Apps |
| Work IQ MCP server, CLI | **GA** | Lets coding agents and other MCP clients discover, reason over and act on business data |
| Dataverse Ask API | **GA** | Application code gets an answer grounded in a Dataverse semantic model, with source links |

## Read vs. write

| Path | Read | Write | Notes |
| --- | --- | --- | --- |
| Copilot Chat | Yes | Not the focus | Query, synthesize, analyze |
| Copilot Studio agents | Yes | Yes | Within each user's permissions. Business skills can require approvals before a write |
| Cowork Business Applications plugin (**PREVIEW**) | Yes | Yes, governed | Context plus governed actions |
| Work IQ MCP tools | Yes | Yes, but blocked by default | See below |

**Work IQ MCP writes.** The tool catalog includes create, update, delete and action tools. Microsoft's policy layer **blocks all changes by default**. An admin has to allow supported write scenarios in the Microsoft 365 admin center (**Agents** > **Tools** > **Work IQ MCP** > **Policy**). Plan for read-only first.

> [!NOTE]
> Verify: Learn documents two defaults. The Work IQ MCP tool reference and policy pages say changes are blocked by default. The Copilot Studio page for Work IQ says write operations are on by default, subject to permissions and policy. Test in your tenant before you promise either behavior.

**Business skills** can require approval before a record is changed. Use them for any write that touches money, customers or orders.

**No retrieval-only mode.** Work IQ MCP always generates a response. It has no setting that returns raw records only. If you need exact, repeatable reads or bulk writes, use the source API or the Dataverse MCP server instead.

**`retrieve` does not cover Dataverse.** The preview `retrieve` tool searches Microsoft 365 data and connector sources. Microsoft lists Dataverse as a roadmap source, not a supported one. Business data comes back through `ask`.

## Choose the right connection

| Need | Use |
| --- | --- |
| People need business answers inside Microsoft 365 | Copilot Chat or Cowork. Admin audience set in the Microsoft 365 admin center |
| A coding agent needs Microsoft 365 and business context in one server | Work IQ MCP. See [GitHub Copilot](mcp-github-copilot.md) and [Claude](mcp-claude.md) |
| An agent needs direct, per-environment Dataverse tools, without the wider Work IQ context | Dataverse MCP server |
| Application code needs an answer from a chosen semantic model | Dataverse Ask API |
| A coding agent is building a Dataverse solution | Dataverse plugin for coding agents. Development help, not end-user grounding |

## What admins must turn on

Three switches have to line up before any Dynamics 365 data appears. Full steps are in the [admin setup checklist](admin-setup-checklist.md).

1. Microsoft 365 admin center: **Business Applications in Work IQ available to Copilot** includes the user.
2. Power Platform admin center: **Work IQ** and **Dataverse search** are on for the environment.
3. Power Apps: **Enable Microsoft 365 Copilot in model-driven apps** is on for each app, then saved and published.

The user also needs a Dataverse security role that can read the data.

## References

- [Business Applications in Work IQ overview](https://learn.microsoft.com/en-us/power-apps/maker/data-platform/business-applications-work-iq)
- [Business Applications in Work IQ documentation](https://learn.microsoft.com/en-us/power-platform/business-applications-work-iq/)
- [Administration overview](https://learn.microsoft.com/en-us/power-platform/admin/business-applications-work-iq/)
- [Quickstart: set up for a pilot](https://learn.microsoft.com/en-us/power-platform/admin/business-applications-work-iq/quickstart)
- [Dynamics 365 ERP in Work IQ (preview)](https://learn.microsoft.com/en-us/dynamics365/fin-ops-core/dev-itpro/copilot/erp-in-work-iq)
- [Work IQ MCP tool reference](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/mcp/tool-reference)
- [Policy governance for Work IQ MCP](https://learn.microsoft.com/en-us/microsoft-365/copilot/extensibility/work-iq/mcp/policy-governance-mcp)
- [Work IQ in Copilot Studio](https://learn.microsoft.com/en-us/microsoft-copilot-studio/agents-experience/add-work-iq)
- [Business Applications in Work IQ is generally available (Dynamics 365 blog)](https://www.microsoft.com/en-us/dynamics-365/blog/it-professional/2026/11/18/business-applications-work-iq-generally-available/)
- [Work IQ: the context layer you already have (Copilot Studio community blog)](https://microsoft.github.io/mcscatblog/posts/work-iq-context-layer-you-already-have/)
