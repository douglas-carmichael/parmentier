# Central Computer — macOS / SwiftUI

SwiftUI macOS port of the Central Computer dashboard. Bilingual (FR/EN) with
hybrid audio (bundled MP3 jingles + AVSpeechSynthesizer TTS).

## Architecture

The app is intentionally split into small, focused frameworks. Each module
exposes a clean public API and depends on the layers below.

```
CentralComputer (app)
├── CCDashboardUI      — SwiftUI tiles
├── CCScheduler        — half-hour clock, announcement composer, orchestrator
│   ├── CCAudio        — MP3 player (AVAudioPlayer) + TTS (AVSpeechSynthesizer)
│   └── CCCore         — models, protocols, Bilingual / AppLanguage
├── CCWeather          — WeatherKit + Mock providers
├── CCCalendar         — EventKit + Mock providers
└── CCHomework         — MockHomeworkProvider (Ecole Directe stub ready)
```

Provider protocols live in `CCCore`, so swapping a mock for a real backend
is a single line in `AppEnvironment.makeWeather/Calendar/Homework`.

## Build

```sh
brew install xcodegen   # one-time
xcodegen generate
open CentralComputer.xcodeproj
```

Or from the command line:

```sh
xcodebuild -project CentralComputer.xcodeproj \
           -scheme CentralComputer \
           -configuration Debug \
           -destination 'platform=macOS' build
```

## Bilingual

Toggle FR/EN in **Settings** (`⌘,`). The TTS picks the best available
system voice for the chosen language. The bundled MP3 jingles are French
only; in English mode, all spoken content falls back to TTS while the
language-neutral SFX (notif, sncf, ratp) still play.

## Real backends

- **WeatherKit** — requires a paid Apple Developer account and the
  WeatherKit capability on the app's bundle ID. Switch the source in
  Settings once the entitlement is in place.
- **EventKit** — first launch will prompt for Calendar access.
- **Ecole Directe** — `EcoleDirecteProvider` is a typed stub. Implement
  the network calls in `Modules/CCHomework/Sources/CCHomework/EcoleDirecteProvider.swift`.

## Project layout

```
macos/
├── project.yml                       # XcodeGen spec — single source of truth
├── App/                              # SwiftUI shell + DI
│   ├── CentralComputerApp.swift
│   ├── DashboardView.swift
│   ├── SettingsView.swift
│   ├── AppEnvironment.swift
│   ├── AppSettings.swift
│   └── Resources/
│       ├── Info.plist
│       └── CentralComputer.entitlements
├── Modules/                          # Internal frameworks
│   ├── CCCore/
│   ├── CCAudio/
│   ├── CCWeather/
│   ├── CCCalendar/
│   ├── CCHomework/
│   ├── CCScheduler/
│   └── CCDashboardUI/
└── Resources/
    └── Sounds/                       # Bundled MP3 jingles
```
