# Final QA Checklist

## Login

- [ ] App opens with `صالون برو` branding.
- [ ] Default admin login works.
- [ ] Wrong login shows Arabic error.

## Settings

- [ ] Shop name can be edited.
- [ ] Phone can be edited.
- [ ] Address can be edited.
- [ ] Invoice footer can be edited.
- [ ] Updated shop name appears in sidebar/dashboard.
- [ ] App info section shows version, system type, and database type.

## Barbers

- [ ] Add barber.
- [ ] Edit barber.
- [ ] Deactivate barber.
- [ ] Empty state appears when no active barbers exist.

## Services

- [ ] Default services appear on a fresh database.
- [ ] Add service.
- [ ] Edit service.
- [ ] Deactivate service.
- [ ] Empty state appears when no active services exist.

## Invoice Creation

- [ ] Create invoice with one service.
- [ ] Create invoice with multiple services.
- [ ] Increase and decrease service quantity.
- [ ] Remove service from invoice.
- [ ] Add discount.
- [ ] Test payment methods: كاش, إنستاباي, محفظة, كارت.
- [ ] Totals remain correct.

## Invoice History

- [ ] Newest invoices appear first.
- [ ] Date range filter works.
- [ ] Invoice details dialog opens.
- [ ] Details show items and totals.

## PDF Printing

- [ ] Preview invoice after saving.
- [ ] Print invoice after saving.
- [ ] Preview invoice from history details.
- [ ] Print invoice from history details.
- [ ] Arabic text appears connected and readable.

## Reports

- [ ] Today revenue is correct.
- [ ] Today invoice count is correct.
- [ ] Month revenue is correct.
- [ ] Barber table shows sales.
- [ ] Service table shows quantities.

## Advances/Deductions

- [ ] Add advance.
- [ ] Add deduction.
- [ ] Amount validation works.
- [ ] Lists show amount, reason, and date/time.

## Barber Statement

- [ ] Select barber.
- [ ] Select date range.
- [ ] Sales and invoice count appear.
- [ ] Percentage commission is correct.
- [ ] Fixed commission is correct.
- [ ] Advances and deductions are subtracted.
- [ ] Net payable is correct.

## Backup/Restore

- [ ] Export backup creates `.db` file.
- [ ] Restore asks for confirmation.
- [ ] Restore overwrites current data.
- [ ] App still opens after restore.
- [ ] Data appears after restore.

## Dark Mode Readability

- [ ] Sidebar text readable.
- [ ] Cards readable.
- [ ] Forms readable.
- [ ] Dialogs readable.
- [ ] No black text on dark backgrounds.

## Windows Build

- [ ] `flutter analyze` passes.
- [ ] `flutter test` passes.
- [ ] `flutter build windows` passes.
- [ ] Window title is `صالون برو - نظام إدارة الصالونات`.
- [ ] Release folder runs on Windows.
