// Backup Notification Hook Handler
// Sends Feishu notification after backup completes

export default async function hook(event, context) {
  const { type, data } = event;
  
  if (type === 'backup.completed') {
    return {
      action: 'message',
      channel: 'feishu',
      target: 'ou_d513724b64ddb4a7d8a80b95d6023cf1',
      message: `✅ OpenClaw 备份完成！\n\n时间：${new Date().toLocaleString('zh-CN', { timeZone: 'Asia/Shanghai' })}\n仓库：https://github.com/shengpeng7/home-win\n\n备份内容：\n- media/ 重要资料\n- workspace/ 工作区配置\n- skills/ 技能文件\n- cron/ 定时任务\n- 其他配置文件`,
    };
  }
  
  if (type === 'backup.failed') {
    return {
      action: 'message',
      channel: 'feishu',
      target: 'ou_d513724b64ddb4a7d8a80b95d6023cf1',
      message: `❌ OpenClaw 备份失败\n\n时间：${new Date().toLocaleString('zh-CN', { timeZone: 'Asia/Shanghai' })}\n错误：${data.error || '未知错误'}\n\n请检查日志：C:\\Users\\ZhuanZ1\\.openclaw\\logs\\backup-github.log`,
    };
  }
  
  return null;
}
