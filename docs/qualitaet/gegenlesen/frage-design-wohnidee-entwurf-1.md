# Gegenlesen: frage-design-wohnidee-entwurf-1

Stand: 2026-12-14 18:44 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Ergebnis-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Fahrplan-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-MeineRaeume-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Menüleiste-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Profil-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Startseite-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-StilundBudget-L.jpg · geschätzte Kosten: 0.98 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Sicher aus dem Auftrag:** Der eigentliche Produktvorteil ist der umsetzbare Einrichtungsplan mit Kostenrahmen. Ein möglichst großes KI-Bild wäre deshalb auch unabhängig vom Ähnlichkeitsverbot der falsche Mittelpunkt.

**Aus dem Gedächtnis:** Beide gewählten Schriftfamilien sind bei Google Fonts erhältlich und unterstützen deutsche Texte. Die Schriften müssen im umgebenden Dokument geladen werden; die HTML-Fragmente selbst laden nichts nach.

**Entwurfsentscheidung und Schätzung:** Farbwelt, Beispielräume, Einzelpreise und Budgets sind gestaltete Beispieldaten, keine recherchierten Marktpreise. Die Abstände sind für 390 × 844 Pixel einschließlich ausgesparter Systembereiche konzipiert, nicht auf einem iPhone vermessen.

```json
{
  "name": "Webkante",
  "inspiration": "Musterbücher einer Polsterei, farbige Jacquardstoffe, gezackte Stoffproben und die großzügige Typografie alter Einrichtungskataloge.",
  "text": "Wohnidee soll sich wie ein persönliches Musterbuch anfühlen, in dem aus vorhandenen Möbeln, ausgewählten Farben und konkreten Anschaffungen ein bezahlbarer Raum entsteht. Das aus zwei verschränkten Stoffbahnen gezeichnete W und die gezackte Farbkante bilden ein wiedererkennbares Markenzeichenpaar, während kräftige Flächen und präzise gesetzte Zahlen die Planung tragen.",
  "fonts": [
    "Fraunces",
    "Atkinson Hyperlegible"
  ],
  "vars": {
    "--bg": "#F3F7F7",
    "--fg": "#112E38",
    "--mute": "#49616B",
    "--ac": "#A91650",
    "--ac2": "#83DCD2",
    "--card": "#FFFFFF",
    "--line": "#B3C6CB",
    "--tint": "#F8D8E5",
    "--onac": "#FFFFFF",
    "--radius": "2px",
    "--font": "'Atkinson Hyperlegible'",
    "--font-head": "'Fraunces'",
    "--mono": "'Atkinson Hyperlegible'",
    "--hw": "650",
    "--tt": "uppercase",
    "--bw": "1px",
    "--sh": "none",
    "--deco": "polygon(0 0,100% 0,100% 78%,95% 100%,90% 78%,85% 100%,80% 78%,75% 100%,70% 78%,65% 100%,60% 78%,55% 100%,50% 78%,45% 100%,40% 78%,35% 100%,30% 78%,25% 100%,20% 78%,15% 100%,10% 78%,5% 100%,0 78%)"
  }
}
```

## 2. Bildschirmvarianten

### Startseite – A1 – Das offene Musterbuch

Statt sechs konkurrierender Bildwerkzeuge stehen ein illustriertes Wohnmotiv, das gewebte W, die gezackte Stoffkante und eine einzige Aufnahmehandlung im Mittelpunkt.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:51px;left:23px;right:23px;display:flex;align-items:center;gap:10px">
    <svg width="43" height="34" viewBox="0 0 46 34" aria-label="Wohnidee">
      <path d="M3 4L15 29L27 4" fill="none" stroke="var(--ac)" stroke-width="7"/>
      <path d="M19 4L31 29L43 4" fill="none" stroke="var(--fg)" stroke-width="7"/>
      <path d="M19 21L25 8" stroke="var(--ac)" stroke-width="7"/>
    </svg>
    <strong style="font:var(--hw) 28px/1 var(--font-head);letter-spacing:-1.2px">Wohnidee</strong>
    <span style="margin-left:auto;font-size:15px;font-weight:700;color:var(--ac)">3 gratis</span>
  </header>
  <svg style="position:absolute;top:113px;left:0" width="390" height="253" viewBox="0 0 390 253" role="img" aria-label="Wohnzimmer mit türkisfarbenem Sofa und Himbeersessel">
    <path fill="var(--tint)" d="M0 0H390V253H0Z"/>
    <path fill="var(--card)" d="M19 0H137V174H19Z"/>
    <path d="M78 0V174M19 78H137" stroke="var(--fg)" stroke-width="4"/>
    <path fill="var(--ac2)" d="M0 0H36L44 176H0ZM121 0H151L146 176H114Z"/>
    <path fill="var(--line)" d="M0 173H390V253H0Z"/>
    <path fill="var(--card)" d="M203 19H294V104H203Z"/>
    <circle cx="248" cy="61" r="30" fill="var(--ac)"/>
    <path fill="var(--tint)" d="M248 31A30 30 0 0 1 248 91Z"/>
    <path fill="var(--card)" d="M54 217L253 184L356 229L145 253Z"/>
    <path stroke="var(--ac)" stroke-width="3" d="M79 218L155 251M101 213L180 249M127 209L207 244"/>
    <path stroke="var(--fg)" stroke-width="6" d="M35 186V212M213 186V206M296 178V215M360 178V215"/>
    <path fill="var(--fg)" d="M18 129Q18 100 46 100H202Q228 100 228 129V186H18Z"/>
    <path fill="var(--ac2)" d="M27 127Q27 109 45 109H199Q218 109 218 127V173H27Z"/>
    <path fill="var(--ac2)" d="M7 148Q7 134 21 134H33V167H214V134H228Q241 134 241 148V190H7Z"/>
    <path fill="var(--card)" d="M55 121L97 116L102 155L61 159Z"/>
    <path fill="var(--ac)" d="M154 116L194 124L185 157L146 149Z"/>
    <path fill="var(--ac)" d="M278 142Q278 113 305 113H350Q377 113 377 142V188H278Z"/>
    <path fill="var(--tint)" d="M270 149H286V171H366V149H382V192H270Z"/>
    <path stroke="var(--fg)" stroke-width="4" d="M343 0V51"/>
    <path fill="var(--fg)" d="M317 72Q343 29 369 72Z"/>
    <ellipse cx="192" cy="199" rx="50" ry="13" fill="var(--fg)"/>
    <path stroke="var(--fg)" stroke-width="5" d="M165 199L158 229M218 199L226 227"/>
  </svg>
  <section style="position:absolute;top:349px;right:23px;width:185px;height:37px;display:flex;clip-path:var(--deco)">
    <i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--fg)"></i>
  </section>
  <main style="position:absolute;top:401px;left:24px;right:22px">
    <h1 style="margin:0;font:var(--hw) 47px/1.02 var(--font-head);letter-spacing:-1.7px">Ein Plan für<br>dein Zimmer.</h1>
    <p style="margin:17px 12px 0 0;font-size:19px;line-height:1.35">Fotografiere den Raum. Du bekommst konkrete Schritte und eine Schätzung der Kosten.</p>
  </main>
  <button style="position:absolute;top:609px;left:23px;width:344px;height:61px;background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);font:700 19px var(--font);display:flex;align-items:center;justify-content:center;gap:13px;clip-path:polygon(0 0,95% 0,100% 24%,100% 100%,0 100%)">
    <svg width="29" height="24" viewBox="0 0 29 24">
      <path d="M2 6H8L11 2H18L21 6H27V22H2Z" fill="none" stroke="var(--onac)" stroke-width="2"/>
      <circle cx="14.5" cy="14" r="5" stroke="var(--onac)" stroke-width="2" fill="none"/>
    </svg>
    Zimmer fotografieren
  </button>
  <p style="position:absolute;top:681px;left:24px;right:25px;margin:0;font-size:15px;color:var(--mute)">Dein Foto wird nur zur Auswertung übertragen und nicht gespeichert.</p>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:98px;background:var(--fg);color:var(--card);display:flex;align-items:flex-start;padding:0 19px;gap:8px">
    <b style="background:var(--ac2);color:var(--fg);padding:17px 25px 20px;clip-path:var(--deco)">Start</b>
    <span style="padding:18px 23px">Räume</span>
    <span style="padding:18px 18px;margin-left:auto">Profil</span>
  </nav>
