cd /tmp/ez/entwuerfe15 && python3 Pfotencheck/gen.py && node Pfotencheck/shot.js && python3 -c "
from PIL import Image
for a in ['Pfotencheck','Zutatenklar']:
  o=Image.new('RGB',(1640,920),'#888');x=0
  for z in ['z1','z1-se','z2','z2-se']:
    m=Image.open(f'{a}/{z}.png').convert('RGB');m=m.resize((m.width//2,m.height//2));o.paste(m,(x,0));x+=m.width+12
  o.save(f'{a}/alle.png')"
