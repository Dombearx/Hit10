import sys
from PIL import Image
from rembg import new_session, remove
s=new_session("birefnet-general-lite")
im=Image.open(sys.argv[1]).convert("RGB")
c=remove(im,session=s); bb=c.getchannel("A").point(lambda a:255 if a>16 else 0).getbbox(); c=c.crop(bb)
c.thumbnail((640,640)); c.save(sys.argv[2])
