cd /tmp/ez/entwuerfe21/Wiederwert && python3 bau.py && node shot.js stapel-a stapel-b inserat-a inserat-b stapel-a-se stapel-b-se inserat-a-se inserat-b-se && python3 -c "
from PIL import Image
for k in('','-se'):
  s=Image.new('RGB',(3420,1824),'#888');x=0
  for n in('stapel-a','stapel-b','inserat-a','inserat-b'):
    i=Image.open(n+k+'.png').convert('RGB');s.paste(i,(x,0));x+=i.width+20
  s.crop((0,0,x,i.height)).save('/tmp/ww21'+k+'.png')"
