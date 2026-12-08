# Cowork Everyday Library

50 example prompts and 50 example skills for Microsoft 365 Copilot Cowork that fit almost any role. Plain Markdown. Nothing to install: copy a prompt into Cowork, or upload a skill file.

These are templates from general knowledge, not company data. Replace anything in [brackets] with your own details, and try a prompt by hand once before you schedule it.

## How to use

1. **Start with the Start stage.** Email, calendar and meetings give the fastest first win.
2. **Copy a prompt** from `prompts/` into Cowork. Replace the [brackets].
3. **Schedule the ones that repeat.** Scheduled tasks are where most people see the most use. Run it by hand first, adjust it, then ask Cowork to repeat it.
4. **Add a skill** when you find yourself explaining the same thing twice, like your email voice or your report layout. See "Add a skill" below.
5. **Graduate** to research and reporting once the daily jobs work.

Anything that sends, posts or schedules is a draft for your approval. Keep that on.

## Prompts

### Start

Everyday email, calendar and meeting jobs. Begin here.

| Prompt | Category | Runs |
| --- | --- | --- |
| [Morning briefing](prompts/morning-briefing.md) | Briefing | Weekdays 7:30 AM |
| [Inbox triage](prompts/inbox-triage.md) | Triage | On demand |
| [Customer meeting prep](prompts/meeting-prep.md) | Meetings | On demand |
| [Meeting recap](prompts/meeting-recap.md) | Meetings | On demand |
| [Calendar cleanup](prompts/calendar-cleanup.md) | Triage | On demand |
| [Customer follow-up](prompts/customer-follow-up.md) | Sales | On demand |
| [End-of-day wrap](prompts/end-of-day-wrap.md) | Briefing | Weekdays 5:00 PM |
| [Friday client digest](prompts/friday-client-digest.md) | Sales | Fridays 4:00 PM |
| [Vendor inbox triage](prompts/vendor-inbox-triage.md) | Ops | Every 2 hours, business hours |
| [Overdue invoice reminders](prompts/overdue-invoice-reminders.md) | Finance | Every morning |
| [Support ticket triage](prompts/support-ticket-triage.md) | Triage | On demand |
| [Catch-up after time away](prompts/catch-up-after-time-away.md) | Briefing | On demand |
| [Out-of-office handover](prompts/out-of-office-handover.md) | Ops | On demand |
| [New-hire welcome sequence](prompts/new-hire-sequence.md) | HR | On demand |
| [Weekly campaign analysis](prompts/campaign-analysis.md) | Marketing | Fridays |
| [Postmortem draft](prompts/postmortem-draft.md) | Engineering | On demand |
| [Personal voice skill](prompts/personal-voice-skill.md) | Skills | On demand |
| [Event prep](prompts/event-prep.md) | Marketing | On demand |

### Build

Recurring reports, follow-ups and tracking that run on a schedule or span several sources.

