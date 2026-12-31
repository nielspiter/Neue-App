"""Verkleinert die Bilder aus food_art.js und legt sie als Assets ab: python3 food_art.py <Ordner mit PNG>."""
import glob,os,json,sys
from PIL import Image
dst=os.path.join(os.path.dirname(os.path.abspath(__file__)),'Resources/Assets.xcassets/Food');tot=0
for f in sorted(glob.glob(sys.argv[1] + '/*.png')):
    n=os.path.basename(f)[:-4]
    if n.startswith('celery'):continue  # nicht klar zu erkennen: neutrale Scheibe in der App
    im=Image.open(f).convert('RGBA');b=im.getchannel('A').getbbox();im=im.crop(b);s=int(max(im.size)*1.02)
    q=Image.new('RGBA',(s,s),(0,0,0,0));q.paste(im,((s-im.width)//2,(s-im.height)//2))
    z=240 if n.endswith('_trace') else 320
    # vormultipliziert verkleinern, sonst dunkle Raender
    import numpy as np
    a=np.asarray(q).astype('float32')/255;p=a.copy();p[...,:3]*=a[...,3:]
    ch=[Image.fromarray(p[...,i]).resize((z,z),Image.LANCZOS) for i in range(4)]
    r=np.stack([np.asarray(c) for c in ch],-1).clip(0,1);al=r[...,3:];r[...,:3]=np.where(al>0.003,r[...,:3]/np.maximum(al,.003),0);r=(r.clip(0,1)*255+.5).astype('uint8')
    o=Image.fromarray(r,'RGBA')
    d=f'{dst}/food_{n}.imageset';os.makedirs(d,exist_ok=True);o.save(f'{d}/food_{n}.png',optimize=True);tot+=os.path.getsize(f'{d}/food_{n}.png')
    json.dump({"images":[{"filename":f"food_{n}.png","idiom":"universal"}],"info":{"author":"xcode","version":1}},open(f'{d}/Contents.json','w'),indent=2)
print(tot)
