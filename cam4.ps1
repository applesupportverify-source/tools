$ErrorActionPreference = "Continue"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
$ff = (Get-Command ffmpeg).Source
$dir = "$env:ProgramData\VnLogs"
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
$bat = "$dir\cam.bat"
$line = '"' + $ff + '" -f dshow -i video="Integrated Camera" -vf scale=640:-2 -q:v 5 -f mjpeg -listen 1 http://0.0.0.0:8090/live.mjpg >> "' + $dir + '\cam.log" 2>&1'
Set-Content -Path $bat -Value ("@echo off`r`n" + $line) -Encoding ASCII
Get-Process ffmpeg -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
try { Unregister-ScheduledTask -TaskName "VaniaCam" -Confirm:$false -ErrorAction SilentlyContinue } catch {}
$act = New-ScheduledTaskAction -Execute "cmd.exe" -Argument ('/c "' + $bat + '"')
$set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -Hidden
Register-ScheduledTask -TaskName "VaniaCam" -Action $act -Settings $set -RunLevel Highest -Force | Out-Null
Start-ScheduledTask -TaskName "VaniaCam"
Start-Sleep -Seconds 5
"task: " + (Get-ScheduledTask -TaskName VaniaCam).State
"--- cam.log ---"
Get-Content "$dir\cam.log" -ErrorAction SilentlyContinue | Select-Object -Last 6
"netstat:"
netstat -ano | findstr 8090