| Prompt | Category | Runs |
| --- | --- | --- |
| [Expense report from receipts](prompts/expense-report.md) | Finance | On demand |
| [Pre-call research](prompts/pre-call-research.md) | Sales | On demand |
| [Monday pipeline digest](prompts/pipeline-digest.md) | Sales | Mondays 7:00 AM |
| [File reconciliation](prompts/reconciliation.md) | Finance | On demand |
| [Data cleanup](prompts/data-cleanup.md) | Ops | On demand |
| [Contract review against a playbook](prompts/contract-review.md) | Ops | On demand |
| [Proposal or RFP draft](prompts/rfp-draft.md) | Sales | On demand |
| [Onboarding checklist from SOPs](prompts/onboarding-checklist.md) | HR | On demand |
| [Weekly LinkedIn drafts](prompts/social-drafts.md) | Marketing | Mondays |
| [Weekly content ideas](prompts/content-ideas.md) | Marketing | Sundays 8:00 PM |
| [Campaign brief from rough notes](prompts/campaign-brief.md) | Marketing | On demand |
| [Churn risk alerts](prompts/churn-risk-alerts.md) | Sales | Mondays |
| [Reorder alerts](prompts/reorder-alerts.md) | Ops | Every day 6:00 AM |
| [Budget variance commentary](prompts/variance-commentary.md) | Finance | On demand |
| [File organization](prompts/file-organization.md) | Ops | On demand |
| [Transcript to requirements doc](prompts/transcript-to-spec.md) | Engineering | On demand |
| [Call-notes analysis](prompts/call-notes-analysis.md) | Sales | On demand |
| [Pull request summary](prompts/code-review-summary.md) | Engineering | On demand |
| [Brand guidelines skill](prompts/brand-guidelines-skill.md) | Skills | On demand |
| [Knowledge base article](prompts/kb-article.md) | Engineering | On demand |
| [Applying review comments](prompts/applying-review-comments.md) | Ops | On demand |
| [Pricing scenario modeling](prompts/pricing-scenario.md) | Finance | On demand |
| [End-of-day time tracking](prompts/time-tracking.md) | Finance | Weekdays 5:30 PM |

### Graduate

Research, analysis and reporting across many sources.

| Prompt | Category | Runs |
| --- | --- | --- |
| [Weekly status report](prompts/weekly-status-report.md) | Reporting | Fridays 2:00 PM |
| [Weekly competitor scan](prompts/competitor-scan.md) | Research | Mondays 8:00 AM |
| [Account research package](prompts/account-research.md) | Research | On demand |
| [Research synthesis brief](prompts/research-synthesis.md) | Research | On demand |
| [Readout deck](prompts/readout-deck.md) | Reporting | On demand |
| [Steering committee pack](prompts/board-pack.md) | Reporting | On demand |
| [Project dashboard](prompts/project-dashboard.md) | Reporting | On demand |
| [Topic synthesis](prompts/topic-synthesis.md) | Research | On demand |
| [Monday KPI update](prompts/kpi-update.md) | Reporting | Mondays 10:00 AM |

## Skills

Each skill is a `SKILL.md` file with a name and description in the frontmatter, then Inputs, Steps and Rules. Skills marked "edit this" end with a short section for your own details (your greeting, your key people, your column order). Fill it in before you upload.

