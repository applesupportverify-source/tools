$ErrorActionPreference = "Continue"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

# firewall buka port 8090
try {
    Get-NetFirewallRule -Name "VaniaCam8090" -ErrorAction SilentlyContinue | Remove-NetFirewallRule -ErrorAction SilentlyContinue
    New-NetFirewallRule -Name "VaniaCam8090" -DisplayName "Vania camera stream" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 8090 | Out-Null
    "fw ok"
} catch { "fw err: $_" }

# stop old stream
Get-Process ffmpeg -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

# start ffmpeg mjpeg server
$ff = (Get-Command ffmpeg).Source
$a = '-f dshow -i video="Integrated Camera" -vf scale=640:-2 -q:v 5 -f mjpeg -listen 1 http://0.0.0.0:8090/live.mjpg'
Start-Process -WindowStyle Hidden -FilePath $ff -ArgumentList $a
Start-Sleep -Seconds 2
Get-Process ffmpeg -ErrorAction SilentlyContinue | Select-Object Id | Format-Table -AutoSize
"cam stream started: http://192.168.4.30:8090/live.mjpg"
