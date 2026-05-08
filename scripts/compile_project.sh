#!/usr/bin/env bash
# compile_project.sh — archive a finished dual-consideration project to the Nexus library
# Usage: compile_project.sh <slug>
# Example: compile_project.sh credit-repair

set -euo pipefail

SLUG="${1:-}"
if [[ -z "$SLUG" ]]; then
  echo "Usage: compile_project.sh <slug>"
  exit 1
fi

WORKING_DIR="$HOME/Me-Nexus/working/$SLUG"
LIBRARY_DIR="$HOME/Me-Nexus/library"
PROJECTS_DIR="$HOME/Me-Nexus/projects"

if [[ ! -d "$WORKING_DIR" ]]; then
  echo "No working project found at $WORKING_DIR"
  exit 1
fi

# Read meta (grep instead of source to handle titles with spaces)
title=$(grep '^title=' "$WORKING_DIR/.meta" | cut -d= -f2-)
DATE=$(date '+%Y-%m-%d')
ARCHIVE_SLUG="${DATE}_${SLUG}"
ARCHIVE_PATH="$LIBRARY_DIR/$ARCHIVE_SLUG"

# Move to library with timestamp
mv "$WORKING_DIR" "$ARCHIVE_PATH"

# Update .meta status
sed -i '' "s/^status=.*/status=archived/" "$ARCHIVE_PATH/.meta"
echo "archived=$DATE" >> "$ARCHIVE_PATH/.meta"

# Update or create the projects stub
STUB="$PROJECTS_DIR/$SLUG.md"
if [[ -f "$STUB" ]]; then
  # Append library reference to existing stub
  echo "" >> "$STUB"
  echo "## Compiled output" >> "$STUB"
  echo "- Archive: \`~/Me-Nexus/library/$ARCHIVE_SLUG/\`" >> "$STUB"
  echo "- Compiled: $DATE" >> "$STUB"
else
  # Create a new stub
  cat > "$STUB" <<EOF
# PROJECT: $title

## Objective
-

## Current status
Compiled $DATE — see archive below.

## Next actions
-

## Risks / blockers
-

## Key files
-

## Compiled output
- Archive: \`~/Me-Nexus/library/$ARCHIVE_SLUG/\`
- Compiled: $DATE

## Notes
-
EOF
fi

echo "Compiled: $ARCHIVE_PATH"
echo "Stub updated: $STUB"
echo ""
echo "Synthesis: $ARCHIVE_PATH/synthesis.md"
