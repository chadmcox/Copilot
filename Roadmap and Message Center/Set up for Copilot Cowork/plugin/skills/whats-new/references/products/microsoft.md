# Profile: Microsoft (everything)

- **Report name:** Microsoft
- **Reader:** Microsoft 365 admin
- **Areas** (use as the product group): `Copilot`, `Entra`, `Defender`, `Exchange Online`, `SharePoint`, `Dynamics 365`, `Teams`, `Power Platform`, `Purview`, `Intune`, `Windows`, `Microsoft 365 apps`, `Other`

## Message center

Run the standard list and open-deadline steps in SKILL.md and keep **every** post. Then open the body
only when one of these is true:

- `actionRequiredByDateTime` is set
- `isMajorChange` is true
- `category` is `planForChange` or `preventOrFixIssue`
- The title or Summary mentions retire, deprecate, end of support, default, required, must or by a date

Every other post gets bucket `notRead`: title, area, Summary and MC ID only. Never put an unopened
post under "no admin action". Say in `notes` how many were opened and how many were not.

## Roadmap

Don't list the whole roadmap. Look up only the Roadmap IDs named by opened posts.
**Only if the user asks for the roadmap too:** this month and next, no product filter, and leave
`summary` and `timing` empty on roadmap-only entries. Say how many there are before listing them.

## Azure Updates

Skip. **Only if the user asks:** filter `tags/any(t: t eq 'Retirements') and modified ge {180 days ago}`.

## Microsoft Learn

Skip. **Only if the user asks:** fetch the pages listed in the product profiles they name, or in
entra.md, copilot.md and defender.md if they name none. Say first that this makes a long run.
