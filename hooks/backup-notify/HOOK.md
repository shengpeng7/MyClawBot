# Backup Notification Hook

这个钩子在每次备份完成后发送飞书通知。

## 触发事件

- `backup.completed` - 备份成功完成
- `backup.failed` - 备份失败

## 配置

在 `openclaw.json` 中添加：

```json
{
  "hooks": {
    "backup-notify": {
      "enabled": true,
      "channel": "feishu",
      "user": "ou_d513724b64ddb4a7d8a80b95d6023cf1"
    }
  }
}
```
