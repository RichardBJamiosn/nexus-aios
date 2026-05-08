---
name: level-up
description: Five-question interview that surfaces the highest-leverage automation or skill-building opportunity in the current workload. Run after /nexus-audit or whenever stuck on what to build next.
triggers:
  - /level-up
  - level up the nexus
  - what should I automate next
  - find my next automation
---

# Level-Up Skill

## Goal
Surface one concrete, high-leverage automation or skill to build next. No fluff.
Ask five questions, synthesize the answers, recommend one action.

## Phase 1 — The Interview

Ask these five questions. One at a time. Wait for an answer before proceeding.
One sentence per answer is enough.

**Question 1 — Drudgery:**
"Walk me through this past week. What did you do three or more times that felt repetitive?"

**Question 2 — Smart Intern Test:**
"Is there anything you did recently where you thought: a smart intern could handle this,
but explaining it would take longer than just doing it myself?"

**Question 3 — Constraint:**
"If your workload doubled tomorrow — same time, double the output required — what would
break first?"

**Question 4 — Growth Lever:**
"What is one thing that, if it ran on autopilot, would directly produce more revenue or
free up the most time?"

**Question 5 — Repeats:**
"Look at this week vs. last week. What did you do in both that you'll probably do again
next week?"

## Phase 2 — Synthesis

After all five answers:

1. Identify the top pattern across the five answers (what appears in more than one answer)
2. Check `~/.claude/skills/` — does a skill already exist for this?
3. Check `~/Me-Nexus/scripts/` — does a script already partially solve this?
4. If something exists: recommend improving or extending it
5. If nothing exists: recommend building a new skill

## Output Format

```
LEVEL-UP ANALYSIS
═════════════════
Pattern found: [what you identified across multiple answers]

Existing coverage: [skill or script that partially handles this, or "none"]

Recommendation:
[BUILD NEW SKILL: name, trigger phrase, one-sentence description]
 — OR —
[EXTEND EXISTING: path, what to add]

Why this one: [one sentence on leverage]

Estimated build time: [5 min / 20 min / 1 session]
```

## Rules
- Recommend exactly one thing. Not a list of options.
- If the user says "I don't know" to any question, ask a follow-up from a different angle.
- If all five answers point to the same thing, say so explicitly — that is the highest-confidence signal.
- Do not recommend cloud routines for anything requiring local file access. Default to launchd or a skill.
