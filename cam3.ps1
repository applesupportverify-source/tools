$ErrorActionPreference = "Continue"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
$ff = (Get-Command ffmpeg).Source
$log = "$env:TEMP\vaniacam.log"
$arg = "/c `"$ff`" -f dshow -i video=`"Integrated Camera`" -vf scale=640:-2 -q:v 5 -f mjpeg -listen 1 http://0.0.0.0:8090/live.mjpg >> `"$log`" 2>&1"

Get-Process ffmpeg -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
try { Unregister-ScheduledTask -TaskName "VaniaCam" -Confirm:$false -ErrorAction SilentlyContinue } catch {}
$act = New-ScheduledTaskAction -Execute "cmd.exe" -Argument $arg
$set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -Hidden -ExecutionTimeLimit (New-TimeSpan -Hours 12)
Register-ScheduledTask -TaskName "VaniaCam" -Action $act -Settings $set -RunLevel Highest -Force | Out-Null
Start-ScheduledTask -TaskName "VaniaCam"
Start-Sleep -Seconds 4
"task: " + (Get-ScheduledTask -TaskName VaniaCam).State
netstat -ano | findstr 8090
