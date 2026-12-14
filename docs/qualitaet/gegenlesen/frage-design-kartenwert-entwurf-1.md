# Gegenlesen: frage-design-kartenwert-entwurf-1

Stand: 2026-12-14 20:41 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-kartenwert-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-kartenwert-entwurf/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-kartenwert-entwurf/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-kartenwert-entwurf/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-kartenwert-entwurf/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-kartenwert-entwurf/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-kartenwert-entwurf/m-6.jpg docs/qualitaet/gegenlesen/eingabe/design-kartenwert-entwurf/m-7.jpg · geschätzte Kosten: 1.10 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### Fundstück — das digitale Sammelalbum

**Inspiration:** Die sorgfältige Beschriftung eines Museumsdepots trifft auf die kräftige Typografie eines modernen Auktionskatalogs und die Register eines physischen Sammelalbums.

| Merkmal | Entscheidung |
|---|---|
| Überschriften | **Bitter**, 600/700/800 – kräftige, gut unterscheidbare Slab-Serifen |
| Bedienung und Fließtext | **Noto Sans**, 400/500/600/700 – bewusst unauffällig |
| Zahlen | Noto Sans 700/800 mit tabellarischen Ziffern |
| Farbwelt | Kühles Papierweiß, Tintenschwarz, Ultramarin, fluoreszierendes Zitronengelb |
| Markenzeichen 1 | **Fundfahne:** zitronengelber Papierstreifen mit eingeschnittenem Ende für Status und Einordnung |
| Markenzeichen 2 | **Passzeichen:** zwei gegenüberliegende, offene Druckerecken, die das zu untersuchende Objekt markieren |
| Weiteres Erkennungsmerkmal | Groß gesetzte Serifenschrift unmittelbar neben sachlichen Inventarnummern |
| Oberflächen | Keine Schatten. Flache Papierflächen, sichtbare Trennlinien, fast rechtwinklige Ecken |
| Bewegungsprinzip | Im späteren Produkt: aufschlagen, herausziehen, umblättern – nicht schweben oder aufpoppen |

Beide Schriften sind meines Wissens bei Google Fonts erhältlich und stehen nicht auf der Ausschlussliste. Die konkrete Zeichenabdeckung aller acht Zielsprachen muss geprüft werden; diese Sprachen sind im Auftrag nicht benannt.

```css
:root {
  --bg: #F2F3FA;
  --card: #FFFFFF;
  --ink: #19182F;
  --sub: #4D5068;
  --line: #73758D;
  --hair: #CED1E3;
  --ac: #3526B8;
  --onac: #FFFFFF;
  --ac2: #E1FA66;
  --warn: #962448;
  --ok: #185A42;
  --tint: #E3E3FF;
  --radius: 4px;
  --rule: 2px;
  --font: "Noto Sans", Arial, sans-serif;
  --font-head: "Bitter", Georgia, serif;
  --font-num: "Noto Sans", Arial, sans-serif;
}
```

**Typografische Hierarchie:** 34–44 pt für zentrale Aussagen, 23–28 pt für Abschnittstitel, 17–19 pt für Bedienung und Inhalt, 14–16 pt für ergänzende Informationen. Kleinere Beschriftungen nur innerhalb der schematischen Objektzeichnungen oder für nicht entscheidende Registerangaben.

**Was feststeht und was nicht:**

- **Sicher:** Die sieben gelieferten Nachzeichnungen, die Produktanforderungen und die Ausschlussliste sind die Vergleichsgrundlage. Die Nachzeichnungen erlauben keine zuverlässige Aussage über die tatsächlichen Farben der Wettbewerber.
- **Aus dem Gedächtnis:** Schriftverfügbarkeit sowie die üblichen Abläufe zur Aboverwaltung bei Apple und Google. Keine Live-Prüfung der aktuellen Store-Richtlinien.
- **Entwurfsannahmen:** Alle dargestellten Sammlungsbestände, Zeitpunkte und Abo-Preise sind Beispieldaten. Die Wertspannen orientieren sich teilweise an den gelieferten Nachzeichnungen, nicht an einer eigenen Marktpreisrecherche. Die Musterquelle ist ausdrücklich keine echte Preisquelle.

## 2. Vierzehn statische HTML-Entwürfe

Die CSS-Variablen aus Abschnitt 1 und die beiden geladenen Schriften werden im umgebenden Dokument vorausgesetzt. Die Objektzeichnungen sind eigenständige, vereinfachte Inline-Vektorgrafiken, keine nachgebildeten Kartenmotive oder Produktlogos.

Die Auswahl der Ausgabe ist ein fokussierter Unterablauf ohne globale Menüleiste. Bildschirm 7 ist eine Ablaufdarstellung wie in der Vorlage, kein zusätzlicher Menüpunkt.

### 1-a Der Fundbogen: Statt zweier gleichgewichteter Funktionskacheln erhält der Start eine einzige große Untersuchungsfläche mit illustriertem Fundstück und einem fortsetzbaren Arbeitsvorgang.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:38px 22px 20px;display:flex;align-items:center;justify-content:space-between">
    <strong style="font:800 30px var(--font-head)">Kartenwert</strong>
    <span style="font-size:15px;color:var(--sub)">3 von 5 frei</span>
  </header>
  <section style="margin:0 14px;background:var(--ac);color:var(--onac);padding:20px 20px 12px">
    <div style="display:inline-block;padding:7px 23px 7px 12px;background:var(--ac2);color:var(--ink);font-size:14px;font-weight:700;clip-path:polygon(0 0,100% 0,92% 50%,100% 100%,0 100%)">KARTEN &amp; MÜNZEN</div>
    <h1 style="font:700 35px/1.13 var(--font-head);margin:16px 0 0">Was hast du<br>gefunden?</h1>
    <svg viewBox="0 0 320 166" width="100%" height="166" style="display:block">
      <path d="M18 50V14H54M266 148H302V112" fill="none" stroke="var(--ac2)" stroke-width="calc(2 * var(--rule))"/>
      <g transform="rotate(-12 143 84)">
        <rect x="87" y="12" width="111" height="144" rx="var(--radius)" fill="var(--card)"/>
        <path d="M97 35H188V108H97Z" fill="var(--tint)"/>
        <circle cx="162" cy="53" r="11" fill="var(--ac2)"/>
        <path d="M97 93L123 62L143 83L157 70L188 103V108H97Z" fill="var(--ac)"/>
        <path d="M97 24H154M97 122H177M97 133H149" stroke="var(--ink)" stroke-width="var(--rule)"/>
        <text x="162" y="145" fill="var(--ink)" font-size="10">4/102</text>
      </g>
      <circle cx="222" cy="101" r="52" fill="var(--ac2)" stroke="var(--ink)" stroke-width="var(--rule)"/>
      <circle cx="222" cy="101" r="43" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"/>
      <text x="222" y="116" text-anchor="middle" style="font:800 49px var(--font-head);fill:var(--ink)">2</text>
      <text x="222" y="132" text-anchor="middle" fill="var(--ink)" font-size="11">2002 F</text>
    </svg>
    <div role="button" style="background:var(--card);color:var(--ac);border-radius:var(--radius);height:58px;display:flex;justify-content:center;align-items:center;gap:14px;font-size:19px;font-weight:700">
      <svg width="28" height="24" viewBox="0 0 28 24" fill="none" stroke="var(--ac)" stroke-width="var(--rule)"><path d="M2 6H8L11 2H17L20 6H26V22H2Z"/><circle cx="14" cy="14" r="5"/></svg>
      Foto aufnehmen
    </div>
    <div role="button" style="text-align:center;line-height:48px;font-size:16px;text-decoration:underline">Foto aus der Galerie wählen</div>
  </section>
  <section style="padding:24px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <strong style="font:700 23px var(--font-head)">Noch offen</strong>
      <span style="color:var(--sub);font-size:14px">Heute, 14:32</span>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);margin-top:10px;padding-top:13px;display:flex;gap:15px">
      <div style="width:55px;height:73px;background:var(--tint);border:var(--rule) solid var(--ac);display:grid;place-items:center;color:var(--ac);font-weight:700">4/102</div>
      <div style="flex:1">
        <strong style="font-size:19px">Glurak</strong>
        <div style="color:var(--sub);font-size:15px;margin-top:3px">Basis-Set · Deutsch</div>
        <div role="button" style="color:var(--ac);font-weight:700;line-height:44px">Ausgabe klären →</div>
      </div>
    </div>
    <div style="font-size:15px;color:var(--sub)">Ein Preis erscheint erst nach der Bestimmung.</div>
  </section>
  <nav style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:55px 85px 110px 53px 63px;padding:0 12px 20px;height:76px;align-items:center;text-align:center;font-size:14px;font-weight:600">
    <b style="color:var(--ac2);line-height:52px;border-top:var(--rule) solid var(--ac2)">Start</b>
    <span style="line-height:52px">Sammlung</span>
    <b style="background:var(--ac2);color:var(--ink);padding:8px 0;border-radius:var(--radius)">
      <svg width="25" height="21" viewBox="0 0 26 22" style="display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <span style="line-height:52px">Wert</span><span style="line-height:52px">Profil</span>
  </nav>
