import sys, numpy as np
from PIL import Image
bk = Image.open('scene.png').convert('RGBA')
def comp(n):
    i = np.asarray(Image.open(f'f/{n}.png').convert('RGBA')).astype(float); c = 255 * (i[..., :3] / 255) ** .84; c = np.clip(c * 1.04, 0, 255)
    b = bk.copy(); b.alpha_composite(Image.fromarray(np.dstack([c, i[..., 3]]).astype('uint8'))); return b.convert('RGB')
if __name__ == '__main__':
    W = Image.new('RGB', (744 * len(sys.argv[2:]), 790))
    for k, n in enumerate(sys.argv[2:]): W.paste(comp(n).resize((740, 790)), (744 * k, 0))
    W.save(sys.argv[1])
