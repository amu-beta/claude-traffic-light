# Claude Traffic Light

A macOS menu bar indicator for Claude Code's status. Works across the terminal CLI and the VS Code extension, and aggregates state across multiple concurrent sessions.

- **Green flashing** — at least one session is working
- **Orange** — at least one session is waiting for permission (highest priority)
- **Red** — all sessions are idle

## Install

```bash
# 1. Build
swiftc -O -o TrafficLight TrafficLight.swift

# 2. Create app bundle
mkdir -p ~/Applications/Claude交通灯.app/Contents/MacOS
mkdir -p ~/Applications/Claude交通灯.app/Contents/Resources
cp TrafficLight ~/Applications/Claude交通灯.app/Contents/MacOS/
cp Info.plist ~/Applications/Claude交通灯.app/Contents/

# 3. Install the per-session writer script
mkdir -p ~/.claude/traffic-light-states
cp traffic-light-set.sh ~/.claude/traffic-light-set.sh
chmod +x ~/.claude/traffic-light-set.sh

# 4. Auto-launch on login
cp com.claude.trafficlight.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.claude.trafficlight.plist

# 5. Launch now
open ~/Applications/Claude交通灯.app
```

Requires `jq` (preinstalled on macOS at `/usr/bin/jq`).

## Hooks Configuration

Add these hooks to your Claude Code `~/.claude/settings.json` (applies to both the terminal CLI and the VS Code extension since they share this file):

```json
"hooks": {
  "UserPromptSubmit": [
    {
      "hooks": [
        { "type": "command", "command": "$HOME/.claude/traffic-light-set.sh green" }
      ]
    }
  ],
  "PermissionRequest": [
    {
      "hooks": [
        { "type": "command", "command": "$HOME/.claude/traffic-light-set.sh orange" },
        { "type": "command", "command": "afplay /System/Library/Sounds/Ping.aiff" }
      ]
    }
  ],
  "Stop": [
    {
      "hooks": [
        { "type": "command", "command": "$HOME/.claude/traffic-light-set.sh red" }
      ]
    }
  ]
}
```

Reload with `/hooks` in Claude Code after adding.

## How multi-session aggregation works

Each session writes its own state file at `~/.claude/traffic-light-states/{session_id}.state`. The menu bar app polls the directory every 300ms and picks a color by priority:

1. Any file contains `orange` → menu bar shows orange
2. Any file contains `green` → menu bar shows green
3. No files (all sessions idle) → menu bar shows red

Files older than 1 hour are auto-cleaned to avoid stale state from crashed sessions.

## Uninstall

```bash
launchctl unload ~/Library/LaunchAgents/com.claude.trafficlight.plist
rm ~/Library/LaunchAgents/com.claude.trafficlight.plist
rm -rf ~/Applications/Claude交通灯.app
rm -rf ~/.claude/traffic-light-states
rm ~/.claude/traffic-light-set.sh
```