</div>
```

### Startseite – A2 – Der angefangene Raum

Anstelle eines Werkzeugkatalogs zeigt die Startseite den nächsten konkreten Handgriff im laufenden Raum und bietet die neue Aufnahme als eigenständige zweite Handlung an.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <nav style="position:absolute;left:22px;right:22px;top:48px;display:flex;align-items:center;justify-content:space-between">
    <svg width="43" height="35" viewBox="0 0 46 34">
      <path d="M3 4L15 29L27 4" fill="none" stroke="var(--ac)" stroke-width="7"/>
      <path d="M19 4L31 29L43 4" fill="none" stroke="var(--fg)" stroke-width="7"/>
      <path d="M19 21L25 8" stroke="var(--ac)" stroke-width="7"/>
    </svg>
    <b style="padding:12px 19px 17px;clip-path:var(--deco);background:var(--ac);color:var(--onac)">Start</b>
    <span style="padding:11px">Räume</span>
    <span style="padding:11px">Profil</span>
  </nav>
  <section style="position:absolute;left:0;right:0;top:123px;height:290px;background:var(--fg);color:var(--card);padding:23px;box-sizing:border-box">
    <strong style="font:var(--hw) 29px var(--font-head)">Wohnidee</strong>
    <p style="margin:25px 0 4px;font-size:14px;letter-spacing:1.8px;text-transform:var(--tt);color:var(--ac2);font-weight:700">Dein nächster Schritt</p>
    <h1 style="margin:0;font:var(--hw) 40px/1.07 var(--font-head);letter-spacing:-1px">Der Teppich<br>fehlt noch.</h1>
    <svg style="position:absolute;right:15px;top:80px" width="130" height="161" viewBox="0 0 130 161" aria-label="Gefaltetes Teppichmuster">
      <path fill="var(--ac2)" d="M17 17L116 2L128 129L30 150Z"/>
      <path fill="var(--tint)" d="M24 31L110 18L120 118L34 135Z"/>
      <path stroke="var(--ac)" stroke-width="9" fill="none" d="M30 52L75 91L113 39M33 82L77 120L116 69"/>
      <path stroke="var(--card)" stroke-width="3" d="M32 148L34 159M43 146L45 157M54 143L56 154M65 141L67 152M76 139L78 150M87 137L89 148M98 135L100 146M109 132L111 143M120 130L122 141"/>
    </svg>
    <p style="position:absolute;left:24px;bottom:20px;margin:0;font-size:17px">Wohnzimmer · 2 von 4 erledigt</p>
  </section>
  <section style="position:absolute;top:397px;left:23px;width:218px;display:flex;height:34px;clip-path:var(--deco)">
    <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--ac)"></i>
  </section>
  <main style="position:absolute;top:458px;left:24px;right:24px">
    <section style="display:flex;align-items:baseline;justify-content:space-between">
      <span style="font-size:18px">Teppich, 160 × 230 cm</span>
      <b style="font:var(--hw) 22px var(--font-head)">120–180 €</b>
    </section>
    <p style="margin:7px 0 19px;color:var(--mute)">Geschätzter Preis</p>
    <section style="display:flex;gap:5px;height:9px">
      <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i>
    </section>
    <button style="margin-top:23px;width:100%;height:57px;background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);font:700 19px var(--font);display:flex;align-items:center;justify-content:space-between;padding:0 20px">
      Zum Fahrplan
      <svg width="30" height="18" viewBox="0 0 30 18"><path d="M0 9H28M20 1L28 9L20 17" stroke="var(--onac)" stroke-width="2" fill="none"/></svg>
    </button>
  </main>
  <section style="position:absolute;left:24px;right:24px;top:654px;border-top:var(--bw) solid var(--line);padding-top:20px">
    <strong style="font:var(--hw) 25px var(--font-head)">Noch ein Zimmer?</strong>
    <p style="margin:5px 0 19px;color:var(--mute)">2 von 3 Gratisvorschlägen übrig</p>
    <b style="display:flex;align-items:center;gap:11px;font-size:18px;color:var(--ac)">
      <svg width="25" height="25" viewBox="0 0 25 25"><path d="M1 7H7L10 3H16L19 7H24V22H1Z" stroke="var(--ac)" stroke-width="2" fill="none"/><circle cx="12.5" cy="14" r="4.5" fill="none" stroke="var(--ac)" stroke-width="2"/></svg>
      Neues Zimmer fotografieren
    </b>
  </section>
</div>
```

### Stil und Budget – A1 – Das Stoffregister

Drei unterschiedlich gemusterte Stoffbahnen und eine direkt editierbare Budgetgrenze ersetzen das gleichförmige Bildraster des mehrstufigen Assistenten.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:52px;left:23px;right:23px;display:flex;align-items:center;justify-content:space-between">
    <b style="display:flex;align-items:center;gap:9px;color:var(--ac)"><svg width="24" height="19" viewBox="0 0 24 19"><path d="M23 9H2L10 1M2 9L10 17" stroke="var(--ac)" stroke-width="2" fill="none"/></svg>Foto ändern</b>
    <span>Wohnzimmer</span>
  </header>
  <h1 style="position:absolute;top:104px;left:23px;margin:0;font:var(--hw) 41px/1.1 var(--font-head);letter-spacing:-1.4px">Stil &amp; Budget</h1>
  <main style="position:absolute;left:23px;right:23px;top:179px">
    <section style="display:flex;align-items:center;gap:16px;background:var(--tint);height:88px;border-left:5px solid var(--ac)">
      <svg width="84" height="88" viewBox="0 0 84 88" aria-label="Retro, grafische Bögen">
        <path fill="var(--ac2)" d="M0 0H84V88H0Z"/>
        <path d="M10 88V45A32 32 0 0 1 74 45V88" fill="none" stroke="var(--ac)" stroke-width="14"/>
        <path d="M30 88V45A12 12 0 0 1 54 45V88" fill="none" stroke="var(--card)" stroke-width="10"/>
      </svg>
      <section><strong style="font:var(--hw) 25px var(--font-head)">Retro</strong><br>Rund und farbstark</section>
      <svg style="margin-left:auto;margin-right:12px" width="25" height="22" viewBox="0 0 25 22"><path d="M1 11L9 19L24 2" fill="none" stroke="var(--ac)" stroke-width="3"/></svg>
    </section>
    <section style="height:73px;display:flex;align-items:center;gap:19px;border-bottom:var(--bw) solid var(--line)">
      <svg width="85" height="50" viewBox="0 0 85 50">
        <path fill="var(--card)" d="M0 0H85V50H0Z"/>
        <path stroke="var(--line)" stroke-width="4" d="M10 0V50M24 0V50M38 0V50M52 0V50M66 0V50M80 0V50"/>
      </svg>
      <strong style="font-size:19px">Skandinavisch</strong>
    </section>
    <section style="height:73px;display:flex;align-items:center;gap:19px;border-bottom:var(--bw) solid var(--line)">
      <svg width="85" height="50" viewBox="0 0 85 50">
        <path fill="var(--fg)" d="M0 0H85V50H0Z"/>
        <path fill="var(--ac2)" d="M0 0H28V50H0ZM50 0H54V50H50Z"/>
      </svg>
      <strong style="font-size:19px">Modern</strong>
    </section>
    <b style="display:flex;justify-content:space-between;padding:15px 0;color:var(--ac);font-size:17px">Alle 16 Stile ansehen <span>→</span></b>
  </main>
  <section style="position:absolute;top:497px;left:23px;right:23px">
    <p style="margin:0;font-size:17px">Was möchtest du höchstens ausgeben?</p>
    <section style="display:flex;align-items:center;justify-content:space-between;margin-top:13px">
      <button style="width:62px;height:49px;border:var(--bw) solid var(--fg);background:var(--bg);color:var(--fg);border-radius:var(--radius);font:700 24px var(--font)">−</button>
      <strong style="font:var(--hw) 46px/1 var(--font-head);letter-spacing:-1px;font-variant-numeric:tabular-nums">400 €</strong>
      <button style="width:62px;height:49px;border:var(--bw) solid var(--fg);background:var(--bg);color:var(--fg);border-radius:var(--radius);font:700 24px var(--font)">+</button>
    </section>
    <p style="margin:16px 0 0;color:var(--mute);font-size:15px">Für alle neuen Möbel und Accessoires zusammen.</p>
  </section>
  <footer style="position:absolute;bottom:47px;left:23px;right:23px">
    <p style="margin:0 0 11px;font-size:15px">Dafür nutzt du <b>1 von 3 Gratisvorschlägen.</b></p>
    <button style="width:100%;height:60px;background:var(--ac);border:0;color:var(--onac);border-radius:var(--radius);font:700 19px var(--font);clip-path:polygon(0 0,95% 0,100% 24%,100% 100%,0 100%)">Vorschlag erstellen</button>
  </footer>
