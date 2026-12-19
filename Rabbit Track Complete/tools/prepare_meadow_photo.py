"""Separate the moving rabbits from a 736 x 1288 meadow photograph.

Usage: python tools/prepare_meadow_photo.py path/to/photo.jpg
Requires OpenCV and NumPy.
"""
from pathlib import Path
import sys

import cv2
import numpy as np

OUT = Path(__file__).resolve().parents[1] / 'assets' / 'images'
RABBITS = {
    'front': [(389,938),(391,918),(398,902),(408,894),(409,883),(406,855),
              (409,847),(414,850),(421,878),(425,884),(433,862),(444,854),
              (447,856),(439,879),(439,884),(447,898),(455,912),(462,932),
              (459,948),(451,959),(442,966),(422,970),(405,963),(395,951)],
    'black': [(565,787),(569,776),(579,770),(585,757),(591,754),(595,758),
              (593,770),(602,774),(615,782),(623,795),(627,810),(623,822),
              (611,826),(591,825),(577,819),(569,812),(566,801)],
    'grey': [(101,700),(109,687),(124,680),(144,675),(164,678),(178,683),
             (175,669),(180,661),(187,669),(192,683),(193,669),(198,666),
             (203,681),(209,689),(216,698),(219,710),(213,722),(205,730),
             (189,734),(167,733),(150,739),(135,739),(126,731),(114,725),
             (106,717)],
}
TEXTURE = {'front': (245, 850, 335, 975), 'black': (640, 750, 720, 835),
           'grey': (8, 660, 85, 745)}
EARS = {
    'front': [
        [(402,844),(418,844),(426,881),(425,893),(409,895),(403,875)],
        [(424,884),(431,863),(445,849),(451,851),(442,880),(438,896),(425,896)],
    ],
    'black': [[(579,753),(596,751),(598,761),(593,775),(582,780),(576,775)]],
    'grey': [[(173,658),(201,659),(205,676),(207,688),(190,695),(177,685)]],
}


def split_ears(name, rgba, origin):
    """Keep the original pixels, separating ears for a small spring motion."""
    h, w = rgba.shape[:2]
    x, y = origin
    masks = []
    for points in EARS[name]:
        mask = np.zeros((h, w), np.uint8)
        local = np.array([(px-x, py-y) for px, py in points], np.int32)
        cv2.fillPoly(mask, [local], 255)
        masks.append(cv2.GaussianBlur(mask, (5, 5), 1.1).astype(np.float32) / 255)
    total = np.maximum(1, np.sum(masks, axis=0))
    masks = [mask / total for mask in masks]
    alpha = rgba[:, :, 3].astype(np.float32) / 255
    ear_alphas = [alpha * mask for mask in masks]
    remaining = np.ones_like(alpha)
    for ear in ear_alphas:
        remaining *= 1 - ear
    body_alpha = np.clip(1 - (1-alpha) / np.maximum(remaining, 1e-6), 0, 1)
    body = rgba.copy()
    body[:, :, 3] = np.round(body_alpha * 255).astype(np.uint8)
    cv2.imwrite(str(OUT / f'meadow_{name}_body.png'), body)
    for i, ear in enumerate(ear_alphas, 1):
        part = rgba.copy()
        part[:, :, 3] = np.round(ear * 255).astype(np.uint8)
        cv2.imwrite(str(OUT / f'meadow_{name}_ear_{i}.png'), part)


def main():
    cv2.setNumThreads(2)
    image = cv2.imread(sys.argv[1])
    if image is None or image.shape[:2] != (1288, 736):
        raise ValueError('Expected the supplied 736 x 1288 photo')
    background = image.copy()
    for name, points in RABBITS.items():
        polygon = np.zeros(image.shape[:2], np.uint8)
        cv2.fillPoly(polygon, [np.array(points, np.int32)], 255)
        x, y, w, h = cv2.boundingRect(polygon)
        x0, y0 = max(0, x-14), max(0, y-14)
        x1, y1 = min(736, x+w+14), min(1288, y+h+14)
        crop = image[y0:y1, x0:x1].copy()
        poly = polygon[y0:y1, x0:x1]
        mask = np.full(poly.shape, cv2.GC_BGD, np.uint8)
        mask[cv2.dilate(poly, np.ones((9, 9), np.uint8)) > 0] = cv2.GC_PR_BGD
        mask[poly > 0] = cv2.GC_PR_FGD
        mask[cv2.erode(poly, np.ones((5, 5), np.uint8)) > 0] = cv2.GC_FGD
        cv2.grabCut(crop, mask, None, np.zeros((1, 65), np.float64),
                    np.zeros((1, 65), np.float64), 6, cv2.GC_INIT_WITH_MASK)
        binary = np.where((mask == cv2.GC_FGD) | (mask == cv2.GC_PR_FGD), 255, 0).astype(np.uint8)
        count, labels, stats, _ = cv2.connectedComponentsWithStats(binary)
        binary = np.where(labels == 1 + np.argmax(stats[1:, cv2.CC_STAT_AREA]), 255, 0).astype(np.uint8)
        sprite_mask = binary.copy()
        b, g, r = cv2.split(crop.astype(np.int16))
        green = (g > r + 12) & (g > b + 15)
        pink = (r > g + 12) & (r > b + 8)
        edge = (sprite_mask > 0) & (cv2.erode(sprite_mask, np.ones((7, 7), np.uint8)) == 0)
        sprite_mask[edge & (green | pink)] = 0
        sprite_mask = cv2.morphologyEx(sprite_mask, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
        alpha = cv2.GaussianBlur(sprite_mask, (5, 5), .85)
        fringe = cv2.erode(sprite_mask, np.ones((7, 7), np.uint8)) == 0
        green_spill = np.clip((g - r - 5) / 22.0, 0, 1) * (g > b + 10)
        pink_spill = np.clip((r - g - 10) / 24.0, 0, 1) * (r > b + 8)
        alpha = (alpha * (1 - np.maximum(green_spill, pink_spill) * fringe * .8)).astype(np.uint8)
        bx, by, bw, bh = cv2.boundingRect(alpha)
        rgba = np.dstack((crop, alpha))[by:by+bh, bx:bx+bw]
        cv2.imwrite(str(OUT / f'meadow_{name}.png'), rgba)
        split_ears(name, rgba, (x0+bx, y0+by))
        full = np.zeros(image.shape[:2], np.uint8)
        full[y0:y1, x0:x1] = binary
        erase = cv2.dilate(full, np.ones((9, 9), np.uint8))
        repaired = cv2.inpaint(background, erase, 7, cv2.INPAINT_TELEA)
        # Restore fine texture in the repaired area from nearby vegetation.
        tx, ty, ex, ey = TEXTURE[name]
        texture = image[ty:ey, tx:ex].astype(np.float32)
        texture -= cv2.GaussianBlur(texture, (0, 0), 2.1)
        texture = cv2.resize(texture, (x1-x0, y1-y0), interpolation=cv2.INTER_LINEAR)
        blend = cv2.GaussianBlur(erase, (9, 9), 2).astype(np.float32) / 255
        repaired = repaired.astype(np.float32)
        repaired[y0:y1, x0:x1] += texture * blend[y0:y1, x0:x1, None] * .8
        background = np.clip(repaired, 0, 255).astype(np.uint8)
        print(name, (x0+bx, y0+by, bw, bh))
    cv2.imwrite(str(OUT / 'meadow_scene.jpg'), background[125:1288],
                [cv2.IMWRITE_JPEG_QUALITY, 94])


if __name__ == '__main__':
    main()
