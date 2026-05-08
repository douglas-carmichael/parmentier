# Parmentier

SwiftUI app for macOS and tvOS — a bilingual (FR/EN) ambient dashboard that
announces the time, weather, schedule, and homework throughout the day with
hybrid audio (bundled MP3 jingles + AVSpeechSynthesizer TTS).

Named after Antoine-Augustin Parmentier (1737–1813), who fed France's young by
championing the humble potato when nobody trusted it.

## Architecture

The app is split into small, focused frameworks, each multi-platform
(macOS + tvOS). Provider protocols live in `PCore`, so swapping a mock for a
real backend is a one-line change in `AppEnvironment`.

```
Parmentier (app)        ParmentierTV (app)
        │                       │
        ▼                       ▼
├── PDashboardUI      — SwiftUI tiles
├── PScheduler        — half-hour clock, announcement composer, orchestrator
│   ├── PAudio        — MP3 player (AVAudioPlayer) + TTS (AVSpeechSynthesizer)
│   └── PCore         — models, protocols, Bilingual / AppLanguage
├── PWeather          — WeatherKit + Mock
├── PCalendar         — EventKit (macOS) + LocalNetworkRelay + Mock
└── PHomework         — MockHomeworkProvider (Ecole Directe stub ready)
```

## Build

```sh
brew install xcodegen   # one-time
xcodegen generate
open Parmentier.xcodeproj
```

Or from the command line:

```sh
# macOS
xcodebuild -project Parmentier.xcodeproj -scheme Parmentier \
           -configuration Debug -destination 'platform=macOS' build

# tvOS Simulator
xcodebuild -project Parmentier.xcodeproj -scheme ParmentierTV \
           -configuration Debug -destination 'platform=tvOS Simulator,name=Apple TV' build
```

## Bilingual

Toggle FR/EN in **Settings** (`⌘,` on macOS, gear button on tvOS). The TTS
picks the best available system voice for the chosen language. Bundled MP3
jingles are French-only; in English mode all spoken content falls back to TTS
while language-neutral SFX (notif, sncf, ratp) continue to play.

## Real backends

- **WeatherKit** — requires a paid Apple Developer account and the WeatherKit
  capability on the app's bundle ID. Switch the source in Settings once the
  entitlement is in place.
- **EventKit** (macOS only) — first launch prompts for Calendar access.
  tvOS gets calendar events via the `LocalNetworkCalendarReader`, which
  discovers a Mac running Parmentier on the same Wi-Fi via Bonjour.
- **Ecole Directe** — `EcoleDirecteProvider` is a typed stub.
  Implement the network calls in
  `Modules/PHomework/Sources/PHomework/EcoleDirecteProvider.swift`.

## Project layout

```
apple/
├── project.yml                            # XcodeGen spec — single source of truth
├── App/
│   ├── Shared/                            # AppEnvironment, AppSettings
│   ├── macOS/                             # ParmentierApp, DashboardView, SettingsView,
│   │                                      # Info.plist, entitlements
│   └── tvOS/                              # ParmentierTVApp, TVDashboardView, TVSettingsView,
│                                          # Info.plist
├── Modules/                               # Internal frameworks
│   ├── PCore/
│   ├── PAudio/
│   ├── PWeather/
│   ├── PCalendar/
│   ├── PHomework/
│   ├── PScheduler/
│   └── PDashboardUI/
├── Resources/
│   └── Sounds/                            # Bundled MP3 jingles
└── docs/
    └── CONTENT_FEEDS.md                   # Roadmap for additional feeds
```