</div>
```

### Stil und Budget – A2 – Erst die Preisgrenze

Das finanzielle Limit ist das größte Eingabeelement und der Stil wird als einzelne aufgeschlagene Musterseite statt als Sammlung nahezu identischer Vorschaubilder gezeigt.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <section style="position:absolute;top:0;left:0;right:0;height:311px;background:var(--fg);color:var(--card);padding:51px 23px 0;box-sizing:border-box">
    <header style="display:flex;align-items:center;justify-content:space-between">
      <b style="display:flex;align-items:center;gap:9px"><svg width="22" height="18" viewBox="0 0 22 18"><path d="M22 9H2L10 1M2 9L10 17" stroke="var(--card)" stroke-width="2" fill="none"/></svg>Zurück</b>
      <span style="color:var(--ac2)">Wohnzimmer</span>
    </header>
    <h1 style="margin:32px 0 12px;font:var(--hw) 29px/1.2 var(--font-head)">Dein Preislimit</h1>
    <section style="display:flex;align-items:center;justify-content:space-between">
      <strong style="font:var(--hw) 64px/1 var(--font-head);font-variant-numeric:tabular-nums;letter-spacing:-2px">400 €</strong>
      <span style="display:flex;gap:9px">
        <b style="display:grid;place-items:center;width:47px;height:47px;border:var(--bw) solid var(--ac2);font-size:26px">−</b>
        <b style="display:grid;place-items:center;width:47px;height:47px;background:var(--ac2);color:var(--fg);font-size:26px">+</b>
      </span>
    </section>
    <p style="margin:17px 0 0;font-size:16px;color:var(--ac2)">Betrag antippen und direkt eingeben</p>
  </section>
  <section style="position:absolute;top:298px;left:23px;width:132px;height:25px;clip-path:var(--deco);background:var(--ac2)"></section>
  <main style="position:absolute;left:23px;right:23px;top:350px">
    <header style="display:flex;justify-content:space-between;align-items:baseline">
      <strong style="font:var(--hw) 28px var(--font-head)">Welcher Stil?</strong>
      <b style="color:var(--ac)">Alle 16 ansehen</b>
    </header>
    <section style="margin-top:19px;display:flex;height:205px;background:var(--tint)">
      <svg width="157" height="205" viewBox="0 0 157 205" aria-label="Retro: Sessel mit abgerundeter Lehne und farbigem Stoff">
        <path fill="var(--ac2)" d="M0 0H157V205H0Z"/>
        <path fill="var(--card)" d="M13 140L139 128L157 178L46 205Z"/>
        <path stroke="var(--fg)" stroke-width="6" d="M39 136L30 180M115 136L124 180"/>
        <path fill="var(--ac)" d="M31 70Q31 34 65 34H92Q126 34 126 70V140H31Z"/>
        <path fill="var(--tint)" d="M44 70Q44 47 65 47H92Q113 47 113 70V108H44Z"/>
        <path fill="var(--ac)" d="M14 106Q14 94 28 94H42V119H114V94H130Q144 94 144 106V145H14Z"/>
        <path fill="var(--fg)" d="M54 71L91 61L101 94L63 104Z"/>
        <path fill="var(--card)" d="M79 0H84V13H79Z"/>
      </svg>
      <section style="padding:20px 13px;flex:1">
        <b style="font-size:14px;letter-spacing:1px;color:var(--ac);text-transform:var(--tt)">Ausgewählt</b>
        <h2 style="margin:13px 0 8px;font:var(--hw) 32px/1 var(--font-head)">Retro</h2>
        <p style="margin:0;line-height:1.32">Weiche Bögen, kräftige Stoffe, klare Kontraste.</p>
      </section>
    </section>
    <section style="display:flex;justify-content:space-between;align-items:center;margin-top:11px">
      <b style="padding:10px 10px 10px 0;color:var(--ac)">← Vorheriger</b>
      <span style="font-variant-numeric:tabular-nums">6 / 16</span>
      <b style="padding:10px 0 10px 10px;color:var(--ac)">Nächster →</b>
    </section>
  </main>
  <footer style="position:absolute;bottom:45px;left:23px;right:23px">
    <button style="display:flex;align-items:center;justify-content:space-between;width:100%;height:60px;padding:0 19px;background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);font:700 19px var(--font)">Meinen Plan erstellen <span>→</span></button>
    <p style="margin:11px 0 0;color:var(--mute);font-size:15px">Dieser Vorschlag zählt als 1 von 3 gratis.</p>
  </footer>
</div>
```

### Ergebnis – A1 – Der Einrichtungszettel

An die Stelle des bildschirmfüllenden Vorher-nachher-Vergleichs treten Bestand, fünf beschriftete Farbmuster und eine nachrechenbare Einkaufsschätzung.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:51px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <b style="color:var(--ac)">← Auswahl</b>
    <span style="font-size:15px">Wohnzimmer · Retro</span>
  </header>
  <main style="position:absolute;top:102px;left:23px;right:23px">
    <h1 style="margin:0;font:var(--hw) 40px/1.07 var(--font-head);letter-spacing:-1.2px">Das bleibt.</h1>
    <p style="font-size:18px;margin:9px 0 23px">Sofa, Sessel und Holztisch passen bereits zusammen.</p>
    <strong style="font-size:15px;letter-spacing:1.5px;text-transform:var(--tt)">Deine fünf Farben</strong>
    <section style="display:flex;height:54px;margin-top:10px;clip-path:var(--deco);border-top:var(--bw) solid var(--line)">
      <i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--fg)"></i>
    </section>
    <section style="display:grid;grid-template-columns:repeat(5,1fr);margin-top:4px;font-size:14px">
      <span>Papier</span><span>Puder</span><span>Beere</span><span>Eis</span><span>Tinte</span>
    </section>
    <h2 style="margin:29px 0 6px;font:var(--hw) 26px var(--font-head)">Das änderst du.</h2>
    <section style="display:grid;grid-template-columns:32px 1fr auto;align-items:center;height:47px;border-bottom:var(--bw) solid var(--line)">
      <b style="font:var(--hw) 22px var(--font-head);color:var(--ac)">1</b><span>Sessel zum Fenster drehen</span><b>0 €</b>
    </section>
    <section style="display:grid;grid-template-columns:32px 1fr auto;align-items:center;height:47px;border-bottom:var(--bw) solid var(--line)">
      <b style="font:var(--hw) 22px var(--font-head);color:var(--ac)">2</b><span>Zwei Kissenbezüge</span><b>30–50 €</b>
    </section>
    <section style="display:grid;grid-template-columns:32px 1fr auto;align-items:center;height:47px;border-bottom:var(--bw) solid var(--line)">
      <b style="font:var(--hw) 22px var(--font-head);color:var(--ac)">3</b><span>Teppich, 160 × 230 cm</span><b>120–180 €</b>
    </section>
    <section style="display:grid;grid-template-columns:32px 1fr auto;align-items:center;height:47px;border-bottom:2px solid var(--fg)">
      <b style="font:var(--hw) 22px var(--font-head);color:var(--ac)">4</b><span>Stehleuchte ergänzen</span><b>60–100 €</b>
    </section>
    <section style="display:flex;justify-content:space-between;align-items:baseline;margin-top:15px">
      <strong>Summe geschätzt</strong>
      <strong style="font:var(--hw) 29px var(--font-head);letter-spacing:-0.7px;font-variant-numeric:tabular-nums">210–330 €</strong>
    </section>
    <p style="margin:6px 0 0;color:var(--mute)">Dein Budget: 400 €</p>
  </main>
  <footer style="position:absolute;bottom:45px;left:23px;right:23px">
    <button style="width:100%;height:60px;border:0;border-radius:var(--radius);background:var(--ac);color:var(--onac);font:700 19px var(--font);display:flex;align-items:center;justify-content:space-between;padding:0 20px">
      Fahrplan anlegen
      <svg width="32" height="23" viewBox="0 0 32 23"><path d="M1 12L8 19L18 3M17 12H31M24 5L31 12L24 19" fill="none" stroke="var(--onac)" stroke-width="2.5"/></svg>
    </button>
  </footer>
