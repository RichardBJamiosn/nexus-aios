#!/usr/bin/env bash
# new_project.sh — spin up a dual-consideration working folder
# Usage: new_project.sh <slug> "<title>"
# Example: new_project.sh credit-repair "Credit Repair Strategy Q2"

set -euo pipefail

SLUG="${1:-}"
TITLE="${2:-$SLUG}"

if [[ -z "$SLUG" ]]; then
  echo "Usage: new_project.sh <slug> \"<title>\""
  exit 1
fi

WORKING_DIR="$HOME/Me-Nexus/working/$SLUG"

if [[ -d "$WORKING_DIR" ]]; then
  echo "Project '$SLUG' already exists at $WORKING_DIR"
  exit 1
fi

mkdir -p "$WORKING_DIR"
DATE=$(date '+%Y-%m-%d')
TS=$(date '+%Y-%m-%d %H:%M')

cat > "$WORKING_DIR/prompt.md" <<EOF
# $TITLE — Prompt
*Created: $TS*

## Problem / Question

(drop the prompt here — this goes to both Reeve and Codex)

## Context / Background

## Constraints

## Desired output format
EOF

cat > "$WORKING_DIR/reeve.md" <<EOF
# $TITLE — Reeve (Claude) Response
*Created: $TS*

## Response

## Confidence / caveats

## Flags for synthesis
EOF

cat > "$WORKING_DIR/codex.md" <<EOF
# $TITLE — Codex / ChatGPT Response
*Created: $TS*

## Response

(paste Codex or ChatGPT response here)

## Flags for synthesis
EOF

cat > "$WORKING_DIR/synthesis.md" <<EOF
# $TITLE — Synthesis
*Created: $TS | Status: DRAFT*

## Where Reeve and Codex agreed

## Where they diverged

## Resolution / bias notes

## Final answer

## Action items
EOF

cat > "$WORKING_DIR/.meta" <<EOF
slug=$SLUG
title=$TITLE
created=$DATE
status=active
EOF

echo "Working project created: $WORKING_DIR"
echo "Files: prompt.md  reeve.md  codex.md  synthesis.md"
