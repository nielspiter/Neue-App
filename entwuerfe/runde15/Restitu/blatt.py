import sys
from PIL import Image
a=sys.argv[1];fs=['z1','z1-se','z2','z2-se'];c=Image.new('RGB',(1720,920),'#999');x=8
for f in fs:
    i=Image.open(f'/tmp/ez/entwuerfe15/{a}/{f}.png');i=i.resize((i.width//2,i.height//2),Image.LANCZOS);c.paste(i,(x,4));x+=i.width+12
c.save(f'/tmp/ez/entwuerfe15/{a}/blatt.png')
