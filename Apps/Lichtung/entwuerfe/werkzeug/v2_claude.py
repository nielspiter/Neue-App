# FotoSaldo – Entwürfe Fassung 2 nach koordination/DESIGN_STANDARD.md (14.12.2026 23:25)
# Markenidee „Saldo“: Fotos als Kontoauszug. Jeder Fund ist eine Buchung mit Grund und Megabyte,
# oben steht der Saldo (was weg kann), nach dem Löschen ein Auszug (alter Stand, Abgang, neuer Stand).
# Erzeugt Apps/Lichtung/entwuerfe/v2/claude/*.html (+ renders.json für render_v2.js).
import json, os

OUT = os.path.join(os.path.dirname(__file__), '..', 'v2')

# Grundstile (alle: weiß/kühl-hell, SF Pro, eine Akzentfarbe Azur #1D7CF2)
STILE = {
 'G1': dict(name='Saldo Karten', bg='#F6F7F9', card='#FFFFFF', ink='#0B0B0F', sub='#6B7280', line='#ECEDF0',
            ac='#1D7CF2', tint='#EAF3FE', radius='20px', shadow='0 4px 16px rgba(0,0,0,.05)', cardline='transparent'),
 'G2': dict(name='Saldo Weiß', bg='#FFFFFF', card='#FFFFFF', ink='#0B0B0F', sub='#6B7280', line='#ECEDF0',
            ac='#1D7CF2', tint='#EAF3FE', radius='16px', shadow='none', cardline='#ECEDF0'),
 'G3': dict(name='Saldo Tönung', bg='#FFFFFF', card='#F6F7F9', ink='#0B0B0F', sub='#6B7280', line='#E8EAEE',
            ac='#1D7CF2', tint='#EAF3FE', radius='24px', shadow='none', cardline='transparent'),
}
FONT = '-apple-system, "SF Pro Text", Inter, system-ui, sans-serif'

def css(s):
    return (f"--bg:{s['bg']};--card:{s['card']};--ink:{s['ink']};--sub:{s['sub']};--line:{s['line']};--ac:{s['ac']};"
            f"--tint:{s['tint']};--r:{s['radius']};--sh:{s['shadow']};--cl:{s['cardline']};--font:{FONT}")

BASE = """
*{box-sizing:border-box}.ph{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font);font-feature-settings:"tnum" 1,"cv11" 1;-webkit-font-smoothing:antialiased}
.pad{padding:58px 20px 0}.row{display:flex;align-items:center;justify-content:space-between}.sub{color:var(--sub)}
.card{background:var(--card);border-radius:var(--r);box-shadow:var(--sh);border:1px solid var(--cl)}
.h1{font-size:28px;font-weight:700;letter-spacing:-.6px}.big{font-size:56px;font-weight:300;letter-spacing:-2px;line-height:1}
.small{font-size:13px}.t15{font-size:15px}.t17{font-size:17px}.b{font-weight:600}
.pill{display:flex;align-items:center;justify-content:center;height:54px;border-radius:27px;background:var(--ink);color:#fff;font-size:17px;font-weight:600}
.pill.ac{background:var(--ac)}.pill.ghost{background:transparent;color:var(--ink);border:1px solid var(--line)}
.chip{white-space:nowrap;display:inline-flex;align-items:center;gap:6px;height:26px;padding:0 10px;border-radius:13px;background:var(--tint);color:var(--ac);font-size:13px;font-weight:600}
.chip.g{background:#F1F2F4;color:var(--sub)}
.hair{height:1px;background:var(--line)}
.ph-img{border-radius:12px;position:relative;overflow:hidden}
.tab{position:absolute;left:0;right:0;bottom:0;height:84px;background:rgba(255,255,255,.96);border-top:1px solid var(--line);display:flex;justify-content:space-around;padding-top:10px;font-size:10.5px;color:#9CA3AF}
.tab div{display:flex;flex-direction:column;align-items:center;gap:4px;width:70px}.tab .on{color:var(--ac)}
.tab svg{width:24px;height:24px;stroke:currentColor;fill:none;stroke-width:1.6}
.amt{font-weight:600;font-size:16px;white-space:nowrap}.neg{color:var(--ac)}
.box{width:22px;height:22px;border-radius:11px;border:1.5px solid #C9CDD3}.box.on{background:var(--ac);border-color:var(--ac);position:relative}
.box.on:after{content:"";position:absolute;left:7px;top:3px;width:5px;height:10px;border:solid #fff;border-width:0 2px 2px 0;transform:rotate(45deg)}
"""

