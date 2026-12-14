# Gegenlesen: frage-design-wohnidee-entwurf-1

Stand: 2026-12-14 20:11 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Ergebnis-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Fahrplan-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-MeineRaeume-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Menüleiste-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Profil-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-Startseite-L.jpg docs/qualitaet/gegenlesen/eingabe/design-wohnidee-entwurf/marktfuehrer-StilundBudget-L.jpg · geschätzte Kosten: 0.94 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Einordnung:** App-Funktionen, Preise und Datenschutz sind Vorgaben des Auftrags, keine von mir geprüften Produkteigenschaften. Die Unterschiede zum Marktführer beziehen sich auf die vorliegenden Bildschirmfotos. Die Google-Fonts-Familien kenne ich aus dem Gedächtnis; ihre Verfügbarkeit habe ich nicht live geprüft. Einrichtungspreise, Räume und Nutzungsstände sind illustrative Beispieldaten. Die gestalterische und wirtschaftliche Wirkung ist eine Entwurfshypothese, keine gemessene Verbesserung.

```json
{
  "name": "Bugholz & Siebdruck",
  "inspiration": "Gebogene Holzstühle, farbige Möbellacke, historische Einrichtungskataloge und die überlappenden Farbmuster eines Polsterateliers. Die beiden Markenzeichen sind der aus einer durchgehenden Linie gebogene Stuhl und der beweglich wirkende Fächer aus fünf Farbzungen.",
  "text": "Wohnidee soll wie ein Einrichtungskatalog aussehen, in dem man tatsächlich etwas planen kann: große eigenwillige Überschriften, flächige Raumillustrationen, kräftige Lackfarben und asymmetrische Ecken statt austauschbarer App-Karten. Der Wechsel aus großzügigen Bildflächen und präzisen Preisaufstellungen macht den Unterschied zwischen einer hübschen Wohnidee und einem umsetzbaren Vorhaben sichtbar.",
  "fonts": ["Albert Sans", "Fraunces"],
  "vars": {
    "--bg": "#F1F7FA",
    "--fg": "#102E38",
    "--mute": "#49636E",
    "--ac": "#00676B",
    "--ac2": "#FFABC8",
    "--card": "#FFFFFF",
    "--line": "#ABC3CA",
    "--tint": "#BDEDE6",
    "--onac": "#FFFFFF",
    "--radius": "0 28px 0 28px",
    "--font": "'Albert Sans', sans-serif",
    "--font-head": "'Fraunces', serif",
    "--mono": "'Albert Sans', sans-serif",
    "--hw": "600",
    "--tt": "uppercase",
    "--bw": "2px",
    "--sh": "none",
    "--deco": "underline"
  }
}
```

## 2. Bildschirmvarianten

### Startseite – A1 – Der Einrichtungskatalog

Statt sechs gleichwertiger Werkzeugkacheln und eines PRO-Abzeichens eröffnet eine große Raumillustration mit Stuhlsignet und Farbfächer den einzigen entscheidenden Handlungspfad: ein Zimmer fotografieren.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:49px;left:22px;right:22px;display:flex;align-items:center;gap:9px">
    <svg width="38" height="43" viewBox="0 0 40 46" fill="none" stroke="var(--ac)" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round">
      <path d="M7 42V14C7 1 29 1 29 14V24H12C5 24 5 32 12 32H29C36 32 36 24 29 24M12 32L9 42M28 32L32 42"/>
      <path d="M13 19V14C13 8 23 8 23 14V19"/>
    </svg>
    <strong style="font:var(--hw) 30px/1 var(--font-head);letter-spacing:-1.2px">Wohnidee</strong>
    <span style="margin-left:auto;text-align:right;font-size:13px;font-weight:600;line-height:1.2">3 Vorschläge<br>gratis</span>
  </header>
  <svg style="position:absolute;top:115px;left:0" width="370" height="278" viewBox="0 0 370 278" aria-label="Illustration eines hellen Wohnzimmers mit Sofa, Lesesessel und Fenster">
    <path fill="var(--tint)" d="M0 0H255Q370 0 370 115V278H0Z"/>
    <path fill="var(--card)" d="M218 184V84A55 55 0 0 1 328 84V184Z"/>
    <path stroke="var(--line)" stroke-width="3" d="M273 29V184M218 99H328"/>
    <path fill="var(--ac2)" d="M0 205H370V278H0Z"/>
    <path fill="var(--bg)" d="M50 223H290L350 260H14Z"/>
    <path fill="var(--ac)" d="M0 133Q0 111 22 111H151Q177 111 177 136V191H0Z"/>
    <path fill="var(--fg)" d="M0 172H193V211H0Z"/>
    <path fill="var(--ac)" d="M0 165H171Q195 165 195 190V195H0Z"/>
    <path fill="var(--ac2)" d="M35 127L82 132L77 170L30 165Z"/>
    <path stroke="var(--fg)" stroke-width="5" d="M17 207V221M173 207V221M104 0V38"/>
    <path fill="var(--fg)" d="M73 63Q78 35 104 35Q130 35 135 63Z"/>
    <path fill="var(--card)" d="M95 63A9 9 0 0 0 113 63Z"/>
    <path fill="var(--ac2)" d="M232 175V140Q232 116 255 116H287Q310 116 310 140V175Z"/>
    <path fill="var(--fg)" d="M223 174Q223 158 239 158H305Q321 158 321 174V194H223Z"/>
    <path stroke="var(--fg)" stroke-width="5" stroke-linecap="round" fill="none" d="M232 224V154Q232 142 242 142M311 224V154Q311 142 301 142M244 194L242 224M299 194L302 224"/>
    <ellipse cx="145" cy="222" rx="52" ry="10" fill="var(--card)"/>
    <path stroke="var(--fg)" stroke-width="4" d="M111 226L105 248M176 226L182 248"/>
    <path fill="var(--tint)" d="M132 218L128 202H153L149 218Z"/>
    <path stroke="var(--ac)" stroke-width="2" fill="none" d="M140 202V180M140 195Q123 181 120 191M140 187Q152 170 158 181"/>
  </svg>
  <svg style="position:absolute;top:336px;right:12px" width="122" height="91" viewBox="0 0 122 91" aria-label="Markenzeichen: fünf aufgefächerte Farbproben">
    <g transform="translate(61 78)">
      <path transform="rotate(-65)" fill="var(--card)" stroke="var(--line)" d="M-11 0V-63H11V0Q0 15-11 0"/>
      <path transform="rotate(-33)" fill="var(--tint)" d="M-11 0V-63H11V0Q0 15-11 0"/>
      <path fill="var(--ac)" d="M-11 0V-63H11V0Q0 15-11 0"/>
      <path transform="rotate(33)" fill="var(--ac2)" d="M-11 0V-63H11V0Q0 15-11 0"/>
      <path transform="rotate(65)" fill="var(--fg)" d="M-11 0V-63H11V0Q0 15-11 0"/>
      <circle r="4" fill="var(--card)"/>
    </g>
  </svg>
  <main style="position:absolute;top:417px;left:24px;right:22px">
    <h1 style="margin:0;font:var(--hw) 46px/1.01 var(--font-head);letter-spacing:-1.8px">Ein Plan für<br>dein Zimmer.</h1>
    <p style="margin:17px 0 0;font-size:17px;line-height:1.4">Was kann bleiben? Was passt dazu?<br>Und was kostet die Veränderung?</p>
    <section style="margin-top:26px;display:flex;align-items:center;gap:14px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:17px 19px;font-weight:700;font-size:18px">
      <svg width="28" height="24" viewBox="0 0 30 25" fill="none" stroke="var(--onac)" stroke-width="2">
        <path d="M2 6H8L11 2H19L22 6H28V23H2Z"/><circle cx="15" cy="14" r="5"/>
      </svg>
      Zimmer fotografieren
      <span style="margin-left:auto;font-size:22px">→</span>
    </section>
    <section style="padding:17px 0 0 19px;font-weight:600;color:var(--ac);text-decoration:var(--deco);text-underline-offset:4px">Foto auswählen</section>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:92px;background:var(--fg);color:var(--onac);display:flex;justify-content:space-around;align-items:flex-start;padding-top:22px;box-sizing:border-box;font-size:15px">
    <strong style="color:var(--ac2);position:relative"><svg style="position:absolute;top:-15px;left:1px" width="34" height="10"><path d="M1 9Q17 -5 33 9" stroke="var(--ac2)" stroke-width="3" fill="none"/></svg>Start</strong>
    <span>Meine Räume</span><span>Profil</span>
  </nav>
