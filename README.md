# Jeda

Jeda is an iPhone app for people with Parkinson's to log motor states (**Smooth**, **Stiff / Slow**, **Extra Movement**) in one tap, pair those notes with medication dose times from Apple Health or manual entry, and export a one-page PDF summary for doctor visits.

Fluctuations between doses happen at home, while clinic visits are short. Jeda keeps a plain, timestamped record on your iPhone without diagnosing, detecting symptoms automatically, or suggesting dose changes.

## What is included

- **Quick check-ins:** Three large buttons on the Today screen (with haptic feedback and a 5-second undo) link each note to the nearest taken dose within the previous 8 hours.
- **Medication doses:** Read-only sync with Apple Health Medications (`HKUserAnnotatedMedication` and `HKMedicationDoseEvent`), plus manual dose logging, editing, and deletion if you skip Health access.
- **Local reminders:** Scheduled local notifications after each taken dose with lock-screen action buttons, quiet hours, and a configurable daily limit.
- **Timeline and summary:** A daily 24-hour chart using shape and color together, plus median onset times per time-of-day window once at least 3 windows are recorded.
- **PDF brief and data control:** A single-page A4 PDF summary (`Jeda-Brief.pdf`), full CSV export (`Jeda-Export.csv`), and two-step data deletion.
- **Languages:** English and Indonesian (`Localizable.xcstrings`).

## Build and test

Requires Xcode 27.2+ with the iOS 26+ SDK. There are no third-party dependencies, and the app makes no network calls; all records stay on the device in SwiftData with iCloud sync disabled.

Run the unit and UI test suites from the repository root:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test \
  -project Jeda.xcodeproj -scheme Jeda \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -only-testing:JedaTests -jobs 1

DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test \
  -project Jeda.xcodeproj -scheme Jeda \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  -only-testing:JedaUITests -jobs 1
```

## Permissions

Apple Health read access (`NSHealthShareUsageDescription`) is requested per medication so Jeda can read your medications and logged doses. You can skip this prompt and log doses manually instead.

Local notifications (`UNUserNotificationCenter`) are used only for post-dose check-in reminders and can be turned off at any time in Settings.

## Limitations and device checks

HealthKit medication data is read-only for third-party apps, so doses must be logged in Apple Health or inside Jeda. New doses from Apple Health are read when Jeda opens or returns to the foreground, which means reminders for Health-logged doses can be delayed if the app stays closed.

Simulator tests cover data models, deduplication, notification planning, statistics, PDF/CSV generation, and the main UI flow. The following items still need verification on a physical iPhone:

- Syncing real `HKUserAnnotatedMedication` and `HKMedicationDoseEvent` entries from the Health app.
- Tapping notification actions from the lock screen and while the app is in the background.
- Timeline behavior across device time-zone and clock changes.
- Largest Dynamic Type sizes and VoiceOver navigation on the Today screen.
- Sharing `Jeda-Brief.pdf` to Mail and Files and checking A4 print layout.
- Confirming that deleting all data clears all pending notifications on device.
