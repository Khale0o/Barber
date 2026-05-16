# Project Summary

## What The App Does

`صالون برو` is an offline Arabic Windows desktop app for barber shop cashier and accounting workflows.

It helps the shop admin manage daily cashier operations, invoices, services, barbers, payments, reports, staff advances, staff deductions, barber settlement, and local backups.

## Main Features

- Arabic RTL interface.
- Admin login.
- Dashboard with real business metrics.
- Barber management.
- Service management.
- Invoice creation.
- Invoice history.
- Arabic invoice PDF preview and printing.
- Daily and monthly reports.
- Revenue by barber.
- Revenue by service.
- Staff advances.
- Staff deductions.
- Barber statement and net payable calculation.
- Editable shop settings.
- SQLite backup and restore.

## Offline SQLite Approach

The app stores all data locally in SQLite. There is no Firebase, Supabase, cloud sync, or internet dependency.

The database file is:

```text
barber_cashier.db
```

Backup and restore work by copying this local database file.

## Admin Capabilities

The admin can:

- Manage shop settings.
- Manage barbers.
- Manage services.
- Create invoices.
- View invoice history.
- Preview and print invoices.
- View reports.
- Add advances and deductions.
- View barber statements.
- Create and restore backups.

## Backup Strategy

Recommended backup routine:

- Create a backup daily at closing.
- Create a backup before Windows updates.
- Create a backup before formatting or replacing the PC.
- Store backups on USB, external disk, or another safe offline location.

## Deployment Notes

Build release with:

```powershell
flutter build windows
```

Deliver the full folder:

```text
build/windows/x64/runner/Release
```

Do not deliver only the `.exe` file.

## Limitations

- No cloud sync.
- No multi-device synchronization.
- No user roles beyond the current admin flow.
- No formal installer script is bundled yet.
- No automated end-to-end UI test suite.

## Future Improvements

- Add role-based users.
- Add formal Windows installer script.
- Add richer dashboard charts.
- Add exportable reports.
- Add expense management.
- Add customer history.
- Add automated UI tests.
