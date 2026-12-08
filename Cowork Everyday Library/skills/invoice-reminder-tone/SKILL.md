---
name: invoice-reminder-tone
description: Use when I ask for reminders on overdue invoices. Writes polite first, second and final reminders as drafts.
---

# Invoice reminder tone

## Inputs
- List of overdue invoices (Excel or mail)
- Payment terms and contact for questions

## Steps
1. Group invoices by days overdue: 1 to 14, 15 to 30, over 30.
2. Draft one reminder per customer, with the invoice number, amount and due date.
3. Tone: polite for the first, firm and clear for the second, direct for the final. Never threaten.
4. Add a link or note on how to pay and who to contact.
5. Save as drafts and list who got which.

## Rules
- Never send.
- Skip customers with an open dispute and list them separately.
- Cite sources. Mark anything inferred as "to confirm".
- Cowork asks for approval before it sends or schedules. Keep that on.
