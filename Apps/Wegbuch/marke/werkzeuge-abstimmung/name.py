import json
S='/tmp/claude-0/s/975782538429/scratchpad'
p1=json.load(open(S+'/out1.json'));p2=json.load(open(S+'/out2.json'))
me={ # V S B U M
'Kilovia':[4,4,5,4,4],'Etapo':[5,5,3,3,4],'Balizo':[4,5,2,4,3],'Tarmo':[4,4,2,3,4],'Vianto':[4,4,2,3,3],'Kilomo':[5,5,4,3,3],
'Hito':[3,4,1,3,4],'Odova':[3,3,3,3,2],'ViaFolio':[4,5,4,3,4],'OdoMark':[3,4,3,3,4],'Linvia':[4,3,2,4,3],'Viario':[3,4,3,2,3],
'Folio7':[2,4,2,3,3],'TallyVia':[2,5,2,3,2],'Kilora':[4,3,2,3,4],'Logiro':[2,3,2,2,3]}
src={n:'Claude' for n in ['Kilovia','Etapo','Balizo','Tarmo','Vianto','Kilomo','Hito','Odova']}
rows=[]
for n,m in me.items():
  a=[p1['namen'][n][k] for k in 'VSBUM'];b=[p2['namen'][n][k] for k in 'VSBUM']
  crit=[round((x+y+z)/3,2) for x,y,z in zip(m,a,b)]
  rows.append((n,src.get(n,'Astra'),sum(m),sum(a),sum(b),round((sum(m)+sum(a)+sum(b))/3,2),crit))
rows.sort(key=lambda r:(-r[5],-r[6][2]))
for i,r in enumerate(rows,1): print(i,r)
me_s={'X4':[4,4,5,5],'X2':[5,2,2,4],'X6':[4,2,2,4],'X3':[5,4,4,4],'X7':[4,4,3,4],'X1':[4,1,4,3],'X5':[3,4,3,4]}
mp=json.load(open(S+'/sym/sym-zuordnung.json'))
print()
r=[]
for x,m in me_s.items():
  a=[p1['symbole'][x][k] for k in 'KFEG'];b=[p2['symbole'][x][k] for k in 'KFEG']
  r.append((x,mp[x],sum(m),sum(a),sum(b),round((sum(m)+sum(a)+sum(b))/3,2),[round((p+q+s)/3,2) for p,q,s in zip(m,a,b)]))
for t in sorted(r,key=lambda t:-t[5]): print(t)
