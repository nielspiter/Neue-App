cd /tmp/ez/entwuerfe21/MedizinWissen; python3 gen.py && node shot.js a a-se b b-se && python3 -c "
from PIL import Image
c=Image.new('RGB',(3300,1840),'#888');x=0
for n in ['a','a-se','b','b-se']:
  i=Image.open(n+'.png').convert('RGB');c.paste(i,(x,0));x+=i.width+20
c.save('/tmp/ez/mw21.png')"
