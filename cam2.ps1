$ErrorActionPreference = "Continue"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
$ff = (Get-Command ffmpeg).Source
$err = "$env:TEMP\ffcam_err.txt"
$outf = "$env:TEMP\ffcam_out.txt"
Remove-Item $err,$outf -ErrorAction SilentlyContinue
Get-Process ffmpeg -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
$a = '-f dshow -i video="Integrated Camera" -vf scale=640:-2 -q:v 5 -f mjpeg -listen 1 http://0.0.0.0:8090/live.mjpg'
$p = Start-Process -FilePath $ff -ArgumentList $a -PassThru -RedirectStandardError $err -RedirectStandardOutput $outf -WindowStyle Hidden
Start-Sleep -Seconds 5
"alive: " + (-not $p.HasExited)
if ($p.HasExited) { "exitcode: " + $p.ExitCode }
"--- err ---"
Get-Content $err -ErrorAction SilentlyContinue | Select-Object -First 15
"--- out ---"
Get-Content $outf -ErrorAction SilentlyContinue | Select-Object -First 5