# Platzhalter-Fotos als weiche Verläufe (keine echten Fotos)
FOTOS = ['linear-gradient(160deg,#9CC3E6,#E9D6B8 60%,#C7A47E)', 'linear-gradient(170deg,#F4D6C7,#D88E7A 70%,#7B5148)',
         'linear-gradient(150deg,#B9D7C6,#6E9C84 65%,#3F5E4E)', 'linear-gradient(165deg,#D9DDE8,#8E97B5 60%,#4A5172)',
         'linear-gradient(155deg,#F2E3B3,#E0B464 55%,#9C6B2E)', 'linear-gradient(160deg,#CFE3F3,#87A9C9 60%,#55708F)',
         'linear-gradient(170deg,#EAD1DC,#C27C98 65%,#6E3E54)']

def foto(i, w, h, extra=''):
    return f'<div class="ph-img" style="width:{w}px;height:{h}px;background:{FOTOS[i % len(FOTOS)]};{extra}"></div>'

def beleg(art, w=54, h=72):
    # kleine Screenshot-Vorschau (Bordkarte, Paketschein, Ticket)
    txt = {'flug': 'VIE → BER<br><span style="font-size:7px">03.11. · 16:45</span>', 'paket': 'Abholcode<br><b style="font-size:11px">418-22</b>',
           'ticket': 'Konzert<br><span style="font-size:7px">12.05.</span>'}[art]
    return (f'<div style="width:{w}px;height:{h}px;border-radius:8px;background:#fff;border:1px solid var(--line);'
            f'display:flex;align-items:center;justify-content:center;text-align:center;font-size:8.5px;line-height:1.3;color:#374151;flex:none">{txt}</div>')

ICONS = {
 'saldo': '<path d="M4 18V9M10 18V5M16 18v-6M3 21h18"/>',
 'ablauf': '<rect x="5" y="3" width="14" height="18" rx="3"/><path d="M9 8h6M9 12h6M9 16h3"/>',
 'durch': '<rect x="4" y="5" width="12" height="15" rx="3"/><path d="M19 7v12"/>',
 'serie': '<rect x="3" y="7" width="10" height="12" rx="2"/><rect x="11" y="4" width="10" height="12" rx="2"/>',
 'ich': '<circle cx="12" cy="8" r="4"/><path d="M4 21c1.5-4 4.5-6 8-6s6.5 2 8 6"/>',
}

def tab(on):
    items = [('saldo', 'Saldo'), ('ablauf', 'Abgelaufen'), ('durch', 'Durchgang'), ('serie', 'Serien'), ('ich', 'Ich')]
    return '<div class="tab">' + ''.join(
        f'<div class="{"on" if k == on else ""}"><svg viewBox="0 0 24 24">{ICONS[k]}</svg>{t}</div>' for k, t in items) + '</div>'

def ph(inner, on='saldo', tabbar=True):
    return f'<div class="ph">{inner}{tab(on) if tabbar else ""}</div>'

