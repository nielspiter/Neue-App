import json, re, sys
src, out, bible_swift = sys.argv[1:4]
codes = [c for c,_,e in re.findall(r'BookInfo\(code: "(\w+)", german: "([^"]+)", english: "([^"]+)"', open(bible_swift).read())]
eng = [e for c,_,e in re.findall(r'BookInfo\(code: "(\w+)", german: "([^"]+)", english: "([^"]+)"', open(bible_swift).read())]
def norm(n):
    n = n.replace("Revelation of John","Revelation").replace("III ","3 ").replace("II ","2 ").replace("I ","1 ")
    n = {"Song of Solomon":"Song of Songs","Psalm":"Psalms"}.get(n,n)
    return n.lower().replace(" ","")
idx = {norm(e): c for c,e in zip(codes,eng)}
idx.update({"songofsolomon": idx.get("songofsongs") or "SNG"})
d = json.load(open(src, encoding="utf-8")); n=0; found=set(); skipped=[]
with open(out,"w",encoding="utf-8") as f:
    for b in d["books"]:
        code = idx.get(norm(b["name"]))
        if not code: skipped.append(b["name"]); continue
        found.add(code)
        for ch in b["chapters"]:
            for v in ch["verses"]:
                t = re.sub(r"\s+"," ",v["text"]).strip()
                if t: f.write(f"{code}\t{ch['chapter']}\t{v['verse']}\t{t}\n"); n+=1
print(out, n, "Verse,", len(found), "Bücher; übersprungen:", skipped, "fehlend:", [c for c in codes if c not in found])
