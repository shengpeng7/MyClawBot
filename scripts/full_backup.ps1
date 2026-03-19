# 完整备份 .openclaw 到 MyClawBot
$repoUrl = "https://github.com/shengpeng7/MyClawBot"
$backupDir = "$env:USERPROFILE\.openclaw\myclawbot_backup"
$sourceDir = "$env:USERPROFILE\.openclaw"

Write-Host "🔄 开始备份 .openclaw 到 MyClawBot..."

# 确保目录存在
if (!(Test-Path $backupDir)) {
    Write-Host "克隆仓库..."
    git clone $repoUrl $backupDir
}

Set-Location $backupDir
git pull origin main

# 创建 .gitignore
@"
# 排除大文件
*.exe
*.dll
*.zip
*.tar.gz
*.log

# 排除 node_modules
node_modules/

# 排除敏感目录
credentials/
identity/

# 排除运行时目录
delivery-queue/
completions/
"@ | Out-File -FilePath "$backupDir\.gitignore" -Encoding utf8

# 复制所有内容
Write-Host "📦 复制文件..."
Get-ChildItem $sourceDir -Exclude "myclawbot_backup","github_backup" | 
    ForEach-Object {
        $dest = "$backupDir\$($_.Name)"
        if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
        Copy-Item $_.FullName -Destination $backupDir -Recurse -Force
    }

# 提交推送
Write-Host "📤 提交到 GitHub..."
git add .
$status = git status --porcelain
if ($status) {
    git commit -m "Full backup: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    git push origin main
    Write-Host "✅ 备份完成"
} else {
    Write-Host "✅ 无变更，跳过提交"
}
