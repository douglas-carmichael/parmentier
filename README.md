# Parmentier

A bilingual (FR/EN) ambient dashboard for macOS and tvOS that announces the
time, weather, schedule, and homework throughout the day with hybrid audio
(bundled MP3 jingles + AVSpeechSynthesizer TTS).

Named after Antoine-Augustin Parmentier (1737–1813), the French agronomist
who fed France's young by championing the humble potato when nobody trusted
it.

## Screenshots

<table>
  <tr>
    <td align="center"><strong>Français</strong></td>
    <td align="center"><strong>English</strong></td>
  </tr>
  <tr>
    <td><img src="apple/docs/screenshot_fr.png" alt="Tableau de bord Parmentier (FR)"></td>
    <td><img src="apple/docs/screenshot_en.png" alt="Parmentier dashboard (EN)"></td>
  </tr>
</table>

## Repository

The Apple SwiftUI implementation lives in [`apple/`](./apple/) — see its
README for build instructions and architecture.

## Origins

Parmentier is the SwiftUI rewrite of *Projet d'Ordinateur Central*, a
JavaScript/canvas web app that prototyped the half-hour announcement system
on a Raspberry Pi. Same idea, now native, modular, and dual-platform.

## Credits

- **Original developer:** Amaury Crocquefer &lt;amaury@crocque.fr&gt; — [lapatatedouce59/centralComputer](https://github.com/lapatatedouce59/centralComputer)
- **macOS / tvOS port:** Douglas Carmichael &lt;dcarmich@dcarmichael.net&gt;
