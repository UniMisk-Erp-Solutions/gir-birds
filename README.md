# Gir bird puzzle

Flutter kiosk app. This copy was **rebuilt from a debug APK**, not taken from the original project.

## Changes in this copy
- 16:9 puzzle boards on wide screens (`assets/puzzles/birds_wide/`; 34 pictures; Grey Francolin, Jungle Bush Quail and Indian Eagle-Owl wide pictures are still temporary).
- Screen direction setting: Auto, Vertical, Horizontal.
- Test build id `in.gujarat.tourism.gir_puzzle.rebuild`.

## Missing compared with the original
The kiosk lock (boot start, watchdog, device owner, home screen) is not included.

## Build
    flutter pub get
    flutter test
    flutter build apk --release

`android/app/build.gradle.kts` pins the NDK installed on the build PC; change it if yours differs.
Release builds are signed with the debug key.

Picture prompts and resize scripts are in `design/`.

## Staff code
`settingsPin` in `lib/core/constants/kiosk_constants.dart` is a placeholder (000000). Set the real code before building for a kiosk.
