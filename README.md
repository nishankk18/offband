<div align="center">

<img src="docs/offband/logo.svg" alt="Offband" width="96" height="96">

# Offband

### Your WHOOP strap, read on your own iPhone. No account, no cloud, and a coach that runs on the device.

Offband pairs with a WHOOP 4.0, 5.0 or MG, an Oura ring, or a heart-rate strap over Bluetooth, keeps every reading in a database on your phone, and turns it into three daily scores, sleep, trends and plain-language coaching.

<p>
  <img alt="Platforms: iOS 17+ and Android 8+" src="https://img.shields.io/badge/platform-iOS%2017%2B%20%C2%B7%20Android%208%2B-4C9BFF?style=flat-square">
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
  <a href="#feature-tour"><strong>Tour</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#supported-bands-and-devices"><strong>Devices</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#why-offband-over-noop"><strong>vs NOOP</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#build-it-with-an-ai-agent"><strong>Build with AI</strong></a>
  &nbsp;&middot;&nbsp;
  <a href="#android"><strong>Android</strong></a>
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

<img src="docs/offband/today.png" alt="Today: the latest coach note above three rings for Charge, Effort and Rest" width="30%">
&nbsp;&nbsp;
<img src="docs/offband/coach.png" alt="Coach: an afternoon check-in written by the on-device model" width="30%">
&nbsp;&nbsp;
<img src="docs/offband/sleep.png" alt="Sleep: last night's score, bedtime and wake time" width="30%">

<p><em>Today with the latest coach note and three rings &middot; the on-device Coach &middot; last night's sleep</em></p>

<p>⭐ <em>Free for personal use. If Offband is useful to you, a star helps other strap owners find it.</em></p>

</div>

---

## Why Offband

| 0 | 0 | 3 | 3 | 24 | 2,325 |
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
<summary><strong>Fixes on top of the base app (24)</strong></summary>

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
| Coach | A brief written as the app opened was given no data and made figures up; it now waits for the day's numbers |
| Coach | A brief states today's figures outright and uses the live effort the ring shows; a workout's effort is labelled as that session's |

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

## Feature tour

Every screen below is the real app, running on demo data.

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
<em>Runs on the phone, no API key</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/sleep.png" alt="Sleep screen"><br>
<strong>Sleep</strong><br>
<em>Score, bedtime, wake time, past nights</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/trends.png" alt="Trends screen"><br>
<strong>Trends</strong><br>
<em>Week in review and a shareable recap</em>
</td>
</tr>
</table>

<table width="100%">
<tr>
<td align="center" valign="top" width="25%">
<img src="docs/offband/workouts.png" alt="Workouts screen"><br>
<strong>Workouts</strong><br>
<em>Detected and manual sessions, effort by sport</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/stress.png" alt="Stress screen"><br>
<strong>Stress</strong><br>
<em>Autonomic load through your waking day</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/insights.png" alt="Insights screen"><br>
<strong>Insights</strong><br>
<em>A daily journal that learns what moves your scores</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/explore.png" alt="Explore screen"><br>
<strong>Explore</strong><br>
<em>Every signal, one tap deep</em>
</td>
</tr>
</table>

<table width="100%">
<tr>
<td align="center" valign="top" width="25%">
<img src="docs/offband/compare.png" alt="Compare screen"><br>
<strong>Compare</strong><br>
<em>Overlay any signals on one timeline</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/charge-breakdown.png" alt="Charge breakdown screen"><br>
<strong>Charge breakdown</strong><br>
<em>What pushed today's score up or down</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/fitness-age.png" alt="Fitness Age screen"><br>
<strong>Fitness Age</strong><br>
<em>VO₂ max estimate against your age</em>
</td>
<td align="center" valign="top" width="25%">
<img src="docs/offband/vitality.png" alt="Vitality screen"><br>
<strong>Vitality</strong><br>
<em>A wellness estimate from your habits</em>
</td>
</tr>
</table>

