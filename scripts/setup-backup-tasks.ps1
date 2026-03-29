# Setup Windows Task Scheduler for OpenClaw Backup
# Creates 3 daily tasks: 00:00, 10:00, 17:00 (Beijing Time)

$scriptPath = "C:\Users\ZhuanZ1\.openclaw\scripts\backup-to-github.ps1"
$taskFolder = "\OpenClaw"

Write-Host "Creating scheduled tasks..."

# Create tasks using schtasks.exe (more compatible)
$tasks = @(
    @{Name="Backup-Midnight"; Time="00:00"; Desc="OpenClaw backup at midnight"},
    @{Name="Backup-Morning"; Time="10:00"; Desc="OpenClaw backup at 10 AM"},
    @{Name="Backup-Evening"; Time="17:00"; Desc="OpenClaw backup at 5 PM"}
)

foreach ($task in $tasks) {
    $command = "schtasks /Create /TN '\OpenClaw\$($task.Name)' /TR 'PowerShell.exe -ExecutionPolicy Bypass -File `"$scriptPath`"' /SC DAILY /ST $($task.Time) /RU $env:USERNAME /RL HIGHEST /F"
    
    Write-Host "Creating $($task.Name)..."
    Invoke-Expression $command
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  Created: $($task.Name) at $($task.Time)"
    } else {
        Write-Host "  Failed: $($task.Name) - Need admin privileges"
    }
}

Write-Host "`n To view tasks, run: schtasks /Query /TN '\OpenClaw\*'"
Write-Host " Or open Task Scheduler and look for OpenClaw folder"
