import os
OUT=__import__('os').path.dirname(__import__('os').path.abspath(__file__))
C,K,BG,INK='#F2512D','#2F45C9','#EDEFF5','#121521'
def svg(body,bg): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024"><rect width="1024" height="1024" fill="{bg}"/>{body}</svg>\n'
def kerbe(bg,k=K,paper=None):
    paper=paper or bg
    return svg(f'''<g transform="rotate(-8 512 512)">
<rect x="112" y="252" width="400" height="520" rx="34" fill="{C}"/><rect x="512" y="252" width="400" height="520" rx="34" fill="{k}"/>
<rect x="470" y="252" width="84" height="520" fill="{k}"/><rect x="470" y="252" width="42" height="520" fill="{C}"/>
<circle cx="512" cy="252" r="74" fill="{paper}"/><circle cx="512" cy="772" r="74" fill="{paper}"/>
<circle cx="512" cy="420" r="19" fill="{paper}"/><circle cx="512" cy="512" r="19" fill="{paper}"/><circle cx="512" cy="604" r="19" fill="{paper}"/>
<circle cx="300" cy="512" r="70" fill="{paper}"/>
<rect x="654" y="442" width="140" height="140" rx="10" fill="{paper}"/>
</g>''',bg)
def wechsel(bg,k=K):
    a='<rect x="120" y="220" width="520" height="400" rx="34" transform="rotate(-10 380 420)"/>'
    b='<rect x="384" y="404" width="520" height="400" rx="34" transform="rotate(-10 644 604)"/>'
    ov=INK if bg!=INK else '#EDEFF5'
    return svg(f'''<defs><clipPath id="ca">{a}</clipPath></defs>
<g fill="{C}">{a}</g><g fill="{k}">{b}</g><g fill="{ov}" clip-path="url(#ca)">{b}</g>
<circle cx="244" cy="440" r="48" fill="{bg}" transform="rotate(-10 380 420)"/>''',bg)
def lochrand(bg,k=K,hole=BG):
    holes=''.join(f'<circle cx="{x}" cy="512" r="52" fill="{hole}"/>' for x in (250,425,600,775) )
    return svg(f'''<g transform="rotate(-14 512 512)"><rect x="-400" y="-400" width="1824" height="912" fill="{C}"/><rect x="-400" y="512" width="1824" height="912" fill="{k}"/>
{holes}<path d="M-120 372 L110 512 L-120 652Z" fill="{hole}"/></g>''',C)
def monogramm(bg,k=K):
    return svg(f'''<polygon points="512,128 512,380 330,884 140,884" fill="{C}"/>
<polygon points="512,128 884,884 694,884 512,380" fill="{k}"/>
<rect x="250" y="590" width="262" height="104" fill="{C}"/><rect x="512" y="590" width="262" height="104" fill="{k}"/>
<rect x="500" y="140" width="24" height="760" fill="{bg}"/>
<path d="M470 590 L512 642 L554 590Z M470 694 L512 642 L554 694Z" fill="{bg}"/>''',bg)
D='#121521'; K2='#4A62F0'
files={'kerbe':kerbe(BG),'kerbe-dunkel':kerbe(D,K2),'wechsel':wechsel(BG),'lochrand':lochrand(BG),'monogramm':monogramm(BG),'lochrand-dunkel':lochrand(BG,K2,D)}
for n,s in files.items(): open(f'{OUT}/{n}.svg','w').write(s)
