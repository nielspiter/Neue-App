cd "$(dirname "$0")"; python3 bau.py && node shot.js && python3 -c "
from PIL import Image
i=[Image.open(f'{n}.png').convert('RGB') for n in('z1','z1-se','z2','z2-se')]
W=Image.new('RGB',(sum(x.width+20 for x in i),1824));X=0
for x in i: W.paste(x,(X,0));X+=x.width+20
W.resize((W.width//2,912)).save('tafel.png')"
echo '<!doctype html><meta charset=utf-8><title>Entwurf</title><img src=z1.png width=420> <img src=z1-se.png width=375> <img src=z2.png width=420> <img src=z2-se.png width=375>' > index.html
