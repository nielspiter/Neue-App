from PIL import Image
for a in('Kartenwert','GainPlate'):
  m=[Image.open(f'{a}/{n}.png').convert('RGB') for n in('a','a-se','a-wenig')];o=Image.new('RGB',(sum(i.width+20 for i in m),1824),'#888');x=0
  for i in m:o.paste(i,(x,0));x+=i.width+20
  o.save(f'/tmp/ls18-{a}.png')
