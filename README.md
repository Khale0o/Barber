# Salon Pro · صالون برو

An Arabic desktop checkout and staff accounting app for barbershops. The cashier selects services and a barber, applies a discount and records the payment method. The owner can review invoices, sales and staff statements.

This browser branch runs the Flutter app with a local SQLite database in IndexedDB. Sign in using the prefilled local account. Each browser profile has its own workspace. Use test records only. Browser storage can be cleared and desktop file backups are unavailable.

## Implementation

- [Screens](lib/screens) group checkout, invoice history, reporting and staff management.
- [Repositories](lib/repositories) handle database queries for invoices, services and individual staff accounts.
- [Services](lib/services) handle backups and PDF generation. Provider connects the application state to Flutter widgets.

## Browser build

From the repository root run `flutter pub get`, `dart run sqflite_common_ffi_web:setup` and `flutter run -d chrome`. The release script is `bash tool/build_web.sh`. Publish only `build/web`.
