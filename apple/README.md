# Parmentier

## English

SwiftUI app for macOS and tvOS — a bilingual (EN/FR) ambient dashboard that
announces the time, weather, schedule, and homework throughout the day with
hybrid audio (bundled MP3 jingles + AVSpeechSynthesizer TTS).

Named after Antoine-Augustin Parmentier (1737–1813), who fed France's young
by championing the humble potato when nobody trusted it.

### Architecture

The app is split into small, focused frameworks, each multi-platform
(macOS + tvOS). Provider protocols live in `PCore`, so swapping a mock for
a real backend is a one-line change in `AppEnvironment`.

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

### Build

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

### Bilingual

Toggle EN/FR in **Settings** (`⌘,` on macOS, gear button on tvOS). The TTS
picks the best available system voice for the chosen language. Bundled MP3
jingles are French-only; in English mode all spoken content falls back to
TTS while language-neutral SFX (notif, sncf, ratp) continue to play.

### Real backends

- **WeatherKit** — requires a paid Apple Developer account and the
  WeatherKit capability on the app's bundle ID. Switch the source in
  Settings once the entitlement is in place.
- **EventKit** (macOS only) — first launch prompts for Calendar access.
  tvOS gets calendar events via the `LocalNetworkCalendarReader`, which
  discovers a Mac running Parmentier on the same Wi-Fi via Bonjour.
- **Ecole Directe** — `EcoleDirecteProvider` is a typed stub.
  Implement the network calls in
  `Modules/PHomework/Sources/PHomework/EcoleDirecteProvider.swift`.

### Project layout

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

## Français

Application SwiftUI pour macOS et tvOS — un tableau de bord d'ambiance
bilingue (EN/FR) qui annonce l'heure, la météo, l'emploi du temps et les
devoirs tout au long de la journée avec un audio hybride (jingles MP3
intégrés + synthèse vocale AVSpeechSynthesizer).

Nommé d'après Antoine-Augustin Parmentier (1737–1813), qui a nourri la
jeunesse française en défendant l'humble pomme de terre quand personne ne
lui faisait confiance.

### Architecture

L'application est découpée en petits frameworks ciblés, chacun
multi-plateforme (macOS + tvOS). Les protocoles des fournisseurs (providers)
vivent dans `PCore`, donc échanger un mock pour un vrai backend est un
changement d'une ligne dans `AppEnvironment`.

```
Parmentier (app)        ParmentierTV (app)
        │                       │
        ▼                       ▼
├── PDashboardUI      — tuiles SwiftUI
├── PScheduler        — horloge semi-horaire, compositeur d'annonces, orchestrateur
│   ├── PAudio        — lecteur MP3 (AVAudioPlayer) + TTS (AVSpeechSynthesizer)
│   └── PCore         — modèles, protocoles, Bilingual / AppLanguage
├── PWeather          — WeatherKit + Mock
├── PCalendar         — EventKit (macOS) + LocalNetworkRelay + Mock
└── PHomework         — MockHomeworkProvider (stub Ecole Directe prêt)
```

### Compilation

```sh
brew install xcodegen   # une seule fois
xcodegen generate
open Parmentier.xcodeproj
```

Ou en ligne de commande :

```sh
# macOS
xcodebuild -project Parmentier.xcodeproj -scheme Parmentier \
           -configuration Debug -destination 'platform=macOS' build

# Simulateur tvOS
xcodebuild -project Parmentier.xcodeproj -scheme ParmentierTV \
           -configuration Debug -destination 'platform=tvOS Simulator,name=Apple TV' build
```

### Bilingue

Basculer EN/FR dans les **Réglages** (`⌘,` sur macOS, bouton engrenage sur
tvOS). La synthèse vocale choisit la meilleure voix système disponible pour
la langue choisie. Les jingles MP3 intégrés sont uniquement en français ;
en mode anglais tout le contenu parlé bascule vers la TTS tandis que les
effets sonores neutres (notif, sncf, ratp) continuent à jouer.

### Vrais backends

- **WeatherKit** — nécessite un compte Apple Developer payant et la
  capability WeatherKit sur le bundle ID de l'application. Changer la
  source dans les Réglages une fois l'entitlement en place.
- **EventKit** (macOS uniquement) — le premier lancement demande l'accès au
  Calendrier. tvOS récupère les événements via `LocalNetworkCalendarReader`,
  qui détecte un Mac exécutant Parmentier sur le même Wi-Fi via Bonjour.
- **Ecole Directe** — `EcoleDirecteProvider` est un stub typé. Implémenter
  les appels réseau dans
  `Modules/PHomework/Sources/PHomework/EcoleDirecteProvider.swift`.

### Arborescence du projet

```
apple/
├── project.yml                            # spec XcodeGen — source de vérité unique
├── App/
│   ├── Shared/                            # AppEnvironment, AppSettings
│   ├── macOS/                             # ParmentierApp, DashboardView, SettingsView,
│   │                                      # Info.plist, entitlements
│   └── tvOS/                              # ParmentierTVApp, TVDashboardView, TVSettingsView,
│                                          # Info.plist
├── Modules/                               # frameworks internes
│   ├── PCore/
│   ├── PAudio/
│   ├── PWeather/
│   ├── PCalendar/
│   ├── PHomework/
│   ├── PScheduler/
│   └── PDashboardUI/
├── Resources/
│   └── Sounds/                            # jingles MP3 intégrés
└── docs/
    └── CONTENT_FEEDS.md                   # feuille de route pour les flux additionnels
```
