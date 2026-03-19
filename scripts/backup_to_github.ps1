# backup_to_github.ps1
# OpenClaw 自动备份脚本 - 每 4 小时执行一次

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$backupDir = "$env:USERPROFILE\.openclaw\github_backup\MyOpenClaw"
$repoUrl = "https://github.com/shengpeng7/MyOpenClaw.git"

Write-Host "========== 开始 OpenClaw 自动备份 =========="
Write-Host "备份时间：$timestamp"

# 确保备份目录存在
if (!(Test-Path $backupDir)) {
    Write-Host "克隆仓库到 $backupDir"
    git clone $repoUrl $backupDir
}

# 切换到备份目录并拉取最新代码
Set-Location $backupDir
Write-Host "拉取最新代码..."
git fetch origin main
git reset --hard origin/main

# 创建目标目录
$memoryDir = "$backupDir\memory"
$workspaceDir = "$backupDir\workspace"
$skillsOpenClawDir = "$backupDir\skills\openclaw"
$skillsAgentsDir = "$backupDir\skills\agents"
$agentsDir = "$backupDir\agents"
$cronDir = "$backupDir\cron"
$scriptsDir = "$backupDir\scripts"

if (!(Test-Path $memoryDir)) { New-Item -ItemType Directory -Path $memoryDir -Force }
if (!(Test-Path $workspaceDir)) { New-Item -ItemType Directory -Path $workspaceDir -Force }
if (!(Test-Path $skillsOpenClawDir)) { New-Item -ItemType Directory -Path $skillsOpenClawDir -Force }
if (!(Test-Path $skillsAgentsDir)) { New-Item -ItemType Directory -Path $skillsAgentsDir -Force }
if (!(Test-Path $agentsDir)) { New-Item -ItemType Directory -Path $agentsDir -Force }
if (!(Test-Path $cronDir)) { New-Item -ItemType Directory -Path $cronDir -Force }
if (!(Test-Path $scriptsDir)) { New-Item -ItemType Directory -Path $scriptsDir -Force }

# 备份 Memory
Write-Host "备份 Memory..."
if (Test-Path "$env:USERPROFILE\.openclaw\workspace\memory") {
    Copy-Item -Path "$env:USERPROFILE\.openclaw\workspace\memory\*" -Destination "$memoryDir\" -Recurse -Force
}
if (Test-Path "$env:USERPROFILE\.openclaw\workspace\MEMORY.md") {
    Copy-Item -Path "$env:USERPROFILE\.openclaw\workspace\MEMORY.md" -Destination "$memoryDir\" -Force
}

# 备份 Workspace
Write-Host "备份 Workspace..."
# 排除目录：github_backup, backups, logs, node_modules, credentials, identity, models, browser, media, canvas
$excludeList = @("github_backup","backups","logs","node_modules","credentials","identity","models","browser","media","canvas")
$items = Get-ChildItem "$env:USERPROFILE\.openclaw\workspace" -Exclude $excludeList
foreach ($item in $items) {
    Write-Host "  - $($item.Name)"
    Copy-Item -Path $item.FullName -Destination "$workspaceDir\$($item.Name)" -Recurse -Force
}
# 排除大文件
Get-ChildItem "$workspaceDir" -Include *.exe,*.dll -Recurse | Where-Object { $_.Length -gt 10MB } | Remove-Item -Force
# 排除日志和临时文件
Get-ChildItem "$workspaceDir" -Include *.log,*.tmp,*.pid -Recurse | Remove-Item -Force

# 备份 .agents 目录
Write-Host "📦 备份 .agents 目录..."
if (Test-Path "$env:USERPROFILE\.agents") {
    # 排除 node_modules 和大文件
    $destPath = "$agentsDir"
    if (Test-Path $destPath) { Remove-Item -Path $destPath -Recurse -Force }
    Copy-Item -Path "$env:USERPROFILE\.agents\*" -Destination "$destPath\" -Recurse -Force
    # 删除 node_modules
    $nodeModules = "$destPath\node_modules"
    if (Test-Path $nodeModules) { Remove-Item -Path $nodeModules -Recurse -Force }
    # 删除大文件
    Get-ChildItem $destPath -Include *.exe,*.dll -Recurse | Remove-Item -Force
    Write-Host "  ✅ .agents 备份完成"
}

