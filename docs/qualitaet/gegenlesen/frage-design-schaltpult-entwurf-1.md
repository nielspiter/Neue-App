# Gegenlesen: frage-design-schaltpult-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-schaltpult-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-schaltpult-soll.md · geschätzte Kosten: 1.01 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigener Grundstil

### REGIE 74 – die Fernbedienung als Tonregie

**Inspiration:** Ein analoges Tonregiepult der Siebziger mit beschrifteten Schaltleisten, angeschnittenem Stellrad, mechanischen Richtungstasten und einer einzigen leuchtenden Markierung für die jeweils wichtigste Bedienhandlung.

**Kennzeichnung:** **[S]** sicher aus dem Auftrag oder unmittelbar überprüfbar · **[G]** Gedächtniswissen, nicht aktuell nachgeschlagen · **[E]** eigener Entwurf, Einschätzung oder Annahme.

| Merkmal | Entscheidung |
|---|---|
| Grundmaterial | Dunkles Brombeerbraun statt Schwarz, aufgehellte Arbeitsflächen, sichtbare Trennlinien |
| Primärfarbe | Elektrisches Lindengelb für aktive Bedienflächen und bestätigte Hauptaktionen |
| Zweitfarbe | Altrosa für mechanische Markierungen, Nebenfunktionen und Orientierung |
| Headline | **Barlow Condensed**, 600/700, Google Fonts |
| Leseschrift | **Archivo**, 400/500/600/700, Google Fonts |
| Ziffern | Barlow Condensed mit tabellarischen Ziffern |
| Schriftstufen | 13–14 px Beschriftung, 16–19 px Bedienung, 26–34 px Überschrift, 44–64 px Leitinformation |
| Formensprache | Flache Platten, rechtwinklige Ausschnitte, maximal 5 px Eckenradius, keine Schatten |
| Eigenzeichen 1 | **Bandkreuz:** ausgestanztes Steuerkreuz aus fünf getrennten Schalttasten |
| Eigenzeichen 2 | **Randwalze:** angeschnittenes Lautstärkerad mit Teilstrichen und feststehender Ablesemarke |
| Eigenzeichen 3 | **Gerätespur:** nummerierte, direkt umschaltbare Geräteauswahl statt Verbindungsampel |

**[G]** Beide Schriftfamilien sind meines Wissens über Google Fonts verfügbar und für die verlangten lateinischen Sprachräume grundsätzlich geeignet. Die konkreten Schriftschnitte und polnischen Sonderzeichen würde ich vor Freigabe anhand der tatsächlich eingebundenen Fontdateien prüfen.

```css
:root {
  --bg: #25151F;
  --card: #392431;
  --ink: #FFF3F5;
  --sub: #D8BFCB;
  --line: #977487;
  --hair: 1px;
  --ac: #DDF869;
  --onac: #25151F;
  --ac2: #FF9DBB;
  --warn: #FFC181;
  --ok: #86E4D2;
  --tint: #502F43;
  --radius: 5px;
  --rule: 3px;
  --font: "Archivo", sans-serif;
  --font-head: "Barlow Condensed", sans-serif;
  --font-num: "Barlow Condensed", sans-serif;
}
```

### Verbindliche Entwurfsentscheidungen

| Punkt | Entscheidung und Widerspruch |
|---|---|
| Foto und Datenschutz | **[S]** „Alles bleibt auf dem iPhone“ widerspricht dem beschriebenen KI-Proxy. Die folgenden Entwürfe setzen lokale Fotoauswertung voraus. Bei einem Proxy müssen die Texte vor dem Fotografieren ausdrücklich geändert und die Übertragung erklärt werden. |
| Fotoerkennung | **[S]** Eine Originalfernbedienung kann verschiedenen Fernsehermodellen beiliegen. Eine eindeutige Modell- oder Baujahrerkennung daraus darf nicht versprochen werden. |
| Verbindungsprüfung | **[G]** Erreichbarkeit im lokalen Netz beweist nicht, dass beide Geräte dieselbe WLAN-Kennung verwenden. Nicht nachweisbare Zustände werden als solche bezeichnet. |
| Lautstärkerad | **[E]** Relative Lautstärkeänderung ohne erfundene absolute Lautstärkezahl. Das Rad bekommt zusätzliche Plus-/Minustasten; eine Drehgeste allein wäre für die Zielgruppe unzureichend. |
| Einrichten | **[E]** Direkte Gerätesuche vor Foto. Wer seinen Fernseher bereits in der Liste findet, soll ihn nicht erst fotografieren müssen. |
| Bezahlung | **[E]** Einmalkauf als Hauptoption. Jahresabo sichtbar, aber ausdrücklich nicht vorausgewählt. Grundfunktionen werden nicht als Probeabo inszeniert. |
| Bedienbarkeit | **[E]** Die wichtigsten Bedienflächen werden möglichst mindestens 48 px hoch ausgelegt. Die Entwürfe sind statische Ansichten, keine bereits getesteten Interaktionsprototypen. |

**Zum Vergleich:** **[S]** Nur der Startbildschirm des Marktführers ist detailliert beschrieben. Für die übrigen sechs Bildschirme ist ein tatsächlicher Nachweis von drei Unterschieden gegenüber seinen konkreten Ansichten nicht möglich. Ich konstruiere deshalb je Variante mindestens drei erkennbare Unterschiede gegenüber der beschriebenen Gestaltung und Bedienarchitektur. Einen bestandenen visuellen Konkurrenztest behaupte ich nicht.

## 2. Vierzehn statische HTML-Entwürfe

Die folgenden Blöcke verwenden ausschließlich die oben definierten Variablen. Die Schriftdateien müssen im gemeinsamen Vorschau-Dokument verfügbar sein. Geräte, Messwerte und Erkennungsergebnisse sind **[E] illustrative Beispielzustände**, keine tatsächlich durchgeführten Geräteprüfungen. Der obere Bereich berücksichtigt Platz für die iPhone-Systemanzeige.

