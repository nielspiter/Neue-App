# Bewertungen je App-Kennung: hilfreichste mit 1-3 Sternen, DE und US
import json,urllib.request,sys,time
from concurrent.futures import ThreadPoolExecutor as T
def get(a):
    i,c=a
    for k in range(3):
        try:
            e=json.loads(urllib.request.urlopen(f'https://itunes.apple.com/{c}/rss/customerreviews/page=1/id={i}/sortby=mosthelpful/json',timeout=15).read())['feed'].get('entry',[])
            e=e if isinstance(e,list) else [e]
            return [(int(x['im:rating']['label']),x['updated']['label'][:10],c,x['title']['label'][:60],x['content']['label'].replace('\n',' ')) for x in e if 'im:rating' in x]
        except Exception as ex: time.sleep(2)
    return None
if __name__=='__main__':
    ids=[int(x) for x in sys.argv[1:]]
    with T(6) as p: R=list(p.map(get,[(i,c) for i in ids for c in('de','us')]))
    for i,r in zip([i for i in ids for _ in 'ab'],R): print(i,None if r is None else (len(r),sum(x[0]<4 for x in r),max([x[1] for x in r] or ['-'])))
