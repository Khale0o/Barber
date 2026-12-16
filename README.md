# Salon Pro · صالون برو

An Arabic desktop checkout and staff accounting app for barbershops. The cashier selects services and a barber, applies a discount and records the payment method. The owner can review invoices, sales and staff statements.

The Windows application stores invoices in SQLite, generates PDF receipts and maintains a separate account for each barber. The [web branch](https://github.com/Khale0o/Barber/tree/web-release) adapts the original Flutter app for browser storage.

[Open Salon Pro](https://salon-pro-khaled.vercel.app/)

The web version runs the Flutter screens with a local SQLite workspace. Use the prefilled local sign-in to start. Each browser profile has its own records. Use test data only. File backup and restore require the Windows app.

## Implementation

- [Screens](lib/screens) group checkout, invoice history, reporting and staff management.
- [Repositories](lib/repositories) handle database queries for invoices, services and individual staff accounts.
- [Services](lib/services) handle backups and PDF generation. Provider connects the application state to Flutter widgets.

## Run on Windows

With Flutter desktop support and a compatible Dart 3.10.4+ SDK, run `flutter pub get` followed by `flutter run -d windows`. Use a test database when exploring staff statements or backup restoration.
