---
name: globalprotect-reminder
description:
  One-time setup: installs a SessionStart hook that checks GlobalProtect VPN
  on macOS and reminds the student if it looks disconnected — needed because
  strproxy sits behind the ANU network, so a session started off-VPN fails on
  its first request. The skill itself just does the install; the hook it
  leaves behind is what runs the check every session after that. Use when a
  student wants to set up a VPN check on session start, or has hit a Claude
  Code error that turned out to be a dropped VPN connection and wants it
  caught earlier next time.
allowed-tools: Bash, Read, Edit, Write
---

# GlobalProtect reminder

Install a `SessionStart` hook that checks whether GlobalProtect looks
connected and, if not, shows a reminder before the student does anything
that needs the network. It never auto-connects the VPN — see "What this
doesn't do" for why — it only warns.

## 1. Check the platform first

This only works on macOS, because it reads GlobalProtect's own log file at a
fixed macOS path (`/Library/Logs/PaloAltoNetworks/GlobalProtect/pan_gp_event.log`)
and detects the app at `/Applications/GlobalProtect.app`. If the user is on
Windows or Linux, say so plainly and stop — don't guess at an equivalent path
on another platform, since it hasn't been tested there and getting VPN
detection wrong (a false "connected") is worse than not having it.

## 2. Install the hook script

Copy the bundled script to `~/.claude/hooks/globalprotect-connect.sh`:

```sh
mkdir -p ~/.claude/hooks
cp "$CLAUDE_PLUGIN_ROOT/skills/globalprotect-reminder/scripts/globalprotect-connect.sh" \
   ~/.claude/hooks/globalprotect-connect.sh
chmod +x ~/.claude/hooks/globalprotect-connect.sh
```

If `$CLAUDE_PLUGIN_ROOT` isn't set, find the installed copy under
`~/.claude/plugins/` instead of retyping the script by hand — the goal is
every student running the exact same, already-reviewed script.

## 3. Wire it into `~/.claude/settings.json`

**Read the file first.** This is a global settings file the student almost
certainly already has content in (env vars, other hooks, plugin config) — do
not overwrite it. Merge a `SessionStart` entry into the existing `hooks`
object (create `hooks` if absent, append to the array if `SessionStart`
already exists rather than replacing it):

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "$HOME/.claude/hooks/globalprotect-connect.sh",
            "timeout": 30,
            "statusMessage": "Checking GlobalProtect VPN…"
          }
        ]
      }
    ]
  }
}
```

## 4. Verify before calling it done

```sh
echo '{}' | ~/.claude/hooks/globalprotect-connect.sh | jq -e .
jq -e '.hooks.SessionStart[] | .hooks[] | select(.type == "command") | .command' ~/.claude/settings.json
```

Both must succeed. The first proves the script itself produces valid JSON on
this machine right now; the second proves the settings edit didn't get
mangled and didn't clobber anything else in the file. Report the student's
*actual* current status (connected/disconnected/unknown) from the first
command's output — don't just assert it worked.

The hook only takes effect on the next session start (fresh launch, resume,
or `/clear`), not the one currently running it. Tell the student that.

## What this doesn't do

It does not click Connect for you. GlobalProtect on macOS is a menu-bar-only
app with zero application windows, so automating it means driving the
menu-bar dropdown via `System Events`/AppleScript — which triggers a real
"X wants to control GlobalProtect" macOS Automation permission dialog the
first time it runs. That dialog appeared mid-session during development and
repeatedly interrupted the terminal that triggered it, which is worse than
the problem it was solving. So this stays read-only: detect and remind, never
click.

It does not require the VPN to run. The hook itself is a local shell script
invoked by the Claude Code CLI at session start — no model call, no network
access. It works precisely when disconnected, which is the point: it warns
before the session tries to reach strproxy and fails.

## If the student is off-VPN and can't run Claude Code at all

Steps 2–3 above are themselves agent tool calls, which need strproxy, which
needs the VPN — a circular dependency if the student is *already*
disconnected when they first try to install this. If that comes up, tell
them the two files (the script content above, and the JSON snippet for
`settings.json`) can be placed by hand with a text editor — no Claude session
required — since that's exactly what this skill would otherwise automate.
