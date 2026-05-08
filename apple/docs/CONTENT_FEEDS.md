# Content Feeds — Roadmap

Strategic plan for feeds beyond the current Time / Weather / Calendar / Homework
baseline. Organised by *who buys it for what reason*.

Three buyer personas:
- **Teen** — the lycéen using the device daily
- **Parent** — the purchaser for direct-to-consumer
- **Institution** — boarding school, lycée, university residence

---

## Tier 1 — Must-have for credibility

These differentiate from a Google Nest Hub. Each is a "why I bought this" feature.

### Public transit (SNCF / RATP / regional)
- **Sources**: Île-de-France Mobilités (PRIM), SNCF Open Data, regional networks (TBM, TCL, RTM, etc.)
- **Why**: Lycéens commute. Knowing the bus is delayed before leaving home is the killer feature. Strike alerts are FR-market-specific and high-value.
- **Implementation**: protocol `TransitProviding` with per-network adapters. Most APIs are free with token registration.

### Class schedule + last-minute changes
- **Sources**: Pronote (scraping or partnership), Ecole Directe (stub already in `PHomework`), iCal export from school LMS
- **Why**: "Prof absent" is the single most-checked notification on a French teen's phone. Owning that moment owns the morning routine.
- **Implementation**: extend `HomeworkProviding` into `SchoolDayProviding` with class slots + cancellations.

### Cantine menu
- **Sources**: Restoria, Sodexo, Elior public APIs; per-school CMS scraping; manual upload as fallback
- **Why**: Trivial integration cost, high daily engagement, no equivalent on competitor devices.
- **Implementation**: protocol `MealServiceProviding`. Cache aggressively (menus update weekly).

---

## Tier 2 — Daily engagement drivers

What makes users come back after the novelty wears off.

| Feed | Source | Implementation cost |
|------|--------|---------------------|
| **Curated news headlines** | `1jour1actu` for collégiens, *Brut* / *Le Monde Junior* / *France Info* for lycéens. EN: BBC, NPR. | Low — RSS / NewsAPI |
| **Sports scores** | ESPN public, TheSportsDB | Low |
| **Holiday countdown** | `data.gouv.fr` *vacances scolaires* by zone (A / B / C) | Low — static data |
| **Bac / exam countdown** | Computed from user's filière + year | Local only |
| **Sunrise / sunset + lunar phase** | Open astronomical APIs | Low |
| **Quote / fact of the day** | Wikiquote, Wikipédia *Le saviez-vous* | Low |
| **Pollen + air quality** | RNSA, AirParif, Atmo regional | Low — public APIs |

---

## Tier 3 — Institutional unlock (B2B)

These are what sell to a boarding-school director. They convert a €99 home gadget
into a recurring per-room licensing product.

### Admin broadcast
Web console (or simple iPad app) where staff push announcements to every room.
*"Évacuation à 14h"*, *"Messe à 18h"*, *"Le dîner est servi"*.
- Single biggest reason a school adopts the product.
- Architecturally: same pattern as `CalendarRelayServer` (Bonjour + JSON over local TCP).

### Synced wake-up / lights-out
All rooms play the same announcement at 7h00 and 22h00. Replaces dorm bells.
Configurable per-house (junior vs. terminale schedules).

### Emergency override
Fire alarm / lockdown / evacuation supersedes any current playback. Bypasses
"Do Not Disturb" and language preferences. **Liability-grade.** Must be tested
under load.

### Visitor / package arrival
Reception scans visitor or package → target room receives:
*"Vous avez une visite à l'accueil."* / *"Un colis vous attend à la loge."*

### House rules schedule
Quiet hours, washing-machine slots, common-room reservations, prep hours.
Low implementation cost, high stickiness — students check the device instead
of pestering staff.

### Chapel / mass / prayer times
For religious institutions. Trivial to add as a recurring local schedule.

---

## Tier 4 — Wellness / nice-to-have

Useful but won't drive purchase decisions.

- **Pomodoro / study timer** — local-only, no feed
- **Habit tracker** — water, sleep, screen-off streak — local only
- **Birthdays from contacts** — local source (CardDAV / EventKit)
- **Mood / wellness check-in** — privacy-sensitive, design carefully

---

## Sequencing recommendation

Ship in this order to maximise market signal per unit of work:

1. **Public transit** — one Tier-1 feed beyond the baseline. Highest "can't live without it" value per integration hour. SNCF + IDFM cover most of the addressable French market.
2. **Cantine menu** — cheapest Tier-1, immediate stickiness, easy demo for schools.
3. **Admin broadcast** — first Tier-3 feature. Unlocks the B2B sales motion. Builds on existing Bonjour relay infrastructure.
4. **Holiday + bac countdown** — Tier-2 charm; trivial; gives the device personality.
5. **Pronote/EcoleDirecte real integration** — replaces the homework mock; keeps users awake to the device.
6. Remaining Tier-2 and Tier-3 features in parallel based on customer asks.

---

## Architectural pattern

Each feed should follow the existing provider-protocol pattern in `PCore`:

```
public protocol XxxProviding: Sendable {
    func current() async throws -> XxxSnapshot
}
```

…with a real implementation, a `MockXxxProvider` for previews/tests, and a
mapping in `AppEnvironment.makeXxx` so swapping is a one-line change. Real
implementations live in their own framework module (e.g. `PTransit`,
`PMeals`, `PBroadcast`) so a school deployment can omit the modules it
doesn't license.
