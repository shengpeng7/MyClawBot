# OpenClaw 自动备份配置说明

## ✅ 配置完成

已成功配置 OpenClaw 原生自动备份机制，使用 OpenClaw 的 **cron 任务系统** 实现定时备份。

---

## 📋 方案选择

### 选择的方案：OpenClaw Cron 机制

**原因**：
1. ✅ OpenClaw 原生支持，无需外部依赖
2. ✅ 已内置 cron 命令 (`openclaw cron`)
3. ✅ 支持多种调度模式（cron 表达式、every N hours）
4. ✅ 执行记录可追踪
5. ✅ 比 HEARTBEAT 更适合定时任务
6. ✅ 比 Windows 任务计划程序更集成

### 备选方案（未采用）
- ❌ HEARTBEAT.md 扩展方式：适合检查类任务，不适合执行脚本
- ❌ 独立 cron 会话：复杂且不必要
- ❌ Windows 任务计划程序：外部依赖，不符合 OpenClaw 原生原则

---

## 🛠️ 实施细节

### 1. 备份脚本位置
```
$env:USERPROFILE\.openclaw\scripts\backup_to_github.ps1
C:\Users\ZhuanZ1\.openclaw\scripts\backup_to_github.ps1
```

### 2. 备份内容
- ✅ **Memory**: `memory/` 目录 + `MEMORY.md`
- ✅ **Workspace**: 整个工作区（排除 github_backup、backups、logs）
- ✅ **OpenClaw Skills**: `$env:USERPROFILE\.openclaw\skills\`（排除 node_modules、*.exe、*.dll）
- ✅ **Agents Skills**: `$env:USERPROFILE\.agents\skills\`（排除 node_modules、*.exe、*.dll）
- ✅ **配置文件**: `openclaw.json`、`*.md` 文档

### 3. 排除项
- ❌ `node_modules` 目录（体积大，可重新安装）
- ❌ `*.exe`、`*.dll` 文件（超过 GitHub 100MB 限制）
- ❌ `github_backup/`、`backups/`、`logs/` 目录（避免循环备份）
- ❌ `*.log`、`*.tmp`、`*.pid` 临时文件

### 4. Cron 任务配置

**每 4 小时备份**：
- **ID**: `d22b0663-9bb2-49ad-abea-b124359a031b`
- **名称**: `GitHub Backup Every 4h`
- **调度**: `every 4h`
- **时区**: UTC
- **下次执行**: 4 小时后
- **执行命令**: `powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.openclaw\scripts\backup_to_github.ps1"`

**每日定时备份**（已存在）：
- **10:00**: `Daily Backup 10:00` (Asia/Shanghai)
- **17:00**: `Daily Backup 17:00` (Asia/Shanghai)
- **23:00**: `Daily Backup 23:00` (Asia/Shanghai)

---

## 🔧 管理命令

### 查看 cron 任务
```powershell
openclaw cron list
```

### 手动执行备份
```powershell
openclaw cron run "d22b0663-9bb2-49ad-abea-b124359a031b"
```

### 查看执行历史
```powershell
openclaw cron runs --id "d22b0663-9bb2-49ad-abea-b124359a031b" --limit 10
```

### 查看备份日志
```powershell
Get-Content "$env:USERPROFILE\.openclaw\scripts\backup.log" -Tail 20 -Encoding UTF8
```

### 禁用/启用备份任务
```powershell
openclaw cron disable "d22b0663-9bb2-49ad-abea-b124359a031b"
openclaw cron enable "d22b0663-9bb2-49ad-abea-b124359a031b"
```

### 删除备份任务
```powershell
openclaw cron rm "d22b0663-9bb2-49ad-abea-b124359a031b"
```

---

## 📊 备份验证

### 检查 GitHub 仓库
访问：https://github.com/shengpeng7/MyOpenClaw

### 查看最新提交
```powershell
git -C "$env:USERPROFILE\.openclaw\github_backup\MyOpenClaw" log --oneline -5
```

### 本地验证备份
```powershell
# 检查备份目录
Get-ChildItem "$env:USERPROFILE\.openclaw\github_backup\MyOpenClaw"

# 检查备份内容
Get-ChildItem "$env:USERPROFILE\.openclaw\github_backup\MyOpenClaw\memory"
Get-ChildItem "$env:USERPROFILE\.openclaw\github_backup\MyOpenClaw\workspace"
Get-ChildItem "$env:USERPROFILE\.openclaw\github_backup\MyOpenClaw\skills"
```

---

## ⚠️ 注意事项

1. **GitHub 文件大小限制**: 单个文件不能超过 100MB（已排除 *.exe、*.dll）
2. **网络要求**: 需要能访问 GitHub
3. **Git 配置**: 需要已配置 Git 用户信息
4. **首次备份**: 首次运行会自动克隆仓库，可能需要几分钟
5. **变更检测**: 无变更时不会提交推送，节省资源

---

## 🔄 故障排查

### 备份失败
1. 检查日志：`Get-Content "$env:USERPROFILE\.openclaw\scripts\backup.log"`
2. 检查网络连接
3. 检查 Git 配置：`git config --list`
4. 手动运行脚本测试

### Cron 任务未执行
1. 检查网关状态：`openclaw gateway status`
2. 检查任务状态：`openclaw cron list`
3. 手动触发测试：`openclaw cron run <job-id>`

### 推送失败
1. 检查 GitHub 访问
2. 检查是否有大文件：`Get-ChildItem -Recurse | Where-Object { $_.Length -gt 50MB }`
3. 清理 git 历史中的大文件（如需要）

---

## 📝 更新历史

- **2026-03-19**: 创建自动备份机制
  - 创建备份脚本 `backup_to_github.ps1`
  - 配置每 4 小时 cron 任务
  - 排除大文件和临时文件
  - 测试备份功能正常

---

**配置完成！✅**

备份将自动执行，无需人工干预。定期检查备份日志和 GitHub 仓库确保正常运行。