</div>
```

### Startseite – A2 – Erst die Frage, dann das Foto

Anstelle eines Werkzeugkatalogs stellt die Startseite zwei konkrete Nutzenfragen, bietet den Fotoeinstieg vor dem Bild an und demonstriert darunter anhand einer aufgeschlagenen Musterseite, was ein Vorschlag enthält.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:48px;left:24px;right:23px;display:flex;align-items:center;gap:9px">
    <svg width="35" height="40" viewBox="0 0 40 46" fill="none" stroke="var(--ac)" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round">
      <path d="M7 42V14C7 1 29 1 29 14V24H12C5 24 5 32 12 32H29C36 32 36 24 29 24M12 32L9 42M28 32L32 42M13 19V14C13 8 23 8 23 14V19"/>
    </svg>
    <strong style="font:var(--hw) 28px/1 var(--font-head);letter-spacing:-1px">Wohnidee</strong>
    <span style="margin-left:auto;font-size:15px;font-weight:600">Menü</span>
    <svg width="26" height="26" viewBox="0 0 26 26" fill="none" stroke="var(--fg)" stroke-width="2.2">
      <path d="M3 13V9Q3 3 9 3H23M3 13H23M3 23H17Q23 23 23 17"/>
    </svg>
  </header>
  <main style="position:absolute;top:132px;left:24px;right:24px">
    <h1 style="font:var(--hw) 51px/.99 var(--font-head);letter-spacing:-2px;margin:0">Was bleibt?<br><span style="color:var(--ac)">Was kostet’s?</span></h1>
    <p style="margin:21px 18px 0 0;font-size:18px;line-height:1.4">Zeig uns dein Zimmer. Du bekommst Einrichtungsideen, Preise und einen Fahrplan.</p>
    <section style="margin-top:26px;display:flex;align-items:center;justify-content:space-between;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:19px 22px;font-size:18px;font-weight:700">
      Zimmer fotografieren
      <svg width="29" height="23" viewBox="0 0 29 23" fill="none" stroke="var(--onac)" stroke-width="2">
        <path d="M1 6H8L11 2H18L21 6H28V22H1Z"/><circle cx="14.5" cy="14" r="5"/>
      </svg>
    </section>
    <section style="margin-top:17px;display:flex;justify-content:space-between;align-items:center">
      <strong style="color:var(--ac);text-decoration:var(--deco);text-underline-offset:4px">Foto auswählen</strong>
      <span style="font-size:14px">3 Vorschläge gratis</span>
    </section>
  </main>
  <section style="position:absolute;top:486px;left:24px;right:0;height:312px;background:var(--tint);border-radius:var(--radius);overflow:hidden">
    <header style="padding:19px 0 0 19px;font-size:12px;font-weight:700;letter-spacing:1.6px;text-transform:var(--tt)">Ein Beispiel</header>
    <h2 style="font:var(--hw) 29px/1.1 var(--font-head);margin:7px 19px">Wohnzimmer</h2>
    <svg width="190" height="172" viewBox="0 0 190 172" style="position:absolute;left:0;bottom:0" aria-label="Beispielzimmer mit Sofa und Bogenfenster">
      <path fill="var(--card)" d="M23 126V54A41 41 0 0 1 105 54V126Z"/>
      <path stroke="var(--line)" stroke-width="2" d="M64 13V125M23 62H105"/>
      <path fill="var(--ac2)" d="M0 128H190V172H0Z"/>
      <path fill="var(--ac)" d="M0 91Q0 72 19 72H124Q143 72 143 91V126H0Z"/>
      <path fill="var(--fg)" d="M0 107H156V138H0Z"/>
      <path fill="var(--ac)" d="M0 100H140Q156 100 156 118V123H0Z"/>
      <path fill="var(--ac2)" d="M37 80L72 84L68 109L33 105Z"/>
      <path stroke="var(--fg)" stroke-width="4" d="M16 138V150M138 138V150M166 19V128"/>
      <path fill="var(--fg)" d="M143 39Q146 14 166 14Q186 14 189 39Z"/>
    </svg>
    <svg style="position:absolute;right:12px;top:15px" width="108" height="91" viewBox="0 0 122 91" aria-label="Fünf Farbproben">
      <g transform="translate(61 78)">
        <path transform="rotate(-65)" fill="var(--card)" d="M-11 0V-63H11V0Q0 15-11 0"/>
        <path transform="rotate(-33)" fill="var(--tint)" stroke="var(--ac)" d="M-11 0V-63H11V0Q0 15-11 0"/>
        <path fill="var(--ac)" d="M-11 0V-63H11V0Q0 15-11 0"/>
        <path transform="rotate(33)" fill="var(--ac2)" d="M-11 0V-63H11V0Q0 15-11 0"/>
        <path transform="rotate(65)" fill="var(--fg)" d="M-11 0V-63H11V0Q0 15-11 0"/>
        <circle r="4" fill="var(--card)"/>
      </g>
    </svg>
    <aside style="position:absolute;top:123px;left:202px;right:12px">
      <strong style="font-size:17px">Das Sofa bleibt.</strong>
      <p style="margin:9px 0 20px;font-size:15px">4 Schritte<br>5 passende Farben</p>
      <span style="font-size:13px">Geschätzt</span>
      <section style="font:var(--hw) 23px/1.2 var(--font-head)">120–180 €</section>
    </aside>
  </section>
  <footer style="position:absolute;bottom:18px;left:24px;color:var(--mute);font-size:13px">Beispiel, kein persönlicher Vorschlag</footer>
</div>
```

### Stil und Budget – A1 – Die Mustermappe

Statt eines dreispaltigen Bilderrasters mit separatem Fortschrittsassistenten verbindet eine große, durchblätterbare Stilprobe die Materialwirkung unmittelbar mit der persönlichen Budgetgrenze.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:49px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <strong style="color:var(--ac)">← Foto ändern</strong>
    <span style="font-size:15px">Wohnzimmer</span>
  </header>
  <main style="position:absolute;left:23px;right:23px;top:100px">
    <h1 style="font:var(--hw) 38px/1.06 var(--font-head);margin:0;letter-spacing:-1.2px">Wie soll es<br>sich anfühlen?</h1>
    <section style="height:239px;margin-top:23px;position:relative;background:var(--tint);border-radius:var(--radius);overflow:hidden">
      <svg width="344" height="148" viewBox="0 0 344 148" aria-label="Nordische Stilprobe mit hellem Holz, Bogenstuhl und Textilmuster">
        <path fill="var(--card)" d="M0 0H139V148H0Z"/>
        <path fill="var(--ac2)" d="M139 0H210V148H139Z"/>
        <path fill="var(--ac)" d="M210 0H344V148H210Z"/>
        <path stroke="var(--line)" stroke-width="2" fill="none" d="M12 0Q31 46 14 86T17 148M30 0Q55 37 35 87T41 148M52 0Q77 48 56 89T65 148M78 0Q99 44 82 91T86 148M109 0Q129 50 108 91T113 148"/>
        <g stroke="var(--tint)" stroke-width="2" fill="none">
          <path d="M209 25L232 2L255 25L278 2L301 25L324 2L347 25M209 48L232 25L255 48L278 25L301 48L324 25L347 48M209 71L232 48L255 71L278 48L301 71L324 48L347 71M209 94L232 71L255 94L278 71L301 94L324 71L347 94M209 117L232 94L255 117L278 94L301 117L324 94L347 117M209 140L232 117L255 140L278 117L301 140L324 117L347 140"/>
        </g>
        <g stroke="var(--fg)" stroke-width="6" stroke-linecap="round" stroke-linejoin="round" fill="none">
          <path d="M102 132V51C102 8 174 8 174 51V85H117C96 85 96 103 117 103H179C198 103 198 85 174 85M119 103L112 132M172 103L181 132"/>
          <path d="M117 72V51C117 27 159 27 159 51V72"/>
        </g>
      </svg>
      <section style="position:absolute;left:16px;right:16px;top:160px;display:flex;align-items:center;justify-content:space-between">
        <span style="font-size:27px;color:var(--ac)">←</span>
        <strong style="font:var(--hw) 29px/1.2 var(--font-head)">Nordisch</strong>
        <span style="font-size:27px;color:var(--ac)">→</span>
      </section>
      <section style="position:absolute;bottom:13px;left:0;right:0;text-align:center;font-size:14px">Helles Holz, klare Linien, weiche Stoffe</section>
    </section>
    <section style="display:flex;justify-content:space-between;margin-top:13px;font-size:15px">
      <span>Stil 3 von 16</span>
      <strong style="color:var(--ac);text-decoration:var(--deco);text-underline-offset:4px">Alle Stile ansehen</strong>
    </section>
    <section style="margin-top:32px">
      <strong style="font-size:18px">Dein Budget für den Raum</strong>
      <section style="margin-top:10px;border-bottom:var(--bw) solid var(--fg);display:flex;align-items:center;justify-content:space-between;padding-bottom:9px">
        <span style="font-size:30px;color:var(--ac);padding:0 13px">−</span>
        <strong style="font:var(--hw) 44px/1.1 var(--font-head);font-variant-numeric:tabular-nums">200 €</strong>
        <span style="font-size:30px;color:var(--ac);padding:0 13px">+</span>
      </section>
      <p style="margin:10px 0;font-size:14px;color:var(--mute)">Für die Planung zählen die geschätzten Kosten, nicht der Wert deiner vorhandenen Möbel.</p>
    </section>
  </main>
  <footer style="position:absolute;bottom:37px;left:23px;right:23px">
    <section style="margin-bottom:12px;font-size:14px;font-weight:600">Noch 3 kostenlose Vorschläge</section>
    <section style="background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;justify-content:space-between;padding:18px 20px;font-size:18px;font-weight:700">Vorschlag erstellen <span>→</span></section>
  </footer>