### 1-a Bandkreuz: Ein ausgestanztes Steuerkreuz, eine seitlich angeschnittene Stellwalze und eine horizontale Programmleiste ersetzen Kreisnavigation, Pillenwippen und runde Funktionstasten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:55px 20px auto">
    <div style="display:flex;align-items:end;gap:20px;border-bottom:var(--hair) solid var(--line)">
      <div style="flex:1;border-bottom:var(--rule) solid var(--ac);padding-bottom:9px">
        <span style="color:var(--ac);font:600 16px var(--font-num)">01</span>
        <b style="font:600 29px var(--font-head)"> Wohnzimmer</b>
      </div>
      <div style="padding:12px 0;color:var(--sub)">02　Küche</div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:12px;font-size:15px">
      <span>LG OLED65C3 · 2023</span><b style="color:var(--ok)">Verbunden</b>
    </div>
    <div style="margin-top:19px;display:flex;gap:9px">
      <div style="flex:1;background:var(--card);padding:15px 12px;border-left:var(--rule) solid var(--ok);font-size:16px">Verbindung prüfen</div>
      <div style="display:flex;align-items:center;gap:9px;border:var(--hair) solid var(--ac2);padding:0 13px;color:var(--ac2);border-radius:var(--radius)">
        <svg width="23" height="25" viewBox="0 0 24 26" fill="none" stroke="var(--ac2)" stroke-width="var(--rule)"><path d="M12 1V13M6 6A10 10 0 1 0 18 6"/></svg>
        <b>Ein/Aus</b>
      </div>
    </div>
  </div>
  <div style="position:absolute;top:231px;left:20px;color:var(--sub);font:600 14px var(--font-head);letter-spacing:2px">NAVIGATION</div>
  <div style="position:absolute;top:231px;right:20px;color:var(--sub);font:600 14px var(--font-head);letter-spacing:2px">TON</div>
  <svg style="position:absolute;left:17px;top:260px" width="265" height="246" viewBox="0 0 265 246">
    <g fill="var(--card)" stroke="var(--line)" stroke-width="var(--hair)">
      <path d="M90 1H175V76H90Z"/>
      <path d="M1 81H85V165H1Z"/>
      <path d="M180 81H264V165H180Z"/>
      <path d="M90 170H175V245H90Z"/>
    </g>
    <rect x="90" y="81" width="85" height="84" fill="var(--ac)"/>
    <g fill="none" stroke="var(--ink)" stroke-width="var(--rule)">
      <path d="M116 46L132 30L148 46M51 107L35 123L51 139M214 107L230 123L214 139M116 200L132 216L148 200"/>
    </g>
    <text x="132" y="133" text-anchor="middle" fill="var(--onac)" style="font:700 31px var(--font-head)">OK</text>
    <path d="M2 63H29M2 63V36M236 182H263V209" fill="none" stroke="var(--line)" stroke-width="var(--hair)"/>
  </svg>
  <svg style="position:absolute;right:0;top:258px" width="99" height="250" viewBox="0 0 99 250">
    <path d="M104 5Q-69 125 104 245Z" fill="var(--tint)" stroke="var(--line)" stroke-width="var(--hair)"/>
    <path d="M91 30L99 39M69 50L81 59M52 73L69 80M41 98L57 102M38 125H62M41 152L57 148M52 177L69 170M69 200L81 191M91 220L99 211" fill="none" stroke="var(--sub)" stroke-width="var(--rule)"/>
    <path d="M0 125L23 116V134Z" fill="var(--ac2)"/>
    <path d="M25 8V40M9 24H41M9 226H41" stroke="var(--ink)" stroke-width="var(--rule)"/>
  </svg>
  <div style="position:absolute;top:527px;left:20px;right:20px;display:grid;grid-template-columns:repeat(3,1fr);gap:6px;text-align:center;font-size:15px">
    <div style="background:var(--card);padding:10px">
      <svg width="34" height="28" viewBox="0 0 34 28" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M13 3L3 13L13 23M3 13H22Q31 13 31 25"/></svg><br>Zurück
    </div>
    <div style="background:var(--card);padding:10px">
      <svg width="34" height="28" viewBox="0 0 34 28" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 14L17 2L32 14M6 11V26H28V11M14 26V17H20V26"/></svg><br>Home
    </div>
    <div style="background:var(--card);padding:10px">
      <svg width="34" height="28" viewBox="0 0 34 28" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 10H9L17 4V24L9 18H2ZM22 9L32 19M32 9L22 19"/></svg><br>Stumm
    </div>
  </div>
  <div style="position:absolute;top:611px;left:20px;right:20px;display:flex;align-items:center;background:var(--tint);text-align:center">
    <b style="width:85px;font:600 39px/57px var(--font-num)">−</b>
    <span style="flex:1;border-inline:var(--hair) solid var(--line)">Programm</span>
    <b style="width:85px;font:600 39px/57px var(--font-num)">+</b>
  </div>
  <div style="position:absolute;top:682px;left:20px;right:20px;display:flex;justify-content:space-around;border-top:var(--hair) solid var(--line);font:600 17px/56px var(--font)">
    <span>123</span><span>Quelle</span><span>Tastatur</span>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Pult</b><span>Tafel</span><span>Apps</span><span>Geräte</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Schnittspur: Ein links liegendes Skalenrad, gestaffelte Richtungsschienen und ein breiter unterer Befehlsblock ersetzen die symmetrische Kreisfernbedienung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:55px 20px auto">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div>
        <div style="font:700 34px var(--font-head)">Wohnzimmer</div>
        <div style="color:var(--sub);font-size:15px;margin-top:3px">LG OLED65C3 · 2023</div>
      </div>
      <div style="border-left:var(--rule) solid var(--ac2);padding:8px 12px;color:var(--ac2);font-weight:600">
        <svg width="25" height="24" viewBox="0 0 25 24" fill="none" stroke="var(--ac2)" stroke-width="var(--rule)"><path d="M12 0V11M6 5A9 9 0 1 0 18 5"/></svg><br>Ein/Aus
      </div>
    </div>
    <div style="display:flex;margin-top:17px;border-block:var(--hair) solid var(--line);line-height:48px;font-size:15px">
      <b style="flex:1;color:var(--ok)">Verbunden · Prüfen</b><span>Wechsel: Küche</span>
    </div>
    <div style="display:flex;margin-top:20px;gap:5px;text-align:center;font:600 18px/54px var(--font)">
      <div style="flex:1;background:var(--card)">P −</div>
      <div style="flex:1;background:var(--card)">P +</div>
      <div style="flex:1;background:var(--tint)">Stumm</div>
    </div>
  </div>
  <svg style="position:absolute;left:0;top:286px" width="121" height="316" viewBox="0 0 121 316">
    <path d="M-10 4Q197 158 -10 312Z" fill="var(--card)" stroke="var(--line)" stroke-width="var(--hair)"/>
    <path d="M7 37L1 48M31 59L16 70M49 83L31 92M64 108L43 114M72 133L49 136M76 158H44M72 183L49 180M64 208L43 202M49 233L31 224M31 257L16 246M7 279L1 268" fill="none" stroke="var(--sub)" stroke-width="var(--rule)"/>
    <path d="M116 158L89 147V169Z" fill="var(--ac2)"/>
    <path d="M79 12V44M63 28H95M63 288H95" stroke="var(--ink)" stroke-width="var(--rule)"/>
    <text x="11" y="165" fill="var(--ac)" style="font:600 17px var(--font-head)">TON</text>
  </svg>
  <div style="position:absolute;top:284px;left:132px;right:20px">
    <div style="color:var(--sub);font:600 14px var(--font-head);letter-spacing:2px;margin-bottom:10px">RICHTUNG</div>
    <div style="background:var(--card);text-align:center;padding:20px">
      <svg width="40" height="23" viewBox="0 0 40 23"><path d="M2 21L20 3L38 21" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"/></svg>
    </div>
    <div style="display:grid;grid-template-columns:1fr 84px 1fr;gap:5px;margin:5px 0;text-align:center">
      <div style="background:var(--tint);padding-top:24px">
        <svg width="24" height="36" viewBox="0 0 24 36"><path d="M21 2L5 18L21 34" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"/></svg>
      </div>
      <div style="font:700 34px/88px var(--font-head);background:var(--ac);color:var(--onac)">OK</div>
      <div style="background:var(--tint);padding-top:24px">
        <svg width="24" height="36" viewBox="0 0 24 36"><path d="M3 2L19 18L3 34" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"/></svg>
      </div>
    </div>
    <div style="background:var(--card);text-align:center;padding:20px">
      <svg width="40" height="23" viewBox="0 0 40 23"><path d="M2 2L20 20L38 2" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"/></svg>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:15px">Rad drehen: lauter / leiser</div>
  </div>
  <div style="position:absolute;inset:609px 20px auto">
    <div style="display:flex;gap:7px;text-align:center;font:600 19px/64px var(--font)">
      <div style="flex:1;border:var(--hair) solid var(--line)">Zurück</div>
      <div style="flex:1;border:var(--hair) solid var(--line)">Home</div>
    </div>
    <div style="display:flex;justify-content:space-around;margin-top:10px;background:var(--card);font:600 16px/52px var(--font)">
      <span>Ziffern</span><span>Quelle</span><span>Tastatur</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Pult</b><span>Tafel</span><span>Apps</span><span>Geräte</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Sendertisch: Zwei überbreite Lautstärketasten, unterschiedlich gewichtete Senderschienen und eine eigene Sperrleiste ersetzen die universelle Anordnung gleichartiger Funktionstasten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:55px 20px auto">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div style="font:700 37px var(--font-head)">Großtasten</div>
      <div style="color:var(--ac);font-weight:600;padding:15px 0">Bearbeiten</div>
    </div>
    <div style="font-size:16px;color:var(--sub);margin:5px 0 18px">Wohnzimmer · 6 Tasten</div>
    <div style="display:flex;align-items:center;justify-content:space-between;border-block:var(--hair) solid var(--line);padding:15px 4px;color:var(--ac2)">
      <b style="font:600 25px var(--font-head)">Fernseher ein / aus</b>
      <svg width="32" height="32" viewBox="0 0 32 32" fill="none" stroke="var(--ac2)" stroke-width="var(--rule)"><path d="M16 1V16M8 6A13 13 0 1 0 24 6"/></svg>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:7px;margin-top:17px">
      <div style="background:var(--card);border-top:var(--rule) solid var(--sub);padding:12px 16px 17px">
        <div style="font:600 62px/70px var(--font-num)">−</div>
        <b style="font:600 29px var(--font-head)">Leiser</b>
      </div>
      <div style="background:var(--ac);color:var(--onac);border-top:var(--rule) solid var(--ac);padding:12px 16px 17px">
        <div style="font:600 62px/70px var(--font-num)">+</div>
        <b style="font:600 29px var(--font-head)">Lauter</b>
      </div>
    </div>
    <div style="display:flex;align-items:center;margin-top:7px;background:var(--tint);padding:19px 17px;gap:20px">
      <svg width="39" height="34" viewBox="0 0 39 34" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M2 12H10L20 5V29L10 22H2ZM26 11L37 23M37 11L26 23"/></svg>
      <b style="font:600 29px var(--font-head)">Ton aus / an</b>
    </div>
    <div style="margin-top:20px;color:var(--sub);font:600 14px var(--font-head);letter-spacing:2px">DIREKT WÄHLEN</div>
    <div style="margin-top:9px;display:grid;grid-template-columns:100px 1fr;gap:7px;font:600 28px/88px var(--font-head);text-align:center">
      <div style="background:var(--card);border-bottom:var(--rule) solid var(--ac2)">ZDF</div>
      <div style="background:var(--card);border-bottom:var(--rule) solid var(--ac2)">Tagesschau</div>
    </div>
  </div>
  <div style="position:absolute;inset:auto 20px 108px">
    <div style="display:flex;align-items:center;gap:17px;padding:14px 17px;border:var(--hair) solid var(--ac);border-radius:var(--radius)">
      <svg width="28" height="34" viewBox="0 0 28 34" fill="none" stroke="var(--ac)" stroke-width="var(--rule)"><path d="M3 14H25V32H3ZM7 14V9A7 7 0 0 1 21 9V14M14 20V26"/></svg>
      <div><b style="font-size:19px;color:var(--ac)">Tafel sperren</b><div style="font-size:14px;color:var(--sub);margin-top:5px">Zum Verlassen lange drücken.</div></div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <span>Pult</span><b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Tafel</b><span>Apps</span><span>Geräte</span><span>Ich</span>
  </nav>