# ---------- 1 Start (Saldo) ----------
def start_1():
    rows = [('Große Videos', '3 Videos', '1.560 MB', 100), ('Ähnliche Serien', '18 Serien', '520 MB', 33),
            ('Duplikate', '41 Fotos', '280 MB', 18), ('Alte Screenshots', '96 Bilder', '72 MB', 5)]
    lst = ''.join(f'''<div style="padding:13px 0" class="{'' if i == 0 else ''}"><div class="row"><div><div class="t17 b">{a}</div><div class="small sub">{b}</div></div><div class="amt">{c}</div></div>
      <div style="height:4px;border-radius:2px;background:#F1F2F4;margin-top:9px"><div style="height:4px;border-radius:2px;width:{p}%;background:var(--ink)"></div></div></div>{'<div class="hair"></div>' if i < 3 else ''}''' for i, (a, b, c, p) in enumerate(rows))
    return ph(f'''<div class="pad">
  <div class="row"><div class="h1">FotoSaldo</div><div class="chip g">Alle Fotos</div></div>
  <div class="sub t15" style="margin-top:22px">Kann weg, Stand heute</div>
  <div class="row" style="align-items:flex-end;margin-top:6px"><div class="big">2,48 <span style="font-size:28px;letter-spacing:0">GB</span></div><div class="small sub" style="text-align:right;line-height:1.35">von 112 GB<br>belegt</div></div>
  <div class="card" style="margin-top:22px;padding:16px">
    <div class="row"><div><div class="t17 b">Abgelaufen</div><div class="small sub">12 Screenshots, Datum vorbei</div></div><div class="amt neg">48 MB</div></div>
    <div style="display:flex;gap:8px;margin-top:12px">{beleg('flug')}{beleg('paket')}{beleg('ticket')}<div style="flex:1;display:flex;flex-direction:column;justify-content:flex-end;align-items:flex-end;gap:8px"><span class="chip">Flug vorbei · 3.11.</span><span class="t15 b" style="color:var(--ac)">Ansehen ›</span></div></div>
  </div>
  <div class="card" style="margin-top:12px;padding:2px 16px">{lst}</div>
</div>''', 'saldo')

def start_2():
    # Kontoauszug: Buchungsliste nach Sicherheit gruppiert
    def buch(t, s, mb, neg=True):
        return f'<div class="row" style="padding:12px 0"><div><div class="t15 b">{t}</div><div class="small sub">{s}</div></div><div class="amt {"neg" if neg else ""}">−{mb}</div></div>'
    return ph(f'''<div class="pad">
  <div class="small sub">Saldo · 15. Dezember</div>
  <div class="row" style="align-items:flex-end;margin-top:4px"><div class="big">−2,48 <span style="font-size:28px;letter-spacing:0">GB</span></div></div>
  <div class="t15 sub" style="margin-top:8px">So viel Platz könnten Sie freigeben. Jede Zeile nennt den Grund.</div>
  <div style="display:flex;height:8px;border-radius:4px;overflow:hidden;margin-top:18px;gap:2px"><div style="width:63%;background:var(--ink)"></div><div style="width:21%;background:#6B7280"></div><div style="width:11%;background:#C9CDD3"></div><div style="width:5%;background:var(--ac)"></div></div>
  <div class="card" style="margin-top:20px;padding:4px 16px">
    <div class="small b" style="padding-top:12px;color:var(--ac)">Sicher weg</div>
    {buch('Abgelaufen', 'Bordkarte, Paketschein, Konzertkarte · 12', '48 MB')}
    <div class="hair"></div>
    <div class="small b sub" style="padding-top:12px">Kurz prüfen</div>
    {buch('Ähnliche Serien', 'Bestes Bild je Serie bleibt · 18 Serien', '520 MB')}
    {buch('Duplikate', 'Gleiche Pixel, gleiche Größe · 41', '280 MB')}
    <div class="hair"></div>
    <div class="small b sub" style="padding-top:12px">Groß</div>
    {buch('Große Videos', 'Über 100 MB · 3', '1.560 MB')}
  </div>
  <div class="pill" style="margin-top:16px">Mit Abgelaufenem anfangen</div>
</div>''', 'saldo')

# ---------- 2 Abgelaufen ----------
ITEMS = [('flug', 'Bordkarte VIE → BER', 'Flug war am 3.11. · vor 41 Tagen', '4 MB', True),
         ('paket', 'Abholcode Paketshop', 'Frist bis 9.12. · vor 5 Tagen', '3 MB', True),
         ('ticket', 'Konzert Stadthalle', 'Konzert war am 12.5. · vor 216 Tagen', '5 MB', True),
         ('flug', 'Bordkarte BER → VIE', 'Flug war am 6.11. · vor 38 Tagen', '4 MB', False)]

