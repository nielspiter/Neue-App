#!/usr/bin/env python3
"""Baut die Daten der Projektseite aus den Dateien dieses Ordners (ohne Erlauben-Fenster).
Aufruf im Repo-Wurzelordner (Zweig claude/project-thread-cznay1):  python3 koordination/projektseite/bauen.py
Ergebnis in koordination/projektseite/aus/: seite.html, daten.json, fragen-bilder.json, bilder/…, dateien.json (files-Liste für Artifact publish).
Bilder aus Feld bild_repo (Pfad im Repo, auch auf anderen Zweigen als "zweig:pfad") werden mitgeliefert."""
import json,glob,os,shutil,subprocess
H=os.path.dirname(os.path.abspath(__file__));A=os.path.join(H,'aus')
shutil.rmtree(A,ignore_errors=True);os.makedirs(A)
def load(d):
    out=[]
    for f in sorted(glob.glob(os.path.join(H,d,'*.json'))):
        try: x=json.load(open(f))
        except Exception as e: print('FEHLER',f,e); continue
        x.setdefault('id',os.path.basename(f)[:-5]); out.append(x)
    return out
files={'recherche.json':os.path.join(A,'recherche.json'),'daten.json':os.path.join(A,'daten.json'),'fragen-bilder.json':os.path.join(A,'fragen-bilder.json')}
fr=load('fragen');fehl=[]
for q in fr:
    for b in q.get('bildschirme') or []:
        for v in b.get('varianten') or []:
            src=v.get('bild_repo')
            if not src or v.get('bild'): continue
            name=f"bilder/{q['id']}/{os.path.basename(src.split(':')[-1])}"
            dst=os.path.join(A,name);os.makedirs(os.path.dirname(dst),exist_ok=True)
            try:
                if ':' in src:
                    br,pa=src.split(':',1);subprocess.run(['git','fetch','-q','origin',br],check=True)
                    open(dst,'wb').write(subprocess.run(['git','show','FETCH_HEAD:'+pa],check=True,capture_output=True).stdout)
                else: shutil.copy(src if os.path.isabs(src) else os.path.join(H,'..','..',src),dst)
                v['bild']=name;files[name]=dst
            except Exception: fehl.append(src)
daten={'projekte':load('projekte'),'fragen':fr}
if os.path.exists(os.path.join(H,'bereiche.json')): daten['bereiche']=json.load(open(os.path.join(H,'bereiche.json')))
json.dump(daten,open(files['daten.json'],'w'),ensure_ascii=False)
shutil.copy(os.path.join(H,'fragen-bilder.json'),files['fragen-bilder.json'])
shutil.copy(os.path.join(H,'recherche.json'),files['recherche.json'])
shutil.copy(os.path.join(H,'seite.html'),os.path.join(A,'seite.html'))
json.dump(files,open(os.path.join(A,'dateien.json'),'w'),indent=1)
print('Bilder nicht gefunden (Pfad als "zweig:pfad" angeben):',len(fehl)) if fehl else None
print('OK',len(daten['projekte']),'Projekte',len(fr),'Fragen',len(files)-2,'Bilder')
