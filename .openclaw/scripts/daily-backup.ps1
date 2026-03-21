# Daily Backup Script for OpenClaw
# 每天自动备份到 GitHub (23:00, 10:00, 17:00)
# 备份整个 .openclaw 目录（包含 agents、cron、logs、workspace 等）

$ErrorActionPreference = "Stop"
$backupDir = "C:\Users\ZhuanZ1\.openclaw"
$logFile = "$backupDir\scripts\backup.log"

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp - $Message" | Out-File -FilePath $logFile -Append
    Write-Host "$timestamp - $Message"
}

try {
    Write-Log "========== 开始备份 OpenClaw 数据 =========="
    
    # 切换到备份目录
    Set-Location $backupDir
    
    # 检查 git 状态
    $status = git status --porcelain
    if ($status) {
        Write-Log "检测到变更，开始添加文件..."
        
        # 添加所有变更
        git add -A
        
        # 提交变更
        $commitMsg = "Auto backup: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
        git commit -m $commitMsg
        
        # 推送到 GitHub
        Write-Log "正在推送到 GitHub (shengpeng7/MyOpenClaw)..."
        git push origin main
        
        Write-Log "✅ 备份成功完成！"
        Write-Log "========== 备份完成 =========="
    } else {
        Write-Log "ℹ️ 没有变更，跳过备份。"
        Write-Log "========== 备份跳过 =========="
    }
} catch {
    Write-Log "❌ 错误：$($_.Exception.Message)"
    Write-Log "========== 备份失败 =========="
    exit 1
}
