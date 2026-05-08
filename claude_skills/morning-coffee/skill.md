---
name: morning-coffee
description: Daily kickoff skill. Reads the three-file state contract plus calendar, surfaces the top three priorities, and proposes a time-blocked day plan. Zero back-and-forth — fire and forget.
triggers:
  - /morning-coffee
  - morning coffee
  - plan my day
  - start my day
  - good morning
---

# Morning Coffee Skill

## Goal
Read current Nexus state + calendar, produce a clear daily operating brief and proposed schedule.
No questions asked. One pass, one output.

## Phase 1 — Silent Read

Read these files without narrating:

1. `~/Me-Nexus/today-briefing.md` — daily priorities and hot issues
2. `~/Me-Nexus/current_state.md` — live state of machines and projects
3. `~/Me-Nexus/last_session.md` — what was in progress, open loops
4. `~/Me-Nexus/reeve/open_loops.md` — unresolved threads

Then pull calendar events via Google Calendar MCP for today and tomorrow (if available).

## Phase 2 — Synthesis

From what you read:

1. Identify the 3 highest-leverage actions for today (not a wishlist — things that can actually ship today)
2. Identify any blockers that need to be resolved before other work can proceed
3. Identify any open loops from the last session that need a response
4. Check `~/Me-Nexus/partner_status.md` — if MacMe or MiniMe is in a degraded state, surface it

## Output Format

```
MORNING COFFEE — [DAY, DATE]
══════════════════════════════════════

MACHINE STATUS
MiniMe: [OK / DEGRADED — brief note]
MacMe:  [OK / DEGRADED / UNREACHABLE]

TODAY'S TOP 3
1. [action] — [why this one]
2. [action]
3. [action]

OPEN LOOPS (needs a response today)
- [loop] from [session or date]

BLOCKERS
- [blocker] → [what needs to happen to unblock]

CALENDAR
[list of today's events with times, or "nothing scheduled"]

PROPOSED SCHEDULE
[AM] [task]
[mid-morning] [task]
[PM] [task]

One thing NOT to do today: [task that should stay parked]
```

## Rules
- Do not ask any questions. Read the files and produce the output.
- If `today-briefing.md` has placeholder dashes in the priorities section, note that in the output and flag it as a Cadence gap.
- If calendar MCP is unavailable, note it and skip the calendar section.
- If partner_status.md is older than 30 minutes, run a quick SSH ping to refresh before reporting machine status.
- Keep the entire output under 40 lines. Concise over complete.
