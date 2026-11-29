# OFFLINECORE Social — prototype v0.1

Prototype local-first Flutter app. This first increment provides:
- local profile creation (no mandatory online account)
- local text posts stored in SQLite
- a simple feed and post composer
- Windows, Android and iOS project targets

Not implemented yet: video ingestion/playback, LAN discovery, peer-to-peer transfer, mesh relaying, cloud accounts and web. These are deliberately staged after validating the local data model.

## Requirements
- Flutter stable SDK
- Android Studio (Android SDK) for Android
- Xcode on macOS for iOS builds
- Visual Studio 2022 with "Desktop development with C++" for Windows builds

## Create the Flutter platform scaffolding
Run the PowerShell commands in `scripts/setup.ps1` from this folder, or follow them manually.

## Run
```powershell
flutter pub get
flutter run -d windows
```
For Android, connect a device or start an emulator:
```powershell
flutter devices
flutter run -d <device-id>
```
iOS builds must be performed on macOS with Xcode:
```bash
flutter run -d ios
```

## Database
SQLite database `offlinecore.db`, with `profiles` and `posts` tables. Data is stored on the device. No network request is made by this prototype.

## Important
The app currently stores text posts only. Do not treat this as the completed social network or a secure production identity system. Before public launch, add key-based identities, encrypted private messages, moderation/reporting, backups, migrations, media limits and security review.
