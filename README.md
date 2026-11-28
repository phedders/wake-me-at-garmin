# Wake Me At

A Connect IQ watch app for UK train journeys. Pick a station, start the app,
and the watch vibrates and/or beeps when you get close to it — so you can nap
without missing your stop.

Local development and testing target:

- **Garmin Venu 4 45 mm** (`venu445mm`)
- **Garmin Vivoactive 4** (`vivoactive4`)

The store package supports the wider compatible-device list in
`manifest.xml` (Fenix, Epix, Forerunner, Venu, Vivoactive, Instinct 3,
Enduro, MARQ and D2 families). The Instinct 2 / 2S / 2X / Crossover models are
excluded because this app exceeds their 96 KiB watch-app memory limit.

## How it works

The app ships with a table of UK National Rail stations (CRS three-letter
codes, name, latitude, longitude). While armed, it reads GPS position and
calculates the straight-line distance to the chosen station. When the distance
drops below the configured range the alert fires and repeats until it is
stopped.

The station table is compiled into the app: no phone, network or data
connection is needed while travelling.

## Settings

Settings are edited in Garmin Connect (or the Connect IQ store app / Garmin
Express) and sync to the watch:

| Setting | What it does | Default |
| --- | --- | --- |
| **Destination station code** | Three-letter CRS code, e.g. `CDS` for Coulsdon South. Press START on the watch to arm immediately. | empty |
| **Saved station codes** | Comma-separated shortlist shown in the on-watch picker, e.g. `CDS,BTN,VIC`. | empty |
| **Alert distance** | 100 m, 200 m, 300 m, 500 m, 800 m, 1 km, 1.6 km or 2 km. | 500 m |
| **Alert type** | Vibrate, Sound, or Vibrate + sound. | Vibrate + sound |

The destination can come from either the saved list (chosen on the watch) or
from an arbitrary station code entered on the watch, so the shortlist is
optional.

## On-watch controls

| Button | Main screen | Station picker | Code entry |
| --- | --- | --- | --- |
| **START / SELECT** | Arm tracking; while alerting, stop the alarm; while armed, cancel | Select | Next letter / confirm code |
| **UP / DOWN** | Open the station picker | Move selection | Change current letter |
| **BACK** | Cancel tracking, then exit | Back | Back one letter / back |

While alerting, the screen inverts, shows **WAKE UP** and the distance, and the
alert repeats every 15 seconds until you press START or BACK.

Arming turns on **adaptive GPS**. Far from the destination the app takes a
single fix every five minutes and leaves the GPS off in between; as the
remaining distance shrinks it checks every 2 min, 1 min, 30 s, 15 s and 10 s.
Within four times the alert range it checks every 5 s, and within twice the
range it switches to continuous updates so the stop cannot be missed. A
one-shot fix that does not arrive within 30 s is retried.

Tracking is shown as `Tracking`, or `Waiting for GPS...` until the first fix.
Two consecutive fixes inside the range are required before the alarm fires, to
avoid a single stray fix waking you early.

## Developer mode (test locations)

For testing without real GPS, turn on **Developer mode** in the Developer
section of the app settings. It is off by default.

For a build where it is already on:

```sh
make dev
```

This builds with the `devMode` property defaulting to true and restores
`resources/settings/properties.xml` afterwards.

When enabled:

- With no destination, **UP** or **DOWN** opens the seeded station picker
  (`CDS`, `BTN`, `VIC`, `WAT`). Pick one, then **DOWN** (or **MENU**) opens the
  Developer menu.
- The station picker is seeded with `CDS, BTN, VIC, WAT` if no saved stations
  are configured.
- Choosing a route replays synthetic GPS fixes every 2 seconds against the
  current destination:
  - **Approach: 3 km to 90 m** — halving distances, so the alarm fires.
  - **Pass 3 km to the side** — stays outside the largest 2 km range, so the alarm must not fire.
  - **Jump to station** — two fixes at the station.
  - **Use real GPS** — stop simulating and go back to the real receiver.
- The status line shows `SIM: <route>` while a seeded route is armed.

The seeded routes still go through the normal two-consecutive-fix rule, so this
also exercises the real alert logic. The developer menu is inert when
Developer mode is off.

## Building

The Connect IQ SDK is not required locally: `make` uses the Docker image
`ghcr.io/matco/connectiq-tester:v2.11.0`, which contains SDK 9.3 and the device
files.

```sh
make            # build both devices
make devices    # show target devices
make clean
```

Output:

```
bin/wake-me-at-venu445mm.prg
bin/wake-me-at-vivoactive4.prg
```

The first build creates a developer key in `build/` (keep it private). To try
the app in the Connect IQ simulator:

```sh
simulator &                       # start the simulator
monkeydo bin/wake-me-at-venu445mm.prg venu445mm
```

### Installing on the watch

`make build` names the artifacts after the project and the device:

```
bin/wake-me-at-venu445mm.prg
bin/wake-me-at-vivoactive4.prg
```

Copy the file to `GARMIN/APPS/` on the watch, keeping the same name:

```
GARMIN/APPS/wake-me-at-vivoactive4.prg
GARMIN/APPS/wake-me-at-venu445mm.prg
```

The on-device app name is `wake-me-at` (the manifest string resource).
If you prefer the watch menu to say "Wake Me At", change `AppName` in
`resources/strings/strings.xml`; the file names stay the same. Do not
install it as `vivoactive4.prg` or `venu445mm.prg`: that is the generic name
used by some IDE builds and it will be overwritten by the next app built for
the same device. Store-installed apps use a hash for the same reason.