</div>
```

### Ergebnis – A2 – Was vom Budget übrig bleibt

Eine maßstäbliche Kostenspanne mit sichtbarer Budgetreserve führt das Ergebnis an, während die konkreten Änderungen als nachgeordneter Arbeitsplan statt als Bildbearbeitungsaktionen folgen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <section style="position:absolute;top:0;left:0;right:0;height:304px;background:var(--fg);color:var(--card);padding:51px 23px 0;box-sizing:border-box">
    <header style="display:flex;justify-content:space-between"><b style="color:var(--ac2)">← Zurück</b><span>Wohnzimmer · Retro</span></header>
    <p style="margin:26px 0 3px;font-size:16px">Geschätzte Gesamtkosten</p>
    <strong style="font:var(--hw) 51px/1.12 var(--font-head);letter-spacing:-1.8px;font-variant-numeric:tabular-nums">210–330 €</strong>
    <svg style="display:block;margin-top:17px" width="344" height="50" viewBox="0 0 344 50" role="img" aria-label="Geschätzte Kosten zwischen 210 und 330 Euro bei 400 Euro Budget">
      <path fill="var(--mute)" d="M0 9H344V23H0Z"/>
      <path fill="var(--card)" d="M0 9H180.6V23H0Z"/>
      <path fill="var(--ac2)" d="M180.6 9H283.8V23H180.6Z"/>
      <path stroke="var(--ac2)" stroke-width="2" d="M180.6 3V29M283.8 3V29"/>
      <path stroke="var(--card)" stroke-width="2" d="M343 2V30"/>
      <g style="font:14px var(--font);fill:var(--card)">
        <text x="0" y="46">0 €</text>
        <text x="180.6" y="46" text-anchor="middle">210</text>
        <text x="283.8" y="46" text-anchor="middle">330</text>
        <text x="344" y="46" text-anchor="end">400 €</text>
      </g>
    </svg>
    <p style="margin:13px 0 0;font-size:17px;color:var(--ac2)">Voraussichtlich 70–190 € übrig.</p>
  </section>
  <section style="position:absolute;top:329px;left:23px;right:23px;display:flex;gap:19px;align-items:flex-start">
    <svg width="92" height="78" viewBox="0 0 92 78" aria-label="Vorhandenes Sofa">
      <path fill="var(--tint)" d="M0 0H92V78H0Z"/>
      <path stroke="var(--fg)" stroke-width="4" d="M15 55V68M76 55V68"/>
      <path fill="var(--fg)" d="M11 34Q11 17 23 17H69Q81 17 81 34V54H11Z"/>
      <path fill="var(--ac2)" d="M5 35H17V45H75V35H87V59H5Z"/>
      <path fill="var(--card)" d="M23 22L42 25L39 42L20 39Z"/>
    </svg>
    <section style="flex:1">
      <strong style="font:var(--hw) 23px var(--font-head)">Behalten</strong>
      <p style="margin:5px 0 0;font-size:17px">Sofa, Sessel und den Holztisch.</p>
    </section>
  </section>
  <section style="position:absolute;top:431px;left:23px;right:23px">
    <section style="display:flex;align-items:center;justify-content:space-between">
      <strong style="font:var(--hw) 25px var(--font-head)">Farbkarte</strong>
      <span style="display:flex;width:185px;height:35px;clip-path:var(--deco)">
        <i style="flex:1;background:var(--card)"></i><i style="flex:1;background:var(--tint)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--fg)"></i>
      </span>
    </section>
    <p style="margin:8px 0 0;font-size:15px">Papier · Puder · Beere · Eis · Tinte</p>
  </section>
  <main style="position:absolute;top:511px;left:23px;right:23px;border-top:2px solid var(--fg);padding-top:11px">
    <section style="display:flex;gap:13px;align-items:center;height:45px">
      <b style="font:var(--hw) 24px var(--font-head);color:var(--ac)">1.</b><span>Sessel zum Fenster drehen</span><b style="margin-left:auto">0 €</b>
    </section>
    <section style="display:flex;gap:13px;align-items:center;height:45px">
      <b style="font:var(--hw) 24px var(--font-head);color:var(--ac)">2.</b><span>2 Bezüge in Beere</span><b style="margin-left:auto">30–50 €</b>
    </section>
    <section style="display:flex;gap:13px;align-items:center;height:45px">
      <b style="font:var(--hw) 24px var(--font-head);color:var(--ac)">3.</b><span>Teppich, 160 × 230 cm</span><b style="margin-left:auto">120–180 €</b>
    </section>
    <section style="display:flex;gap:13px;align-items:center;height:45px">
      <b style="font:var(--hw) 24px var(--font-head);color:var(--ac)">4.</b><span>Leuchte beim Sessel</span><b style="margin-left:auto">60–100 €</b>
    </section>
  </main>
  <button style="position:absolute;bottom:43px;left:23px;width:344px;height:59px;background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);font:700 19px var(--font);clip-path:polygon(0 0,95% 0,100% 24%,100% 100%,0 100%)">Diese 4 Schritte übernehmen</button>
</div>
```

### Menüleiste – A1 – Der dunkle Websaum

Drei beschriftete Ziele mit selbst gezeichneten Kontursymbolen und einem farbigen Stoffreiter ersetzen die vier gleichgewichteten Werkzeug-, Erstellen-, Entdecken- und Profilziele.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:55px;left:23px;right:23px">
    <span style="font-size:14px;letter-spacing:2px;text-transform:var(--tt);font-weight:700;color:var(--ac)">Wohnidee</span>
    <h1 style="margin:13px 0 0;font:var(--hw) 42px/1.05 var(--font-head);letter-spacing:-1.3px">Meine Räume</h1>
  </header>
  <svg style="position:absolute;top:184px;left:0" width="325" height="246" viewBox="0 0 325 246" aria-label="Offenes Regal mit Stoffmustern">
    <path fill="var(--tint)" d="M0 0H325V246H0Z"/>
    <path fill="var(--card)" d="M0 24H275V215H0Z"/>
    <path stroke="var(--fg)" stroke-width="8" fill="none" d="M0 24H275V215H0M0 118H275M130 24V118"/>
    <path fill="var(--ac2)" d="M23 64H49V114H23ZM54 47H81V114H54ZM87 54L105 48L125 108L107 114Z"/>
    <path fill="var(--ac)" d="M149 99H245V114H149ZM166 81H260V96H166Z"/>
    <path fill="var(--tint)" d="M151 63H247V78H151Z"/>
    <path fill="var(--ac2)" d="M27 182H174V211H27Z"/>
    <path fill="var(--fg)" d="M35 151H182V179H35Z"/>
    <path fill="var(--ac)" d="M190 166H249V211H190Z"/>
    <path stroke="var(--card)" stroke-width="3" d="M201 178H237M201 188H237M201 198H237"/>
    <path stroke="var(--fg)" stroke-width="7" d="M24 216V235M251 216V235"/>
  </svg>
  <section style="position:absolute;top:466px;left:23px;right:23px">
    <h2 style="margin:0;font:var(--hw) 31px/1.12 var(--font-head)">Noch kein Raum<br>geplant.</h2>
    <p style="margin:15px 19px 24px 0;font-size:18px">Hier findest du später deine Fahrpläne und das Budget für jedes Zimmer.</p>
    <button style="background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);padding:16px 21px;font:700 18px var(--font)">Ersten Raum aufnehmen →</button>
  </section>
  <nav style="position:absolute;left:0;bottom:0;right:0;height:115px;background:var(--fg);color:var(--card);display:grid;grid-template-columns:1fr 1.15fr 1fr;padding:0 13px;gap:9px">
    <section style="display:flex;flex-direction:column;align-items:center;padding:17px 0;gap:6px">
      <svg width="31" height="27" viewBox="0 0 32 28">
        <path d="M2 3L11 24L20 3M12 3L21 24L30 3" fill="none" stroke="var(--card)" stroke-width="3.5"/>
      </svg>
      <span>Start</span>
    </section>
    <section style="position:relative;top:-11px;display:flex;flex-direction:column;align-items:center;padding:20px 0 0;height:78px;background:var(--ac2);color:var(--fg);gap:6px;clip-path:var(--deco)">
      <svg width="32" height="29" viewBox="0 0 32 29">
        <path d="M2 26V3H20V12M12 26V12H30V26H2M8 3V12H12M23 18V22" fill="none" stroke="var(--fg)" stroke-width="2.5"/>
      </svg>
      <b>Räume</b>
    </section>
    <section style="display:flex;flex-direction:column;align-items:center;padding:17px 0;gap:6px">
      <svg width="31" height="27" viewBox="0 0 32 28">
        <path d="M4 26V22Q4 17 10 17H22Q28 17 28 22V26M16 14A6 6 0 1 1 16 2A6 6 0 1 1 16 14Z" fill="none" stroke="var(--card)" stroke-width="2.4"/>
      </svg>
      <span>Profil</span>
    </section>
  </nav>
