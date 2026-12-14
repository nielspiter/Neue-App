# Gemeinsame Bausteine. "@@" wird je Variante durch ein eigenes Kürzel ersetzt (z. B. "w12"), damit sich Varianten auf einer Seite nicht stören.
BASIS = (
  ".@@r{width:390px;height:844px;overflow:hidden;position:relative;background:var(--bg);color:var(--fg);font:15px/1.35 var(--font)}"
  ".@@r *{box-sizing:border-box;margin:0;padding:0}"
  ".@@sb{height:46px;display:flex;justify-content:space-between;align-items:center;padding:0 26px 0 34px;font:700 15px var(--font)}"
  ".@@lb{font:700 11px/1.2 var(--font-mono);letter-spacing:.09em;text-transform:uppercase;color:var(--mute)}"
  ".@@h1{font:800 32px/1.02 var(--font-head);letter-spacing:-.01em}"
  ".@@h2{font:700 20px/1.15 var(--font-head)}"
  ".@@bt{display:flex;align-items:center;justify-content:center;height:54px;background:var(--ac);color:var(--onac);border:var(--bw) solid var(--line);border-radius:var(--radius);font:800 17px var(--font-head)}"
  ".@@k1{fill:var(--p1)}.@@k2{fill:var(--p2)}.@@k3{fill:var(--p3)}.@@k4{fill:var(--ac2)}.@@ks{fill:none;stroke:var(--p2);stroke-width:5;stroke-linecap:round}"
  ".@@ic{width:22px;height:22px;fill:none;stroke:currentColor;stroke-width:1.8;stroke-linejoin:round;stroke-linecap:round}"
)
TABS = (
  ".@@tb{position:absolute;left:0;right:0;bottom:0;height:86px;background:var(--bg);border-top:var(--bw) solid var(--line);display:flex;align-items:flex-start;padding:9px 4px 0}"
  ".@@tb b{flex:1;text-align:center;font:700 10px/1 var(--font-mono);letter-spacing:.06em;text-transform:uppercase;color:var(--mute)}"
  ".@@tb b.on{color:var(--fg)}.@@tb b.on svg{stroke-width:2.4}"
  ".@@tb svg{display:block;margin:0 auto 5px;width:24px;height:24px;fill:none;stroke:currentColor;stroke-width:1.8;stroke-linejoin:round}"
  ".@@tb .cam{flex:0 0 78px;color:var(--fg)}"
  ".@@tb .cam i{display:flex;width:64px;height:48px;margin:-3px auto 5px;background:var(--ac);color:var(--onac);border:var(--bw) solid var(--line);border-radius:var(--radius);align-items:center;justify-content:center}"
  ".@@tb .cam svg{margin:0;stroke:var(--onac)}"
)
SB = '<div class="@@sb"><span>9:41</span><span style="font-size:12px;letter-spacing:2px">▪▪▪ ▬</span></div>'

ICON = {
  "heute": '<path d="M3 6h18v13H3zM3 10h18M7 14h8"/>',
  "szenen": '<path d="M3 5h18v14H3zM3 16l5-5 4 4 3-3 6 6"/>',
  "fangen": '<path d="M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5"/><circle cx="12" cy="12" r="3"/>',
  "woerter": '<path d="M3 11h18v9H3zM6 11V5h12v6M9 8h6"/>',
  "ich": '<path d="M3 5h18v14H3z"/><circle cx="9" cy="11" r="2.5"/><path d="M5.5 17c1-2.5 6-2.5 7 0M15 10h4M15 14h3"/>',
  "laut": '<path d="M4 9h4l5-4v14l-5-4H4zM16 9c1.5 1.5 1.5 4.5 0 6M19 6c3 3 3 9 0 12"/>',
  "stift": '<path d="M4 20l4-1L19 8l-3-3L5 16zM14 7l3 3"/>',
  "x": '<path d="M5 5l14 14M19 5L5 19"/>',
}
def svg(name, cls="@@ic", extra=""):
    return f'<svg class="{cls}" viewBox="0 0 24 24"{extra}>{ICON[name]}</svg>'

def tabs(on):
    def t(k, lbl):
        return f'<b class="{"on" if on == k else ""}"><svg viewBox="0 0 24 24">{ICON[k]}</svg>{lbl}</b>'
    return ('<nav class="@@tb">' + t("heute", "Heute") + t("szenen", "Szenen")
            + f'<b class="cam"><i><svg viewBox="0 0 24 24">{ICON["fangen"]}</svg></i>Fangen</b>'
            + t("woerter", "Wörter") + t("ich", "Ich") + '</nav>')

