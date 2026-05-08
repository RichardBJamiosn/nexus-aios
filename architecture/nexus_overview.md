# Me-Nexus — Architecture Overview

## What It Is

Me-Nexus is a two-machine AI operating system built on Claude Code (Reeve) with an SSH-sealed
corridor between a Mac Mini (primary hub, "MiniMe") and a MacBook Pro (mobile terminal, "MacMe").
Unlike single-laptop AIOS setups, the Nexus treats both machines as one logical compute surface.

## Machine Topology

| Role | Machine | Purpose |
|------|---------|---------|
| **Primary Hub** | Mac Mini (MiniMe) | Always-on daemon host, persistent state, launchd scheduling |
| **Roaming Client** | MacBook Pro (MacMe) | Mobile terminal, SSH into MiniMe, local Claude Code sessions |

The SSH corridor is always-open, bidirectional, with ControlMaster multiplexing for zero-latency
re-connection. If the corridor breaks, it is treated as a Reeve infrastructure problem to diagnose
and heal — not a "machine asleep" problem.

## Directory Structure (on MiniMe)

```
~/Me-Nexus/
  current_state.md        ← live operating context (read every session)
  last_session.md         ← what happened last time
  today-briefing.md       ← daily brief (generated at 08:00)
  nexus_rules.md          ← canonical contract: machine identity, paths, SSH doctrine
  REEVE.md                ← Reeve system prompt (operator identity)
  partner_status.md       ← multi-signal partner reachability sweep (auto-updated)
  reeve/
    decisions.md          ← append-only decision log (never rewritten)
    open_loops.md         ← unresolved threads
    project_index.md      ← pointer map to all active projects
    hardening_prompt.md   ← security hardening SOP
    network.md            ← network topology and SSH config
  scripts/
    dual_consider.py      ← dual AI engine (Claude + Codex in parallel)
    new_project.sh        ← scaffold a dual-consideration working project
    compile_project.sh    ← archive finished project to library
    nexus_doctor.sh       ← validate canonical contract + freshness checks
    nexus_backup.sh       ← backup MiniMe state to MacMe
    sshd_watchdog.sh      ← keep SSH corridor alive
  working/                ← active dual-consideration projects (slug/)
  library/                ← compiled archives (YYYY-MM-DD_slug/)
  projects/               ← project stubs (pointer + status)
  logs/                   ← daemon and script logs
  inbound/                ← machine heartbeat queue (JSON push from partners)
  agents/                 ← daemon agents (voice, etc.)
  config/                 ← runtime config
```

## Three-File State Contract

Every Claude Code session starts by silently reading three files:

1. `current_state.md` — what is true right now (machines, projects, blockers)
2. `last_session.md` — what happened in the previous session
3. `today-briefing.md` — daily context generated at 08:00 (calendar, priorities, hot issues)

Reeve does not narrate this read. It responds as if it already knows.

## 72-Hour Rolling Memory

The CLAUDE.md file contains a 72h rolling memory block auto-updated by a background engine.
Each session is summarized, tagged with a short commit hash, and appended. Sessions older
than 72 hours are dropped. This gives Reeve cross-session continuity without bloating context.

Auto-memory also writes typed memory files (user, feedback, project, reference) to
`~/.claude/projects/.../memory/` for persistence beyond 72h on important facts.

## Append-Only Decision Log

`~/Me-Nexus/reeve/decisions.md` is never overwritten. Every significant decision is appended
with a timestamp and session ID. This creates a provenance trail — critical for auditing
why something was built a certain way without relying on git history or memory.

## Scheduling — launchd, Not Cloud

All recurring tasks run via macOS launchd on MiniMe (always-on). This gives:
- Full local filesystem access (no GitHub repo dependency)
- Sub-minute intervals if needed
- No session limits
- Survives machine restarts

Cloud routines (Anthropic's remote scheduler) are intentionally not used for MiniMe tasks
because they cannot access local files — they clone a GitHub repo and run stateless.
