# RISE
**Regular Interval Standing Engine**

RISE is a lightweight, minimalist macOS app that reminds you to stand up at a configurable interval. Ideally for optimizing long desk-sessions.
It will show a countdown for tracking the stand/sit sessions.

---

## Themes

| Theme | Style |
|-------|-------|
| **R2D2** | Light blue — calm and focused |
| **Enterprise** | Slate grey — clean and neutral |
| **Yoda** | Forest green — fresh and natural |
| **Pikachu** | Dark & yellow — bold contrast for dark setups |

---

## How to Use

1. **Launch RISE** from your Applications folder
2. Click **Start** to begin the countdown
3. When the timer fires, a notification appears and the window switches to the alert state
4. Click **Start** to begin your standing period, or **Skip** to restart the countdown
5. Once your standing time is up, RISE automatically returns to the idle countdown
6. Click **Done early** at any time to end your standing session manually

### Settings

Click the **⚙** icon in the idle view to open settings:

- **Theme** — choose from R2D2, Enterprise, Yoda, or Pikachu
- **Sit interval** — how long to sit before a reminder (1–120 min, default 45)
- **Stand duration** — how long to stand when reminded (1–30 min, default 5)

---

## Installation

### Download

Download the latest `RISE.app` from the [Releases](../../releases) page and drag it to your Applications folder.

### Build from source

Requires Xcode 15+ and [xcodegen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
git clone git@github.com:kegelken/RISE.git
cd RISE
xcodegen generate
open StandUpTimer.xcodeproj
```

Then build and run with **⌘R** in Xcode.

---

## Requirements

- macOS 13.0 or later