def abgelaufen_1():
    lst = ''.join(f'''<div class="row" style="padding:12px 0;gap:12px">{beleg(a, 46, 60)}<div style="flex:1;min-width:0"><div class="t15 b">{t}</div><div class="small sub" style="margin-top:2px">{s}</div><div class="small" style="margin-top:4px;color:var(--ac)">Datum im Bild erkannt · {mb}</div></div><div class="box {'on' if on else ''}"></div></div>{'<div class="hair"></div>' if i < 3 else ''}''' for i, (a, t, s, mb, on) in enumerate(ITEMS))
    return ph(f'''<div class="pad">
  <div class="row"><div class="h1">Abgelaufen</div><div class="t15" style="color:var(--ac)">Alle wählen</div></div>
  <div class="t15 sub" style="margin-top:6px">12 Screenshots mit Datum in der Vergangenheit</div>
  <div class="card" style="margin-top:18px;padding:2px 16px">{lst}</div>
  <div class="small sub" style="margin-top:12px;text-align:center">8 weitere anzeigen</div>
  <div style="position:absolute;left:20px;right:20px;bottom:100px"><div class="pill ac">3 löschen · 12 MB</div></div>
</div>''', 'ablauf')

def abgelaufen_2():
    def tile(a, t, s, mb, on):
        return f'''<div class="card" style="padding:12px;{'box-shadow:0 0 0 2px var(--ac) inset' if on else ''}"><div class="row" style="align-items:flex-start">{beleg(a, 60, 80)}<div class="box {'on' if on else ''}"></div></div>
        <div class="t15 b" style="margin-top:10px">{t}</div><div class="small sub">{s}</div><div class="small b" style="margin-top:6px">{mb}</div></div>'''
    g = ''.join(tile(*x) for x in ITEMS)
    return ph(f'''<div class="pad">
  <div class="h1">Abgelaufen</div>
  <div style="display:flex;gap:8px;margin-top:14px"><span class="chip">Reisen 5</span><span class="chip g">Pakete 4</span><span class="chip g">Tickets 3</span></div>
  <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:16px">{g}</div>
  <div style="position:absolute;left:20px;right:20px;bottom:100px" class="row"><div><div class="t15 b">3 ausgewählt</div><div class="small sub">12 MB</div></div><div class="pill ac" style="width:150px">Löschen</div></div>
</div>''', 'ablauf')

# ---------- 3 Serie ----------
def serie_1():
    strip = ''.join(f'<div style="position:relative">{foto(i + 1, 52, 52)}<div style="position:absolute;right:3px;top:3px" class="box on" ></div></div>' for i in range(6))
    return ph(f'''<div class="pad">
  <div class="row"><div class="t15" style="color:var(--ac)">‹ Serien</div><div class="small sub">4 von 18</div></div>
  <div class="h1" style="margin-top:10px">7 ähnliche Fotos</div>
  <div class="t15 sub">16. November · innerhalb von 8 Sekunden</div>
  <div style="margin-top:16px;position:relative">{foto(0, 350, 300, 'border-radius:20px')}<div style="position:absolute;left:12px;top:12px;background:#fff;border-radius:13px;padding:5px 10px;font-size:13px;font-weight:600">Behalten · Bild 3</div></div>
  <div style="display:flex;gap:6px;margin-top:12px"><span class="chip">Am schärfsten</span><span class="chip">Augen offen</span></div>
  <div class="t15 b" style="margin-top:16px">Die anderen 6 · 24 MB</div>
  <div style="display:flex;gap:6px;margin-top:8px">{strip}</div>
  <div style="position:absolute;left:20px;right:20px;bottom:100px;display:flex;gap:10px"><div class="pill ghost" style="flex:1">Alle behalten</div><div class="pill ac" style="flex:1.4">6 löschen</div></div>
</div>''', 'serie')