# 备份 cron 配置
Write-Host "⏰ 备份 cron 配置..."
if (Test-Path "$env:USERPROFILE\.openclaw\cron") {
    Copy-Item -Path "$env:USERPROFILE\.openclaw\cron\*" -Destination "$cronDir\" -Recurse -Force
    Write-Host "  ✅ cron 配置备份完成"
}

# 备份 scripts
Write-Host "📜 备份 scripts..."
if (Test-Path "$env:USERPROFILE\.openclaw\scripts") {
    Copy-Item -Path "$env:USERPROFILE\.openclaw\scripts\*" -Destination "$scriptsDir\" -Recurse -Force
    Write-Host "  ✅ scripts 备份完成"
}

# 备份 .openclaw 根目录的配置文件
Write-Host "📋 备份根目录配置文件..."
Get-ChildItem "$env:USERPROFILE\.openclaw" -File -Include *.md, *.json, *.yml, *.yaml | 
    Copy-Item -Destination "$workspaceDir\" -Force -ErrorAction SilentlyContinue
Write-Host "  ✅ 根目录配置文件备份完成"

# 备份 OpenClaw Skills
Write-Host "备份 OpenClaw Skills..."
if (Test-Path "$env:USERPROFILE\.openclaw\skills") {
    $skills = Get-ChildItem "$env:USERPROFILE\.openclaw\skills" -Directory
    foreach ($skill in $skills) {
        Write-Host "  - $($skill.Name)"
        # 排除 node_modules 和大文件
        $destPath = "$skillsOpenClawDir\$($skill.Name)"
        if (Test-Path $destPath) { Remove-Item -Path $destPath -Recurse -Force }
        $skill | Copy-Item -Destination "$skillsOpenClawDir\" -Recurse -Force
        # 删除 node_modules
        $nodeModules = "$destPath\node_modules"
        if (Test-Path $nodeModules) { Remove-Item -Path $nodeModules -Recurse -Force }
        # 删除大文件（超过 10MB）
        Get-ChildItem $destPath -Include *.exe,*.dll -Recurse | Where-Object { $_.Length -gt 10MB } | Remove-Item -Force
        # 删除日志和临时文件
        Get-ChildItem $destPath -Include *.log,*.tmp,*.pid -Recurse | Remove-Item -Force
    }
}

# 备份 Agents Skills
Write-Host "备份 Agents Skills..."
if (Test-Path "$env:USERPROFILE\.agents\skills") {
    $skills = Get-ChildItem "$env:USERPROFILE\.agents\skills" -Directory
    foreach ($skill in $skills) {
        Write-Host "  - $($skill.Name)"
        $destPath = "$skillsAgentsDir\$($skill.Name)"
        if (Test-Path $destPath) { Remove-Item -Path $destPath -Recurse -Force }
        $skill | Copy-Item -Destination "$skillsAgentsDir\" -Recurse -Force
        $nodeModules = "$destPath\node_modules"
        if (Test-Path $nodeModules) { Remove-Item -Path $nodeModules -Recurse -Force }
        # 删除大文件（超过 10MB）
        Get-ChildItem $destPath -Include *.exe,*.dll -Recurse | Where-Object { $_.Length -gt 10MB } | Remove-Item -Force
        # 删除日志和临时文件
        Get-ChildItem $destPath -Include *.log,*.tmp,*.pid -Recurse | Remove-Item -Force
    }
}

# Git 提交
Write-Host "检查变更..."
git add .
$status = git status --porcelain

if ($status) {
    Write-Host "检测到变更，提交中..."
    git commit -m "Auto Backup: $timestamp"
    Write-Host "推送到 GitHub..."
    git push origin main
    Write-Host "✅ 备份完成：$timestamp"
} else {
    Write-Host "✅ 无变更：$timestamp"
}

Write-Host "========== 备份完成 =========="
