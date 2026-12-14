# Bildschirm-Entwürfe Heimtunnel: je Bildschirm 5 Varianten (1 = Nachzeichnung Marktführer, 2 = Empfehlung, 3–5 eigene).
# Jede Variante ist statisches HTML (390x844, kein Script). Farben/Schriften/Radien nur über CSS-Variablen der Grundstile.
import re

BASE = ("&{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:15px/1.35 var(--font);text-align:left}"
        "*{box-sizing:border-box;margin:0;padding:0}"
        ".h{font-family:var(--font-head)}.m{color:var(--mute)}.mo{font-family:var(--font-mono)}.w{color:var(--warn)}.a{color:var(--ac)}"
        ".k{font-size:11px;letter-spacing:.12em;text-transform:uppercase;font-weight:700}"
        ".sb{height:44px;padding:15px 26px 0;font-size:14px;font-weight:700;display:flex;justify-content:space-between}")

# Eigene Menüleiste: eine Linie mit vier Haltestellen
OT = (".tb{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:1px solid var(--hair)}"
      ".tb i{position:absolute;left:58px;right:58px;top:23px;height:var(--stroke);border-radius:9px;background:var(--line)}"
      ".tb div{display:flex;justify-content:space-between;padding:0 20px;position:relative}"
      ".tb b{width:76px;text-align:center;font-size:12px;font-weight:700;color:var(--mute);padding-top:50px;position:relative}"
      ".tb b:before{content:'';position:absolute;top:16px;left:28px;width:20px;height:20px;border-radius:50%;background:var(--bg);border:4px solid var(--line)}"
      ".tb .on{color:var(--fg)}.tb .on:before{background:var(--ac);border-color:var(--ac);box-shadow:0 0 0 4px var(--bg),0 0 0 6px var(--ac)}")
OT_NAMES = ["Strecke", "Zuhause", "Tagebuch", "Ich"]

# Menüleiste wie beim Marktführer: Symbol-Kästchen + Name, vier Reiter
FT = (".ft{position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:1px solid var(--hair);display:flex;padding-top:10px}"
      ".ft b{flex:1;text-align:center;font-size:10px;font-weight:500;color:var(--mute)}"
      ".ft b:before{content:'';display:block;width:22px;height:22px;margin:0 auto 4px;border:2px solid currentColor;border-radius:7px}"
      ".ft .on{color:var(--ac)}")
FT_NAMES = ["Start", "Geräte", "Schutz", "Profil"]


def scope(css, X):
    out = []
    for chunk in css.split("}"):
        if "{" not in chunk:
            continue
        sel, rule = chunk.split("{", 1)
        sels = []
        for s in sel.split(","):
            s = s.strip()
            sels.append("." + X if s == "&" else (("." + X + s[1:]) if s.startswith("&") else "." + X + " " + s))
        out.append(",".join(sels) + "{" + rule + "}")
    return "".join(out)


def page(X, css, body, tab=None, mf=False):
    t = ""
    if tab:
        css += FT if mf else OT
        if mf:
            t = "<nav class=ft>" + "".join("<b%s>%s</b>" % (" class=on" if n == tab else "", n) for n in FT_NAMES) + "</nav>"
        else:
            t = "<nav class=tb><i></i><div>" + "".join("<b%s>%s</b>" % (" class=on" if n == tab else "", n) for n in OT_NAMES) + "</div></nav>"
    sb = "<div class=sb><span>9:41</span><span>●●●&nbsp;▮</span></div>"
    return '<div class="%s"><style>%s</style>%s%s%s</div>' % (X, scope(BASE + css, X), sb, body, t)


def V(name, text, marke, X, css, body, tab=None, mf=False):
    return dict(name=name, text=text, marke=marke, html=page(X, css, body, tab, mf))


# kleine Bausteine -----------------------------------------------------------
GO = (".go{position:absolute;left:16px;right:16px;bottom:100px;height:64px;background:var(--ac);color:var(--on-ac);border-radius:var(--radius);"
      "display:flex;align-items:center;justify-content:space-between;padding:0 20px;font:800 21px var(--font-head)}.go small{font:600 13px var(--font)}")


def go(t, s=""):
    return "<div class=go><span>%s</span><small>%s</small></div>" % (t, s)


