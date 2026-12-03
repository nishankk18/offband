<div align="center">

<img src="docs/offband/logo.svg" alt="Offband" width="96" height="96">

# Offband

### Your WHOOP strap, read on your own iPhone. No account, no cloud, and a coach that runs on the device.

Offband pairs with a WHOOP 4.0, 5.0 or MG over Bluetooth, keeps every reading in a database on your phone, and turns it into three daily scores, sleep, trends and plain-language coaching.

<p>
  <img alt="Platform: iOS 17+" src="https://img.shields.io/badge/platform-iOS%2017%2B-4C9BFF?style=flat-square">
  <img alt="Works with WHOOP 4.0, 5.0 and MG" src="https://img.shields.io/badge/works%20with-WHOOP%204.0%20%C2%B7%205.0%20%C2%B7%20MG-A9C4DE?style=flat-square">
  <img alt="Local first" src="https://img.shields.io/badge/data-on%20your%20phone-F5C542?style=flat-square">
  <img alt="No account" src="https://img.shields.io/badge/account-none-F5C542?style=flat-square">
  <a href="LICENSE"><img alt="License: PolyForm Noncommercial 1.0.0" src="https://img.shields.io/badge/license-PolyForm%20Noncommercial%201.0.0-6B737B?style=flat-square"></a>
  <a href="#built-on-noop"><img alt="Built on NOOP" src="https://img.shields.io/badge/built%20on-NOOP-6B737B?style=flat-square"></a>
</p>

<p>
  <a href="https://github.com/nishankk18/offband/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/nishankk18/offband?style=flat-square&color=F5C542&logo=github&logoColor=white&label=stars"></a>
  <a href="https://github.com/nishankk18/offband/commits/main"><img alt="Last commit" src="https://img.shields.io/github/last-commit/nishankk18/offband?style=flat-square&color=4C9BFF"></a>
  <a href="https://github.com/nishankk18/offband/issues"><img alt="Open issues" src="https://img.shields.io/github/issues/nishankk18/offband?style=flat-square&color=A9C4DE"></a>
</p>

<p>
  <a href="#what-you-get"><strong>Features</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#screens"><strong>Screens</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#build-it"><strong>Build it</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#how-your-data-moves"><strong>Privacy</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#questions"><strong>FAQ</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#built-on-noop"><strong>Credits</strong></a>
</p>

<br>

<img src="docs/offband/today.png" alt="Today: the latest coach note above three rings for Charge, Effort and Rest" width="230">
&nbsp;&nbsp;
<img src="docs/offband/coach.png" alt="Coach: an afternoon check-in written by the on-device model" width="230">
&nbsp;&nbsp;
<img src="docs/offband/sleep.png" alt="Sleep: last night's score, bedtime and wake time" width="230">

<p><em>Today with the latest coach note and three rings &middot; the on-device Coach &middot; last night's sleep</em></p>

<p>⭐ <em>Free for personal use. If Offband is useful to you, a star helps other strap owners find it.</em></p>

</div>

---

## Why Offband

| 0 | 0 | 3 | 3 | 22 | 2,323 |
| :---: | :---: | :---: | :---: | :---: | :---: |
| servers | accounts | scores on one screen | coach briefs a day | fixes on top of the base app | automated tests passing |

You bought the strap, so the numbers it records are yours. Offband reads them straight from the strap and works them out on the phone:

- **Nothing leaves the phone by default.** There is no Offband server, no sign-up and no tracking.
- **Three scores you can read at a glance.** Charge (how recovered you are), Effort (how much strain today) and Rest (how last night went), each on its own ring.
- **A coach with no API key.** On an iPhone with Apple Intelligence, the Coach runs on Apple's on-device model. Your numbers are not sent anywhere.

> [!IMPORTANT]
> Offband is an independent project. It is **not affiliated with, endorsed by, or connected to WHOOP, Inc.** "WHOOP" is used only to name the straps it works with. It is **not a medical device**; every score is an estimate. See [`DISCLAIMER.md`](DISCLAIMER.md).

