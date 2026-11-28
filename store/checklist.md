# Store submission checklist

## Before the first upload

- [ ] Fill every `TODO` in `store/listing.md` and `store/privacy-policy.md`
      (support email, support URL, privacy policy URL, controller name).
- [ ] Host `store/privacy-policy.md` at a public URL and put that URL in the
      listing.
- [ ] Decide on the licence for the source code and add a `LICENSE` file.
- [ ] Confirm the app name does not conflict with an existing store listing.
- [ ] Keep the Open Government Licence attribution for the station data.

## Version and release notes

- [ ] Bump `VERSION` (semver, e.g. `0.1.0`).
- [ ] Add an entry to `CHANGELOG.md` and
      `store/release-notes/<version>.md`.
- [ ] Make sure the app version entered in the store form matches `VERSION`.

## Build and verify

- [ ] `make test` — unit tests pass in the headless simulator.
- [ ] `make build` — debug `.prg` files for both watches.
- [ ] `make package` — release `.iq` in `dist/`.
- [ ] `make verify` — manifest, permissions, package and store assets check out.
- [ ] Test on a physical **Venu 4 45 mm** and **Vivoactive 4**:
  - [ ] settings sync from Garmin Connect
  - [ ] station picker and code entry
  - [ ] arm/cancel with START and BACK
  - [ ] alert fires at the configured distance
  - [ ] vibrate/sound modes on each device
  - [ ] battery use over a realistic journey
  - [ ] app survives the screen turning off

## Assets

- [ ] `store/assets/icon-500.png` — 500×500, sRGB, solid background, no text.
- [ ] `store/assets/icon-128.png` — optional on-device store icon.
- [ ] `store/assets/hero-1440x720.png` — optional hero image.
- [ ] At least two screenshots in total and at least one per device in
      `store/screenshots/<device>/`.
- [ ] Screenshots show the real app on the real device family and are readable
      at small sizes.

## Developer key

- [ ] Use the **same** developer key for every update; back it up somewhere
      safe outside the repository.
- [ ] Never commit `build/developer_key.pem` or `build/developer_key.der`.
- [ ] For CI releases, store the base64-encoded DER as the
      `CIQ_DEVELOPER_KEY_B64` repository secret.

## Upload

- [ ] Open the Connect IQ developer dashboard → Submit an App.
- [ ] Upload `dist/wake-me-at-<version>.iq` and wait for validation.
- [ ] Paste the listing text, category, devices, version and screenshots.
- [ ] Set the privacy policy URL and support contact.
- [ ] Submit for review (typically up to 72 hours).
- [ ] While pending, install the preview build yourself and test it once more.
- [ ] After approval, tag the release in git and attach the `.iq`, checksums and
      per-device `.prg` files to the release.

## After the first release

- [ ] Watch reviews and crash reports; reply to support mail.
- [ ] Keep the device list and screenshots current.
- [ ] Bump the version and repeat the checklist for every update.