def serie_2():
    why = ['Unscharf', 'Augen zu', 'Am schärfsten', 'Verwackelt', 'Augen zu', 'Unscharf', 'Verdeckt']
    cells = ''.join(f'''<div><div style="position:relative">{foto(i, 108, 108, 'border-radius:14px;' + ('box-shadow:0 0 0 3px var(--ac)' if i == 2 else 'opacity:.92'))}{'<div style="position:absolute;left:6px;bottom:6px;background:var(--ac);color:#fff;border-radius:10px;padding:2px 8px;font-size:11px;font-weight:600">Behalten</div>' if i == 2 else '<div class="box on" style="position:absolute;right:6px;top:6px"></div>'}</div>
      <div class="small {'b' if i == 2 else 'sub'}" style="margin-top:5px;{'color:var(--ac)' if i == 2 else ''}">{why[i]}</div></div>''' for i in range(7))
    return ph(f'''<div class="pad">
  <div class="row"><div class="t15" style="color:var(--ac)">‹ Serien</div><div class="small sub">4 von 18</div></div>
  <div class="h1" style="margin-top:10px">Welches bleibt?</div>
  <div class="t15 sub">Wir schlagen Bild 3 vor: am schärfsten, alle Augen offen.</div>
  <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:12px 9px;margin-top:18px">{cells}</div>
  <div style="position:absolute;left:20px;right:20px;bottom:100px" class="row"><div><div class="t15 b">6 markiert</div><div class="small sub">24 MB</div></div><div class="pill ac" style="width:150px">Löschen</div></div>
</div>''', 'serie')

# ---------- 4 Durchgang ----------
def durch_1():
    return ph(f'''<div class="pad">
  <div class="row"><div class="h1">November</div><div class="t15" style="color:var(--ac)">Monat ›</div></div>
  <div class="row small sub" style="margin-top:8px"><span>noch 112 von 128</span><span>16 gesehen</span></div>
  <div style="height:4px;border-radius:2px;background:#F1F2F4;margin-top:6px"><div style="height:4px;border-radius:2px;width:12.5%;background:var(--ac)"></div></div>
  <div style="margin-top:20px;position:relative">{foto(3, 350, 420, 'border-radius:24px')}
    <div style="position:absolute;left:14px;bottom:14px;right:14px" class="row"><span style="background:rgba(255,255,255,.92);border-radius:13px;padding:5px 10px;font-size:13px;font-weight:600">16.11. · 4 MB</span><span style="background:rgba(255,255,255,.92);border-radius:13px;padding:5px 10px;font-size:13px">Teil einer Serie</span></div></div>
  <div style="display:flex;gap:12px;margin-top:18px"><div class="pill ghost" style="flex:1">← Weg</div><div class="pill" style="flex:1">Behalten →</div></div>
  <div class="row" style="margin-top:14px"><span class="small sub">Weg-Stapel: 7 Fotos · 28 MB</span><span class="t15 b" style="color:var(--ac)">Prüfen ›</span></div>
</div>''', 'durch')

def durch_2():
    months = ''.join(f'<span class="chip {"g" if m != "Nov" else ""}">{m}{" · 112" if m == "Nov" else ""}</span>' for m in ['Sep', 'Okt', 'Nov', 'Dez'])
    return ph(f'''<div class="pad">
  <div class="h1">Durchgang</div>
  <div style="display:flex;gap:8px;margin-top:12px">{months}</div>
  <div style="margin-top:22px;position:relative;height:440px">
    <div style="position:absolute;left:26px;right:26px;top:16px">{foto(5, 298, 420, 'border-radius:24px;opacity:.55')}</div>
    <div style="position:absolute;left:12px;right:12px;top:8px">{foto(6, 326, 420, 'border-radius:24px;opacity:.75')}</div>
    <div class="card" style="position:absolute;left:0;right:0;top:0;padding:10px;transform:rotate(-2deg)">{foto(3, 330, 360, 'border-radius:16px')}
      <div class="row" style="padding:10px 4px 2px"><span class="t15 b">16. November</span><span class="small sub">4 MB</span></div></div>
  </div>
  <div class="row small sub" style="margin-top:2px"><span>← nach links: weg</span><span>nach rechts: behalten →</span></div>
  <div class="row" style="margin-top:12px"><span class="t15">7 auf dem Stapel · 28 MB</span><span class="t15 b" style="color:var(--ac)">Rückgängig</span></div>
</div>''', 'durch')

