# Stand Up Timer — Design Spec
_2026-05-12_

## Overview

A native macOS app that reminds the user to stand up at a configurable interval and tracks a standing duration. Built with SwiftUI. Future plan: add a menu bar icon for quick access.

## User Flow

1. App launches → floating window shows a countdown to the next stand-up
2. Interval fires → system notification + sound plays, floating window switches to alert state
3. User clicks "Start" → window switches to standing state, duration countdown begins
4. Duration ends → window returns to idle, interval restarts
5. User can click "Skip" on the alert to dismiss and restart the interval without standing

## States

| State | Description |
|-------|-------------|
| `idle` | Counting down to next stand-up. Shows "Stand up in HH:MM". Pause and settings buttons visible. |
| `alert` | Interval fired. Shows stand-up prompt, "Start" button, and "Skip" link. System notification + sound sent. |
| `standing` | Duration countdown active. Shows time remaining in green with a progress bar. "Done early" button ends the standing period immediately and returns to `idle`, restarting the interval. |

## Architecture

- **SwiftUI macOS app** — no standard window chrome
- **`NSPanel`** for the floating window: always-on-top (`NSWindow.Level.floating`), frameless, draggable by content, pinned to bottom-right corner on first launch
- **`TimerViewModel`** — `ObservableObject` owning all timer logic. Manages the state machine (`idle → alert → standing → idle`), fires `Timer.publish` events, sends `UNUserNotificationCenter` notifications, plays sound via `NSSound`
- **`ContentView`** — switches between the 3 state views based on `TimerViewModel.state`
- **`SettingsView`** — modal sheet with steppers for interval (minutes) and stand duration (minutes). Saves to `UserDefaults` on dismiss and immediately restarts the interval from zero using the new values

## Settings

| Setting | Default | Range |
|---------|---------|-------|
| Sit interval | 45 min | 1–120 min |
| Stand duration | 5 min | 1–30 min |

Persisted to `UserDefaults` under keys `standupInterval` and `standupDuration`.

## Notifications

- Uses `UNUserNotificationCenter` — requests permission on first launch
- Notification fires at the same moment the window switches to alert state
- Sound: system default alert sound (`NSSound.beep()` or named sound)

## Future Work

- Menu bar icon with pause/resume and quick access to settings (approach C from brainstorm)
