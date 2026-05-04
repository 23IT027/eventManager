# EventManager — Smart Event Check-in & Crowd Management

A fully offline-first Flutter application for managing events, attendee check-ins, and crowd density monitoring via QR code scanning.

## Features

- 📅 **Event Management** — Create events with name, date/time, and capacity
- 📷 **QR Code Scanning** — Real-time QR scanning via `mobile_scanner`
- ⌨️ **Manual Check-in** — Type participant IDs directly
- 🎫 **Sample QR Codes** — Auto-generated via `qr_flutter` for testing
- 📊 **Live Dashboard** — Crowd level progress bar, animated stat cards
- 📋 **Attendee Logs** — Search + filter by checked-in status
- 💾 **Offline-first** — All data persists locally via Hive
- 🎨 **Material 3 Dark UI** — Deep purple palette, glassmorphism, micro-animations

## Tech Stack

| Layer | Package |
|---|---|
| Framework | Flutter / Dart |
| State Management | Provider 6.x |
| Local Storage | Hive + hive_flutter |
| QR Scanner | mobile_scanner 5.x |
| QR Generator | qr_flutter 4.x |
| UUID | uuid 4.x |
| Date Formatting | intl 0.19 |

## Project Structure

```
lib/
├── main.dart                    # App entry, Hive init, Provider setup
├── models/
│   ├── event_model.dart         # Hive model (typeId: 0)
│   ├── event_model.g.dart       # Generated TypeAdapter
│   ├── participant_model.dart   # Hive model (typeId: 1)
│   └── participant_model.g.dart # Generated TypeAdapter
├── providers/
│   └── event_provider.dart      # ChangeNotifier, CheckInResult enum
├── screens/
│   ├── dashboard_screen.dart    # Main dashboard with crowd stats
│   ├── checkin_screen.dart      # QR + manual check-in
│   ├── logs_screen.dart         # Participant list with search/filter
│   └── event_setup_screen.dart  # Event creation form
└── utils/
    └── constants.dart           # AppColors, AppStrings, AppDimensions
```

## Getting Started

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Android SDK with minSdkVersion 21
- Physical Android device or emulator with camera (for QR scanning)

### Installation

```bash
# 1. Install dependencies
flutter pub get

# 2. Run the app
flutter run
```

> **Note:** The Hive adapter `.g.dart` files are pre-written manually — no need to run `build_runner`.

### Android Camera Permission

The `AndroidManifest.xml` already includes:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" android:required="false" />
<uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
```

## CheckInResult Enum

```dart
enum CheckInResult {
  success,           // ✅ Participant checked in
  alreadyCheckedIn,  // ⚠️ Already checked in
  notFound,          // ❌ ID not in participant list
  capacityFull,      // 🚫 Event at full capacity
  noEvent,           // 📋 No active event selected
}
```

## Crowd Level Logic

| Occupancy | Level | Color |
|---|---|---|
| < 70% | Safe | 🟢 Green |
| 70% – 90% | Moderate | 🟡 Amber |
| > 90% | Full | 🔴 Red |

## Sample Participants (Auto-generated per event)

| ID | Name |
|---|---|
| P001 | Alice Johnson |
| P002 | Bob Martinez |
| P003 | Carol Williams |
| P004 | David Chen |
| P005 | Eva Rodriguez |

## License

MIT
