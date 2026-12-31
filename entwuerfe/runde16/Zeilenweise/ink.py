from PIL import Image, ImageFilter, ImageChops
import json
R='/home/user/wt/zeile/Apps/Zeilenweise/Resources/'
im=Image.open(R+'beispiel-wilhelm.jpg').convert('L'); print(im.size)
W,H=im.size
bg=im.filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.GaussianBlur(25))
d=ImageChops.subtract(bg,im)
a=d.point(lambda v:max(0,min(255,int((v-38)*4.2))))
def cut(t,b,name,l=0,r=1):
    box=(int(l*W),int(t*H),int(r*W),int(b*H)); A=a.crop(box)
    o=Image.new('RGBA',A.size,(27,36,48,0)); o.putalpha(A); o.save('a/'+name); print(name,A.size)
cut(.030,.116,'z1.png'); cut(.030,.258,'z13.png')
for n,box in {'wilhelm':(.03,.03,.59,.197),'aarau':(.2,0,.97,.277),'humboldt':(.02,0,.536,1),'greifswald':(.05,0,.65,.587)}.items():
    i=Image.open(R+f'beispiel-{n}.jpg').convert('RGB'); w,h=i.size
    c=i.crop((int(box[0]*w),int(box[1]*h),int(box[2]*w),int(box[3]*h))); c.thumbnail((800,800)); c.save(f'a/{n}.jpg'); print(n,i.size,c.size)
d=json.load(open(R+'DemoReading.json')); print(len(d['lines'])); print([ (l['line'],l['modern'],[w for w in l['uncertain_words']]) for l in d['lines']])
