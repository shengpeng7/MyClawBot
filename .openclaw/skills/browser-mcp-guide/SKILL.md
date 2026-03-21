# 浏览器操控 MCP 使用指南

## ⚠️ 强制约束（必须遵守）

**浏览器模式**: 必须使用 `profile="user"` + Chrome DevTools MCP 连接真实 Chrome
**禁止使用**: openclaw 隔离模式、Extension Relay 等其他模式
**原因**: 需要登录状态和操作真实浏览器

---

## 📋 标准操作流程

### 1. 验证浏览器连接

**第一步必须检查**，确保 MCP 已连接：

```javascript
browser(action="status", profile="user")
```

**预期响应**：
```json
{
  "enabled": true,
  "profile": "user",
  "driver": "existing-session",
  "transport": "chrome-mcp",
  "running": true,
  "cdpReady": true
}
```

**如果失败**：
- 汇报："浏览器未连接，请鹏哥打开 `chrome://inspect/#remote-debugging` 并勾选 'Allow remote debugging'"
- **不要重试**，等待用户授权

---

### 2. 查看当前标签页

```javascript
browser(action="tabs", profile="user")
```

**响应示例**：
```json
{
  "tabs": [
    {"targetId": "1", "title": "猎聘网", "url": "https://www.liepin.com/..."},
    {"targetId": "2", "title": "GitHub", "url": "https://github.com/..."}
  ]
}
```

---

### 3. 打开网页

```javascript
browser(action="open", profile="user", url="https://www.liepin.com")
```

---

### 4. 页面快照（获取页面内容）

```javascript
browser(action="snapshot", profile="user", targetId="1")
```

**参数说明**：
- `targetId`: 从 `tabs` 响应中获取的标签页 ID

**响应内容**：
- 页面所有元素的文本和引用（ref）
- 可用于查找要点击的元素

---

### 5. 点击元素

```javascript
browser(action="act", kind="click", profile="user", ref="1_111", targetId="1")
```

**参数说明**：
- `ref`: 从 `snapshot` 响应中获取的元素引用
- `targetId`: 当前标签页 ID

---

### 6. 输入文本

```javascript
browser(action="act", kind="type", profile="user", ref="1_19", text="VR", targetId="1")
```

---

### 7. 导航到新 URL

```javascript
browser(action="navigate", profile="user", url="https://www.liepin.com/zhaopin/?key=VR", targetId="1")
```

---

### 8. 截图

```javascript
browser(action="screenshot", profile="user", targetId="1", fullPage=true)
```

---

## 🎯 完整示例：猎聘网职位采集

```javascript
// 1. 验证连接
browser(action="status", profile="user")

// 2. 打开猎聘网
browser(action="open", profile="user", url="https://www.liepin.com")

// 3. 查看标签页，获取 targetId
browser(action="tabs", profile="user")

// 4. 获取页面快照
browser(action="snapshot", profile="user", targetId="1")

// 5. 在搜索框输入"VR"
browser(action="act", kind="type", profile="user", ref="1_19", text="VR", targetId="1")

// 6. 点击搜索按钮
browser(action="act", kind="click", profile="user", ref="1_21", targetId="1")

// 7. 等待页面加载后，再次快照
browser(action="snapshot", profile="user", targetId="1")

// 8. 点击筛选条件（上海、100 万以上）
browser(action="act", kind="click", profile="user", ref="1_50", targetId="1") // 上海
browser(action="act", kind="click", profile="user", ref="1_70", targetId="1") // 100 万以上

// 9. 采集职位列表
browser(action="snapshot", profile="user", targetId="1")

// 10. 逐个点击职位采集详情
browser(action="act", kind="click", profile="user", ref="1_111", targetId="1")

// 11. 获取详情页内容
browser(action="snapshot", profile="user", targetId="1")

// 12. 返回列表页（关闭详情页标签）
browser(action="act", kind="close", profile="user", targetId="2") // 关闭详情页，返回列表
```

---

## ❌ 常见错误

### 错误 1：忘记使用 profile="user"
```javascript
// ❌ 错误
browser(action="open", url="https://www.liepin.com")

// ✅ 正确
browser(action="open", profile="user", url="https://www.liepin.com")
```

### 错误 2：没有先验证连接
```javascript
// ❌ 错误：直接操作
browser(action="open", profile="user", url="https://www.liepin.com")

// ✅ 正确：先验证
browser(action="status", profile="user")
// 确认 connected=true 后再继续
```