## What you get

### New in Offband

| Feature | What it does |
| :--- | :--- |
| **On-device Coach** | A Coach provider that uses Apple's Foundation Models framework: no key, no network. Long chats are trimmed to fit the model, keeping your data summary and newest question. If Apple Intelligence is off or still downloading, the setup card says so. |
| **Three briefs a day** | A morning brief (07:00), an afternoon check-in (13:00) and an evening wind-down (21:30), at times you can change. Only the latest one that is due is written, so a phone that slept through a slot does not deliver it late. |
| **Briefs where you look** | The latest brief appears as a card on Today, in the Coach chat, in a notification and on a Home Screen widget. |
| **Three-ring Today** | Charge, Effort and Rest as three equal rings in a row, which brings your key metrics above the fold. |
| **Quieter look** | Flat surfaces, hairlines and the system typeface; the animated sky is off by default and still available in Settings. |
| **ECG reading (MG, experimental)** | Draws the strap's filtered trace as it streams, shows contact and signal quality, and saves readings to Files. It reads no rhythm classification. |
| **Blood pressure** | Shows cuff readings from Apple Health on demand. Nothing is stored or written back. |
| **Honest numbers** | The Coach is told which of today's figures are missing and is asked not to invent them. A live heart-rate banner only shows during a workout. |

<details>
<summary><strong>Fixes on top of the base app (22)</strong></summary>

<br>

| Area | Fix |
| :--- | :--- |
| Strap | History filed under an archived strap entry; a 5.0/MG labelled "WHOOP 4.0" before the scan decided |
| Strap | A one-shot buzz on 5.0/MG also ran and cleared the stored alarm |
| Strap | The restored 5.0/MG battery estimate used the 4.0 rated life |
| Strap | "Clock latched" read a placeholder zero as a 1970 date |
| Backups | Backups now zip a consistent snapshot of the database, not the live file |
| Backups | A restore's rollback copy now includes rows still waiting in the write-ahead log |
| Backups | A failed re-export no longer deletes the previous backup |
| Live | The live stream starts when the strap connects after the tab is already open |
| ECG | Stops on disconnect, blocks Start during a history sync, confirms before enabling ECG commands |
| Today | Workout suggestion and journal reminder cards never loaded |
| Today | Clipped labels fixed; tiles named Charge and Effort |
| Sleep | A night that starts before 20:00 no longer counts as a nap |
| Sleep | One efficiency figure per night, from one source |
| Stress | No stress score until the baseline has its first nights; a recalibrated baseline is honoured |
| Charts | Scrubbing a bar chart no longer switches tab or flips the day |
| Apple Health | Indoor machine workouts keep their sport type and indoor flag |
| Apple Health | A workout copied back from Health under another sport no longer shows twice |
| Light mode | Numbers drawn over a ring use the primary text colour |
| Onboarding | No longer says "You're connected" with no strap |
| Dates | Day captions showed the previous day in time zones behind UTC |
| Copy | Empty metric pages now say strap metrics fill in by themselves |
| Experiments | The baseline counts explicit "No" days only |

</details>

### From the base app

