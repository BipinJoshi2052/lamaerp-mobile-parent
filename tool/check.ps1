# Checks the app, saves it to GitHub, builds it and installs it on the emulator.
# Stops at the first step that fails, so broken code is never pushed.
#
#   powershell -ExecutionPolicy Bypass -File tool\check.ps1 "What changed"
#   Add -Phone to build for a real phone instead, and install it if one is connected by cable.
#   Add -Staff for LamaERP Staff, the teachers' app, instead of the parents' and students' app.
param(
  [Parameter(Mandatory = $true, Position = 0)][string]$Message,
  [switch]$Phone,
  [switch]$Staff
)
if ($Staff) {
  $build = '--flavor staff -t lib/main_staff.dart'
  $apk = 'build\app\outputs\flutter-apk\app-staff-debug.apk'
  $id = 'np.com.softwaresharktech.lamaerp_staff'
  $copy = 'LamaERP-Staff-test.apk'
} else {
  $build = '--flavor parent'
  $apk = 'build\app\outputs\flutter-apk\app-parent-debug.apk'
  $id = 'np.com.softwaresharktech.lamaerp_mobile_parent'
  $copy = 'Nava-Suntakhan-test.apk'
}
# The same first screen code in both apps.
$start = "$id/np.com.softwaresharktech.lamaerp_mobile_parent.MainActivity"
Set-Location (Split-Path $PSScriptRoot)
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
$log = 'build\check.log'
New-Item -ItemType Directory -Force build | Out-Null
"Started $(Get-Date)" | Out-File $log

function Step([string]$Name, [string]$Command) {
  Write-Host "`n== $Name" -ForegroundColor Cyan
  "`n== $Name" | Out-File $log -Append
  # Through cmd so that warnings are logged as plain text.
  cmd /c "$Command 2>&1" | Tee-Object -FilePath $log -Append
  if ($LASTEXITCODE -ne 0) {
    "STOPPED at: $Name" | Tee-Object -FilePath $log -Append | Write-Host -ForegroundColor Red
    exit 1
  }
}

Step 'Translations' 'flutter gen-l10n'
Step 'Analyze' 'flutter analyze --no-fatal-infos'
Step 'Test' 'flutter test'

git add -A
if (git status --porcelain) {
  git commit -m $Message
  if ($LASTEXITCODE -ne 0) { Write-Host 'STOPPED at: Commit' -ForegroundColor Red; exit 1 }
}
Step 'Push' 'git push'

# Always a debug build: release builds connect to the live server.
if ($Phone) {
  Step 'Build for phone' "flutter build apk --debug $build"
  # A copy to send to testers, always the newest. It uses the test server.
  Copy-Item $apk "$HOME\Downloads\$copy" -Force
  # A phone on the cable gets it straight away. Without one, the file is there to copy or share.
  if ((& $adb devices) -match '^(?!emulator-)\S+\s+device$') {
    Step 'Install on phone' "`"$adb`" -d install -r $apk"
    Step 'Open' "`"$adb`" -d shell am start -n $start"
  }
  Write-Host "`nDone: $apk" -ForegroundColor Green
  exit 0
}
# Includes the phone version too: an emulator-only file crashes at once on a real phone.
Step 'Build for emulator' "flutter build apk --debug --target-platform android-x64,android-arm64 $build"
if (-not ((& $adb devices) -match '^emulator-\d+\s+device')) {
  Write-Host "`nBuilt, but the emulator isn't running, so nothing was installed." -ForegroundColor Yellow
  exit 1
}
Step 'Install' "`"$adb`" -e install -r $apk"
Step 'Open' "`"$adb`" -e shell am start -n $start"
Write-Host "`nAll done." -ForegroundColor Green