</div>
```

### 1-b Der Wendetisch: Statt eines allgemeinen Scan-Dashboards fragt der Start zuerst nach der Objektart und erklärt die dafür tatsächlich benötigten Aufnahmen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:36px 22px 18px;display:flex;align-items:center;justify-content:space-between">
    <strong style="font:800 28px var(--font-head)">Kartenwert</strong>
    <span style="background:var(--ac2);padding:8px 19px 8px 10px;clip-path:polygon(0 0,100% 0,92% 50%,100% 100%,0 100%);font-weight:700;font-size:14px">3 von 5 gratis</span>
  </header>
  <main style="padding:0 22px">
    <h1 style="font:700 34px/1.15 var(--font-head);margin:10px 0 18px">Was möchtest du bestimmen?</h1>
    <div style="display:flex;border-bottom:var(--rule) solid var(--line);font-size:19px;text-align:center">
      <span role="button" style="flex:1;line-height:54px;color:var(--sub)">Karte</span>
      <strong role="button" style="flex:1;background:var(--ac);color:var(--onac);line-height:54px">Münze</strong>
    </div>
    <div style="background:var(--tint);padding:12px 8px 16px">
      <svg viewBox="0 0 330 154" width="100%" height="154">
        <path d="M8 43V10H41M289 143H322V110" fill="none" stroke="var(--ac)" stroke-width="calc(2 * var(--rule))"/>
        <circle cx="86" cy="78" r="57" fill="var(--card)" stroke="var(--ink)" stroke-width="var(--rule)"/>
        <circle cx="86" cy="78" r="46" fill="var(--ac2)" stroke="var(--ink)" stroke-width="var(--rule)"/>
        <text x="86" y="90" text-anchor="middle" style="font:800 48px var(--font-head);fill:var(--ink)">5</text>
        <text x="86" y="108" text-anchor="middle" fill="var(--ink)" font-size="12">MARK</text>
        <path d="M149 76H179M169 66L179 76L169 86" fill="none" stroke="var(--ac)" stroke-width="var(--rule)"/>
        <circle cx="244" cy="78" r="57" fill="var(--card)" stroke="var(--ink)" stroke-width="var(--rule)"/>
        <circle cx="244" cy="78" r="46" fill="var(--tint)" stroke="var(--ink)" stroke-width="var(--rule)"/>
        <path d="M244 45V91M224 53L244 67L264 53M220 69L244 82L268 69" fill="none" stroke="var(--ac)" stroke-width="calc(2 * var(--rule))"/>
        <text x="244" y="111" text-anchor="middle" fill="var(--ink)" font-size="14">1951 J</text>
      </svg>
      <div style="display:flex;justify-content:space-around;font-size:16px;font-weight:600"><span>1. Vorderseite</span><span>2. Rückseite</span></div>
    </div>
    <p style="font-size:17px;line-height:1.45;margin:16px 0">Lege die Münze flach hin. Fotografiere beide Seiten bei gleichmäßigem Licht.</p>
    <div role="button" style="background:var(--ac);color:var(--onac);padding:17px 16px;display:flex;justify-content:space-between;font-size:18px;font-weight:700;border-radius:var(--radius)">Vorderseite fotografieren <span>→</span></div>
    <div style="margin-top:24px;border-top:var(--rule) solid var(--ink);padding-top:12px">
      <div style="font:700 21px var(--font-head)">Zuletzt abgelegt</div>
      <div role="button" style="display:flex;align-items:center;justify-content:space-between;min-height:54px"><span>2 Euro 2002 F</span><b style="color:var(--ac)">Münz-Ordner →</b></div>
    </div>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:55px 85px 110px 53px 63px;padding:0 12px 20px;height:76px;align-items:center;text-align:center;font-size:14px;font-weight:600">
    <b style="color:var(--ac2);line-height:52px;border-top:var(--rule) solid var(--ac2)">Start</b><span style="line-height:52px">Sammlung</span>
    <b style="background:var(--ac2);color:var(--ink);padding:8px 0;border-radius:var(--radius)">
      <svg width="25" height="21" viewBox="0 0 26 22" style="display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <span style="line-height:52px">Wert</span><span style="line-height:52px">Profil</span>
  </nav>
</div>
```

### 2-a Das Prüffenster: An die Stelle einer Trefferliste mit vorzeitigen Preisen tritt eine einzige beantwortbare Frage direkt am vergrößerten Erkennungsmerkmal.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:32px 22px 8px;display:flex;align-items:center;justify-content:space-between">
    <span role="button" style="line-height:48px;font-size:17px;color:var(--ac);font-weight:600">← Zurück</span>
    <span style="font-size:15px;color:var(--sub)">Ausgabe offen</span>
  </header>
  <main style="padding:0 22px">
    <h1 style="font:700 33px/1.15 var(--font-head);margin:8px 0 14px">Welche Ausgabe<br>ist es?</h1>
    <div style="display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--ink);padding:13px 0">
      <div><strong style="font-size:20px">Glurak</strong><br><span style="font-size:16px;color:var(--sub)">Deutsch · Basis-Set · 4/102</span></div>
      <b role="button" style="font-size:16px;line-height:48px;color:var(--ac)">Ändern</b>
    </div>
    <div style="background:var(--ink);padding:12px 14px 8px">
      <div style="color:var(--onac);font-size:14px">Dein Foto · Ausschnitt links unten</div>
      <svg width="100%" height="151" viewBox="0 0 318 151" style="display:block">
        <path d="M22 13H305V139H22Z" fill="var(--card)"/>
        <path d="M33 13H293V69H33Z" fill="var(--tint)"/>
        <path d="M33 65L75 25L115 54L148 36L198 69H33Z" fill="var(--ac)"/>
        <path d="M100 89H268M100 101H245M100 113H280" stroke="var(--line)" stroke-width="var(--rule)"/>
        <rect x="34" y="80" width="47" height="44" fill="var(--tint)"/>
        <text x="57" y="112" text-anchor="middle" style="font:800 31px var(--font-head);fill:var(--sub)">?</text>
        <path d="M27 91V74H46M69 130H88V111" fill="none" stroke="var(--ac)" stroke-width="calc(2 * var(--rule))"/>
        <path d="M9 58H21M15 52V64" stroke="var(--ac2)" stroke-width="var(--rule)"/>
      </svg>
    </div>
    <h2 style="font:700 23px/1.23 var(--font-head);margin:19px 0 8px">Siehst du einen Stempel mit einer „1“?</h2>
    <p style="font-size:16px;line-height:1.4;color:var(--sub);margin:0 0 15px">Schau links unter das Kartenbild. Der markierte Bereich ist entscheidend.</p>
    <div role="button" style="display:flex;align-items:center;justify-content:space-between;background:var(--card);border:var(--rule) solid var(--ac);padding:0 15px;min-height:58px;font-weight:700;color:var(--ac);font-size:17px">Ja, 1. Auflage <span>→</span></div>
    <div role="button" style="display:flex;align-items:center;justify-content:space-between;background:var(--card);border:var(--rule) solid var(--ac);padding:0 15px;min-height:58px;font-weight:700;color:var(--ac);font-size:17px;margin-top:9px">Nein, kein Stempel <span>→</span></div>
    <div role="button" style="min-height:52px;display:flex;align-items:center;font-size:17px;font-weight:600;text-decoration:underline">Unsicher? Neues Detailfoto machen</div>
    <div style="border-left:calc(2 * var(--rule)) solid var(--line);padding-left:12px;font-size:15px;color:var(--sub)">Solange die Ausgabe offen ist, zeigen wir keinen Wert.</div>
  </main>
</div>
```

### 2-b Die Satzprobe: Statt verschiedene Treffer untereinander aufzulisten werden zwei mögliche Ausgaben anhand genau eines sichtbaren Unterschieds nebeneinander verglichen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="background:var(--ac);color:var(--onac);padding:31px 22px 22px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span role="button" style="line-height:48px;font-size:17px">← Zurück</span>
      <span style="font-size:14px;background:var(--ac2);color:var(--ink);padding:6px 10px;font-weight:700">2 MÖGLICHKEITEN</span>
    </div>
    <h1 style="font:700 31px/1.15 var(--font-head);margin:8px 0 11px">Welche Ausgabe ist es?</h1>
    <div style="font-size:21px;font-weight:700">Glurak</div>
  </header>
  <main style="padding:15px 22px">
    <div role="button" style="display:flex;align-items:center;justify-content:space-between;border-bottom:var(--rule) solid var(--hair);min-height:53px"><span style="color:var(--sub)">Sprache</span><b>Deutsch　›</b></div>
    <div role="button" style="display:flex;align-items:center;justify-content:space-between;border-bottom:var(--rule) solid var(--hair);min-height:53px"><span style="color:var(--sub)">Set</span><b>Basis-Set　›</b></div>
    <div role="button" style="display:flex;align-items:center;justify-content:space-between;border-bottom:var(--rule) solid var(--hair);min-height:53px"><span style="color:var(--sub)">Kartennummer</span><b>4/102　›</b></div>
    <h2 style="font:700 22px var(--font-head);margin:20px 0 6px">Vergleiche die linke Ecke</h2>
    <div style="font-size:16px;color:var(--sub);line-height:1.4;margin-bottom:13px">Direkt unter dem Bild. Welche Ansicht passt zu deiner Karte?</div>
    <div style="display:flex;gap:12px">
      <div role="button" style="flex:1;background:var(--card);border:var(--rule) solid var(--ac)">
        <svg viewBox="0 0 158 116" width="100%" height="116" style="display:block">
          <path d="M9 0H158V55H9Z" fill="var(--tint)"/>
          <path d="M9 48L44 15L77 55H9Z" fill="var(--ac)"/>
          <path d="M18 68H60V107H18Z" fill="var(--ac2)"/>
          <text x="39" y="99" text-anchor="middle" style="font:800 33px var(--font-head);fill:var(--ink)">1</text>
          <path d="M72 77H146M72 89H135M72 101H145" stroke="var(--line)" stroke-width="var(--rule)"/>
        </svg>
        <div style="background:var(--ac);color:var(--onac);padding:14px 9px;font-weight:700;font-size:17px;text-align:center">Mit Stempel</div>
      </div>
      <div role="button" style="flex:1;background:var(--card);border:var(--rule) solid var(--ac)">
        <svg viewBox="0 0 158 116" width="100%" height="116" style="display:block">
          <path d="M9 0H158V55H9Z" fill="var(--tint)"/>
          <path d="M9 48L44 15L77 55H9Z" fill="var(--ac)"/>
          <path d="M18 68H60V107H18Z" fill="none" stroke="var(--ac)" stroke-width="var(--rule)" stroke-dasharray="5 4"/>
          <path d="M72 77H146M72 89H135M72 101H145" stroke="var(--line)" stroke-width="var(--rule)"/>
        </svg>
        <div style="background:var(--ac);color:var(--onac);padding:14px 5px;font-weight:700;font-size:17px;text-align:center">Ohne Stempel</div>
      </div>
    </div>
    <div role="button" style="color:var(--ac);font-size:17px;font-weight:700;line-height:56px">Ich kann es nicht erkennen →</div>
    <div style="padding-top:12px;border-top:var(--rule) solid var(--ink);font-size:15px;line-height:1.4;color:var(--sub)">Keine passende Ansicht? Prüfe Set und Nummer. Erst danach ist eine Wertschätzung möglich.</div>
  </main>
</div>
```

