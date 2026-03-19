# 猎聘职位采集技能

**技能名称**：liepin-job-collector
**版本**：1.0.0
**创建日期**：2026-03-18

## 技能描述

自动化采集猎聘网职位详情并录入飞书表格的技能。支持批量采集、动态字段扩展、进度汇报和标签页管理。

**触发场景**：
- 用户需要批量采集猎聘网职位信息
- 需要将职位详情整理成结构化表格
- 需要持续监控某个职位类别的招聘动态

## 核心能力

1. **浏览器自动化**：使用 `profile=user` 模式操控用户真实浏览器（带登录状态）
2. **智能采集**：自动点击职位列表、获取详情页信息、解析结构化数据
3. **飞书表格录入**：动态创建表格、逐行录入、字段自动扩展
4. **进度管理**：定期汇报、标签页清理、断点续采

## 使用流程

### 1. 任务启动前检查

```javascript
// 检查浏览器连接状态
browser(action="status", profile="user")
```

**必须确认**：
- `running: true`
- `cdpReady: true`
- `transport: "chrome-mcp"`

如果连接失败，指导用户：
1. 打开 `chrome://inspect/#remote-debugging`
2. 勾选 "Allow remote debugging for this browser instance"
3. 点授权弹窗的 "Allow"
4. 重新检查状态

### 2. 打开猎聘列表页

```javascript
browser(action="open", profile="user", url="https://www.liepin.com")
```

等待页面加载后获取标签页列表：
```javascript
browser(action="tabs", profile="user")
```

### 3. 采集职位详情

**循环执行以下步骤**：

#### 3.1 点击职位链接
```javascript
browser(action="act", kind="click", ref="职位链接 ref", targetId="列表页 targetId", profile="user")
```

#### 3.2 等待页面加载
```javascript
browser(action="act", kind="wait", timeMs="2000", profile="user", targetId="新标签页")
```

#### 3.3 获取详情页快照
```javascript
browser(action="snapshot", refs="aria", targetId="详情页 targetId", profile="user")
```

#### 3.4 解析职位信息

从快照中提取以下字段（动态扩展）：

| 字段 | 说明 |
|------|------|
| 职位名称 | 如 "AI 产品负责人" |
| 薪资 | 如 "50-80k·20 薪" |
| 地点 | 如 "上海" |
| 经验要求 | 如 "10 年以上" |
| 学历要求 | 如 "统招本科" |
| 招聘人数 | 如 "1 人" |
| 更新时间 | 如 "3 月 17 日更新" |
| 公司 | 如 "某上海互联网公司" |
| 行业 | 如 "互联网" |
| 融资阶段 | 如 "融资未公开" |
| 公司规模 | 如 "100-499 人" |
| 猎头 | 如 "杨女士 (6 小时前在线)" |
| 猎头公司 | 如 "北京科锐国际人力资源股份有限公司上海分公司" |
| 岗位职责 | 职责描述文本 |
| 职位要求 | 任职要求文本 |
| 语言要求 | 如 "不限" |
| 福利 | 如 "年终奖金、股票期权" |

#### 3.5 录入飞书表格

```javascript
feishu_sheet(
  action="write",
  spreadsheet_token="表格 token",
  range="工作表 ID!A 行：Q 行",
  values=[[字段 1, 字段 2, ...]]
)
```

**注意**：
- 首次创建表格时使用 `action="create"` 带 headers 和 data
- 后续追加使用 `action="write"` 指定 range
- 如果 values 参数报错，确保是纯数组，不要有前导/后置换行

#### 3.6 关闭详情页标签页

```javascript
browser(action="act", kind="close", targetId="详情页 targetId", profile="user")
```

### 4. 进度汇报

**汇报频率**：
- 每采集完 5 个职位汇报一次
- 或每隔 20-30 秒汇报一次（即使没完成）

**汇报内容**：
```
鹏哥，采集进展汇报 👻

**当前进度**：已采集 X 个职位录入表格

**最新职位**：
- 职位名称 - 地点 - 薪资

**表格链接**：https://www.feishu.cn/sheets/TOKEN

继续采集中...
```

### 5. 判断是否到底

**检查方法**：
1. 滚动到列表页底部
2. 观察是否有"加载中..."提示
3. 如果上拉也无法加载新内容，说明到底了

**到底后汇报**：
```
鹏哥，采集完成 👻

**总共采集**：X 个职位
**表格链接**：https://www.feishu.cn/sheets/TOKEN

所有职位详情已录入完毕！
```

## 关键注意事项

### ⚠️ 浏览器连接
- **必须**使用 `profile="user"` 模式
- 任务描述第一句明确："必须使用 profile=user，禁止其他模式"
- 派活前先检查 `browser status` 确认连接
- 未连接时先汇报等授权，不要自行重试

### ⚠️ 标签页管理
- 每采集完一个职位立即关闭详情页
- 避免打开太多标签页导致卡死
- 定期用 `browser tabs` 检查标签页数量

### ⚠️ 飞书表格
- 首次创建时带 headers 和第一行 data
- 后续追加使用 `write` 指定 range
- values 参数必须是纯数组，不要有前导/后置换行或多余空格

### ⚠️ 汇报机制
- 每 5 个职位或每 20-30 秒必须汇报一次
- 汇报比采集更重要，不能让鹏哥等待焦虑
- 遇到错误立即汇报，不要自行处理

## 错误处理

### 浏览器超时
```
错误：timed out. Restart the OpenClaw gateway...
```
**处理**：
1. 不要重试 browser 工具
2. 汇报给用户，指导恢复授权
3. 等待用户确认后再继续

### 表格写入失败
```
错误：Validation failed for tool "feishu_sheet": values: must be array
```
**处理**：
1. 检查 values 参数是否为纯数组
2. 确保没有前导/后置换行或字符串包裹
3. 重新构造数组后重试

### 页面元素找不到
**处理**：
1. 刷新页面后重试
2. 检查 ref 是否变化
3. 汇报给用户，请求人工确认

## 示例任务描述

```
鹏哥需要你采集猎聘网职位详情并录入飞书表格。

**任务要求**：
1. 从列表页逐个点击职位获取详情
2. 每采集一个职位就录入飞书表格：[表格链接]
3. 每采集完 5 个职位汇报一次进度
4. 采集完一个职位后关闭详情页标签页，避免太多卡死
5. 如果上拉也无法加载更多职位，说明到底了，停止采集并汇报总数

**浏览器要求**：
- 必须使用 profile="user" 模式操控 Chrome 浏览器
- 每次操作前确认浏览器连接正常

**当前已采集**：X 个职位（从第 X+1 个开始）

开始执行，加油！
```

## 相关文件

- 技能位置：`~/.openclaw/skills/liepin-job-collector/`
- 示例表格：飞书多维表格
- 依赖工具：`browser`, `feishu_sheet`

---

**版本历史**：
- 1.0.0 (2026-03-18): 初始版本，基于猎聘产品 VP 职位采集任务创建
