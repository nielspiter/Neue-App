# FotoSaldo – Symbol-Ideen (Claude), 1024 px, Akzent Azur #1D7CF2, weiß/kühl-hell nach DESIGN_STANDARD
S = {
# C1 Auszug: Fotokarte, darunter ein Minus-Strich wie eine Buchung
'C1-auszug': '''<rect width="1024" height="1024" fill="#FFFFFF"/>
<rect x="232" y="196" width="560" height="440" rx="72" fill="#1D7CF2"/>
<path d="M300 560 L440 400 L540 500 L600 440 L724 560 Z" fill="#FFFFFF" opacity=".95"/>
<circle cx="640" cy="320" r="44" fill="#FFFFFF"/>
<rect x="232" y="720" width="560" height="44" rx="22" fill="#0B0B0F"/>
<rect x="232" y="808" width="340" height="44" rx="22" fill="#D5D9DF"/>''',
# C2 Waage: Saldo als Balken, links Foto schwer, rechts leicht
'C2-waage': '''<rect width="1024" height="1024" fill="#1D7CF2"/>
<path d="M512 560 L432 800 L592 800 Z" fill="#FFFFFF"/>
<g transform="rotate(-12 512 540)"><rect x="160" y="520" width="704" height="40" rx="20" fill="#FFFFFF"/>
<rect x="196" y="308" width="240" height="200" rx="40" fill="#FFFFFF"/>
<path d="M226 480 L296 400 L346 450 L376 420 L410 480 Z" fill="#1D7CF2"/>
<rect x="628" y="460" width="200" height="48" rx="24" fill="#FFFFFF" opacity=".55"/></g>''',
# C3 Minus-Foto: Bildkarte mit großem Minus, zweite Karte dahinter
'C3-minus': '''<rect width="1024" height="1024" fill="#F6F7F9"/>
<rect x="300" y="210" width="500" height="560" rx="84" fill="#D5E6FC" transform="rotate(8 550 490)"/>
<rect x="224" y="254" width="500" height="560" rx="84" fill="#1D7CF2"/>
<rect x="344" y="508" width="260" height="56" rx="28" fill="#FFFFFF"/>''',
# C4 Saldo-Säulen: drei Balken (groß, mittel, klein) mit Foto-Ecke
'C4-saeulen': '''<rect width="1024" height="1024" fill="#FFFFFF"/>
<rect x="232" y="264" width="140" height="500" rx="70" fill="#0B0B0F"/>
<rect x="442" y="424" width="140" height="340" rx="70" fill="#1D7CF2"/>
<rect x="652" y="584" width="140" height="180" rx="70" fill="#1D7CF2" opacity=".45"/>''',
}
import subprocess, os
for k, body in S.items():
    open(f'{k}.svg', 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">{body}</svg>')
