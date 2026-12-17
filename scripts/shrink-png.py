"""Convert the PNG figures of a built site that are too large for Quarto Pub into high-quality WebP
(the server answers 413 Payload Too Large above about 1 MB) and update the pages that use them.
Usage: python shrink-png.py <site folder> [max size in KB, default 700]"""
import sys
from pathlib import Path
from PIL import Image

site = Path(sys.argv[1])
limit = int(sys.argv[2]) * 1024 if len(sys.argv) > 2 else 700 * 1024
pages = list(site.rglob('*.html')) + list(site.rglob('search.json'))
for p in sorted(site.rglob('*.png')):
    before = p.stat().st_size
    if before <= limit:
        continue
    im = Image.open(p)
    im = im.convert('RGBA' if 'A' in im.getbands() else 'RGB')
    for quality in (92, 88, 82, 75):
        out = p.with_suffix('.webp')
        im.save(out, quality=quality, method=6)
        if out.stat().st_size <= limit:
            break
    old, new = p.relative_to(site).as_posix(), out.relative_to(site).as_posix()
    for page in pages:
        text = page.read_text(encoding='utf-8')
        if old in text:
            page.write_text(text.replace(old, new), encoding='utf-8')
    p.unlink()
    print(f'{old}: {before // 1024} KB -> {out.stat().st_size // 1024} KB (WebP q{quality})')