</div>
```

### 2-b Gastbetrieb: Eine gesperrte Vollflächen-Bedienung mit vier unterschiedlich hohen Querleisten, ausgeschriebenen Funktionen und separater Ausstiegszone ersetzt das gewöhnliche Fernbedienungslayout.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:56px 19px auto">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font:600 31px var(--font-head)">Wohnzimmer</div>
      <div style="display:flex;align-items:center;gap:9px;color:var(--ac);font-size:15px">
        <svg width="19" height="24" viewBox="0 0 19 24" fill="none" stroke="var(--ac)" stroke-width="var(--hair)"><path d="M2 10H17V22H2ZM5 10V6A5 5 0 0 1 15 6V10"/></svg>
        Gesperrt
      </div>
    </div>
    <div style="border-top:var(--hair) solid var(--line);margin-top:15px;padding-top:13px;color:var(--sub);font-size:16px">Großtasten · Fernseher verbunden</div>
    <div style="display:flex;align-items:center;margin-top:25px;height:128px;background:var(--ac);color:var(--onac)">
      <svg width="104" height="79" viewBox="0 0 104 79" stroke="var(--onac)" stroke-width="var(--rule)"><path d="M24 39H80M52 11V67"/></svg>
      <b style="font:600 41px var(--font-head)">Lauter</b>
    </div>
    <div style="display:flex;align-items:center;margin-top:7px;height:128px;background:var(--card);border-left:var(--rule) solid var(--sub)">
      <svg width="101" height="79" viewBox="0 0 101 79" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M21 39H77"/></svg>
      <b style="font:600 41px var(--font-head)">Leiser</b>
    </div>
    <div style="display:flex;align-items:center;margin-top:7px;height:108px;background:var(--tint)">
      <svg width="104" height="62" viewBox="0 0 104 62" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M25 23H36L52 12V50L36 39H25ZM61 21L81 41M81 21L61 41"/></svg>
      <b style="font:600 34px var(--font-head)">Ton aus / an</b>
    </div>
    <div style="display:flex;align-items:center;margin-top:20px;height:91px;border-block:var(--hair) solid var(--line);color:var(--ac2)">
      <svg width="104" height="65" viewBox="0 0 104 65" fill="none" stroke="var(--ac2)" stroke-width="var(--rule)"><path d="M52 6V30M39 14A21 21 0 1 0 65 14"/></svg>
      <b style="font:600 32px var(--font-head)">Ein / Aus</b>
    </div>
  </div>
  <div style="position:absolute;inset:auto 20px 48px;border-top:var(--rule) solid var(--line);padding-top:18px">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div>
        <b style="font-size:18px">Tafel verlassen</b>
        <div style="font-size:15px;color:var(--sub);margin-top:6px">Hier gedrückt halten.</div>
      </div>
      <div style="color:var(--ac);font:600 38px var(--font-num)">3 Sek.</div>
    </div>
  </div>
</div>
```

**[E]** In 2-b verschwindet die normale Menüleiste ausschließlich während der aktiven Sperre. Andernfalls wäre die Sperre inkonsequent. Nach langem Druck kehrt sie zurück. Die Sperre verhindert versehentliches Verlassen der Tafel, nicht das Verlassen der iPhone-App selbst.

### 3-a Anschlussliste: Eine unmittelbar bedienbare Empfangsliste mit Gerätepositionen, eigenständigem Fotozugang und manueller Anschlusszeile ersetzt einen dekorativen Suchbildschirm mit zentraler Haupttaste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:55px 20px auto">
    <div style="font:600 14px var(--font-head);letter-spacing:2px;color:var(--ac)">ANSCHLUSS</div>
    <div style="font:700 40px/44px var(--font-head);margin-top:8px">Fernseher wählen</div>
    <div style="font:400 16px/23px var(--font);color:var(--sub);margin-top:12px">Tippe auf deinen Fernseher. Bestätige die Verbindung dort, falls er danach fragt.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:28px;border-bottom:var(--rule) solid var(--line);padding-bottom:11px">
      <span style="font:600 17px var(--font-head);letter-spacing:1px">IM LOKALEN NETZ</span>
      <span style="color:var(--ac);font-size:15px">Neu suchen</span>
    </div>
    <div style="display:flex;align-items:center;gap:15px;padding:19px 0;border-bottom:var(--hair) solid var(--line)">
      <span style="font:600 36px var(--font-num);color:var(--ac)">01</span>
      <div style="flex:1">
        <b style="font:600 25px var(--font-head)">Wohnzimmer</b>
        <div style="color:var(--sub);font-size:15px;margin-top:3px">LG OLED65C3</div>
      </div>
      <svg width="40" height="24" viewBox="0 0 40 24" fill="none" stroke="var(--ac)" stroke-width="var(--rule)"><path d="M1 12H36M25 1L36 12L25 23"/></svg>
    </div>
    <div style="display:flex;align-items:center;gap:15px;padding:19px 0;border-bottom:var(--hair) solid var(--line)">
      <span style="font:600 36px var(--font-num);color:var(--sub)">02</span>
      <div style="flex:1">
        <b style="font:600 25px var(--font-head)">Küche</b>
        <div style="color:var(--sub);font-size:15px;margin-top:3px">Roku Express</div>
      </div>
      <svg width="40" height="24" viewBox="0 0 40 24" fill="none" stroke="var(--ink)" stroke-width="var(--rule)"><path d="M1 12H36M25 1L36 12L25 23"/></svg>
    </div>
    <div style="font:600 24px var(--font-head);margin-top:29px">Nicht dabei?</div>
    <div style="display:flex;align-items:center;gap:15px;margin-top:13px;padding:18px 13px;background:var(--card);border-left:var(--rule) solid var(--ac2)">
      <svg width="48" height="43" viewBox="0 0 48 43" fill="none" stroke="var(--ac2)" stroke-width="var(--hair)"><path d="M2 15V3H15M33 3H46V15M46 28V40H33M15 40H2V28M10 12H38V31H10ZM15 18H33M15 24H26"/></svg>
      <div style="flex:1">
        <b style="font-size:17px">Typenschild fotografieren</b>
        <div style="font-size:14px;color:var(--sub);line-height:20px;margin-top:5px">Oder die alte Fernbedienung. Auswertung auf dem iPhone.</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:20px 0;border-bottom:var(--hair) solid var(--line)">
      <b style="font-size:17px">IP-Adresse eingeben</b>
      <span style="font:600 21px var(--font-num);color:var(--sub)">192.168.…</span>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:16px;line-height:22px">Fernseher einschalten und mit dem Heimnetz verbinden.</div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <span>Pult</span><span>Tafel</span><span>Apps</span><b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Geräte</b><span>Ich</span>
  </nav>
</div>
```

### 3-b Sucherfenster: Ein typografischer Kamerasucher, eine nachgeordnete Fundliste und eine offen sichtbare IP-Eingabe machen die Einrichtung zur Diagnose statt zur klassischen Gerätekarten-Auswahl.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:55px 20px auto">
    <div style="font:700 36px var(--font-head)">Gerät einrichten</div>
    <div style="height:223px;background:var(--card);position:relative;margin-top:16px">
      <svg style="position:absolute;top:17px;left:17px" width="316" height="124" viewBox="0 0 316 124" fill="none">
        <path d="M1 33V1H34M282 1H315V33M315 91V123H282M34 123H1V91" stroke="var(--ac2)" stroke-width="var(--rule)"/>
        <path d="M42 24H274V100H42ZM57 38H118M57 54H175M57 69H151M57 84H108" stroke="var(--line)" stroke-width="var(--hair)"/>
        <path d="M194 38V84M201 38V84M211 38V84M217 38V84M227 38V84M241 38V84M248 38V84M259 38V84" stroke="var(--sub)" stroke-width="var(--rule)"/>
      </svg>
      <div style="position:absolute;bottom:0;left:0;right:0;background:var(--ac);color:var(--onac);padding:16px;font-size:18px;font-weight:700">Typenschild fotografieren</div>
    </div>
    <div style="font-size:15px;line-height:22px;color:var(--sub);margin-top:11px">Das Foto bleibt auf dem iPhone. Auch eine Fernbedienung kann Hinweise geben.</div>
    <div style="display:flex;justify-content:space-between;align-items:end;margin-top:23px;border-bottom:var(--hair) solid var(--line);padding-bottom:10px">
      <b style="font:600 23px var(--font-head)">Direkt verbinden</b>
      <span style="font-size:15px;color:var(--ac)">Neu suchen</span>
    </div>
    <div style="display:flex;align-items:center;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="flex:1"><b>Wohnzimmer</b><div style="font-size:14px;color:var(--sub);margin-top:4px">LG OLED65C3</div></div>
      <span style="color:var(--ac);font-size:16px">Verbinden</span>
    </div>
    <div style="display:flex;align-items:center;padding:14px 0;border-bottom:var(--hair) solid var(--line)">
      <div style="flex:1"><b>Küche</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Roku Express</div></div>
      <span style="color:var(--ac);font-size:16px">Verbinden</span>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:20px">IP-Adresse von Hand</div>
    <div style="display:flex;gap:7px;margin-top:8px">
      <div style="flex:1;background:var(--card);padding:11px 14px;font:600 25px var(--font-num);letter-spacing:1px">192.168.1.42</div>
      <div style="padding:15px 18px;border:var(--hair) solid var(--ac);color:var(--ac);font-weight:600">Prüfen</div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <span>Pult</span><span>Tafel</span><span>Apps</span><b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Geräte</b><span>Ich</span>
  </nav>
</div>
```

