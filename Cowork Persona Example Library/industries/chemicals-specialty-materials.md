# Chemicals & Specialty Materials

[Back to index](../README.md)

## Top 3 demos

Start a workshop with these.

1. **Shift Superintendent, recurring:** at every shift change, a turnover brief built from logs, open permits and lab results. → [jump](#4-frontline-supervisor)
2. **Product Stewardship & Regulatory Manager, hand-off:** a customer regulatory inquiry answered from the SDS system, registration status and past statements, with a draft reply. → [jump](#14-regulatoryproduct-stewardship-industry-specific)
3. **Reliability & Maintenance Technician, quick win:** "Which spare parts am I short for tomorrow's scheduled work?" → [jump](#8-field-servicerepair)

## How to read this page

Each persona has a **quick win**, a **hand-off** and a **recurring** ask. Quick wins and recurring asks are written as scheduled tasks; hand-offs run on demand. Systems marked *(confirm)* vary by company. Anything that sends, posts or schedules is a draft. Details: [How to use](../README.md#how-to-use).

**Why the two industry personas:** Product Stewardship & Regulatory Manager (SDS/REACH/TSCA obligations) and Production Scheduler (campaign scheduling drives process-plant economics).

## Personas at a glance

| # | Persona | Title |
|---|---|---|
| 1 | [Finance](#1-finance) | Site Controller |
| 2 | [HR](#2-hr) | Site HR Manager |
| 3 | [Frontline Worker](#3-frontline-worker) | Process Operator |
| 4 | [Frontline Supervisor](#4-frontline-supervisor) | Shift Superintendent |
| 5 | [Quality](#5-quality) | Quality Assurance Manager |
| 6 | [Supply Chain/Procurement](#6-supply-chainprocurement) | Feedstock Procurement Manager |
| 7 | [Safety/EHS](#7-safetyehs) | Process Safety Manager |
| 8 | [Field Service/Repair](#8-field-servicerepair) | Reliability & Maintenance Technician |
| 9 | [Sales/Marketing](#9-salesmarketing) | Technical Sales Manager |
| 10 | [Customer Service](#10-customer-service) | Customer Service Specialist |
| 11 | [Operations/Facilities](#11-operationsfacilities) | Site Operations Manager |
| 12 | [Engineering/R&D/Technology](#12-engineeringrdtechnology) | Process Engineer |
| 13 | [Executive](#13-executive) | Business Unit President |
| 14 | [Regulatory/Product Stewardship (industry-specific)](#14-regulatoryproduct-stewardship-industry-specific) | Product Stewardship & Regulatory Manager |
| 15 | [Production Planning (industry-specific)](#15-production-planning-industry-specific) | Production Scheduler |

## Personas and example asks

### 1. Finance

**Title:** Site Controller  
**Duty:** Manages site cost, inventory valuation, and month-end close.  
**Systems:** Power BI, ERP (confirm; e.g., SAP S/4HANA), costing tool (confirm)

- **Quick win:** "Every Friday at 3 PM, tell me what feedstock price and freight cost issues came up in email this week" → Excel workbook
- **Hand-off:** "Pull raw material and energy variance by product grade from the ERP, compare turnaround cost to budget, and draft the month-end margin commentary" → Word doc
- **Recurring:** "Before each close, list inventory adjustment questions from Teams with who's waiting" → scheduled digest

### 2. HR

**Title:** Site HR Manager  
**Duty:** Supports workforce planning, operator training, and labor relations.  
**Systems:** HRIS (confirm), learning management system (confirm)

- **Quick win:** "Every Monday at 7 AM, list which operator and technician reqs are open and how long" → Excel workbook
- **Hand-off:** "Gather turnaround overtime by unit, qualification gaps from supervisor emails and retirement risk, and prepare the workforce planning brief for the site leadership session" → Word doc
- **Recurring:** "On the 1st of each month, list training requirements due and draft the reminder to supervisors" → email draft

### 3. Frontline Worker

**Title:** Process Operator  
**Duty:** Operates reactors and units safely within operating limits.  
**Systems:** DCS/historian (confirm; e.g., PI System), LIMS (confirm)

- **Quick win:** "Every weekday at 6 AM, tell me what SOP and MOC changes affect my unit since my last shift" → Word doc (one page)
- **Hand-off:** "Pull my shift log, open alarms and today's batch schedule with the SOP steps into one page for the start of shift" → Word doc (one page)
- **Recurring:** "At the end of each shift, draft my log summary with upsets, alarms and handover items" → Word doc (one page)

Related example skill: [shift-handover-digest](../skills/shift-handover-digest.md)

### 4. Frontline Supervisor

**Title:** Shift Superintendent  
**Duty:** Directs unit operations, permits, and crew during shift.  
**Systems:** DCS/historian (confirm), permit-to-work system (confirm)

- **Quick win:** "Every Monday at 7 AM, list which work orders on critical equipment are still open" → Excel workbook
- **Hand-off:** "Pull two weeks of off-spec batches by unit, the lab results and the shift logs, find the common causes, and draft my weekly shift summary" → Word doc
- **Recurring:** "At every shift change, build the turnover brief from logs, open permits and lab results" → Word doc (one page)

Related example skill: [shift-handover-digest](../skills/shift-handover-digest.md)

### 5. Quality

**Title:** Quality Assurance Manager  
**Duty:** Owns product specs, CoAs, and customer quality complaints.  
**Systems:** LIMS (confirm), QMS (confirm)

- **Quick win:** "Every weekday at 6 AM, list batch release holds that are open" → Excel workbook
- **Hand-off:** "Trend out-of-spec results by grade and parameter, link them to open complaints, and draft the complaint response with root cause for [customer]" → Word doc + email draft
- **Recurring:** "Every Monday, list open complaints and deviations with age and owner" → scheduled digest

Related example skill: [customer-escalation-pack](../skills/customer-escalation-pack.md)

### 6. Supply Chain/Procurement

**Title:** Feedstock Procurement Manager  
**Duty:** Sources feedstocks, catalysts, and logistics at competitive cost.  
**Systems:** ERP (confirm), supplier portal (confirm)

- **Quick win:** "Every Monday at 7 AM, list which materials are below safe days of supply" → Excel workbook
- **Hand-off:** "Analyze feedstock price trends vs. contract formulas and supplier performance scores, and draft the negotiation brief for the catalyst contract" → Word doc
- **Recurring:** "Every Friday, summarize supplier delay and force majeure emails" → scheduled digest

Related example skill: [supplier-risk-tracker](../skills/supplier-risk-tracker.md)

### 7. Safety/EHS

**Title:** Process Safety Manager  
**Duty:** Leads PSM, environmental permits, and incident investigations.  
**Systems:** EHS system (confirm), PSM/MOC system (confirm)

- **Quick win:** "On the first business day of each month at 7 AM, list which PHA revalidations and permit reports are due in the next 90 days" → Excel workbook
- **Hand-off:** "Pull Tier 1/Tier 2 PSE trends, MOC closure times by unit and this quarter's investigations, and prepare the monthly PSM review" → PowerPoint deck
- **Recurring:** "Every Friday, gather the week's near misses and process safety events" → scheduled digest

Related example skill: [safety-incident-brief](../skills/safety-incident-brief.md)

### 8. Field Service/Repair

**Title:** Reliability & Maintenance Technician  
**Duty:** Maintains pumps, compressors, and instrumentation for reliability.  
**Systems:** CMMS/EAM (confirm; e.g., SAP PM/Maximo), historian (confirm)

- **Quick win:** "Every weekday at 3 PM, list which spare parts am I short for tomorrow's scheduled work" → Excel workbook
- **Hand-off:** "Pull repeat failures by equipment class from the CMMS, historian trends and past work order notes, and draft the bad-actor equipment report" → Word doc
- **Recurring:** "At the end of each shift, draft the handoff note to the next crew" → Word doc (one page)

Related example skill: [shift-handover-digest](../skills/shift-handover-digest.md)

### 9. Sales/Marketing

**Title:** Technical Sales Manager  
**Duty:** Grows specialty product sales with industrial customers.  
**Systems:** Dynamics 365, pricing tool (confirm)

- **Quick win:** "Every weekday at 7 AM, check my calendar for visits to [customer] today and prep me for each: volume, open samples and recent emails" → Word doc (one page)
- **Hand-off:** "Analyze volume and margin by customer and grade, compare win/loss on new applications, and draft the price increase letters for the top accounts" → email drafts
- **Recurring:** "Every Monday, list pending sample requests and trials with next steps" → scheduled digest

### 10. Customer Service

**Title:** Customer Service Specialist  
**Duty:** Manages orders, CoA requests, and delivery coordination.  
**Systems:** Dynamics 365, ERP order management (confirm)

- **Quick win:** "Every weekday at 3 PM, list which bulk shipments need documents for tomorrow" → Excel workbook
- **Hand-off:** "Pull this month's order change reasons and complaint handling times, and draft delay notices for customers affected by [unit] downtime" → Excel workbook + email drafts
- **Recurring:** "Every morning, summarize open order inquiries from the shared inbox" → scheduled digest

Related example skill: [customer-escalation-pack](../skills/customer-escalation-pack.md)

### 11. Operations/Facilities

**Title:** Site Operations Manager  
**Duty:** Leads safe, reliable, and profitable site operations.  
**Systems:** DCS/historian (confirm), ERP (confirm)

- **Quick win:** "Every weekday at 6 AM, give me the morning site brief" → Word doc (one page)
- **Hand-off:** "Pull unit utilization, bottlenecks and energy intensity by unit, add turnaround readiness actions, and prepare the monthly site review" → PowerPoint deck
- **Recurring:** "Every Monday, track turnaround readiness actions that are late" → scheduled digest

### 12. Engineering/R&D/Technology

**Title:** Process Engineer  
**Duty:** Optimizes unit performance, yields, and process changes.  
**Systems:** Historian (confirm), MOC system (confirm)

- **Quick win:** "Every Monday at 7 AM, list which MOCs are open and what actions are pending" → Excel workbook
- **Hand-off:** "Compare scale-up results with pilot data and yield vs. operating conditions from the historian, and draft the technical memo on the process change" → Word doc
- **Recurring:** "When new operating limits are approved, draft the update to operations" → email draft

### 13. Executive

**Title:** Business Unit President  
**Duty:** Owns BU strategy, portfolio, and financial performance.  
**Systems:** Power BI, ERP (confirm)

- **Quick win:** "Every Friday at 3 PM, list the top customer escalations this week" → Word doc (one page)
- **Hand-off:** "Analyze margin by product line against feedstock trends and BU performance vs. plan, and draft the board update on portfolio strategy" → PowerPoint deck
- **Recurring:** "Every Friday, send a digest of safety, operations and commercial headlines" → scheduled digest

### 14. Regulatory/Product Stewardship (industry-specific)

**Title:** Product Stewardship & Regulatory Manager  
**Duty:** Manages SDS, REACH/TSCA compliance, and customer regulatory inquiries.  
**Systems:** Regulatory/SDS system (confirm; e.g., SAP EHS), ERP (confirm)

- **Quick win:** "On the first business day of each month at 7 AM, list which SDS updates are due this quarter" → Excel workbook
- **Hand-off:** "For [customer]'s regulatory inquiry, check the SDS system, registration status by market and past statements, and draft the customer regulatory statement" → Word doc + email draft
- **Recurring:** "Every month, list substances affected by new regulations and draft the change brief for leadership" → Word doc

### 15. Production Planning (industry-specific)

**Title:** Production Scheduler  
**Duty:** Schedules campaigns and batches to balance demand and capacity.  
**Systems:** Scheduling/APS system (confirm), ERP (confirm)

- **Quick win:** "Every Monday at 7 AM, list which orders are at risk of late delivery" → Excel workbook
- **Hand-off:** "Analyze campaign changeover losses and plan vs. actual by unit, read today's schedule-change emails, and draft the weekly production plan" → Excel workbook + Word doc
- **Recurring:** "Every Monday, draft the planning meeting invite with the pre-read" → meeting invite draft

## Top 5 custom skills to build first

- **shift-turnover-brief** (Shift Superintendent; Process Operator): Gather logs, permits, lab results → summarize → produce Word brief. Start from [shift-handover-digest](../skills/shift-handover-digest.md).
- **psm-monthly-review** (Process Safety Manager; Site Operations Manager): Collect events and MOCs → trend → produce PowerPoint deck. Start from [safety-incident-brief](../skills/safety-incident-brief.md).
- **regulatory-inquiry-response** (Product Stewardship & Regulatory Manager; Customer Service Specialist): Gather inquiries → find substance data → draft response for approval.
- **bad-actor-equipment** (Reliability & Maintenance Technician; Process Engineer): Gather work orders → rank repeat failures → produce Excel and Word report.
- **customer-visit-prep** (Technical Sales Manager): Pull CRM, emails, complaints → summarize → produce Word brief.

## Top 5 connectors to demo

- **ERP (confirm)** (Site Controller; Feedstock Procurement Manager): Controller explains variance by grade without manual exports.
- **Historian (confirm)** (Process Engineer; Shift Superintendent): Engineer correlates yield with operating conditions.
- **LIMS (confirm)** (Quality Assurance Manager): QA trends off-spec results for a customer complaint.
- **CMMS/EAM (confirm)** (Reliability & Maintenance Technician): Technician builds a bad-actor list from work orders.
- **Regulatory/SDS system (confirm)** (Product Stewardship & Regulatory Manager): Steward drafts customer statements quickly.

## Business areas

- **Operations:** Site Operations Manager; Shift Superintendent; Process Operator; Production Scheduler
- **Safety, Quality & Regulatory:** Process Safety Manager; Quality Assurance Manager; Product Stewardship & Regulatory Manager
- **Maintenance & Engineering:** Reliability & Maintenance Technician; Process Engineer
- **Commercial:** Technical Sales Manager; Customer Service Specialist
- **Supply Chain:** Feedstock Procurement Manager
- **Corporate:** Site Controller; Site HR Manager; Business Unit President

## Confirm with each customer

- Which ERP, LIMS, historian, CMMS, and SDS systems are used
- OT/IT network restrictions on plant data
- Frontline device and license coverage
- Regulatory jurisdictions in scope
- Export control and confidentiality rules
- Dynamics 365 adoption in commercial teams
