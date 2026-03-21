module.exports = {
  apps: [
    {
      name: 'openclaw-gateway',
      script: 'openclaw',
      args: 'gateway start',
      interpreter: 'none',
      cwd: 'C:\\Users\\ZhuanZ1\\.openclaw',
      watch: false,
      autorestart: true,
      restart_delay: 3000,
      max_restarts: 10,
      error_file: './logs/pm2-gateway-error.log',
      out_file: './logs/pm2-gateway-out.log',
      log_file: './logs/pm2-gateway-combined.log',
      time: true,
    }
  ]
};
