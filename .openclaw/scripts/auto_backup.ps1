# OpenClaw 自动备份脚本
# 每 4 小时执行一次，备份到 GitHub

$ErrorActionPreference = "Continue"
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$logFile = "$env:USERPROFILE\.openclaw\logs\backup_$(Get-Date -Format 'yyyyMMdd').log"

function Write-Log {
    param([string]$Message)
    $logEntry = "[$timestamp] $Message"
    Add-Content -Path $logFile -Value $logEntry -Force
}

Write-Log "=== 开始自动备份 ==="

# 确保日志目录存在
$logDir = Split-Path $logFile -Parent
if (!(Test-Path $logDir)) {
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
}

# 切换到工作目录
Set-Location "$env:USERPROFILE\.openclaw\workspace" -ErrorAction SilentlyContinue

# 检查网络
try {
    Test-Connection github.com -Count 1 -Quiet | Out-Null
    Write-Log "✅ 网络连接正常"
} catch {
    Write-Log "❌ 网络错误：$_"
    exit 1
}

# 备份目录
$backupDir = "$env:USERPROFILE\.openclaw\github_backup\MyOpenClaw"
$repoUrl = "https://github.com/shengpeng7/MyOpenClaw.git/"

# 如果仓库不存在，先克隆
if (!(Test-Path $backupDir)) {
    Write-Log "📦 首次克隆仓库..."
    git clone $repoUrl $backupDir 2>&1 | ForEach-Object { Write-Log $_ }
}

Set-Location $backupDir

# 拉取最新代码
Write-Log "📥 拉取最新代码..."
git pull origin main 2>&1 | ForEach-Object { Write-Log $_ }

# 备份 Memory
Write-Log "📝 备份 Memory..."
Copy-Item -Path "$env:USERPROFILE\.openclaw\workspace\memory\*" -Destination "$backupDir\memory\" -Recurse -Force -ErrorAction SilentlyContinue
Copy-Item -Path "$env:USERPROFILE\.openclaw\workspace\MEMORY.md" -Destination "$backupDir\memory\" -Force -ErrorAction SilentlyContinue

# 备份 Workspace
Write-Log "💼 备份 Workspace..."
Get-ChildItem "$env:USERPROFILE\.openclaw\workspace" -Exclude "github_backup","backups","logs" | 
    Copy-Item -Destination "$backupDir\workspace\" -Recurse -Force -ErrorAction SilentlyContinue

# 备份 Skills
Write-Log "🛠️ 备份 Skills..."
if (Test-Path "$env:USERPROFILE\.openclaw\skills") {
    Copy-Item -Path "$env:USERPROFILE\.openclaw\skills\*" -Destination "$backupDir\skills\openclaw\" -Recurse -Force -ErrorAction SilentlyContinue
}
if (Test-Path "$env:USERPROFILE\.agents\skills") {
    Copy-Item -Path "$env:USERPROFILE\.agents\skills\*" -Destination "$backupDir\skills\agents\" -Recurse -Force -ErrorAction SilentlyContinue
}

# 提交并推送
Write-Log "📤 提交并推送..."
git add . 2>&1 | ForEach-Object { Write-Log $_ }

$status = git status --porcelain
if ($status) {
    git commit -m "Auto Backup: $timestamp" 2>&1 | ForEach-Object { Write-Log $_ }
    git push origin main 2>&1 | ForEach-Object { Write-Log $_ }
    Write-Log "✅ 备份完成，有更新"
} else {
    Write-Log "✅ 备份完成，无变更"
}

Write-Log "=== 备份结束 ===`n"