</div>
```

### Stil und Budget – A2 – Erst die Kostengrenze

Der Bildschirm beginnt nicht mit einer Fotogalerie, sondern mit einer direkt bearbeitbaren Budgetangabe und stellt darunter die Stile als vergleichbares Verzeichnis mit individuellen Materialproben gegenüber.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <section style="position:absolute;top:0;left:0;right:0;height:266px;background:var(--fg);color:var(--onac);border-radius:var(--radius)">
    <header style="position:absolute;top:49px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
      <strong style="color:var(--tint)">← Zurück</strong>
      <span style="font-size:15px">Wohnzimmer</span>
    </header>
    <h1 style="margin:0;position:absolute;top:101px;left:23px;font:var(--hw) 30px/1.1 var(--font-head)">Wie viel darf es kosten?</h1>
    <section style="position:absolute;left:23px;right:23px;top:149px;border-bottom:var(--bw) solid var(--tint);padding-bottom:9px;display:flex;align-items:baseline;justify-content:space-between">
      <strong style="font:var(--hw) 53px/1 var(--font-head);color:var(--ac2)">200 €</strong>
      <span style="font-size:15px;text-decoration:var(--deco);text-underline-offset:4px">Betrag ändern</span>
    </section>
    <p style="position:absolute;left:23px;bottom:20px;margin:0;font-size:14px">Budget für neue Möbel und Materialien</p>
  </section>
  <main style="position:absolute;top:300px;left:23px;right:23px">
    <header style="display:flex;justify-content:space-between;align-items:baseline">
      <h2 style="font:var(--hw) 32px/1.1 var(--font-head);margin:0">Dein Stil</h2>
      <strong style="font-size:14px;color:var(--ac);text-decoration:var(--deco);text-underline-offset:4px">Alle 16 Stile</strong>
    </header>
    <section style="margin-top:17px;border-top:1px solid var(--line);display:flex;align-items:center;gap:16px;height:70px">
      <svg width="65" height="43" viewBox="0 0 65 43">
        <path fill="var(--card)" d="M0 0H65V43H0Z"/>
        <path fill="var(--line)" d="M0 0H22V43H0Z"/>
        <path stroke="var(--fg)" stroke-width="2" fill="none" d="M12 35V16Q12 7 22 7H47M34 8V35M25 25H54"/>
      </svg>
      <section><strong style="font-size:18px">Japandi</strong><br><span style="font-size:14px">Ruhig und reduziert</span></section>
    </section>
    <section style="display:flex;align-items:center;gap:16px;height:83px;background:var(--tint);border-left:5px solid var(--ac);padding-left:8px">
      <svg width="57" height="47" viewBox="0 0 57 47">
        <path fill="var(--card)" d="M0 0H57V47H0Z"/>
        <path fill="var(--ac2)" d="M37 0H57V47H37Z"/>
        <path stroke="var(--ac)" stroke-width="3" fill="none" d="M10 40V16C10 2 34 2 34 16V26H16C9 26 9 32 16 32H37M18 32L15 40M34 32L37 40"/>
      </svg>
      <section><strong style="font-size:19px">Nordisch</strong><br><span style="font-size:14px">Hell und wohnlich</span></section>
      <svg style="margin-left:auto;margin-right:14px" width="25" height="22" viewBox="0 0 25 22"><path d="M2 11L9 18L23 3" fill="none" stroke="var(--ac)" stroke-width="3.5"/></svg>
    </section>
    <section style="display:flex;align-items:center;gap:16px;height:70px;border-bottom:1px solid var(--line)">
      <svg width="65" height="43" viewBox="0 0 65 43">
        <path fill="var(--ac2)" d="M0 0H65V43H0Z"/>
        <path fill="var(--fg)" d="M0 0H25V43H0Z"/>
        <path fill="var(--card)" d="M13 25A16 16 0 0 1 45 25Z"/>
        <path stroke="var(--fg)" stroke-width="2" d="M29 25V38M20 38H38"/>
      </svg>
      <section><strong style="font-size:18px">Mid-Century</strong><br><span style="font-size:14px">Runde Formen, Kontraste</span></section>
    </section>
    <section style="display:flex;align-items:center;gap:16px;height:70px">
      <svg width="65" height="43" viewBox="0 0 65 43">
        <path fill="var(--fg)" d="M0 0H65V43H0Z"/>
        <path stroke="var(--line)" stroke-width="1.5" d="M0 11H65M0 22H65M0 33H65M15 0V11M45 0V11M30 11V22M15 22V33M45 22V33M30 33V43"/>
      </svg>
      <section><strong style="font-size:18px">Industrial</strong><br><span style="font-size:14px">Markant und geradlinig</span></section>
    </section>
  </main>
  <footer style="position:absolute;bottom:35px;left:23px;right:23px">
    <p style="margin:0 0 11px;font-size:14px">Du nutzt einen von 3 Gratisvorschlägen.</p>
    <section style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:18px 20px;display:flex;justify-content:space-between;font-weight:700;font-size:18px">Für 200 € planen <span>→</span></section>
  </footer>
</div>
```

### Ergebnis – A1 – Die bewohnbare Einkaufsliste

