# Dual Consideration Engine

## What It Is

A bias-elimination system that routes the same prompt to two independent AI systems
(Reeve/Claude and Codex/OpenAI) in parallel, then runs a third synthesis pass to compare
responses, surface agreement and divergence, and produce a structured final answer.

## Why

Single-AI responses have training lineage bias. Two systems with different architectures
and training data will converge on shared priors and diverge on everything else.
The divergence is the signal.

Key insight from first two live runs: the system is a **divergence detector** of genuine value,
but a **bias eliminator** of limited value — these are different tools. Conflating them is the
primary failure mode. Know which one you're asking for.

## Usage

```bash
# Create a working project
~/Me-Nexus/scripts/new_project.sh my-decision "Decision Title"

# Edit the prompt
nano ~/Me-Nexus/working/my-decision/prompt.md

# Run both AIs in parallel
python3 ~/Me-Nexus/scripts/dual_consider.py my-decision

# Run both + auto-synthesize
python3 ~/Me-Nexus/scripts/dual_consider.py my-decision --synthesize

# Run one side only
python3 ~/Me-Nexus/scripts/dual_consider.py my-decision --only reeve
python3 ~/Me-Nexus/scripts/dual_consider.py my-decision --only codex

# Archive finished project
~/Me-Nexus/scripts/compile_project.sh my-decision
```

## Shell Aliases

```bash
alias dc-new='~/Me-Nexus/scripts/new_project.sh'
alias dc-run='python3 ~/Me-Nexus/scripts/dual_consider.py'
alias dc-compile='~/Me-Nexus/scripts/compile_project.sh'
```

## File Structure per Project

```
~/Me-Nexus/working/<slug>/
  prompt.md      ← the question (goes to both AIs)
  reeve.md       ← Claude response
  codex.md       ← Codex/OpenAI response
  synthesis.md   ← third-pass comparison and final answer
  .meta          ← slug, title, status, timestamps
```

## Synthesis Template

The synthesis pass produces exactly these sections:

- **Where Reeve and Codex agreed** — shared priors, high-confidence ground
- **Where they diverged** — the interesting part
- **Bias / gap analysis** — which system may be overconfident, what each may be missing,
  what the divergence reveals about the question itself
- **Final answer** — best synthesized answer incorporating what both got right
- **Action items**

## Known Failure Modes (from first two live runs)

1. **Synthesis layer has agenda control** — the synthesizer decides what counts as agreement,
   which divergences surface, and what the final sentence is. This should be disclosed when
   using synthesis to justify decisions.

2. **Prompt structure may dominate model diversity** — if the frame pre-defines vocabulary
   and acceptable answer style, both models converge on the frame, not just shared priors.

3. **Four corrections pending for the synthesis layer:**
   - Claim-level decomposition before synthesis (not paragraph-level)
   - Disagreement triage by type (factual / interpretive / noise)
   - Domain-matched verification for factual claims
   - Explicit stopping rule before each recursive pass

## Prerequisites

- Claude Code installed and authenticated (uses existing OAuth — no API billing)
- Codex app at `/Applications/Codex.app/Contents/Resources/codex` (uses ChatGPT Plus — no API billing)
