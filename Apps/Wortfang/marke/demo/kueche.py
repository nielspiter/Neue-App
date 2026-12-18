from PIL import Image, ImageDraw, ImageFilter
import sys
S=2; W,H=1200*S,1600*S
im=Image.new('RGB',(W,H),'#EEF0F2'); d=ImageDraw.Draw(im)
def X(v):return int(v*W)
def Y(v):return int(v*H)
def rr(b,r,**k): d.rounded_rectangle([X(b[0]),Y(b[1]),X(b[2]),Y(b[3])],radius=int(r*W),**k)
# Wand: Fliesenspiegel
for i in range(1,12):
    d.line([(0,Y(0.36+i*0.024)),(W,Y(0.36+i*0.024))],fill='#E3E6EA',width=2*S)
for j in range(0,20):
    off=0.03 if j%2 else 0
    pass
# Fenster
rr((0.62,0.04,0.95,0.33),0.012,fill='#FFFFFF')
for k in range(60):
    t=k/59; c=(int(170+60*t),int(205+35*t),int(235+15*t))
    d.rectangle([X(0.64),Y(0.06+0.25*t),X(0.93),Y(0.06+0.25*(t+1/59))],fill=c)
d.ellipse([X(0.66),Y(0.20),X(0.80),Y(0.30)],fill='#FFFFFF')  # Wolke
d.ellipse([X(0.72),Y(0.18),X(0.86),Y(0.29)],fill='#FFFFFF')
d.rectangle([X(0.775),Y(0.06),X(0.795),Y(0.31)],fill='#FFFFFF')
d.rectangle([X(0.64),Y(0.175),X(0.93),Y(0.19)],fill='#FFFFFF')
rr((0.60,0.325,0.97,0.345),0.004,fill='#D9DCE1')
# Hakenleiste + Kelle
rr((0.05,0.085,0.40,0.1),0.006,fill='#B8BEC6')
d.line([(X(0.15),Y(0.1)),(X(0.15),Y(0.25))],fill='#9AA1AB',width=14*S)
d.ellipse([X(0.085),Y(0.235),X(0.215),Y(0.31)],fill='#A9B0B9')
d.ellipse([X(0.095),Y(0.24),X(0.205),Y(0.285)],fill='#C9CED5')
d.line([(X(0.27),Y(0.1)),(X(0.27),Y(0.22))],fill='#9AA1AB',width=10*S)  # Schneebesen
d.ellipse([X(0.245),Y(0.2),X(0.295),Y(0.29)],outline='#9AA1AB',width=6*S)
# Arbeitsplatte
d.polygon([(0,Y(0.60)),(W,Y(0.60)),(W,Y(0.84)),(0,Y(0.84))],fill='#E7D3B5')
for k in range(9):
    d.line([(0,Y(0.62+k*0.025)),(W,Y(0.625+k*0.025))],fill='#DFC8A6',width=2*S)
d.rectangle([0,Y(0.84),W,Y(0.865)],fill='#C9AE86')
d.rectangle([0,Y(0.865),W,H],fill='#FAFAFB')
for a,b in ((0,0.33),(0.335,0.665),(0.67,1)):
    rr((a+0.012,0.88,b-0.012,1.02),0.01,outline='#E3E6EA',width=3*S)
    rr(((a+b)/2-0.06,0.9,(a+b)/2+0.06,0.91),0.004,fill='#C3C8CF')
def schatten(b):
    sh=Image.new('L',(W,H),0); ImageDraw.Draw(sh).ellipse([X(b[0]),Y(b[1]),X(b[2]),Y(b[3])],fill=90)
    sh=sh.filter(ImageFilter.GaussianBlur(14*S)); im.paste('#BFA57F',mask=sh)
# Wasserkocher (0.62, 0.40)
schatten((0.50,0.585,0.76,0.62))
rr((0.51,0.28,0.73,0.605),0.05,fill='#C8CDD4')
rr((0.53,0.30,0.58,0.59),0.02,fill='#DDE1E6')
d.polygon([(X(0.51),Y(0.33)),(X(0.45),Y(0.30)),(X(0.51),Y(0.37))],fill='#B5BBC3')
rr((0.70,0.32,0.79,0.52),0.04,outline='#2B2E35',width=22*S)
rr((0.55,0.26,0.69,0.29),0.01,fill='#2B2E35')
rr((0.50,0.585,0.74,0.615),0.006,fill='#2B2E35')
# Tasse (0.24, 0.55)
schatten((0.16,0.595,0.34,0.625))
d.ellipse([X(0.285),Y(0.50),X(0.345),Y(0.58)],outline='#2E6FB0',width=16*S)
rr((0.17,0.48,0.30,0.615),0.02,fill='#2E6FB0')
d.ellipse([X(0.17),Y(0.47),X(0.30),Y(0.495)],fill='#245A90')
d.ellipse([X(0.18),Y(0.474),X(0.29),Y(0.49)],fill='#6B4A2E')
# Dose (0.80, 0.50)
schatten((0.74,0.595,0.92,0.625))
rr((0.75,0.40,0.90,0.61),0.012,fill='#C86B45')
rr((0.74,0.38,0.91,0.415),0.008,fill='#A9532F')
rr((0.775,0.46,0.875,0.53),0.006,fill='#F4E7D9')
d.line([(X(0.79),Y(0.485)),(X(0.86),Y(0.485))],fill='#A9532F',width=6*S)
d.line([(X(0.79),Y(0.505)),(X(0.84),Y(0.505))],fill='#A9532F',width=6*S)
# Schneidebrett mit Brot (0.45, 0.72)
schatten((0.24,0.70,0.68,0.80))
rr((0.26,0.665,0.66,0.785),0.03,fill='#B9824C')
rr((0.27,0.672,0.65,0.775),0.026,fill='#CE965C')
d.ellipse([X(0.61),Y(0.71),X(0.635),Y(0.728)],fill='#B9824C')
d.ellipse([X(0.33),Y(0.685),X(0.52),Y(0.755)],fill='#C98A3E')
d.ellipse([X(0.345),Y(0.69),X(0.505),Y(0.735)],fill='#DBA25A')
for k in range(3):
    d.line([(X(0.37+k*0.045),Y(0.695)),(X(0.39+k*0.045),Y(0.73))],fill='#B07433',width=6*S)
im=im.resize((1200,1600),Image.LANCZOS)
im.save(sys.argv[1],quality=86)
