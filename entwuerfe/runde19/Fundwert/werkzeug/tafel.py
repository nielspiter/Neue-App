from PIL import Image
o=Image.new('RGB',(1670,912),'#888');x=0
for n in['a','a-se','b','b-se']:
    i=Image.open(n+'.png').convert('RGB');i=i.resize((i.width//2,i.height//2),1);o.paste(i,(x,0));x+=i.width+26
o.save('/tmp/fund19.png')