# ---------- 5 Bilanz ----------
def bilanz_1():
    def z(a, b, c=''):
        return f'<div class="row" style="padding:11px 0"><span class="t15 {c}">{a}</span><span class="amt {c}">{b}</span></div>'
    return ph(f'''<div class="pad">
  <div class="small sub">Auszug · 15. Dezember, 10:42</div>
  <div class="h1" style="margin-top:4px">Gelöscht</div>
  <div class="big" style="margin-top:18px">12 <span style="font-size:28px;letter-spacing:0">MB</span></div>
  <div class="t15 sub" style="margin-top:6px">3 abgelaufene Screenshots</div>
  <div class="card" style="margin-top:20px;padding:4px 16px">
    {z('Bordkarte VIE → BER', '−4 MB')}<div class="hair"></div>{z('Abholcode Paketshop', '−3 MB')}<div class="hair"></div>{z('Konzert Stadthalle', '−5 MB')}
    <div class="hair" style="background:var(--ink)"></div>{z('Kann noch weg', '2,47 GB', 'b')}
  </div>
  <div class="card" style="margin-top:12px;padding:16px;background:var(--tint);border-color:transparent;box-shadow:none">
    <div class="t15 b">Noch 30 Tage zurückholbar</div>
    <div class="small" style="margin-top:4px;color:#374151;line-height:1.45">Die Bilder liegen in „Zuletzt gelöscht“. Erst wenn Sie sie dort endgültig löschen, wird der Platz frei: Fotos › Alben › Zuletzt gelöscht › Auswählen › Alle löschen.</div>
  </div>
  <div class="pill" style="margin-top:16px">Fertig</div>
</div>''', 'saldo', tabbar=False)

def bilanz_2():
    bars = [('Jul', 40, 10), ('Aug', 70, 22), ('Sep', 55, 48), ('Okt', 90, 30), ('Nov', 62, 85), ('Dez', 30, 12)]
    b = ''.join(f'''<div style="flex:1;display:flex;flex-direction:column;align-items:center;gap:6px"><div style="height:120px;display:flex;align-items:flex-end;gap:3px"><div style="width:10px;height:{x}px;border-radius:3px;background:#D5D9DF"></div><div style="width:10px;height:{y}px;border-radius:3px;background:var(--ac)"></div></div><span class="small sub">{m}</span></div>''' for m, x, y in bars)
    return ph(f'''<div class="pad">
  <div class="h1">Monatsauszug</div>
  <div class="t15 sub" style="margin-top:4px">Dezember bis heute</div>
  <div style="display:flex;gap:12px;margin-top:18px"><div class="card" style="flex:1;padding:14px"><div class="small sub">Dazugekommen</div><div style="font-size:30px;font-weight:300;margin-top:4px">+640 MB</div></div><div class="card" style="flex:1;padding:14px"><div class="small sub">Aufgeräumt</div><div style="font-size:30px;font-weight:300;margin-top:4px;color:var(--ac)">−212 MB</div></div></div>
  <div class="card" style="margin-top:12px;padding:16px"><div class="row"><span class="t15 b">Letzte 6 Monate</span><span class="small sub"><span style="color:#9CA3AF">■</span> neu <span style="color:var(--ac)">■</span> weg</span></div><div style="display:flex;margin-top:14px">{b}</div></div>
  <div class="card" style="margin-top:12px;padding:4px 16px"><div class="row" style="padding:12px 0"><span class="t15">Heute, 10:42 · 3 Screenshots</span><span class="amt neg">−12 MB</span></div><div class="hair"></div><div class="row" style="padding:12px 0"><span class="t15">4.12. · 2 Serien</span><span class="amt neg">−200 MB</span></div></div>
</div>''', 'saldo')

# ---------- 6 Große Videos ----------
VIDS = [('920 MB', '8:42', '22. Nov · Schulfest', 100), ('440 MB', '4:16', '17. Okt · Strand', 48), ('200 MB', '0:59', '4. Sep · Zeitlupe', 22)]

