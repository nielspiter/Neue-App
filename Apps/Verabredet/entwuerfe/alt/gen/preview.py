import json,sys,importlib
from common import STILE
mods=sys.argv[1].split(',');st=STILE[int(sys.argv[2]) if len(sys.argv)>2 else 0]
jobs=[]
for m in mods:
  vs=importlib.import_module(m).varianten()
  for i,v in enumerate(vs):
    print(m,i+1,len(v['html'].encode()))
    jobs.append(dict(out=f'/tmp/claude-0/s/360255441233/scratchpad/pv/{m}-{i+1}.png',vars=st['vars'],fonts=st['fonts'],html=v['html']))
json.dump(jobs,open('/tmp/claude-0/s/360255441233/scratchpad/pv/jobs.json','w'))
