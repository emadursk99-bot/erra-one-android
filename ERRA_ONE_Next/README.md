# ERRA ONE Next

New Flutter application foundation for the approved ERRA ONE architecture.

- Android application ID target: `com.erraone.app`
- Offline local database: SQLite via sqflite
- Default UI language: Bengali
- Planned workspaces: ERRA MOTOR and ERRA SHOPPING
- This project is separate from the legacy source archive and does not modify legacy app data.

## Current implementation
- Flutter app entry point and Material 3 theme
- Bengali-first dashboard shell
- Local SQLite database creation
- Initial business workspace records
- CI workflow for analyze, widget test and debug APK build

## Not yet implemented
Authentication, secure role enforcement, full inventory/purchase/sales modules, accounting posting, cloud PostgreSQL/RLS, offline sync, encrypted backup/restore, release signing and physical-device QA.

Do not use this initial debug build as a production release. Confirm signing and package compatibility before any update installation.
