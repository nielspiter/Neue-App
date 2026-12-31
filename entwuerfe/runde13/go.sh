cd /tmp/ez/entwuerfe13; (cd MedizinWissen; python3 bau.py); (cd Preiswacht; python3 bau.py); node shot.js
python3 -c "
from PIL import Image
for a in ['MedizinWissen','Preiswacht']:
  i=[Image.open(f'{a}/{n}.png').convert('RGB') for n in('z1','z1-se','z2','z2-se')]
  W=Image.new('RGB',(sum(x.width+20 for x in i),1824))
  X=0
  for x in i: W.paste(x,(X,0));X+=x.width+20
  W.save(f'/tmp/mw_{a}.png')"