Anstelle eines bildschirmfüllenden Vorher-nachher-Vergleichs mit Speichern als Hauptaktion stehen der erhaltenswerte Bestand, fünf zugeordnete Farben und eine vollständig bezifferte Schrittfolge im Vordergrund.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:48px;left:23px;right:23px;display:flex;justify-content:space-between">
    <strong style="color:var(--ac)">← Zurück</strong>
    <span style="font-size:15px">Wohnzimmer · Nordisch</span>
  </header>
  <main style="position:absolute;top:94px;left:23px;right:23px">
    <h1 style="font:var(--hw) 39px/1.03 var(--font-head);letter-spacing:-1.4px;margin:0">Mehr Licht<br>für die Leseecke.</h1>
    <section style="margin-top:20px;padding:12px 0 12px 14px;border-left:5px solid var(--ac);background:var(--tint)">
      <strong>Das bleibt</strong>
      <p style="margin:3px 0 0;font-size:15px">Sofa, Sessel und das offene Regal.</p>
    </section>
    <h2 style="font:var(--hw) 23px/1.2 var(--font-head);margin:22px 0 10px">Deine Farbkarte</h2>
    <section style="display:flex;height:51px;align-items:flex-end">
      <span style="width:20%;height:44px;background:var(--card);border:1px solid var(--line);box-sizing:border-box"></span>
      <span style="width:20%;height:51px;background:var(--tint)"></span>
      <span style="width:20%;height:47px;background:var(--ac)"></span>
      <span style="width:20%;height:42px;background:var(--ac2)"></span>
      <span style="width:20%;height:48px;background:var(--fg);border-radius:var(--radius)"></span>
    </section>
    <section style="display:grid;grid-template-columns:repeat(5,1fr);font-size:13px;margin-top:6px;text-align:center">
      <span>Eisweiß</span><span>Gischt</span><span>Petrol</span><span>Rosa</span><span>Tinte</span>
    </section>
    <section style="margin-top:26px;display:flex;align-items:baseline;justify-content:space-between;border-bottom:var(--bw) solid var(--fg);padding-bottom:7px">
      <strong style="font:var(--hw) 25px/1.2 var(--font-head)">Vier Schritte</strong>
      <span style="font-size:13px">Preisschätzung</span>
    </section>
    <section style="display:grid;grid-template-columns:34px 1fr auto;align-items:center;min-height:43px;border-bottom:1px solid var(--line);font-size:15px">
      <strong style="font:var(--hw) 21px var(--font-head);color:var(--ac)">1.</strong><span>Sessel zum Fenster drehen</span><strong>0 €</strong>
    </section>
    <section style="display:grid;grid-template-columns:34px 1fr auto;align-items:center;min-height:43px;border-bottom:1px solid var(--line);font-size:15px">
      <strong style="font:var(--hw) 21px var(--font-head);color:var(--ac)">2.</strong><span>Wand in Gischt streichen</span><strong>45–65 €</strong>
    </section>
    <section style="display:grid;grid-template-columns:34px 1fr auto;align-items:center;min-height:43px;border-bottom:1px solid var(--line);font-size:15px">
      <strong style="font:var(--hw) 21px var(--font-head);color:var(--ac)">3.</strong><span>Leselampe ergänzen</span><strong>60–90 €</strong>
    </section>
    <section style="display:grid;grid-template-columns:34px 1fr auto;align-items:center;min-height:43px;border-bottom:1px solid var(--line);font-size:15px">
      <strong style="font:var(--hw) 21px var(--font-head);color:var(--ac)">4.</strong><span>Kissenbezug in Rosa</span><strong>15–25 €</strong>
    </section>
    <section style="display:flex;align-items:baseline;justify-content:space-between;margin-top:14px">
      <strong style="font-size:17px">Gesamt, geschätzt</strong>
      <strong style="font:var(--hw) 27px var(--font-head);color:var(--ac)">120–180 €</strong>
    </section>
    <p style="margin:3px 0;font-size:14px;color:var(--mute)">Dein Budget: 200 €</p>
  </main>
  <footer style="position:absolute;left:23px;right:23px;bottom:36px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:18px 20px;display:flex;justify-content:space-between;font-size:18px;font-weight:700">
    Fahrplan übernehmen <span>→</span>
  </footer>
</div>
```

### Ergebnis – A2 – Die Kostenkomposition

Ein Budgetdiagramm mit sichtbar reserviertem Spielraum ersetzt den Bildschieber, während proportional lange Kostenbalken die finanziellen Schwerpunkte des Vorschlags offenlegen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <section style="position:absolute;top:0;left:0;right:0;height:285px;background:var(--fg);color:var(--onac);border-radius:var(--radius)">
    <header style="position:absolute;top:48px;left:23px;right:23px;display:flex;justify-content:space-between;font-size:15px">
      <strong style="color:var(--tint)">← Zurück</strong><span>Wohnzimmer · Nordisch</span>
    </header>
    <h1 style="position:absolute;top:90px;left:23px;font:var(--hw) 24px/1.2 var(--font-head);margin:0">Deine neue Leseecke</h1>
    <section style="position:absolute;top:126px;left:23px;color:var(--ac2);font:var(--hw) 49px/1 var(--font-head);letter-spacing:-1.4px">120–180 €</section>
    <section style="position:absolute;top:183px;left:23px;font-size:14px">Geschätzte Gesamtkosten</section>
    <section style="position:absolute;top:215px;left:23px;right:23px;height:15px;background:var(--mute);display:flex">
      <span style="width:60%;background:var(--tint)"></span>
      <span style="width:30%;background:var(--ac2)"></span>
    </section>
    <section style="position:absolute;top:238px;left:23px;right:23px;display:flex;justify-content:space-between;font-size:13px">
      <span>0 €</span><span>Bis zu 180 €</span><strong>Budget 200 €</strong>
    </section>
  </section>
  <main style="position:absolute;top:308px;left:23px;right:23px">
    <section style="display:flex;gap:15px;align-items:center">
      <svg width="90" height="68" viewBox="0 0 90 68" aria-label="Sofa und Sessel bleiben erhalten">
        <path fill="var(--tint)" d="M0 0H90V68H0Z"/>
        <path fill="var(--ac)" d="M4 33Q4 22 15 22H48Q59 22 59 33V51H4Z"/>
        <path fill="var(--fg)" d="M2 40H62V54H2Z"/>
        <path stroke="var(--fg)" stroke-width="3" d="M9 54V61M55 54V61"/>
        <path fill="var(--ac2)" d="M62 39V27A11 11 0 0 1 84 27V48H62Z"/>
        <path fill="none" stroke="var(--fg)" stroke-width="3" d="M62 61V41H85V61M62 49H85"/>
      </svg>
      <section style="flex:1">
        <strong style="font:var(--hw) 21px var(--font-head)">Behalten</strong>
        <p style="margin:3px 0 0;font-size:15px">Sofa, Sessel und Regal passen zum neuen Stil.</p>
      </section>
    </section>
    <h2 style="margin:22px 0 9px;font:var(--hw) 23px/1.2 var(--font-head)">Was kostet wie viel?</h2>
    <section style="display:grid;grid-template-columns:1fr auto;gap:5px 4px;font-size:15px;align-items:baseline">
      <span>1. Sessel zum Fenster drehen</span><strong>0 €</strong>
      <span style="grid-column:1/3;height:1px;background:var(--line);margin-bottom:6px"></span>
      <span>2. Wand in Gischt streichen</span><strong>45–65 €</strong>
      <span style="grid-column:1/3;height:7px;background:var(--ac);width:72.22%;margin-bottom:7px"></span>
      <span>3. Leselampe ergänzen</span><strong>60–90 €</strong>
      <span style="grid-column:1/3;height:7px;background:var(--ac);width:100%;margin-bottom:7px"></span>
      <span>4. Kissenbezug in Rosa</span><strong>15–25 €</strong>
      <span style="grid-column:1/3;height:7px;background:var(--ac);width:27.78%"></span>
    </section>
    <p style="margin:7px 0 0;font-size:12px;color:var(--mute)">Balken zeigen jeweils die obere Preisschätzung.</p>
    <section style="margin-top:20px;display:flex;align-items:center;gap:12px">
      <strong style="font:var(--hw) 19px var(--font-head)">Farben</strong>
      <span style="height:33px;flex:1;display:flex">
        <span style="flex:1;background:var(--card);border:1px solid var(--line)" title="Eisweiß"></span>
        <span style="flex:1;background:var(--tint)" title="Gischt"></span>
        <span style="flex:1;background:var(--ac)" title="Petrol"></span>
        <span style="flex:1;background:var(--ac2)" title="Rosa"></span>
        <span style="flex:1;background:var(--fg)" title="Tinte"></span>
      </span>
    </section>
    <p style="margin:6px 0 0;font-size:13px">Eisweiß · Gischt · Petrol · Rosa · Tinte</p>
  </main>
  <footer style="position:absolute;bottom:36px;left:23px;right:23px;padding:18px 20px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-size:18px;font-weight:700;display:flex;justify-content:space-between">Diesen Plan umsetzen <span>→</span></footer>
</div>
```

### Menüleiste – A1 – Der gebogene Registergriff

