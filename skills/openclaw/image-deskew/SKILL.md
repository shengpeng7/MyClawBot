# Image Deskew Skill

图像校正技能 - 自动检测并校正倾斜的文档/作业图片

## 功能

- 自动检测文档边界
- 透视变换拉正图像
- 支持批量处理
- 自动判断横竖方向

## 安装

```bash
# 安装依赖
pip install opencv-python numpy
```

## 使用

### 命令行

```bash
# 处理单张图片
python scripts/deskew.py <图片路径>

# 示例
python scripts/deskew.py homework.jpg
```

### 通过 OpenClaw 调用

直接发送图片给我，我会自动校正并返回结果。

## 工作原理

1. **文档边界检测** - 使用边缘检测和轮廓分析找到文档的四边形边界
2. **透视变换** - 将四边形区域映射为矩形，消除透视变形
3. **方向判断** - 自动判断图像是否需要旋转（横竖方向）

## 适用场景

- 拍摄的作业、试卷
- 书籍、杂志页面
- 文档扫描件（有透视变形）

## 文件结构

```
image-deskew/
├── SKILL.md          # 技能文档
└── scripts/
    └── deskew.py     # 主程序
```

## 参数说明

- 输入：图片文件路径（jpg, jpeg, png, bmp, tiff）
- 输出：校正后的图片（原文件名 + `_deskewed` 后缀）
- 质量：JPEG 质量 95%

## 版本历史

- v1.0.0 - 初始版本，支持透视变换校正
