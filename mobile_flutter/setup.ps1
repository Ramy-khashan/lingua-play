# LinguaPlay - one-time Android setup (Windows PowerShell)
# Run from the project folder:  powershell -ExecutionPolicy Bypass -File .\setup.ps1

flutter create --platforms=android --org com.linguaplay --project-name lingua_play .

Copy-Item -Force "android_overrides\AndroidManifest.xml" "android\app\src\main\AndroidManifest.xml"

# minSdk 23 (needed by speech_to_text / webview)
$gradleKts = "android\app\build.gradle.kts"
$gradle = "android\app\build.gradle"
if (Test-Path $gradleKts) {
  (Get-Content $gradleKts) -replace 'minSdk = flutter.minSdkVersion', 'minSdk = 23' | Set-Content $gradleKts
} elseif (Test-Path $gradle) {
  (Get-Content $gradle) -replace 'minSdkVersion flutter.minSdkVersion', 'minSdkVersion 23' -replace 'minSdk = flutter.minSdkVersion', 'minSdk = 23' | Set-Content $gradle
}

# Remove the default counter test that flutter create adds
if (Test-Path "test\widget_test.dart") { Remove-Item "test\widget_test.dart" }

flutter pub get
Write-Host ""
Write-Host "Done. Now copy env.example.json to env.json, fill your keys, then run:"
Write-Host "  flutter run --dart-define-from-file=env.json"
