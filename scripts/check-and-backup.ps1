# Check if it's backup time and run backup if needed
# Called by heartbeat

$stateFile = "C:\Users\ZhuanZ1\.openclaw\scripts\backup-state.json"
$backupScript = "C:\Users\ZhuanZ1\.openclaw\scripts\backup-to-github.ps1"
$logFile = "C:\Users\ZhuanZ1\.openclaw\logs\backup-github.log"

# Load state
if (Test-Path $stateFile) {
    $state = Get-Content $stateFile -Raw | ConvertFrom-Json
} else {
    $state = @{
        lastBackup = $null
        lastBackupTime = $null
        scheduledTimes = @("00:00", "10:00", "17:00")
        timezone = "Asia/Shanghai"
    }
}

# Get current time in Beijing
$beijingTime = [TimeZoneInfo]::ConvertTimeFromUtc((Get-Date).ToUniversalTime(), [TimeZoneInfo]::FindSystemTimeZoneById("China Standard Time"))
$currentDate = $beijingTime.ToString("yyyy-MM-dd")
$currentTime = $beijingTime.ToString("HH:mm")

# Check if today already backed up
$todayBackedUp = $false
if ($state.lastBackup -eq $currentDate) {
    $todayBackedUp = $true
    Write-Host "Already backed up today: $($state.lastBackup) at $($state.lastBackupTime)"
    exit 0
}

# Check if current time is within 5 minutes of scheduled time
$scheduledTimes = @("00:00", "10:00", "17:00")
$isBackupTime = $false

foreach ($scheduledTime in $scheduledTimes) {
    $scheduled = [DateTime]::ParseExact($scheduledTime, "HH:mm", $null)
    $current = [DateTime]::ParseExact($currentTime, "HH:mm", $null)
    $diff = [Math]::Abs(($current - $scheduled).TotalMinutes)
    
    if ($diff -le 5) {
        $isBackupTime = $true
        Write-Host "Backup time detected: $currentTime (scheduled: $scheduledTime)"
        break
    }
}

if (!$isBackupTime) {
    Write-Host "Not backup time. Current: $currentTime, Scheduled: $($scheduledTimes -join ', ')"
    exit 0
}

# Run backup
Write-Host "Running backup..."
& powershell -ExecutionPolicy Bypass -File $backupScript

if ($LASTEXITCODE -eq 0) {
    # Update state
    $state.lastBackup = $currentDate
    $state.lastBackupTime = $currentTime
    $state | ConvertTo-Json | Set-Content $stateFile
    
    Write-Host "Backup completed successfully at $currentTime"
    
    # Output success marker for heartbeat handler
    Write-Host "BACKUP_SUCCESS"
    exit 0
} else {
    Write-Host "Backup failed!"
    exit 1
}