| Screen | What you can do there |
| :--- | :--- |
| **Today** | See Charge, Effort and Rest on three rings, read the latest coach note, start a session, and scan your key metrics. |
| **Coach** | Ask about your numbers in plain language. Get a morning brief, an afternoon check-in and an evening wind-down. |
| **Sleep** | Last night's score, time asleep, bedtime and wake time, sleep marks, alarms, and every past night. |
| **Trends** | Weekly and monthly views of all three scores, what changed, and a one-page recap to share. |
| **Live** | Real-time heart rate from the strap, plus an ECG reading on the WHOOP MG. |
| **Workouts** | Start or add a workout, see detected sessions, time in each heart-rate zone and effort by sport. |
| **Stress** | A stress level through the day, with resting heart rate, HRV and calm time against your baseline. |
| **Insights** | Answer a short daily journal and see which habits help or hurt your Charge. |
| **Explore** | Open any single metric, from average heart rate to VO₂ max, and follow it over time. |
| **Compare** | Overlay two to four signals on one chart to see how they move together. |
| **Charge breakdown** | See what shaped today's Charge: HRV, resting heart rate, sleep, breathing rate, skin temperature. |
| **Fitness Age and Vitality** | A VO₂ max estimate, a fitness age, and a wellness score, all worked out on the phone. |
| **Breathe and Intervals** | Paced breathing and a silent interval timer that buzz on your wrist. |
| **Blood pressure** | Cuff readings from Apple Health in one place. |
| **Devices** | Pair several bands and straps and switch between them. |
| **Widgets** | Scores, stress and the latest coach note on the Home Screen. |

<p align="center"><sub>Screens are from the iOS simulator with the app's built-in demo data. The WHOOP label on a ring names where that reading came from.</sub></p>

## Why Offband over NOOP

Offband starts from NOOP and adds what a daily iPhone user was missing.

| | Offband | NOOP |
| :--- | :--- | :--- |
| Coach with no API key | ✅ Runs on the iPhone with Apple's on-device model | Needs your own cloud key or a local server |
| Scheduled coach notes | ✅ Three a day: morning, afternoon, evening | One a day |
| Notes where you look | ✅ Also a card at the top of Today | Notification, chat and widget |
| Today at a glance | ✅ Three rings in one row, metrics above the fold | One large ring |
| ECG reading screen for the MG | ✅ Live trace, contact and quality, saved readings | ECG commands, no reading screen |
| Blood pressure | ✅ Cuff readings from Apple Health | Not shown |
| Safer backups | ✅ Consistent snapshots; rollback keeps recent rows | Zipped the live database |
| Extra fixes | ✅ 24 on top of the base app | — |

Where NOOP is still the better pick:

| | Offband | NOOP |
| :--- | :--- | :--- |
| Android | Builds from this repo under the Offband name; none of the iPhone additions yet | ✅ Maintained, with a ready-made APK |
| Mac | Code included, not changed or tested here | ✅ Maintained |
| Ready-made downloads | None; build it yourself or let an AI agent do it | ✅ For all three platforms |
| Apple Watch app | Not embedded in this build | ✅ Included |
| Hardware tested | WHOOP MG | ✅ WHOOP 4.0, 5.0 and MG, plus a large community |

<sub>Compared with NOOP 12.1.0, the version Offband forked from. NOOP keeps moving and may have added some of this since.</sub>

