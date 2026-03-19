#!/usr/bin/env python3
"""
Computer Control - 电脑控制工具封装
通过 pyautogui 控制鼠标和键盘
"""

import pyautogui
import json
import sys
import time
from pathlib import Path

# 设置安全参数
pyautogui.FAILSAFE = True  # 鼠标移到左上角触发紧急停止
pyautogui.PAUSE = 0.1  # 每次操作后暂停 0.1 秒


def get_workspace_path():
    """获取工作区路径"""
    home = Path.home()
    return home / ".openclaw" / "workspace"


def mouse_click(x, y, button="left", clicks=1, interval=0.1):
    """点击指定坐标"""
    try:
        pyautogui.click(x=x, y=y, clicks=clicks, interval=interval, button=button)
        return {"success": True, "message": f"已点击 ({x}, {y})", "position": {"x": x, "y": y}}
    except Exception as e:
        return {"success": False, "error": str(e)}


def mouse_move(x, y, duration=0):
    """移动鼠标到指定位置"""
    try:
        pyautogui.moveTo(x=x, y=y, duration=duration)
        return {"success": True, "message": f"已移动到 ({x}, {y})", "position": {"x": x, "y": y}}
    except Exception as e:
        return {"success": False, "error": str(e)}


def mouse_drag(startX, startY, endX, endY, duration=1):
    """拖动鼠标"""
    try:
        pyautogui.moveTo(x=startX, y=startY)
        pyautogui.drag(endX - startX, endY - startY, duration=duration)
        return {
            "success": True,
            "message": f"已从 ({startX}, {startY}) 拖动到 ({endX}, {endY})",
            "start": {"x": startX, "y": startY},
            "end": {"x": endX, "y": endY}
        }
    except Exception as e:
        return {"success": False, "error": str(e)}


def keyboard_type(text, interval=0):
    """输入文字"""
    try:
        pyautogui.write(text, interval=interval)
        return {"success": True, "message": f"已输入：{text}", "length": len(text)}
    except Exception as e:
        return {"success": False, "error": str(e)}


def keyboard_press(key):
    """按某个键"""
    try:
        pyautogui.press(key)
        return {"success": True, "message": f"已按：{key}"}
    except Exception as e:
        return {"success": False, "error": str(e)}


def keyboard_hotkey(keys):
    """快捷键组合"""
    try:
        pyautogui.hotkey(*keys)
        return {"success": True, "message": f"已执行快捷键：{'+'.join(keys)}"}
    except Exception as e:
        return {"success": False, "error": str(e)}


def screenshot(outputPath=None):
    """屏幕截图"""
    try:
        if outputPath is None:
            outputPath = str(get_workspace_path() / "screenshot.png")
        
        screenshot = pyautogui.screenshot()
        screenshot.save(outputPath)
        return {
            "success": True,
            "message": "截图已保存",
            "path": outputPath,
            "size": screenshot.size
        }
    except Exception as e:
        return {"success": False, "error": str(e)}


def screen_size():
    """获取屏幕分辨率"""
    try:
        width, height = pyautogui.size()
        return {
            "success": True,
            "width": width,
            "height": height,
            "message": f"屏幕分辨率：{width}x{height}"
        }
    except Exception as e:
        return {"success": False, "error": str(e)}


def mouse_position():
    """获取当前鼠标位置"""
    try:
        x, y = pyautogui.position()
        return {
            "success": True,
            "x": x,
            "y": y,
            "message": f"当前鼠标位置：({x}, {y})"
        }
    except Exception as e:
        return {"success": False, "error": str(e)}


def wait(seconds):
    """等待指定秒数"""
    try:
        time.sleep(seconds)
        return {"success": True, "message": f"已等待 {seconds} 秒"}
    except Exception as e:
        return {"success": False, "error": str(e)}


def main():
    """主函数 - 从命令行参数执行操作"""
    if len(sys.argv) < 2:
        print(json.dumps({"error": "需要指定操作类型"}, ensure_ascii=False))
        sys.exit(1)
    
    action = sys.argv[1]
    
    # 解析 JSON 参数
    params = {}
    if len(sys.argv) > 2:
        try:
            params = json.loads(sys.argv[2])
        except json.JSONDecodeError:
            print(json.dumps({"error": "参数必须是有效的 JSON"}, ensure_ascii=False))
            sys.exit(1)
    
    # 执行对应操作
    actions = {
        "mouse_click": lambda: mouse_click(**params),
        "mouse_move": lambda: mouse_move(**params),
        "mouse_drag": lambda: mouse_drag(**params),
        "keyboard_type": lambda: keyboard_type(**params),
        "keyboard_press": lambda: keyboard_press(**params),
        "keyboard_hotkey": lambda: keyboard_hotkey(**params),
        "screenshot": lambda: screenshot(params.get("outputPath")),
        "screen_size": screen_size,
        "mouse_position": mouse_position,
        "wait": lambda: wait(params.get("seconds", 1)),
    }
    
    if action not in actions:
        print(json.dumps({"error": f"未知操作：{action}"}, ensure_ascii=False))
        sys.exit(1)
    
    result = actions[action]()
    print(json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    main()