def strecke(w=350, prot=False, labels=True):
    # waagrechte Strecke Handy · WLAN · Zuhause
    x1, x2, x3 = 14, w // 2, w - 14
    seg1 = ('<line x1=%d y1=34 x2=%d y2=34 style="stroke:var(--ac);stroke-width:var(--stroke);stroke-linecap:round"/>' % (x1, x2)) if prot else \
           ('<line x1=%d y1=34 x2=%d y2=34 style="stroke:var(--warn);stroke-width:var(--stroke);stroke-dasharray:2 12;stroke-linecap:round"/>' % (x1, x2))
    seg2 = ('<line x1=%d y1=34 x2=%d y2=34 style="stroke:var(--ac);stroke-width:var(--stroke);stroke-linecap:round"/>' % (x2, x3)) if prot else \
           ('<line x1=%d y1=34 x2=%d y2=34 style="stroke:var(--hair);stroke-width:2"/>' % (x2, x3))
    st = "".join('<circle cx=%d cy=34 r=11 style="fill:var(--bg);stroke:var(--line);stroke-width:4"/>' % x for x in (x1, x2)) + \
        '<circle cx=%d cy=34 r=12 style="fill:var(--ac);stroke:var(--ac);stroke-width:2"/><circle cx=%d cy=34 r=5 style="fill:var(--bg)"/>' % (x3, x3)
    t = ""
    if labels:
        t = ('<text x=%d y=16 text-anchor=middle style="fill:var(--warn);font:700 11px var(--font)">%s</text>' % ((x1 + x2) // 2, "geschützt" if prot else "ungeschützt") +
             '<text x=%d y=16 text-anchor=middle style="fill:var(--mute);font:600 11px var(--font)">%s</text>' % ((x2 + x3) // 2, "Tunnel aktiv" if prot else "Tunnel aus") +
             '<text x=%d y=68 style="fill:var(--fg);font:700 13px var(--font)">Dieses iPhone</text>' % (x1 - 10) +
             '<text x=%d y=68 text-anchor=middle style="fill:var(--fg);font:700 13px var(--font)">Café-WLAN</text>' % x2 +
             '<text x=%d y=68 text-anchor=end style="fill:var(--fg);font:700 13px var(--font)">Zuhause</text>' % (x3 + 10) +
             '<text x=%d y=86 style="fill:var(--mute);font:12px var(--font)">iPhone 15</text>' % (x1 - 10) +
             '<text x=%d y=86 text-anchor=middle style="fill:var(--mute);font:12px var(--font)">offen, kein Kennwort</text>' % x2 +
             '<text x=%d y=86 text-anchor=end style="fill:var(--mute);font:12px var(--font)">FRITZ!Box 7590</text>' % (x3 + 10))
        if prot:
            t = t.replace('fill:var(--warn);font:700 11px', 'fill:var(--ac);font:700 11px')
    return '<svg width=%d height=94 style="display:block;overflow:visible">%s%s%s%s</svg>' % (w, seg1, seg2, st, t)


S = {}

# =========================================================================== START
S["Start"] = [
    V("So macht es der Marktführer: Zustand, Schnell-verbinden, Länder-Blatt",
      "Nachzeichnung: Zustand „Nicht geschützt“ oben, Karte mit Punkten, großer runder Knopf „Schnell verbinden“, hochziehbares Blatt mit Länderliste, vier Reiter.",
      "marktfuehrer", "s1v1",
      ".top{display:flex;justify-content:space-between;align-items:center;padding:6px 20px 0}.av{width:34px;height:34px;border-radius:50%;border:2px solid var(--hair)}"
      ".st{text-align:center;margin-top:18px}.st b{display:block;font-size:24px;color:var(--warn)}.st span{font-size:14px;color:var(--mute)}"
      ".map{margin:18px 20px 0;height:200px;border-radius:18px;background:var(--card);position:relative}.map i{position:absolute;width:10px;height:10px;border-radius:50%;background:var(--mute)}"
      ".qc{margin:20px 46px 0;height:54px;border-radius:28px;background:var(--ac);color:var(--on-ac);text-align:center;line-height:54px;font-weight:700;font-size:17px}"
      ".sh{position:absolute;left:0;right:0;bottom:84px;height:246px;background:var(--card);border-radius:22px 22px 0 0;padding:8px 18px 0;border-top:1px solid var(--hair)}"
      ".sh>i{display:block;width:40px;height:5px;border-radius:3px;background:var(--hair);margin:0 auto 12px}"
      ".se{height:38px;border-radius:12px;background:var(--bg);padding:9px 14px;color:var(--mute);font-size:14px}"
      ".tg{display:flex;gap:18px;font-size:14px;font-weight:700;margin:12px 0 4px}.tg span{color:var(--mute);font-weight:500}"
      ".r{display:flex;align-items:center;gap:12px;padding:9px 0;border-bottom:1px solid var(--hair);font-size:15px}.r i{width:26px;height:26px;border-radius:50%;background:var(--hair)}.r em{margin-left:auto;font-style:normal;color:var(--mute)}",
      '<div class=top><div class=av></div><b>Startseite</b><span class=m>⚙</span></div>'
      '<div class=st><b>Nicht geschützt</b><span>Verbinden Sie sich, um Ihre Daten zu schützen</span></div>'
      '<div class=map><i style="left:60px;top:70px"></i><i style="left:170px;top:52px"></i><i style="left:205px;top:110px"></i><i style="left:300px;top:80px"></i><i style="left:120px;top:150px"></i></div>'
      '<div class=qc>Schnell verbinden</div>'
      '<div class=sh><i></i><div class=se>Land oder Stadt suchen</div><div class=tg>Länder<span>Spezialserver</span></div>'
      '<div class=r><i></i>Deutschland<em>›</em></div><div class=r><i></i>Österreich<em>›</em></div><div class=r><i></i>Schweiz<em>›</em></div></div>',
      tab="Start", mf=True),

    V("Strecke mit WLAN-Zeugnis",
      "Statt Knopf-Kreis und Länder-Blatt: die Strecke iPhone · WLAN · Zuhause als Linie, darunter das WLAN-Zeugnis in drei Sätzen und ein breiter Knopf unten „Nach Hause tunneln“ mit festem Ziel.",
      "empfehlung", "s1v2",
      ".hd{padding:8px 22px 0}.hd h1{font:800 36px/1.02 var(--font-head);margin:6px 0 8px;letter-spacing:-.01em}.hd p{font-size:16px;max-width:330px}"
      ".sv{margin:22px 20px 0}"
      ".zg{margin:22px 22px 0;border-top:2px solid var(--line)}.zg .k{display:flex;justify-content:space-between;padding:8px 0 2px}"
      ".zr{display:grid;grid-template-columns:118px 1fr;gap:10px;padding:10px 0;border-bottom:1px solid var(--hair);font-size:15px}"
      ".zr b{font-size:13px;color:var(--mute);font-weight:600;padding-top:1px}.zr em{font-style:normal;font-weight:800}"
      ".au{margin:14px 22px 0;font-size:13px;color:var(--mute)}.au b{color:var(--fg)}.zl{position:absolute;left:22px;right:22px;bottom:176px;display:flex;justify-content:space-between;font-size:13px;color:var(--mute)}.zl b{color:var(--fg)}" + GO,
      '<div class=hd><div class="k m">Unterwegs · Wien 6., 14:32</div><h1 class=h>Café am Naschmarkt</h1>'
      '<p>Offenes WLAN ohne Kennwort. Was Sie hier senden, ist gerade <b class=w>ungeschützt</b>.</p></div>'
      '<div class=sv>' + strecke() + '</div>'
      '<div class=zg><div class=k><span>WLAN-Zeugnis</span><span class=m>alle Punkte ›</span></div>'
      '<div class=zr><b>Verschlüsselt?</b><span><em class=w>Nein.</em> Andere im Café können mitlesen.</span></div>'
      '<div class=zr><b>Anmeldeseite?</b><span><em>Keine.</em> Der Tunnel kann sofort starten.</span></div>'
      '<div class=zr><b>Zuhause erreichbar?</b><span><em>Ja,</em> Ihre FRITZ!Box antwortet in 32 ms.</span></div></div>'
      '<p class=au><b>Auto-Schutz an:</b> In fremden WLANs startet der Tunnel künftig von selbst.</p>'
      '<div class=zl><span>Ziel: <b>FRITZ!Box 7590 · Wien 7.</b></span><span>ändern</span></div>'
      + go("Nach Hause tunneln", "1 Tipp →"),
      tab="Strecke"),

    V("Abfahrtstafel der Zuhause",
      "Statt eines Schnell-Knopfs stehen alle Zuhause wie Abfahrten untereinander, jede Zeile startet den Tunnel; das WLAN-Zeugnis steht als Laufzeile oben.",
      "", "s1v3",
      ".wl{margin:6px 16px 0;padding:12px 14px;border:2px solid var(--warn);border-radius:var(--radius)}.wl b{font-size:17px}.wl p{font-size:13px;margin-top:4px}"
      ".bd{margin:22px 16px 0}.bh{display:grid;grid-template-columns:1fr 70px 64px;font-size:11px;letter-spacing:.1em;text-transform:uppercase;color:var(--mute);padding-bottom:6px;border-bottom:2px solid var(--line)}"
      ".br{display:grid;grid-template-columns:1fr 70px 64px;align-items:center;padding:14px 0;border-bottom:1px solid var(--hair)}"
      ".br b{font:700 19px var(--font-head);display:block}.br small{font-size:12px;color:var(--mute)}.br .mo{font-size:14px}"
      ".br u{text-decoration:none;text-align:center;background:var(--ac);color:var(--on-ac);border-radius:var(--radius);padding:9px 0;font-weight:800;font-size:14px}"
      ".br s{text-decoration:none;text-align:center;font-size:12px;color:var(--warn);font-weight:700}"
      ".au{position:absolute;left:16px;right:16px;bottom:104px;font-size:14px;border-top:2px solid var(--line);padding-top:10px}",
      '<div class=wl><b>Café am Naschmarkt · offen</b><p>kein Kennwort · keine Anmeldeseite · Zuhause erreichbar</p></div>'
      '<div class=bd><div class=bh><span>Ziel</span><span>Antwort</span><span></span></div>'
      '<div class=br><div><b class=h>Zuhause Wien 7.</b><small>FRITZ!Box 7590 · WireGuard</small></div><span class=mo>32 ms</span><u>Los</u></div>'
      '<div class=br><div><b class=h>Ferienwohnung Grado</b><small>FRITZ!Box 6660 · IPSec</small></div><span class=mo>61 ms</span><u>Los</u></div>'
      '<div class=br><div><b class=h>Büro Neubaugasse</b><small>Raspberry Pi · WireGuard</small></div><span class="mo m">–</span><s>nicht<br>erreichbar</s></div></div>'
      '<div class=au><b>Auto-Schutz an.</b> <span class=m>In fremden WLANs startet der Tunnel zu „Wien 7.“ von selbst.</span></div>',
      tab="Strecke"),

    V("Ein Satz und Wisch-Schieber",
      "Statt Knopf in der Mitte: der Zustand als großer Satz, die Strecke klein darüber und ein breiter Schieber unten, der den Tunnel mit einer Wischbewegung startet.",
      "", "s1v4",
      ".tp{padding:10px 22px 0}.big{font:800 42px/1.02 var(--font-head);margin:22px 22px 0;letter-spacing:-.015em}.big em{font-style:normal;color:var(--warn)}"
      ".zz{margin:26px 22px 0;display:flex;flex-direction:column;gap:8px;font-size:16px}.zz span{display:flex;gap:10px}.zz i{font-style:normal;font-weight:800;width:56px}"
      ".sl{position:absolute;left:16px;right:16px;bottom:104px;height:70px;border:2px solid var(--line);border-radius:var(--radius);display:flex;align-items:center;padding:6px}"
      ".sl i{width:84px;height:54px;background:var(--ac);border-radius:var(--radius);color:var(--on-ac);font:800 26px/54px var(--font-head);text-align:center;font-style:normal}"
      ".sl b{flex:1;text-align:center;font-size:17px}.dst{position:absolute;left:22px;bottom:190px;font-size:13px;color:var(--mute)}",
      '<div class=tp>' + strecke(346, labels=False) + '</div>'
      '<div class=big>Offenes WLAN.<br>Ihr Verkehr geht <em>ungeschützt</em> durchs Café.</div>'
      '<div class=zz><span><i class=w>nein</i>Kennwort / Verschlüsselung</span><span><i>keine</i>Anmeldeseite</span><span><i class=a>ja</i>FRITZ!Box Wien 7. erreichbar</span></div>'
      '<div class=dst>Ziel: Zuhause Wien 7. · WireGuard</div>'
      '<div class=sl><i>→</i><b>Nach Hause wischen</b></div>',
      tab="Strecke"),

    V("Senkrechter Linienplan",
      "Statt Karte und Blatt verläuft die Strecke von oben nach unten wie ein Linienplan: jede Haltestelle trägt ihren Prüfsatz, der Knopf schließt die Linie unten ab.",
      "", "s1v5",
      ".ln{position:relative;margin:16px 22px 0;padding-left:46px}.ln:before{content:'';position:absolute;left:13px;top:14px;height:452px;width:var(--stroke);background:var(--hair)}"
      ".ln .p1:before{content:'';position:absolute;left:13px;top:14px;height:150px;width:var(--stroke);background:repeating-linear-gradient(var(--warn) 0 8px,transparent 8px 16px)}"
      ".s{position:relative;height:150px}.s:after{content:'';position:absolute;left:-43px;top:2px;width:24px;height:24px;border-radius:50%;border:4px solid var(--line);background:var(--bg)}"
      ".s.z:after{background:var(--ac);border-color:var(--ac)}.s b{font:700 22px/1.1 var(--font-head);display:block}.s p{font-size:14px;margin-top:6px;max-width:270px}"
      ".s .k{margin-bottom:4px}" + GO,
      '<div class=ln><div class=p1></div>'
      '<div class=s><div class="k m">Start</div><b class=h>Dieses iPhone</b><p class=m>iOS 18.2 · Auto-Schutz an</p></div>'
      '<div class=s><div class="k w">ungeschützt</div><b class=h>Hotel Kärntnerhof – Gäste</b><p>Offenes WLAN mit Anmeldeseite. Erst anmelden, dann startet der Tunnel von selbst.</p></div>'
      '<div class=s><div class="k m">Tunnel aus</div><b class=h>Internet</b><p class=m>MyFRITZ!-Adresse gefunden</p></div>'
      '<div class="s z" style="height:60px"><div class="k a">Ziel</div><b class=h>Zuhause Wien 7.</b></div></div>'
      + go("Anmelden und tunneln", "2 Tipps →"),
      tab="Strecke"),
]

# =========================================================================== WLAN-PRÜFUNG
S["WLAN"] = [
    V("So macht es der Marktführer: Bedrohungsschutz mit Kacheln",
      "Nachzeichnung: der Marktführer hat keine WLAN-Prüfung; am nächsten kommt „Bedrohungsschutz“: Status-Karte mit Schalter, Hinweis „Ungesichertes WLAN“, 2×2-Kacheln mit Zählern.",
      "marktfuehrer", "s2v1",
      ".t{padding:8px 20px 0;font-size:28px;font-weight:700}"
      ".cd{margin:16px 20px 0;border-radius:18px;background:var(--card);padding:20px;text-align:center}.cd i{display:block;width:84px;height:84px;border-radius:50%;border:6px solid var(--hair);margin:0 auto 12px}"
      ".cd b{font-size:18px}.cd p{font-size:14px;color:var(--mute);margin-top:4px}.sw{display:inline-block;width:52px;height:30px;border-radius:16px;background:var(--hair);margin-top:12px}"
      ".bn{margin:14px 20px 0;border-radius:14px;background:var(--warn);color:var(--on-ac);padding:12px 16px;font-size:14px;font-weight:600}"
      ".gr{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin:14px 20px 0}.gr div{border-radius:16px;background:var(--card);padding:14px}.gr b{font-size:26px;display:block}.gr span{font-size:12px;color:var(--mute)}",
      '<div class=t>Bedrohungsschutz</div><div class=cd><i></i><b>Bedrohungsschutz ist aus</b><p>Blockiert Werbung, Tracker und Schadseiten</p><span class=sw></span></div>'
      '<div class=bn>Ungesichertes WLAN erkannt · Jetzt verbinden</div>'
      '<div class=gr><div><b>0</b><span>Tracker blockiert</span></div><div><b>0</b><span>Werbung blockiert</span></div><div><b>0</b><span>Schadseiten</span></div><div><b>0</b><span>Dateien geprüft</span></div></div>',
      tab="Schutz", mf=True),

    V("Zeugnis Zeile für Zeile mit Urteil",
      "Statt Schalter und Zähl-Kacheln: ein Urteil in einem Satz, darunter vier Prüfpunkte als Zeilen mit Farbstrich und Erklärung, Knopf „Nach Hause tunneln“ unten.",
      "empfehlung", "s2v2",
      ".hd{padding:6px 22px 0}.hd .n{font-size:15px;font-weight:700;margin-top:4px}.hd .n span{font-weight:400;color:var(--mute)}"
      ".ur{font:800 32px/1.05 var(--font-head);margin:14px 0 0;display:inline;background:linear-gradient(transparent 70%,var(--ac2) 70%)}"
      ".ls{margin:24px 22px 0;border-top:2px solid var(--line)}.r{display:grid;grid-template-columns:6px 1fr;gap:14px;padding:12px 0;border-bottom:1px solid var(--hair)}"
      ".r i{border-radius:3px;background:var(--ac)}.r i.x{background:var(--warn)}.r i.n{background:var(--hair)}.r .k{color:var(--mute)}.r b{display:block;font-size:17px;margin-top:2px}.r p{font-size:13px;color:var(--mute);margin-top:2px}"
      ".vt{position:absolute;left:22px;right:22px;bottom:178px;font-size:14px;display:flex;justify-content:space-between}.vt span{color:var(--mute)}" + GO,
      '<div class=hd><div class="k m">WLAN-Zeugnis · geprüft 14:32</div><div class=n>Café am Naschmarkt <span>· 2,4 GHz · Signal gut</span></div>'
      '<div style="margin-top:14px"><span class="ur h">Nur mit Tunnel benutzen.</span></div></div>'
      '<div class=ls>'
      '<div class=r><i class=x></i><div><div class=k>Verschlüsselung</div><b>Keine.</b><p>Das WLAN hat kein Kennwort. Jeder in Reichweite kann unverschlüsselten Verkehr sehen.</p></div></div>'
      '<div class=r><i></i><div><div class=k>Anmeldeseite</div><b>Keine gefunden.</b><p>Der Tunnel kann sofort starten.</p></div></div>'
      '<div class=r><i></i><div><div class=k>Zuhause</div><b>Erreichbar.</b><p>FRITZ!Box 7590 antwortet über MyFRITZ! in 32 ms.</p></div></div>'
      '<div class=r><i class=n></i><div><div class=k>Schon einmal hier?</div><b>3× seit November.</b><p>Zuletzt am 9. Dezember, jedes Mal geschützt.</p></div></div></div>'
      '<div class=vt><b>Als vertraut merken?</b><span>nur für eigene WLANs</span></div>'
      + go("Nach Hause tunneln", "Wien 7. →"),
      tab="Strecke"),

    V("Dreiteiliger Ampelstreifen",
      "Statt Schutzkarte ein waagrechter Streifen unsicher · mit Tunnel gut · sicher mit Zeiger, darunter die Gründe als kurze Liste.",
      "", "s2v3",
      ".hd{padding:10px 22px 0}.hd b{font:700 24px var(--font-head)}"
      ".am{display:flex;margin:26px 22px 0;height:16px;gap:4px}.am i{flex:1;background:var(--hair);border-radius:var(--radius)}.am i:first-child{background:var(--warn)}"
      ".al{display:flex;justify-content:space-between;margin:8px 22px 0;font-size:12px;color:var(--mute)}.al b{color:var(--warn)}"
      ".pt{margin:6px 0 0 50px;width:0;height:0;border:9px solid transparent;border-bottom-color:var(--fg)}"
      ".wd{font:800 48px/1 var(--font-head);margin:18px 22px 0;color:var(--warn)}"
      ".gd{margin:24px 22px 0;font-size:16px}.gd p{padding:12px 0;border-top:1px solid var(--hair)}.gd b{display:inline-block;width:110px}" + GO,
      '<div class=hd><div class="k m">Jetzt verbunden mit</div><b>Café am Naschmarkt</b></div>'
      '<div class=am><i></i><i></i><i></i></div><div class=al><b>unsicher</b><span>mit Tunnel gut</span><span>sicher</span></div>'
      '<div class=wd>Unsicher.</div>'
      '<div class=gd><p><b>Kennwort</b>keines – offen für alle</p><p><b>Anmeldung</b>nicht nötig</p><p><b>Zuhause</b>erreichbar (32 ms)</p><p><b>Empfehlung</b>Tunnel einschalten</p></div>'
      + go("Tunnel einschalten", "→"),
      tab="Strecke"),

    V("Gegenüberstellung: hier und zu Hause",
      "Statt Kacheln eine Tabelle mit zwei Spalten: das fremde WLAN neben dem eigenen Zuhause-WLAN, damit der Unterschied ohne Fachwort sichtbar wird.",
      "", "s2v4",
      ".t{font:800 30px/1.05 var(--font-head);padding:10px 22px 0}.t+p{padding:8px 22px 0;font-size:15px;color:var(--mute)}"
      ".tb2{margin:24px 16px 0;display:grid;grid-template-columns:96px 1fr 1fr;font-size:14px}.tb2>*{padding:12px 8px;border-bottom:1px solid var(--hair)}"
      ".tb2 .c{font-weight:800;font-size:15px;border-bottom:2px solid var(--line)}.tb2 .l{color:var(--mute);font-size:13px}.tb2 .x{color:var(--warn);font-weight:700}" + GO,
      '<div class="t h">Hier ist es anders als zu Hause.</div><p>Was das Café-WLAN von Ihrem eigenen unterscheidet:</p>'
      '<div class=tb2><span class=c></span><span class=c>Café am Naschmarkt</span><span class=c>Zuhause-Wien-5G</span>'
      '<span class=l>Kennwort</span><span class=x>keines</span><span>ja (WPA3)</span>'
      '<span class=l>Wer sieht mit?</span><span class=x>alle im Café</span><span>niemand</span>'
      '<span class=l>Anmeldeseite</span><span>keine</span><span>–</span>'
      '<span class=l>Tunnel nötig?</span><span class=x>ja</span><span>nein, vertraut</span></div>'
      + go("Nach Hause tunneln", "→"),
      tab="Strecke"),

    V("Sonderfall Hotel-Anmeldeseite",
      "Eigener Ablauf für WLANs mit Anmeldeseite: nummerierte Schritte statt Schalter, damit der Tunnel nicht vor der Anmeldung hängen bleibt.",
      "", "s2v5",
      ".hd{padding:10px 22px 0}.hd h1{font:800 30px/1.05 var(--font-head);margin-top:6px}.hd p{margin-top:8px;font-size:15px}"
      ".st{margin:26px 22px 0;counter-reset:n}.st div{display:grid;grid-template-columns:40px 1fr;gap:10px;padding:14px 0;border-top:1px solid var(--hair)}"
      ".st div:before{counter-increment:n;content:counter(n);font:800 28px/1 var(--font-head);color:var(--ac)}.st b{display:block;font-size:16px}.st span{font-size:13px;color:var(--mute)}" + GO,
      '<div class=hd><div class="k w">Anmeldeseite gefunden</div><h1 class=h>Hotel Kärntnerhof – Gäste</h1><p>Dieses WLAN will zuerst Zimmernummer und Namen. Solange startet kein Tunnel.</p></div>'
      '<div class=st><div><span><b>Anmeldeseite öffnen</b><span>Zimmer 214, Nachname eingeben</span></span></div>'
      '<div><span><b>Zurück zu Heimtunnel</b><span>Wir prüfen das WLAN neu</span></span></div>'
      '<div><span><b>Tunnel startet von selbst</b><span>Ziel: Zuhause Wien 7.</span></span></div></div>'
      + go("Anmeldeseite öffnen", "Schritt 1 →"),
      tab="Strecke"),
]

# =========================================================================== MEINE ZUHAUSE
S["Zuhause"] = [
    V("So macht es der Marktführer: Länderliste mit Suche",
      "Nachzeichnung: aufgezogenes Blatt mit Suchfeld, Reiter Länder/Spezialserver, alphabetische Liste mit runden Flaggen-Platzhaltern und Pfeil.",
      "marktfuehrer", "s3v1",
      ".se{margin:6px 18px 0;height:40px;border-radius:12px;background:var(--card);padding:10px 14px;color:var(--mute);font-size:14px}"
      ".tg{display:flex;margin:12px 18px 0;border-radius:10px;background:var(--card);padding:3px}.tg span{flex:1;text-align:center;padding:7px 0;font-size:14px;color:var(--mute)}.tg .on{background:var(--bg);color:var(--fg);font-weight:700;border-radius:8px}"
      ".hl{margin:16px 18px 4px;font-size:13px;color:var(--mute)}"
      ".r{display:flex;align-items:center;gap:12px;margin:0 18px;padding:11px 0;border-bottom:1px solid var(--hair);font-size:16px}.r i{width:28px;height:28px;border-radius:50%;background:var(--hair)}.r em{margin-left:auto;font-style:normal;color:var(--mute)}",
      '<div class=se>Land oder Stadt suchen</div><div class=tg><span class=on>Länder</span><span>Spezialserver</span></div><div class=hl>Alle Länder</div>'
      + "".join('<div class=r><i></i>%s<em>⋯ ›</em></div>' % n for n in ["Albanien", "Argentinien", "Australien", "Belgien", "Brasilien", "Bulgarien", "Chile", "Dänemark", "Deutschland"]),
      tab="Start", mf=True),

    V("Liniennetz der Zuhause",
      "Statt einer alphabetischen Länderliste ein kleiner Linienplan: vom iPhone zweigt zu jedem eigenen Zuhause eine Linie ab, mit Router, Antwortzeit und was im Heimnetz erreichbar ist.",
      "empfehlung", "s3v2",
      ".hd{padding:8px 22px 0;display:flex;justify-content:space-between;align-items:flex-end}.hd h1{font:800 32px/1 var(--font-head)}.hd span{font-size:13px;color:var(--mute)}"
      ".net{position:relative;margin:22px 22px 0 22px;padding-left:44px}.net:before{content:'';position:absolute;left:12px;top:8px;bottom:58px;width:var(--stroke);border-radius:6px;background:var(--line)}"
      ".o{font-size:12px;color:var(--mute);margin-bottom:12px;position:relative}.o:before{content:'';position:absolute;left:-39px;top:-1px;width:20px;height:20px;border-radius:50%;background:var(--line)}"
      ".z{position:relative;padding:10px 0 16px;border-bottom:1px solid var(--hair)}.z:before{content:'';position:absolute;left:-32px;top:20px;width:26px;height:var(--stroke);background:var(--line)}"
      ".z:after{content:'';position:absolute;left:-10px;top:12px;width:22px;height:22px;border-radius:50%;background:var(--bg);border:5px solid var(--ac);box-sizing:border-box}"
      ".z.off:after{border-color:var(--warn)}.z b{font:700 21px/1.1 var(--font-head);display:block;padding-left:22px}.z .mo{font-size:12px;padding-left:22px;display:block;margin-top:4px;color:var(--mute)}"
      ".z p{font-size:13px;padding-left:22px;margin-top:6px}.z .tg{float:right;font-size:10px;letter-spacing:.1em;font-weight:800;border:1.5px solid var(--fg);border-radius:3px;padding:1px 5px;margin-top:4px}"
      ".nw{position:relative;margin-top:14px;padding-left:22px;font-weight:700;color:var(--ac)}.nw:before{content:'';position:absolute;left:-32px;top:9px;width:42px;border-top:var(--stroke) dashed var(--hair)}",
      '<div class=hd><h1 class=h>Meine Zuhause</h1><span>3 Ziele</span></div>'
      '<div class=net><div class=o>Dieses iPhone</div>'
      '<div class=z><span class=tg>STANDARD</span><b>Zuhause Wien 7.</b><span class=mo>FRITZ!Box 7590 · WireGuard · 32 ms</span><p>Im Heimnetz: NAS „Archiv“, Drucker im Flur, 2 Kameras</p></div>'
      '<div class=z><b>Ferienwohnung Grado</b><span class=mo>FRITZ!Box 6660 Cable · IPSec · 61 ms</span><p>Im Heimnetz: Fernseher, Heizungsregler</p></div>'
      '<div class="z off"><b>Büro Neubaugasse</b><span class=mo>Raspberry Pi · WireGuard</span><p class=w>Nicht erreichbar seit Samstag – Strom oder Internet im Büro prüfen.</p></div>'
      '<div class=nw>+ Zuhause hinzufügen</div></div>',
      tab="Zuhause"),

    V("Fahrplan-Tabelle",
      "Statt Liste mit Flaggen eine dichte Tabelle wie ein Fahrplan: Name, Weg, Antwortzeit, letzte Nutzung je Zeile, Standard oben.",
      "", "s3v3",
      ".t{padding:10px 18px 0;font:800 30px var(--font-head)}"
      ".tb3{margin:18px 18px 0;font-size:14px}.tb3 div{display:grid;grid-template-columns:1fr 64px 76px;padding:13px 0;border-bottom:1px solid var(--hair);align-items:baseline}"
      ".tb3 .hh{font-size:11px;letter-spacing:.1em;text-transform:uppercase;color:var(--mute);border-bottom:2px solid var(--line);padding:6px 0}"
      ".tb3 b{font-size:16px}.tb3 small{display:block;color:var(--mute);font-size:12px}.ad{margin:22px 18px 0;border:2px dashed var(--hair);border-radius:var(--radius);padding:16px;text-align:center;font-weight:700}",
      '<div class=t>Zuhause</div><div class=tb3><div class=hh><span>Ziel</span><span>Antwort</span><span>zuletzt</span></div>'
      '<div><span><b>Wien 7. ★</b><small>FRITZ!Box 7590 · WireGuard</small></span><span class=mo>32 ms</span><span>heute 08:12</span></div>'
      '<div><span><b>Grado</b><small>FRITZ!Box 6660 · IPSec</small></span><span class=mo>61 ms</span><span>2. Aug.</span></div>'
      '<div><span><b>Büro</b><small>Raspberry Pi · WireGuard</small></span><span class="mo w">aus</span><span>Fr 17:40</span></div></div>'
      '<div class=ad>+ Neues Zuhause</div>',
      tab="Zuhause"),

    V("Türschilder",
      "Jedes Zuhause als eigenes Türschild mit Name, Adresse und Router, groß und mit Schrauben-Punkten; Antippen verbindet.",
      "", "s3v4",
      ".t{padding:10px 22px 0;font:800 30px var(--font-head)}"
      ".ds{margin:16px 22px 0;border:2px solid var(--line);border-radius:var(--radius);padding:16px 18px;position:relative}"
      ".ds:before,.ds:after{content:'';position:absolute;top:8px;width:6px;height:6px;border-radius:50%;background:var(--mute)}.ds:before{left:8px}.ds:after{right:8px}"
      ".ds b{font:800 24px/1.1 var(--font-head);display:block}.ds span{font-size:13px;color:var(--mute)}.ds em{display:block;font-style:normal;margin-top:8px;font-weight:700;color:var(--ac)}"
      ".ds.o{border-style:dashed}.ds.o em{color:var(--warn)}",
      '<div class=t>Meine Türen</div>'
      '<div class=ds><b>Wien 7., Kaiserstraße</b><span>FRITZ!Box 7590 · WireGuard</span><em>bereit · 32 ms</em></div>'
      '<div class=ds><b>Grado, Ferienwohnung</b><span>FRITZ!Box 6660 Cable · IPSec</span><em>bereit · 61 ms</em></div>'
      '<div class="ds o"><b>Büro Neubaugasse</b><span>Raspberry Pi · WireGuard</span><em>nicht erreichbar</em></div>'
      '<div class="ds o" style="text-align:center;color:var(--mute)">+ neue Tür einrichten</div>',
      tab="Zuhause"),

    V("Schlüsselbund",
      "Die Zuhause hängen als Schlüsselanhänger an einem Ring; der Standard-Schlüssel ist größer, Antippen verbindet.",
      "", "s3v5",
      ".t{padding:10px 22px 0;font:800 30px var(--font-head)}.ring{margin:18px auto 0;width:70px;height:70px;border-radius:50%;border:var(--stroke) solid var(--line)}"
      ".tags{display:flex;justify-content:center;gap:14px;margin-top:-8px}.tg{width:104px;border:2px solid var(--line);border-radius:var(--radius);padding:30px 10px 14px;position:relative;background:var(--card);font-size:12px}"
      ".tg:before{content:'';position:absolute;top:8px;left:42px;width:14px;height:14px;border-radius:50%;border:2px solid var(--line)}.tg b{display:block;font:700 17px/1.1 var(--font-head);margin-bottom:6px}"
      ".tg.big{width:130px;background:var(--ac);color:var(--on-ac);margin-top:-6px}.tg.off{transform:rotate(6deg);opacity:.75}"
      ".nt{margin:26px 22px 0;font-size:14px;color:var(--mute);border-top:1px solid var(--hair);padding-top:12px}",
      '<div class=t>Schlüsselbund</div><div class=ring></div>'
      '<div class=tags><div class=tg style="transform:rotate(-6deg)"><b>Grado</b>FRITZ!Box 6660<br>61 ms</div><div class="tg big"><b>Wien 7.</b>FRITZ!Box 7590<br>32 ms · Standard</div><div class="tg off"><b>Büro</b>Raspberry Pi<br>aus</div></div>'
      '<div class=nt>Schlüssel antippen = verbinden. Lange drücken = bearbeiten. Neuer Schlüssel über „+“ oben.</div>',
      tab="Zuhause"),
]

# =========================================================================== EINRICHTEN
S["Einrichten"] = [
    V("So macht es der Marktführer: Konto anlegen, dann iOS-Abfrage",
      "Nachzeichnung: Begrüßung mit Bildfläche, Knöpfe Registrieren/Anmelden (Konto Pflicht), danach die iOS-Abfrage „VPN-Konfiguration hinzufügen“.",
      "marktfuehrer", "s4v1",
      ".il{margin:20px 20px 0;height:280px;border-radius:24px;background:var(--card)}.t{text-align:center;font-size:28px;font-weight:700;margin-top:22px}.t+p{text-align:center;color:var(--mute);font-size:15px;margin:8px 40px 0}"
      ".b1,.b2{margin:12px 24px 0;height:52px;border-radius:26px;text-align:center;line-height:52px;font-weight:700}.b1{background:var(--ac);color:var(--on-ac);margin-top:26px}.b2{border:2px solid var(--hair)}"
      ".dm{position:absolute;inset:0;background:rgba(0,0,0,.45)}.al{position:absolute;left:58px;right:58px;top:320px;background:var(--card);border-radius:14px;text-align:center;font-size:14px;overflow:hidden}"
      ".al p{padding:16px 14px}.al div{display:flex;border-top:1px solid var(--hair)}.al span{flex:1;padding:11px 0;color:var(--ac)}.al span+span{border-left:1px solid var(--hair);font-weight:700}",
      '<div class=il></div><div class=t>Willkommen</div><p>Sicher surfen mit einem Tipp</p><div class=b1>Registrieren</div><div class=b2>Anmelden</div>'
      '<div class=dm></div><div class=al><p><b>„App“ möchte VPN-Konfigurationen hinzufügen</b><br>Alle Netzwerkaktivitäten können über VPN gefiltert werden.</p><div><span>Nicht erlauben</span><span>Erlauben</span></div></div>'),

    V("Geführte Strecke mit vier Halten",
      "Statt Konto: Einrichtung als Linie mit vier Haltestellen; der aktuelle Halt zeigt den genauen Menüweg in der FRITZ!Box als Kästchen, darunter Sucher für den QR-Code.",
      "empfehlung", "s4v2",
      ".hd{padding:8px 22px 0}.hd h1{font:800 28px/1.05 var(--font-head);margin-top:4px}"
      ".sp{position:relative;margin:20px 22px 0;padding-left:40px}.sp:before{content:'';position:absolute;left:10px;top:8px;bottom:8px;width:var(--stroke);background:var(--hair);border-radius:6px}"
      ".sp:after{content:'';position:absolute;left:10px;top:8px;height:52px;width:var(--stroke);background:var(--ac);border-radius:6px}"
      ".s{position:relative;padding:0 0 16px;font-size:14px;color:var(--mute)}.s:before{content:'';position:absolute;left:-38px;top:0;width:22px;height:22px;border-radius:50%;border:4px solid var(--hair);background:var(--bg);box-sizing:border-box}"
      ".s.ok:before{background:var(--ac);border-color:var(--ac)}.s.on{color:var(--fg)}.s.on:before{border-color:var(--ac);box-shadow:0 0 0 4px var(--bg),0 0 0 6px var(--ac)}.s b{display:block;font-size:16px;color:var(--fg)}"
      ".mp{display:flex;flex-wrap:wrap;gap:4px;margin:8px 0 4px;font-size:12px;font-weight:700}.mp span{border:1.5px solid var(--line);border-radius:3px;padding:3px 6px}.mp i{font-style:normal;color:var(--mute);padding-top:3px}"
      ".qr{margin:4px 22px 0 62px;height:170px;border-radius:var(--radius);background:var(--card);position:relative}.qr i{position:absolute;width:34px;height:34px;border:0 solid var(--ac)}"
      ".alt{position:absolute;left:22px;right:22px;bottom:178px;font-size:14px;text-align:center;color:var(--mute)}.alt b{color:var(--fg)}" + GO,
      '<div class=hd><div class="k m">Einrichten · Halt 2 von 4</div><h1 class=h>FRITZ!Box 7590 mit dem iPhone verbinden</h1></div>'
      '<div class=sp><div class="s ok"><b>fritz.box öffnen</b>am Computer im Heimnetz – erledigt</div>'
      '<div class="s on"><b>WireGuard-Zugang anlegen</b><div class=mp><span>Internet</span><i>›</i><span>Freigaben</span><i>›</i><span>VPN (WireGuard)</span><i>›</i><span>Verbindung hinzufügen</span></div>„Einzelgerät“ wählen, Name „iPhone Anna“.</div>'
      '<div class=s><b>QR-Code scannen</b>der am Computer angezeigt wird</div><div class=s><b>Probe-Verbindung</b>wir prüfen, ob Zuhause antwortet</div></div>'
      '<div class=qr><i style="left:14px;top:14px;border-width:4px 0 0 4px"></i><i style="right:14px;top:14px;border-width:4px 4px 0 0"></i><i style="left:14px;bottom:14px;border-width:0 0 4px 4px"></i><i style="right:14px;bottom:14px;border-width:0 4px 4px 0"></i></div>'
      '<div class=alt>Kein QR-Code? <b>IPSec-Daten eintippen</b></div>'
      + go("QR-Code scannen", "Halt 3 →")),

    V("Router zuerst wählen",
      "Erster Schritt fragt nach dem Router zu Hause, große Zeilen mit dem passenden Weg (WireGuard-QR, IPSec, Datei), ohne Konto.",
      "", "s4v3",
      ".hd{padding:10px 22px 0}.hd h1{font:800 30px/1.05 var(--font-head);margin-top:6px}"
      ".rw{margin:0 22px;padding:16px 0;border-bottom:1px solid var(--hair);display:grid;grid-template-columns:1fr 20px;align-items:center}.rw b{font-size:18px;display:block}.rw span{font-size:13px;color:var(--mute)}"
      ".rw:first-of-type{margin-top:22px;border-top:2px solid var(--line)}.rw em{font-style:normal;font-size:20px;color:var(--mute)}.rw .tg{display:inline-block;font-size:10px;font-weight:800;letter-spacing:.1em;color:var(--ac);margin-left:6px}",
      '<div class=hd><div class="k m">Einrichten · 1 von 3</div><h1 class=h>Welcher Router steht bei Ihnen zu Hause?</h1></div>'
      '<div class=rw><div><b>FRITZ!Box<span class=tg>EMPFOHLEN</span></b><span>QR-Code, ab FRITZ!OS 7.50 · ca. 3 Minuten</span></div><em>›</em></div>'
      '<div class=rw><div><b>Anderer Router</b><span>Speedport, Vodafone Station … · IPSec / IKEv2</span></div><em>›</em></div>'
      '<div class=rw><div><b>Eigener Server</b><span>WireGuard-Datei oder QR-Code</span></div><em>›</em></div>'
      '<div class=rw><div><b>Weiß ich nicht</b><span>So finden Sie es am Gerät heraus</span></div><em>›</em></div>'),

    V("Kamera zuerst",
      "Der Sucher füllt den Bildschirm, die Anleitung liegt als Streifen unten; für alle, die den QR-Code schon vor sich haben.",
      "", "s4v4",
      "&{background:var(--fg)}.sb{color:var(--bg)}.vf{position:absolute;left:55px;top:200px;width:280px;height:280px}.vf i{position:absolute;width:50px;height:50px;border:0 solid var(--ac2)}"
      ".tx{position:absolute;top:120px;left:0;right:0;text-align:center;color:var(--bg);font:700 20px var(--font-head)}"
      ".pn{position:absolute;left:0;right:0;bottom:0;height:270px;background:var(--bg);border-radius:var(--radius) var(--radius) 0 0;padding:20px 22px}"
      ".pn b{font:800 22px var(--font-head)}.pn ol{margin:12px 0 0 18px;font-size:14px;line-height:1.6}.pn .m{margin-top:14px;font-size:13px}",
      '<div class=tx>QR-Code der FRITZ!Box in den Rahmen halten</div><div class=vf><i style="left:0;top:0;border-width:5px 0 0 5px"></i><i style="right:0;top:0;border-width:5px 5px 0 0"></i><i style="left:0;bottom:0;border-width:0 0 5px 5px"></i><i style="right:0;bottom:0;border-width:0 5px 5px 0"></i></div>'
      '<div class=pn><b>Wo finde ich den QR-Code?</b><ol><li>fritz.box am Computer öffnen</li><li>Internet › Freigaben › VPN (WireGuard)</li><li>„Verbindung hinzufügen“ › Einzelgerät</li></ol><p class=m>Keinen Code? IPSec-Daten eintippen ›</p></div>'),

    V("IPSec-Formular mit Fundstellen",
      "Für Router ohne QR-Code: vier Felder, unter jedem steht, wo der Wert in der FRITZ!Box steht.",
      "", "s4v5",
      ".hd{padding:10px 22px 0}.hd h1{font:800 26px/1.1 var(--font-head);margin-top:6px}"
      ".f{margin:18px 22px 0}.f label{display:block;font-size:12px;font-weight:700;letter-spacing:.08em;text-transform:uppercase}"
      ".f div{margin-top:6px;border:2px solid var(--line);border-radius:var(--radius);padding:11px 12px;font-size:16px}.f p{font-size:12px;color:var(--mute);margin-top:4px}" + GO,
      '<div class=hd><div class="k m">IPSec · FRITZ!Box ohne WireGuard</div><h1 class=h>Zugangsdaten eintragen</h1></div>'
      '<div class=f><label>Server</label><div class=mo>x7k2abc9.myfritz.net</div><p>FRITZ!Box: Internet › MyFRITZ!-Konto › „Ihre MyFRITZ!-Adresse“</p></div>'
      '<div class=f><label>Konto</label><div>anna</div><p>System › FRITZ!Box-Benutzer › Ihr Benutzername</p></div>'
      '<div class=f><label>Kennwort</label><div>••••••••••</div><p>Kennwort dieses Benutzers</p></div>'
      '<div class=f><label>Gemeinsamer Schlüssel</label><div>••••••••••••••</div><p>Benutzer › VPN › „Shared Secret“</p></div>'
      + go("Speichern und prüfen", "→")),
]

# =========================================================================== TAGEBUCH
S["Tagebuch"] = [
    V("So macht es der Marktführer: Verbindungsdetails",
      "Nachzeichnung: Der Marktführer hat kein Tagebuch; am nächsten kommt die Verbindungsansicht mit Laufzeit, Server, Kacheln für Daten und einer Standard-Kurve.",
      "marktfuehrer", "s5v1",
      ".t{text-align:center;margin-top:14px}.t b{display:block;font-size:22px;color:var(--ac)}.t span{color:var(--mute);font-size:14px}"
      ".tm{text-align:center;font-size:44px;font-weight:700;margin-top:18px}.gr{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin:20px 20px 0}"
      ".gr div{border-radius:16px;background:var(--card);padding:14px}.gr b{font-size:22px;display:block}.gr span{font-size:12px;color:var(--mute)}"
      ".ch{margin:18px 20px 0;border-radius:16px;background:var(--card);padding:14px}.bt{margin:18px 40px 0;height:50px;border-radius:26px;border:2px solid var(--hair);text-align:center;line-height:48px;font-weight:700}",
      '<div class=t><b>Geschützt</b><span>Deutschland #847 · NordLynx</span></div><div class=tm>01:23:45</div>'
      '<div class=gr><div><b>184 MB</b><span>Empfangen</span></div><div><b>12 MB</b><span>Gesendet</span></div></div>'
      '<div class=ch><svg width=310 height=120><polyline points="0,90 40,70 80,80 120,40 160,55 200,30 240,50 280,20 310,35" style="fill:none;stroke:var(--ac);stroke-width:3"/></svg></div><div class=bt>Trennen</div>',
      tab="Profil", mf=True),

    V("Wochen-Tagesbänder und Fahrtenbuch",
      "Eigenes Diagramm: je Wochentag ein 24-Stunden-Band, geschützte Zeiten als dicke Linie, ungeschützte fremde WLANs als Warnstriche; darunter die Einträge von heute wie ein Fahrtenbuch.",
      "empfehlung", "s5v2",
      ".hd{padding:8px 22px 0}.hd h1{font:800 27px/1.08 var(--font-head);margin-top:4px}.hd h1 em{font-style:normal;color:var(--ac)}"
      ".wk{margin:18px 22px 0}.d{display:grid;grid-template-columns:28px 1fr;align-items:center;height:22px;font-size:12px;font-weight:700;color:var(--mute)}"
      ".d i{display:block;height:2px;background:var(--hair);position:relative}.d u,.d s{position:absolute;top:-2px;height:var(--stroke);border-radius:4px;background:var(--ac)}"
      ".d s{background:repeating-linear-gradient(90deg,var(--warn) 0 3px,transparent 3px 7px);border-radius:0}.ax{display:flex;justify-content:space-between;margin-left:28px;font-size:10px;color:var(--mute);margin-top:2px}"
      ".ls{margin:18px 22px 0;border-top:2px solid var(--line)}.e{display:grid;grid-template-columns:86px 1fr;gap:8px;padding:10px 0;border-bottom:1px solid var(--hair);font-size:14px}"
      ".e .mo{font-size:12px;padding-top:2px}.e b{display:block}.e span{font-size:12px;color:var(--mute)}"
      ".ft2{position:absolute;left:22px;right:22px;bottom:100px;font-size:12px;color:var(--mute);display:flex;justify-content:space-between}",
      '<div class=hd><div class="k m">Tagebuch · 8.–14. Dezember</div><h1 class=h>Diese Woche <em>11 von 12</em> fremden WLANs geschützt.</h1></div>'
      '<div class=wk>'
      + "".join('<div class=d>%s<i>%s</i></div>' % (d, b) for d, b in [
          ("Mo", '<u style="left:30%;width:6%"></u><u style="left:70%;width:5%"></u>'),
          ("Di", '<u style="left:31%;width:5%"></u>'),
          ("Mi", '<u style="left:30%;width:7%"></u><u style="left:52%;width:4%"></u><u style="left:71%;width:6%"></u>'),
          ("Do", '<s style="left:48%;width:3%"></s><u style="left:51%;width:5%"></u>'),
          ("Fr", '<u style="left:33%;width:30%"></u>'),
          ("Sa", ''),
          ("So", '<u style="left:34%;width:4%"></u><u style="left:50%;width:7%"></u>')])
      + '<div class=ax><span>0</span><span>6</span><span>12</span><span>18</span><span>24 Uhr</span></div></div>'
      '<div class=ls><div class="k m" style="padding-top:8px">Heute, Sonntag</div>'
      '<div class=e><span class=mo>14:32–</span><div><b>Café am Naschmarkt</b><span>offen · Auto-Schutz an · 42 MB</span></div></div>'
      '<div class=e><span class=mo>12:05–12:41</span><div><b>ÖBB Railjet</b><span>mit Anmeldeseite · geschützt · 184 MB</span></div></div>'
      '<div class=e><span class=mo>08:00–11:50</span><div><b>Zuhause-Wien-5G</b><span>vertraut · kein Tunnel nötig</span></div></div></div>'
      '<div class=ft2><span>Nur auf diesem iPhone gespeichert</span><span>Als Tabelle teilen ›</span></div>',
      tab="Tagebuch"),

    V("Monatskalender mit Punkten",
      "Statt Laufzeit-Uhr ein Monatsraster: je Tag ein Punkt (voll = geschützt, Ring = ungeschützt), Tag antippen zeigt die WLANs.",
      "", "s5v3",
      ".t{padding:10px 22px 0;font:800 28px var(--font-head)}.cal{display:grid;grid-template-columns:repeat(7,1fr);margin:18px 16px 0;row-gap:12px;text-align:center;font-size:13px}"
      ".cal .w{color:var(--mute);font-size:11px;font-weight:700}.cal i{display:block;width:10px;height:10px;border-radius:50%;margin:4px auto 0;background:var(--ac)}.cal i.o{background:none;border:2px solid var(--warn)}.cal i.n{background:none}"
      ".dy{margin:22px 22px 0;border-top:2px solid var(--line);padding-top:10px;font-size:14px}.dy p{padding:8px 0;border-bottom:1px solid var(--hair)}",
      '<div class=t>Dezember</div><div class=cal>' + "".join('<span class=w>%s</span>' % d for d in "MDMDFSS")
      + "".join('<span>%d<i class=%s></i></span>' % (n, ("o" if n in (4, 11) else ("n" if n % 6 == 0 else ""))) for n in range(1, 15))
      + '</div><div class=dy><b>Sonntag, 14.</b><p>Café am Naschmarkt · geschützt · 42 MB</p><p>ÖBB Railjet · geschützt · 184 MB</p></div>',
      tab="Tagebuch"),

    V("Große Zahl, dann Liste",
      "Eine große Zahl der geschützten Daten im Monat, darunter die letzten Orte als schlichte Liste mit Uhrzeit.",
      "", "s5v4",
      ".k1{padding:14px 22px 0}.n{font:800 88px/0.9 var(--font-head);margin:8px 22px 0;color:var(--ac)}.n small{font-size:28px;color:var(--fg)}.u{margin:8px 22px 0;font-size:15px}"
      ".ls{margin:26px 22px 0;border-top:2px solid var(--line)}.ls p{display:flex;justify-content:space-between;padding:12px 0;border-bottom:1px solid var(--hair);font-size:14px}.ls span{color:var(--mute)}",
      '<div class="k1 k m">Dezember bisher</div><div class=n>3,4<small> GB</small></div><div class=u>über Ihre eigene Leitung geschützt, in 23 fremden WLANs.</div>'
      '<div class=ls><p><b>Café am Naschmarkt</b><span>heute 14:32</span></p><p><b>ÖBB Railjet</b><span>heute 12:05</span></p><p><b>Hotel Kärntnerhof</b><span>Do 21:10</span></p><p><b>Flughafen Wien</b><span>Mo 06:40</span></p></div>',
      tab="Tagebuch"),

    V("Nach Orten gruppiert",
      "Statt Zeitachse nach Orten: wie oft dort, wie viel geschützt, ob es je ungeschützt war; gut, um vertraute WLANs zu erkennen.",
      "", "s5v5",
      ".t{padding:10px 22px 0;font:800 28px var(--font-head)}.o{margin:0 22px;padding:14px 0;border-bottom:1px solid var(--hair)}.o:first-of-type{margin-top:16px;border-top:2px solid var(--line)}"
      ".o b{font-size:17px}.o div{display:flex;gap:3px;margin-top:8px}.o i{width:14px;height:8px;background:var(--ac);border-radius:2px}.o i.x{background:var(--warn)}.o span{font-size:12px;color:var(--mute)}",
      '<div class=t>Orte</div>'
      '<div class=o><b>Café am Naschmarkt</b><div><i></i><i></i><i></i><i></i></div><span>4× · immer geschützt</span></div>'
      '<div class=o><b>ÖBB Railjet</b><div><i></i><i></i><i class=x></i><i></i><i></i><i></i></div><span>6× · 1× ungeschützt (Anmeldeseite)</span></div>'
      '<div class=o><b>Hotel Kärntnerhof</b><div><i></i><i></i></div><span>2× · immer geschützt</span></div>'
      '<div class=o><b>Büro Neubaugasse</b><div><i class=x></i><i class=x></i><i class=x></i></div><span>3× · nie geschützt – als vertraut merken?</span></div>',
      tab="Tagebuch"),
]

# =========================================================================== PROFIL
S["Profil"] = [
    V("So macht es der Marktführer: Konto und Einstellungsliste",
      "Nachzeichnung: Konto-Kopf mit E-Mail und Abo-Laufzeit, darunter Zeilen mit Symbol im Kreis: Auto-Verbinden, Kill Switch, Protokoll, Bedrohungsschutz, Hilfe, Abmelden.",
      "marktfuehrer", "s6v1",
      ".t{padding:8px 20px 0;font-size:28px;font-weight:700}.ac{margin:14px 20px 0;border-radius:16px;background:var(--card);padding:16px;display:flex;gap:12px;align-items:center}"
      ".ac i{width:44px;height:44px;border-radius:50%;background:var(--hair)}.ac span{font-size:13px;color:var(--mute)}"
      ".gp{margin:16px 20px 0;border-radius:16px;background:var(--card)}.r{display:flex;align-items:center;gap:12px;padding:13px 14px;border-bottom:1px solid var(--hair);font-size:15px}"
      ".r i{width:30px;height:30px;border-radius:50%;background:var(--ac)}.r em{margin-left:auto;font-style:normal;color:var(--mute)}",
      '<div class=t>Profil</div><div class=ac><i></i><div><b>a***@mail.at</b><br><span>Abo aktiv bis 14.12.2027</span></div></div>'
      '<div class=gp>' + "".join('<div class=r><i></i>%s<em>›</em></div>' % n for n in ["Automatisch verbinden", "Kill Switch", "VPN-Protokoll", "Bedrohungsschutz", "Benachrichtigungen"]) + '</div>'
      '<div class=gp>' + "".join('<div class=r><i></i>%s<em>›</em></div>' % n for n in ["Hilfe", "Abmelden"]) + '</div>',
      tab="Profil", mf=True),

    V("Regeln in Sätzen",
      "Statt Symbol-Zeilen und Konto: die Automatik steht als ganze Sätze mit Schalter, vertraute WLANs als Etiketten, Sprache als acht Kürzel, darunter „kein Konto, alles bleibt auf dem iPhone“.",
      "empfehlung", "s6v2",
      ".hd{padding:8px 22px 0}.hd h1{font:800 32px var(--font-head)}"
      ".sc{margin:16px 22px 0;border-top:2px solid var(--line);padding-top:8px}.sc>.k{color:var(--mute);margin-bottom:4px}"
      ".rl{display:grid;grid-template-columns:1fr 54px;gap:12px;align-items:center;padding:10px 0;border-bottom:1px solid var(--hair);font-size:15px}"
      ".sw{width:54px;height:30px;position:relative}.sw:before{content:'';position:absolute;left:4px;right:4px;top:12px;height:var(--stroke);border-radius:4px;background:var(--hair)}"
      ".sw:after{content:'';position:absolute;left:0;top:5px;width:20px;height:20px;border-radius:50%;background:var(--bg);border:4px solid var(--mute);box-sizing:border-box}"
      ".sw.on:before{background:var(--ac)}.sw.on:after{left:auto;right:0;border-color:var(--ac);background:var(--ac)}"
      ".tg{display:flex;flex-wrap:wrap;gap:6px;padding:10px 0}.tg span{border:1.5px solid var(--line);border-radius:var(--radius);padding:5px 9px;font-size:13px;font-weight:600}.tg .ad{border-style:dashed;color:var(--mute)}"
      ".lg{display:flex;gap:4px;padding:10px 0 4px}.lg span{flex:1;text-align:center;padding:7px 0;font-size:13px;font-weight:700;border:1.5px solid var(--hair);border-radius:var(--radius)}.lg .on{background:var(--fg);color:var(--bg);border-color:var(--fg)}"
      ".pl{display:flex;justify-content:space-between;font-size:14px;padding:10px 0}",
      '<div class=hd><h1 class=h>Ich</h1></div>'
      '<div class=sc><div class=k>Auto-Schutz</div>'
      '<div class=rl><span>Tunnel <b>von selbst starten</b>, sobald ich in einem WLAN bin, das nicht vertraut ist.</span><i class="sw on"></i></div>'
      '<div class=rl><span>Auch im <b>Mobilfunk</b> nach Hause tunneln.</span><i class=sw></i></div></div>'
      '<div class=sc><div class=k>Vertraute WLANs · kein Tunnel</div><div class=tg><span>Zuhause-Wien-5G</span><span>Büro Neubaugasse</span><span>Oma Linz</span><span class=ad>+ hinzufügen</span></div></div>'
      '<div class=sc><div class=k>Sprache · wie das iPhone (Deutsch)</div><div class=lg><span class=on>DE</span><span>EN</span><span>FR</span><span>ES</span><span>IT</span><span>PT</span><span>NL</span><span>PL</span></div></div>'
      '<div class=sc><div class=pl><span><b>Heimtunnel Plus</b> · einmal gekauft am 3.12.</span><span class=m>›</span></div>'
      '<div class=pl style="padding-top:0"><span class=m>Kein Konto. Alles bleibt auf diesem iPhone.</span><span class=m>Datenblatt ›</span></div></div>',
      tab="Ich"),

    V("DIP-Schalter wie am Gerät",
      "Die Einstellungen als Reihe kleiner Kipp-Schalter mit Nummer, wie hinten an einem Gerät; Erklärung je Schalter darunter.",
      "", "s6v3",
      ".t{padding:10px 22px 0;font:800 30px var(--font-head)}.dp{display:flex;gap:10px;margin:20px 22px 0;padding:14px;border:2px solid var(--line);border-radius:var(--radius)}"
      ".dp div{flex:1;text-align:center;font-size:11px;font-weight:700}.dp i{display:block;height:56px;border:2px solid var(--line);border-radius:3px;margin-bottom:6px;position:relative}"
      ".dp i:after{content:'';position:absolute;left:3px;right:3px;height:22px;top:3px;background:var(--ac);border-radius:2px}.dp i.off:after{top:auto;bottom:3px;background:var(--mute)}"
      ".ex{margin:16px 22px 0;font-size:14px}.ex p{padding:9px 0;border-bottom:1px solid var(--hair)}.ex b{display:inline-block;width:24px}",
      '<div class=t>Schalter</div><div class=dp><div><i></i>1</div><div><i class=off></i>2</div><div><i></i>3</div><div><i class=off></i>4</div></div>'
      '<div class=ex><p><b>1</b>Auto-Schutz in fremden WLANs – an</p><p><b>2</b>Auch im Mobilfunk – aus</p><p><b>3</b>Tagebuch führen – an</p><p><b>4</b>Hinweis bei offenem WLAN – aus</p></div>'
      '<div class=ex style="margin-top:22px"><p><b>›</b>Vertraute WLANs (3)</p><p><b>›</b>Sprache: wie das iPhone</p><p><b>›</b>Heimtunnel Plus</p></div>',
      tab="Ich"),

    V("Eine Frage statt vieler Schalter",
      "Die wichtigste Einstellung als Frage mit drei großen Antworten; alles andere kleiner darunter.",
      "", "s6v4",
      ".q{padding:12px 22px 0;font:800 28px/1.1 var(--font-head)}.op{margin:18px 22px 0}.op div{border:2px solid var(--hair);border-radius:var(--radius);padding:14px 16px;margin-bottom:10px}"
      ".op b{display:block;font-size:17px}.op span{font-size:13px;color:var(--mute)}.op .on{border-color:var(--ac);box-shadow:inset 6px 0 0 var(--ac)}"
      ".mn{margin:14px 22px 0;font-size:14px}.mn p{display:flex;justify-content:space-between;padding:10px 0;border-top:1px solid var(--hair)}.mn span{color:var(--mute)}",
      '<div class=q>Wann soll der Tunnel von selbst starten?</div>'
      '<div class=op><div class=on><b>In fremden WLANs</b><span>Café, Hotel, Zug – zu Hause und im Büro nicht</span></div><div><b>Immer</b><span>auch im Mobilfunk</span></div><div><b>Nie</b><span>nur wenn ich tippe</span></div></div>'
      '<div class=mn><p>Vertraute WLANs<span>3 ›</span></p><p>Sprache<span>wie das iPhone ›</span></p><p>Heimtunnel Plus<span>gekauft ›</span></p></div>',
      tab="Ich"),

    V("Zwei Spalten: Automatik und Daten",
      "Gegliedert in „Was passiert von selbst“ und „Was gespeichert wird“, jeweils mit Klartext statt Symbolen.",
      "", "s6v5",
      ".t{padding:10px 22px 0;font:800 30px var(--font-head)}.bx{margin:16px 22px 0}.bx h2{font:700 18px var(--font-head);border-bottom:2px solid var(--line);padding-bottom:6px}"
      ".bx p{display:flex;justify-content:space-between;padding:11px 0;border-bottom:1px solid var(--hair);font-size:14px}.bx b{color:var(--ac)}",
      '<div class=t>Einstellungen</div>'
      '<div class=bx><h2>Von selbst</h2><p>Tunnel in fremden WLANs<b>an</b></p><p>Tunnel im Mobilfunk<span>aus</span></p><p>Vertraute WLANs<span>3</span></p></div>'
      '<div class=bx><h2>Gespeichert auf diesem iPhone</h2><p>Tagebuch<span>34 Einträge</span></p><p>Zugangsdaten<span>im Schlüsselbund</span></p><p>Bei uns gespeichert<b>nichts</b></p></div>'
      '<div class=bx><h2>App</h2><p>Sprache<span>wie das iPhone</span></p><p>Heimtunnel Plus<span>gekauft</span></p></div>',
      tab="Ich"),
]

# =========================================================================== BEZAHLEN
S["Bezahlen"] = [
    V("So macht es der Marktführer: Abo-Pakete mit Rabatt",
      "Nachzeichnung: Pakete in Reitern, 1- oder 2-Jahres-Abo, großer Rabatt-Aufkleber, Monatspreis mit Sternchen, Geld-zurück-Hinweis, Knopf „Weiter“ (Beispielpreise).",
      "marktfuehrer", "s7v1",
      ".t{text-align:center;font-size:24px;font-weight:700;margin-top:12px}.tg{display:flex;margin:14px 20px 0;border-radius:12px;background:var(--card);padding:3px}"
      ".tg span{flex:1;text-align:center;padding:8px 0;font-size:14px;color:var(--mute)}.tg .on{background:var(--bg);color:var(--fg);font-weight:700;border-radius:10px}"
      ".pl{margin:14px 20px 0;border:2px solid var(--hair);border-radius:16px;padding:16px;position:relative}.pl.on{border-color:var(--ac)}"
      ".pl b{font-size:17px}.pl p{font-size:13px;color:var(--mute);margin-top:4px}.pl .pr{position:absolute;right:16px;top:16px;font-size:20px;font-weight:700}"
      ".pl .bd{position:absolute;right:16px;top:-12px;background:var(--warn);color:var(--on-ac);font-size:12px;font-weight:700;padding:3px 10px;border-radius:10px}"
      ".gz{text-align:center;font-size:13px;color:var(--mute);margin-top:16px}.bt{position:absolute;left:20px;right:20px;bottom:60px;height:54px;border-radius:28px;background:var(--ac);color:var(--on-ac);text-align:center;line-height:54px;font-weight:700}",
      '<div class=t>Wählen Sie Ihren Plan</div><div class=tg><span>Basis</span><span class=on>Plus</span><span>Komplett</span></div>'
      '<div class="pl on"><span class=bd>−70 %</span><b>2 Jahre</b><p>83,76 € für die ersten 2 Jahre*</p><span class=pr>3,49 €/Mon.</span></div>'
      '<div class=pl><b>1 Jahr</b><p>59,88 € für das erste Jahr*</p><span class=pr>4,99 €/Mon.</span></div>'
      '<div class=pl><b>1 Monat</b><p>12,99 € monatlich</p><span class=pr>12,99 €</span></div>'
      '<div class=gz>30-Tage-Geld-zurück-Garantie · *danach regulärer Preis</div><div class=bt>Weiter</div>'),

    V("Fahrkarte: einmal 9,99 €",
      "Statt Abo-Paketen eine einzige Fahrkarte mit Einmalpreis; links, was gratis bleibt, rechts, was Plus dazugibt, und drei ehrliche Sätze ohne Sternchen.",
      "empfehlung", "s7v2",
      ".hd{padding:8px 22px 0}.hd h1{font:800 30px/1.05 var(--font-head);margin-top:4px}"
      ".tk{margin:20px 16px 0;border:2px solid var(--line);border-radius:var(--radius);position:relative}.tk .tp{display:flex;justify-content:space-between;align-items:flex-end;padding:16px 18px 14px;border-bottom:2px dashed var(--line)}"
      ".tk .pr{font:800 54px/0.9 var(--font-head)}.tk .pr small{display:block;font:700 13px var(--font);margin-top:8px;color:var(--ac)}.tk .nm{text-align:right;font-size:13px}.tk .nm b{display:block;font:800 18px var(--font-head)}"
      ".tk:before,.tk:after{content:'';position:absolute;top:98px;width:18px;height:18px;border-radius:50%;background:var(--bg);border:2px solid var(--line)}.tk:before{left:-11px}.tk:after{right:-11px}"
      ".cl{display:grid;grid-template-columns:1fr 1fr;font-size:13px}.cl div{padding:12px 14px}.cl div+div{border-left:1px solid var(--hair)}.cl .k{margin-bottom:6px}.cl p{padding:3px 0}.cl div+div p:before{content:'+ ';color:var(--ac);font-weight:800}"
      ".ho{margin:16px 22px 0;font-size:14px}.ho p{padding:7px 0;border-bottom:1px solid var(--hair)}"
      ".sm{position:absolute;left:22px;right:22px;bottom:60px;display:flex;justify-content:space-between;font-size:13px;color:var(--mute)}"
      + GO + ".go{bottom:92px}",
      '<div class=hd><div class="k m">Heimtunnel Plus</div><h1 class=h>Ihr Zuhause als Schutz – einmal zahlen.</h1></div>'
      '<div class=tk><div class=tp><div class=pr>9,99 €<small>einmal · kein Abo</small></div><div class=nm><b>Plus</b>einmal kaufen,<br>für immer frei</div></div>'
      '<div class=cl><div><div class="k m">Bleibt gratis</div><p>1 Zuhause</p><p>Verbinden von Hand</p><p>WLAN-Zeugnis</p></div>'
      '<div><div class="k a">Plus gibt dazu</div><p>Auto-Schutz</p><p>mehrere Zuhause</p><p>Tagebuch</p><p>Widget</p></div></div></div>'
      '<div class=ho><p>Keine Probezeit, die später Geld kostet.</p><p>Keine Server von uns: Ihr Verkehr geht nur zu Ihrem Router.</p><p>Kein Konto, keine E-Mail.</p></div>'
      + go("Für 9,99 € kaufen", "einmal") + '<div class=sm><span>Kauf wiederherstellen</span><span>Gratis weiter ›</span></div>'),

    V("Vergleichstabelle Gratis | Plus",
      "Eine Tabelle mit Wörtern statt Haken: was in Gratis und in Plus geht; Preis groß darunter, Knopf unten.",
      "", "s7v3",
      ".t{padding:12px 22px 0;font:800 30px/1.05 var(--font-head)}.tb4{margin:20px 16px 0;display:grid;grid-template-columns:1fr 80px 80px;font-size:14px}"
      ".tb4>*{padding:11px 6px;border-bottom:1px solid var(--hair)}.tb4 .c{font-weight:800;border-bottom:2px solid var(--line)}.tb4 .p{color:var(--ac);font-weight:700}"
      ".pr{margin:22px 22px 0;font:800 44px var(--font-head)}.pr span{font:500 15px var(--font);color:var(--mute)}" + GO,
      '<div class=t>Was kostet was?</div><div class=tb4><span class=c></span><span class=c>Gratis</span><span class="c p">Plus</span>'
      '<span>Zuhause</span><span>1</span><span class=p>beliebig</span><span>Verbinden</span><span>von Hand</span><span class=p>auch von selbst</span>'
      '<span>WLAN-Zeugnis</span><span>ja</span><span class=p>ja</span><span>Tagebuch</span><span>–</span><span class=p>ja</span><span>Widget</span><span>–</span><span class=p>ja</span></div>'
      '<div class=pr>9,99 € <span>einmal, kein Abo</span></div>' + go("Plus kaufen", "→")),

    V("Ehrliche Rechnung",
      "Statt Rabatt-Aufkleber eine kurze Rechnung: was die App kostet, was sie nicht kostet (Server, Abo), was der Router schon kann.",
      "", "s7v4",
      ".t{padding:12px 22px 0;font:800 28px/1.08 var(--font-head)}.rc{margin:22px 22px 0;font-size:15px}.rc p{display:flex;justify-content:space-between;padding:11px 0;border-bottom:1px solid var(--hair)}"
      ".rc .s{border-bottom:0;border-top:2px solid var(--line);font-weight:800;font-size:18px}.rc span{color:var(--mute)}.nt{margin:16px 22px 0;font-size:13px;color:var(--mute)}" + GO,
      '<div class=t>Was Sie zahlen – und was nicht.</div><div class=rc><p>Heimtunnel Plus<b>9,99 €</b></p><p>Server-Abo<span>0 € – Ihr Router ist der Server</span></p>'
      '<p>Konto<span>keins</span></p><p>Verlängerung<span>keine</span></p><p class=s>Gesamt, für immer<span style="color:var(--fg)">9,99 €</span></p></div>'
      '<p class=nt>Ihre Internet-Leitung zu Hause zahlen Sie wie bisher. Zugriff auf Ihr Heimnetz und Schutz in fremden WLANs gehen über diese Leitung.</p>' + go("Für 9,99 € kaufen", "→")),

    V("Funktion zuerst, Preis danach",
      "Die Bezahlseite erscheint erst beim Tipp auf eine Plus-Funktion und zeigt genau diese Funktion groß; der Preis steht als eine Zeile darunter.",
      "", "s7v5",
      ".hd{padding:12px 22px 0}.hd h1{font:800 32px/1.05 var(--font-head);margin-top:6px}.hd p{margin-top:10px;font-size:16px}"
      ".ex{margin:24px 22px 0;padding:16px;border-left:var(--stroke) solid var(--ac);background:var(--card);font-size:14px}.ex b{display:block;font-size:16px;margin-bottom:4px}"
      ".al{margin:22px 22px 0;font-size:14px;color:var(--mute)}.pr{margin:16px 22px 0;font-size:17px}" + GO,
      '<div class=hd><div class="k a">Plus-Funktion</div><h1 class=h>Auto-Schutz</h1><p>Der Tunnel startet von selbst, sobald Sie in ein fremdes WLAN kommen – im Café, im Hotel, im Zug.</p></div>'
      '<div class=ex><b>Beispiel von heute</b>14:32 Café am Naschmarkt: offenes WLAN erkannt, Tunnel nach Wien 7. gestartet, ohne Tipp.</div>'
      '<p class=al>Mit Plus außerdem: mehrere Zuhause, Tagebuch, Widget.</p><p class=pr><b>9,99 € einmal.</b> Kein Abo, kein Konto.</p>' + go("Auto-Schutz freischalten", "9,99 €")),
]

ORDER = [("Start", "Start (Verbinden)"), ("WLAN", "WLAN-Prüfung"), ("Zuhause", "Meine Zuhause"), ("Einrichten", "Einrichten (QR/FRITZ!Box)"),
         ("Tagebuch", "Tagebuch"), ("Profil", "Profil / Einstellungen"), ("Bezahlen", "Bezahlseite")]
