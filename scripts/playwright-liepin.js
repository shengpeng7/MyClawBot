const { chromium } = require('playwright');

(async () => {
  console.log('启动浏览器（有头模式）...');
  
  const browser = await chromium.launch({ 
    headless: false,
    args: ['--start-maximized']
  });
  
  const page = await browser.newPage();
  
  console.log('打开猎聘网...');
  await page.goto('https://www.liepin.com');
  await page.waitForTimeout(3000);
  
  console.log('搜索 VR...');
  await page.fill('input[placeholder*="职位"], input[placeholder*="公司"], .search-input', 'VR');
  await page.waitForTimeout(1000);
  
  console.log('点击搜索...');
  await page.click('button:has-text("搜索"), .search-btn, [type="submit"]');
  await page.waitForTimeout(5000);
  
  console.log('等待搜索结果...');
  await page.waitForTimeout(3000);
  
  const title = await page.title();
  console.log('当前页面标题:', title);
  
  console.log('按 Ctrl+C 关闭浏览器');
})();