### 3-a Das Druckregister: Statt fünf gleichartigen Symbolplätzen mit schwebendem Scan-Kreis verwendet die Navigation ein dunkles, beschriftetes Register mit rechteckiger Kamerataste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:38px 22px 18px">
    <div role="button" style="color:var(--ac);font-weight:600;line-height:44px">← Alle Ordner</div>
    <h1 style="font:700 34px var(--font-head);margin:4px 0">Münz-Ordner</h1>
    <div style="font-size:16px;color:var(--sub)">Deutschland · 18 Münzen</div>
  </header>
  <section style="margin:0 16px;background:var(--tint);padding:18px 14px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span style="font-size:14px;font-weight:700;letter-spacing:1px">FACH 07</span>
      <span style="background:var(--ac2);padding:6px 12px;font-size:14px;font-weight:700">BEIDE SEITEN</span>
    </div>
    <svg width="100%" height="190" viewBox="0 0 330 190">
      <circle cx="83" cy="97" r="71" fill="var(--card)" stroke="var(--ink)" stroke-width="var(--rule)"/>
      <circle cx="83" cy="97" r="61" fill="none" stroke="var(--line)" stroke-width="var(--rule)"/>
      <text x="83" y="112" text-anchor="middle" style="font:800 64px var(--font-head);fill:var(--ink)">5</text>
      <text x="83" y="135" text-anchor="middle" font-size="15" fill="var(--ink)">MARK</text>
      <circle cx="247" cy="97" r="71" fill="var(--card)" stroke="var(--ink)" stroke-width="var(--rule)"/>
      <circle cx="247" cy="97" r="61" fill="none" stroke="var(--line)" stroke-width="var(--rule)"/>
      <path d="M247 52V108M222 57L247 78L272 57M219 78L247 98L275 78" fill="none" stroke="var(--ac)" stroke-width="calc(2 * var(--rule))"/>
      <text x="247" y="134" text-anchor="middle" font-size="17" fill="var(--ink)">1951 J</text>
    </svg>
    <div style="display:flex;justify-content:space-around;font-size:15px;color:var(--sub)"><span>Vorderseite</span><span>Rückseite</span></div>
  </section>
  <main style="padding:18px 22px">
    <h2 style="font:700 28px var(--font-head);margin:0 0 6px">5 Mark 1951 J</h2>
    <div style="font-size:17px;color:var(--sub)">Bundesrepublik Deutschland</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:18px;border-top:var(--rule) solid var(--ink);padding-top:12px">
      <span style="font-size:16px">Geschätzter Wert</span>
      <strong style="font:800 25px var(--font-num)">18–35 €</strong>
    </div>
    <div role="button" style="font-size:17px;font-weight:700;color:var(--ac);line-height:52px">Schätzung ansehen →</div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:15px">
      <span role="button" style="line-height:48px;color:var(--ac);font-weight:600">← Vorherige</span><b>7 / 18</b><span role="button" style="line-height:48px;color:var(--ac);font-weight:600">Nächste →</span>
    </div>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:55px 85px 110px 53px 63px;padding:0 12px 20px;height:76px;align-items:center;text-align:center;font-size:14px;font-weight:600">
    <span style="line-height:52px">Start</span>
    <b style="color:var(--ac2);line-height:52px;border-top:var(--rule) solid var(--ac2)">Sammlung</b>
    <b style="background:var(--ac2);color:var(--ink);padding:8px 0;border-radius:var(--radius)">
      <svg width="25" height="21" viewBox="0 0 26 22" style="display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <span style="line-height:52px">Wert</span>
    <span style="line-height:52px">Profil</span>
  </nav>
</div>
```

### 3-b Die Buchkante: Statt eines runden Kamera-Fremdkörpers in einer dünnen Menüleiste bildet die mittlere Aktion ein eingeschnittenes Lesezeichen zwischen vier gezeichneten Navigationszeichen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:42px 22px 24px">
    <h1 style="font:700 36px var(--font-head);margin:0">Sammlung</h1>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px">
      <span style="font-size:17px;color:var(--sub)">3 Ordner · 72 Stück</span>
      <b role="button" style="color:var(--ac);line-height:46px">+ Ordner</b>
    </div>
  </header>
  <main style="padding:0 22px">
    <div style="border-left:12px solid var(--ac);background:var(--card);padding:16px 17px">
      <div style="display:flex;justify-content:space-between;align-items:baseline"><strong style="font:700 25px var(--font-head)">Basis-Set</strong><span style="color:var(--sub)">01</span></div>
      <div style="font-size:16px;margin:5px 0 14px">36 Karten · 4 Seiten</div>
      <div style="display:flex;gap:5px;height:46px">
        <span style="flex:1;background:var(--tint);border-top:var(--rule) solid var(--ac)"></span>
        <span style="flex:1;background:var(--ac)"></span>
        <span style="flex:1;background:var(--tint);border-top:var(--rule) solid var(--ac)"></span>
        <span style="flex:1;background:var(--tint);border-top:var(--rule) solid var(--ac)"></span>
      </div>
    </div>
    <div style="margin:15px 0 0 17px;border-left:12px solid var(--ink);background:var(--tint);padding:18px">
      <div style="font:700 24px var(--font-head)">Magic</div>
      <div style="font-size:16px;margin-top:5px">18 Karten · 2 Seiten</div>
      <div role="button" style="line-height:48px;color:var(--ac);font-weight:700">Ordner aufschlagen →</div>
    </div>
    <div style="margin-top:15px;background:var(--ink);color:var(--onac);padding:18px">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div><strong style="font:700 24px var(--font-head)">Münzen</strong><br><span style="font-size:16px">18 Stück</span></div>
        <svg width="106" height="75" viewBox="0 0 106 75">
          <circle cx="37" cy="37" r="32" fill="var(--tint)" stroke="var(--ink)" stroke-width="var(--rule)"/>
          <text x="34" y="48" text-anchor="middle" style="font:700 34px var(--font-head);fill:var(--ink)">5</text>
          <circle cx="72" cy="40" r="31" fill="var(--ac2)" stroke="var(--ink)" stroke-width="var(--rule)"/>
          <text x="72" y="51" text-anchor="middle" style="font:700 34px var(--font-head);fill:var(--ink)">2</text>
        </svg>
      </div>
    </div>
    <div role="button" style="margin-top:18px;padding:15px 0;border-top:var(--rule) solid var(--line);font-weight:600;color:var(--ac)">Alle Stücke durchsuchen →</div>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:56px 85px 108px 55px 62px;background:var(--card);border-top:var(--rule) solid var(--ink);padding:0 12px 22px;height:86px;text-align:center;align-items:center;font-size:14px;font-weight:600">
    <span style="padding:9px 0"><svg viewBox="0 0 26 26" width="26" height="26" style="display:block;margin:0 auto 6px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M3 12L13 3L23 12V23H3ZM10 23V15H16V23"/></svg>Start</span>
    <b style="color:var(--ac);padding:9px 0"><svg viewBox="0 0 26 26" width="26" height="26" style="display:block;margin:0 auto 6px" fill="none" stroke="var(--ac)" stroke-width="var(--rule)"><path d="M4 3H22V23H4ZM9 3V23M13 8H19M13 13H19"/></svg>Sammlung</b>
    <b style="background:var(--ac);color:var(--onac);height:96px;margin-top:-20px;clip-path:polygon(0 0,100% 0,100% 100%,50% 89%,0 100%)"><svg viewBox="0 0 26 22" width="31" height="27" style="display:block;margin:16px auto 6px" fill="none" stroke="var(--onac)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <span style="padding:9px 0"><svg viewBox="0 0 26 26" width="26" height="26" style="display:block;margin:0 auto 6px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M4 6V20M22 6V20M4 13H22M13 9V17"/></svg>Wert</span>
    <span style="padding:9px 0"><svg viewBox="0 0 26 26" width="26" height="26" style="display:block;margin:0 auto 6px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M4 3H22V23H4ZM8 9H18M8 14H18M8 19H14"/></svg>Profil</span>
  </nav>
</div>
```

### 4-a Die Neunertasche: Statt Gesamtwert und Kursdiagramm ist eine tatsächlich aufgeschlagene Sammelalbumseite mit neun festen Steckplätzen das Hauptelement.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:34px 20px 12px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <span role="button" style="line-height:46px;color:var(--ac);font-weight:600">← Alle Ordner</span>
      <span role="button" style="line-height:46px;color:var(--ac);font-weight:600">Münzen →</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <h1 style="font:700 30px var(--font-head);margin:3px 0">Basis-Set</h1><span style="font-size:16px">36 Karten</span>
    </div>
    <div style="color:var(--sub);font-size:15px">Pokémon · Deutscher Ordner</div>
  </header>
  <section style="margin:9px 14px 0;background:var(--ink);padding:12px 10px">
    <svg width="100%" height="401" viewBox="0 0 342 401" style="display:block">
      <defs>
        <g id="kw4af">
          <rect width="100" height="125" rx="var(--radius)" fill="var(--card)"/>
          <path d="M7 21H93V91H7Z" fill="var(--tint)"/>
          <path d="M7 86L34 48L52 70L70 36L93 83V91H7Z" fill="var(--ac)"/>
          <circle cx="27" cy="36" r="10" fill="var(--ac2)"/>
          <path d="M9 101H86M9 110H57" stroke="var(--line)" stroke-width="var(--rule)"/>
        </g>
        <g id="kw4aw">
          <rect width="100" height="125" rx="var(--radius)" fill="var(--tint)"/>
          <path d="M7 21H93V91H7Z" fill="var(--ac)"/>
          <path d="M7 64Q28 38 47 63T93 54V91H7Z" fill="var(--card)"/>
          <path d="M7 79Q27 55 50 77T93 65V91H7Z" fill="var(--ac2)"/>
          <path d="M9 101H86M9 110H53" stroke="var(--line)" stroke-width="var(--rule)"/>
        </g>
        <g id="kw4al">
          <rect width="100" height="125" rx="var(--radius)" fill="var(--card)"/>
          <path d="M7 21H93V91H7Z" fill="var(--ac2)"/>
          <path d="M25 81Q7 32 77 29Q91 87 25 81Z" fill="var(--ac)"/>
          <path d="M20 85L69 39" stroke="var(--card)" stroke-width="var(--rule)"/>
          <path d="M9 101H86M9 110H63" stroke="var(--line)" stroke-width="var(--rule)"/>
        </g>
      </defs>
      <use href="#kw4af" x="5" y="3"/><use href="#kw4aw" x="121" y="3"/><use href="#kw4al" x="237" y="3"/>
      <use href="#kw4af" x="5" y="138"/><use href="#kw4al" x="121" y="138"/><use href="#kw4aw" x="237" y="138"/>
      <use href="#kw4al" x="5" y="273"/><use href="#kw4af" x="121" y="273"/><use href="#kw4aw" x="237" y="273"/>
      <g fill="var(--ink)" font-size="12" font-weight="700">
        <text x="13" y="18">01</text><text x="129" y="18">02</text><text x="245" y="18">03</text>
        <text x="13" y="153">Glurak</text><text x="129" y="153">05</text><text x="245" y="153">06</text>
        <text x="13" y="288">07</text><text x="129" y="288">08</text><text x="245" y="288">09</text>
      </g>
      <path d="M1 163V134H29M81 267H109V238" fill="none" stroke="var(--ac2)" stroke-width="calc(2 * var(--rule))"/>
    </svg>
  </section>
  <div style="padding:0 22px;display:flex;justify-content:space-between;align-items:center;height:56px">
    <span role="button" style="color:var(--sub);min-width:48px;font-size:24px">←</span>
    <b>Seite 1 von 4</b>
    <span role="button" style="color:var(--ac);min-width:48px;text-align:right;font-size:24px">→</span>
  </div>
  <div role="button" style="margin:0 22px;padding:11px 0;border-top:var(--rule) solid var(--ink);display:flex;justify-content:space-between;align-items:center">
    <div><strong style="font-size:18px">Glurak · 4/102</strong><div style="font-size:15px;color:var(--sub)">1. Auflage · Deutsch</div></div>
    <b style="color:var(--ac)">Ansehen →</b>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:55px 85px 110px 53px 63px;padding:0 12px 20px;height:76px;align-items:center;text-align:center;font-size:14px;font-weight:600">
    <span style="line-height:52px">Start</span><b style="color:var(--ac2);line-height:52px;border-top:var(--rule) solid var(--ac2)">Sammlung</b>
    <b style="background:var(--ac2);color:var(--ink);padding:8px 0;border-radius:var(--radius)">
      <svg width="25" height="21" viewBox="0 0 26 22" style="display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <span style="line-height:52px">Wert</span><span style="line-height:52px">Profil</span>
  </nav>