Drei ausgeschriebene Ziele auf einem dunklen Sockel mit einem gebogenen aktiven Registergriff ersetzen die vier kleinteiligen Symbolreiter und den farblich überbetonten Erstellen-Reiter.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:50px;left:23px;right:23px;display:flex;align-items:center;gap:10px">
    <svg width="33" height="38" viewBox="0 0 40 46" fill="none" stroke="var(--ac)" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round">
      <path d="M7 42V14C7 1 29 1 29 14V24H12C5 24 5 32 12 32H29C36 32 36 24 29 24M12 32L9 42M28 32L32 42M13 19V14C13 8 23 8 23 14V19"/>
    </svg>
    <strong style="font:var(--hw) 27px var(--font-head)">Wohnidee</strong>
  </header>
  <main style="position:absolute;top:132px;left:23px;right:23px">
    <h1 style="font:var(--hw) 43px/1.05 var(--font-head);letter-spacing:-1.5px;margin:0">Meine Räume</h1>
    <p style="font-size:17px;margin:13px 0 29px">Hier geht es weiter.</p>
    <section style="background:var(--tint);border-radius:var(--radius);padding:20px 18px 23px">
      <header style="display:flex;justify-content:space-between;align-items:baseline">
        <strong style="font:var(--hw) 25px var(--font-head)">Wohnzimmer</strong><span style="font-size:14px">1 von 4</span>
      </header>
      <svg width="307" height="46" viewBox="0 0 307 46" style="display:block;margin:15px 0" aria-label="Ein von vier Schritten erledigt">
        <path fill="var(--ac)" d="M0 0H71V46H0Z"/>
        <path fill="var(--card)" d="M79 0H150V46H79ZM158 0H229V46H158ZM237 0H307V46H237Z"/>
        <path stroke="var(--onac)" stroke-width="3" fill="none" d="M24 23L33 32L49 14"/>
        <g font-family="var(--font)" font-size="17" text-anchor="middle" fill="var(--fg)">
          <text x="114" y="29">2</text><text x="193" y="29">3</text><text x="272" y="29">4</text>
        </g>
      </svg>
      <p style="margin:0 0 5px;font-size:14px">Als Nächstes</p>
      <strong style="font-size:19px">Wand in Gischt streichen</strong>
      <section style="margin-top:22px;color:var(--ac);font-weight:700;display:flex;justify-content:space-between">Fahrplan öffnen <span>→</span></section>
    </section>
    <section style="margin-top:30px;padding:18px 0;border-top:var(--bw) solid var(--fg);display:flex;justify-content:space-between;align-items:center">
      <strong style="font:var(--hw) 24px var(--font-head)">Schlafzimmer</strong>
      <span>2 von 5 →</span>
    </section>
    <section style="padding:18px 0;border-top:1px solid var(--line);border-bottom:1px solid var(--line);display:flex;justify-content:space-between;align-items:center">
      <strong style="font:var(--hw) 24px var(--font-head)">Flur</strong>
      <span>3 von 3 →</span>
    </section>
    <section style="margin-top:27px;font-size:17px;font-weight:700;color:var(--ac)">+ Neues Zimmer fotografieren</section>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:92px;background:var(--fg);color:var(--onac);display:flex;justify-content:space-around;align-items:flex-start;padding-top:22px;box-sizing:border-box;font-size:15px">
    <span>Start</span>
    <strong style="color:var(--ac2);position:relative">
      <svg style="position:absolute;top:-15px;left:31px" width="34" height="10" viewBox="0 0 34 10"><path d="M1 9Q17 -5 33 9" stroke="var(--ac2)" stroke-width="3" fill="none"/></svg>
      Meine Räume
    </strong>
    <span>Profil</span>
  </nav>
</div>
```

### Menüleiste – A2 – Das ausklappbare Inhaltsverzeichnis

Statt einer dauerhaft belegten unteren Symbolleiste bietet eine über den Kopf erreichbare, aufgeklappte Menüfläche drei große Textziele und einen getrennten Direkteinstieg zur Kamera.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <section style="position:absolute;left:0;right:0;top:0;height:544px;background:var(--fg);color:var(--onac);border-radius:var(--radius)">
    <header style="position:absolute;top:48px;left:23px;right:23px;display:flex;align-items:center;gap:9px">
      <svg width="35" height="40" viewBox="0 0 40 46" fill="none" stroke="var(--tint)" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round">
        <path d="M7 42V14C7 1 29 1 29 14V24H12C5 24 5 32 12 32H29C36 32 36 24 29 24M12 32L9 42M28 32L32 42M13 19V14C13 8 23 8 23 14V19"/>
      </svg>
      <strong style="font:var(--hw) 28px/1 var(--font-head)">Wohnidee</strong>
      <span style="margin-left:auto;font-size:15px">Schließen</span>
      <svg width="25" height="25" viewBox="0 0 25 25" stroke="var(--onac)" stroke-width="2.3"><path d="M4 4L21 21M21 4L4 21"/></svg>
    </header>
    <nav style="position:absolute;top:134px;left:23px;right:23px">
      <section style="height:78px;display:flex;align-items:center;justify-content:space-between;border-top:1px solid var(--mute)">
        <span style="font:var(--hw) 35px var(--font-head)">Start</span>
        <svg width="27" height="26" viewBox="0 0 27 26" stroke="var(--tint)" stroke-width="2" fill="none"><path d="M3 12L13 3L24 12V23H3ZM10 23V16Q10 12 14 12Q18 12 18 16V23"/></svg>
      </section>
      <section style="height:87px;display:flex;align-items:center;justify-content:space-between;border-top:1px solid var(--mute);color:var(--ac2)">
        <span style="font:var(--hw) 35px var(--font-head)">Meine Räume</span>
        <svg width="32" height="29" viewBox="0 0 32 29" fill="none" stroke="var(--ac2)" stroke-width="2.3"><path d="M3 25V12Q3 3 12 3H29V25H3ZM15 3V25M15 13H29"/></svg>
      </section>
      <section style="height:78px;display:flex;align-items:center;justify-content:space-between;border-top:1px solid var(--mute);border-bottom:1px solid var(--mute)">
        <span style="font:var(--hw) 35px var(--font-head)">Profil</span>
        <svg width="29" height="29" viewBox="0 0 29 29" fill="none" stroke="var(--tint)" stroke-width="2.2"><path d="M10 8A5 5 0 1 0 20 8A5 5 0 1 0 10 8M3 26Q3 16 15 16Q27 16 27 26Z"/></svg>
      </section>
      <section style="margin-top:33px;display:flex;align-items:center;gap:14px;padding:17px 18px;background:var(--tint);color:var(--fg);border-radius:var(--radius);font-size:17px;font-weight:700">
        <svg width="28" height="24" viewBox="0 0 30 25" fill="none" stroke="var(--fg)" stroke-width="2">
          <path d="M2 6H8L11 2H19L22 6H28V23H2Z"/><circle cx="15" cy="14" r="5"/>
        </svg>
        Zimmer fotografieren <span style="margin-left:auto">→</span>
      </section>
    </nav>
  </section>
  <main style="position:absolute;top:581px;left:23px;right:23px">
    <header style="font-size:13px;color:var(--mute);letter-spacing:1.4px;font-weight:700;text-transform:var(--tt)">Zuletzt geöffnet</header>
    <h2 style="font:var(--hw) 34px var(--font-head);margin:10px 0 4px">Wohnzimmer</h2>
    <p style="margin:0 0 17px;font-size:17px">1 von 4 Schritten erledigt</p>
    <section style="display:flex;gap:5px;height:10px">
      <span style="flex:1;background:var(--ac)"></span><span style="flex:1;background:var(--line)"></span><span style="flex:1;background:var(--line)"></span><span style="flex:1;background:var(--line)"></span>
    </section>
    <section style="margin-top:23px;display:flex;justify-content:space-between;font-weight:700;color:var(--ac)">Zurück zum Fahrplan <span>→</span></section>
  </main>
</div>
```

### Meine Räume – A1 – Das Raumverzeichnis

