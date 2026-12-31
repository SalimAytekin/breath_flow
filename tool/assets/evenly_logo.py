"""Evenly işareti: uygulama ikonundaki italik "e".

Uygulama içi işareti ve açılış ekranı görselini ikonun ön planından üretir; ikonun kendisine
dokunmaz. Ardından açılış ekranı dosyaları için: dart run flutter_native_splash:create
Çalıştırma (proje kökünden): python tool/assets/evenly_logo.py
"""
from PIL import Image

glyph = Image.open('assets/icons/evenly_icon_fg.png').convert('RGBA')
glyph = glyph.crop(glyph.getbbox())


def mark(size, width):
    """Kare, saydam zemin; harf ortada ve [width] piksel genişlikte."""
    g = glyph.resize((width, round(glyph.height * width / glyph.width)), Image.LANCZOS)
    im = Image.new('RGBA', (size, size))
    im.paste(g, ((size - g.width) // 2, (size - g.height) // 2))
    return im


if __name__ == '__main__':
    mark(512, 480).save('assets/evenly/brand/mark.png', optimize=True)
    mark(1152, 470).save('assets/icons/evenly_splash.png', optimize=True)
