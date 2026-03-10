# Setup script for winget-autoupdate
# Creates (or recreates) the "Winget daily upgrade" scheduled task
# Usage: Right-click > Run with PowerShell, or run from terminal
# Self-elevates via UAC if needed

param(
    [string]$ScriptPath = "$PSScriptRoot\winget-upgrade.ps1"
)

if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}

$taskName = 'Winget daily upgrade'

if (-not (Test-Path $ScriptPath)) {
    Write-Host "ERROR: winget-upgrade.ps1 not found at $ScriptPath" -ForegroundColor Red
    Read-Host "Press Enter to close"
    exit 1
}

Write-Host "Setting up '$taskName'..." -ForegroundColor Yellow
Write-Host "  Script: $ScriptPath"

$action = New-ScheduledTaskAction `
    -Execute 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$ScriptPath`"" `
    -WorkingDirectory (Split-Path $ScriptPath)

$trigger = New-ScheduledTaskTrigger -AtLogOn
$principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries

Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description 'Winget auto-upgrade at logon (elevated)'

Write-Host "`nVerification:" -ForegroundColor Green
$task = Get-ScheduledTask -TaskName $taskName
Write-Host "  Task:      $($task.TaskName)"
Write-Host "  Run level: $($task.Principal.RunLevel)"
Write-Host "  Trigger:   AtLogOn"
Write-Host "  Action:    $($task.Actions[0].Arguments)"

Write-Host "`nSetup complete!" -ForegroundColor Green
Read-Host "Press Enter to close"
