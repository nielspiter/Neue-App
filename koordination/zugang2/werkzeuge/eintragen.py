import re,sys,glob
# usage: eintragen.py PKG BEARBEITER ERGEBNIS
pkg,b,e=sys.argv[1:4]
p=glob.glob(f"koordination/aufgaben/*/{pkg}*.md")[0]
s=open(p).read()
s=re.sub(r'^\| Bearbeiter und Prüfer \|.*\|$',lambda m:f'| Bearbeiter und Prüfer | {b} |',s,flags=re.M)
s=re.sub(r'^\| Ergebnis \|.*\|$',lambda m:f'| Ergebnis | {e} |',s,flags=re.M)
open(p,'w').write(s); print(p)
