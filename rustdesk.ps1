$ErrorActionPreference = "Continue"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
$msi = "$env:TEMP\rustdesk.msi"
$rd = "$env:ProgramFiles\RustDesk\rustdesk.exe"
if (-not (Test-Path $rd)) {
    try {
        Invoke-WebRequest -Uri "https://github.com/rustdesk/rustdesk/releases/download/1.5.5/rustdesk-1.5.5-x86_64.msi" -OutFile $msi -UseBasicParsing
        Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart" -Wait
    } catch { "dl err: $_" }
}
"present: " + (Test-Path $rd)
if (Test-Path $rd) { & $rd --password "Van1a-Laptop-2026"; "pw set" }