### 4-a Prüfblatt: Ein ablesbares Modellprotokoll mit feldweiser Sicherheit, einer einzelnen Kompatibilitätsaussage und nummerierter Anschlussanleitung ersetzt Karten, Erkennungsanimation und pauschalen Erfolgshinweis.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:53px 20px auto">
    <div style="display:flex;align-items:center;gap:12px;color:var(--sub);font-size:16px;min-height:40px">
      <svg width="27" height="20" viewBox="0 0 27 20" fill="none" stroke="var(--sub)" stroke-width="var(--rule)"><path d="M26 10H3M12 1L3 10L12 19"/></svg>Geräte
    </div>
    <div style="font:700 36px var(--font-head);margin-top:8px">Typenschild gelesen</div>
    <div style="font-size:15px;color:var(--sub);margin-top:7px">Bitte mit dem Aufdruck vergleichen.</div>
    <div style="margin-top:19px;border-top:var(--rule) solid var(--line)">
      <div style="display:grid;grid-template-columns:69px 1fr auto;align-items:center;min-height:53px;border-bottom:var(--hair) solid var(--line)">
        <span style="color:var(--sub);font-size:14px">Marke</span><b style="font-size:19px">LG</b><span style="color:var(--ok);font-size:14px">Sicher</span>
      </div>
      <div style="display:grid;grid-template-columns:69px 1fr auto;align-items:center;min-height:59px;border-bottom:var(--hair) solid var(--line)">
        <span style="color:var(--sub);font-size:14px">Modell</span><b style="font:600 24px var(--font-num)">OLED65C37LA</b><span style="color:var(--ok);font-size:14px">Sicher</span>
      </div>
      <div style="display:grid;grid-template-columns:69px 1fr auto;align-items:center;min-height:53px;border-bottom:var(--hair) solid var(--line)">
        <span style="color:var(--sub);font-size:14px">Baujahr</span><b style="font:600 25px var(--font-num)">2023</b><span style="color:var(--warn);font-size:14px">Vermutet</span>
      </div>
    </div>
    <div style="border-left:var(--rule) solid var(--ok);padding-left:13px;margin-top:22px">
      <b style="font:600 27px var(--font-head);color:var(--ok)">WLAN-Steuerung möglich</b>
      <div style="font-size:15px;color:var(--sub);line-height:21px;margin-top:5px">Das Modell wird unterstützt. Die Verbindung ist noch nicht geprüft.</div>
    </div>
    <div style="font:600 22px var(--font-head);margin-top:23px">Am Fernseher</div>
    <div style="display:flex;gap:16px;margin-top:12px">
      <b style="font:600 26px var(--font-num);color:var(--ac2)">1</b>
      <div style="font-size:16px;line-height:23px">Fernseher einschalten und mit deinem Heimnetz verbinden.</div>
    </div>
    <div style="display:flex;gap:16px;margin-top:13px">
      <b style="font:600 26px var(--font-num);color:var(--ac2)">2</b>
      <div style="font-size:16px;line-height:23px">Nach dem Verbinden die Zugriffsanfrage am Fernseher bestätigen.</div>
    </div>
  </div>
  <div style="position:absolute;inset:auto 20px 106px">
    <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:15px;padding:14px 0">
      <span>Modell ändern</span><span>Neues Foto</span>
    </div>
    <div style="background:var(--ac);color:var(--onac);text-align:center;font:700 18px/57px var(--font);border-radius:var(--radius)">Modell bestätigen</div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <span>Pult</span><span>Tafel</span><span>Apps</span><b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Geräte</b><span>Ich</span>
  </nav>
</div>
```

### 4-b Ausschlussbescheid: Eine vorangestellte negative Entscheidung, ein nachgeordnetes Identifikationsband und konkrete Alternativen ersetzen die übliche positive Ergebnisfläche und eine verkaufsorientierte Weiterleitung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:55px 20px auto">
    <div style="display:flex;align-items:center;gap:12px;color:var(--sub);font-size:16px;min-height:38px">
      <svg width="27" height="20" viewBox="0 0 27 20" fill="none" stroke="var(--sub)" stroke-width="var(--rule)"><path d="M26 10H3M12 1L3 10L12 19"/></svg>Zurück zum Foto
    </div>
    <div style="margin-top:18px;border-top:var(--rule) solid var(--warn);padding-top:16px">
      <div style="color:var(--warn);font:600 15px var(--font-head);letter-spacing:2px">NICHT UNTERSTÜTZT</div>
      <div style="font:700 43px/45px var(--font-head);margin-top:9px">Dieses Gerät geht<br>hier nicht.</div>
      <div style="font-size:17px;line-height:25px;margin-top:15px">Schaltpult steuert keine Apple-TV-Boxen. Auch ein Kauf würde daran nichts ändern.</div>
    </div>
    <div style="display:flex;align-items:center;margin-top:23px;background:var(--card);padding:16px 14px">
      <div style="flex:1">
        <div style="font-size:14px;color:var(--sub)">Marke · Geräteart</div>
        <div style="font:600 25px var(--font-head);margin-top:5px">Apple · Apple TV</div>
        <div style="font-size:14px;color:var(--ok);margin-top:5px">Sicher erkannt</div>
      </div>
      <div style="border-left:var(--hair) solid var(--line);padding-left:15px">
        <div style="font-size:14px;color:var(--sub)">Modell</div>
        <div style="font:600 25px var(--font-num);margin-top:5px">A1842</div>
        <div style="font-size:14px;color:var(--ok);margin-top:5px">Sicher</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;padding:14px 0;border-bottom:var(--hair) solid var(--line);font-size:15px">
      <span>Baujahr</span><span style="color:var(--warn)">Nicht lesbar</span>
    </div>
    <div style="margin-top:21px;font:600 24px var(--font-head)">Was stattdessen geht</div>
    <div style="display:flex;gap:16px;margin-top:14px">
      <b style="font:600 24px var(--font-num);color:var(--ac2)">01</b>
      <span style="font-size:16px;line-height:23px">Öffne die Apple-TV-Fernbedienung im Kontrollzentrum des iPhone.</span>
    </div>
    <div style="display:flex;gap:16px;margin-top:13px">
      <b style="font:600 24px var(--font-num);color:var(--ac2)">02</b>
      <span style="font-size:16px;line-height:23px">Oder fotografiere das Typenschild des Fernsehers statt der Box.</span>
    </div>
  </div>
  <div style="position:absolute;inset:auto 20px 105px">
    <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:15px;padding:15px 0">
      <span>Modell bestätigen</span><span>Von Hand wählen</span>
    </div>
    <div style="border:var(--hair) solid var(--ac);color:var(--ac);text-align:center;font:600 18px/55px var(--font)">Anderes Gerät fotografieren</div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <span>Pult</span><span>Tafel</span><span>Apps</span><b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Geräte</b><span>Ich</span>
  </nav>
</div>
```

**[G]** A1842 ist meines Wissens eine Apple-TV-Modellnummer. **[E]** Das Negativbeispiel ist absichtlich gewählt: Ein Fotoergebnis, das nur den erfolgreichen Verkaufspfad gestaltet, verfehlt das zentrale Produktversprechen.

**[S]** Für die unterstützten Modelle sind keine verifizierten Einstellungswege mitgeliefert. Deshalb erfinde ich in 4-a keinen LG-Menüpfad. Die im Soll geforderte genaue Modelleinstellung bleibt bis zur Erstellung eines geprüften Modellkatalogs eine offene Produktanforderung und keine durch Gestaltung gelöste Aufgabe.

### 5-a Messprotokoll: Vier durchgehend lesbare Prüfzeilen, eine markierte Fehlerstelle und eine einzige handlungsorientierte Reparaturzone ersetzen Verbindungsampel, kreisförmige Diagnose und allgemeine Fehlermeldung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:54px 20px auto">
    <div style="display:flex;align-items:center;gap:12px;color:var(--sub);min-height:40px">
      <svg width="27" height="20" viewBox="0 0 27 20" fill="none" stroke="var(--sub)" stroke-width="var(--rule)"><path d="M26 10H3M12 1L3 10L12 19"/></svg>Wohnzimmer
    </div>
    <div style="font:700 37px var(--font-head);margin-top:10px">Verbindung prüfen</div>
    <div style="color:var(--sub);font-size:15px;margin-top:6px">LG OLED65C3 · 192.168.1.42</div>
    <div style="margin-top:25px;border-top:var(--rule) solid var(--line)">
      <div style="display:grid;grid-template-columns:32px 1fr auto;align-items:center;min-height:68px;border-bottom:var(--hair) solid var(--line)">
        <span style="font:600 20px var(--font-num);color:var(--sub)">01</span>
        <b style="font-size:16px">Gleiches WLAN?</b>
        <span style="color:var(--sub);font-size:14px">Nicht prüfbar</span>
      </div>
      <div style="display:grid;grid-template-columns:32px 1fr auto;align-items:center;min-height:68px;border-bottom:var(--hair) solid var(--line)">
        <span style="font:600 20px var(--font-num);color:var(--sub)">02</span>
        <b style="font-size:16px">TV erreichbar?</b>
        <span style="color:var(--ok);font-weight:600">Ja</span>
      </div>
      <div style="display:grid;grid-template-columns:32px 1fr auto;align-items:center;min-height:70px;background:var(--tint);border-left:var(--rule) solid var(--warn);padding:0 9px">
        <span style="font:600 20px var(--font-num);color:var(--warn)">03</span>
        <b style="font-size:16px">Zugriff erlaubt?</b>
        <span style="color:var(--warn);font-weight:600">Nein</span>
      </div>
      <div style="display:grid;grid-template-columns:32px 1fr auto;align-items:center;min-height:68px;border-bottom:var(--hair) solid var(--line)">
        <span style="font:600 20px var(--font-num);color:var(--sub)">04</span>
        <b style="font-size:16px">Antwortzeit</b>
        <span style="color:var(--sub);font-size:14px">Nicht gemessen</span>
      </div>
    </div>
    <div style="font:600 15px var(--font-head);letter-spacing:2px;color:var(--warn);margin-top:27px">NÄCHSTER SCHRITT</div>
    <div style="font:600 27px/31px var(--font-head);margin-top:9px">Zugriff am TV erlauben</div>
    <div style="font-size:16px;line-height:23px;margin-top:10px;color:var(--sub)">Sende die Anfrage erneut. Bestätige sie auf dem Fernseher, sobald sie erscheint.</div>
  </div>
  <div style="position:absolute;inset:auto 20px 103px">
    <div style="background:var(--ac);color:var(--onac);text-align:center;font:700 18px/57px var(--font);border-radius:var(--radius)">Neue Anfrage senden</div>
    <div style="text-align:center;color:var(--sub);font:500 15px/45px var(--font)">Keine Anfrage am Fernseher?</div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <span>Pult</span><span>Tafel</span><span>Apps</span><b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Geräte</b><span>Ich</span>
  </nav>
