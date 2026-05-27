#!/bin/bash
# Usage: traffic-light-set.sh <green|orange|red>
# Reads hook JSON from stdin, extracts session_id, writes per-session state file.
COLOR="$1"
DIR="$HOME/.claude/traffic-light-states"
mkdir -p "$DIR"
SID=$(jq -r '.session_id // empty' 2>/dev/null)
[ -z "$SID" ] && SID="default"
if [ "$COLOR" = "red" ]; then
  rm -f "$DIR/$SID.state"
else
  echo "$COLOR" > "$DIR/$SID.state"
fi