If the watch is mounted, the helper copies it under the project name:

```sh
make install DEVICE=vivoactive4 DEST=/media/$USER/GARMIN
```

Remove any old `vivoactive4.prg` / `venu445mm.prg` from `GARMIN/APPS` once so
the old build cannot be confused with this one.

### Unit tests

The station lookup, distance/formatting helpers and the arm/alert state machine
have unit tests in `source/WakeMeAtTests.mc`. They are stripped from normal
builds.

```sh
make build UNIT_TEST=1            # compile with tests
simulator &                       # start the simulator
monkeydo bin/wake-me-at-venu445mm.prg venu445mm -t
```

The simulator prints a PASS/FAIL summary. The alert threshold test feeds
synthetic fixes through `Tracker.handleFix()` (two consecutive fixes inside the
range, ignoring poor-accuracy fixes).

## Release build and store upload

`VERSION` is the source of truth for the release version.

```sh
make test       # headless unit tests in the CI image
make build      # debug .prg for sideloading
make package    # release .iq containing every manifest product
make verify     # manifest/permission/package/store-asset checks
make assets     # regenerate the store icon and hero image
```

`make package` writes:

```
dist/wake-me-at-<version>.iq
dist/SHA256SUMS
```

The `.iq` is built with `-r` (release) and `-e` (export package), signed with
`build/developer_key.der`. Keep that key private and back it up: updates must be
signed with the same key, and the app ID must never change.

Store material lives in `store/`:

| Path | Purpose |
| --- | --- |
| `store/listing.md` | Copy/paste store description, devices, category, privacy summary |
| `store/privacy-policy.md` | Privacy policy to host publicly and link from the listing |
| `store/checklist.md` | Submission checklist, including physical-device tests |
| `store/assets/` | 500×500 store icon, on-device icons, 1440×720 hero image |
| `store/screenshots/<device>/` | Simulator captures at the device resolution |
| `store/release-notes/` | Release notes attached to tags and the store update |

Regenerate icons and the hero image with `make assets`. Capture new screenshots
from the simulator with **File → Save Screen Capture** (the resulting PNG is the
exact device resolution).

### CI and releases

`.github/workflows/ci.yml` builds the CI image, runs the headless unit tests,
builds both devices, packages the store `.iq`, runs the release checks and
uploads the artifacts.

`.github/workflows/release.yml` runs on a `v*` tag, requires
`CIQ_DEVELOPER_KEY_B64` (base64 of `developer_key.der`) in repository secrets,
packages the signed `.iq`, and attaches it with `SHA256SUMS` and both `.prg`
files to a GitHub release.

Store submission itself is manual: upload `dist/wake-me-at-<version>.iq` at the
Connect IQ developer dashboard and complete the listing using
`store/listing.md`. See `store/checklist.md`.

## Station data

The bundled data is generated from
[ellcom/UK-Train-Station-Locations](https://github.com/ellcom/UK-Train-Station-Locations),
which is derived from Network Rail / ORR open data published under the
[Open Government Licence](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).

There are 2,605 stations with coordinates. A small number of entries in the
source (bus links and proposed stations) have no coordinates and are skipped.

To update:

```sh
# replace tools/data/uk-train-stations.csv, then:
make stations
make
```

`tools/generate_stations.py` writes `source/Stations.mc`. The lookup is split
by first letter because a single 2,600-case switch overflows the Monkey C
compiler's branch offsets.

## Project layout

```
manifest.xml                     app id, products, permissions
monkey.jungle                    source/resource paths
resources/settings/              Garmin Connect settings UI + property defaults
resources/drawables/             launcher icon
source/WakeMeAtApp.mc            AppBase entry point
source/Tracker.mc                GPS session + arm/alert state machine
source/WakeMeAtView.mc           main and alert screens
source/WakeMeAtDelegate.mc       button handling
source/StationPickerView.mc      saved-station picker
source/CodeEntryView.mc          on-watch three-letter code entry
source/Stations.mc               generated station table
source/Geo.mc                    distance, bearing, formatting
source/Alerts.mc                 vibration / tone
tools/generate_stations.py       CSV -> Monkey C table
```

## Limitations

- **The app must stay in the foreground.** Connect IQ watch apps stop when you
  leave them; this is a proximity alarm for a journey, not a background
  service. The screen may sleep, but do not switch to another app.
- **Vivoactive 4 has no speaker.** The Sound option is silent on that device;
  use Vibrate or Vibrate + sound. Venu 4 supports tones.
- Distance is **straight-line**, not along the track, and depends on GPS. In
  tunnels and deep cuttings the last fix may be stale; pick a range that gives
  you enough warning.
- Only UK National Rail CRS codes are included. Some codes in the source data
  are bus links or proposed stations without coordinates and are omitted.
- Settings need a phone sync before they reach the watch. A destination chosen
  on the watch is stored on the watch and may be overwritten the next time
  settings are saved from the phone.

## License

Copyright © 2026 the Wake Me At contributors.

The application code is licensed under the **GNU General Public License v3.0
only** (`GPL-3.0-only`). See [LICENSE](LICENSE) for the full text.

The bundled UK railway station data is separately licensed under the Open
Government Licence v3.0; see [THIRD_PARTY.md](THIRD_PARTY.md).
