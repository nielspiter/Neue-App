for a in Fundwert Wiederwert; do (cd /tmp/ez/entwuerfe15/$a && python3 gen.py); done
node -e "const {chromium}=require('/opt/node22/lib/node_modules/playwright');(async()=>{const b=await chromium.launch();for(const a of ['Fundwert','Wiederwert'])for(const z of ['z1','z2'])for(const [s,w,h] of [['',420,912],['-se',375,667]]){const p=await b.newPage({viewport:{width:w,height:h},deviceScaleFactor:2});await p.goto('file:///tmp/ez/entwuerfe15/'+a+'/index.html#'+z);await p.waitForTimeout(250);await p.screenshot({path:'/tmp/ez/entwuerfe15/'+a+'/'+z+s+'.png'});await p.close()}await b.close()})()"
python3 -c "
from PIL import Image
for a in ['Fundwert','Wiederwert']:
  o=Image.new('RGB',(1640,920),'#888');x=0
  for z in ['z1','z1-se','z2','z2-se']:
    m=Image.open(f'/tmp/ez/entwuerfe15/{a}/{z}.png').convert('RGB');m=m.resize((m.width//2,m.height//2));o.paste(m,(x,0));x+=m.width+12
  o.save(f'/tmp/e15-{a}.png')"
