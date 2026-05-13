# Recalibrator

**Vibecoded with GLM4.6 and GPT-5.5 low. I don't know Swift, I just needed this app.**

A lightweight macOS background app that periodically shows full-screen recalibration prompts during a configurable daily time window. Designed to help maintain communication discipline by interrupting drift.

## Requirements

- macOS 13+ (Ventura or later)
- Xcode 15+ or Swift 5.9+ Command Line Tools

## Build

```bash
./build.sh
```

Produces `Recalibrator.app`.

## Run

```bash
open Recalibrator.app
```

The app runs as a menu bar item (target icon). No dock icon. From the menu bar you can trigger a prompt manually or open settings.

## Launch at Login (via LaunchAgent)

```bash
cp LaunchAgent/com.recalibrator.app.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.recalibrator.app.plist
```

To unload:

```bash
launchctl unload ~/Library/LaunchAgents/com.recalibrator.app.plist
```

## Defaults

| Setting | Default |
|---|---|
| Active window | 12:00 – 18:00 |
| Prompt interval | 60 – 120 minutes (random) |
| Prompts enabled | Yes |

## Configuration

Open **Settings** from the menu bar to change:

- Active time window start/end
- Min/max prompt interval
- Enable/disable prompts
- Edit prompt questions

## Data

All data is stored locally at `~/Library/Application Support/Recalibrator/` as JSON files:

- `logs.json` — prompt history (timestamp, question, action, optional note)
- `settings.json` — app configuration
- `questions.json` — custom prompt questions

No cloud, no sync, no network access.

## Architecture

```
MenuBarExtra → AppState → SchedulerService (30s polling + wake handling)
                         → PromptEngine (time window + random interval)
                         → PromptWindowManager (full-screen NSWindow overlay)
                         → StorageService (JSON on disk)
                         → SettingsStore (@Published settings)
```
