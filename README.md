# Me-Nexus AIOS

A two-machine AI operating system built on Claude Code ("Reeve"), running on a Mac Mini (MiniMe)
and MacBook Pro (MacMe) connected by a permanent SSH corridor.

This repo is a public snapshot of the architecture, scripts, and skills — shared as a
mutual exchange with Nate's AIOS community.

---

## What's Here

```
architecture/
  nexus_overview.md           ← System design, directory structure, state contract
  seam_doctrine.md            ← SSH corridor design, reachability protocol, watchdog
  dual_consideration_engine.md ← Parallel Claude + Codex reasoning engine

claude_skills/
  nexus-audit/skill.md        ← /nexus-audit — Four C's health check (0-100 score)
  level-up/skill.md           ← /level-up — Five-question automation opportunity finder
  morning-coffee/skill.md     ← /morning-coffee — Daily kickoff brief, fire-and-forget

scripts/
  dual_consider.py            ← Runs same prompt through Claude + Codex in parallel
  new_project.sh              ← Scaffold a dual-consideration working project
  compile_project.sh          ← Archive finished project to library
  nexus_doctor.sh             ← Validate canonical contract + state file freshness

templates/
  prompt.md                   ← Template for dual-consideration prompts
  synthesis.md                ← Template for synthesis output

COMPARISON.md                 ← Full Nexus vs. Nate's AIOS analysis — what each builds well,
                                 what each should take from the other
```

---

## Quick Start — Skills

Copy the skill folders to your global skills directory:

```bash
mkdir -p ~/.claude/skills
cp -r claude_skills/nexus-audit ~/.claude/skills/
cp -r claude_skills/level-up ~/.claude/skills/
cp -r claude_skills/morning-coffee ~/.claude/skills/
```

Then in any Claude Code session:
```
/nexus-audit      ← score your system across the Four C's
/level-up         ← find the highest-leverage thing to build next
/morning-coffee   ← daily kickoff brief
```

---

## Quick Start — Dual Consideration Engine

Requirements:
- Claude Code installed and authenticated
- Codex app at `/Applications/Codex.app` (uses ChatGPT Plus, no extra billing)

```bash
# Set up a shell alias
alias dc-new='~/Me-Nexus/scripts/new_project.sh'
alias dc-run='python3 ~/Me-Nexus/scripts/dual_consider.py'

# Create a project
dc-new my-question "Should I do X or Y?"

# Edit the prompt
nano ~/Me-Nexus/working/my-question/prompt.md

# Run both AIs in parallel + auto-synthesize
dc-run my-question --synthesize
```

See `architecture/dual_consideration_engine.md` for full documentation including known
failure modes from the first two live runs.

---

## Architecture in One Paragraph

MiniMe (Mac Mini, always-on) holds all persistent state and runs daemons via launchd.
MacMe (MacBook Pro, mobile) connects to MiniMe over SSH and acts as a remote terminal.
Claude Code (Reeve) runs on either machine but reads the same `~/Me-Nexus/` state.
The three-file state contract (current_state + last_session + today-briefing) is read
silently at the start of every session. A 72h rolling memory block in CLAUDE.md provides
cross-session continuity without manual maintenance. An append-only decision log provides
a permanent audit trail of what was decided and why.

---

## What's Not Here

- Personal credentials or API keys (`.env`, `client_secret.json`)
- Personal state files (`current_state.md`, `last_session.md`, `today-briefing.md`)
- Machine-specific LaunchAgent plists with personal paths
- Business-specific project stubs or working projects

These are machine-local by design.

---

## Related Reading

- `COMPARISON.md` — Full mutual analysis: Nexus vs. Nate's AIOS, what each should take from the other
- Nate's AIOS: [AI Automation Society — free community]
