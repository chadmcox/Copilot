# Merge and action rules

These are this project's choices, not Microsoft's.

## 1. One item per feature

1. For each kept post, list its Roadmap IDs (from `RoadmapIds` and from roadmap links in the body).
2. Posts that share a Roadmap ID go in the same item, with all their IDs. This chains: if post A has
   ID 1, post B has IDs 1 and 2, and roadmap entry 2 exists, that is one item.
3. A roadmap entry whose ID is in an item merges into it. It never becomes a second item.
4. A post with no Roadmap ID: join a roadmap entry only when title, product and month clearly
   describe the same feature, and set `match` to `title`. If unsure, keep two items and write
   "Possible duplicate of Roadmap {id}" in `conflict` on the post's item.
5. The same feature announced separately for platforms or clouds may be one item. Say which differ.
6. Roadmap entries left over become items with bucket `roadmapOnly`.
7. Azure Updates entries have their own IDs, not Roadmap IDs. Put one in an item's `azure` list only
   when title and product clearly describe the same change. Otherwise it is its own item.
8. An Azure Updates entry with no message center post: `match` is `azureOnly`. Bucket `roadmapOnly`,
   except a retirement, which is `check` with `conflict` set to "Azure Updates retirement {month year}.
   No message center post found. Check whether you use it." Leave `action` and `actBy` empty.
9. Microsoft Learn entries: a Roadmap link in the entry (`searchterms=` or `featureid=` and digits) puts
   it in that item. If no item has that ID, it is its own item with the ID in `roadmap`. With no link, join only when title and product clearly describe the same change. Add the
   page address to the item's `learn` list. One Learn entry belongs to one item.
10. A Learn entry with no message center post, roadmap entry or Azure update: `match` is `learnOnly`.
    Bucket `roadmapOnly`, except a retirement, deprecation, breaking change or change that turns on by
    default, which is `check` with `conflict` set to "Microsoft Learn: {what} {date}. No message center
    post found. Check whether it applies to you." Leave `action` and `actBy` empty.
11. Learn entries: `title` as on the page without the preview or general availability prefix, `status`
    "Preview" or "Generally available" when the page says, `month` from the heading.

## 2. Which source wins

| Field | Take it from |
| --- | --- |
| Title | Roadmap if linked, otherwise the post. Drop "(Updated)" |
| Summary | One of the two, whichever says more. One or two plain sentences |
| Timing for this tenant | Message center body. Roadmap month only when there is no post |
| Status, cloud, platforms | Roadmap |
| Admin action | Message center body only |
| Deadline (`actBy`) | `actionRequiredByDateTime`, or a "by" date, retirement date or enforcement date in the body |

- **Several posts on one feature:** the one changed most recently wins. Keep all MC IDs.
- **Dates differ** between the post and the roadmap (different month, or the roadmap says Launched and
  the post says it is still to come): show both in `conflict`, for example "Roadmap says Launched,
  July 2026. MC says December 2026." Plan from the message center date, and say so.
- **One post, several features:** still one item, listing all its Roadmap IDs. If the features have
  different actions or dates, say each one in `action` and `timing`, and use the soonest `actBy`.

## 3. Action buckets

Find the action text in the body. The heading varies: "Action required", "Action required and
recommendations", "Action Required/Recommendations", "What action do I need to take?", "What you can
do to prepare", "Admin action required". Read the whole post: a step can sit outside that section.

| Bucket | Use when |
| --- | --- |
| `actByDate` | The admin must do or decide something **and** there is a date it has to be done by |
| `actBeforeRollout` | The admin should do or decide something before it arrives, with no hard date: turn on or off, choose a default-on setting, review who or what is allowed, update apps or devices, move or export data |
| `check` | The post contradicts itself, the date has passed, the step applies to a phase that has ended, the dates conflict in a way that changes what to do, or there is no action statement for a change that adds data access or is on by default |
| `tell` | Microsoft says no admin action is required but suggests telling users or the help desk, updating documents, or optional review |
| `none` | No action, nothing suggested |
| `roadmapOnly` | No message center post found in this window |
| `notRead` | The post's body was not opened (only where the profile allows it). Its action is unknown |

Precedence when two fit: `check`, then `actByDate`, `actBeforeRollout`, `tell`, `none`.

- **Don't trust `actionRequiredByDateTime` alone.** It is often empty when action is needed, and
  sometimes set on a post whose body says "No admin action is required". That second case is `check`:
  quote both facts.
- **Don't trust "No action is required" alone.** "No action for existing connections", followed by a
  setting that is on for new ones, is a decision: `actBeforeRollout`.
- **Date passed:** `check`, and start `action` with "Past date, verify".
- **Updated posts:** use the newest dates. Ignore "previously" dates.

## 4. Fields to write

- `action`: what Microsoft says to do, in your words, imperative, short. Empty for `none` and
  `roadmapOnly`.
- `suggested`: your advice, only when it adds something, such as "Test with a pilot group first". Never
  mix it into `action`.
- `where`: the admin center, portal or setting the post names. Empty if it names none. Don't guess paths.
- `flags`, any that the post states: `Default on`, `New data access`, `Retirement`, `Compliance`
  (the post's compliance table answers Yes), `Extra cost` (usage-based billing, credits, new license).
- `area`: one value from the profile's area list. Pick the closest. Use `Other` rather than guess.
- `month`: `YYYY-MM` when it arrives for this tenant (general availability; preview month if there is
  no general availability). Empty if unknown.
- `match`: `roadmapId` (post and roadmap linked by ID), `title` (matched by title), `mcOnly`, or
  `roadmapOnly`. The report labels `mcOnly` "Tenant notice only" and `roadmapOnly` "Roadmap only".

**Roadmap only does not mean Microsoft will never send a post.** Say "no message center post found in
this window".

## 5. Final checks

1. No MC ID, Roadmap ID or Azure Updates ID in two items. Many items may cite the same Learn page, but
   no Learn entry appears twice.
2. Every kept post and every public entry kept is in exactly one item.
3. Every `actByDate` item has `actBy`. Every `actByDate` and `actBeforeRollout` item has at least one MC ID.
4. `counts` match what you read. If you stopped early or a call failed, say so in `notes`.
