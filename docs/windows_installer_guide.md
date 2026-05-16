# Windows Installer Guide

## Build Release

Run from the project root:

```powershell
flutter build windows
```

## Release Files Location

The release output is:

```text
build/windows/x64/runner/Release
```

## Files That Must Be Delivered Together

Deliver the full `Release` folder, not only `barber.exe`.

The folder contains the executable, Flutter runtime files, plugin DLLs, and the `data` folder. All of them must stay together.

## Zip The Release Folder

1. Build the app.
2. Open:

   ```text
   build/windows/x64/runner
   ```

3. Right click `Release`.
4. Choose `Send to > Compressed (zipped) folder`.
5. Rename the zip clearly, for example:

   ```text
   salon_pro_windows_release.zip
   ```

## Optional Inno Setup Installer

1. Install Inno Setup on the development PC.
2. Create a new installer script.
3. Set app name:

   ```text
   صالون برو
   ```

4. Add all files from:

   ```text
   build/windows/x64/runner/Release
   ```

5. Set the main executable to:

   ```text
   barber.exe
   ```

6. Enable desktop shortcut creation if desired.
7. Build the installer.

## Create Desktop Shortcut

If delivering as a folder:

1. Copy the `Release` folder to the client PC.
2. Right click `barber.exe`.
3. Choose `Send to > Desktop (create shortcut)`.
4. Rename the shortcut to:

   ```text
   صالون برو
   ```

## Run On Client PC

1. Copy or install the release package.
2. Run `barber.exe`.
3. Log in with the default admin credentials unless changed later.
4. Open `الإعدادات`.
5. Confirm shop details and create a first backup.
