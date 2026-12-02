"""post.py IN OUT — unify palette (soft snap to master palette) + paper grain + 16:9 crop."""
import sys, numpy as np
from PIL import Image, ImageFilter
PAL = np.array([[0xF6,0xEC,0xD6],[0xE9,0xD5,0xAE],[0xD9,0xA9,0x3A],[0xB5,0x52,0x3B],[0x8A,0x3B,0x2C],[0x3E,0x8C,0x88],[0x2C,0x5E,0x5C],
  [0x9C,0x86,0xC4],[0x6E,0x5A,0x96],[0x3B,0x26,0x18],[0x7A,0x52,0x34],[0xC9,0x8E,0x62],[0xF2,0xC9,0xA8],[0xFF,0xFF,0xF4],[0x8F,0x8A,0x80]],float)
im = Image.open(sys.argv[1]).convert('RGB')
w,h = im.size; th = round(w*9/16)
if h > th: im = im.crop((0,(h-th)//2,w,(h-th)//2+th))
im = im.resize((1280,720), Image.LANCZOS)
a = np.asarray(im).astype(float)
d = ((a[:,:,None,:]-PAL[None,None])**2).sum(-1); near = PAL[d.argmin(-1)]
a = a*0.72 + near*0.28                     # soft snap: shared hues across scenes
a = (a-128)*0.96+128+3                     # tiny contrast drop, warm lift
rng = np.random.default_rng(7)
g = Image.fromarray((rng.normal(0,1,(360,640))*40+128).clip(0,255).astype('uint8')).resize((1280,720),Image.BICUBIC).filter(ImageFilter.GaussianBlur(0.6))
fib = np.asarray(Image.fromarray((rng.normal(0,1,(90,160))*60+128).clip(0,255).astype('uint8')).resize((1280,720),Image.BICUBIC)).astype(float)
grain = (np.asarray(g).astype(float)-128)*0.10 + (fib-128)*0.06
a = a + grain[:,:,None]
Image.fromarray(a.clip(0,255).astype('uint8')).save(sys.argv[2], quality=90)
