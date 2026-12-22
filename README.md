<p align="center">
  <img src="assets/icon.png" width="128" alt="Streaky logo" />
</p>

<h1 align="center">Streaky</h1>

<p align="center">
  A game-style habit tracker. Every check-in earns XP, raises your level and keeps your purple fire burning.<br/>
  Free, offline, no accounts, no ads.
</p>

<p align="center">
  <sub>By <a href="https://github.com/VXNKAT">@VXNKAT</a> · Based on <a href="https://github.com/InlitX/streak">Streak</a> by InlitX</sub>
</p>

---

## What's new in Streaky

| | |
|---|---|
| **Streaky System theme** | Deep violet-black cards with neon purple glow, set as the default look. Pick any other colour theme in Settings if you prefer. |
| **Hunter card** | The home screen opens with your profile, rank (E to S), level, XP bar and today's goal ring. Each completed check-in is worth 10 XP. |
| **Purple fire logo** | New launcher icon and in-app mark. |
| **Opening animation** | A short "system boot" intro on every launch that fades into the normal start screen. |
| **Daily 8 AM alarm** | Built in and not optional. Streaky schedules it on every launch and rings like a notification from the app (alarm sound, vibration, rings for up to a minute). |
| **Game-style sounds** | Soft tick on taps, blips when pages open and close, a success jingle when you complete a habit. Switch them off with **Settings → Sounds**. |

All the original Streak features are still there: unlimited habits, quantitative and negative habits, reminders, focus timer, to-dos, statistics, heatmaps, home-screen widgets, backups, app lock and more.

> The sounds are original, synthesised for this project. They are inspired by game menu feedback but contain no audio from any game.

## Build

You need [Flutter](https://docs.flutter.dev/get-started/install) (stable, Dart 3.9+).

```bash
flutter pub get
flutter gen-l10n
flutter run                      # on a connected Android device
flutter build apk --release --split-per-abi
```

Releasing from GitHub: push a tag such as `v1.0.0` (or run the **Build Streaky APK** workflow by hand) and the APKs are built and attached to the release.

## Notes on the 8 AM alarm

- Android 13+ asks for notification permission once, right after the opening animation. Allow it, otherwise the system will hide the alarm.
- On Android 12+ the app also asks for the "Alarms & reminders" permission so the alarm fires exactly at 8:00. Without it Streaky falls back to the closest time Android allows.
- Streaky cannot override your phone: Do Not Disturb, a muted alarm volume or battery optimisation can still silence it.

## License

Streaky is free software under the **GNU GPL v3** with the additional attribution term of section 7 (see [LICENSE](LICENSE) and [ADDITIONAL_TERMS.md](ADDITIONAL_TERMS.md)).

**Based on Streak by InlitX.** Copyright (C) 2026 InlitX for the original work. This notice is shown in the app's About screen, as the license requires.