| Skill | What it does |
| --- | --- |
| [Email reply voice](skills/email-reply-voice/SKILL.md) | Teaches Cowork how you write: greeting, length, sign-off and words you avoid, so every reply it drafts sounds like you. |
| [Inbox triage rules](skills/inbox-triage-rules/SKILL.md) | Sets the buckets and rules for sorting mail: what counts as urgent, who always gets a reply, and what is only FYI. |
| [Meeting recap format](skills/meeting-recap-format/SKILL.md) | Fixes one layout for meeting notes: decisions, owners, due dates and open questions, built from the Teams transcript. |
| [Weekly status report format](skills/weekly-status-report-format/SKILL.md) | Defines your status report sections and tone, so each weekly draft from Outlook, Teams and OneDrive looks the same. |
| [Meeting prep brief](skills/meeting-prep-brief/SKILL.md) | Describes what a good pre-meeting brief holds: attendees, last contact, open items and three suggested questions. |
| [Calendar rules](skills/calendar-rules/SKILL.md) | Records your calendar preferences: focus hours, meeting-free days, buffer time and which meetings can be declined or moved. |
| [House style for Word documents](skills/house-style-for-word-documents/SKILL.md) | Saves your fonts, headings, tone and standard sections once, so documents Cowork drafts in Word follow them. |
| [Draft, don't send](skills/draft-dont-send/SKILL.md) | A standing rule that Cowork drafts every message and event for your review and never sends or accepts without you. |
| [Follow-up tracker](skills/follow-up-tracker/SKILL.md) | Teaches Cowork to find promises made in mail and meetings, note who owes what by when, and draft the nudge. |
| [Morning briefing layout](skills/morning-briefing-layout/SKILL.md) | Sets the order and length of your daily briefing: meetings, prep needed, mail needing a reply and Teams mentions. |
| [Customer email templates](skills/customer-email-templates/SKILL.md) | Stores your standard customer emails, such as intro, follow-up, escalation and thank-you, for Cowork to adapt. |
| [Out-of-office handover](skills/out-of-office-handover/SKILL.md) | Lists what a handover note must cover: open items, contacts, deadlines and where files live in OneDrive or SharePoint. |
| [Catch-up after time away](skills/catch-up-after-time-away/SKILL.md) | Sets how to summarize what you missed in mail and Teams: top five items, decisions made, and what needs you first. |
| [Teams chat summary rules](skills/teams-chat-summary-rules/SKILL.md) | Defines how to condense long Teams threads into decision, open questions and next step. |
| [Action item extraction](skills/action-item-extraction/SKILL.md) | Teaches Cowork to pull action items from notes, mail and transcripts, with owner and date, and flag items with neither. |
| [Excel report formatting](skills/excel-report-formatting/SKILL.md) | Saves your column order, number formats, header style and chart choices for reports built in Excel. |
| [Variance commentary](skills/variance-commentary/SKILL.md) | Explains how to write the short note beside a number that moved: what changed, why, and what happens next. |
| [PowerPoint deck structure](skills/powerpoint-deck-structure/SKILL.md) | Fixes a slide order for readouts: summary first, then evidence, risks and asks, with a limit on words per slide. |
| [Research brief format](skills/research-brief-format/SKILL.md) | Sets how research is written up: question, sources with links, findings, confidence and gaps. |
| [Source citation rules](skills/source-citation-rules/SKILL.md) | Requires every claim to carry a link or file name, and to say plainly when it could not be verified. |
| [Account research brief](skills/account-research-brief/SKILL.md) | Defines the account brief: business summary, recent news, key contacts, open opportunities and risks. |
| [Proposal and RFP answers](skills/proposal-and-rfp-answers/SKILL.md) | Keeps your approved language for common proposal sections so drafts reuse it and mark anything new for review. |
| [Contract review checklist](skills/contract-review-checklist/SKILL.md) | Lists the clauses to check, such as term, renewal, liability and data terms, and flags anything unusual for a person. |
| [Customer follow-up cadence](skills/customer-follow-up-cadence/SKILL.md) | Sets when to follow up after a meeting or quote, and the tone of each touch. |
| [Invoice reminder tone](skills/invoice-reminder-tone/SKILL.md) | Sets polite wording for first, second and final reminders on overdue invoices, always as drafts. |
| [Project status dashboard](skills/project-status-dashboard/SKILL.md) | Defines the fields for a project status view: owner, stage, risks, next milestone and last update. |
| [Risk and issue log](skills/risk-and-issue-log/SKILL.md) | Teaches Cowork to keep a running log of risks and issues, each with owner, impact and next step. |
| [Decision log](skills/decision-log/SKILL.md) | Records each decision with date, who decided, the reason and links to the source thread or meeting. |
| [Knowledge article format](skills/knowledge-article-format/SKILL.md) | Sets a standard layout for how-to and support articles: problem, steps, expected result and who to ask. |
| [Onboarding checklist](skills/onboarding-checklist/SKILL.md) | Defines a new-hire or new-customer checklist with dates and owners, ready to adapt for each person. |
| [Weekly planning](skills/weekly-planning/SKILL.md) | Teaches Cowork to draft your week from calendar, open tasks and deadlines, with focus blocks proposed but not booked. |
| [Document review comments](skills/document-review-comments/SKILL.md) | Defines how to apply and summarize review comments in Word: accept clear fixes, list conflicts for you. |
| [Brand voice guide](skills/brand-voice-guide/SKILL.md) | Saves tone words, phrases to use and avoid, and example sentences, so marketing drafts stay on brand. |
| [Social post drafts](skills/social-post-drafts/SKILL.md) | Sets your length, format and hashtag rules so Cowork drafts posts for your review and never publishes. |
| [Newsletter format](skills/newsletter-format/SKILL.md) | Fixes the sections, length and sign-off of a recurring newsletter built from your notes and files. |
| [Campaign brief template](skills/campaign-brief-template/SKILL.md) | Defines goal, audience, message, channels, dates and success measure for each campaign brief. |
| [Meeting agenda builder](skills/meeting-agenda-builder/SKILL.md) | Sets how to draft an agenda from the topic and attendees: purpose, timed items and expected outcomes. |
| [One-on-one notes](skills/one-on-one-notes/SKILL.md) | Keeps a running page per person: topics, feedback, commitments and what to raise next time. |
| [Travel plan and itinerary](skills/travel-plan-and-itinerary/SKILL.md) | Collects flights, hotels and meetings from mail and calendar into one itinerary draft with gaps highlighted. |
| [Expense report prep](skills/expense-report-prep/SKILL.md) | Teaches Cowork to gather receipts from mail and files, group them by category and flag missing ones. |
| [Time entry summary](skills/time-entry-summary/SKILL.md) | Builds a draft time summary from calendar and sent mail, grouped by customer or project, for you to correct. |
| [Customer escalation summary](skills/customer-escalation-summary/SKILL.md) | Defines a one-page escalation summary: what happened, impact, actions taken, owner and next update time. |
| [Incident postmortem draft](skills/incident-postmortem-draft/SKILL.md) | Sets postmortem sections: timeline, cause, impact, what worked, and follow-ups with owners. |
| [Board and leadership pack](skills/board-and-leadership-pack/SKILL.md) | Defines the order and level of detail for leadership packs: headline, numbers, risks, decisions needed. |
| [KPI update](skills/kpi-update/SKILL.md) | Sets the layout of a recurring KPI update: target, actual, trend and one line of commentary each. |
| [Data cleanup rules](skills/data-cleanup-rules/SKILL.md) | Lists how to tidy a sheet: trim spaces, fix dates, flag duplicates, and list changes instead of overwriting. |
| [File naming and folders](skills/file-naming-and-folders/SKILL.md) | Saves your naming pattern and folder layout so Cowork proposes moves in OneDrive or SharePoint for approval. |
| [Vendor comparison](skills/vendor-comparison/SKILL.md) | Sets a standard table for comparing vendors or options: needs, cost, risks and a recommendation with reasons. |
| [Event and workshop plan](skills/event-and-workshop-plan/SKILL.md) | Defines what an event plan covers: goal, agenda, roles, materials, invites and follow-up. |
| [Customer meeting notes to CRM update](skills/customer-meeting-notes-to-crm-update/SKILL.md) | Turns meeting notes into a short update for your sales record, shown to you first before anything is saved. |

### Add a skill

Per [Microsoft Learn: Use Copilot Cowork](https://learn.microsoft.com/copilot/cowork/use-cowork#cowork-skills), pick one:

- **Upload:** Customize > Skills > Add > Upload skill. Choose the `SKILL.md` file, or a `.zip` with `SKILL.md` at its top level. Only upload skills you trust.
- **OneDrive:** copy the skill's folder to `/Documents/Cowork/skills/` in your OneDrive. Cowork finds it at the start of the next session.
- **Chat:** ask Cowork to help you create a skill and paste the text in.

You can have up to 50 custom skills. Custom skills are not supported in Cowork on mobile. A skill guides behavior; it doesn't grant access or enforce rules.

## Daily posts

A prompt and a skill from this library are posted each weekday at [Copilot & Agent Watch](https://chadmcox.github.io/Second-Brain/).

## Caveats

- Check current Cowork capabilities before you rely on a prompt. Connectors and plugins may be needed for apps outside Microsoft 365; each prompt lists its prerequisites.
- Personal views, not my employer's.