</div>
```

### 5-b Signalweg: Ein vertikaler Messpfad mit vier Stationen, erklärenden Statusaussagen und einer typografischen Antwortzeit ersetzt Fortschrittsring, schwebende Statuskarten und Verbindungsdialog.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:56px 20px auto">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div style="font:600 16px var(--font-head);letter-spacing:2px;color:var(--ac2)">SIGNALWEG</div>
      <span style="font-size:15px;color:var(--sub)">Erneut prüfen</span>
    </div>
    <div style="font:700 40px/43px var(--font-head);margin-top:15px">Der Fernseher<br>antwortet.</div>
    <div style="color:var(--sub);font-size:16px;margin-top:13px">Küche · Roku Express</div>
    <div style="position:relative;margin-top:26px">
      <svg width="31" height="350" style="position:absolute;top:0;left:0" viewBox="0 0 31 350" fill="none">
        <path d="M8 8V302" stroke="var(--line)" stroke-width="var(--hair)"/>
        <path d="M0 9H24M0 99H24M0 189H24M0 279H24" stroke="var(--ok)" stroke-width="var(--rule)"/>
      </svg>
      <div style="margin-left:38px;height:90px">
        <div style="font:600 23px var(--font-head)">Gleiches WLAN?</div>
        <div style="font-size:15px;color:var(--sub);margin-top:6px">Von dir bestätigt.</div>
      </div>
      <div style="margin-left:38px;height:90px">
        <div style="font:600 23px var(--font-head)">Fernseher erreichbar</div>
        <div style="font-size:15px;color:var(--ok);margin-top:6px">Gerät im Heimnetz gefunden.</div>
      </div>
      <div style="margin-left:38px;height:90px">
        <div style="font:600 23px var(--font-head)">Zugriff erlaubt</div>
        <div style="font-size:15px;color:var(--ok);margin-top:6px">Steuerbefehl angenommen.</div>
      </div>
      <div style="margin-left:38px">
        <div style="font:600 22px var(--font-head)">Antwortzeit</div>
        <div style="display:flex;align-items:baseline;gap:9px;margin-top:2px">
          <b style="font:600 62px/68px var(--font-num);color:var(--ac)">84</b>
          <span style="font:600 24px var(--font-head)">ms</span>
          <span style="font-size:14px;color:var(--sub)">beim letzten Test</span>
        </div>
      </div>
    </div>
    <div style="border-top:var(--hair) solid var(--line);padding-top:16px;margin-top:20px;font-size:16px;line-height:23px">Du kannst den Fernseher jetzt bedienen.</div>
  </div>
  <div style="position:absolute;inset:auto 20px 107px;background:var(--ac);color:var(--onac);padding:0 18px;display:flex;align-items:center;justify-content:space-between;font:700 18px/58px var(--font)">
    Zum Pult
    <svg width="40" height="24" viewBox="0 0 40 24" fill="none" stroke="var(--onac)" stroke-width="var(--rule)"><path d="M1 12H36M25 1L36 12L25 23"/></svg>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <span>Pult</span><span>Tafel</span><span>Apps</span><b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Geräte</b><span>Ich</span>
  </nav>
</div>
```

### 6-a Schneidetisch: Eine großformatige, mit Koordinatenmarken versehene Wischfläche, eine separate Textschiene und eine mechanische Klickleiste ersetzen das runde Navigationszentrum und einen eigenen Touchpad-Menüpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:54px 20px auto">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="display:flex;align-items:center;gap:10px;color:var(--sub)">
        <svg width="25" height="20" viewBox="0 0 25 20" fill="none" stroke="var(--sub)" stroke-width="var(--rule)"><path d="M24 10H3M12 1L3 10L12 19"/></svg>Pult
      </div>
      <span style="font-size:15px;color:var(--ok)">Wohnzimmer</span>
    </div>
    <div style="font:700 35px var(--font-head);margin-top:19px">Text &amp; Touchpad</div>
    <div style="display:flex;gap:7px;margin-top:17px">
      <div style="background:var(--card);border-bottom:var(--rule) solid var(--ac2);flex:1;padding:15px;font-size:20px">Tatort</div>
      <div style="background:var(--ac);color:var(--onac);padding:17px;font-size:17px;font-weight:700">Senden</div>
    </div>
    <div style="font-size:14px;line-height:21px;color:var(--sub);margin-top:10px">Zuerst ein Textfeld am TV öffnen.</div>
    <div style="position:relative;height:336px;background:var(--card);margin-top:21px;border:var(--hair) solid var(--line)">
      <svg style="position:absolute;inset:0" width="348" height="336" viewBox="0 0 348 336" fill="none">
        <path d="M22 50V22H50M298 22H326V50M22 286V314H50M298 314H326V286" stroke="var(--ac2)" stroke-width="var(--rule)"/>
        <path d="M174 42V115M174 221V294M42 168H121M227 168H306" stroke="var(--line)" stroke-width="var(--hair)"/>
        <path d="M165 55L174 45L183 55M165 281L174 291L183 281M55 159L45 168L55 177M293 159L303 168L293 177" stroke="var(--sub)" stroke-width="var(--rule)"/>
        <path d="M156 168H192M174 150V186" stroke="var(--ac)" stroke-width="var(--rule)"/>
      </svg>
      <div style="position:absolute;left:19px;top:73px;color:var(--sub);font:600 14px var(--font-head);letter-spacing:2px">WISCHEN</div>
      <div style="position:absolute;bottom:43px;right:19px;font-size:15px;color:var(--sub)">Tippen = OK</div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1.3fr 1fr;gap:5px;margin-top:7px;text-align:center;font:600 17px/62px var(--font)">
      <div style="background:var(--tint)">Zurück</div>
      <div style="background:var(--ac);color:var(--onac)">OK</div>
      <div style="background:var(--tint)">Home</div>
    </div>
    <div style="font-size:14px;color:var(--sub);line-height:20px;margin-top:13px">Ein Wisch bewegt die Auswahl am Fernseher.</div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Pult</b><span>Tafel</span><span>Apps</span><span>Geräte</span><span>Ich</span>
  </nav>
</div>
```

### 6-b Schriftsetzer: Ein dominantes Texteingabefeld, explizite Übertragungsbefehle und ein nachgeordnetes horizontales Wischpult ersetzen die übliche primäre Touchpad-Fläche und modale Tastaturumschaltung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:54px 20px auto">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="display:flex;align-items:center;gap:10px;color:var(--sub)">
        <svg width="25" height="20" viewBox="0 0 25 20" fill="none" stroke="var(--sub)" stroke-width="var(--rule)"><path d="M24 10H3M12 1L3 10L12 19"/></svg>Pult
      </span>
      <span style="font-size:15px;color:var(--sub)">Küche · Roku Express</span>
    </div>
    <div style="font:700 36px var(--font-head);margin-top:20px">Am TV schreiben</div>
    <div style="font-size:16px;line-height:23px;color:var(--sub);margin-top:10px">Öffne am Fernseher die Suche. Tippe dann hier deinen Text ein.</div>
    <div style="position:relative;margin-top:23px;height:135px;background:var(--card);border-bottom:var(--rule) solid var(--ac2)">
      <div style="padding:14px 15px;color:var(--sub);font-size:14px">Noch nicht gesendet</div>
      <div style="padding:4px 15px;font:600 29px/36px var(--font-head)">Der Tatortreiniger</div>
      <div style="position:absolute;bottom:12px;left:15px;color:var(--ac);font-size:15px">Zum Bearbeiten tippen</div>
    </div>
    <div style="display:flex;gap:7px;margin-top:8px;text-align:center;font:600 17px/56px var(--font)">
      <div style="width:101px;border:var(--hair) solid var(--line)">Leeren</div>
      <div style="flex:1;background:var(--ac);color:var(--onac)">An den TV senden</div>
    </div>
    <div style="display:flex;align-items:end;justify-content:space-between;margin-top:27px">
      <b style="font:600 24px var(--font-head)">Wischfläche</b>
      <span style="color:var(--sub);font-size:14px">Tippen = OK</span>
    </div>
    <div style="position:relative;background:var(--tint);height:173px;margin-top:11px">
      <svg width="350" height="173" viewBox="0 0 350 173" fill="none">
        <path d="M20 18V155M330 18V155M39 86H311M175 18V155" stroke="var(--line)" stroke-width="var(--hair)"/>
        <path d="M67 73L54 86L67 99M283 73L296 86L283 99M162 43L175 30L188 43M162 129L175 142L188 129" stroke="var(--ink)" stroke-width="var(--rule)"/>
        <path d="M164 80H186V92H164Z" fill="var(--ac2)"/>
      </svg>
    </div>
    <div style="display:flex;justify-content:space-between;padding:0 17px;border-bottom:var(--hair) solid var(--line);font:600 17px/55px var(--font)">
      <span>Zurück</span><span>OK</span><span>Home</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Pult</b><span>Tafel</span><span>Apps</span><span>Geräte</span><span>Ich</span>
  </nav>
</div>
```