</div>
```

### 4-b Der Registerordner: Statt einer Wertentwicklung und sortierter Positionen organisiert eine seitliche Seitenregistratur die neun Plätze eines teilweise gefüllten Albums.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:36px 20px 15px">
    <h1 style="font:700 33px var(--font-head);margin:0 0 14px">Meine Ordner</h1>
    <div style="display:flex;align-items:end;gap:5px;font-size:16px;font-weight:600">
      <span role="button" style="background:var(--ac);color:var(--onac);padding:14px 18px">Basis-Set</span>
      <span role="button" style="background:var(--tint);padding:14px 14px">Magic</span>
      <span role="button" style="background:var(--tint);padding:14px 14px">Münzen</span>
    </div>
  </header>
  <section style="margin:0 14px;display:flex;background:var(--card);border-top:calc(2 * var(--rule)) solid var(--ac)">
    <aside style="width:49px;background:var(--tint);padding-top:12px;text-align:center;font-weight:700">
      <div role="button" style="height:56px;line-height:56px">1</div>
      <div role="button" style="height:56px;line-height:56px">2</div>
      <div role="button" style="height:56px;line-height:56px;background:var(--ac);color:var(--onac)">3</div>
      <div role="button" style="height:56px;line-height:56px">+</div>
    </aside>
    <div style="flex:1;padding:10px">
      <div style="display:flex;justify-content:space-between;align-items:baseline;padding:4px 0 12px">
        <strong style="font:700 22px var(--font-head)">Seite 3</strong>
        <span style="color:var(--sub);font-size:15px">5 von 9 belegt</span>
      </div>
      <svg width="100%" height="355" viewBox="0 0 292 355" style="display:block">
        <defs>
          <g id="kw4bc">
            <rect width="90" height="111" fill="var(--tint)" stroke="var(--line)" stroke-width="var(--rule)"/>
            <path d="M7 19H83V77H7Z" fill="var(--ac)"/>
            <circle cx="59" cy="37" r="12" fill="var(--ac2)"/>
            <path d="M7 68L24 45L46 65L60 53L83 72V77H7Z" fill="var(--card)"/>
            <path d="M8 88H79M8 98H53" stroke="var(--ink)" stroke-width="var(--rule)"/>
          </g>
          <g id="kw4be">
            <rect width="90" height="111" fill="var(--bg)" stroke="var(--line)" stroke-width="var(--rule)" stroke-dasharray="6 5"/>
            <path d="M33 55H57M45 43V67" stroke="var(--line)" stroke-width="var(--rule)"/>
          </g>
        </defs>
        <use href="#kw4bc" x="2" y="2"/><use href="#kw4bc" x="101" y="2"/><use href="#kw4bc" x="200" y="2"/>
        <use href="#kw4bc" x="2" y="121"/><use href="#kw4bc" x="101" y="121"/><use href="#kw4be" x="200" y="121"/>
        <use href="#kw4be" x="2" y="240"/><use href="#kw4be" x="101" y="240"/><use href="#kw4be" x="200" y="240"/>
        <g fill="var(--ink)" font-size="12" font-weight="700">
          <text x="9" y="16">19</text><text x="108" y="16">20</text><text x="207" y="16">21</text>
          <text x="9" y="135">22</text><text x="108" y="135">23</text>
        </g>
      </svg>
    </div>
  </section>
  <section style="padding:20px 22px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <strong style="font:700 22px var(--font-head)">23 Karten</strong>
      <span style="font-size:15px;color:var(--sub)">4 freie Plätze</span>
    </div>
    <div role="button" style="display:flex;justify-content:space-between;align-items:center;margin-top:12px;padding:15px;background:var(--ac);color:var(--onac);font-size:17px;font-weight:700">Karte einordnen <span>+</span></div>
  </section>
  <nav style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:55px 85px 110px 53px 63px;padding:0 12px 20px;height:76px;align-items:center;text-align:center;font-size:14px;font-weight:600">
    <span style="line-height:52px">Start</span><b style="color:var(--ac2);line-height:52px;border-top:var(--rule) solid var(--ac2)">Sammlung</b>
    <b style="background:var(--ac2);color:var(--ink);padding:8px 0;border-radius:var(--radius)">
      <svg width="25" height="21" viewBox="0 0 26 22" style="display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <span style="line-height:52px">Wert</span><span style="line-height:52px">Profil</span>
  </nav>
</div>
```

### 5-a Der Wertbeleg: Statt Objektfoto, Seltenheitsskala und Einzelpreistabelle stehen Urteil, Schätzspanne und ihre Herkunft in der Reihenfolge einer sachlichen Expertise.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:33px 22px 12px;display:flex;justify-content:space-between;align-items:center">
    <span role="button" style="color:var(--ac);line-height:46px;font-weight:600">← Zurück</span>
    <span style="font-size:15px;font-weight:600;color:var(--ok)">Ausgabe bestätigt</span>
  </header>
  <section style="padding:0 22px 18px;display:flex;align-items:center;gap:16px">
    <svg width="67" height="90" viewBox="0 0 67 90">
      <rect x="1" y="1" width="65" height="88" fill="var(--card)" stroke="var(--ink)" stroke-width="var(--rule)"/>
      <path d="M6 13H61V62H6Z" fill="var(--tint)"/>
      <circle cx="45" cy="26" r="8" fill="var(--ac2)"/>
      <path d="M6 56L24 30L37 49L46 39L61 58V62H6Z" fill="var(--ac)"/>
      <path d="M7 71H56M7 78H42" stroke="var(--line)" stroke-width="var(--rule)"/>
    </svg>
    <div>
      <h1 style="font:700 30px var(--font-head);margin:0 0 4px">Glurak</h1>
      <div style="font-size:16px;line-height:1.5">Basis-Set · 4/102<br>1. Auflage · Deutsch</div>
    </div>
  </section>
  <section style="background:var(--ac);color:var(--onac);padding:23px 22px 24px">
    <div style="background:var(--ac2);color:var(--ink);font:700 24px var(--font-head);display:inline-block;padding:8px 32px 8px 14px;clip-path:polygon(0 0,100% 0,91% 50%,100% 100%,0 100%)">Wertvoll</div>
    <div style="font-size:16px;margin-top:20px">Geschätzte Wertspanne</div>
    <div style="font:800 45px/1.25 var(--font-num);font-variant-numeric:tabular-nums;letter-spacing:-1px;margin:4px 0">300–550 €</div>
    <div style="font-size:17px;line-height:1.45">KI-Schätzung, kein Händlerpreis.</div>
  </section>
  <main style="padding:19px 22px 0">
    <h2 style="font:700 22px var(--font-head);margin:0 0 7px">Warum eine Spanne?</h2>
    <p style="font-size:16px;line-height:1.45;margin:0 0 15px">Kratzer auf der Oberfläche und weiße Kartenränder können den Wert deutlich verändern.</p>
    <div style="border-top:var(--rule) solid var(--ink);padding-top:11px;font-size:15px;line-height:1.6;color:var(--sub)">
      <div><b style="color:var(--ink)">Quelle:</b> Musterkatalog · Demodaten</div>
      <div><b style="color:var(--ink)">Beispielabruf:</b> 12.06.2026, 14:32 MESZ</div>
    </div>
    <div role="button" style="color:var(--ac);font-size:16px;font-weight:700;line-height:46px">Grundlage der Schätzung →</div>
    <div role="button" style="background:var(--ink);color:var(--onac);padding:16px;display:flex;justify-content:space-between;align-items:center;font-size:18px;font-weight:700;border-radius:var(--radius)">In einen Ordner legen <span>+</span></div>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:55px 85px 110px 53px 63px;padding:0 12px 20px;height:76px;align-items:center;text-align:center;font-size:14px;font-weight:600">
    <span style="line-height:52px">Start</span><span style="line-height:52px">Sammlung</span>
    <b style="background:var(--ac2);color:var(--ink);padding:8px 0;border-radius:var(--radius)">
      <svg width="25" height="21" viewBox="0 0 26 22" style="display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <b style="color:var(--ac2);line-height:52px;border-top:var(--rule) solid var(--ac2)">Wert</b><span style="line-height:52px">Profil</span>
  </nav>