def videos_1():
    lst = ''.join(f'''<div style="padding:14px 0"><div class="row" style="gap:12px"><div style="position:relative">{foto(i + 2, 96, 64)}<span style="position:absolute;right:4px;bottom:4px;background:rgba(0,0,0,.55);color:#fff;border-radius:6px;padding:1px 5px;font-size:11px">{d}</span></div>
      <div style="flex:1"><div style="font-size:22px;font-weight:300">{mb}</div><div class="small sub">{t}</div></div><div class="box {'on' if i == 0 else ''}"></div></div>
      <div style="height:4px;border-radius:2px;background:#F1F2F4;margin-top:10px"><div style="height:4px;border-radius:2px;width:{p}%;background:var(--ink)"></div></div></div>{'<div class="hair"></div>' if i < 2 else ''}''' for i, (mb, d, t, p) in enumerate(VIDS))
    return ph(f'''<div class="pad">
  <div class="row"><div class="t15" style="color:var(--ac)">‹ Saldo</div><div class="small sub">nach Größe</div></div>
  <div class="h1" style="margin-top:10px">Große Videos</div>
  <div class="t15 sub">3 Videos über 100 MB · zusammen 1,56 GB</div>
  <div class="card" style="margin-top:18px;padding:2px 16px">{lst}</div>
  <div class="small sub" style="margin-top:12px;line-height:1.45">Tippen spielt das Video ab. Nichts wird ohne Ihr Okay gelöscht.</div>
  <div style="position:absolute;left:20px;right:20px;bottom:100px"><div class="pill ac">1 Video löschen · 920 MB</div></div>
</div>''', 'saldo')

def videos_2():
    rest = ''.join(f'''<div class="row" style="padding:12px 0;gap:12px">{foto(i + 3, 64, 44, 'border-radius:8px')}<div style="flex:1"><div class="t15 b">{mb}</div><div class="small sub">{t} · {d}</div></div><span class="t15" style="color:var(--ac)">Ansehen</span></div>''' for i, (mb, d, t, p) in enumerate(VIDS[1:]))
    return ph(f'''<div class="pad">
  <div class="h1">Große Videos</div>
  <div class="t15 sub">Das größte zuerst</div>
  <div style="margin-top:16px;position:relative">{foto(2, 350, 210, 'border-radius:20px')}<div style="position:absolute;left:50%;top:50%;width:56px;height:56px;margin:-28px;border-radius:28px;background:rgba(255,255,255,.9)"><div style="margin:19px 0 0 23px;width:0;height:0;border-left:15px solid var(--ink);border-top:9px solid transparent;border-bottom:9px solid transparent"></div></div></div>
  <div class="row" style="margin-top:14px;align-items:flex-end"><div><div class="big" style="font-size:44px">920 MB</div><div class="t15 sub" style="margin-top:4px">22. November · Schulfest · 8:42</div></div></div>
  <div style="display:flex;gap:10px;margin-top:14px"><div class="pill ghost" style="flex:1">Behalten</div><div class="pill ac" style="flex:1">Löschen</div></div>
  <div class="small b sub" style="margin-top:18px">Weitere</div>
  <div class="card" style="margin-top:6px;padding:0 14px">{rest}</div>
</div>''', 'saldo')

# ---------- 7 Ich ----------
def ich_1():
    def z(a, b):
        return f'<div class="row" style="padding:13px 0"><span class="t15">{a}</span><span class="t15 sub">{b} ›</span></div>'
    return ph(f'''<div class="pad">
  <div class="h1">Ich</div>
  <div class="card" style="margin-top:16px;padding:16px">
    <div class="small sub">Gratis diesen Monat</div>
    <div class="row" style="align-items:flex-end;margin-top:4px"><div style="font-size:40px;font-weight:300;letter-spacing:-1px">114 <span style="font-size:17px;color:var(--sub);letter-spacing:0">von 150 frei</span></div></div>
    <div style="height:6px;border-radius:3px;background:#F1F2F4;margin-top:10px"><div style="height:6px;border-radius:3px;width:24%;background:var(--ac)"></div></div>
    <div class="small sub" style="margin-top:10px;line-height:1.45">Durchsehen, Megabyte und Gründe sind immer gratis. Gezählt wird nur Löschen.</div>
  </div>
  <div class="card" style="margin-top:12px;padding:16px">
    <div class="t17 b">FotoSaldo Plus</div><div class="small sub">Unbegrenzt löschen. Kein Wochenabo.</div>
    <div style="display:flex;gap:10px;margin-top:12px"><div style="flex:1;border:1.5px solid var(--ac);border-radius:16px;padding:12px"><div class="small sub">Jahr</div><div class="t17 b">19,99 €</div><div class="small sub">1,67 € im Monat</div></div><div style="flex:1;border:1px solid var(--line);border-radius:16px;padding:12px"><div class="small sub">Monat</div><div class="t17 b">2,99 €</div><div class="small sub">monatlich kündbar</div></div></div>
  </div>
  <div class="card" style="margin-top:12px;padding:0 16px">{z('Sprache', 'Wie das iPhone')}<div class="hair"></div>{z('Monats-Erinnerung', 'am 1., 9:00')}<div class="hair"></div>{z('Fotozugriff', 'Alle Fotos')}<div class="hair"></div>{z('Käufe wiederherstellen', '')}</div>
</div>''', 'ich')

