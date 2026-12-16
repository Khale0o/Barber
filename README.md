# Salon Pro · صالون برو

An Arabic desktop checkout and staff accounting app for barbershops. The cashier selects services and a barber, applies a discount and records the payment method. The owner can review invoices, sales and staff statements.

[Try the checkout demo](https://khaledshrief.vercel.app/demos/barber/)

The web demo runs with sample staff and prices. Receipts stay in browser storage. The native Flutter app uses SQLite and includes additional reports, staff advances and deductions, backups and PDF invoice previews.

## Implementation

- [Screens](lib/screens) group checkout, invoice history, reporting and staff management.
- [Repositories](lib/repositories) handle database queries for invoices, services and individual staff accounts.
- [Services](lib/services) handle backups and PDF generation. Provider connects the application state to Flutter widgets.

## Run on Windows

With Flutter desktop support and a compatible Dart 3.10.4+ SDK, run `flutter pub get` followed by `flutter run -d windows`. Use a test database when exploring staff statements or backup restoration.
