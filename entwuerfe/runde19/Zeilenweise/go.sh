cd "$(dirname "$0")"; python3 bau.py && node shot.js && python3 -c "
from PIL import Image
o=Image.new('RGB',(1640,912),'#888');x=0
for n in('a','b','a-se','b-se'):
    i=Image.open(n+'.png').convert('RGB');i=i.resize((i.width//2,i.height//2));o.paste(i,(x,0));x+=i.width+16
o.save('/tmp/zl_t.png')"
