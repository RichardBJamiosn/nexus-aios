#!/usr/bin/env bash
# nexus_doctor.sh — Validate the Nexus canonical contract
# Usage: nexus_doctor.sh [--launchagents] [--fix]
# Checks: secret exposure, canonical paths, LaunchAgent load state, state file freshness

set -euo pipefail

NEXUS="$HOME/Me-Nexus"
RULES="$NEXUS/nexus_rules.md"
PASS=0
WARN=0
FAIL=0

# ── helpers ──────────────────────────────────────────────────────────────────
ok()   { echo "  ✓  $*"; ((PASS++)) || true; }
warn() { echo "  ⚠  $*"; ((WARN++)) || true; }
fail() { echo "  ✗  $*"; ((FAIL++)) || true; }

freshness_check() {
    local file="$1" label="$2" max_age_hours="$3"
    if [[ ! -f "$file" ]]; then
        fail "$label — file missing: $file"
        return
    fi
    local age_sec=$(( $(date +%s) - $(stat -f %m "$file") ))
    local age_hours=$(( age_sec / 3600 ))
    if (( age_hours > max_age_hours )); then
        warn "$label — stale (${age_hours}h old, expected <${max_age_hours}h)"
    else
        ok "$label — fresh (${age_hours}h old)"
    fi
}

placeholder_check() {
    local file="$1" label="$2"
    if [[ ! -f "$file" ]]; then
        fail "$label — file missing"
        return
    fi
    if grep -qE "^\s*(-\s*$|1\.\s*$|2\.\s*$|3\.\s*$|\(no upcoming\))" "$file" 2>/dev/null; then
        warn "$label — contains placeholder entries (blank priorities or empty calendar)"
    else
        ok "$label — has real content"
    fi
}

echo ""
echo "═══════════════════════════════════════════════"
echo "  Nexus Doctor — $(date '+%Y-%m-%d %H:%M')"
echo "═══════════════════════════════════════════════"

# ── 1. Secret exposure ────────────────────────────────────────────────────────
echo ""
echo "[ 1 ] Secret Exposure"

for f in ".env.save" ".env.backup"; do
    if [[ -f "$NEXUS/$f" ]]; then
        fail "$NEXUS/$f — plaintext secrets file exists; delete immediately"
    else
        ok "$NEXUS/$f — not present"
    fi
done

if [[ -f "$NEXUS/.env" ]]; then
    warn "$NEXUS/.env — exists (verify it is not committed anywhere)"
else
    ok "$NEXUS/.env — not present"
fi

# ── 2. Canonical paths ────────────────────────────────────────────────────────
echo ""
echo "[ 2 ] Canonical Paths"

if [[ -f "$RULES" ]]; then
    ok "nexus_rules.md — present"
else
    fail "nexus_rules.md — MISSING (canonical contract undefined)"
fi

# Check for stale macbook15 references in active (non-archive) files
# Exclude: migration/, logs/, library/ (historical), voice/transcripts/ (historical), nexus_rules.md (documents the deprecation)
stale_refs=$(grep -rl "macbook15" "$NEXUS" \
    --include="*.md" --include="*.py" --include="*.sh" --include="*.json" \
    --exclude-dir=archive --exclude-dir=migration --exclude-dir=".git" \
    --exclude-dir=logs --exclude-dir=library \
    2>/dev/null \
    | grep -v "nexus_rules.md" \
    | grep -v "voice/transcripts" \
    | grep -v "nexus_doctor.sh" \
    || true)

if [[ -n "$stale_refs" ]]; then
    warn "stale macbook15 references found in active files:"
    echo "$stale_refs" | sed 's/^/       /'
else
    ok "no stale macbook15 references in active files"
fi

# ── 3. LaunchAgent load state ─────────────────────────────────────────────────
echo ""
echo "[ 3 ] LaunchAgent Status"


# check_agent <label> <plist> [keepalive]
# keepalive=true → warn if not running; omit → scheduled agent, idle is OK
check_agent() {
    local label="$1" plist="$2" keepalive="${3:-false}"
    local full="$HOME/Library/LaunchAgents/$plist"
    local svc_label="${plist%.plist}"
    if [[ ! -f "$full" ]]; then
        fail "$label — plist missing: $full"
        return
    fi
    if launchctl list 2>/dev/null | awk '{print $3}' | grep -qxF "$svc_label"; then
        local pid
        pid=$(launchctl list 2>/dev/null | awk -v svc="$svc_label" '$3==svc {print $1}')
        if [[ "$pid" == "-" ]]; then
            if [[ "$keepalive" == "true" ]]; then
                warn "$label — loaded but not running (should be KeepAlive — check logs)"
            else
                ok "$label — loaded, idle (scheduled)"
            fi
        else
            ok "$label — loaded and running (PID $pid)"
        fi
    else
        warn "$label — plist exists but not loaded"
    fi
}

check_agent "com.reeve.watcher"  "com.reeve.watcher.plist"  true
check_agent "com.reeve.morning"  "com.reeve.morning.plist"
check_agent "com.reeve.backup"   "com.reeve.backup.plist"

if [[ "${1:-}" == "--launchagents" ]]; then
    check_agent "com.reeve.autossh"        "com.reeve.autossh.plist"        true
    check_agent "com.reeve.memory"         "com.reeve.memory.plist"
    check_agent "com.reeve.memory-refresh" "com.reeve.memory-refresh.plist"
    check_agent "com.reeve.voice"          "com.reeve.voice.plist"          true
fi

# ── 4. State file freshness ───────────────────────────────────────────────────
echo ""
echo "[ 4 ] State File Freshness"

freshness_check "$NEXUS/current_state.md"  "current_state.md"  1
freshness_check "$NEXUS/last_session.md"   "last_session.md"   24
freshness_check "$NEXUS/today-briefing.md" "today-briefing.md" 24

placeholder_check "$NEXUS/today-briefing.md" "today-briefing.md (content)"

# ── 5. SSH corridor ───────────────────────────────────────────────────────────
echo ""
echo "[ 5 ] SSH Corridor"

MACME_IP="192.168.0.103"
if ping -c1 -W1 "$MACME_IP" &>/dev/null; then
    ok "MacMe ($MACME_IP) — reachable via ping"
    if ssh -o ConnectTimeout=5 -o BatchMode=yes "richardjamison@$MACME_IP" true 2>/dev/null; then
        ok "MacMe SSH — authenticated successfully"
    else
        warn "MacMe SSH — ping OK but SSH failed (check sshd / RemoteLogin)"
    fi
else
    warn "MacMe ($MACME_IP) — not reachable via ping"
fi

# ── Summary ───────────────────────────────────────────────────────────────────
echo ""
echo "═══════════════════════════════════════════════"
printf "  Result: %d passed  %d warnings  %d failed\n" "$PASS" "$WARN" "$FAIL"
echo "═══════════════════════════════════════════════"
echo ""

if (( FAIL > 0 )); then
    exit 2
elif (( WARN > 0 )); then
    exit 1
else
    exit 0
fi
