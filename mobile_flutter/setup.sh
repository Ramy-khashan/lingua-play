#!/usr/bin/env bash
# LinguaPlay - one-time Android setup (macOS / Linux)
set -e
flutter create --platforms=android --org com.linguaplay --project-name lingua_play .
cp -f android_overrides/AndroidManifest.xml android/app/src/main/AndroidManifest.xml

if [ -f android/app/build.gradle.kts ]; then
  sed -i.bak 's/minSdk = flutter.minSdkVersion/minSdk = 23/' android/app/build.gradle.kts && rm -f android/app/build.gradle.kts.bak
elif [ -f android/app/build.gradle ]; then
  sed -i.bak -e 's/minSdkVersion flutter.minSdkVersion/minSdkVersion 23/' -e 's/minSdk = flutter.minSdkVersion/minSdk = 23/' android/app/build.gradle && rm -f android/app/build.gradle.bak
fi

rm -f test/widget_test.dart
flutter pub get
echo
echo "Done. Copy env.example.json to env.json, fill your keys, then run:"
echo "  flutter run --dart-define-from-file=env.json"
