# OpenClaw 自动备份脚本 - 备份到 GitHub
# 用法：powershell -ExecutionPolicy Bypass -File backup-to-github.ps1

$backupRoot = "C:\Users\ZhuanZ1\.openclaw"
$backupTemp = "$backupRoot\.backup-temp"
$logFile = "$backupRoot\logs\backup-github.log"
$repoUrl = "https://github.com/shengpeng7/MyOpenClaw.git"

# 需要排除的敏感目录和文件
$excludePatterns = @(
    "credentials",
    "identity", 
    "logs",
    "feishu",
    "devices",
    "delivery-queue",
    "completions",
    "canvas",
    "agents",
    "cron",
    "memory",
    "*.log",
    "exec-approvals.json",
    "update-check.json",
    "*.bak",
    "*.bak.*",
    "temp",
    ".backup-temp",
    "node_modules"
)

function Write-Log {
    param([string]$message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] $message"
    
    $logDir = Split-Path $logFile -Parent
    if (!(Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }
    
    Add-Content -Path $logFile -Value $logEntry
    Write-Host $logEntry
}

function Test-Git {
    try {
        $null = git --version
        return $true
    } catch {
        return $false
    }
}

function Test-GitConfigured {
    $email = git config user.email 2>$null
    $name = git config user.name 2>$null
    return ($email -and $name)
}

function New-Backup {
    Write-Log "🚀 开始备份 OpenClaw 配置..."
    
    # 检查 Git
    if (!(Test-Git)) {
        Write-Log "❌ Git 未安装，备份失败"
        return $false
    }
    
    # 检查 Git 配置
    if (!(Test-GitConfigured)) {
        Write-Log "❌ Git 未配置用户信息，备份失败"
        return $false
    }
    
    # 清理临时目录
    if (Test-Path $backupTemp) {
        Remove-Item -Path $backupTemp -Recurse -Force
    }
    New-Item -ItemType Directory -Path $backupTemp | Out-Null
    
    # 复制文件（排除敏感内容）
    Write-Log "📦 复制配置文件..."
    $copyCount = 0
    
    # 复制 config
    if (Test-Path "$backupRoot\openclaw.json") {
        Copy-Item "$backupRoot\openclaw.json" "$backupTemp\config\" -Force
        $copyCount++
    }
    
    # 复制 skills（排除 node_modules）
    if (Test-Path "$backupRoot\skills") {
        Copy-Item "$backupRoot\skills" "$backupTemp\" -Recurse -Force
        $copyCount++
    }
    
    # 复制 extensions（排除 node_modules）
    if (Test-Path "$backupRoot\extensions") {
        # 只复制关键文件，排除 node_modules
        Get-ChildItem "$backupRoot\extensions" -Directory | ForEach-Object {
            $extName = $_.Name
            Write-Log "  → 复制扩展：$extName"
            
            # 创建目标目录
            $targetDir = "$backupTemp\extensions\$extName"
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
            
            # 复制除 node_modules 外的所有文件
            Get-ChildItem $_.FullName -Recurse -File | Where-Object {
                $_.FullName -notlike "*\node_modules\*" -and 
                $_.FullName -notlike "*\*.log"
            } | ForEach-Object {
                $relativePath = $_.FullName.Replace($_.Directory.Root.FullName, "").TrimStart('\')
                $targetPath = Join-Path $targetDir $relativePath
                $targetParent = Split-Path $targetPath -Parent
                if (!(Test-Path $targetParent)) {
                    New-Item -ItemType Directory -Path $targetParent -Force | Out-Null
                }
                Copy-Item $_.FullName -Destination $targetPath -Force
            }
        }
        $copyCount++
    }
    
    # 复制 workspace
    if (Test-Path "$backupRoot\workspace") {
        Copy-Item "$backupRoot\workspace" "$backupTemp\" -Recurse -Force
        $copyCount++
    }
    
    # 复制 scripts
    if (Test-Path "$backupRoot\scripts") {
        Copy-Item "$backupRoot\scripts" "$backupTemp\" -Recurse -Force
        $copyCount++
    }
    
    # 创建 .gitignore
    $gitignore = @"
# 敏感信息
credentials/
identity/
logs/
feishu/
devices/
delivery-queue/
completions/
canvas/
agents/
memory/
cron/

# 运行时文件
*.log
exec-approvals.json
update-check.json
gateway.pid

# 备份文件
*.bak
*.bak.*
.backup-temp/

# 依赖
node_modules/
"@
    $gitignore | Out-File -FilePath "$backupTemp\.gitignore" -Encoding utf8
    
    Write-Log "📦 已复制 $copyCount 个主要目录"
    
    # Git 操作
    Set-Location $backupTemp
    
    # 初始化或清理 Git
    if (Test-Path ".git") {
        Remove-Item -Path ".git" -Recurse -Force
    }
    git init | Out-Null
    git remote add origin $repoUrl 2>$null
    
    # 提交
    $commitTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $commitMsg = "Auto backup: $commitTime"
    
    git add . | Out-Null
    $changes = git status --porcelain
    
    if ($changes) {
        git commit -m $commitMsg | Out-Null
        
        # 推送
        Write-Log "☁️  推送到 GitHub..."
        try {
            git push -u origin main --force 2>&1 | Out-Null
            Write-Log "✅ 备份成功！"
            return $true
        } catch {
            Write-Log "❌ 推送失败：$_"
            return $false
        }
    } else {
        Write-Log "ℹ️  无变更，跳过推送"
        return $true
    }
}

# 主程序
try {
    $result = New-Backup
    
    # 清理临时目录
    if (Test-Path $backupTemp) {
        Remove-Item -Path $backupTemp -Recurse -Force
    }
    
    if ($result) {
        Write-Log "🎉 备份流程完成"
        exit 0
    } else {
        Write-Log "⚠️  备份完成但有错误"
        exit 1
    }
} catch {
    Write-Log "❌ 备份异常：$_"
    
    # 清理
    if (Test-Path $backupTemp) {
        Remove-Item -Path $backupTemp -Recurse -Force
    }
    
    exit 1
}
