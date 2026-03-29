# Check OpenClaw Backup Status
# Returns latest backup commit info

$repoPath = "C:\Users\ZhuanZ1\.openclaw\.backup-temp"
$logFile = "C:\Users\ZhuanZ1\.openclaw\logs\backup-github.log"

# Check if backup log exists
if (!(Test-Path $logFile)) {
    Write-Host "No backup logs found"
    exit 1
}

# Get last 10 log entries
$lastLogs = Get-Content $logFile -Tail 10

# Check for successful backup
$lastSuccess = $lastLogs | Where-Object { $_ -match "Backup successful" } | Select-Object -Last 1

if ($lastSuccess) {
    $timestamp = $lastSuccess -match '\[(.*?)\]'
    $backupTime = $matches[1]
    
    # Try to get latest commit from GitHub
    try {
        $response = Invoke-RestMethod -Uri "https://api.github.com/repos/shengpeng7/home-win/commits?per_page=1" -Method Get
        $latestCommit = $response[0]
        $commitTime = [DateTime]::Parse($latestCommit.commit.committer.date)
        
        Write-Host "✅ Latest backup: $($latestCommit.commit.message)"
        Write-Host "📅 Time: $backupTime"
        Write-Host "🔗 Commit: $($latestCommit.sha.Substring(0,7))"
        Write-Host "📦 URL: https://github.com/shengpeng7/home-win/commit/$($latestCommit.sha)"
        exit 0
    } catch {
        Write-Host "⚠️ Backup completed at $backupTime (GitHub API unavailable)"
        exit 0
    }
} else {
    Write-Host "❌ No successful backup found in recent logs"
    Write-Host "Last logs:"
    $lastLogs | ForEach-Object { Write-Host "  $_" }
    exit 1
}