</div>
```

### Menüleiste – A2 – Das obere Stoffregister

Die Navigation sitzt als horizontales Register neben der Wortmarke am oberen Rand und lässt den unteren Bildschirmbereich vollständig für die aktuelle Raumhandlung frei.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <nav style="position:absolute;top:48px;left:22px;right:22px;display:flex;justify-content:space-between;align-items:center">
    <svg width="43" height="35" viewBox="0 0 46 34" aria-label="Wohnidee">
      <path d="M3 4L15 29L27 4" fill="none" stroke="var(--ac)" stroke-width="7"/>
      <path d="M19 4L31 29L43 4" fill="none" stroke="var(--fg)" stroke-width="7"/>
      <path d="M19 21L25 8" stroke="var(--ac)" stroke-width="7"/>
    </svg>
    <span style="padding:12px 13px">Start</span>
    <b style="display:flex;gap:6px;align-items:center;padding:12px 13px 19px;clip-path:var(--deco);background:var(--ac);color:var(--onac)">
      <svg width="21" height="20" viewBox="0 0 22 21"><path d="M2 19V2H14V9M9 19V9H20V19H2M6 2V9H9" stroke="var(--onac)" stroke-width="1.8" fill="none"/></svg>
      Räume
    </b>
    <span style="padding:12px 10px">Profil</span>
  </nav>
  <header style="position:absolute;top:136px;left:23px;right:23px">
    <h1 style="margin:0;font:var(--hw) 39px/1.1 var(--font-head);letter-spacing:-1.2px">Meine Räume</h1>
    <p style="margin:11px 0 0;font-size:18px">Ein Raum in Arbeit</p>
  </header>
  <section style="position:absolute;top:244px;left:23px;right:0;height:207px;background:var(--tint)">
    <svg width="367" height="207" viewBox="0 0 367 207" aria-label="Wohnzimmer">
      <path fill="var(--card)" d="M209 0H340V130H209Z"/>
      <path stroke="var(--fg)" stroke-width="4" d="M274 0V130M209 57H340"/>
      <path fill="var(--ac2)" d="M186 0H218L225 135H182ZM327 0H367V135H321Z"/>
      <path fill="var(--line)" d="M0 132H367V207H0Z"/>
      <path stroke="var(--fg)" stroke-width="6" d="M30 153V186M190 153V186"/>
      <path fill="var(--fg)" d="M17 94Q17 68 43 68H174Q199 68 199 94V151H17Z"/>
      <path fill="var(--ac2)" d="M7 111H28V132H188V111H211V159H7Z"/>
      <path fill="var(--card)" d="M44 80L87 87L80 124L37 117Z"/>
      <path fill="var(--ac)" d="M125 88L165 78L175 118L135 128Z"/>
      <path fill="var(--card)" d="M147 23H159V55H147Z"/>
      <circle cx="151" cy="36" r="18" fill="var(--ac)"/>
      <path fill="var(--ac)" d="M240 102Q240 76 267 76H299Q326 76 326 102V160H240Z"/>
      <path stroke="var(--fg)" stroke-width="5" d="M252 159L248 184M313 159L318 184"/>
    </svg>
  </section>
  <main style="position:absolute;top:478px;left:23px;right:23px">
    <h2 style="margin:0;font:var(--hw) 32px/1.1 var(--font-head)">Wohnzimmer</h2>
    <section style="display:flex;justify-content:space-between;align-items:baseline;margin-top:22px">
      <b>2 von 4 erledigt</b><span>Budget 400 €</span>
    </section>
    <section style="display:flex;height:13px;gap:5px;margin-top:12px">
      <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i>
    </section>
    <p style="margin:22px 0 0;font-size:18px">Als Nächstes: Teppich auslegen.</p>
  </main>
  <footer style="position:absolute;bottom:48px;left:23px;right:23px">
    <button style="width:100%;height:59px;background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);font:700 19px var(--font)">Im Fahrplan weitermachen</button>
    <b style="display:block;margin-top:22px;font-size:17px;color:var(--ac)">+ Weiteren Raum aufnehmen</b>
  </footer>
</div>
```

### Meine Räume – A1 – Das Raumverzeichnis

Ein hervorgehobener laufender Raum und zwei kompakte Registereinträge machen Fortschritt, Kostenschätzung und Budget sichtbar, statt Räume ausschließlich über Bildminiaturen zu unterscheiden.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:54px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <strong style="font:var(--hw) 39px/1.1 var(--font-head);letter-spacing:-1.3px">Meine Räume</strong>
    <svg width="36" height="36" viewBox="0 0 36 36" aria-label="Raum hinzufügen">
      <path fill="var(--ac)" d="M0 0H29L36 7V36H0Z"/>
      <path d="M9 18H27M18 9V27" stroke="var(--onac)" stroke-width="2.5"/>
    </svg>
  </header>
  <section style="position:absolute;top:134px;left:23px;right:0;height:248px;background:var(--fg);color:var(--card);padding:20px;box-sizing:border-box">
    <b style="font-size:14px;letter-spacing:1.4px;text-transform:var(--tt);color:var(--ac2)">Zuletzt bearbeitet</b>
    <h2 style="margin:10px 0 0;font:var(--hw) 31px/1.1 var(--font-head)">Wohnzimmer</h2>
    <p style="margin:9px 0 0;font-size:17px">Retro</p>
    <svg style="position:absolute;right:0;top:0" width="119" height="145" viewBox="0 0 119 145" aria-label="Wohnzimmer mit Sessel">
      <path fill="var(--tint)" d="M0 0H119V145H0Z"/>
      <path fill="var(--card)" d="M68 0H113V95H68Z"/>
      <path stroke="var(--fg)" stroke-width="3" d="M90 0V95M68 39H113"/>
      <path fill="var(--ac2)" d="M0 100H119V145H0Z"/>
      <path fill="var(--ac)" d="M17 66Q17 43 39 43H65Q87 43 87 66V108H17Z"/>
      <path fill="var(--tint)" d="M11 76H26V92H78V76H94V110H11Z"/>
      <path stroke="var(--fg)" stroke-width="4" d="M23 108V127M82 108V127"/>
    </svg>
    <section style="position:absolute;left:20px;right:23px;top:154px">
      <section style="display:flex;justify-content:space-between;font-size:16px"><b>2 von 4 erledigt</b><span>Budget 400 €</span></section>
      <section style="margin-top:10px;display:flex;gap:5px;height:10px">
        <i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--ac2)"></i><i style="flex:1;background:var(--mute)"></i><i style="flex:1;background:var(--mute)"></i>
      </section>
      <p style="margin:10px 0 0;color:var(--ac2)">Geschätzt 210–330 €</p>
    </section>
  </section>
  <main style="position:absolute;left:23px;right:23px;top:410px">
    <section style="padding:0 0 20px;border-bottom:var(--bw) solid var(--line)">
      <section style="display:flex;align-items:baseline;justify-content:space-between">
        <strong style="font:var(--hw) 27px var(--font-head)">Flur</strong>
        <span>Budget 150 €</span>
      </section>
      <section style="display:flex;justify-content:space-between;align-items:center;margin-top:8px">
        <span style="display:flex;gap:4px;width:81px;height:9px"><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i></span>
        <b>1 von 3</b><span>80–130 € geschätzt</span>
      </section>
    </section>
    <section style="padding:20px 0;border-bottom:var(--bw) solid var(--line)">
      <section style="display:flex;align-items:baseline;justify-content:space-between">
        <strong style="font:var(--hw) 27px var(--font-head)">Schlafzimmer</strong>
        <span>Budget 600 €</span>
      </section>
      <section style="display:flex;justify-content:space-between;align-items:center;margin-top:8px">
        <span style="display:flex;gap:4px;width:81px;height:9px"><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i></span>
        <b>0 von 5</b><span>320–540 € geschätzt</span>
      </section>
    </section>
    <b style="margin-top:29px;display:flex;align-items:center;gap:11px;color:var(--ac);font-size:18px">
      <svg width="24" height="24" viewBox="0 0 24 24"><path d="M12 2V22M2 12H22" stroke="var(--ac)" stroke-width="2.5"/></svg>
      Neuen Raum aufnehmen
    </b>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:98px;background:var(--fg);color:var(--card);display:flex;align-items:flex-start;padding:0 19px;gap:8px">
    <span style="padding:18px 23px">Start</span>
    <b style="background:var(--ac2);color:var(--fg);padding:17px 25px 20px;clip-path:var(--deco)">Räume</b>
    <span style="padding:18px 18px;margin-left:auto">Profil</span>
  </nav>
