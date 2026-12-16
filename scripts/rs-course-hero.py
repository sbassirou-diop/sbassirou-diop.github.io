"""Hero banner and thumbnail of the remote sensing course. Run with the course environment:
    python scripts/rs-course-hero.py   (needs courses/remote-sensing/data and results/classification_2025.tif)"""
import numpy as np, rasterio
from PIL import Image
from matplotlib.colors import ListedColormap

base = "courses/remote-sensing/"
PALETTE = {1: "#75b5dc", 2: "#2b5b40", 3: "#d06b66", 4: "#eacfb1"}

with rasterio.open(base + "data/images_landsat/L08_2025.tif") as s:
    r, g, b = s.read([3, 2, 1])
rgb = np.clip(np.nan_to_num(np.dstack([r, g, b]), nan=1) / 0.3, 0, 1) ** (1 / 1.2)
with rasterio.open(base + "results/classification_2025.tif") as s:
    cl = s.read(1)
lut = np.array([[255, 255, 255]] + [[int(PALETTE[c][i:i + 2], 16) for i in (1, 3, 5)] for c in (1, 2, 3, 4)] + [[255, 255, 255]])
cls = np.where(cl == 255, 0, cl)
cls_rgb = lut[cls].astype("uint8")

def up(a, k):
    return Image.fromarray(a).resize((a.shape[1] * k, a.shape[0] * k), Image.NEAREST)

# hero: true colour and classification, side by side
k = 4
left, right = up((rgb * 255).astype("uint8"), k), up(cls_rgb, k)
gap = 24
hero = Image.new("RGB", (left.width + right.width + gap, left.height), "white")
hero.paste(left, (0, 0)); hero.paste(right, (left.width + gap, 0))
hero.thumbnail((2000, 2000)); hero.save(base + "hero.webp", quality=88)
print("hero", hero.size)

# thumbnail for the Courses page: the classification map
thumb = up(cls_rgb, 2)
thumb = thumb.resize((885, int(885 * thumb.height / thumb.width)), Image.NEAREST)
thumb.save("assets/remote-sensing.webp", quality=90)
print("thumb", thumb.size)
