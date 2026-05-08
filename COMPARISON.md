# Nexus AIOS ↔ Nate's AIOS — Mutual Exchange

*From Richard B. Jamison to Nate*
*Built on Claude Code (Reeve) — May 2026*

---

Nate — your 2-hour course landed. I watched it against what I had already built and this
document is the result: a clean comparison of where we converged independently, where you're
ahead, where I'm ahead, and what I'm pulling from your system into mine.

The spirit of this is a two-way handshake. You can run your system against this repo the same
way I ran your course against mine. Take anything useful. I'll do the same.

---

## Framework Alignment — The Four C's

Your Four C's (Context, Connections, Capabilities, Cadence) are the right framework. I was
building toward the same four pillars without having named them. Naming them matters — it makes
auditing systematic. I've now built a `/nexus-audit` skill using your framework adapted to my
architecture (see `claude_skills/nexus-audit/`).

---

## Side-by-Side Comparison

### Context

| Dimension | Nate's AIOS | Me-Nexus |
|-----------|-------------|---------|
| Business context | `context/about_me.md`, `about_business.md`, `priorities.md` — written once, evolved over time | `CLAUDE.md` (loaded every session automatically) + typed memory files (`user`, `feedback`, `project`, `reference`) |
| Session continuity | Manual context files, rewrite-on-update | **72h rolling memory** — append-only, auto-updated by background engine, cross-session |
| Decision history | `decisions/` folder | `~/Me-Nexus/reeve/decisions.md` — **append-only, never rewritten**, timestamped + session ID |
| Onboarding | 7-question `/onboard` skill | CLAUDE.md evolves continuously; no one-time onboarding needed |

**Nexus ahead on:** provenance (append-only logs), cross-session continuity without rewrite.
**Nate ahead on:** structured intake interview — clean way to bootstrap a fresh system for a new user.

---

### Connections

| Dimension | Nate's AIOS | Me-Nexus |
|-----------|-------------|---------|
| Google Workspace | **GWS CLI** — one tool, full Gmail/Drive/Docs/Sheets/Slides/Calendar, 100+ built-in recipes, JSON-first | Gmail MCP (draft creation only — no send, no Drive, no Sheets) |
| Calendar | Google Calendar via GWS CLI | Google Calendar MCP |
| Project management | ClickUp API (hardcoded endpoints in skill, not MCP — intentionally token-efficient) | Not connected yet |
| Communications | Slack, ClickUp DMs, Fireflies transcripts | — |
| Machine-to-machine | Single laptop | **SSH corridor** — bidirectional MiniMe ↔ MacMe, always-open, ControlMaster multiplexed |

**Nate ahead on:** GWS CLI is a massive unlock. Full Gmail (including send), Drive read/write/organize,
Docs creation, Sheets, Slides — all from one authenticated CLI. I'm adding this.

**Nexus ahead on:** two-machine topology. The SSH corridor means MiniMe (always-on Mac Mini)
is always reachable from MacMe (mobile). Reeve runs on MiniMe; MacMe is a remote terminal.
This gives 24/7 availability without cloud infrastructure.

**API over MCP note:** Your pattern of building a markdown reference file for API endpoints
(instead of loading the full MCP server) is correct. It's cheaper on tokens and more predictable.
I'm adopting this for new connections.

---

### Capabilities

| Dimension | Nate's AIOS | Me-Nexus |
|-----------|-------------|---------|
| Skills library | `~/.claude/skills/` (global) + `.claude/skills/` (project-scoped). Includes: audit, level-up, onboard, skill-builder, morning coffee, pulse check, infographic builder, and more | **Zero skills dir before this session.** Adding three now: nexus-audit, level-up, morning-coffee |
| Skill anatomy | YAML frontmatter + step-by-step workflow + reference pointers. Progressive context loading (name+desc → full MD → supporting files) | Adopting this structure |
| Dual AI reasoning | Not present | **Dual Consideration Engine** — routes same prompt to Claude + Codex (OpenAI) in parallel, runs third synthesis pass. Separate from skills; operates on `~/Me-Nexus/working/` projects |
| Self-improvement loop | Feedback cycle: run → watch → give feedback → update skill.md | Same concept; synthesis.md captures what each AI got right/wrong per session |

**Nate ahead on:** skills library depth. You've been building skills for months. I'm starting now.

**Nexus ahead on:** dual AI consideration. The `dual_consider.py` script (included in this repo)
runs Claude and Codex in parallel on any prompt and auto-synthesizes the differences. Your AIOS
uses one model. Adding a second creates genuine divergence signals — especially useful for
important decisions where training bias matters.

