const { chromium } = require('playwright');

(async () => {
  console.log('🚀 启动 Playwright（有头模式）...');
  
  const browser = await chromium.launch({ 
    headless: false,
    slowMo: 100  // 慢动作，方便观看
  });
  
  const context = await browser.newContext({
    viewport: { width: 1920, height: 1080 }
  });
  
  const page = await context.newPage();
  
  // 监听新标签页事件
  let searchResultPage = null;
  context.on('page', (newPage) => {
    console.log('🆕 检测到新标签页:', newPage.url());
    searchResultPage = newPage;
  });
  
  console.log('🌐 打开猎聘网...');
  await page.goto('https://www.liepin.com', { waitUntil: 'networkidle' });
  console.log('✅ 猎聘网已打开');
  
  await page.waitForTimeout(2000);
  
  console.log('🔍 搜索 VR...');
  const searchInput = page.locator('input[placeholder*="职位"], input[placeholder*="公司"], .search-input').first();
  await searchInput.fill('VR');
  console.log('✅ 已输入 "VR"');
  
  await page.waitForTimeout(1000);
  
  console.log('🖱️ 点击搜索（按 Enter）...');
  await searchInput.press('Enter');
  console.log('✅ 已按 Enter 搜索');
  
  console.log('⏳ 等待搜索结果（检测新标签页）...');
  await page.waitForTimeout(5000);
  
  // 检查是否有新标签页打开
  const pages = context.pages();
  console.log('📑 当前标签页数量:', pages.length);
  
  if (pages.length > 1) {
    // 有新标签页，切换到最新的
    searchResultPage = pages[pages.length - 1];
    await searchResultPage.bringToFront();
    
    console.log('✅ 切换到新标签页');
    
    const title = await searchResultPage.title();
    const url = searchResultPage.url();
    
    console.log('');
    console.log('📊 搜索结果页面信息:');
    console.log('  标题:', title);
    console.log('  URL:', url);
    console.log('');
  } else {
    // 没有新标签页，检查当前页面
    const title = await page.title();
    const url = page.url();
    
    console.log('');
    console.log('📊 当前页面信息:');
    console.log('  标题:', title);
    console.log('  URL:', url);
    console.log('  ⚠️ 没有检测到新标签页');
    console.log('');
  }
  
  console.log('✅ Playwright 演示完成！');
  console.log('');
  console.log('浏览器保持打开，按 Ctrl+C 关闭');
  
  // 保持浏览器打开
  await new Promise(() => {});
})();