**[E]** Beide Varianten zeigen den Zustand vor Öffnen der iOS-Systemtastatur. Beim Bearbeiten muss die Sendefunktion über der Tastatur sichtbar bleiben. **[G]** Wischgesten und Texteingabe sind nicht über alle Herstellerprotokolle gleich verfügbar. Deshalb keine grafische Mauszeiger-Simulation und kein pauschales Versprechen einer funktionierenden Texteingabe.

### 7-a Preisschild: Eine kontextuelle Freischaltung mit ausdrücklich ausgewiesenem Gratisumfang, festem Einmalkauf und eigenständigem Jahresangebot ersetzt die vorausgewählte Wochenabo-Vollbildseite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:53px 20px auto">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:40px">
      <span style="font:600 15px var(--font-head);color:var(--ac2);letter-spacing:2px">SCHALTPULT VOLL</span>
      <span style="font-size:16px;color:var(--sub)">Nicht jetzt</span>
    </div>
    <div style="font:700 38px/41px var(--font-head);margin-top:11px">Die Großtasten-Tafel<br>freischalten</div>
    <div style="border-left:var(--rule) solid var(--ok);padding-left:13px;margin-top:19px">
      <b style="font-size:17px;color:var(--ok)">Bleibt kostenlos</b>
      <div style="font-size:15px;line-height:21px;margin-top:6px">Ein Fernseher, alle Grundtasten, Ziffern und Quelle. Ohne Werbung.</div>
    </div>
    <div style="margin-top:20px;border-top:var(--hair) solid var(--line);padding-top:13px">
      <b style="font:600 22px var(--font-head)">Mit Voll zusätzlich</b>
      <div style="font-size:15px;line-height:23px;margin-top:8px">
        Großtasten-Tafel mit Sperre<br>
        Mehrere Fernseher und App-Starter<br>
        Tastatur und Touchpad<br>
        Unbegrenzte Foto-Einrichtung
      </div>
    </div>
    <div style="margin-top:18px;background:var(--card);border-top:var(--rule) solid var(--ac);padding:12px 14px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <div><b style="font-size:18px">Einmalkauf</b><div style="font-size:14px;color:var(--sub);margin-top:4px">Kein Abo</div></div>
        <div style="font:600 40px var(--font-num);color:var(--ac)">9,99 €</div>
      </div>
      <div style="margin-top:11px;background:var(--ac);color:var(--onac);text-align:center;font:700 17px/49px var(--font);border-radius:var(--radius)">Für 9,99 € kaufen</div>
    </div>
    <div style="margin-top:10px;display:flex;justify-content:space-between;align-items:center;border-bottom:var(--hair) solid var(--line);padding:10px 0 13px">
      <div><b style="font-size:17px">Jahresabo</b><div style="font-size:14px;color:var(--sub);margin-top:4px">4,99 € pro Jahr</div></div>
      <span style="color:var(--ac);font-size:16px;font-weight:600">Abonnieren</span>
    </div>
    <div style="font-size:13px;line-height:18px;color:var(--sub);margin-top:10px">Das Jahresabo verlängert sich automatisch, bis du es kündigst. Kein Wochenabo.</div>
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:13px;color:var(--sub);min-height:43px">
      <span>Käufe wiederherstellen</span><span>AGB</span><span>Datenschutz</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <span>Pult</span><b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Tafel</b><span>Apps</span><span>Geräte</span><span>Ich</span>
  </nav>
</div>
```

### 7-b Leistungsverzeichnis: Eine nüchterne Gegenüberstellung von Gratis und Voll, zwei unselektierte Vertragszeilen und ein dauerhaft sichtbarer Rückweg ersetzen den isolierten Verkaufsbildschirm mit dominierendem Abo-CTA.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:53px 20px auto">
    <div style="display:flex;align-items:center;gap:12px;color:var(--sub);font-size:16px;min-height:40px">
      <svg width="27" height="20" viewBox="0 0 27 20" fill="none" stroke="var(--sub)" stroke-width="var(--rule)"><path d="M26 10H3M12 1L3 10L12 19"/></svg>Gratis weiterbenutzen
    </div>
    <div style="font:700 36px/40px var(--font-head);margin-top:10px">Was kostet was?</div>
    <div style="font-size:15px;line-height:22px;color:var(--sub);margin-top:8px">Du möchtest die Tastatur verwenden. Dafür brauchst du Schaltpult Voll.</div>
    <div style="margin-top:19px">
      <div style="display:grid;grid-template-columns:1fr 64px 55px;padding-bottom:9px;border-bottom:var(--rule) solid var(--line);font-size:15px">
        <span style="color:var(--sub)">Leistung</span><b>Gratis</b><b style="color:var(--ac)">Voll</b>
      </div>
      <div style="display:grid;grid-template-columns:1fr 64px 55px;align-items:center;min-height:42px;border-bottom:var(--hair) solid var(--line);font-size:15px">
        <span>Fernseher</span><span>1</span><span style="color:var(--ac)">Alle</span>
      </div>
      <div style="display:grid;grid-template-columns:1fr 64px 55px;align-items:center;min-height:42px;border-bottom:var(--hair) solid var(--line);font-size:15px">
        <span>Grundtasten</span><span>Ja</span><span style="color:var(--ac)">Ja</span>
      </div>
      <div style="display:grid;grid-template-columns:1fr 64px 55px;align-items:center;min-height:42px;border-bottom:var(--hair) solid var(--line);font-size:15px">
        <span>Werbung</span><span>Nein</span><span style="color:var(--ac)">Nein</span>
      </div>
      <div style="display:grid;grid-template-columns:1fr 64px 55px;align-items:center;min-height:42px;border-bottom:var(--hair) solid var(--line);font-size:15px">
        <span>Tafel &amp; App-Starter</span><span>Nein</span><span style="color:var(--ac)">Ja</span>
      </div>
      <div style="display:grid;grid-template-columns:1fr 64px 55px;align-items:center;min-height:42px;border-bottom:var(--hair) solid var(--line);font-size:15px">
        <span>Tastatur &amp; Touchpad</span><span>Nein</span><span style="color:var(--ac)">Ja</span>
      </div>
      <div style="display:grid;grid-template-columns:1fr 64px 55px;align-items:center;min-height:46px;border-bottom:var(--hair) solid var(--line);font-size:15px">
        <span>Fotos unbegrenzt</span><span>Nein</span><span style="color:var(--ac)">Ja</span>
      </div>
    </div>
    <div style="margin-top:15px;color:var(--sub);font-size:14px">Voll kaufen oder abonnieren</div>
    <div style="display:flex;align-items:center;justify-content:space-between;background:var(--ac);color:var(--onac);margin-top:9px;padding:11px 14px">
      <b style="font-size:17px">Einmalig kaufen</b>
      <b style="font:600 30px var(--font-num)">9,99 €</b>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:6px;padding:10px 14px;border:var(--hair) solid var(--line)">
      <b style="font-size:16px">Jahr abonnieren</b>
      <b style="font:600 24px var(--font-num)">4,99 €/Jahr</b>
    </div>
    <div style="font-size:13px;color:var(--sub);line-height:18px;margin-top:9px">Nur das Jahresabo verlängert sich automatisch bis zur Kündigung. Kein Wochenabo.</div>
    <div style="display:flex;justify-content:space-between;font-size:13px;color:var(--sub);padding:14px 0">
      <span>Käufe wiederherstellen</span><span>AGB</span><span>Datenschutz</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 12px 32px;display:grid;grid-template-columns:repeat(5,1fr);text-align:center;border-top:var(--hair) solid var(--line);font:600 16px/52px var(--font)">
    <b style="color:var(--ac);border-top:var(--rule) solid var(--ac)">Pult</b><span>Tafel</span><span>Apps</span><span>Geräte</span><span>Ich</span>
  </nav>
</div>
```

**[S]** Eine konkrete kostenlose Fotoanzahl ist im Auftrag nicht definiert. Deshalb nennt keine Variante ein erfundenes Kontingent. Vor Umsetzung muss es festgelegt und vor Verbrauch transparent angezeigt werden.

**[G]** Die Preise müssen in der echten App aus den lokalisierten StoreKit-Produktinformationen stammen. Die hier enthaltenen Europreise sind die verlangten Entwurfswerte, keine fest einzuprogrammierenden Preistexte.

## 3. Empfehlung je Bildschirm nach A–F

### Bewertungsmaßstab

