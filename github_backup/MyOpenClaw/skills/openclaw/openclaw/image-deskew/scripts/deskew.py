#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
图像校正工具 - 自动检测并校正倾斜的文档/作业图片
使用方法：python deskew.py <图片路径>
"""

import cv2
import numpy as np
import os
import sys
from pathlib import Path


def order_points(pts):
    """排序：左上、右上、右下、左下"""
    pts = pts.reshape(4, 2)
    # 按 y 坐标排序，分成上下两组
    y_sorted = pts[pts[:, 1].argsort()]
    top = y_sorted[:2]
    bottom = y_sorted[2:]
    # 上面一组按 x 排序：左上是 x 小的，右上是 x 大的
    tl = top[top[:, 0].argmin()]
    tr = top[top[:, 0].argmax()]
    # 下面一组按 x 排序：左下是 x 小的，右下是 x 大的
    bl = bottom[bottom[:, 0].argmin()]
    br = bottom[bottom[:, 0].argmax()]
    return np.array([tl, tr, br, bl], dtype="float32")


def find_document_contour(image):
    """综合多种方法找文档四个角"""
    h, w = image.shape[:2]
    image_area = h * w
    
    if len(image.shape) == 3:
        gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
    else:
        gray = image
    
    # 方法 1：Otsu 阈值 + 形态学
    blurred = cv2.GaussianBlur(gray, (5, 5), 0)
    _, thresh = cv2.threshold(blurred, 0, 255, cv2.THRESH_BINARY_INV + cv2.THRESH_OTSU)
    kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (5, 5))
    thresh = cv2.morphologyEx(thresh, cv2.MORPH_CLOSE, kernel, iterations=3)
    
    contours, _ = cv2.findContours(thresh, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    
    best_cnt = None
    best_area = 0
    
    if len(contours) > 0:
        contours = sorted(contours, key=cv2.contourArea, reverse=True)
        for cnt in contours[:5]:
            area = cv2.contourArea(cnt)
            area_ratio = area / image_area
            if 0.1 < area_ratio < 0.95:
                peri = cv2.arcLength(cnt, True)
                # 尝试不同的近似精度
                for eps in [0.01, 0.02, 0.03, 0.04, 0.05, 0.06, 0.07, 0.08]:
                    approx = cv2.approxPolyDP(cnt, eps * peri, True)
                    if len(approx) == 4:
                        rect = cv2.minAreaRect(cnt)
                        box_w, box_h = rect[1]
                        if box_w > 0 and box_h > 0:
                            aspect = max(box_w, box_h) / min(box_w, box_h)
                            if 0.3 < aspect < 4:
                                # 选择面积最大的四边形
                                if area > best_area:
                                    best_area = area
                                    best_cnt = approx
                                    break
                if best_cnt is not None:
                    break
    
    if best_cnt is not None:
        return best_cnt.reshape(4, 2)
    
    return None


def perspective_transform(image, pts):
    """透视变换"""
    rect = order_points(pts)
    (tl, tr, br, bl) = rect
    
    widthA = np.sqrt(((br[0] - bl[0]) ** 2) + ((br[1] - bl[1]) ** 2))
    widthB = np.sqrt(((tr[0] - tl[0]) ** 2) + ((tr[1] - tl[1]) ** 2))
    maxWidth = max(int(widthA), int(widthB))
    
    heightA = np.sqrt(((tr[0] - br[0]) ** 2) + ((tr[1] - br[1]) ** 2))
    heightB = np.sqrt(((tl[0] - bl[0]) ** 2) + ((tl[1] - bl[1]) ** 2))
    maxHeight = max(int(heightA), int(heightB))
    
    dst = np.array([[0, 0], [maxWidth-1, 0], [maxWidth-1, maxHeight-1], [0, maxHeight-1]], dtype="float32")
    M = cv2.getPerspectiveTransform(rect, dst)
    return cv2.warpPerspective(image, M, (maxWidth, maxHeight))


def detect_skew_angle_hough(image):
    """Hough 变换检测倾斜角度"""
    if len(image.shape) == 3:
        gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
    else:
        gray = image
    h, w = gray.shape
    scale = 0.5
    small = cv2.resize(gray, None, fx=scale, fy=scale)
    blurred = cv2.GaussianBlur(small, (5, 5), 0)
    edges = cv2.Canny(blurred, 50, 150)
    kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (5, 3))
    edges = cv2.dilate(edges, kernel, iterations=2)
    lines = cv2.HoughLinesP(edges, rho=1, theta=np.pi/180, threshold=50, minLineLength=50, maxLineGap=10)
    if lines is None or len(lines) == 0:
        return 0
    angles = []
    for line in lines:
        x1, y1, x2, y2 = line[0]
        if abs(x2 - x1) > 20:
            angle = np.arctan2(y2 - y1, x2 - x1) * 180.0 / np.pi
            if -20 < angle < 20:
                angles.append(angle)
    if len(angles) == 0:
        return 0
    hist, bins = np.histogram(angles, bins=20, range=(-20, 20))
    peak_idx = np.argmax(hist)
    angle_low = bins[peak_idx]
    angle_high = bins[peak_idx + 1]
    peak_angles = [a for a in angles if angle_low <= a < angle_high]
    if peak_angles:
        return np.mean(peak_angles)
    return 0


def rotate_image(image, angle):
    """旋转图像"""
    if angle == 0:
        return image
    (h, w) = image.shape[:2]
    center = (w // 2, h // 2)
    M = cv2.getRotationMatrix2D(center, -angle, 1.0)
    cos = np.abs(M[0, 0])
    sin = np.abs(M[0, 1])
    new_w = int((h * sin) + (w * cos))
    new_h = int((h * cos) + (w * sin))
    M[0, 2] += (new_w / 2) - center[0]
    M[1, 2] += (new_h / 2) - center[1]
    return cv2.warpAffine(image, M, (new_w, new_h),
                         borderMode=cv2.BORDER_CONSTANT, borderValue=(255, 255, 255))


def deskew_image(input_path, output_path=None):
    """校正单张图片"""
    image = cv2.imread(str(input_path))
    if image is None:
        raise ValueError(f"无法读取图片：{input_path}")
    
    h, w = image.shape[:2]
    pts = find_document_contour(image)
    
    # 检查检测到的边界是否合理（面积在 20%-90% 之间）
    use_perspective = False
    if pts is not None:
        area = cv2.contourArea(pts)
        area_ratio = area / (h * w)
        if 0.2 < area_ratio < 0.9:
            use_perspective = True
    
    # 记录原始方向
    orig_h, orig_w = h, w
    
    if use_perspective:
        # 使用透视变换
        result = perspective_transform(image, pts)
        # 透视变换后检查方向（保持竖屏）
        rh, rw = result.shape[:2]
        if rw > rh:
            # 顺时针旋转 90°（传入 -90）
            result = rotate_image(result, -90)
    else:
        # 使用 Hough 旋转校正
        angle = detect_skew_angle_hough(image)
        # 只有角度 >5° 才旋转，避免误检（保守策略）
        if abs(angle) < 5:
            result = image
        else:
            result = rotate_image(image, angle)
    
    if output_path is None:
        input_path = Path(input_path)
        output_path = input_path.parent / f"{input_path.stem}_deskewed{input_path.suffix}"
    
    output_path = Path(output_path)
    cv2.imwrite(str(output_path), result, [cv2.IMWRITE_JPEG_QUALITY, 95])
    return str(output_path.absolute())


def main():
    if len(sys.argv) < 2:
        print("用法：python deskew.py <图片路径>")
        sys.exit(1)
    
    input_path = sys.argv[1]
    try:
        output = deskew_image(input_path)
        print(f"已保存：{output}")
    except Exception as e:
        print(f"处理失败：{e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