Die gleich großen Bildkacheln des Marktführers weichen einem nach Arbeitsstand gegliederten Verzeichnis, in dem sich Erledigtes, nächster Schritt und Budget ohne Öffnen eines Raums ablesen lassen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:49px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <span style="font-size:14px;font-weight:700;letter-spacing:1.6px;text-transform:var(--tt)">Wohnidee</span>
    <strong style="color:var(--ac)">+ Neuer Raum</strong>
  </header>
  <main style="position:absolute;top:106px;left:23px;right:23px">
    <h1 style="margin:0;font:var(--hw) 44px/1.05 var(--font-head);letter-spacing:-1.5px">Meine Räume</h1>
    <section style="margin-top:30px">
      <header style="display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--bw) solid var(--fg);padding-bottom:9px">
        <strong style="font-size:16px">In Arbeit</strong><span style="font-size:14px">2 Räume</span>
      </header>
      <article style="padding:21px 0 23px">
        <header style="display:flex;justify-content:space-between;align-items:center">
          <strong style="font:var(--hw) 28px/1.1 var(--font-head)">Wohnzimmer</strong>
          <span style="font-size:24px;color:var(--ac)">→</span>
        </header>
        <section style="display:flex;gap:5px;margin:15px 0 8px;height:18px">
          <span style="flex:1;background:var(--ac)"></span>
          <span style="flex:1;background:var(--tint)"></span>
          <span style="flex:1;background:var(--tint)"></span>
          <span style="flex:1;background:var(--tint);border-radius:var(--radius)"></span>
        </section>
        <section style="display:flex;justify-content:space-between;font-size:14px">
          <strong>1 von 4 erledigt</strong><span>Budget 200 €</span>
        </section>
        <p style="margin:15px 0 0;font-size:16px">Weiter: Wand in Gischt streichen</p>
        <p style="margin:4px 0 0;color:var(--mute);font-size:14px">Gesamtschätzung 120–180 €</p>
      </article>
      <article style="border-top:1px solid var(--line);padding:20px 0 24px">
        <header style="display:flex;justify-content:space-between;align-items:center">
          <strong style="font:var(--hw) 28px/1.1 var(--font-head)">Schlafzimmer</strong>
          <span style="font-size:24px;color:var(--ac)">→</span>
        </header>
        <section style="display:flex;gap:5px;margin:15px 0 8px;height:18px">
          <span style="flex:1;background:var(--ac)"></span>
          <span style="flex:1;background:var(--ac)"></span>
          <span style="flex:1;background:var(--tint)"></span>
          <span style="flex:1;background:var(--tint)"></span>
          <span style="flex:1;background:var(--tint);border-radius:var(--radius)"></span>
        </section>
        <section style="display:flex;justify-content:space-between;font-size:14px">
          <strong>2 von 5 erledigt</strong><span>Budget 300 €</span>
        </section>
        <p style="margin:15px 0 0;font-size:16px">Weiter: Vorhänge auswählen</p>
        <p style="margin:4px 0 0;color:var(--mute);font-size:14px">Gesamtschätzung 210–270 €</p>
      </article>
    </section>
    <section style="margin-top:12px">
      <header style="display:flex;justify-content:space-between;border-bottom:var(--bw) solid var(--fg);padding-bottom:9px">
        <strong>Abgeschlossen</strong><span style="font-size:14px">1 Raum</span>
      </header>
      <article style="display:flex;align-items:center;gap:13px;padding-top:15px">
        <svg width="30" height="26" viewBox="0 0 30 26"><path d="M2 13L12 23L28 3" stroke="var(--ac)" stroke-width="4" fill="none"/></svg>
        <section><strong style="font:var(--hw) 24px var(--font-head)">Flur</strong><br><span style="font-size:14px">3 von 3 · Budget 100 €</span></section>
        <span style="margin-left:auto;font-size:23px;color:var(--ac)">→</span>
      </article>
    </section>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:92px;background:var(--fg);color:var(--onac);display:flex;justify-content:space-around;align-items:flex-start;padding-top:22px;box-sizing:border-box;font-size:15px">
    <span>Start</span>
    <strong style="color:var(--ac2);position:relative"><svg style="position:absolute;top:-15px;left:31px" width="34" height="10"><path d="M1 9Q17 -5 33 9" stroke="var(--ac2)" stroke-width="3" fill="none"/></svg>Meine Räume</strong>
    <span>Profil</span>
  </nav>
</div>
```

### Meine Räume – A2 – Das Budgetbuch

An die Stelle einer Bildsammlung tritt eine vergleichbare Kostenübersicht mit Gesamtrahmen, individuellen Preisspannen und sichtbarem Bearbeitungsstand je Zimmer.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:51px;left:23px;right:23px;display:flex;align-items:center;justify-content:space-between">
    <strong style="font:var(--hw) 26px var(--font-head)">Meine Räume</strong>
    <span style="display:flex;align-items:center;gap:10px;font-weight:600;font-size:15px">Menü
      <svg width="26" height="26" viewBox="0 0 26 26" fill="none" stroke="var(--fg)" stroke-width="2.2"><path d="M3 13V9Q3 3 9 3H23M3 13H23M3 23H17Q23 23 23 17"/></svg>
    </span>
  </header>
  <section style="position:absolute;top:114px;left:0;right:23px;background:var(--tint);border-radius:var(--radius);padding:22px 23px 25px">
    <header style="font-size:15px;font-weight:600">Budget für alle 3 Räume</header>
    <strong style="font:var(--hw) 52px/1.15 var(--font-head);letter-spacing:-1.8px">600 €</strong>
    <section style="font-size:16px;margin-top:8px">Geschätzte Kosten: <strong>375–530 €</strong></section>
    <svg width="318" height="40" viewBox="0 0 318 40" style="display:block;margin-top:12px" aria-label="Schätzung 375 bis 530 Euro bei 600 Euro Gesamtbudget">
      <path fill="var(--card)" d="M0 0H318V17H0Z"/>
      <path fill="var(--ac)" d="M0 0H198.75V17H0Z"/>
      <path fill="var(--ac2)" d="M198.75 0H280.9V17H198.75Z"/>
      <path stroke="var(--fg)" stroke-width="2" d="M317 0V20"/>
      <g fill="var(--fg)" font-size="12" font-family="var(--font)">
        <text x="0" y="36">0 €</text><text x="198.75" y="36" text-anchor="middle">375 €</text><text x="318" y="36" text-anchor="end">600 €</text>
      </g>
    </svg>
  </section>
  <main style="position:absolute;top:357px;left:23px;right:23px">
    <section style="display:flex;gap:17px;font-size:13px;align-items:center;margin-bottom:18px">
      <span style="display:flex;gap:6px;align-items:center"><span style="width:15px;height:11px;background:var(--ac)"></span>Untergrenze</span>
      <span style="display:flex;gap:6px;align-items:center"><span style="width:15px;height:11px;background:var(--ac2)"></span>Preisspanne</span>
    </section>
    <article style="border-top:var(--bw) solid var(--fg);padding:15px 0 19px">
      <header style="display:flex;justify-content:space-between;align-items:baseline">
        <strong style="font:var(--hw) 24px var(--font-head)">Wohnzimmer</strong><span style="font-size:14px">1 von 4 →</span>
      </header>
      <section style="margin:11px 0 7px;height:14px;display:flex;background:var(--line)">
        <span style="width:60%;background:var(--ac)"></span><span style="width:30%;background:var(--ac2)"></span>
      </section>
      <section style="display:flex;justify-content:space-between;font-size:14px"><strong>120–180 €</strong><span>Budget 200 €</span></section>
    </article>
    <article style="border-top:1px solid var(--line);padding:15px 0 19px">
      <header style="display:flex;justify-content:space-between;align-items:baseline">
        <strong style="font:var(--hw) 24px var(--font-head)">Schlafzimmer</strong><span style="font-size:14px">2 von 5 →</span>
      </header>
      <section style="margin:11px 0 7px;height:14px;display:flex;background:var(--line)">
        <span style="width:70%;background:var(--ac)"></span><span style="width:20%;background:var(--ac2)"></span>
      </section>
      <section style="display:flex;justify-content:space-between;font-size:14px"><strong>210–270 €</strong><span>Budget 300 €</span></section>
    </article>
    <article style="border-top:1px solid var(--line);padding:15px 0 19px">
      <header style="display:flex;justify-content:space-between;align-items:baseline">
        <strong style="font:var(--hw) 24px var(--font-head)">Flur</strong><span style="font-size:14px;color:var(--ac)">3 von 3 erledigt →</span>
      </header>
      <section style="margin:11px 0 7px;height:14px;display:flex;background:var(--line)">
        <span style="width:45%;background:var(--ac)"></span><span style="width:35%;background:var(--ac2)"></span>
      </section>
      <section style="display:flex;justify-content:space-between;font-size:14px"><strong>45–80 €</strong><span>Budget 100 €</span></section>
    </article>
  </main>
  <footer style="position:absolute;bottom:34px;left:23px;right:23px;background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:17px 20px;font-size:18px;font-weight:700;display:flex;justify-content:space-between">Neuen Raum planen <span>+</span></footer>
</div>
```

### Fahrplan – A1 – Die abhakbare Arbeitsfolge

