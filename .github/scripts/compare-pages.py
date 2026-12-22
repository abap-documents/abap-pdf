"""Compare the ink distribution across all ten full pages at 72 dpi."""
import sys
from pathlib import Path
import pypdfium2 as pdfium
from PIL import Image, ImageChops, ImageStat

pdf = pdfium.PdfDocument('node/output/report.pdf')
if len(pdf) != 10:
    raise SystemExit('Expected ten pages')
sheet = Image.new('L', (300, 4240), 255)
for index, page in enumerate(pdf):
    bitmap = page.render(scale=1)
    image = bitmap.to_pil().convert('L')
    if image.size != (596, 842):
        raise SystemExit(f'Unexpected page dimensions {image.size}')
    sheet.paste(image.resize((300, 424), Image.Resampling.LANCZOS), (0, 424*index))
reference = Path('test/report.png')
if sys.argv[1:] == ['--update']:
    sheet.save(reference)
    sys.exit(0)
expected = Image.open(reference)
diff = ImageChops.difference(sheet, expected)
# Check local crops so a missing row cannot hide behind ten pages of whitespace.
for y in range(0, sheet.height, 32):
    for x in range(0, sheet.width, 32):
        tile = diff.crop((x, y, x+32, y+32))
        if ImageStat.Stat(tile).mean[0] > 4:
            diff.save('node/output/difference.png')
            raise SystemExit(f'Page {y//424+1} differs at {x},{y%424}')
print('All ten pages match')
