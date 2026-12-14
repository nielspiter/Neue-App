# Bezahlen (Homevia Plus) – Fassung 2, leicht und modern. Varianten 2–5 (Variante 1 = Marktführer kommt aus basis.marktfuehrer).
# Ehrlich: Einmalkauf 9,99 €, kein Abo, keine Probe-Falle, „Gratis weiter“ gleich gut erreichbar, „Käufe wiederherstellen“, Familienfreigabe.
from basis import V, go, strecke, GO

# Gemeinsamer Fuß ohne Menüleiste: Hauptknopf tiefer, darunter zwei gleichwertige Textknöpfe und eine feine Fußzeile
FUSS = (GO + ".go{bottom:96px}"
        ".ft{position:absolute;left:20px;right:20px;bottom:44px;display:flex;justify-content:space-between;font-size:15px;font-weight:500}"
        ".ft span{color:var(--fg)}.ft span+span{color:var(--mute)}"
        ".fn{position:absolute;left:20px;right:20px;bottom:18px;font-size:12px;color:var(--mute)}")


def fuss(knopf, klein="einmal"):
    return (go(knopf, klein) +
            "<div class=ft><span>Gratis weiter</span><span>Käufe wiederherstellen</span></div>"
            "<div class=fn>Zahlung über Apple · Familienfreigabe inklusive · kein Konto</div>")


