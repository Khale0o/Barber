# Client Delivery Checklist

## How To Install The App

1. Copy the Windows build folder to the client PC:

   ```text
   build\windows\x64\runner\Release
   ```

2. Run:

   ```text
   barber.exe
   ```

3. Create a desktop shortcut if needed.

## Where The Database Is Stored

The app stores its SQLite database in the Windows application support folder under:

```text
barber_cashier.db
```

The exact folder is managed by Windows and Flutter `path_provider`.

## Default Login

- Username: `admin`
- Password: `admin123`

## How To Create Backup

1. Open `الإعدادات`.
2. Click `إنشاء نسخة احتياطية`.
3. Choose where to save the backup file.
4. Keep the generated `.db` file in a safe place.

## How To Restore Backup

1. Open `الإعدادات`.
2. Click `استعادة نسخة احتياطية`.
3. Confirm the warning.
4. Select a valid `.db` backup file.
5. Wait for the success message.

## Recommended Backup Frequency

- Daily backup at the end of work.
- Extra backup before Windows updates or maintenance.
- Extra backup before formatting or replacing the PC.

## Backup Before Formatting Windows

1. Create a backup from `الإعدادات`.
2. Save it to USB or external storage.
3. Open the storage device and confirm the backup file exists.
4. Only then proceed with formatting.

## Troubleshooting Basics

- If the app does not open, make sure all files from the Release folder were copied together.
- If data is missing, restore the latest backup from `الإعدادات`.
- If printing does not work, check the Windows default printer.
- If PDF Arabic text looks wrong, confirm `assets/fonts/arabic.ttf` exists in the app assets.
- If login fails, use the default admin credentials unless changed later.
