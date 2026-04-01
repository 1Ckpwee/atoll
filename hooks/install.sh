#!/bin/bash
# Installs Atoll hooks into Claude Code settings
# Run: bash hooks/install.sh

set -e

HOOKS_DIR="$HOME/.atoll/hooks"
SESSIONS_DIR="$HOME/.atoll/sessions"
SETTINGS_FILE="$HOME/.claude/settings.json"
HOOK_SCRIPT="$HOOKS_DIR/event.sh"

echo "=== Atoll Hook Installer ==="
echo ""

# Create directories
mkdir -p "$HOOKS_DIR" "$SESSIONS_DIR"

# Copy hook script
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cp "$SCRIPT_DIR/event.sh" "$HOOK_SCRIPT"
chmod +x "$HOOK_SCRIPT"
echo "✓ Hook script installed to $HOOK_SCRIPT"

# Create or update Claude Code settings
if [ ! -f "$SETTINGS_FILE" ]; then
    echo '{}' > "$SETTINGS_FILE"
fi

# Use python3 to merge hooks into existing settings
python3 << PYEOF
import json
import os

settings_path = os.path.expanduser("$SETTINGS_FILE")
hook_script = os.path.expanduser("$HOOK_SCRIPT")

with open(settings_path, 'r') as f:
    settings = json.load(f)

if 'hooks' not in settings:
    settings['hooks'] = {}

hooks = settings['hooks']

# Define the hooks we want to add
vibe_hooks = {
    "PreToolUse": {
        "type": "command",
        "command": f"{hook_script} pre_tool_use"
    },
    "PostToolUse": {
        "type": "command",
        "command": f"{hook_script} post_tool_use"
    },
    "Notification": {
        "type": "command",
        "command": f"{hook_script} notification"
    },
    "Stop": {
        "type": "command",
        "command": f"{hook_script} stop"
    }
}

for event_name, hook_config in vibe_hooks.items():
    if event_name not in hooks:
        hooks[event_name] = []

    # Check if our hook is already installed
    existing = [h for h in hooks[event_name] if 'atoll' in h.get('command', '')]
    if not existing:
        hooks[event_name].append(hook_config)
        print(f"  + Added {event_name} hook")
    else:
        # Update existing hook
        for h in existing:
            h['command'] = hook_config['command']
        print(f"  ~ Updated {event_name} hook")

with open(settings_path, 'w') as f:
    json.dump(settings, f, indent=2)

print("")
print(f"✓ Claude Code settings updated: {settings_path}")
PYEOF

echo ""
echo "=== Installation Complete ==="
echo ""
echo "Next steps:"
echo "  1. Build & run: make run"
echo "  2. Restart any running Claude Code sessions"
echo "  3. The notch island will show agent status automatically"
echo ""