**[S]** Die Gewichtungen A–F sind angegeben, ihre inhaltlichen Definitionen fehlen in beiden gelieferten Dateien. Ich werde keine angeblich vorgegebene Bewertungsmatrix erfinden. Für die nachfolgende Empfehlung verwende ich diese ausdrücklich als **[E] eigene Arbeitsdefinition** gekennzeichnete Matrix.

| Kriterium | Gewicht | Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Aufgabenerfüllung: Gelangt der Nutzer schnell zum gewünschten Ergebnis? |
| B | 20 % | Ergonomie: Daumenreichweite, Treffflächen, Fehlervermeidung, Gastbedienung |
| C | 15 % | Eigenständigkeit: erkennbare Abweichung, Markenbildung, kein KI-Einheitslook |
| D | 10 % | Lesbarkeit: dunkler Raum, Schriftstufen, lange Übersetzungen |
| E | 20 % | Ehrlichkeit und Vertrauen: verständliche Zustände, Grenzen, Bezahltransparenz |
| F | 10 % | Umsetzbarkeit: technische Risiken, Zustandszahl, Wartungsaufwand |

Bewertung **1–5**, fünf ist die beste Ausprägung. Gesamtwert = gewichtete Summe geteilt durch fünf. Sämtliche Bewertungen sind **[E] Experteneinschätzungen**, keine Nutzertestergebnisse oder gemessenen Conversion-Werte.

### 3.1 Bewertung aller Varianten

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt / 100 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Pult | **a · Bandkreuz** | 5 | 5 | 5 | 4 | 4 | 3 | **90** |
| | b · Schnittspur | 4 | 4 | 5 | 4 | 4 | 3 | 81 |
| 2 Tafel | a · Sendertisch | 5 | 4 | 4 | 5 | 5 | 5 | 93 |
| | **b · Gastbetrieb** | 5 | 5 | 5 | 4 | 5 | 4 | **96** |
| 3 Geräte | **a · Anschlussliste** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | b · Sucherfenster | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 4 Ergebnis | **a · Prüfblatt** | 5 | 5 | 4 | 4 | 5 | 4 | **93** |
| | b · Ausschlussbescheid | 4 | 4 | 5 | 5 | 5 | 5 | 91 |
| 5 Prüfung | **a · Messprotokoll** | 5 | 5 | 4 | 5 | 5 | 5 | **97** |
| | b · Signalweg | 4 | 4 | 5 | 4 | 5 | 4 | 87 |
| 6 Tastatur | a · Schneidetisch | 4 | 5 | 5 | 4 | 4 | 4 | 87 |
| | **b · Schriftsetzer** | 5 | 4 | 4 | 5 | 5 | 4 | **91** |
| 7 Bezahlung | **a · Preisschild** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | b · Leistungsverzeichnis | 4 | 4 | 5 | 5 | 5 | 5 | 91 |

### 3.2 Entscheidungen und Begründung nach A–F

#### 1. Pult – **1-a Bandkreuz**

| Kriterium | Begründung |
|---|---|
| A | Die Richtungstasten sind als räumlich zusammengehörendes Steuerkreuz unmittelbar erkennbar. Keine neue Gestensprache muss erlernt werden. |
| B | Das große OK liegt in einer günstigen Position. Zurück, Home, Stumm und Programm liegen darunter. Die rechte Walze ist für Rechtshänder plausibel erreichbar. |
| C | Stärkste Markenbildung aller Startvarianten. Bandkreuz, Randwalze und Gerätespur sind drei eigenständige Merkmale, nicht bloß eine neue Farbpalette. |
| D | Kurze Beschriftungen und eigene Richtungssymbole reduzieren Übersetzungsaufwand. Die Gerätespur braucht eine definierte Kürzungsregel für lange Namen. |
| E | „Verbunden“ ist lesbarer als ein grüner Punkt. Die Walze zeigt keinen vermeintlich bekannten absoluten Lautstärkepegel. |
| F | Das Rad ist die teuerste Interaktion des Entwurfs. Wiederholungsbefehle, Gestenerkennung, Abbruch und gerätespezifische Rückmeldungen erfordern echte Tests. |

**Strenge Auflage:** Rad spiegelbar machen. Keine unbegrenzte automatische Beschleunigung. Bei verlorener Verbindung darf kein Vorrat aufgestauter Lautstärkebefehle nachträglich abgearbeitet werden.

**[E]** Das Bandkreuz ist die Marke. Das Rad ist ein nützlicher Zusatz. Sollte das Rad im Test schlechter funktionieren als eine gewöhnliche Wippe, wird das Rad geändert und nicht der Nutzertest wegdiskutiert.

#### 2. Tafel – **2-b Gastbetrieb**

| Kriterium | Begründung |
|---|---|
| A | Im gesperrten Zustand sind ausschließlich die tatsächlich benötigten Funktionen sichtbar. |
| B | Die breiten Querflächen sind für ältere Personen und weniger präzise Daumenbewegungen attraktiver als eine kleine nachgebaute Fernbedienung. |
| C | Die Tafel wirkt wie eine eigene Betriebsart und nicht wie eine zweite Seite der normalen Fernbedienung. |
| D | Ausgeschriebene Funktionen sind besser als unbeschriftete Symbole. Bei langen Übersetzungen müssen Zweizeiler zugelassen werden. |
| E | Die Sperre ist sichtbar und der Ausstieg erklärt. Keine versteckte Geste, kein unnötiger PIN-Zwang. |
| F | Die Sperre muss Navigationsgesten innerhalb der App, Zustandswiederherstellung und versehentliche Ausstiege berücksichtigen. |

**Wichtige Differenzierung:** 2-a und 2-b sind nicht in allen Punkten austauschbar. Ich würde **2-a als Verwaltungs- und Belegungsansicht, 2-b als eigentlichen Gastbetrieb** verwenden. Für die Produktkommunikation ist 2-b die bessere Hauptansicht.

**[E]** Drei Sekunden Halten sind eine Entwurfsannahme, keine nachgewiesen ideale Dauer.

#### 3. Geräte – **3-a Anschlussliste**

| Kriterium | Begründung |
|---|---|
| A | Im Idealfall genügt ein Tipp auf den gefundenen Fernseher, gefolgt von der gegebenenfalls nötigen Bestätigung am TV. |
| B | Ganze Gerätezeilen statt kleiner Verbinden-Schaltflächen. Die zwei Ausweichwege sind unmittelbar sichtbar. |
| C | Nummerierte Anschlussliste und beschrifteter Fotozugang passen zur Regietechnik, ohne die Aufgabe zu überinszenieren. |
| D | Gerätebezeichnungen dürfen zwei Zeilen beanspruchen. Es gibt keinen konkurrierenden großen Aufnahmebereich. |
| E | Die Fotoauswertung wird angeboten, aber nicht als notwendige Voraussetzung verkauft. |
| F | Gerätefund, erneute Suche, manuelle IP und Kamera können als voneinander unabhängige Zustände implementiert werden. |

**Hier widerspreche ich dem Soll-Konzept am stärksten:** Die Fotoerkennung ist ein guter Differenzierungsfaktor, aber kein guter obligatorischer Einrichtungsschritt.

Fernseher hängen an Wänden. Typenschilder befinden sich auf Rückseiten. Die verlorene Originalfernbedienung kann man nicht fotografieren. Wer in dieser Situation zuerst die Kamera präsentiert, optimiert auf die Produktpräsentation statt auf den Nutzer.

**[E]** Die Fotoeinrichtung gehört prominent in den Fehler- und Nichtgefunden-Pfad. Im App Store kann sie trotzdem eine tragende Werbeaussage sein, sofern sie nachweislich funktioniert.

#### 4. Typenschild-Ergebnis – **4-a Prüfblatt**

| Kriterium | Begründung |
|---|---|
| A | Erkennen, vergleichen, bestätigen und verbinden ergeben eine nachvollziehbare Reihenfolge. |
| B | Die Bestätigung sitzt unten. Korrektur und neues Foto sind erreichbar, ohne weitere Menüs zu öffnen. |
| C | Das Prüfblatt mit feldweiser Sicherheit ist wesentlich eigenständiger als eine typische KI-Erfolgskarte. |
| D | Tabellarische Modellangaben lassen sich schnell vergleichen. Sehr lange Modellnummern brauchen eine umbrechbare oder separat vergrößerbare Darstellung. |
| E | Vertrauensstufen pro Feld sind ehrlicher als ein Gesamtwert. Kompatibilität und erfolgreiche Verbindung sind explizit getrennt. |
| F | Erfordert eine belastbare Gerätezuordnung, einen gepflegten Modellkatalog und eine funktionierende manuelle Korrektur. |

**4-b ist trotzdem Pflicht als Negativzustand.** Wer nur den positiven Modellpfad baut, hat gerade das eigentlich differenzierende Versprechen nicht umgesetzt.

Für die Erkennung empfehle ich folgende verbindliche Logik:

| Feststellung | Zulässige Aussage |
|---|---|
| Modellnummer eindeutig gelesen und im geprüften Katalog | „Modell erkannt“ |
| Marke erkannt, Modell mehrdeutig | „Marke erkannt – Modell auswählen“ |
| Modelljahr bekannt, Herstellung unbekannt | „Modelljahr 2023“, nicht „Baujahr 2023“ |
| Nur Fernbedienung erkannt | „Passt möglicherweise zu diesen Geräten“ |
| Steuerprotokoll grundsätzlich unterstützt | „WLAN-Steuerung möglich“ |
| Zugriff tatsächlich getestet | „Verbindung funktioniert“ |
| Nicht unterstütztes Gerät | „Mit Schaltpult nicht steuerbar“ |
| Fehlender Katalogeintrag | „Noch nicht geprüft“, nicht automatisch „Geht nicht“ |

