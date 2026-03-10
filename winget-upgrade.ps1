$logDir = "C:\Projects\winget-autoupdate\Logs"
New-Item -ItemType Directory -Force $logDir | Out-Null

$ts = Get-Date -Format "yyyyMMdd-HHmmss"
$winget = "$env:LOCALAPPDATA\Microsoft\WindowsApps\winget.exe"

$outLog = Join-Path $logDir "console-$ts.txt"

& $winget upgrade --all --silent --disable-interactivity `
  --accept-package-agreements --accept-source-agreements `
  *>> $outLog

exit $LASTEXITCODE
