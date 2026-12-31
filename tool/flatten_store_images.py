#!/usr/bin/env python3
"""Drops the alpha channel from the store images (Google Play wants 24-bit PNG for screenshots and the feature
graphic). Run after `SERENITY_STORE_ASSETS=1 flutter test test/store/store_assets_test.dart`. Needs Pillow."""
import glob
import os
import sys

from PIL import Image

root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "store")
paths = sorted(glob.glob(os.path.join(root, "screenshots", "*", "*.png")) + glob.glob(os.path.join(root, "feature-graphic*.png")))
if not paths:
    sys.exit("no store images; run the store assets test first")
for path in paths:
    image = Image.open(path)
    if image.mode != "RGB":
        background = Image.new("RGB", image.size, (255, 255, 255))
        background.paste(image, mask=image.convert("RGBA").split()[3])
        background.save(path, optimize=True)
    print(f"{os.path.relpath(path, root)}: {image.size[0]}x{image.size[1]}")