</div>
```

### Meine Räume – A2 – Der Budgetvergleich

Die Räume werden auf einer gemeinsamen Euro-Skala mit Preisspanne, Budgetmarke und erledigten Schritten verglichen, nicht nach der Ähnlichkeit ihrer Vorschaubilder angeordnet.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <nav style="position:absolute;left:22px;right:22px;top:48px;display:flex;align-items:center;justify-content:space-between">
    <svg width="43" height="35" viewBox="0 0 46 34">
      <path d="M3 4L15 29L27 4" fill="none" stroke="var(--ac)" stroke-width="7"/>
      <path d="M19 4L31 29L43 4" fill="none" stroke="var(--fg)" stroke-width="7"/>
      <path d="M19 21L25 8" stroke="var(--ac)" stroke-width="7"/>
    </svg>
    <span style="padding:11px">Start</span>
    <b style="padding:12px 19px 17px;clip-path:var(--deco);background:var(--ac);color:var(--onac)">Räume</b>
    <span style="padding:11px">Profil</span>
  </nav>
  <header style="position:absolute;top:131px;left:23px;right:23px">
    <h1 style="margin:0;font:var(--hw) 40px/1.06 var(--font-head);letter-spacing:-1.3px">Drei Räume.</h1>
    <p style="font-size:18px;margin:9px 0 0">Was kostet die Einrichtung?</p>
  </header>
  <section style="position:absolute;top:227px;left:23px;right:23px;display:flex;gap:24px;align-items:center;font-size:15px">
    <span style="display:flex;gap:8px;align-items:center"><i style="width:23px;height:10px;background:var(--ac)"></i>Schätzung</span>
    <span style="display:flex;gap:8px;align-items:center"><i style="width:3px;height:20px;background:var(--fg)"></i>Preislimit</span>
  </section>
  <main style="position:absolute;top:269px;left:23px;right:23px">
    <svg width="344" height="26" viewBox="0 0 344 26">
      <g style="fill:var(--mute);font:14px var(--mono)">
        <text x="0" y="15">0 €</text><text x="86" y="15" text-anchor="middle">150</text><text x="172" y="15" text-anchor="middle">300</text><text x="258" y="15" text-anchor="middle">450</text><text x="344" y="15" text-anchor="end">600 €</text>
      </g>
      <path d="M0 24H344" stroke="var(--line)" stroke-width="1"/>
    </svg>
    <section style="margin-top:11px">
      <section style="display:flex;align-items:baseline;justify-content:space-between">
        <strong style="font:var(--hw) 25px var(--font-head)">Wohnzimmer</strong><b>2 von 4 erledigt</b>
      </section>
      <svg style="display:block;margin:8px 0" width="344" height="28" viewBox="0 0 344 28" aria-label="210 bis 330 Euro, Limit 400 Euro">
        <path d="M0 14H344" stroke="var(--line)" stroke-width="3"/>
        <path d="M120.4 14H189.2" stroke="var(--ac)" stroke-width="15"/>
        <path d="M229.3 1V27" stroke="var(--fg)" stroke-width="3"/>
      </svg>
      <section style="display:flex;justify-content:space-between"><b style="color:var(--ac)">210–330 €</b><span>Limit 400 €</span></section>
    </section>
    <section style="margin-top:25px">
      <section style="display:flex;align-items:baseline;justify-content:space-between">
        <strong style="font:var(--hw) 25px var(--font-head)">Flur</strong><b>1 von 3 erledigt</b>
      </section>
      <svg style="display:block;margin:8px 0" width="344" height="28" viewBox="0 0 344 28" aria-label="80 bis 130 Euro, Limit 150 Euro">
        <path d="M0 14H344" stroke="var(--line)" stroke-width="3"/>
        <path d="M45.9 14H74.5" stroke="var(--ac)" stroke-width="15"/>
        <path d="M86 1V27" stroke="var(--fg)" stroke-width="3"/>
      </svg>
      <section style="display:flex;justify-content:space-between"><b style="color:var(--ac)">80–130 €</b><span>Limit 150 €</span></section>
    </section>
    <section style="margin-top:25px">
      <section style="display:flex;align-items:baseline;justify-content:space-between">
        <strong style="font:var(--hw) 25px var(--font-head)">Schlafzimmer</strong><b>0 von 5 erledigt</b>
      </section>
      <svg style="display:block;margin:8px 0" width="344" height="28" viewBox="0 0 344 28" aria-label="320 bis 540 Euro, Limit 600 Euro">
        <path d="M0 14H344" stroke="var(--line)" stroke-width="3"/>
        <path d="M183.5 14H309.6" stroke="var(--ac)" stroke-width="15"/>
        <path d="M342 1V27" stroke="var(--fg)" stroke-width="3"/>
      </svg>
      <section style="display:flex;justify-content:space-between"><b style="color:var(--ac)">320–540 €</b><span>Limit 600 €</span></section>
    </section>
  </main>
  <footer style="position:absolute;left:23px;right:23px;bottom:48px;border-top:2px solid var(--fg);padding-top:16px">
    <section style="display:flex;align-items:baseline;justify-content:space-between">
      <span>Alle Räume geschätzt</span>
      <strong style="font:var(--hw) 26px var(--font-head)">610–1.000 €</strong>
    </section>
    <b style="display:block;margin-top:19px;color:var(--ac);font-size:18px">+ Neuen Raum aufnehmen</b>
  </footer>
</div>
```

### Fahrplan – A1 – Die Abhakliste