# Marktführer-Nachzeichnung: Menüleiste mit 5 Symbolen, aktiver Reiter umrahmt; Kopfzeile Flagge/Serie/Edelsteine/Energie.
DUO_CSS = BASIS + (
  ".@@dt{position:absolute;left:0;right:0;bottom:0;height:86px;background:var(--bg);border-top:2px solid var(--rule);display:flex;justify-content:space-around;padding:10px 10px 0}"
  ".@@dt span{width:54px;height:46px;display:flex;align-items:center;justify-content:center;border-radius:12px;border:2px solid transparent;color:var(--mute)}"
  ".@@dt span.on{border-color:var(--c4);background:var(--card);color:var(--fg)}"
  ".@@dt svg{width:28px;height:28px;fill:none;stroke:currentColor;stroke-width:2.2;stroke-linejoin:round}"
  ".@@dh{display:flex;justify-content:space-between;align-items:center;padding:6px 20px 12px;border-bottom:2px solid var(--rule);font:800 16px var(--font-head)}"
  ".@@dh span{display:flex;align-items:center;gap:6px}.@@dh svg{width:24px;height:24px}"
  ".@@fl{width:34px;height:24px;border-radius:6px;border:2px solid var(--rule);display:flex;overflow:hidden}.@@fl i{flex:1}"
  ".@@d3{display:flex;align-items:center;justify-content:center;height:52px;border-radius:14px;background:var(--ac);color:var(--onac);font:800 16px var(--font-head);text-transform:uppercase;letter-spacing:.04em;box-shadow:0 4px 0 var(--line)}"
)
DUO_ICON = {
  "home": '<path d="M3 11 12 4l9 7v9H3z"/>', "ueben": '<path d="M2 12h20M5 8v8M8 6v12M16 6v12M19 8v8"/>',
  "liga": '<path d="M12 3l8 3v6c0 5-4 8-8 9-4-1-8-4-8-9V6z"/>', "quest": '<path d="M3 9h18v11H3zM3 9l2-5h14l2 5M10 12h4"/>',
  "profil": '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-5 15-5 16 0"/>',
}
def duotabs(on):
    return '<nav class="@@dt">' + "".join(
        f'<span class="{"on" if on == k else ""}"><svg viewBox="0 0 24 24">{v}</svg></span>' for k, v in DUO_ICON.items()) + '</nav>'
DUOHEAD = ('<div class="@@dh"><span class="@@fl"><i style="background:var(--c2)"></i><i style="background:var(--c5)"></i><i style="background:var(--c3)"></i></span>'
           '<span style="color:var(--ac2)"><svg viewBox="0 0 24 24"><path fill="currentColor" d="M12 2c4 5 7 8 7 12a7 7 0 0 1-14 0c0-3 2-5 3-8 1 2 2 3 4 2z"/></svg>12</span>'
           '<span style="color:var(--c4)"><svg viewBox="0 0 24 24"><path fill="currentColor" d="M6 4h12l4 6-10 11L2 10z"/></svg>450</span>'
           '<span style="color:var(--ac)"><svg viewBox="0 0 24 24"><path fill="currentColor" d="M13 2 4 14h7l-1 8 9-12h-7z"/></svg>25</span></div>')

# Stilisierte eigene Fotos (keine Bilder von außen): Küche und Bar.
def kueche(h=240, extra=""):
    return (f'<svg viewBox="0 0 390 240" width="390" height="{h}" preserveAspectRatio="xMidYMid slice" style="display:block{extra}">'
            '<rect width="390" height="240" class="@@k1"/><rect x="250" y="22" width="110" height="88" class="@@k3"/>'
            '<path d="M305 22v88M250 66h110" class="@@ks" style="stroke-width:3"/><rect y="152" width="390" height="88" class="@@k2"/>'
            '<path d="M58 108h52v30q0 14-14 14H72q-14 0-14-14z" class="@@k3"/><path d="M110 116q18 2 8 22h-8" class="@@ks"/>'
            '<ellipse cx="84" cy="153" rx="44" ry="6" class="@@k3"/><path d="M150 150l58-16" class="@@ks"/><ellipse cx="214" cy="132" rx="11" ry="6" class="@@k3"/>'
            '<rect x="282" y="104" width="38" height="48" class="@@k4"/><rect x="278" y="98" width="46" height="9" class="@@k3"/>'
            '<path d="M20 60h80M30 60v40M90 60v40" class="@@ks" style="stroke-width:3"/></svg>')
def bar(h=240, extra=""):
    return (f'<svg viewBox="0 0 390 240" width="390" height="{h}" preserveAspectRatio="xMidYMid slice" style="display:block{extra}">'
            '<rect width="390" height="240" class="@@k2"/><rect x="0" y="150" width="390" height="90" class="@@k1"/>'
            '<rect x="40" y="26" width="310" height="44" class="@@k3"/><text x="195" y="57" text-anchor="middle" class="@@k2" style="font:700 24px var(--font-head);letter-spacing:4px">BAR CENTRALE</text>'
            '<path d="M70 118h34v18q0 12-12 12h-10q-12 0-12-12z" class="@@k3"/><ellipse cx="87" cy="150" rx="28" ry="5" class="@@k3"/>'
            '<path d="M170 140q40-46 80 0q-40-14-80 0z" class="@@k4"/><path d="M290 70v80M330 70v80" class="@@ks" style="stroke:var(--p3)"/>'
            '<rect x="280" y="96" width="60" height="18" class="@@k4"/></svg>')
