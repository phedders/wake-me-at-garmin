# Connect IQ Store listing

Copy/paste source for the Connect IQ submission form. Replace every `TODO`
before submitting.

## Basics

- **Store listing name:** Wake Me At
- **On-device app name:** wake-me-at
- **Short description:** A UK rail proximity alarm. Nap on the train and wake before your stop.
- **Category:** Navigation
- **Price:** Free
- **Version:** 0.1.0
- **Supported devices:** all compatible devices in `manifest.xml` (Fenix, Epix, Forerunner, Venu, Vivoactive, Instinct 3, Enduro, MARQ and D2 families). Instinct 2 / 2S / 2X / Crossover are excluded by their 96 KiB memory limit.
- **Minimum API level:** 3.2.0
- **Permissions:** Positioning (GPS) only
- **Languages:** English

## Full description

```
Wake Me At is a proximity alarm for UK rail journeys.

Choose a station, start the app and put your head down. The watch vibrates
and/or beeps when you get close, so you don't miss your stop.

FEATURES
• More than 2,600 UK National Rail stations built in — no phone or data
  connection is needed while travelling
• Choose a station from your saved list, or type its three-letter CRS code
• Alert distance from 100 m to 2 km
• Vibrate, sound or both
• Adaptive GPS: one fix every few minutes when far away, continuous updates
  on the final approach, and the GPS is off between checks
• Tested on Venu 4 45 mm and Vivoactive 4; available on other compatible models

SETTINGS (Garmin Connect)
• Destination station code, for example CDS for Coulsdon South
• Saved station codes — a shortlist shown on the watch
• Alert distance
• Alert type

ON THE WATCH
• START arms tracking, or cancels it
• UP / DOWN opens the station picker
• BACK exits
• While alerting, START or BACK stops the alarm

PLEASE NOTE
• UK National Rail stations only.
• Keep the app open for the journey. The screen may sleep, but do not switch
  to another app.
• Vivoactive 4 has no speaker, so use Vibrate or Vibrate + sound.
• Distance is straight-line GPS distance, not distance along the track.
• This is a convenience alarm, not a substitute for paying attention to your
  journey or for railway safety announcements.

STATION DATA
Station names, codes and coordinates are derived from Network Rail / ORR open
data via github.com/ellcom/UK-Train-Station-Locations and are used under the
Open Government Licence v3.0.
```

## Screenshot captions

1. Tracking to Coulsdon South
2. Wake up before your stop
3. Choose a station
4. Enter a shortcode

## Support and privacy

- **Support email:** TODO
- **Support URL:** TODO
- **Privacy policy URL:** TODO (host `store/privacy-policy.md`)
- **Website:** TODO (optional)

## Notes for the reviewer

- The app uses the Positioning permission to calculate the straight-line
  distance to the selected station. Location never leaves the watch.
- The app is a UK-only travel aid; the station database is bundled in the app.
- No account, network access, analytics or advertising.
- Developer mode is off by default and is used only to replay synthetic GPS
  routes in the simulator.

## Trademark / IP checks

- Do not imply partnership with Garmin, Network Rail or any train operator.
- Keep the Open Government Licence attribution in the description.
- Check that the name "Wake Me At" does not conflict with an existing store
  listing before submitting.