**[E]** Keine Prozentzahlen für Erkennungssicherheit anzeigen, solange deren Kalibrierung nicht belegt ist. „97 % sicher“ sieht technisch aus, kann aber weniger ehrlich sein als „Modellnummer nicht vollständig lesbar“.

#### 5. Verbindungsprüfung – **5-a Messprotokoll**

| Kriterium | Begründung |
|---|---|
| A | Der Nutzer erkennt die Fehlerstelle und die nächste ausführbare Aktion auf demselben Bildschirm. |
| B | Vier gleich organisierte Zeilen lassen sich schnell überfliegen. Die Reparaturaktion liegt unten. |
| C | Ein echtes Prüfprotokoll statt eines Fortschrittsrings oder einer animierten Funkgrafik. |
| D | Die Statuswörter bleiben auch ohne Farberkennung verständlich. |
| E | „Nicht prüfbar“ und „Nicht gemessen“ verhindern erfundene Diagnoseergebnisse. |
| F | Ein deterministisches Statusmodell ist wartbarer als eine für alle Hersteller vorgetäuschte einheitliche Messkette. |

**Das ist für mich der stärkste Bildschirm des gesamten Produkts.** Nicht wegen seiner grafischen Besonderheit, sondern weil er die häufigste frustrierende Situation einer Universalfernbedienung unmittelbar behandelt.

Allerdings ist die Soll-Formulierung technisch zu bequem.

| Beobachtung | Nicht automatisch ableitbar |
|---|---|
| Fernseher nicht gefunden | Fernseher ausgeschaltet |
| Keine Antwort auf Anfrage | Falsches WLAN |
| Fernseher erreichbar | Steuerzugriff erlaubt |
| Steueranfrage läuft in Timeout | Zugriff ausdrücklich abgelehnt |
| Befehl versendet | Fernseher hat den Befehl ausgeführt |
| Kurze Netzwerkantwortzeit | Alle zukünftigen Befehle reagieren schnell |

**[G]** Solche Unterscheidungen hängen von der jeweiligen Schnittstelle und der tatsächlich verfügbaren Rückmeldung ab. Eine einzelne universelle Diagnosefunktion darf diese Unterschiede nicht verdecken.

#### 6. Tastatur/Touchpad – **6-b Schriftsetzer**

| Kriterium | Begründung |
|---|---|
| A | Das Pult besitzt bereits eine gute Richtungsnavigation. Die Texteingabe liefert hier den größeren zusätzlichen Nutzen. |
| B | Die Sendefläche ist breit, das Wischfeld bleibt erreichbar. Die Systemtastatur erfordert allerdings einen eigenen Layoutzustand. |
| C | Der Schriftsetzer ist als Arbeitsfläche erkennbar, ohne eine zweite vollständige Fernbedienung nachzubauen. |
| D | Eingegebener Text ist lesbar und kann vor der Übertragung kontrolliert werden. |
| E | „Noch nicht gesendet“ grenzt lokale Eingabe und tatsächliche Übertragung sauber voneinander ab. |
| F | Die schwierige Arbeit steckt in den unterschiedlichen Texteingabeprotokollen, nicht im Bildschirmdesign. |

**[E]** Kein Senden nach jedem einzelnen Tastendruck als universeller Standard. Wo das Protokoll es zulässt, erst lokal schreiben und dann gesammelt übertragen. Wo nur Einzelzeichen unterstützt werden, muss die Bedienlogik das ausdrücklich berücksichtigen.

Wenn ein Fernseher keine Texteingabe unterstützt, darf die Bezahlseite nicht mit einer vermeintlich nutzbaren Tastatur ausgelöst werden.

#### 7. Bezahlseite – **7-a Preisschild**

| Kriterium | Begründung |
|---|---|
| A | Die Überschrift bezieht sich auf genau die Funktion, die der Nutzer gerade öffnen wollte. |
| B | Einfache Hauptentscheidung, deutlicher Rückweg, keine vorausgewählte Vertragsoption. |
| C | Festes Preisschild statt Rabattbanner, Countdown oder Auswahlkarussell. |
| D | Weniger Vergleichstext als 7-b. Die Voll-Leistungsliste muss für längere Übersetzungen flexibel bleiben. |
| E | Gratisumfang, Einmalkauf, Jahrespreis und automatische Verlängerung werden getrennt benannt. |
| F | Zwei klar getrennte StoreKit-Produkte und ein gemeinsamer Berechtigungszustand sind konzeptionell überschaubar. |

**7-b würde ich zusätzlich unter „Ich → Preise und Leistungen“ einsetzen**, nicht als erste kontextuelle Verkaufsseite. Eine Vergleichstabelle ist gut zur Prüfung einer Entscheidung, aber unnötig aufwendig unmittelbar nach dem Antippen einer konkreten Funktion.

### 3.3 Strenges Schlussurteil zu Preis und App-Store-Risiko

Die Gestaltungsempfehlung steht. Das vorgeschlagene Geschäftsmodell ist damit noch nicht wirtschaftlich oder regulatorisch bestätigt.

#### Preis

| Punkt | Urteil |
|---|---|
| Einmalkauf 9,99 € | **[E]** Plausibler Einstiegspreis für einen belastbaren Funktionstest. Keine nachgewiesene optimale Zahlungsbereitschaft. |
| Jahresabo 4,99 € | **[E]** Strategisch schwächere Option. Der Nutzen gegenüber dem Einmalkauf ist fast ausschließlich die niedrigere erste Zahlung. |
| Preisrelation | **[S]** Zwei Jahreszahlungen ergeben 9,98 €. Mit der dritten Zahlung übersteigt die Summe den Einmalkauf deutlich. |
| Unbegrenzte Fotoauswertung | **[E]** Bei lokaler Verarbeitung vertretbarer. Bei dauerhaft kostenpflichtiger Proxy-Auswertung ist ein günstiger Einmalkauf ohne Kostenmodell riskant. |
| Gratis ein Fernseher | **[E]** Gut für den unmittelbaren Nutzen und die Vertrauensbildung, aber möglicherweise eine schwache Monetarisierungsgrenze. Viele Nutzer benötigen nur einen Fernseher. |
| Tafel als Kaufgrund | **[E]** Wahrscheinlich der stärkste eigenständige Kaufanlass. Vermarkten als konkrete Vereinfachung für Eltern und Gäste, nicht als abstraktes Premium-Paket. |

**[G]** Apple verlangt für automatisch verlängerbare Abonnements nach meinem Gedächtnis einen fortlaufenden Kundennutzen. Ob das konkrete Jahresangebot mit weitgehend statischen Funktionen genügt, sollte anhand der zum Einreichungszeitpunkt geltenden Richtlinien geprüft werden. Ich würde das Abo nicht allein deshalb einbauen, weil eine interne Vorgabe zwei Bezahloptionen erwartet.

#### App-Store-Risiko

**[G]** Die Richtlinie 4.3 betrifft nach meinem Gedächtnis unter anderem Spam, wiederholte Apps und bereits stark besetzte Kategorien. Die intern verlangten drei grafischen Unterschiede sind **keine mir bekannte offizielle Apple-Freigaberegel**.

Die belastbare Differenzierung entsteht durch tatsächlich funktionierende Produktleistungen:

1. Modellbezogene Fotoauswertung mit nachvollziehbarer Unsicherheit und Korrektur.
2. Verbindungsprüfung mit verwertbaren, herstellerspezifischen nächsten Schritten.
3. Individuell belegbare und zuverlässig sperrbare Gastbedienung.
4. Bedienbare, getestete Randwalze mit barrierearmer Alternative.

Eine andere Schrift, eine andere Farbe und ein eckiges Steuerkreuz allein lösen das Risiko nicht.

### Endauswahl

| Bildschirm | Übernehmen | Entscheidend |
|---|---|---|
| 1 Pult | **1-a Bandkreuz** | Wiedererkennbare, funktionale Produktidentität |
| 2 Tafel | **2-b Gastbetrieb** | Radikale Vereinfachung im tatsächlichen Gebrauch |
| 3 Geräte | **3-a Anschlussliste** | Kürzester Weg zur ersten funktionierenden Taste |
| 4 Ergebnis | **4-a Prüfblatt** | Kontrollierbare Erkennung statt KI-Behauptung |
| 5 Prüfung | **5-a Messprotokoll** | Verständliche Ursache und unmittelbar nutzbare Hilfe |
| 6 Tastatur | **6-b Schriftsetzer** | Eigenständiger Nutzen neben der normalen Fernbedienung |
| 7 Bezahlung | **7-a Preisschild** | Verständliche, kontextbezogene Kaufentscheidung |

**Mein Gesamturteil [E]:** REGIE 74 ist als eigenständige Gestaltung tragfähig. Die größte Produktchance liegt aber nicht im schöneren Nachbau einer Fernbedienung. Sie liegt darin, dass Schaltpult dem Nutzer zuverlässig sagen kann, **warum etwas nicht funktioniert und was er als Nächstes tun muss**. Genau diese Fähigkeit würde ich vor Investitionen in aufwendige Foto-KI, zusätzliche Hersteller und Abo-Optimierung praktisch nachweisen.