### 错误 3：使用错误的 targetId
```javascript
// ❌ 错误：随便写一个
browser(action="snapshot", profile="user", targetId="999")

// ✅ 正确：从 tabs 响应中获取
browser(action="tabs", profile="user")
// 使用返回的 targetId
```

---

## 📝 任务模板

### 模板：浏览器自动化任务

```
# 任务名称

## ⚠️ 强制约束
**浏览器模式**: 必须使用 `profile="user"` + Chrome DevTools MCP
**禁止使用**: openclaw 隔离模式、Extension Relay

## 执行步骤

### 1. 验证浏览器连接
```javascript
browser(action="status", profile="user")
// 确认 connected=true

### 2. 打开网页
browser(action="open", profile="user", url="目标 URL")

### 3. 查看标签页
browser(action="tabs", profile="user")
// 获取 targetId

### 4. 执行操作
// 使用 snapshot → act → snapshot 循环
```

## 汇报要求
- 每完成 X 步汇报一次
- 遇到问题立即汇报
```

---

## 🔑 关键要点

1. **永远使用** `profile="user"`
2. **先验证** 连接状态再操作
3. **从 tabs 获取** targetId，不要猜
4. **snapshot → act → snapshot** 循环操作
5. **关闭不需要的标签页**，避免卡死
6. **每步汇报进展**，不让用户等待

---

## 💡 提示

- 如果浏览器未连接，**不要重试**，直接汇报让用户授权
- 操作失败时，**重新 snapshot** 获取最新页面状态
- 采集任务**每 5 个职位汇报一次**进度
- 完成后**关闭所有打开的标签页**

---

## 🚀 JS 批量提取（高效方法，强烈推荐）

**适用场景**：批量采集职位信息，不用逐个点击

### 示例 1：提取所有职位链接

```javascript
browser(action="act", kind="evaluate", profile="user",
  fn="() => {
    const jobs = [];
    const allLinks = document.querySelectorAll('a[href*=\"/job/\"]');
    
    allLinks.forEach((link, index) => {
      const text = link.innerText.trim();
      // 只提取包含地点【】和薪资 k 的职位
      if (text.includes('】') && text.includes('k') && text.includes('【')) {
        jobs.push({
          index: index,
          title: text.substring(0, 50),
          text: text.substring(0, 150),
          url: link.href
        });
      }
    });
    
    return { total: allLinks.length, found: jobs.length, jobs: jobs };
  }",
  targetId="目标标签页 ID")
```

### 示例 2：提取并过滤上海职位

```javascript
browser(action="act", kind="evaluate", profile="user",
  fn="() => {
    const shanghaiJobs = [];
    const allLinks = document.querySelectorAll('a[href*=\"/job/\"]');
    
    allLinks.forEach(link => {
      const text = link.innerText.trim();
      // 只提取上海职位
      if (text.includes('上海') && (text.includes('k') || text.includes('万'))) {
        shanghaiJobs.push({
          title: text.split('【')[0].trim(),
          url: link.href
        });
      }
    });
    
    return shanghaiJobs;
  }",
  targetId="目标标签页 ID")
```

### 示例 3：提取详情页信息

```javascript
browser(action="act", kind="evaluate", profile="user",
  fn="() => {
    // 在详情页执行
    const title = document.querySelector('h1')?.innerText || '';
    const salary = document.querySelector('[class*=salary]')?.innerText || '';
    const company = document.querySelector('[class*=company]')?.innerText || '';
    
    return { title, salary, company };
  }",
  targetId="详情页标签页 ID")
```

### 实战演示

**任务**：采集猎聘 VR 相关职位  
**方法**：JS 批量提取  
**结果**：成功提取 16 个职位  
**表格**：https://www.feishu.cn/sheets/OLo3sS5WVhYtD7tDvZocxAWRnUg

**核心代码**：
```javascript
browser(action="act", kind="evaluate", profile="user",
  fn="() => {
    const jobs = [];
    const allLinks = document.querySelectorAll('a[href*=\"/job/\"], a[href*=\"/zhaopin/\"]');
    
    allLinks.forEach(link => {
      const text = link.innerText.trim();
      if (text.includes('】') && (text.includes('k') || text.includes('万')) && text.includes('【')) {
        jobs.push({
          title: text.substring(0, 50),
          url: link.href
        });
      }
    });
    
    return jobs;
  }",
  targetId="13")
```

**优势**：
- ✅ 快速：1 秒内提取所有职位
- ✅ 准确：直接返回结构化数据
- ✅ 高效：不用逐个点击、不用等待页面加载
- ✅ 灵活：可自定义过滤条件（城市、薪资等）
