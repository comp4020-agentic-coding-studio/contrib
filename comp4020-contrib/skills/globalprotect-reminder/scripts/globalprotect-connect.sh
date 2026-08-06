#!/bin/bash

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