If you want a Mac app or a ready-made download for any platform, use [NOOP](https://github.com/ryanbr/noop).

## Supported bands and devices

Offband is not WHOOP-only. One app can hold several devices and switch between them.

<p align="center">
<img src="docs/offband/add-device.png" alt="Add a device: WHOOP 5.0 and MG, WHOOP 4.0, heart-rate strap, gym equipment, Oura ring, Amazfit" width="250">
&nbsp;&nbsp;
<img src="docs/offband/devices.png" alt="Devices: a Polar H10 and a WHOOP paired side by side" width="250">
</p>

| Device | Connection | What you get | Status |
| :--- | :--- | :--- | :--- |
| **WHOOP MG** | Bluetooth | Live heart rate, history sync, sleep, scores, ECG reading | ✅ Full. Used daily by the maintainer. |
| **WHOOP 5.0** | Bluetooth | Live heart rate, history sync, sleep, scores | ✅ Full. Same protocol as the MG. |
| **WHOOP 4.0** | Bluetooth | Live heart rate, history sync, sleep, scores | ✅ Full |
| **Polar straps** (for example H10, Verity Sense) | Standard Bluetooth heart-rate service | Live heart rate and beat-to-beat intervals for HRV | ✅ Works |
| **Wahoo straps** (for example TICKR) | Standard Bluetooth heart-rate service | Live heart rate and beat-to-beat intervals | ✅ Works |
| **Coospo straps** | Standard Bluetooth heart-rate service | Live heart rate and beat-to-beat intervals | ✅ Works |
| **Garmin HRM straps** | Standard Bluetooth heart-rate service | Live heart rate and beat-to-beat intervals | ✅ Works |
| **Amazfit Helio** (heart-rate broadcast) | Standard Bluetooth heart-rate service | Live heart rate | ✅ Works |
| **Any other strap with the standard heart-rate service** | Standard Bluetooth heart-rate service | Live heart rate; intervals if the strap sends them | ✅ Works |
| **Gym equipment** (treadmill, indoor bike, rower, cross-trainer) | Bluetooth FTMS | Live workout data from the machine | ✅ Works |
| **Garmin watches** | Broadcast Heart Rate mode | Live heart rate | 🧪 Experimental |
| **Amazfit and Zepp bands** | Bluetooth | Live heart rate where the band exposes it | 🧪 Experimental |
| **Xiaomi Smart Band 8, 9, 10** | Bluetooth, or Mi Fitness import | Live heart rate on bands that need no pairing; history by import | 🧪 Experimental |
| **Oura Ring** (Gen 3; newer rings reported working) | Bluetooth, or cloud import | Overnight heart rate, sleep and activity, read locally | 🧪 Experimental. Replaces the Oura app while paired. |
| **Apple Watch and iPhone** | Apple Health | Workouts, sleep and heart data already in Health | ✅ Import and optional sync |

Bring your history too:

| Source | How |
| :--- | :--- |
| WHOOP app | Import the CSV export |
| Apple Health | Import `export.xml`, or connect Health directly |
| Oura | Cloud import, off until you connect it |
| Mi Fitness | Reads the Mi Fitness app's data on the phone |
| Cronometer, MacroFactor | Nutrition CSV import |

Not supported yet: Fitbit, and Garmin's deeper data (sleep, Body Battery). Both are researched in [`docs/DEVICE_SUPPORT_ROADMAP.md`](docs/DEVICE_SUPPORT_ROADMAP.md).

> [!NOTE]
> Device support comes from the base app. On this fork, only the WHOOP MG has been tested on real hardware. Scores, sleep staging and history sync need a WHOOP strap or an Oura ring; heart-rate straps give live heart rate and HRV.

## Build it with an AI agent

You don't need to know Xcode or Gradle. The repo ships with agent instructions ([`AGENTS.md`](AGENTS.md)), so a coding agent such as Claude Code can build and install it for you. Open your agent in an empty folder, plug in your phone, and paste one of these.

**iPhone**

```text
Clone https://github.com/nishankk18/offband and install it on my connected iPhone.
Read README.md and AGENTS.md first. Copy Config/BundleIdSecrets.example.xcconfig to
Config/BundleIdSecrets.xcconfig and ask me for my own bundle prefix and Apple team.
Run xcodegen generate, build the NOOPiOS scheme for my phone, install and launch it.
Do not change the license or notice files, and never send a strap any command that
could reset, wipe or update it.
```

**Android**

```text
Clone https://github.com/nishankk18/offband and install the Android app on my
connected phone. Read README.md and AGENTS.md first. Use JDK 17 and the Android SDK.
In the android folder run ./gradlew assembleFullDebug, then install the APK with adb.
Do not change the license or notice files, and never send a strap any command that
could reset, wipe or update it.
```

Want to look around with no strap? Ask for `assembleDemoDebug` instead: it builds a demo with 120 days of sample data.

## Android

The Android app builds from this repo with no signing key.

**You need:** JDK 17 and the Android SDK (platform 35). A phone with Android 8 or later and USB debugging on.

```bash
cd android
```

```bash
./gradlew assembleFullDebug
```

```bash
adb install app/build/outputs/apk/full/debug/app-full-debug.apk
```

> [!NOTE]
> Be clear about what this is. The Android app is the base app's Android client, built under the Offband name with its own app ID, so it installs beside NOOP instead of over it. It does **not** yet have the iPhone additions above: no on-device Coach, three briefs or three-ring Today. Most text inside it still says NOOP, and a self-built copy is labelled "Offband Staging". It has not been tested on a phone or a strap by this fork. There is no ready-made APK. More detail is in [`docs/ANDROID.md`](docs/ANDROID.md).

## Build it

Prefer to do the iPhone build by hand? You build Offband in Xcode and install it on your own iPhone.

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
<summary><strong>Why do a few places in the app still say NOOP?</strong></summary>
<br>
On purpose. The update check, the "What's new" history and the support and donation links all belong to the base project, so they keep its name. Everything else says Offband.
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

- [ ] Check the brief widget and the evening brief on a real phone
- [ ] A ready-made `.ipa` for sideloading
- [ ] Bring the iPhone additions and the rename to Android, or offer them to NOOP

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
