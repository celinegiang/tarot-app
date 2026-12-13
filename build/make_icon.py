# Generates build/icon.png (run once before packaging: pip install pillow)
import math
from PIL import Image, ImageDraw

S = 512
im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
violet = (236, 230, 216, 255)
d.rounded_rectangle((16, 16, S - 16, S - 16), radius=96, fill=(11, 11, 16, 255), outline=violet, width=8)
c = S // 2
for a in (0, 45, 90, 135):
    x = 150 * math.cos(math.radians(a))
    y = 150 * math.sin(math.radians(a))
    d.line((c - x, c - y, c + x, c + y), fill=violet, width=10)
d.ellipse((c - 34, c - 34, c + 34, c + 34), outline=violet, width=10)
im.save("build/icon.png")
# Generates build/icon.png (run once before packaging: pip install pillow)
import math
from PIL import Image, ImageDraw

S = 512
im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
violet = (184, 164, 255, 255)
d.rounded_rectangle((16, 16, S - 16, S - 16), radius=96, fill=(11, 11, 16, 255), outline=violet, width=8)
c = S // 2
for a in (0, 45, 90, 135):
    x = 150 * math.cos(math.radians(a))
    y = 150 * math.sin(math.radians(a))
    d.line((c - x, c - y, c + x, c + y), fill=violet, width=10)
d.ellipse((c - 34, c - 34, c + 34, c + 34), outline=violet, width=10)
im.save("build/icon.png")