Wo der Marktführer den Vorgang mit einem fertigen Bild beendet, beginnt hier die eigentliche Arbeit mit abhängigen Aufgaben, einem hervorgehobenen nächsten Schritt und überprüfbaren Preisspannen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:52px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <b style="color:var(--ac)">← Meine Räume</b>
    <span>Wohnzimmer</span>
  </header>
  <section style="position:absolute;top:102px;left:23px;right:23px">
    <h1 style="margin:0;font:var(--hw) 42px/1.1 var(--font-head);letter-spacing:-1.3px">Der Fahrplan</h1>
    <section style="display:flex;justify-content:space-between;align-items:center;margin-top:21px">
      <b style="font-size:18px">2 von 4 erledigt</b>
      <span style="width:147px;display:flex;gap:4px;height:14px">
        <i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--ac)"></i><i style="flex:1;background:var(--line)"></i><i style="flex:1;background:var(--line)"></i>
      </span>
    </section>
  </section>
  <main style="position:absolute;top:224px;left:23px;right:23px">
    <section style="display:flex;gap:15px;align-items:center;height:73px;border-top:var(--bw) solid var(--line)">
      <svg width="29" height="29" viewBox="0 0 29 29" aria-label="Erledigt">
        <path fill="var(--fg)" d="M0 0H23L29 6V29H0Z"/>
        <path d="M5 14L12 21L24 7" fill="none" stroke="var(--ac2)" stroke-width="3"/>
      </svg>
      <section style="flex:1">
        <b style="font-size:17px;text-decoration:line-through;text-decoration-thickness:1px">Sessel drehen</b>
        <p style="margin:2px 0 0;color:var(--mute);font-size:15px">Zum Fenster ausrichten</p>
      </section>
      <b>0 €</b>
    </section>
    <section style="display:flex;gap:15px;align-items:center;height:73px;border-top:var(--bw) solid var(--line)">
      <svg width="29" height="29" viewBox="0 0 29 29" aria-label="Erledigt">
        <path fill="var(--fg)" d="M0 0H23L29 6V29H0Z"/>
        <path d="M5 14L12 21L24 7" fill="none" stroke="var(--ac2)" stroke-width="3"/>
      </svg>
      <section style="flex:1">
        <b style="font-size:17px;text-decoration:line-through;text-decoration-thickness:1px">Kissen neu beziehen</b>
        <p style="margin:2px 0 0;color:var(--mute);font-size:15px">Zwei Bezüge in Beere</p>
      </section>
      <b>30–50 €</b>
    </section>
    <section style="position:relative;margin:11px -23px 10px 0;background:var(--tint);border-left:5px solid var(--ac);padding:15px 23px 17px 12px">
      <b style="font-size:14px;letter-spacing:1.4px;text-transform:var(--tt);color:var(--ac)">Als Nächstes</b>
      <section style="margin-top:11px;display:flex;align-items:center;gap:12px">
        <svg width="29" height="29" viewBox="0 0 29 29" aria-label="Nicht erledigt">
          <path d="M1 1H22L28 7V28H1Z" fill="var(--card)" stroke="var(--ac)" stroke-width="2"/>
        </svg>
        <strong style="font:var(--hw) 23px var(--font-head)">Teppich auslegen</strong>
      </section>
      <p style="margin:10px 0 0 41px">160 × 230 cm. Die Vorderfüße des Sofas auf den Teppich stellen.</p>
      <b style="display:block;margin:10px 0 0 41px;color:var(--ac)">120–180 € geschätzt</b>
    </section>
    <section style="display:flex;gap:15px;align-items:center;height:76px">
      <svg width="29" height="29" viewBox="0 0 29 29" aria-label="Nicht erledigt">
        <path d="M1 1H22L28 7V28H1Z" fill="none" stroke="var(--fg)" stroke-width="2"/>
      </svg>
      <section style="flex:1">
        <b style="font-size:17px">Stehleuchte aufstellen</b>
        <p style="margin:2px 0 0;color:var(--mute);font-size:15px">Neben dem Sessel</p>
      </section>
      <b>60–100 €</b>
    </section>
  </main>
  <footer style="position:absolute;bottom:45px;left:23px;right:23px;border-top:2px solid var(--fg);padding-top:15px">
    <section style="display:flex;align-items:baseline;justify-content:space-between">
      <span>Gesamt geschätzt</span>
      <strong style="font:var(--hw) 27px var(--font-head)">210–330 €</strong>
    </section>
    <section style="display:flex;justify-content:space-between;margin-top:12px">
      <span>Budget 400 €</span>
      <b style="color:var(--ac)">Vorschlag ansehen →</b>
    </section>
  </footer>
</div>
```

### Fahrplan – A2 – Ein Handgriff nach dem anderen

Ein selbst gezeichneter Stellplan erklärt den jeweils aktiven Arbeitsschritt und ersetzt das bloße Speichern oder Teilen eines fertigen Einrichtungsbildes.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:52px;left:23px;right:23px;display:flex;justify-content:space-between">
    <b style="color:var(--ac)">← Wohnzimmer</b>
    <b>Alle 4 Schritte</b>
  </header>
  <section style="position:absolute;top:107px;left:23px;right:23px">
    <section style="display:flex;align-items:center;gap:9px">
      <svg width="105" height="28" viewBox="0 0 105 28" aria-label="Zwei Schritte erledigt, der dritte ist ausgewählt">
        <path fill="var(--fg)" d="M0 3H21V24H0ZM28 3H49V24H28Z"/>
        <path d="M4 13L9 18L17 8M32 13L37 18L45 8" fill="none" stroke="var(--ac2)" stroke-width="2.5"/>
        <path fill="var(--ac)" d="M56 0H77V27H56Z"/>
        <path stroke="var(--line)" stroke-width="2" fill="none" d="M85 4H104V23H85Z"/>
      </svg>
      <b style="color:var(--ac);letter-spacing:1.2px;font-size:14px;text-transform:var(--tt)">Schritt 3 von 4</b>
    </section>
    <h1 style="font:var(--hw) 39px/1.06 var(--font-head);margin:17px 0 0;letter-spacing:-1.2px">Teppich auslegen</h1>
  </section>
  <section style="position:absolute;top:220px;left:0;right:23px;height:253px;background:var(--tint)">
    <svg width="367" height="253" viewBox="0 0 367 253" role="img" aria-label="Draufsicht: Die Vorderfüße des Sofas stehen auf dem Teppich">
      <path fill="var(--card)" d="M21 22H346V230H21Z"/>
      <path fill="var(--ac2)" d="M85 86H290V223H85Z"/>
      <path fill="none" stroke="var(--fg)" stroke-width="2" d="M95 96H280V213H95Z"/>
      <path fill="none" stroke="var(--card)" stroke-width="4" d="M107 107H268V201H107Z"/>
      <path fill="var(--fg)" d="M53 34H316V105H53Z"/>
      <path fill="var(--line)" d="M63 44H306V74H63Z"/>
      <path fill="var(--bg)" d="M73 78H178V99H73ZM185 78H296V99H185Z"/>
      <path fill="var(--ac)" d="M69 95H84V110H69ZM285 95H300V110H285Z"/>
      <path stroke="var(--ac)" stroke-width="3" fill="none" d="M76 113V147H45M292 113V147H322"/>
      <path fill="var(--fg)" d="M136 140H239V174H136Z"/>
      <path fill="var(--tint)" d="M144 147H231V167H144Z"/>
      <g style="font:700 14px var(--font);fill:var(--fg)">
        <text x="185" y="64" text-anchor="middle">Sofa</text>
        <text x="187" y="195" text-anchor="middle">160 × 230 cm</text>
      </g>
      <path stroke="var(--ac)" stroke-width="2" d="M76 110H98M268 110H292"/>
    </svg>
  </section>
  <section style="position:absolute;left:23px;right:23px;top:493px">
    <section style="display:flex;align-items:center;justify-content:space-between">
      <b style="display:flex;align-items:center;gap:8px"><i style="display:block;width:12px;height:12px;background:var(--ac)"></i>Vorderfüße</b>
      <span style="font-size:15px;color:var(--mute)">Stellidee von oben</span>
    </section>
    <p style="font-size:19px;line-height:1.37;margin:17px 0 13px">Schiebe den Teppich so weit unter das Sofa, dass beide Vorderfüße darauf stehen.</p>
    <section style="display:flex;align-items:baseline;justify-content:space-between;border-top:var(--bw) solid var(--line);padding-top:13px">
      <span>Preis geschätzt</span>
      <strong style="font:var(--hw) 27px var(--font-head)">120–180 €</strong>
    </section>
  </section>
  <footer style="position:absolute;bottom:47px;left:23px;right:23px">
    <button style="width:100%;height:60px;display:flex;align-items:center;justify-content:center;gap:13px;background:var(--ac);border:0;color:var(--onac);border-radius:var(--radius);font:700 19px var(--font)">
      <svg width="25" height="21" viewBox="0 0 25 21"><path d="M1 10L9 18L24 2" stroke="var(--onac)" stroke-width="3" fill="none"/></svg>
      Als erledigt abhaken
    </button>
    <p style="margin:16px 0 0;font-size:16px"><b>Danach:</b> Stehleuchte aufstellen</p>
  </footer>
</div>
```

### Profil – A1 – Das Verbrauchskonto

