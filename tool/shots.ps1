# Saves a picture of each app page from the emulator to build\shots.
#
#   powershell -ExecutionPolicy Bypass -File tool\shots.ps1
Set-Location (Split-Path $PSScriptRoot)
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
$dir = 'build\shots'
New-Item -ItemType Directory -Force $dir | Out-Null
$pages = 'home', 'fees', 'invoice', 'exams', 'report-card', 'attendance', 'homework', 'timetable',
         'leave', 'calendar', 'menu', 'account', 'home-nepali', 'fees-nepali'
$n = 0
foreach ($page in $pages) {
  $n++
  $answer = Read-Host "[$n of $($pages.Count)] Open '$page' in the app, then press Enter (s = skip, q = stop)"
  if ($answer -eq 'q') { break }
  if ($answer -eq 's') { continue }
  $file = '{0}\{1:00}-{2}.png' -f $dir, $n, $page
  cmd /c "`"$adb`" -e shell screencap -p /sdcard/shot.png 2>&1" | Out-Null
  cmd /c "`"$adb`" -e pull /sdcard/shot.png $file 2>&1" | Out-Null
  if ($LASTEXITCODE -eq 0) { Write-Host "  saved $file" -ForegroundColor Green }
  else { Write-Host '  not saved: is the emulator running?' -ForegroundColor Red }
}
Write-Host "Pictures are in $dir"