VARIANTEN = [
    # ---------------------------------------------------------------- 2: Zahlungsplan als Zeitleiste
    V("Zahlungsplan: heute 9,99 €, danach nichts",
      "Statt Paket-Reitern und Rabatt-Aufkleber ein Zahlungsplan als feine Zeitleiste: ein einziger Punkt „heute 9,99 €“, danach eine leere Linie "
      "„keine weitere Abbuchung“; darunter Gratis und Plus in zwei Wortspalten, zwei gleichwertige Ausgänge.",
      "empfehlung", "bz2v2",
      ".hd{padding:16px 24px 0}.hd h1{font:500 26px/1.15 var(--font-head);letter-spacing:-.015em;margin-top:6px}"
      ".pr{margin:22px 24px 0;display:flex;align-items:baseline;gap:12px}.pr b{font:var(--w-num) 64px/1 var(--font-head);letter-spacing:-.03em}"
      ".pr span{font-size:15px;color:var(--mute)}"
      ".tl{margin:22px 24px 0}.tl svg{display:block;overflow:visible}"
      ".cl{margin:26px 24px 0;display:grid;grid-template-columns:1fr 1fr;gap:0 18px;font-size:15px}"
      ".cl h4{font:500 13px var(--font);color:var(--mute);padding-bottom:8px;border-bottom:1px solid var(--hair)}"
      ".cl p{padding:8px 0 0}.cl .pl h4{color:var(--ac)}.cl .pl p{font-weight:500}"
      ".fk{margin:22px 24px 0;font-size:14px}.fk p{display:flex;justify-content:space-between;gap:12px;padding:9px 0;border-top:1px solid var(--hair)}"
      ".fk span{color:var(--mute);text-align:right}" + FUSS,
      '<div class=hd><div class=k>Homevia Plus</div><h1>Einmal zahlen.<br>Ihr Router bleibt der Server.</h1></div>'
      '<div class=pr><b class=n>9,99 €</b><span>einmal, kein Abo</span></div>'
      '<div class=tl><svg width=342 height=64>'
      '<line x1=6 y1=22 x2=336 y2=22 style="stroke:var(--line);stroke-width:1;stroke-dasharray:2 5"/>'
      '<circle cx=6 cy=22 r=6 style="fill:var(--ac)"/>'
      '<circle cx=170 cy=22 r=3.5 style="fill:var(--bg);stroke:var(--line);stroke-width:1"/>'
      '<circle cx=336 cy=22 r=3.5 style="fill:var(--bg);stroke:var(--line);stroke-width:1"/>'
      '<text x=0 y=50 style="fill:var(--fg);font:500 13px var(--font)">heute</text>'
      '<text x=0 y=66 style="fill:var(--mute);font:400 12px var(--font)">9,99 €</text>'
      '<text x=170 y=50 text-anchor=middle style="fill:var(--fg);font:500 13px var(--font)">Dez. 2027</text>'
      '<text x=170 y=66 text-anchor=middle style="fill:var(--mute);font:400 12px var(--font)">0 €</text>'
      '<text x=342 y=50 text-anchor=end style="fill:var(--fg);font:500 13px var(--font)">später</text>'
      '<text x=342 y=66 text-anchor=end style="fill:var(--mute);font:400 12px var(--font)">0 €</text>'
      '<text x=88 y=12 text-anchor=middle style="fill:var(--mute);font:400 11px var(--font)">keine Verlängerung</text>'
      '<text x=254 y=12 text-anchor=middle style="fill:var(--mute);font:400 11px var(--font)">keine Probezeit</text>'
      '</svg></div>'
      '<div class=cl><div><h4>Bleibt gratis</h4><p>1 Zuhause</p><p>Verbinden von Hand</p><p>WLAN-Prüfung</p></div>'
      '<div class=pl><h4>Plus gibt dazu</h4><p>Auto-Schutz</p><p>Mehrere Zuhause</p><p>Tagebuch</p><p>Widget</p><p>Notbremse</p></div></div>'
      '<div class=fk><p>Server-Abo<span>0 € – Ihr Router ist der Server</span></p><p>Wer sieht Ihren Verkehr?<span>nur Ihr eigener Router</span></p></div>'
      + fuss("Für 9,99 € freischalten", "")),

    # ---------------------------------------------------------------- 3: Plus-Funktionen in Sätzen mit Beispiel
    V("Was Plus konkret tut – in Ihren Worten",
      "Statt gestapelter Preis-Karten eine ungleich gewichtete Liste: die fünf Plus-Funktionen je mit einem Satz aus Ihrem Alltag (Café, Hotel, Zug), "
      "Gratis nur als leise Zeile oben; der Preis steht im Knopf und als eine ruhige Zeile, nicht als Rabatt.",
      "", "bz2v3",
      ".hd{padding:16px 24px 0}.hd p{font-size:15px;color:var(--mute);margin-top:10px}.hd p b{color:var(--fg);font-weight:500}"
      ".hd h1{font:var(--w-num) 34px/1.08 var(--font-head);letter-spacing:-.025em;margin-top:6px}"
      ".fl{margin:16px 24px 0}.fl div{padding:9px 0;border-top:1px solid var(--hair);font-size:14px;color:var(--mute)}"
      ".fl b{display:block;font:500 17px var(--font-head);color:var(--fg);margin-bottom:2px}"
      ".fl .eins b{font-size:20px}"
      ".pz{margin:6px 24px 0;font-size:14px;color:var(--mute);border-top:1px solid var(--hair);padding-top:12px}.pz b{color:var(--fg);font-weight:500}" + FUSS,
      '<div class=hd><div class=k>Homevia Plus</div><h1>Schutz, der<br>von selbst angeht.</h1>'
      '<p>Gratis bleibt: <b>1 Zuhause, Verbinden von Hand, WLAN-Prüfung.</b></p></div>'
      '<div class=fl><div class=eins><b>Auto-Schutz</b>Im ÖBB Railjet startet der Tunnel selbst, sobald das Zug-WLAN fremd ist.</div>'
      '<div><b>Mehrere Zuhause</b>FRITZ!Box in Wien 7., Ferienwohnung Grado, Büro (Raspberry Pi).</div>'
      '<div><b>Notbremse</b>Reißt der Tunnel ab, geht nichts ungeschützt hinaus.</div>'
      '<div><b>Tagebuch</b>Welche WLANs wann geschützt waren – nur auf diesem iPhone.</div>'
      '<div><b>Widget</b>Ein Tipp vom Home-Bildschirm nach Hause.</div></div>'
      '<p class=pz><b>9,99 € einmal.</b> Kein Abo, keine Probezeit.</p>'
      + fuss("Plus freischalten", "9,99 €")),

    # ---------------------------------------------------------------- 4: Gratis und Plus als zwei Abschnitte übereinander
    V("Jetzt gratis – mit Plus: zwei Zustände",
      "Statt Paket-Wahl zeigt die Seite Ihren jetzigen Stand (Gratis, mit Statuspunkten) oben und darunter dasselbe Leben mit Plus; "
      "die Teilung ist eine feine Linie mit dem Preis darin, kein Rabatt, kein Reiter.",
      "", "bz2v4",
      ".hd{padding:16px 24px 0}.hd h1{font:500 26px/1.15 var(--font-head);letter-spacing:-.015em;margin-top:6px}"
      ".sx{margin:20px 24px 0}.sx h4{font:500 13px var(--font);color:var(--mute);margin-bottom:6px}"
      ".sx p{display:flex;justify-content:space-between;padding:8px 0;font-size:15px;border-bottom:1px solid var(--hair)}"
      ".sx p>span{color:var(--mute);font-size:14px}.sx p>span:first-child{color:var(--fg);font-size:15px}.sx p:last-child{border-bottom:0}"
      ".tr{margin:18px 24px 0;display:flex;align-items:center;gap:12px}.tr i{flex:1;height:1px;background:var(--line)}"
      ".tr b{font:var(--w-num) 34px/1 var(--font-head);letter-spacing:-.02em}.tr span{font-size:13px;color:var(--mute)}"
      ".sx.pl h4{color:var(--ac)}" + FUSS,
      '<div class=hd><div class=k>Homevia Plus</div><h1>Sie haben schon viel.<br>Plus nimmt Ihnen Arbeit ab.</h1></div>'
      '<div class=sx><h4>Jetzt, gratis</h4>'
      '<p><span><span class=dot></span>1 Zuhause</span><span>FRITZ!Box 7590</span></p>'
      '<p><span><span class=dot></span>WLAN-Prüfung</span><span>in Worten</span></p>'
      '<p><span><span class="dot o"></span>Verbinden</span><span>von Hand</span></p></div>'
      '<div class=tr><i></i><b class=n>9,99 €</b><span>einmal</span><i></i></div>'
      '<div class="sx pl"><h4>Mit Plus</h4>'
      '<p><span><span class=dot></span>Auto-Schutz</span><span>in fremden WLANs</span></p>'
      '<p><span><span class=dot></span>Mehrere Zuhause</span><span>z. B. Grado</span></p>'
      '<p><span><span class=dot></span>Notbremse</span><span>bei Abriss</span></p>'
      '<p><span><span class=dot></span>Tagebuch, Widget</span><span>nur lokal</span></p></div>'
      + fuss("Für 9,99 € freischalten", "")),

    # ---------------------------------------------------------------- 5: Funktion zuerst (Aufruf aus einer Plus-Funktion)
    V("Funktion zuerst: Auto-Schutz am Beispiel",
      "Erscheint erst beim Tipp auf eine Plus-Funktion: oben die Funktion groß mit der feinen Strecke als Beispiel (Hotel-WLAN, Tunnel startete selbst), "
      "die übrigen Plus-Teile klein darunter; Preis nur als Zeile – kein Paket-Vergleich, kein Rabatt.",
      "", "bz2v5",
      ".hd{padding:16px 24px 0}.hd h1{font:var(--w-num) 42px/1.04 var(--font-head);letter-spacing:-.025em;margin:6px 0 10px}"
      ".hd p{font-size:16px;color:var(--mute)}"
      ".ex{margin:26px 24px 0}.ex .k{margin-bottom:12px}"
      ".lg{margin:18px 24px 0;font-size:14px}.lg p{display:flex;gap:14px;padding:5px 0}.lg span{color:var(--mute);font-size:13px;padding-top:1px}"
      ".al{margin:26px 24px 0;font-size:15px;line-height:1.6;color:var(--mute);border-top:1px solid var(--hair);padding-top:14px}.al b{color:var(--fg);font-weight:500}"
      ".pz{margin:14px 24px 0;font-size:15px}.pz span{color:var(--mute)}" + FUSS,
      '<div class=hd><div class="k a">Teil von Homevia Plus</div><h1>Auto-Schutz</h1>'
      '<p>Der Tunnel startet von selbst, sobald Sie in ein WLAN kommen, dem Sie nicht vertrauen.</p></div>'
      '<div class=ex><div class=k>So wäre es gestern gewesen · 21:08</div>'
      + strecke(342, prot=True, wlan="Hotel Kärntnerhof", wlan2="Gäste-WLAN", ziel2="Wien 7.") + '</div>'
      '<div class=lg><p><span class=mo>21:08</span>Fremdes WLAN erkannt</p><p><span class=mo>21:08</span>Tunnel nach Wien 7. gestartet – ohne Tipp</p>'
      '<p><span class=mo>21:09</span>Notbremse bereit</p></div>'
      '<p class=al>Außerdem in Plus: <b>mehrere Zuhause, Notbremse, Tagebuch, Widget.</b><br>Gratis bleibt: 1 Zuhause, von Hand, WLAN-Prüfung.</p>'
      '<p class=pz>9,99 € einmal <span>· kein Abo, keine Probezeit</span></p>'
      + fuss("Auto-Schutz freischalten", "9,99 €")),
]