Wo der Marktführer das Vorhaben mit einem fertigen Bild und Exportaktionen beendet, beginnt hier die eigentliche Umsetzung mit nummerierten Aufgaben, geschätzten Kosten und einer hervorgehobenen nächsten Handlung.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:49px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <strong style="color:var(--ac)">← Meine Räume</strong>
    <span style="font-size:15px">Wohnzimmer</span>
  </header>
  <main style="position:absolute;top:102px;left:23px;right:23px">
    <h1 style="font:var(--hw) 41px/1.04 var(--font-head);letter-spacing:-1.4px;margin:0">Dein Fahrplan</h1>
    <section style="margin-top:21px;display:flex;justify-content:space-between;align-items:baseline">
      <strong style="font-size:18px">1 von 4 erledigt</strong>
      <span style="font-size:14px">Budget 200 €</span>
    </section>
    <section style="display:flex;height:13px;gap:5px;margin-top:10px">
      <span style="flex:1;background:var(--ac)"></span>
      <span style="flex:1;background:var(--ac2)"></span>
      <span style="flex:1;background:var(--line)"></span>
      <span style="flex:1;background:var(--line)"></span>
    </section>
    <article style="display:grid;grid-template-columns:37px 1fr auto;align-items:center;gap:5px;margin-top:29px;padding-bottom:21px">
      <svg width="29" height="29" viewBox="0 0 29 29">
        <path fill="var(--ac)" d="M0 0H29V29H0Z"/>
        <path stroke="var(--onac)" fill="none" stroke-width="3" d="M5 14L12 21L24 7"/>
      </svg>
      <span style="color:var(--mute);font-size:16px;text-decoration:line-through">1. Sessel zum Fenster drehen</span>
      <span style="font-size:15px">0 €</span>
    </article>
    <article style="background:var(--tint);border-radius:var(--radius);padding:17px 15px 20px">
      <header style="display:flex;justify-content:space-between;align-items:baseline">
        <strong style="font-size:12px;letter-spacing:1.5px;text-transform:var(--tt)">Jetzt dran · 2</strong>
        <strong style="font-size:16px">45–65 €</strong>
      </header>
      <h2 style="font:var(--hw) 26px/1.12 var(--font-head);margin:12px 0 8px">Wand in Gischt streichen</h2>
      <p style="margin:0;font-size:15px;line-height:1.43">Streiche die Wand hinter dem Sessel. Teste den Farbton zuerst an einer kleinen Stelle bei Tageslicht.</p>
      <section style="display:flex;align-items:center;gap:12px;margin-top:18px;font-weight:700;color:var(--ac)">
        <svg width="28" height="28"><path d="M1 1H27V27H1Z" fill="none" stroke="var(--ac)" stroke-width="2"/></svg>
        Als erledigt markieren
      </section>
    </article>
    <article style="margin-top:18px;display:grid;grid-template-columns:37px 1fr auto;align-items:center;gap:5px;min-height:68px;border-bottom:1px solid var(--line)">
      <svg width="28" height="28"><path d="M1 1H27V27H1Z" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      <strong style="font-size:16px">3. Leselampe ergänzen</strong><span style="font-size:15px">60–90 €</span>
    </article>
    <article style="display:grid;grid-template-columns:37px 1fr auto;align-items:center;gap:5px;min-height:68px;border-bottom:1px solid var(--line)">
      <svg width="28" height="28"><path d="M1 1H27V27H1Z" fill="none" stroke="var(--fg)" stroke-width="2"/></svg>
      <strong style="font-size:16px">4. Kissenbezug in Rosa</strong><span style="font-size:15px">15–25 €</span>
    </article>
    <section style="margin-top:22px;display:flex;justify-content:space-between;align-items:baseline">
      <span style="font-size:16px">Gesamt, geschätzt</span>
      <strong style="font:var(--hw) 26px var(--font-head)">120–180 €</strong>
    </section>
  </main>
  <footer style="position:absolute;bottom:40px;left:23px;right:23px;display:flex;justify-content:space-between;color:var(--ac);font-weight:700">
    <span>Vorschlag ansehen</span><span>Farbkarte →</span>
  </footer>
</div>
```

### Fahrplan – A2 – Eine Aufgabe nach der anderen

Eine konkrete Arbeitsanweisung mit Materialillustration, Preisspanne und Abschlussknopf ersetzt das große fertige Ergebnisbild sowie die drei gleichartig gestapelten Exportaktionen.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:48px;left:23px;right:23px;display:flex;justify-content:space-between">
    <strong style="color:var(--ac)">← Wohnzimmer</strong><span style="font-size:15px">Alle 4 Schritte</span>
  </header>
  <section style="position:absolute;top:102px;left:23px;right:23px">
    <section style="display:flex;align-items:center;gap:8px">
      <span style="background:var(--ac);height:9px;flex:1"></span>
      <span style="background:var(--ac2);height:18px;flex:1;border-radius:var(--radius)"></span>
      <span style="background:var(--line);height:9px;flex:1"></span>
      <span style="background:var(--line);height:9px;flex:1"></span>
    </section>
    <section style="margin-top:10px;display:flex;justify-content:space-between;font-size:14px">
      <strong>Schritt 2 von 4</strong><span>1 erledigt</span>
    </section>
  </section>
  <svg style="position:absolute;top:168px;left:0" width="366" height="225" viewBox="0 0 366 225" aria-label="Wandfläche in Gischt hinter dem vorhandenen Sessel">
    <path fill="var(--card)" d="M0 0H281Q366 0 366 85V225H0Z"/>
    <path fill="var(--tint)" d="M0 0H239V183H0Z"/>
    <path fill="var(--line)" d="M0 183H366V225H0Z"/>
    <path fill="var(--bg)" d="M241 163V70A44 44 0 0 1 329 70V163Z"/>
    <path stroke="var(--line)" stroke-width="3" d="M285 26V163M241 96H329"/>
    <path fill="var(--ac2)" d="M58 151V102Q58 78 82 78H148Q172 78 172 102V151Z"/>
    <path fill="var(--fg)" d="M47 150Q47 132 65 132H166Q184 132 184 150V172H47Z"/>
    <path fill="none" stroke="var(--fg)" stroke-width="6" stroke-linecap="round" d="M57 197V121Q57 108 70 108M174 197V121Q174 108 161 108M79 172L76 197M153 172L156 197"/>
    <path fill="var(--ac)" d="M102 99L142 106L136 137L96 130Z"/>
    <path stroke="var(--fg)" stroke-width="3" fill="none" d="M199 34H221V56H186V78"/>
    <path fill="var(--ac)" d="M134 20H204V45H134Z"/>
    <path fill="var(--fg)" d="M181 75H191V108H181Z"/>
    <path fill="var(--card)" d="M216 155H249L244 193H221Z"/>
    <path stroke="var(--ac)" stroke-width="4" d="M216 156H249"/>
  </svg>
  <main style="position:absolute;top:415px;left:23px;right:23px">
    <section style="display:flex;align-items:center;gap:10px">
      <span style="width:32px;height:23px;background:var(--tint);border:1px solid var(--line)"></span>
      <strong style="font-size:15px">Farbton: Gischt</strong>
      <strong style="margin-left:auto;font-size:16px">45–65 €</strong>
    </section>
    <h1 style="font:var(--hw) 35px/1.05 var(--font-head);margin:16px 0 12px;letter-spacing:-.8px">Die Wand hinter<br>dem Sessel streichen.</h1>
    <p style="font-size:16px;line-height:1.45;margin:0">Prüfe die Farbe zuerst bei Tageslicht. Decke den Boden ab und klebe die Kanten ab, bevor du streichst.</p>
    <section style="margin-top:20px;display:flex;align-items:center;justify-content:space-between;padding:17px 19px;background:var(--ac);color:var(--onac);border-radius:var(--radius);font-weight:700;font-size:18px">
      Schritt erledigt
      <svg width="27" height="22" viewBox="0 0 27 22"><path d="M2 10L10 19L25 3" stroke="var(--onac)" stroke-width="3.5" fill="none"/></svg>
    </section>
  </main>
  <footer style="position:absolute;bottom:35px;left:23px;right:23px;border-top:var(--bw) solid var(--fg);padding-top:13px">
    <span style="font-size:13px;color:var(--mute)">Danach · Schritt 3</span>
    <section style="display:flex;justify-content:space-between;margin-top:5px;align-items:baseline">
      <strong style="font-size:18px">Leselampe ergänzen</strong><span>60–90 € →</span>
    </section>
  </footer>
</div>
```

### Profil – A1 – Nutzung vor Verkauf