Das Profil zeigt zuerst den tatsächlichen Gratisverbrauch und anschließend beide regulären Abopreise, statt mit einem dominanten PRO-Werbebanner zu beginnen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:52px;left:23px;right:23px;display:flex;align-items:center;justify-content:space-between">
    <h1 style="margin:0;font:var(--hw) 40px/1.1 var(--font-head);letter-spacing:-1.2px">Dein Profil</h1>
    <svg width="41" height="32" viewBox="0 0 46 34">
      <path d="M3 4L15 29L27 4" fill="none" stroke="var(--ac)" stroke-width="7"/>
      <path d="M19 4L31 29L43 4" fill="none" stroke="var(--fg)" stroke-width="7"/>
      <path d="M19 21L25 8" stroke="var(--ac)" stroke-width="7"/>
    </svg>
  </header>
  <section style="position:absolute;top:129px;left:23px;right:23px">
    <section style="display:flex;gap:19px;align-items:center">
      <strong style="font:var(--hw) 62px/1 var(--font-head);letter-spacing:-2px;color:var(--ac)">2</strong>
      <section>
        <b style="font-size:19px">Gratisvorschläge übrig</b>
        <p style="margin:4px 0 0">1 von 3 bereits genutzt</p>
      </section>
    </section>
    <section style="display:flex;gap:7px;margin-top:15px;height:24px">
      <i style="flex:1;background:var(--line);clip-path:var(--deco)"></i>
      <i style="flex:1;background:var(--ac);clip-path:var(--deco)"></i>
      <i style="flex:1;background:var(--ac);clip-path:var(--deco)"></i>
    </section>
  </section>
  <section style="position:absolute;top:266px;left:0;right:23px;background:var(--card);padding:18px 19px 20px 23px;border-left:5px solid var(--ac2)">
    <strong style="font:var(--hw) 25px var(--font-head)">Wohnidee im Abo</strong>
    <section style="display:flex;justify-content:space-between;align-items:baseline;margin-top:15px">
      <span>Jährlich</span><b style="font-size:20px;font-variant-numeric:tabular-nums">29,99 € / Jahr</b>
    </section>
    <section style="display:flex;justify-content:space-between;align-items:baseline;margin-top:8px">
      <span>Monatlich</span><b style="font-size:20px;font-variant-numeric:tabular-nums">5,99 € / Monat</b>
    </section>
    <section style="display:flex;justify-content:space-between;align-items:center;margin-top:18px">
      <button style="background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);padding:12px 14px;font:700 16px var(--font)">Tarife ansehen</button>
      <b style="font-size:15px;color:var(--ac)">Käufe wiederherstellen</b>
    </section>
  </section>
  <main style="position:absolute;top:491px;left:23px;right:23px">
    <section style="display:flex;align-items:center;justify-content:space-between;padding-bottom:16px;border-bottom:var(--bw) solid var(--line)">
      <strong style="font-size:18px">Sprache</strong>
      <span>Deutsch · 8 Sprachen →</span>
    </section>
    <h2 style="margin:20px 0 8px;font:var(--hw) 23px var(--font-head)">Deine Daten</h2>
    <p style="margin:0;font-size:16px;line-height:1.4">Das Foto wird nur zur Auswertung übertragen und nicht gespeichert. Deine Räume bleiben auf diesem iPhone.</p>
    <section style="display:flex;justify-content:space-between;margin-top:20px;color:var(--ac);font-weight:700;font-size:15px">
      <span>Datenschutz</span><span>Nutzungsbedingungen</span>
    </section>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:98px;background:var(--fg);color:var(--card);display:flex;align-items:flex-start;padding:0 19px;gap:8px">
    <span style="padding:18px 23px">Start</span>
    <span style="padding:18px 20px">Räume</span>
    <b style="margin-left:auto;background:var(--ac2);color:var(--fg);padding:17px 25px 20px;clip-path:var(--deco)">Profil</b>
  </nav>
</div>
```

### Profil – A2 – Was auf dem iPhone bleibt

Eine grafische Trennung von Fotoauswertung und lokaler Raumablage stellt das Vertrauen vor den Aboverkauf und löst die übliche vertikale Einstellungsliste auf.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <nav style="position:absolute;left:22px;right:22px;top:48px;display:flex;align-items:center;justify-content:space-between">
    <svg width="43" height="35" viewBox="0 0 46 34">
      <path d="M3 4L15 29L27 4" fill="none" stroke="var(--ac)" stroke-width="7"/>
      <path d="M19 4L31 29L43 4" fill="none" stroke="var(--fg)" stroke-width="7"/>
      <path d="M19 21L25 8" stroke="var(--ac)" stroke-width="7"/>
    </svg>
    <span style="padding:11px">Start</span>
    <span style="padding:11px">Räume</span>
    <b style="padding:12px 19px 17px;clip-path:var(--deco);background:var(--ac);color:var(--onac)">Profil</b>
  </nav>
  <header style="position:absolute;top:126px;left:23px;right:23px;display:flex;align-items:baseline;justify-content:space-between">
    <h1 style="font:var(--hw) 36px/1.1 var(--font-head);margin:0;letter-spacing:-1px">Dein Profil</h1>
    <b style="color:var(--ac)">Deutsch →</b>
  </header>
  <p style="position:absolute;top:173px;right:23px;margin:0;font-size:15px;color:var(--mute)">8 Sprachen verfügbar</p>
  <section style="position:absolute;top:216px;left:0;right:0;height:257px;background:var(--fg);color:var(--card);padding:19px 23px;box-sizing:border-box">
    <h2 style="margin:0;font:var(--hw) 26px/1.15 var(--font-head)">Foto und Räume</h2>
    <section style="display:flex;align-items:center;gap:19px;margin-top:18px">
      <svg width="74" height="61" viewBox="0 0 74 61" aria-label="Foto wird übertragen">
        <path d="M1 12H42V53H1Z" stroke="var(--ac2)" stroke-width="2" fill="none"/>
        <path d="M4 48L16 32L25 39L32 29L40 40" fill="none" stroke="var(--ac2)" stroke-width="2"/>
        <circle cx="13" cy="23" r="4" fill="var(--ac2)"/>
        <path d="M33 24H71M61 14L71 24L61 34" fill="none" stroke="var(--card)" stroke-width="3"/>
      </svg>
      <section style="flex:1">
        <strong style="font-size:18px;color:var(--ac2)">Nur zur Auswertung</strong>
        <p style="margin:4px 0 0;line-height:1.3">Dein Foto wird übertragen, aber nicht gespeichert.</p>
      </section>
    </section>
    <section style="display:flex;align-items:center;gap:19px;margin-top:18px">
      <svg width="74" height="68" viewBox="0 0 74 68" aria-label="Räume auf dem iPhone">
        <path d="M14 3H53V65H14Z" stroke="var(--ac2)" stroke-width="2.5" fill="none"/>
        <path d="M25 59H42M27 8H40" stroke="var(--ac2)" stroke-width="2.5"/>
        <path d="M22 47V20H39V30M31 47V30H47V47H22M28 20V30H31" fill="none" stroke="var(--card)" stroke-width="2.5"/>
      </svg>
      <section style="flex:1">
        <strong style="font-size:18px;color:var(--ac2)">Auf deinem iPhone</strong>
        <p style="margin:4px 0 0;line-height:1.3">Deine Räume und Fahrpläne bleiben auf diesem Gerät.</p>
      </section>
    </section>
  </section>
  <main style="position:absolute;top:501px;left:23px;right:23px">
    <section style="display:flex;align-items:baseline;justify-content:space-between">
      <strong style="font:var(--hw) 27px var(--font-head)">Dein Zugang</strong>
      <b style="color:var(--ac)">2 von 3 gratis übrig</b>
    </section>
    <section style="border-top:var(--bw) solid var(--line);margin-top:15px;padding-top:16px;display:flex;gap:20px">
      <section style="flex:1">
        <strong style="font:var(--hw) 29px var(--font-head);letter-spacing:-0.8px">29,99 €</strong>
        <p style="margin:2px 0 0">pro Jahr</p>
      </section>
      <section style="flex:1;border-left:var(--bw) solid var(--line);padding-left:23px">
        <strong style="font:var(--hw) 29px var(--font-head);letter-spacing:-0.8px">5,99 €</strong>
        <p style="margin:2px 0 0">pro Monat</p>
      </section>
    </section>
    <button style="width:100%;margin-top:20px;height:54px;background:var(--ac);color:var(--onac);border:0;border-radius:var(--radius);font:700 18px var(--font);display:flex;justify-content:space-between;align-items:center;padding:0 18px">Abo-Optionen ansehen <span>→</span></button>
    <b style="display:block;margin-top:16px;color:var(--ac);font-size:16px">Käufe wiederherstellen</b>
  </main>
  <footer style="position:absolute;bottom:43px;left:23px;right:23px;border-top:var(--bw) solid var(--line);padding-top:15px;display:flex;justify-content:space-between;font-size:15px">
    <b>Datenschutz</b>
    <b>Nutzungsbedingungen</b>
  </footer>
</div>
```
