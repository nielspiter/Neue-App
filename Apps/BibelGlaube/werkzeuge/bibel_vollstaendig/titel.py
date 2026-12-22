import re
RX={"luther1912":r"psalm|unterweisung|\blied\b|loblied|gebet davids|gebet mose|gebet des|kleinod|von den söhnen|^ein lob|^des salomo\.|^davids\.$",
"segond1910":r"psaume|chef des chantres|^cantique|hymne de david|^de david|^de salomon|prière de|^louange\.|^des fils de",
"gdanska1881":r"psalm|śpiewakowi|pieśń|modlitwa|^salomonowi\.",
"statenvertaling":r"psalm|opperzangmeester|\blied\b|gebed van|onderwijzing|gouden kleinood|^voor salomo\.|^een lofzang",
"riveduta1927":r"^salmo|capo de[i’] ?musici|^canto|^canzone|^preghiera|^cantico|^di davide|^di salomone|^inno di|^de[i’]\.? ?figliuoli|^shiggaion|^“|^inno nuziale|^su:? “|^su sheminith|^sopra|^sulla? |^per strumenti|^per jeduthun|^secondo jeduthun|^per far ricordare|^per voci|^mestamente|^da cantarsi"}
FEST={("luther1912",7):"Auf dich, HERR",("luther1912",18):"Herzlich lieb",("luther1912",22):"Mein Gott, mein Gott",("luther1912",87):"Sie ist fest",("segond1910",123):"Je lève mes yeux",
("luther1912",98):"Singet",("segond1910",98):"Chantez",("gdanska1881",98):"Śpiewajcie",("statenvertaling",98):"Zingt",("riveduta1927",98):"Cantate",("riveduta1927",143):"O Eterno",
("luther1912",96):None,("rv1909",54):"OH Dios",("riveduta1927",56):"Abbi",("riveduta1927",70):"Affrettati"}
def trenne(p,t,L):
    if (L,p) in FEST and FEST[(L,p)]:
        i=t.index(FEST[(L,p)]); return t[:i].strip(" ,"),t[i:]
    if L=="rv1909":
        m=[x for x in re.finditer(r"[¡¿(]*\b(?:A )?[A-ZÁÉÍÓÚÑ]{2,}\b",t) if x.start()>0]
        return (t[:m[0].start()].strip(),t[m[0].start():].strip()) if m else None
    s=re.split(r"(?<=[.!?])\s+",t); i=0
    while i<len(s)-1 and re.search(RX[L],s[i].lower()): i+=1
    return (" ".join(s[:i])," ".join(s[i:])) if i else None