Statt eines dominanten PRO-Werbebanners zeigt das Profil zuerst den tatsächlichen Gratisstand, stellt anschließend beide Abopreise gleichwertig dar und erklärt die Datenverarbeitung direkt auf derselben Seite.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:49px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <h1 style="font:var(--hw) 39px/1.1 var(--font-head);margin:0;letter-spacing:-1px">Dein Profil</h1>
    <svg width="39" height="44" viewBox="0 0 40 46" fill="none" stroke="var(--ac)" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round">
      <path d="M7 42V14C7 1 29 1 29 14V24H12C5 24 5 32 12 32H29C36 32 36 24 29 24M12 32L9 42M28 32L32 42M13 19V14C13 8 23 8 23 14V19"/>
    </svg>
  </header>
  <main style="position:absolute;top:123px;left:23px;right:23px">
    <section style="background:var(--tint);border-radius:var(--radius);padding:18px 17px 21px">
      <header style="font-size:14px;font-weight:600">Kostenlose Vorschläge</header>
      <section style="display:flex;align-items:baseline;gap:10px;margin-top:4px">
        <strong style="font:var(--hw) 38px/1.15 var(--font-head)">2 von 3</strong>
        <span style="font-size:17px">übrig</span>
      </section>
      <section style="display:flex;gap:7px;height:13px;margin-top:14px">
        <span style="flex:1;background:var(--card);border:1px solid var(--line)"></span>
        <span style="flex:1;background:var(--ac)"></span>
        <span style="flex:1;background:var(--ac);border-radius:var(--radius)"></span>
      </section>
    </section>
    <section style="margin-top:23px">
      <h2 style="font:var(--hw) 25px/1.2 var(--font-head);margin:0 0 9px">Wohnidee im Abo</h2>
      <section style="display:flex;justify-content:space-between;align-items:baseline;border-top:var(--bw) solid var(--fg);padding:11px 0">
        <strong>Jahresabo</strong>
        <span><strong style="font-size:20px">29,99 €</strong> / Jahr</span>
      </section>
      <section style="display:flex;justify-content:space-between;align-items:baseline;border-top:1px solid var(--line);padding:11px 0">
        <strong>Monatsabo</strong>
        <span><strong style="font-size:20px">5,99 €</strong> / Monat</span>
      </section>
      <section style="margin-top:4px;padding:14px 17px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;justify-content:space-between;font-size:17px;font-weight:700">
        Abo-Details ansehen <span>→</span>
      </section>
      <section style="margin-top:13px;font-size:15px;color:var(--ac);font-weight:600;text-decoration:var(--deco);text-underline-offset:3px">Käufe wiederherstellen</section>
    </section>
    <section style="margin-top:23px;padding:15px 0;border-top:1px solid var(--line);border-bottom:1px solid var(--line);display:flex;justify-content:space-between">
      <strong>Sprache</strong><span>Deutsch · 8 Sprachen →</span>
    </section>
    <section style="margin-top:21px">
      <strong style="font:var(--hw) 22px var(--font-head)">Deine Daten</strong>
      <p style="font-size:14px;line-height:1.4;margin:6px 0 12px">Dein Foto wird nur zur Auswertung übertragen und nicht gespeichert. Deine Räume bleiben auf diesem iPhone.</p>
      <section style="display:flex;justify-content:space-between;gap:10px;color:var(--ac);font-weight:600;font-size:14px">
        <span>Datenschutz →</span><span>Nutzungsbedingungen →</span>
      </section>
    </section>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;height:92px;background:var(--fg);color:var(--onac);display:flex;justify-content:space-around;align-items:flex-start;padding-top:22px;box-sizing:border-box;font-size:15px">
    <span>Start</span><span>Meine Räume</span>
    <strong style="color:var(--ac2);position:relative"><svg style="position:absolute;top:-15px;left:2px" width="34" height="10"><path d="M1 9Q17 -5 33 9" stroke="var(--ac2)" stroke-width="3" fill="none"/></svg>Profil</strong>
  </nav>
</div>
```

### Profil – A2 – Das persönliche Datenblatt

Die übliche Einstellungszeilenliste mit Verkaufsbanner wird durch einen redaktionellen Aufbau aus Sprache, verständlichem Datenfluss und einer eigenständigen transparenten Tarifübersicht ersetzt.

```html
<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:16px/1.35 var(--font)">
  <header style="position:absolute;top:49px;left:23px;right:23px;display:flex;justify-content:space-between;align-items:center">
    <strong style="font:var(--hw) 27px var(--font-head)">Wohnidee</strong>
    <span style="display:flex;align-items:center;gap:10px;font-weight:600;font-size:15px">Menü
      <svg width="26" height="26" viewBox="0 0 26 26" fill="none" stroke="var(--fg)" stroke-width="2.2"><path d="M3 13V9Q3 3 9 3H23M3 13H23M3 23H17Q23 23 23 17"/></svg>
    </span>
  </header>
  <main style="position:absolute;top:108px;left:23px;right:23px">
    <h1 style="font:var(--hw) 42px/1.1 var(--font-head);letter-spacing:-1.4px;margin:0">Profil</h1>
    <section style="margin-top:21px;display:flex;justify-content:space-between;align-items:baseline;border-bottom:var(--bw) solid var(--fg);padding-bottom:15px">
      <span style="font-size:16px">App-Sprache</span>
      <strong style="font-size:19px;color:var(--ac)">Deutsch →</strong>
    </section>
    <p style="margin:8px 0 0;font-size:14px;color:var(--mute)">8 Sprachen zur Auswahl</p>
    <section style="margin-top:24px">
      <h2 style="font:var(--hw) 25px/1.15 var(--font-head);margin:0">Was passiert mit dem Foto?</h2>
      <svg width="342" height="83" viewBox="0 0 342 83" style="display:block;margin-top:12px" aria-label="Foto vom iPhone zur Auswertung, keine Fotospeicherung">
        <g stroke="var(--fg)" stroke-width="2.4" fill="none" stroke-linejoin="round">
          <path d="M15 5H47Q53 5 53 11V53Q53 59 47 59H15Q9 59 9 53V11Q9 5 15 5ZM24 52H38"/>
          <path d="M16 17H46V43H16ZM16 37L25 28L33 36L39 30L46 37"/>
          <path d="M129 15H184V48H129ZM138 38V26Q138 20 144 20H170Q176 20 176 26V38M146 48V55M167 48V55M139 55H174"/>
          <path d="M274 16H313V55H274ZM270 16H317M282 16V9H305V16M284 26V45M294 26V45M304 26V45"/>
        </g>
        <g fill="none" stroke="var(--ac)" stroke-width="2.5">
          <path d="M65 32H112M104 24L112 32L104 40M198 32H249M241 24L249 32L241 40"/>
        </g>
        <path d="M268 56L319 5" stroke="var(--ac)" stroke-width="4"/>
        <g font-family="var(--font)" font-size="13" fill="var(--fg)" text-anchor="middle">
          <text x="31" y="79">Foto</text><text x="157" y="79">Auswertung</text><text x="293" y="79">Kein Archiv</text>
        </g>
      </svg>
      <p style="font-size:15px;line-height:1.4;margin:14px 0 0">Das Foto wird nur zur Auswertung übertragen und nicht gespeichert. Deine Räume bleiben auf deinem iPhone.</p>
    </section>
  </main>
  <section style="position:absolute;top:475px;left:0;right:0;height:251px;padding:22px 23px;box-sizing:border-box;background:var(--fg);color:var(--onac);border-radius:var(--radius)">
    <header style="display:flex;justify-content:space-between;align-items:baseline">
      <strong style="font:var(--hw) 27px/1.2 var(--font-head)">Dein Zugang</strong>
      <span style="font-size:14px;color:var(--tint)">Kein aktives Abo</span>
    </header>
    <p style="margin:9px 0 17px;font-size:16px">Noch <strong style="color:var(--ac2)">2 von 3</strong> Vorschlägen gratis.</p>
    <section style="display:flex;align-items:baseline;justify-content:space-between;padding-top:14px;border-top:1px solid var(--mute)">
      <span>Jährliche Zahlung</span><strong style="font-size:19px">29,99 € / Jahr</strong>
    </section>
    <section style="display:flex;align-items:baseline;justify-content:space-between;margin-top:9px">
      <span>Monatliche Zahlung</span><strong style="font-size:19px">5,99 € / Monat</strong>
    </section>
    <section style="margin-top:19px;color:var(--tint);font-weight:700;display:flex;justify-content:space-between;font-size:17px">
      Tarife und Leistungen ansehen <span>→</span>
    </section>
  </section>
  <footer style="position:absolute;bottom:32px;left:23px;right:23px">
    <section style="font-size:15px;color:var(--ac);font-weight:600;text-decoration:var(--deco);text-underline-offset:3px">Käufe wiederherstellen</section>
    <section style="display:flex;justify-content:space-between;margin-top:17px;color:var(--ac);font-size:14px;font-weight:600">
      <span>Datenschutz →</span><span>Nutzungsbedingungen →</span>
    </section>
  </footer>
</div>
```
