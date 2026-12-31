cd /tmp/ez/entwuerfe19/Formwerk; python3 bau.py && node shot.js a a-se b b-se && python3 -c "
from PIL import Image
X=0;o=Image.new('RGB',(3260,1824))
for n in ['a','a-se','b','b-se']: i=Image.open(n+'.png');o.paste(i,(X,0));X+=i.width+20
o.resize((1956,1094)).save('/tmp/fw_t.png')"
