from PIL import Image
im=Image.open('/home/user/wt/zeile/Apps/Zeilenweise/Resources/beispiel-wilhelm.jpg').convert('RGB'); W,H=im.size
im.crop((0,int(.03*H),W,int(.116*H))).save('a/p1.jpg'); im.crop((0,int(.03*H),W,int(.262*H))).save('a/p3.jpg'); print(im.crop((0,int(.03*H),W,int(.116*H))).resize((1,1)).getpixel((0,0)), im.getpixel((5,60)))
