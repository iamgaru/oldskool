# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

OldSkool is a modern SwiftUI watchOS app that provides a retro terminal aesthetic on Apple Watch. Inspired by TermiWatch, this app displays system information, health metrics, and other data in a command-line style interface.

## Technology Stack

- **Platform**: watchOS (deployment target 9.0; developed against watchOS 27 with Xcode 27)
- **Framework**: SwiftUI (native, no legacy dependencies)
- **Language**: Swift with async/await
- **Target Device**: Apple Watch Series 7+ (45mm optimized)
- **Dependencies**: 100% native Apple frameworks (no third-party dependencies)

## Development Commands

This is a standard Xcode watchOS project. Use Xcode for development:

```bash
# Open project in Xcode
open OldSkool.xcodeproj

# Shortcuts (see Makefile): build, release, install, test, ui-test, check, gif, icon, clean
make            # lists them
make check      # simulator build + unit tests
make install    # personal build onto the paired watch

# Or directly
xcodebuild -project OldSkool.xcodeproj -scheme "OldSkool Watch App" -destination "platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)"
```

## Architecture

### Core Components

- **ContentView**: Main terminal screen. Shows the visible rows, refreshes data on wake and every five minutes, and opens Settings on a long press
- **TerminalWidget**: Protocol for a row (`label`, `title`, `value`, `isLoading`); `TerminalWidgetRow` renders it
- **WidgetKind**: The available rows, in display order
- **AppSettings / SettingsView**: Stock ticker and which rows are shown, stored with `@AppStorage`
- **Services**: `HealthService`, `OldSkoolWeatherService`, `StockService` (all `@MainActor`)
- **Always on**: no extended runtime session (App Review allows those only for their intended use). Rows dim with `isLuminanceReduced`; users set Return to Clock to 1 hour for OldSkool. Debug builds define `PERSONAL_BUILD` and use `Info-Personal.plist`, which adds an Always on switch (`KeepAwakeSession`, a workout session with no builder). Keep all of it behind `#if PERSONAL_BUILD` so Release builds never include it
- **TerminalTheme**: Consistent styling (monospace font, green text)

### Rows

Time, date, battery, weather, steps, heart rate, activity (calories/exercise/stand), stock and system. Each row can be hidden in Settings; hidden rows are not refreshed.

### Data Integration

- **HealthKit**: Steps, heart rate and activity for today
- **WeatherKit**: Current temperature. The App ID needs WeatherKit under both Capabilities and App Services, or requests fail with HTTP 401
- **URLSession**: Stock price from Yahoo Finance for the configured ticker (default `AXQ.AX`)
- **WKInterfaceDevice**: Battery and system info

### Data Rules

- Never show made-up values: missing data shows `--`, a failed weather fetch shows `?`
- Weather and stock are fetched at most once every five minutes; a row that has not loaded retries at most once a minute

## Design Principles

- **Terminal Aesthetic**: Monospace fonts, green text on black background
- **Modern APIs**: Use latest watchOS capabilities and async/await
- **No Dependencies**: Pure Swift/SwiftUI implementation
- **Series 7+ Optimized**: Take advantage of larger screen real estate
- **Accessibility**: Support VoiceOver and accessibility features

## File Structure

```
OldSkool/
├── OldSkool Watch App/
│   ├── ContentView.swift          # Main terminal screen
│   ├── Models/
│   │   ├── TerminalWidget.swift   # Row protocol and TerminalWidgetRow
│   │   ├── WidgetKind.swift       # Available rows
│   │   └── AppSettings.swift      # Settings keys and helpers
│   ├── Views/
│   │   ├── SettingsView.swift     # Ticker and row visibility
│   │   └── Widgets/               # One file per row
│   ├── Services/                  # HealthKit, WeatherKit, stock data
│   └── Utilities/
│       └── TerminalTheme.swift    # Styling constants
├── OldSkool Watch AppTests/       # Swift Testing unit tests
└── OldSkool.xcodeproj
```

## Key Implementation Notes

- Use `@State` and `@StateObject` for SwiftUI state management
- Implement proper async/await patterns for data fetching
- Follow Apple's Human Interface Guidelines for watchOS
- Maintain consistent terminal styling across all widgets
- Handle watch sleep/wake states appropriately
- Optimize for battery life with efficient update cycles