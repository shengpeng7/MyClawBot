# OpenClaw Auto Backup to GitHub
# Schedule: Daily at 00:08, 10:08, 17:08

param(
    [string]$RepoDir = "C:\Users\ZhuanZ1\.openclaw\workspace\temp\MyOpenClaw",
    [string]$SourceDir = "C:\Users\ZhuanZ1\.openclaw",
    [string]$LogFile = "C:\Users\ZhuanZ1\.openclaw\logs\backup-github.log"
)

function Write-Log {
    param([string]$message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$timestamp] $message"
    Write-Host $entry
    
    $logDir = Split-Path $LogFile -Parent
    if (!(Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }
    Add-Content -Path $LogFile -Value $entry
}

function Backup-ToGitHub {
    Write-Log "Starting OpenClaw backup..."
    
    if (!(Test-Path $RepoDir)) {
        Write-Log "ERROR: Repo directory not found: $RepoDir"
        return $false
    }
    
    # Step 1: Copy cron directory to repo
    Write-Log "Copying cron directory..."
    $cronSource = Join-Path $SourceDir "cron"
    $cronDest = Join-Path $RepoDir "cron"
    
    if (Test-Path $cronSource) {
        if (Test-Path $cronDest) {
            Remove-Item -Path $cronDest -Recurse -Force
        }
        Copy-Item -Path $cronSource -Destination $cronDest -Recurse -Force
        Write-Log "  Copied cron/"
    } else {
        Write-Log "  cron/ not found, skipping"
    }
    
    # Step 2: Copy openclaw.json to config/
    Write-Log "Copying config..."
    $configDest = Join-Path $RepoDir "config"
    if (!(Test-Path $configDest)) {
        New-Item -ItemType Directory -Path $configDest -Force | Out-Null
    }
    Copy-Item -Path (Join-Path $SourceDir "openclaw.json") -Destination (Join-Path $configDest "openclaw.json") -Force
    Write-Log "  Copied openclaw.json"
    
    Set-Location $RepoDir
    
    git config user.email "shengpeng7@users.noreply.github.com"
    git config user.name "shengpeng7"
    
    # Step 3: Add all files
    Write-Log "Adding files..."
    git add -A
    
    $status = git status --porcelain
    if (!$status) {
        Write-Log "No changes, skipping"
        return $true
    }
    
    $commitMsg = "Auto backup: $(Get-Date -Format 'yyyy-MM-ddTHH:mm:ss')"
    git commit -m $commitMsg
    
    Write-Log "Pushing to GitHub..."
    git push origin main 2>&1 | ForEach-Object { Write-Log $_ }
    
    if ($LASTEXITCODE -eq 0) {
        Write-Log "Backup completed successfully!"
        return $true
    } else {
        Write-Log "Push failed with exit code: $LASTEXITCODE"
        return $false
    }
}

Backup-ToGitHub
exit $LASTEXITCODE
