# Claude Traffic Light

A macOS menu bar indicator for Claude Code's status.

- **Green flashing** — Claude is working on your request
- **Orange** — Claude needs your permission / confirmation
- **Red** — Claude is idle, waiting for you

## Install

```bash
# 1. Build
swiftc -O -o TrafficLight TrafficLight.swift

# 2. Create app bundle
mkdir -p ~/Applications/Claude交通灯.app/Contents/MacOS
mkdir -p ~/Applications/Claude交通灯.app/Contents/Resources
cp TrafficLight ~/Applications/Claude交通灯.app/Contents/MacOS/
cp Info.plist ~/Applications/Claude交通灯.app/Contents/

# 3. Auto-launch on login
cp com.claude.trafficlight.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.claude.trafficlight.plist

# 4. Launch now
open ~/Applications/Claude交通灯.app
```

## Hooks Configuration

Add these hooks to your Claude Code `settings.json`:

```json
"hooks": {
  "UserPromptSubmit": [
    {
      "hooks": [
        { "type": "command", "command": "echo green > $HOME/.claude/traffic-light-state" }
      ]
    }
  ],
  "PermissionRequest": [
    {
      "hooks": [
        { "type": "command", "command": "echo orange > $HOME/.claude/traffic-light-state" },
        { "type": "command", "command": "afplay /System/Library/Sounds/Ping.aiff" }
      ]
    }
  ],
  "Stop": [
    {
      "hooks": [
        { "type": "command", "command": "echo red > $HOME/.claude/traffic-light-state" }
      ]
    }
  ]
}
```

Reload with `/hooks` in Claude Code after adding.

## Uninstall

```bash
launchctl unload ~/Library/LaunchAgents/com.claude.trafficlight.plist
rm ~/Library/LaunchAgents/com.claude.trafficlight.plist
rm -rf ~/Applications/Claude交通灯.app
rm ~/.claude/traffic-light-state
```
