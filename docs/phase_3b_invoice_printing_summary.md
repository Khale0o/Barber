# Phase 3B Invoice Printing Summary

## What Was Improved In Service Selection

The invoice creation screen now loads all active services and shows them as quick selectable service cards under `الخدمات المتاحة`.

Behavior:

- Clicking a service adds it to `الفاتورة الحالية` with quantity `1`.
- Clicking the same service again increases its quantity by `1`.
- Each current invoice item shows service name, price, quantity, and total.
- Each item has:
  - `زيادة`
  - `تقليل`
  - `حذف`
- Quantity cannot go below `1`.
- The item can still be removed completely with `حذف`.
- `الإجمالي`, `الخصم`, and `الصافي` are recalculated automatically.

Existing validation remains:

- Cannot save without barber.
- Cannot save without at least one service.
- Discount cannot be negative.
- Discount cannot be greater than subtotal.

## What Was Added For PDF Printing

Invoice PDF generation and printing were added using the `pdf` and `printing` packages.

The PDF includes:

- Shop name from `app_settings`.
- Shop phone.
- Shop address.
- Invoice number.
- Date/time.
- Barber name.
- Customer name if available.
- Payment method.
- Services table with service name, price, quantity, and total.
- Subtotal.
- Discount.
- Final total.
- Invoice footer from `app_settings`.

Actions added:

- After saving an invoice:
  - `طباعة الفاتورة`
  - `معاينة الفاتورة`
  - `إغلاق`
- In invoice details/history:
  - `طباعة الفاتورة`
  - `معاينة الفاتورة`

## Files Created

- `lib/services/pdf_invoice_service.dart`
- `lib/screens/invoices/invoice_pdf_preview_screen.dart`
- `assets/fonts/arabic.ttf`
- `docs/phase_3b_invoice_printing_summary.md`

## Files Modified

- `pubspec.yaml`
- `pubspec.lock`
- `lib/main.dart`
- `lib/screens/invoices/create_invoice_screen.dart`
- `lib/screens/invoices/invoices_history_screen.dart`

## How Arabic PDF Font Is Handled

The PDF service loads a local font from:

```text
assets/fonts/arabic.ttf
```

The font is registered in `pubspec.yaml` and loaded with `rootBundle`, so PDF generation remains offline. The included file can be replaced later with a free Arabic font such as Cairo or Amiri while keeping the same path.

The PDF page uses RTL text direction and the local Arabic-capable font to prevent separated or reversed Arabic letters.

## How To Test Printing

1. Run the app on Windows.
2. Log in as admin.
3. Open `الفواتير`.
4. Create and save an invoice.
5. In the success dialog, click `طباعة الفاتورة`.
6. Confirm the Windows print dialog or printing workflow opens.
7. Open `سجل الفواتير`.
8. Open invoice details.
9. Click `طباعة الفاتورة`.

## How To Test Invoice Preview

1. Create and save an invoice.
2. In the success dialog, click `معاينة الفاتورة`.
3. Confirm the PDF preview screen opens.
4. Confirm Arabic text appears connected and right-to-left.
5. Open `سجل الفواتير`.
6. Open invoice details.
7. Click `معاينة الفاتورة`.

## Limitations

- No reports were added.
- No advances or deductions were added.
- No PDF file archiving/export workflow was added beyond preview/print.
- The bundled `assets/fonts/arabic.ttf` can be swapped with Cairo or Amiri for preferred typography.

## Analyze/Test/Build Results

Requested verification commands:

```powershell
dart format lib test
flutter analyze
flutter test
flutter build windows
```

Expected result after this patch:

- Formatting completes successfully.
- `flutter analyze` reports no issues.
- `flutter test` passes.
- `flutter build windows` builds `build\windows\x64\runner\Release\barber.exe`.
