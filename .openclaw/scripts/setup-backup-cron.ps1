# OpenClaw 自动备份 Cron 配置脚本
# 用法：以管理员身份运行此脚本

$taskName = "OpenClaw-Auto-Backup"
$scriptPath = "C:\Users\ZhuanZ1\.openclaw\scripts\backup-to-github.ps1"
$logFile = "C:\Users\ZhuanZ1\.openclaw\logs\backup-cron.log"

Write-Host "🔧 正在配置 OpenClaw 自动备份任务..." -ForegroundColor Cyan

# 删除旧任务
Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue

# 创建 3 个触发器：每天 00:08, 10:08, 17:08
$triggers = @()

# 00:08
$trigger1 = New-ScheduledTaskTrigger -Daily -At 00:08
$triggers += $trigger1

# 10:08
$trigger2 = New-ScheduledTaskTrigger -Daily -At 10:08
$triggers += $trigger2

# 17:08
$trigger3 = New-ScheduledTaskTrigger -Daily -At 17:08
$triggers += $trigger3

# 创建任务动作
$action = New-ScheduledTaskAction -Execute "PowerShell.exe" `
    -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$scriptPath`""

# 创建设置
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -RunOnlyIfNetworkAvailable `
    -RestartCount 2 `
    -RestartInterval (New-TimeSpan -Minutes 5) `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 30)

# 注册任务（使用多触发器需要分别注册）
Write-Host "📅 创建 3 个定时任务：" -ForegroundColor Yellow
Write-Host "   • 每天 00:08"
Write-Host "   • 每天 10:08"
Write-Host "   • 每天 17:08"

# 为每个时间点创建独立任务
$timePoints = @("00:08", "10:08", "17:08")
foreach ($time in $timePoints) {
    $subTaskName = "$taskName-$($time.Replace(':', '-'))"
    
    # 删除旧的子任务
    Unregister-ScheduledTask -TaskName $subTaskName -Confirm:$false -ErrorAction SilentlyContinue
    
    # 创建触发器
    $trigger = New-ScheduledTaskTrigger -Daily -At $time
    
    # 注册任务
    Register-ScheduledTask -TaskName $subTaskName `
        -Action $action `
        -Trigger $trigger `
        -Settings $settings `
        -Description "OpenClaw 自动备份到 GitHub ($time)" `
        -Force | Out-Null
    
    Write-Host "  ✅ $subTaskName"
}

Write-Host ""
Write-Host "✅ 自动备份配置完成！" -ForegroundColor Green
Write-Host ""
Write-Host "📋 任务列表:"
Get-ScheduledTask -TaskName "$taskName-*" | Select-Object TaskName, State | Format-Table -AutoSize
Write-Host ""
Write-Host "📄 日志位置：$logFile"
Write-Host "🔍 手动测试：SchTasks /Run /TN `"$taskName-10-08`""
Write-Host ""
Write-Host "按任意键退出..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