</div>
```

### 5-b Der Einschätzungszettel: Statt eines Seltenheitsreglers und mehrerer scheinpräziser Zustandspreise erklärt ein horizontaler Spannenbeleg den Unterschied zwischen Nennwert und möglichem Sammlerwert.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:32px 22px 14px">
    <div role="button" style="line-height:48px;color:var(--ac);font-weight:600">← Ergebnis</div>
    <h1 style="font:700 32px var(--font-head);margin:5px 0">2 Euro 2002 F</h1>
    <div style="font-size:16px;color:var(--sub)">Deutschland · Stuttgart · beide Seiten</div>
  </header>
  <section style="margin:5px 18px 0;background:var(--card);border-top:calc(3 * var(--rule)) solid var(--ac);padding:17px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div>
        <div style="font-size:15px;color:var(--sub)">Unsere Einordnung</div>
        <strong style="font:700 25px var(--font-head)">Ein paar Euro</strong>
      </div>
      <svg width="73" height="73" viewBox="0 0 73 73">
        <circle cx="36" cy="36" r="34" fill="var(--ac2)" stroke="var(--ink)" stroke-width="var(--rule)"/>
        <circle cx="36" cy="36" r="26" fill="var(--card)" stroke="var(--ink)" stroke-width="var(--rule)"/>
        <text x="36" y="47" text-anchor="middle" style="font:800 33px var(--font-head);fill:var(--ink)">2</text>
      </svg>
    </div>
    <div style="margin-top:13px;font-size:15px;color:var(--sub)">Geschätzte Wertspanne</div>
    <div style="display:flex;justify-content:space-between;font:800 34px var(--font-num);font-variant-numeric:tabular-nums;margin-top:4px">
      <span>2 €</span><span>3 €</span>
    </div>
    <svg width="100%" height="37" viewBox="0 0 312 37" style="display:block">
      <path d="M4 10H308V27H4Z" fill="var(--tint)"/>
      <path d="M4 3V34M308 3V34M4 18H308" stroke="var(--ac)" stroke-width="calc(2 * var(--rule))"/>
    </svg>
    <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub)"><span>Untergrenze</span><span>Obergrenze</span></div>
    <div style="border-top:var(--rule) dashed var(--line);margin-top:18px;padding-top:13px;font-size:16px;line-height:1.45">
      <b>Nennwert: 2 €.</b> Ein höherer Verkaufspreis ist nicht garantiert.
    </div>
  </section>
  <main style="padding:16px 22px">
    <strong style="font-size:17px">KI-Schätzung, kein Händlerpreis.</strong>
    <div style="font-size:15px;color:var(--sub);line-height:1.6;margin-top:6px">Quelle: Musterkatalog · Demodaten<br>Beispielabruf: 12.06.2026, 14:32 MESZ</div>
    <div role="button" style="color:var(--ac);font-weight:700;line-height:48px">Wie kommt der Wert zustande?</div>
    <div style="display:flex;gap:10px;margin-top:6px;font-size:16px;font-weight:700">
      <div role="button" style="flex:1;text-align:center;padding:16px 5px;border:var(--rule) solid var(--ac);color:var(--ac)">Neue Münze</div>
      <div role="button" style="flex:1.3;text-align:center;padding:18px 5px;background:var(--ac);color:var(--onac)">In den Ordner</div>
    </div>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:55px 85px 110px 53px 63px;padding:0 12px 20px;height:76px;align-items:center;text-align:center;font-size:14px;font-weight:600">
    <span style="line-height:52px">Start</span><span style="line-height:52px">Sammlung</span>
    <b style="background:var(--ac2);color:var(--ink);padding:8px 0;border-radius:var(--radius)">
      <svg width="25" height="21" viewBox="0 0 26 22" style="display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <b style="color:var(--ac2);line-height:52px;border-top:var(--rule) solid var(--ac2)">Wert</b><span style="line-height:52px">Profil</span>
  </nav>
</div>
```

### 6-a Das offene Preisblatt: Statt eines Premium-Werbebanners vor einer langen Einstellungsliste zeigt das Profil Restkontingent, konkrete Zahlungsbeträge und Verlängerungsbedingungen unmittelbar.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:36px 22px 17px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <h1 style="font:700 34px var(--font-head);margin:0">Profil</h1>
      <span style="background:var(--ac2);padding:7px 19px 7px 10px;font-weight:700;font-size:14px;clip-path:polygon(0 0,100% 0,92% 50%,100% 100%,0 100%)">KEIN ABO</span>
    </div>
  </header>
  <main style="padding:0 22px">
    <section style="border-top:var(--rule) solid var(--ink);padding:13px 0">
      <strong style="font:700 22px var(--font-head)">Noch 3 Gratis-Auswertungen</strong>
      <div style="display:flex;gap:6px;margin-top:13px;height:12px">
        <span style="flex:1;background:var(--hair)"></span><span style="flex:1;background:var(--hair)"></span>
        <span style="flex:1;background:var(--ac)"></span><span style="flex:1;background:var(--ac)"></span><span style="flex:1;background:var(--ac)"></span>
      </div>
      <div style="font-size:15px;color:var(--sub);margin-top:9px">2 von 5 genutzt. Kein automatisches Abo.</div>
    </section>
    <section style="background:var(--card);padding:15px 16px 12px;margin-top:8px;border-left:calc(3 * var(--rule)) solid var(--ac)">
      <h2 style="font:700 24px var(--font-head);margin:0 0 7px">Weiter bestimmen</h2>
      <div style="font-size:16px;line-height:1.4">Mit Abo kannst du nach den fünf Gratis-Auswertungen weiter schätzen lassen.</div>
      <div role="button" style="border-top:var(--rule) solid var(--hair);margin-top:15px;display:flex;justify-content:space-between;align-items:center;min-height:62px">
        <span style="font-weight:600;font-size:17px">Monatsabo</span>
        <b style="font:700 19px var(--font-num);color:var(--ac)">4,99 € / Monat ›</b>
      </div>
      <div role="button" style="border-top:var(--rule) solid var(--hair);border-bottom:var(--rule) solid var(--hair);display:flex;justify-content:space-between;align-items:center;min-height:62px">
        <span style="font-weight:600;font-size:17px">Jahresabo</span>
        <b style="font:700 19px var(--font-num);color:var(--ac)">39,99 € / Jahr ›</b>
      </div>
      <p style="font-size:15px;color:var(--sub);line-height:1.4;margin:12px 0 2px">Automatische Verlängerung zum gewählten Preis, bis du kündigst. Verwaltung über den App-Store.</p>
    </section>
    <div style="margin-top:12px">
      <div role="button" style="color:var(--ac);font-size:16px;font-weight:700;line-height:48px">Käufe wiederherstellen →</div>
      <div role="button" style="border-top:var(--rule) solid var(--hair);display:flex;justify-content:space-between;align-items:center;min-height:48px;font-size:16px"><span>Sprache</span><b>Deutsch ›</b></div>
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:15px;color:var(--ac);border-top:var(--rule) solid var(--hair)">
        <span role="button" style="line-height:48px">Datenschutz</span><span role="button" style="line-height:48px">Nutzungsbedingungen</span>
      </div>
    </div>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:55px 85px 110px 53px 63px;padding:0 12px 20px;height:76px;align-items:center;text-align:center;font-size:14px;font-weight:600">
    <span style="line-height:52px">Start</span><span style="line-height:52px">Sammlung</span>
    <b style="background:var(--ac2);color:var(--ink);padding:8px 0;border-radius:var(--radius)">
      <svg width="25" height="21" viewBox="0 0 26 22" style="display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <span style="line-height:52px">Wert</span><b style="color:var(--ac2);line-height:52px;border-top:var(--rule) solid var(--ac2)">Profil</b>
  </nav>
</div>
```

### 6-b Der Vertragsauszug: Statt einer Verkaufsfläche und verstreuter Kontoeinstellungen ist das laufende Abo mit nächster Zahlung und direktem Zugang zur Kündigung der zentrale Inhalt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="background:var(--ink);color:var(--onac);padding:37px 22px 20px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <h1 style="font:700 31px var(--font-head);margin:0">Profil</h1>
      <span style="color:var(--ac2);font-size:15px;font-weight:700">ABO AKTIV</span>
    </div>
    <h2 style="font:700 24px var(--font-head);margin:27px 0 3px">Monatsabo</h2>
    <div style="font:800 39px var(--font-num);font-variant-numeric:tabular-nums">4,99 € <span style="font-size:18px;font-weight:500">pro Monat</span></div>
    <div style="margin-top:12px;font-size:16px;line-height:1.5">Nächste Zahlung: 18. Juli 2026<br>Verlängert sich automatisch.</div>
    <div role="button" style="margin-top:19px;background:var(--ac2);color:var(--ink);font-size:18px;font-weight:700;padding:16px;display:flex;justify-content:space-between;border-radius:var(--radius)">Abo kündigen <span>↗</span></div>
    <div style="font-size:15px;line-height:1.4;margin-top:10px">Öffnet die Aboverwaltung im Store. Dort bestätigst du die Kündigung.</div>
  </header>
  <main style="padding:20px 22px">
    <div style="font:700 21px var(--font-head)">Tarif ändern</div>
    <div role="button" style="margin-top:8px;display:flex;align-items:center;justify-content:space-between;min-height:56px;border-top:var(--rule) solid var(--ink);border-bottom:var(--rule) solid var(--hair)">
      <span style="font-size:17px">Jahresabo</span><b style="font-size:18px;color:var(--ac)">39,99 € / Jahr ›</b>
    </div>
    <p style="color:var(--sub);font-size:15px;line-height:1.4;margin:10px 0 14px">Wann der Wechsel wirksam wird, zeigt dir der Store vor der Bestätigung.</p>
    <div style="font:700 21px var(--font-head);margin-bottom:5px">Einstellungen</div>
    <div role="button" style="display:flex;justify-content:space-between;align-items:center;min-height:46px;border-top:var(--rule) solid var(--ink)"><span>Sprache</span><b>Deutsch ›</b></div>
    <div role="button" style="line-height:48px;color:var(--ac);font-weight:600;border-top:var(--rule) solid var(--hair)">Käufe wiederherstellen</div>
    <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--ac);border-top:var(--rule) solid var(--hair)">
      <span role="button" style="line-height:48px">Datenschutz</span><span role="button" style="line-height:48px">Nutzungsbedingungen</span>
    </div>
  </main>
  <nav style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:55px 85px 110px 53px 63px;padding:0 12px 20px;height:76px;align-items:center;text-align:center;font-size:14px;font-weight:600">
    <span style="line-height:52px">Start</span><span style="line-height:52px">Sammlung</span>
    <b style="background:var(--ac2);color:var(--ink);padding:8px 0;border-radius:var(--radius)">
      <svg width="25" height="21" viewBox="0 0 26 22" style="display:block;margin:0 auto 3px" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 6H7L10 2H16L19 6H24V20H2Z"/><circle cx="13" cy="13" r="5"/></svg>Bestimmen</b>
    <span style="line-height:52px">Wert</span><b style="color:var(--ac2);line-height:52px;border-top:var(--rule) solid var(--ac2)">Profil</b>
  </nav>
</div>
```

