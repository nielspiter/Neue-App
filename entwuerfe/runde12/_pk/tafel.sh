python3 bau.py && node shot.js && python3 -c "
from PIL import Image
for a in('Pulsbuch','Kartenwert'):
    W=Image.new('RGB',(1690,920),'#999');x=5
    for n in('z1','z1-se','z2','z2-se'):
        i=Image.open(f'../{a}/{n}.png').convert('RGB');i=i.resize((i.width//2,i.height//2));W.paste(i,(x,4));x+=i.width+25
    W.save(f'{a}.png')"