Offband keeps everything [NOOP](https://github.com/ryanbr/noop) already does on iPhone:

| Area | Included |
| :--- | :--- |
| **Scores** | Recovery, strain, HRV and sleep worked out on the phone from published methods |
| **Sleep** | Sessions, stages, efficiency, resting heart rate, past nights |
| **Trends** | Week and month views, a shareable one-page PDF report |
| **Live** | Real-time heart rate from the strap |
| **Workouts** | Detected and manual sessions with heart-rate zones |
| **Training tools** | Haptic breathing sessions and a silent interval timer, using the strap's buzzer |
| **Insights** | Correlations from your own history, a daily mood check-in, stress view |
| **Your history** | Import a WHOOP CSV export or an Apple Health export once |
| **Apple Health** | Optional two-way sync |
| **Coach, your key** | Bring your own Anthropic, OpenAI or OpenAI-compatible key, including a local model |
| **Widgets** | Home Screen widgets and a Live Activity during sync |

The full guide to those screens lives in the [NOOP README](https://github.com/ryanbr/noop#features).

## Screens

<table width="100%">
<tr>
<td align="center" valign="top" width="25%">
<img src="docs/offband/today.png" alt="Today screen"><br>
<strong>Today</strong><br>
<em>Latest coach note, three rings, key metrics</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/coach.png" alt="Coach screen"><br>
<strong>Coach</strong><br>
<em>Afternoon check-in from the on-device model</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/sleep.png" alt="Sleep screen"><br>
<strong>Sleep</strong><br>
<em>Last night's score, bedtime, wake time</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/trends.png" alt="Trends screen"><br>
<strong>Trends</strong><br>
<em>The week in review</em>
</td>
</tr>
</table>

<p align="center"><sub>Screens are from the iOS simulator with the app's built-in demo data. The WHOOP label on a ring names where that reading came from.</sub></p>

## Offband or NOOP?

Offband is a fork, and it is narrower on purpose.

| | Offband | NOOP |
| :--- | :--- | :--- |
| Focus | iPhone, daily use with a WHOOP MG | iPhone, Android and Mac |
| On-device Coach | Yes | Bring your own key |
| Scheduled briefs | Three a day | One a day |
| Today | Three rings | One ring |
| Ready-made downloads | No, build from source | Yes, for all three platforms |
| Tested on real hardware | WHOOP MG only | WHOOP 4.0, 5.0 and MG |
| Android and Mac | Code is included but not changed or tested here | Maintained |
| Apple Watch app | Not embedded in this build | Included |

If you want Android, a Mac app or a ready-made download, use [NOOP](https://github.com/ryanbr/noop).

## Strap support

| Strap | Status in Offband |
| :--- | :--- |
| WHOOP MG | Used daily by the maintainer |
| WHOOP 5.0 | Same Bluetooth protocol as the MG; not tested here |
| WHOOP 4.0 | Supported by the base app; not tested here |
| Oura Ring | Experimental in the base app; not tested here |

## Build it

There is no ready-made download. You build Offband in Xcode and install it on your own iPhone.

**You need:** a Mac with a recent Xcode, [XcodeGen](https://github.com/yonaskolb/XcodeGen), and an Apple ID (a free one works; apps signed with it expire after 7 days).

1. Get the code.

   ```bash
   git clone https://github.com/nishankk18/offband.git
   ```

   ```bash
   cd offband
   ```

2. Give the build your own identifiers, so it does not collide with another copy.

   ```bash
   cp Config/BundleIdSecrets.example.xcconfig Config/BundleIdSecrets.xcconfig
   ```

   Open the new file and set `BUNDLE_ID_PREFIX` to something of your own, such as `com.yourname`.

3. Generate the Xcode project.

   ```bash
   xcodegen generate
   ```

4. Open `Strand.xcodeproj`, pick the **NOOPiOS** scheme, choose your team under Signing & Capabilities for the `NOOPiOS` and `NOOPiOSWidgets` targets, and run it on your iPhone.

On first launch the app asks for Bluetooth, then walks you through pairing. A new strap needs a few nights before every score fills in.

> [!NOTE]
> The on-device Coach needs an iPhone that supports Apple Intelligence, with it switched on. Everything else works without it. More detail on signing and sideloading is in [`docs/IOS.md`](docs/IOS.md).

## How your data moves

```mermaid
flowchart LR
    S[WHOOP strap] -- Bluetooth --> A[Offband on your iPhone]
    A --> D[(Database on the phone)]
    D --> R[Scores, sleep, trends]
    D --> C[On-device Coach]
    D -. only if you turn it on .-> H[Apple Health]
    D -. only with your own key .-> K[Cloud Coach provider]
```

| Path | Default | What is sent |
| :--- | :--- | :--- |
| Strap to phone | On | Readings over Bluetooth |
| On-device Coach | Off until you choose it | Nothing leaves the phone |
| Cloud Coach | Off until you add your own key | A short text summary of recent metrics and your question |
| Apple Health | Off | What you allow in the Health permission sheet |
| Update check | On | A request to GitHub for the base app's latest release; no health data. Turn it off in Settings, About. |

The complete list of network paths is in [`docs/PRIVACY_SECURITY.md`](docs/PRIVACY_SECURITY.md).

## Questions

<details>
<summary><strong>Do I need a WHOOP account or membership?</strong></summary>
<br>
Offband never signs in to WHOOP and never contacts WHOOP's servers. It talks to the strap you own. Using it may still be against WHOOP's terms of service; that is your call to make.
</details>

<details>
<summary><strong>Can I use Offband and the official app together?</strong></summary>
<br>
A strap holds one Bluetooth connection at a time, so only one app can be connected at any moment.
</details>

<details>
<summary><strong>Why does some text inside the app still say NOOP?</strong></summary>
<br>
The name under the icon and the main wordmark say Offband. Many deeper screens still use the base app's name. Renaming the rest is on the list below.
</details>

<details>
<summary><strong>Is the Coach accurate?</strong></summary>
<br>
It is a small language model reading a summary of your numbers. It can misread a figure. Treat a brief as a nudge and check the rings for the actual values.
</details>

<details>
<summary><strong>Can I sell it or ship it in a paid app?</strong></summary>
<br>
No. The license allows personal and other non-commercial use only.
</details>

## What's next

- [ ] Rename the remaining in-app text
- [ ] Check the brief widget and the evening brief on a real phone
- [ ] Make the Coach quote today's figures more reliably
- [ ] A ready-made `.ipa` for sideloading
- [ ] Bring the fork's changes to Android, or offer them to NOOP

## Contributing

Bug reports and pull requests are welcome.

- **Report a bug:** open an [issue](https://github.com/nishankk18/offband/issues) and say which strap, which iOS version, and what you expected to happen.
- **Send a change:** keep it to one thing, say how you tested it, and note whether it was tried on a real strap. Bluetooth behaviour cannot be proven by a build alone.
- **Never add** a command that could reset, wipe or update a strap, or anything that sends data to a server. [`AGENTS.md`](AGENTS.md) has the full ground rules.

If Offband saves you a subscription or just gives you your own numbers back, a ⭐ is the easiest way to help someone else find it.

## Built on NOOP

Offband is a fork of **[NOOP](https://github.com/ryanbr/noop)**, the offline WHOOP companion by the NoopApp project. The Bluetooth protocol code, the on-phone database, the score maths, the design system and most of the screens are NOOP's work. Offband adds the features and fixes listed above.

NOOP in turn stands on community interoperability research: [`johnmiddleton12/my-whoop`](https://github.com/johnmiddleton12/my-whoop) for the WHOOP 4.0 protocol and [`b-nnett/goose`](https://github.com/b-nnett/goose) for WHOOP 5.0 and MG. Full credits are in [`ATTRIBUTION.md`](ATTRIBUTION.md) and [`NOTICE`](NOTICE).

For current releases, Android and Mac builds, and the wider community, go to the canonical home: **[github.com/ryanbr/noop](https://github.com/ryanbr/noop)**.

## License

Offband is source-available under the [PolyForm Noncommercial License 1.0.0](LICENSE), the same license as NOOP: free to read, run, fork and change for personal and other non-commercial use. Commercial use is not granted.

- NOOP's code and docs: Copyright 2026 NoopApp.
- Offband's changes: Copyright 2026 the Offband contributors, under the same license.
- Bundled libraries keep their own licenses; see [`NOTICE`](NOTICE).

## Disclaimer

Offband is unofficial and non-commercial. It contains no WHOOP proprietary code, firmware, logos or assets. Heart rate, HRV, scores, sleep stages, SpO₂, skin temperature and the ECG trace are approximations, not clinically validated, and not medical advice. It is provided as-is, with no warranty. Read the full notice in [`DISCLAIMER.md`](DISCLAIMER.md).
