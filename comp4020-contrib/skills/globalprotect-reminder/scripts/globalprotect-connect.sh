#!/bin/bash
# SessionStart hook: remind about GlobalProtect VPN only when it's actually
# disconnected.
#
# Why: the course proxy (ANTHROPIC_BASE_URL, strproxy.comp.anu.edu.au) sits
# behind the ANU network, so a session that starts off-VPN fails on its
# first API call. This hook runs before that first call and warns you first.
#
# Status source: GlobalProtect's own event log, not ifconfig. An earlier
# version checked for a utun interface holding a 10.x address, but that gave
# a false "connected" report — a stale utun interface can keep its address
# even after the tunnel itself has dropped. The daemon's own log
# (pan_gp_event.log) logs authoritative state transitions
# ("...tunnel creation finished...", "Tunnel is down due to disconnection.")
# and is readable by the owning user without sudo, so we take the last such
# line as ground truth. If the log is missing or has neither marker, we
# don't know — default to showing the reminder rather than risk a false
# "connected".
#
# This is intentionally read-only: no menu-bar clicking. GlobalProtect on
# macOS is menu-bar only (zero app windows), so driving it means scripting
# the menu-bar dropdown via System Events, which triggers a real "X wants to
# control GlobalProtect" Automation dialog on screen — that repeatedly
# interrupted the terminal session that launched it in testing.
#
# macOS only. The log path and its exact wording are specific to the
# GlobalProtect macOS client (tested on 6.2.x); a version bump could change
# the log text and silently break detection back to the "unknown" branch,
# which still reminds you — it just can't confirm you're actually connected.

APP="/Applications/GlobalProtect.app"
LOG="/Library/Logs/PaloAltoNetworks/GlobalProtect/pan_gp_event.log"

# Nothing to do if GlobalProtect isn't installed on this machine.
[ -d "$APP" ] || exit 0

gp_status() {
  local last
  last=$(grep -E "tunnel creation finished|Tunnel is down due to disconnection" "$LOG" 2>/dev/null | tail -1)
  case "$last" in
    *"tunnel creation finished"*) echo "connected" ;;
    *"down due to disconnection"*) echo "disconnected" ;;
    *) echo "unknown" ;;
  esac
}

status="$(gp_status)"

# Connected: say so quietly, no reminder needed.
if [ "$status" = "connected" ]; then
  printf '{"systemMessage":"GlobalProtect: connected","suppressOutput":true}\n'
  exit 0
fi

# Disconnected, or unknown (can't verify — err on the side of reminding).
#
# Bold white via raw ANSI escapes ($'\033[1;37m' ... $'\033[0m') — the Claude
# Code TUI renders these rather than stripping them, at least as of v2.1.222.
BOLD_WHITE=$'\033[1;37m'
RESET=$'\033[0m'
MSG="${BOLD_WHITE}Reminder: GlobalProtect looks disconnected, connect it!${RESET}"
CTX="GlobalProtect VPN appears disconnected. Requests to strproxy.comp.anu.edu.au and other ANU-internal hosts will fail until the user connects it from the GlobalProtect menu-bar icon."
jq -n --arg msg "$MSG" --arg ctx "$CTX" \
  '{systemMessage: $msg, hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $ctx}}'
exit 0
