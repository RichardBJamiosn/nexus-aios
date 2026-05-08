---
name: nexus-audit
description: Scores the Nexus across the Four C's (Context, Connections, Capabilities, Cadence) and identifies the weakest pillar. Use when you want a health check on the current AIOS state or to find the next highest-leverage improvement.
triggers:
  - /nexus-audit
  - /audit
  - run a nexus audit
  - score the nexus
  - four c's audit
---

# Nexus Audit Skill

## Goal
Score the Nexus across Context / Connections / Capabilities / Cadence (25 pts each, 100 total).
Output: numerical grade, pillar breakdown, top 3 gaps ranked by leverage, recommended next move.

## Phase 1 — Context (25 pts)

Check the following. Score 5 pts each:

1. `~/Me-Nexus/current_state.md` — exists and was modified within 24h
2. `~/Me-Nexus/today-briefing.md` — exists and has real content (not placeholder dashes)
3. `~/Me-Nexus/last_session.md` — exists and has content
4. CLAUDE.md 72h rolling memory block — present and updated within 72h
5. `~/.claude/projects/.../memory/` — at least 5 typed memory files exist (user, feedback, project, reference)

## Phase 2 — Connections (25 pts)

Check which MCP servers and CLIs are active. Score by coverage:

- Gmail MCP (draft only): 3 pts
- Google Calendar MCP: 3 pts
- GWS CLI installed and authenticated (full Gmail/Drive/Docs/Sheets): 10 pts
- SSH corridor to MacMe: live and confirmed: 5 pts
- Any additional MCPs (Slack, ClickUp, etc.): 2 pts each, max 4

## Phase 3 — Capabilities (25 pts)

Check `~/.claude/skills/` for installed global skills:

- `nexus-audit` skill present: 5 pts
- `level-up` skill present: 5 pts
- `morning-coffee` skill present: 5 pts
- Any additional custom skills: 3 pts each, max 10

## Phase 4 — Cadence (25 pts)

Check launchd and scheduling:

- At least one active LaunchAgent in `~/Library/LaunchAgents/` related to Nexus: 8 pts
- `com.reeve.sshd-watchdog.plist` loaded and running: 7 pts
- `today-briefing.md` is being auto-generated (check freshness vs 08:00): 5 pts
- Partner status sweep auto-running (check `~/Me-Nexus/partner_status.md` age): 5 pts

## Output Format

```
NEXUS AUDIT — [DATE]
════════════════════════════════

Context:      __/25
Connections:  __/25
Capabilities: __/25
Cadence:      __/25
─────────────────────
TOTAL:        __/100

TOP 3 GAPS (by leverage):
1. [gap] — [why it matters] — [fix]
2. [gap] — [why it matters] — [fix]
3. [gap] — [why it matters] — [fix]

RECOMMENDED NEXT MOVE:
[one concrete action]
```

## Rules
- Do not hallucinate file existence. Use Bash to check each file.
- If a file is missing, score 0 for that item and flag it in gaps.
- If GWS CLI is not installed, put it as Gap #1 regardless of other scores — it is the highest-leverage uninstalled connection.
- Save audit result to `~/Me-Nexus/reeve/audit_[DATE].md` so history can be compared over time.
