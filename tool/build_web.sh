#!/usr/bin/env bash
set -euo pipefail
sdk="$(mktemp -d)/flutter"
git clone --quiet --depth 1 --branch stable https://github.com/flutter/flutter.git "$sdk"
export PATH="$sdk/bin:$PATH"
export CI=true
flutter config --no-analytics --enable-web
flutter pub get
dart run sqflite_common_ffi_web:setup
test -s web/sqlite3.wasm
test -s web/sqflite_sw.js
flutter build web --release --no-web-resources-cdn
test -s build/web/main.dart.js
