cd /tmp/ez/entwuerfe21/Stilfaden && python3 bau.py && node shot.js a a-se b b-se && python3 -c "
from PIL import Image
s=Image.new('RGB',(3300,1824),'#888');x=0
for n in('a','b','a-se','b-se'):
  i=Image.open(n+'.png').convert('RGB');s.paste(i,(x,0));x+=i.width+20
s.save('/tmp/stil21.png')"
