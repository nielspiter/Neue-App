cd /tmp/ez/entwuerfe21/Menuewahl && python3 gen.py && node shot.js && python3 -c "
from PIL import Image
o=Image.new('RGB',(3260,1824),'#888');x=0
for n in ('a','a-se','b','b-se'):
    i=Image.open(n+'.png');o.paste(i,(x,0));x+=i.width+20
o.save('/tmp/ez/mw_o.png')"