### 7-a Die Fundgeschichte: Statt drei verkleinerten Smartphone-Rahmen und einer Kennzahlenzeile führt eine vertikale redaktionelle Erzählung vom einzelnen Fund bis zur nachvollziehbaren Schätzung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="padding:39px 22px 19px">
    <div style="font:800 24px var(--font-head);color:var(--ac)">Kartenwert</div>
    <h1 style="font:700 34px/1.12 var(--font-head);margin:14px 0 0">Vom Fund<br>zur Wertspanne.</h1>
  </header>
  <main style="padding:0 22px">
    <section style="border-top:var(--rule) solid var(--ink);display:flex;align-items:center;gap:16px;padding:17px 0">
      <div style="flex:1">
        <div style="font:800 27px var(--font-num);color:var(--ac)">01</div>
        <h2 style="font:700 23px var(--font-head);margin:3px 0 7px">Fotografieren</h2>
        <div style="font-size:16px;line-height:1.4">Eine Karte aufnehmen. Bei Münzen beide Seiten.</div>
      </div>
      <svg width="113" height="137" viewBox="0 0 113 137">
        <path d="M4 30V4H30M83 133H109V107" fill="none" stroke="var(--ac)" stroke-width="calc(2 * var(--rule))"/>
        <g transform="rotate(8 56 68)">
          <rect x="19" y="12" width="75" height="111" fill="var(--card)" stroke="var(--ink)" stroke-width="var(--rule)"/>
          <path d="M26 29H87V87H26Z" fill="var(--tint)"/>
          <circle cx="69" cy="43" r="10" fill="var(--ac2)"/>
          <path d="M26 80L47 49L64 72L76 58L87 81V87H26Z" fill="var(--ac)"/>
          <path d="M27 96H83M27 105H68" stroke="var(--line)" stroke-width="var(--rule)"/>
        </g>
      </svg>
    </section>
    <section style="border-top:var(--rule) solid var(--ink);padding:16px 0">
      <div style="display:flex;align-items:baseline;gap:15px"><span style="font:800 27px var(--font-num);color:var(--ac)">02</span><strong style="font:700 23px var(--font-head)">Ausgabe klären</strong></div>
      <p style="font-size:16px;line-height:1.4;margin:8px 0 12px">Bei Unsicherheit fragen wir nach, statt einen Preis zu raten.</p>
      <div style="background:var(--tint);padding:12px 15px;border-left:calc(2 * var(--rule)) solid var(--ac);font-size:16px;line-height:1.5">
        <b>Glurak · Basis-Set · 4/102</b><br>Deutsch · 1. Auflage
      </div>
    </section>
    <section style="background:var(--ac);color:var(--onac);padding:19px">
      <div style="display:flex;gap:14px;align-items:baseline"><span style="font:800 26px var(--font-num)">03</span><strong style="font:700 23px var(--font-head)">Wert verstehen</strong></div>
      <div style="margin-top:14px;display:flex;justify-content:space-between;align-items:center">
        <span style="background:var(--ac2);color:var(--ink);font-weight:700;font-size:17px;padding:8px 21px 8px 10px;clip-path:polygon(0 0,100% 0,91% 50%,100% 100%,0 100%)">Wertvoll</span>
        <strong style="font:800 28px var(--font-num)">300–550 €</strong>
      </div>
      <div style="font-size:15px;line-height:1.5;margin-top:13px">KI-Schätzung, kein Händlerpreis.<br>Demoquelle · Beispielabruf 12.06.26, 14:32</div>
    </section>
    <div style="padding-top:18px;font-size:16px;line-height:1.45"><b>Danach entscheidest du:</b><br>In einen Ordner legen oder das nächste Stück bestimmen.</div>
  </main>
</div>
```

### 7-b Die Prüfstrecke: Statt eines linearen Wettbewerbervergleichs mit drei Miniaturbildschirmen zeigt ein verzweigter Ablauf ausdrücklich, wann Kartenwert die Bewertung verweigert.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <header style="background:var(--ink);color:var(--onac);padding:37px 22px 22px">
    <div style="font-size:14px;color:var(--ac2);font-weight:700;letter-spacing:1px">KARTENWERT · ABLAUF</div>
    <h1 style="font:700 32px/1.15 var(--font-head);margin:13px 0 0">Erst die Ausgabe.<br>Dann der Wert.</h1>
  </header>
  <main style="padding:18px 22px">
    <div style="display:flex;align-items:baseline;gap:13px">
      <b style="font:800 27px var(--font-num);color:var(--ac)">1</b>
      <strong style="font:700 23px var(--font-head)">Objekt aufnehmen</strong>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin:9px 0 0;padding:12px 0;border-top:var(--rule) solid var(--ink);border-bottom:var(--rule) solid var(--ink)">
      <div style="font-size:16px;line-height:1.5"><b>Karte</b><br>Vorderseite</div>
      <span style="font-size:15px;color:var(--sub)">oder</span>
      <div style="font-size:16px;line-height:1.5;text-align:right"><b>Münze</b><br>Beide Seiten</div>
    </div>
    <svg width="100%" height="37" viewBox="0 0 346 37" style="display:block">
      <path d="M58 0V12H288V0M173 12V34M166 27L173 34L180 27" fill="none" stroke="var(--ac)" stroke-width="var(--rule)"/>
    </svg>
    <div style="background:var(--tint);padding:15px">
      <div style="display:flex;align-items:baseline;gap:13px"><b style="font:800 27px var(--font-num);color:var(--ac)">2</b><strong style="font:700 22px var(--font-head)">Ausgabe eindeutig?</strong></div>
      <div style="font-size:16px;line-height:1.4;margin-top:7px">Sprache, Set und Nummer prüfen. Bei Münzen auch Jahr und Prägestätte.</div>
    </div>
    <svg width="100%" height="35" viewBox="0 0 346 35" style="display:block">
      <path d="M173 0V12H75V33M173 12H274V33" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"/>
    </svg>
    <div style="display:flex;gap:15px;align-items:stretch">
      <div style="flex:1;border-top:calc(2 * var(--rule)) solid var(--warn);padding-top:9px">
        <b style="color:var(--warn);font-size:18px">Noch offen</b>
        <div style="font-size:16px;line-height:1.45;margin-top:5px">Detailfoto oder Rückfrage.</div>
        <div style="font-size:16px;font-weight:700;margin-top:8px">Kein Preis.</div>
      </div>
      <div style="flex:1;border-top:calc(2 * var(--rule)) solid var(--ok);padding-top:9px">
        <b style="color:var(--ok);font-size:18px">Bestätigt</b>
        <div style="font-size:16px;line-height:1.45;margin-top:5px">Passende Daten suchen.</div>
        <div style="font-size:16px;font-weight:700;margin-top:8px">Weiter zu 3 ↓</div>
      </div>
    </div>
    <section style="margin-top:20px;background:var(--ac);color:var(--onac);padding:16px">
      <div style="font:700 23px var(--font-head)">3　Einschätzung</div>
      <p style="font-size:16px;line-height:1.45;margin:9px 0">Wertvoll · Ein paar Euro · Kleinkram</p>
      <div style="font-size:15px;line-height:1.5;border-top:var(--rule) solid var(--onac);padding-top:9px">Wertspanne mit Quelle und Abrufzeit.<br>KI-Schätzung, kein Händlerpreis.</div>
    </section>
    <div style="font-size:15px;color:var(--sub);margin-top:13px">Fehlt eine belastbare Quelle, bleibt der Wert offen.</div>
  </main>
</div>
```

## 3. Empfehlung je Bildschirm nach A–F

**Wichtige Einschränkung:** Im übermittelten Auftrag stehen die Gewichte A–F, aber nicht die Definitionen der sechs Kriterien. Ich werde diese Lücke nicht mit einer vermeintlich bekannten Bewertungsmatrix kaschieren. Für eine nachvollziehbare Empfehlung verwende ich folgende **eigene, vorläufige Operationalisierung** mit exakt den vorgegebenen Gewichten.

### Bewertungsmaßstab

| Kriterium | Gewicht | Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Kernaufgabe: Findet der Nutzer ohne Erklärung den richtigen nächsten Schritt? |
| B | 20 % | Eigenständigkeit: Abstand zur Referenz, Wiedererkennbarkeit, gestalterische Qualität |
| C | 15 % | Lesbarkeit und Bedienbarkeit: insbesondere ältere Nutzer, Tippflächen und lange Übersetzungen |
| D | 10 % | Umsetzbarkeit: technische Robustheit, Aufwand, verfügbare Daten |
| E | 20 % | Vertrauen: ehrliche Bewertung, verständliche Unsicherheit, faire Abos |
| F | 10 % | Wachstum: erwarteter Beitrag zu Aktivierung, Wiederkehr und nachhaltigem Abo-Abschluss |

Bewertung von 1 bis 5. Sämtliche Noten sind **Experteneinschätzungen, keine gemessenen Nutzer- oder Umsatzdaten**.

### Gesamtbewertung

| Bildschirm | Variante | A 25 % | B 20 % | C 15 % | D 10 % | E 20 % | F 10 % | Gesamt / 5 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a** | 5 | 5 | 4 | 4 | 5 | 5 | **4,75** |
| | b | 4 | 4 | 5 | 4 | 5 | 4 | 4,35 |
| 2 Ausgabe | **a** | 5 | 5 | 5 | 3 | 5 | 5 | **4,80** |
| | b | 4 | 4 | 4 | 4 | 5 | 4 | 4,20 |
| 3 Menü | **a** | 5 | 4 | 4 | 5 | 5 | 4 | **4,55** |
| | b | 4 | 5 | 3 | 3 | 5 | 4 | 4,15 |
| 4 Sammlung | **a** | 5 | 5 | 4 | 4 | 5 | 5 | **4,75** |
| | b | 4 | 5 | 3 | 3 | 5 | 5 | 4,25 |
| 5 Ergebnis | **a** | 5 | 5 | 5 | 4 | 5 | 5 | **4,90** |
| | b | 4 | 4 | 4 | 4 | 5 | 4 | 4,20 |
| 6 Profil | a | 5 | 4 | 4 | 5 | 5 | 5 | 4,65 |
| | **b** | 5 | 5 | 5 | 4 | 5 | 4 | **4,80** |
| 7 Gesamtbild | **a** | 5 | 5 | 5 | 5 | 4 | 5 | **4,80** |
| | b | 4 | 5 | 4 | 5 | 5 | 4 | 4,50 |

