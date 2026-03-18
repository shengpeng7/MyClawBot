# Computer Control - 电脑控制技能

通过 pyautogui 控制鼠标和键盘，实现桌面自动化操作。

## 前置条件

已安装 pyautogui：
```bash
pip install pyautogui
```

## 工具列表

### mouse_click
点击指定坐标。

**参数：**
- `x` (number): X 坐标
- `y` (number): Y 坐标
- `button` (string, optional): 鼠标按钮，可选 "left"（默认）、"right"、"middle"
- `clicks` (number, optional): 点击次数，1=单击，2=双击（默认 1）
- `interval` (number, optional): 多次点击的间隔秒数（默认 0.1）

**示例：**
```json
{"tool": "computer-control", "action": "mouse_click", "x": 729, "y": 453}
{"tool": "computer-control", "action": "mouse_click", "x": 500, "y": 300, "button": "right"}
{"tool": "computer-control", "action": "mouse_click", "x": 400, "y": 200, "clicks": 2}
```

---

### mouse_move
移动鼠标到指定位置（不点击）。

**参数：**
- `x` (number): 目标 X 坐标
- `y` (number): 目标 Y 坐标
- `duration` (number, optional): 移动耗时秒数，0=瞬间移动（默认 0）

**示例：**
```json
{"tool": "computer-control", "action": "mouse_move", "x": 729, "y": 453}
{"tool": "computer-control", "action": "mouse_move", "x": 500, "y": 300, "duration": 1}
```

---

### mouse_drag
拖动鼠标。

**参数：**
- `startX` (number): 起始 X 坐标
- `startY` (number): 起始 Y 坐标
- `endX` (number): 结束 X 坐标
- `endY` (number): 结束 Y 坐标
- `duration` (number, optional): 拖动耗时秒数（默认 1）

**示例：**
```json
{"tool": "computer-control", "action": "mouse_drag", "startX": 100, "startY": 100, "endX": 500, "endY": 500}
```

---

### keyboard_type
输入文字。

**参数：**
- `text` (string): 要输入的文字
- `interval` (number, optional): 每个字符的间隔秒数（默认 0，即瞬间输入）

**示例：**
```json
{"tool": "computer-control", "action": "keyboard_type", "text": "你好，我是鹏哥"}
{"tool": "computer-control", "action": "keyboard_type", "text": "Hello", "interval": 0.1}
```

---

### keyboard_press
按某个键。

**参数：**
- `key` (string): 键名，支持：
  - 字母：a, b, c, ...
  - 数字：0, 1, 2, ...
  - 功能键：enter, esc, tab, backspace, delete, space
  - 方向键：up, down, left, right
  - 修饰键：ctrl, alt, shift, win
  - 特殊键：f1-f12, home, end, pageup, pagedown

**示例：**
```json
{"tool": "computer-control", "action": "keyboard_press", "key": "enter"}
{"tool": "computer-control", "action": "keyboard_press", "key": "esc"}
{"tool": "computer-control", "action": "keyboard_press", "key": "f5"}
```

---

### keyboard_hotkey
快捷键组合。

**参数：**
- `keys` (string[]): 按键列表，按顺序按下

**示例：**
```json
{"tool": "computer-control", "action": "keyboard_hotkey", "keys": ["ctrl", "c"]}
{"tool": "computer-control", "action": "keyboard_hotkey", "keys": ["ctrl", "v"]}
{"tool": "computer-control", "action": "keyboard_hotkey", "keys": ["alt", "tab"]}
{"tool": "computer-control", "action": "keyboard_hotkey", "keys": ["win", "d"]}
```

---

### screenshot
屏幕截图。

**参数：**
- `outputPath` (string, optional): 保存路径（默认保存到 `~/.openclaw/workspace/screenshot.png`）

**示例：**
```json
{"tool": "computer-control", "action": "screenshot"}
{"tool": "computer-control", "action": "screenshot", "outputPath": "C:\\temp\\screen.png"}
```

---

### screen_size
获取屏幕分辨率。

**参数：** 无

**示例：**
```json
{"tool": "computer-control", "action": "screen_size"}
```

---

### mouse_position
获取当前鼠标位置。

**参数：** 无

**示例：**
```json
{"tool": "computer-control", "action": "mouse_position"}
```

---

### wait
等待指定秒数。

**参数：**
- `seconds` (number): 等待秒数

**示例：**
```json
{"tool": "computer-control", "action": "wait", "seconds": 2}
```

---

## 安全机制

### ⚠️ 紧急停止
如果操作失控，移动鼠标到屏幕左上角（坐标 0,0）会触发 pyautogui 的安全机制，自动停止所有操作。

### ⚠️ 操作前确认
对于高风险操作（如批量点击、删除等），技能会要求用户确认后再执行。

### ⚠️ 速度限制
- 鼠标移动最快 0.1 秒
- 键盘输入最快 0.01 秒/字符
- 防止过快操作导致系统异常

---

## 使用场景

### 1. 打开应用
```
1. 点击开始菜单
2. 输入应用名
3. 按 Enter
```

### 2. 自动化重复操作
```
1. 定位到某个按钮
2. 点击
3. 等待
4. 输入数据
5. 提交
```

### 3. 结合浏览器操控
```
1. 用 browser 工具操作网页
2. 用 computer-control 操作桌面应用
3. 实现跨应用工作流
```

---

## 注意事项

1. **前台窗口**：目标窗口需要是激活状态（前台）
2. **坐标系统**：以屏幕左上角为 (0,0)，右下角为 (1920,1080) 或你的分辨率
3. **DPI 缩放**：Windows DPI 缩放可能影响坐标准确性
4. **多显示器**：坐标跨越多屏时需要注意相对位置

---

## 故障排查

### 问题：点击位置不对
**解决**：先用 `screenshot` 截图，确认目标位置的实际坐标

### 问题：输入没反应
**解决**：确认目标窗口是激活状态，先用 `mouse_click` 点击激活

### 问题：pyautogui 导入失败
**解决**：重新安装 `pip install pyautogui Pillow`

---

_技能版本：1.0.0_
_最后更新：2026-03-17_
