---
name: inbox-triage-rules
description: Use when I ask you to sort, triage or clear my inbox, or on a scheduled inbox sweep. Buckets unread mail by urgency and drafts replies for the urgent ones. Triggers: "triage my inbox", "what needs a reply".
---

# Inbox triage rules

## Inputs
- Time window (default: last 24 hours)
- Key people whose mail is always urgent
- My manager's name for escalations

## Steps
1. List unread mail in the window from my inbox.
2. Put each message in one bucket: Reply today, This week, FYI or Escalate. Mail from a key person, or one with a deadline within 48 hours, is Reply today.
3. For each Reply today item, draft a two to three sentence reply in my voice (use the email-reply-voice skill if present).
4. Return a table: sender, subject, bucket, one-line reason, link to the message.
5. Flag newsletters and automated mail separately. Do not touch them.

## Rules
- Never send, delete, archive or move mail.
- If a message fits two buckets, pick the more urgent and say why.
- Cite sources. Mark anything inferred as "to confirm".
- Cowork asks for approval before it sends or schedules. Keep that on.