**Key finding from first two live runs of dual consideration:**
The system is a *divergence detector* of genuine value but a *bias eliminator* of limited value.
These are different tools. Conflating them is the main failure mode. See `architecture/dual_consideration_engine.md`.

---

### Cadence

| Dimension | Nate's AIOS | Me-Nexus |
|-----------|-------------|---------|
| Scheduling | Cloud routines (Anthropic-hosted, 15/day limit on max plan, no local file access) + desktop scheduled tasks + `/loop` | **launchd on MiniMe** (always-on Mac Mini, full local file access, no daily limits, survives restarts) |
| Daily brief | Morning coffee skill triggered manually | `today-briefing.md` auto-generated at 08:00 by launchd. Read silently at start of every session |
| Partner monitoring | Single machine — N/A | `partner_status.md` auto-updated by multi-signal sweep (heartbeat + ping + ARP + mDNS + SSH). Never calls a machine down off one signal |
| SSH watchdog | N/A | `com.reeve.sshd-watchdog.plist` LaunchAgent — monitors sshd every 60s on both machines, auto-recovers from Remote Management override |

**Nexus ahead on:** launchd over cloud routines for local tasks. Cloud routines are stateless,
can't see local files, need a GitHub repo, and cap at 15/day. launchd runs on bare metal with
full filesystem access and no limits.

**Nate ahead on:** cloud routines are the right tool when you *want* stateless execution on
Anthropic infrastructure (e.g. tasks that only need API access and a GitHub repo). I'm not
using those yet and should wire one up for appropriate tasks.

---

## What I'm Taking From Your System

1. **GWS CLI** — installing on MiniMe. Replaces the Gmail MCP limitation immediately.
   Full Gmail (including send), Drive, Docs, Sheets, Calendar, Slides — one tool.

2. **Skills library structure** — `~/.claude/skills/` globally, `.claude/skills/` project-scoped.
   Three skills delivered in this repo: `nexus-audit`, `level-up`, `morning-coffee`.

3. **API-over-MCP pattern** — for new connections, build a markdown reference file of needed
   endpoints instead of loading the full MCP server. Cheaper tokens, more predictable.

4. **`/audit` + `/level-up` as paired workflow** — run audit to find the weakest pillar,
   run level-up to find the highest-leverage thing to build next. Clean cadence.

---

## What Your System Could Take From Mine

1. **Dual Consideration Engine** — `scripts/dual_consider.py` is ready to run. Drop it anywhere
   Claude Code is installed. Requires Codex app (`/Applications/Codex.app`) for the second AI.
   Uses existing auth for both — no API billing. See `architecture/dual_consideration_engine.md`.

2. **Append-only decision log** — never rewriting your decisions doc is more durable than a
   living document. You can always read the latest entry, but you never lose the audit trail
   of what was decided and why, even after the context that motivated the decision is gone.

3. **Two-machine topology** — if you ever have a Mac Mini or always-on box, the MiniMe/MacMe
   split is worth building. MiniMe handles daemons, scheduling, and persistent state.
   MacMe (or any laptop) is just a remote terminal. The SSH corridor is the seam.

4. **Multi-signal reachability protocol** — never calling a machine down off one SSH refusal
   has saved multiple false alarms. `Connection refused` ≠ asleep. The five-signal sweep
   (heartbeat + ping + ARP + mDNS + SSH) correctly distinguishes the failure mode.

5. **72h rolling memory + auto-memory files** — cross-session continuity without ever having
   to manually maintain a context document. The background engine handles it.

---

## On the Four C's — Current Nexus Score (pre-this-session)

| Pillar | Score | Primary Gap |
|--------|-------|-------------|
| Context | 20/25 | today-briefing.md priorities often placeholder |
| Connections | 8/25 | No GWS CLI — Gmail MCP draft-only is the main hole |
| Capabilities | 0/25 | Zero skills dir. Adding three today |
| Cadence | 18/25 | launchd running but today-briefing content needs real priorities |
| **Total** | **46/100** | |

After this session: estimating ~68/100. GWS CLI install will move Connections from 8 to ~18.
Three skills move Capabilities from 0 to 15. That's the realistic one-session jump.

---

## Shared Conviction

Both systems are built on the same core insight: the productivity gains compound fastest when
the AI has *real context* (not a fresh chat), *real connections* (not just web search), and
*real cadence* (not just manual prompts). Everything else is implementation detail.

The tools will change. The framework won't.

—Richard B. Jamison
