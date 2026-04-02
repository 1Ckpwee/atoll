# Atoll

macOS notch Dynamic Island for Claude Code agents.

Atoll lives in your MacBook's notch area and shows the status of all running Claude Code sessions at a glance. Click to expand, click a session to jump straight to it in iTerm2.

## How it works

```
┌─────────────────────────────────┐
│  🟢🟢 ▌                     2  │  ← Collapsed pill in notch
└─────────────────────────────────┘
                ↓ click
┌─────────────────────────────────┐
│ ● Claude  Opus 4.6  ██░░  12%  │  ← Bubble panel
│─────────────────────────────────│
│ my-app · Fix auth bug...        │
│ 🟢▌ [Claude] [Ghostty] [<1m]   │
│ You: fix the login flow         │
│─────────────────────────────────│
│ api-server · Run tests...       │
│ 🟠▌ [Claude] [iTerm2] [5m]     │
│ You: run the test suite         │
└─────────────────────────────────┘
                ↓ click session
           → jumps to iTerm2
```

**Three interactions:**
1. **Collapsed** — Pixel creature sprites in the notch, colored by status. Shows instance count.
2. **Expanded** — Click the pill to bubble open a session list with project, task, tags, and message preview.
3. **Jump** — Click any session to instantly focus it in iTerm2.

## Features

- Pixel art CRT aesthetic with scanline overlays
- Creature sprites colored by session status (green=running, orange=waiting, red=error)
- Blinking alerts when sessions need attention
- Context usage bar (when available)
- Terminal detection (Ghostty, iTerm2, WezTerm, Terminal.app)
- Sound notifications for new waiting sessions
- Auto-cleanup of dead sessions via PID monitoring
- Works across all Spaces and fullscreen apps

## Requirements

- macOS 14+
- Swift 5.9+
- iTerm2 (for session jumping)
- Claude Code with hooks configured

## Quick Start

```bash
# 1. Build & run
make run

# 2. Install hooks into Claude Code
bash hooks/install.sh

# 3. Restart your Claude Code sessions — Atoll picks them up automatically
```

## Install

```bash
# Build release and install to /usr/local/bin
make install

# Configure Claude Code hooks
bash hooks/install.sh
```

To auto-start on login, add `Atoll` to **System Settings → General → Login Items**.

## Architecture

```
Sources/Atoll/
├── main.swift              # Entry point (NSApplication accessory)
├── AppDelegate.swift       # Window + status bar menu setup
├── Models/
│   └── AgentSession.swift  # Session data model + hook event
├── Services/
│   ├── SessionManager.swift  # Reactive session state (Combine)
│   ├── iTerm2Bridge.swift    # AppleScript iTerm2 integration
│   ├── FileWatcher.swift     # GCD file system monitor
│   └── SoundManager.swift    # System sound notifications
├── Views/
│   ├── NotchContentView.swift  # Main UI (pill + bubble panel)
│   ├── PixelElements.swift     # Sprites, bars, dividers, shapes
│   └── PixelTheme.swift        # CRT color palette + fonts
└── Window/
    └── NotchWindow.swift   # NSPanel positioning in notch
```

**Data flow:**

```
Claude Code hook → writes JSON → ~/.atoll/sessions/{id}.json
                                        ↓
                              FileWatcher detects change
                                        ↓
                              SessionManager.reload()
                                        ↓
                              SwiftUI re-renders notch UI
```

## Hook Events

The hook script (`hooks/event.sh`) captures:

| Event | Status | Trigger |
|-------|--------|---------|
| `PreToolUse` | running | Agent starts using a tool |
| `PostToolUse` | running | Agent finishes a tool call |
| `Notification` | waiting | Agent needs user attention |
| `Stop` | completed | Session ends (auto-cleaned after 5s) |

## Uninstall

```bash
make uninstall
```