**Meine Auswahl: 1-a · 2-a · 3-a · 4-a · 5-a · 6-b · 7-a.**

Bei Bildschirm 6 ist die Auswahl allerdings keine Empfehlung, den anderen Zustand wegzulassen. Dazu gleich mehr.

### 3.1 Start — Empfehlung 1-a, Der Fundbogen

| Kriterium | Begründung |
|---|---|
| A | Eine dominante Handlung. Ein Erbe muss nicht zuerst lernen, welche Funktionen die App unterscheidet. |
| B | Dunkle Untersuchungsfläche, Fundfahne, Passzeichen und eigenständige Objektillustration ergeben die stärkste Markenansicht. |
| C | Die große Hauptaktion ist leicht zu treffen. 1-b erklärt die Aufnahme für Münzen dennoch etwas besser. |
| D | Der offene Vorgang benötigt eine lokale Speicherung des Bearbeitungsstands. Das ist überschaubar und produktseitig wertvoll. |
| E | Das Restkontingent ist vor der Aufnahme sichtbar. Ein unsicheres Objekt erhält ausdrücklich keinen Preis. |
| F | Meine Hypothese: weniger Entscheidungen vor dem ersten Foto und eine sichtbare Fortsetzung erhöhen die Zahl abgeschlossener Bestimmungen. |

**Strenges Urteil:** Die auf dem Marktführer-Start gleichrangig angebotene Zustandsschätzung würde ich nicht übernehmen. Der Zustand ist ohne eindeutige Ausgabe kein sinnvoller gleichrangiger Einstieg.

Der Start darf auch nicht zum Content-Portal mit Artikeln über angeblich seltene Münzen werden. Das wäre eine Ablenkung von der Kernleistung.

### 3.2 Welche Ausgabe? — Empfehlung 2-a, Das Prüffenster

| Kriterium | Begründung |
|---|---|
| A | Eine konkrete Beobachtungsfrage ist leichter zu beantworten als die Auswahl zwischen mehreren Fachbezeichnungen. |
| B | Der vergrößerte Ausschnitt als Arbeitsfläche unterscheidet Kartenwert deutlich von einer Treffer- und Preislisten-App. |
| C | Ein großer Ausschnitt und zwei untereinanderliegende Antworten funktionieren besser als zwei schmale Vergleichsspalten. |
| D | Schwachpunkt: Der relevante Ausschnitt muss zuverlässig gefunden werden. Das verlangt mehr als reine Texterkennung. |
| E | Die Oberfläche verhindert, dass Nutzer bei mehreren Möglichkeiten einfach die teuerste Ausgabe wählen. |
| F | Eine verständliche Rückfrage kann Unsicherheit in einen erfolgreich abgeschlossenen Vorgang verwandeln, statt einen Abbruch zu erzeugen. |

**Hier liegt der größte Produkthebel der gesamten App.**

Wenn die Erkennung ausgerechnet den entscheidenden Stempel nicht erkennen kann, darf die App nicht dieselbe Unsicherheit in einem scheinbar sicheren Vergleich weiterreichen.

Notwendige Entscheidungslogik:

| Situation | Reaktion |
|---|---|
| Ausgabe eindeutig erkannt und ausreichend abgesichert | Ergebnis anzeigen |
| Nur ein Merkmal offen | 2-a mit konkreter Rückfrage |
| Mehrere optisch unterscheidbare Ausgaben | Vergleich nach dem Prinzip 2-b |
| Foto ungeeignet | Gezieltes neues Foto anfordern |
| Nutzer weiß es nicht | Vorgang offen speichern |
| Ausgabe bestätigt, aber keine belastbaren Wertdaten | Ausgabe zeigen, Wert ausdrücklich offenlassen |

**Meine Empfehlung für die fünf Gratis-Auswertungen:** Fehlgeschlagene Erkennung, Rückfragen, Wiederholungsfotos und eine fehlende Wertgrundlage sollten keine Gratis-Auswertung verbrauchen. Sonst monetarisiert das Produkt seine eigene Unsicherheit.

### 3.3 Menüleiste — Empfehlung 3-a, Das Druckregister

| Kriterium | Begründung |
|---|---|
| A | Die fünf Begriffe sind unmittelbar lesbar. Nur die Kamera erhält eine ergänzende Bildmarke. |
| B | Die vollflächige dunkle Typografie-Leiste ist ausreichend eigenständig; 3-b ist gestalterisch noch markanter. |
| C | 3-a vermeidet zusätzliche Symboldeutung. Die fünf festen Plätze bleiben bei langen Übersetzungen eine erhebliche Einschränkung. |
| D | Einfachere Umsetzung, weniger individuelle Symbole und weniger Probleme mit überstehenden Elementen. |
| E | Alle Ziele sind offen sichtbar. Weder Wert noch Profil werden hinter einem versteckten Menü vergraben. |
| F | Die dauerhaft erreichbare Kamera unterstützt neue Bestimmungen aus jeder Hauptrubrik. |

**Ich widerspreche einem möglichen Missverständnis der Vorgabe:** Fünf Menüplätze, ausgeschriebene Begriffe, acht Sprachen und beliebig große Bedienungsschrift sind auf 390 px nicht gleichzeitig uneingeschränkt erfüllbar.

Die Lösung ist nicht, die Beschriftungen immer kleiner zu machen.

Für die Produktion:

- Lokalisierte Kurzbezeichnungen für die Menüleiste redaktionell festlegen.
- Den zentralen Kameraplatz bei Bedarf zweizeilig beschriften.
- Die Menühöhe bei großer Systemschrift wachsen lassen.
- Keine abgeschnittenen Begriffe mit Auslassungspunkten.
- Die Kamera als Aktion behandeln, nicht als dauerhaft ausgewählten Inhaltsbereich.

Die statischen Entwürfe zeigen die deutsche Standardansicht, keine nachgewiesene universelle Lösung für acht Sprachen.

### 3.4 Sammlung — Empfehlung 4-a, Die Neunertasche

| Kriterium | Begründung |
|---|---|
| A | Das vertraute Prinzip eines Sammelalbums braucht wenig Erklärung. Neun feste Plätze sind unmittelbar erkennbar. |
| B | Der stärkste Bruch mit der Depot-Optik der Referenz. Ein physischer Ordner statt eines Finanzprodukts. |
| C | 4-a überlässt den Objekten mehr Breite als die seitliche Registrierung von 4-b. |
| D | Eine feste Neunerstruktur ist berechenbar. Echte Fotos und sinnvolle Ausschnitte erfordern dennoch saubere Bildverarbeitung. |
| E | Die Sammlung bleibt auch dann wertvoll und benutzbar, wenn einzelne Marktpreise fehlen oder unklar sind. |
| F | Ordnen, Wiederfinden und Weiterfüllen geben einen eigenständigen Grund zur Rückkehr, unabhängig vom nächsten Scan. |

**Wichtig:** Die gezeichneten Karten in diesen HTML-Entwürfen sind Platzhalter für die eigenen Aufnahmen. In der echten Sammlung dürfen sie nicht aussehen wie generische Fantasiekarten.

Von 4-b würde ich genau zwei Dinge übernehmen:

1. Sichtbare freie Steckplätze zum Einordnen neuer Stücke.
2. Einen direkten Seitensprung bei großen Ordnern.

Eine unveränderliche Reihenfolge nach Marktwert lehne ich ab. Ein Sammler ordnet seine Karten möglicherweise nach Setnummer, Motiv, Erwerbsdatum oder eigener Systematik. Das Produkt sollte diese Ordnung respektieren.

Für Münzen würde ich die zweiseitige Fachansicht aus 3-a verwenden, nicht das Kartenraster gewaltsam auf runde Objekte übertragen.

### 3.5 Ergebnis — Empfehlung 5-a, Der Wertbeleg

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer erkennt sofort, welches Objekt bestimmt wurde, wie es eingeordnet wird und welche Spanne gemeint ist. |
| B | Die Fundfahne wird vom Start bis zum Ergebnis sinnvoll weiterverwendet. Keine Wiederholung der Referenzskala. |
| C | Große Zahlen und ein sprachliches Urteil sind besser erfassbar als vier Zustandszeilen oder zusätzliche Diagramme. |
| D | Ein gemeinsamer Ergebnisaufbau ist für Karten und Münzen einfacher als zahlreiche objektartspezifische Diagramme. |
| E | Quelle, Zeitpunkt und Unsicherheit gehören direkt zum Ergebnis und nicht hinter ein unscheinbares Informationssymbol. |
| F | Ein verständliches Ergebnis macht die erste erfolgreiche Bestimmung zum überzeugendsten Argument für weitere Auswertungen. |

**Das Ergebnis ist wichtiger als die Paywall.** Eine App, deren Wertangabe man nicht erklären oder überprüfen kann, hat ein Vertrauensproblem, das sich durch kein besseres Abo-Design lösen lässt.

Die Darstellung aus 5-b würde ich teilweise für gewöhnliche Umlaufmünzen übernehmen: Die explizite Unterscheidung zwischen Nennwert und möglichem Sammlerwert ist dort hilfreich.

Drei unbequeme Produktfragen müssen vor der Implementierung beantwortet werden:

| Problem | Meine Forderung |
|---|---|
| Woher stammt die Spanne? | Tatsächliche Datenquelle und möglichst Art der Vergleichsdaten benennen. Angebotspreise nicht als realisierte Verkäufe darstellen. |
| Was bedeutet „Wertvoll“? | Nachvollziehbare, verbindlich definierte Einordnungslogik festlegen. Keine vom Sprachmodell spontan gewählte Bewertung. |
| Was geschieht bei schwachen Daten? | Keine Zahl anzeigen, wenn die Schätzung nicht hinreichend begründbar ist. Auch nicht mit einem nachträglichen KI-Hinweis. |