def ich_2():
    def z(a, b):
        return f'<div class="row" style="padding:13px 0"><span class="t15">{a}</span><span class="t15 sub">{b} ›</span></div>'
    return ph(f'''<div class="pad">
  <div class="h1">Ich</div>
  <div class="row" style="margin-top:18px;gap:14px"><svg width="64" height="64" viewBox="0 0 64 64"><circle cx="32" cy="32" r="28" fill="none" stroke="#F1F2F4" stroke-width="6"/><circle cx="32" cy="32" r="28" fill="none" stroke="var(--ac)" stroke-width="6" stroke-dasharray="{176*0.24:.0f} 176" stroke-linecap="round" transform="rotate(-90 32 32)"/></svg>
    <div style="flex:1"><div class="t17 b">36 von 150 gelöscht</div><div class="small sub" style="line-height:1.4">Gratis bis Monatsende. Am 1. Januar wieder 150.</div></div></div>
  <div class="pill ac" style="margin-top:18px">Unbegrenzt · 19,99 € im Jahr</div>
  <div class="small sub" style="text-align:center;margin-top:8px">oder 2,99 € im Monat · jederzeit kündbar</div>
  <div class="small b sub" style="margin-top:22px">Einstellungen</div>
  <div class="card" style="margin-top:6px;padding:0 16px">{z('Sprache', 'Wie das iPhone')}<div class="hair"></div>{z('Erinnerung', 'Monatlich')}<div class="hair"></div>{z('Fotozugriff', 'Alle Fotos')}</div>
  <div class="small b sub" style="margin-top:18px">Ihre Fotos</div>
  <div class="card" style="margin-top:6px;padding:14px 16px"><div class="t15" style="line-height:1.45">FotoSaldo prüft Ihre Fotos auf diesem iPhone und lädt sie nicht hoch.</div></div>
</div>''', 'ich')

SCREENS = [('1', 'start', start_1, start_2), ('2', 'abgelaufen', abgelaufen_1, abgelaufen_2), ('3', 'serie', serie_1, serie_2),
           ('4', 'durchgang', durch_1, durch_2), ('5', 'bilanz', bilanz_1, bilanz_2), ('6', 'videos', videos_1, videos_2), ('7', 'ich', ich_1, ich_2)]

if __name__ == '__main__':
    os.makedirs(os.path.join(OUT, 'claude'), exist_ok=True)
    renders = []
    G = STILE['G1']
    for nr, slug, f1, f2 in SCREENS:
        for v, f in (('c1', f1), ('c2', f2)):
            html = f()
            path = os.path.join(OUT, 'claude', f'{nr}{v}-{slug}.html')
            open(path, 'w').write(f'<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=390"><style>:root{{{css(G)}}}body{{margin:0}}{BASE}</style></head><body>{html}</body></html>')
            renders.append(dict(file=path.replace('.html', '.jpg'), css=css(G), base=BASE, html=html))
    # Grundstile auf dem Start
    for k, s in STILE.items():
        renders.append(dict(file=os.path.join(OUT, 'claude', f'stil-{k}.jpg'), css=css(s), base=BASE, html=start_1()))
    json.dump(renders, open(os.path.join(OUT, 'renders.json'), 'w'), ensure_ascii=False)
    print(len(renders))