Die dritte Urteilskategorie **„Kleinkram“** erfülle ich im Entwurf, halte sie aber für sprachlich problematisch. Für einen Erben kann ein finanziell unbedeutendes Objekt emotional wichtig sein. „Geringer Marktwert“ wäre sachlicher. Wenn die drei vorgegebenen Bezeichnungen verbindlich bleiben, sollte zumindest stets erkennbar sein, dass ausschließlich der geschätzte Marktwert beurteilt wird.

### 3.6 Profil — Empfehlung 6-b, Der Vertragsauszug

| Kriterium | Begründung |
|---|---|
| A | Bei aktivem Abo sind Zahlungsbetrag, nächster Termin und Kündigungsweg unmittelbar auffindbar. |
| B | Eine Vertragsübersicht statt eines austauschbaren Premium-Banners verleiht dem Produkt eine eigene Haltung. |
| C | Preis und wichtigste Aktion sind groß und ohne Suche lesbar. |
| D | Der tatsächliche Verlängerungsstatus und der Kündigungsweg müssen für die jeweilige Store-Plattform zuverlässig integriert werden. |
| E | Keine versteckte Kündigung, keine künstliche Gratistest-Erzählung und keine verdeckte Jahresabbuchung. |
| F | Meine Erwartung ist weniger vermeidbarer Frust. Eine höhere Conversion oder niedrigere Kündigungsrate ist damit nicht bewiesen. |

**Die Wahl zwischen 6-a und 6-b ist als reine Designentscheidung eigentlich falsch.** Beide werden für unterschiedliche Kontozustände benötigt.

| Kontozustand | Richtige Profilansicht |
|---|---|
| Gratis-Auswertungen vorhanden | 6-a, Restkontingent zuerst |
| Gratis-Auswertungen aufgebraucht | 6-a, Leistungsumfang und Tarifwahl zuerst |
| Monatsabo aktiv | 6-b, nächste Monatszahlung und Kündigung |
| Jahresabo aktiv | 6-b, tatsächlicher Jahresbetrag und nächster Zahlungstermin |
| Gekündigt, aber noch nutzbar | Enddatum und verbleibenden Zugang anzeigen; keine weitere Verlängerung behaupten |
| Abo abgelaufen | Tarifwahl und Wiederherstellung anbieten |
| Store-Status nicht verfügbar | Status als unbekannt kennzeichnen, nicht ungeprüft zum Neukauf auffordern |

#### Abo-Preise

Die im Entwurf verwendeten Beträge sind **Preisannahmen für einen Test**, keine aus Studien oder Wettbewerbsdaten abgeleiteten Optimalpreise.

| Tarif | Beispielpreis | Einordnung |
|---|---:|---|
| Gratis | 5 abgeschlossene Auswertungen | Ohne Zahlungsmittel und ohne automatisches Abo |
| Monat | 4,99 € | Niedrige zeitliche Bindung; besonders relevant für Erben |
| Jahr | 39,99 € | Für dauerhaft aktive Sammler |
| Woche | Nicht anbieten | Vorgabe und fachlich sinnvolle Abgrenzung |

Rechnerisch sicher:

- Zwölf Monatszahlungen zu 4,99 € ergeben 59,88 €.
- Das Jahresabo zu 39,99 € wäre gegenüber diesen zwölf Zahlungen 19,89 € beziehungsweise rund 33,2 % günstiger.
- Der rechnerische Monatsbetrag des Jahresabos wäre etwa 3,33 €. Abgebucht würden dennoch **39,99 € auf einmal**.

Ich würde den Jahresbetrag immer mindestens ebenso deutlich wie den rechnerischen Monatsbetrag anzeigen.

**Widerspruch zur bequemen Abo-Annahme:** Erben mit einer einmalig zu prüfenden Sammlung sind nicht automatisch geeignete Jahresabonnenten. Ein fairer Monatszugang ist für sie möglicherweise das bessere Produkt. Ob die Beispielpreise wirtschaftlich funktionieren, hängt unter anderem von Erkennungskosten, Datenlizenzkosten, tatsächlicher Nutzung und Store-Abgaben ab. Dazu liefert der Auftrag keine Zahlen.

#### Kündigung und Store-Regeln

**Aus dem Gedächtnis, nicht live verifiziert:** Native Store-Abos werden bei Apple und Google grundsätzlich über die jeweilige Aboverwaltung verwaltet. Die App kann den Zugang zu dieser Verwaltung direkt anbieten. Ob und wie viele weitere Bestätigungen erforderlich sind, kontrolliert nicht allein die App.

Deshalb ist folgende Unterscheidung verbindlich für meine Empfehlung:

| Formulierung | Urteil |
|---|---|
| „Mit einem Tipp zur Kündigung“ | Sinnvoll, wenn tatsächlich direkt die passende Verwaltung geöffnet wird |
| „Abo kündigen“ mit erklärendem Untertext zum Store | Meine Empfehlung |
| „Mit einem Tipp endgültig gekündigt“ | Nicht versprechen, wenn der Store weitere Schritte verlangt |
| „Jederzeit kündbar“ | Nur zusammen mit verständlicher Erklärung der Verlängerung und tatsächlichen Zugangszeit |

Preise, Vertragsstatus und Zahlungstermine müssen im echten Produkt aus den verfügbaren Store-Daten kommen, nicht aus fest einprogrammierten Designtexten.

Vor Veröffentlichung sind insbesondere die dann aktuellen Fassungen der Apple App Review Guidelines zu Abonnements, Apples StoreKit-Dokumentation zur Abonnementverwaltung sowie Googles Play-Richtlinien und Billing-Dokumentation für Abos zu prüfen. Die gezeigten HTML-Entwürfe allein sind kein Nachweis einer Store-Freigabefähigkeit.

### 3.7 Gesamtbild — Empfehlung 7-a, Die Fundgeschichte

| Kriterium | Begründung |
|---|---|
| A | Drei verständliche Verben vermitteln das Produkt ohne Fachwissen. |
| B | Der redaktionelle Ablauf führt die eigenständige Gestaltung durch alle drei Schritte. |
| C | Eine vertikale Abfolge ist auf dem Smartphone besser lesbar als drei nebeneinander verkleinerte Geräteansichten. |
| D | Mit vorhandenen visuellen Elementen umsetzbar. |
| E | 7-b ist bei der Darstellung von Unsicherheit ehrlicher und vollständiger. Diese Logik muss auch hinter 7-a gelten. |
| F | 7-a eignet sich besser zur Erklärung des Nutzens vor der ersten Bestimmung und als Grundlage für Store-Screenshots. |

Meine Empfehlung lautet: **7-a für die Kommunikation, 7-b als fachliche Grundlage des tatsächlichen Ablaufs.**

Ich würde keine feste Anzahl von Tippern bis zum Wert versprechen. Bei unbekannter Ausgabe, unbrauchbarem Bild oder fehlender Preisquelle wäre dieses Versprechen entweder falsch oder ein Anreiz, die fachliche Prüfung abzukürzen.

### 3.8 Gegenprüfung der bindenden Gestaltungsregeln

Zur Kontrolle der Eigenständigkeit verwende ich die sechs Aufbaupunkte und sechs sichtbaren Punkte des Auftrags.

**Aufbau:** H = Hauptelement, A = Anordnung, D = Diagrammart, K = Hauptknöpfe, G = Gruppierung, T = Bildschirm-Aufteilung.

**Sichtbar:** F = Farbwelt, S = Schrift, O = Formen, Y = Symbole, R = Startanordnung, W = Wortwahl.

Bei der Farbwelt zähle ich bewusst keinen sicheren Unterschied, weil die Referenzen nur in Graustufen vorliegen. Ebenso werte ich das bloße Fehlen eines Diagramms auf beiden Seiten nicht als Unterschied.

| Variante | Abweichende Aufbaupunkte | Anzahl | Sichtbar abweichende Punkte | Anzahl |
|---|---|---:|---|---:|
| 1-a | H, A, K, G, T | 5 | S, O, Y, R, W | 5 |
| 1-b | H, A, K, G, T | 5 | S, O, Y, R, W | 5 |
| 2-a | H, A, K, G, T | 5 | S, O, Y, R, W | 5 |
| 2-b | H, A, K, G, T | 5 | S, O, Y, R, W | 5 |
| 3-a | H, A, K, G, T | 5 | S, O, Y, R, W | 5 |
| 3-b | H, A, K, G, T | 5 | S, O, Y, R, W | 5 |
| 4-a | H, A, D, K, G, T | 6 | S, O, Y, R, W | 5 |
| 4-b | H, A, D, K, G, T | 6 | S, O, Y, R, W | 5 |
| 5-a | H, A, D, K, G, T | 6 | S, O, Y, R, W | 5 |
| 5-b | H, A, D, K, G, T | 6 | S, O, Y, R, W | 5 |
| 6-a | H, A, K, G, T | 5 | S, O, R, W | 4 |
| 6-b | H, A, K, G, T | 5 | S, O, R, W | 4 |
| 7-a | H, A, D, G, T | 5 | S, O, Y, R, W | 5 |
| 7-b | H, A, D, G, T | 5 | S, O, Y, R, W | 5 |

Das ist eine **gestalterische Selbstprüfung**, keine unabhängige Ähnlichkeitsmessung, kein Rechtsgutachten und keine pixelgenaue Browser-Abnahme. Bei Bildschirm 3 bezieht sie sich auf die vollständige gelieferte Bildschirmreferenz einschließlich des dargestellten Sammlungsinhalts; die vorgegebene Reihenfolge der fünf Navigationsziele bleibt absichtlich erhalten.

Die Entwürfe vermeiden die ausgeschlossenen Gestaltungsmuster. Die beiden Markenmerkmale Fundfahne und Passzeichen sind auf beiden Startvarianten vorhanden.

Die statischen 390×844-Entwürfe sind dagegen **noch kein Nachweis** für sämtliche 44-pt-Trefferflächen, komplett geladene Schriften, große Systemschrift oder alle acht Übersetzungen. Dafür sind gerenderte Ansichten und tatsächliche Interaktionselemente erforderlich. Eine Produktionsfreigabe ohne diese Prüfung wäre unseriös.

**Mein abschließendes Urteil:** Kartenwert sollte nicht versuchen, wie ein besseres Börsendepot für Sammelobjekte auszusehen. Das eigenständige Produktversprechen ist die sorgfältige Bestimmung eines physischen Gegenstands mit einer nachvollziehbaren, begrenzten Wertangabe. Genau daraus sollten Gestaltung, Wiederkehr und Zahlungsbereitschaft entstehen.
