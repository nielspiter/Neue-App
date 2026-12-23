# Gegenlesen: frage-prio-design-laufen-v2-1

Stand: 2026-12-23 14:43 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-laufen-v2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-laufen-v2/tafel-A.jpg docs/qualitaet/gegenlesen/eingabe/design-laufen-v2/tafel-B.jpg docs/qualitaet/gegenlesen/eingabe/design-laufen-v2/tafel-C.jpg · geschätzte Kosten: 0.49 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Blindbewertung der drei Tafeln

**Bewertungsgrundlage:** Sichtbare Gestaltung der 18 Bildschirme. Die Punkte sind mein Designurteil, keine gemessenen Nutzerbewertungen. Cal AI und Strava beurteile ich zusätzlich aus dem Gedächtnis, nicht anhand eines aktuellen Versionsvergleichs.

| Platz | Tafel | Punkte | Urteil |
|---:|---|---:|---|
| **1** | **B** | **82/100** | Die eigenständigste und leichteste Variante, mit guter typografischer Ruhe und sportlichem Charakter – allerdings ist das blasse Limettengelb als Informationsfarbe zu schwach. |
| 2 | A | 77/100 | Sauber, verständlich und professionell, aber zu nah an einer gewöhnlichen iOS-Gesundheits-App und am bereits vergebenen Kobalt. |
| 3 | C | 61/100 | Visuell durchaus ordentlich, aber der rote Markenakzent widerspricht der festgelegten Bedeutung von Rot und rückt die App unnötig in die Nähe von Strava. |

**Platz 1: B.** Nicht wegen des Limettengelbs allein, sondern wegen der Kombination aus weißem Grund, schwarzer Typografie, zurückhaltenden Flächen und schwarzem Hauptknopf.

### Was alle drei Tafeln zurückhält

| Sichtbarer Befund | Bewertung |
|---|---|
| Nahezu identische Anordnung, Komponenten und Informationshierarchie | Das sind im Wesentlichen drei Varianten eines Designs, keine drei grundverschiedenen Grundstile. |
| Vier nahezu identische leere Navigationssymbole | Wirken wie unfertige Platzhalter. |
| Sehr dünne große Ziffern | Elegant im Standbild, für die Benutzung während eines Laufs fragwürdig. |
| Sehr helle vergangene Wochensäulen | Die Daten verschwinden optisch hinter der Dekoration. |
| Erheblicher ungenutzter Raum unter den Inhalten | Luftigkeit ist gut, aber hier fehlt teilweise eine bewusste Komposition. |
| Kleine Streckenumrisse | Das stärkste potenzielle Markenzeichen der App wird wie ein nebensächliches Listen-Icon behandelt. |
| Heute zeigt das Wochenziel zuerst | Das Alleinstellungsmerkmal Hausrundenerkennung und Bestzeitvergleich bleibt versteckt. |

**Mein grundsätzlicher Einwand:** Ihr gestaltet bisher stärker einen Kilometerzähler als eine Hausrunden-App. Die Wochenstatistik könnte aus zahlreichen Fitness-Apps stammen. Die eigene wiederkehrende Strecke ist dagegen euer Produkt.

---

## 2. Blindtest Platz 1 – Tafel B

| Frage | Urteil | Begründung |
|---|---|---|
| **a) Leicht, modern, hochwertig wie Cal AI?** | **Teilweise** | Leichtigkeit und moderne Reduktion funktionieren. Für die wahrgenommene Hochwertigkeit fehlen präzisere Typografie, fertige Symbole, stärkere Kontraste und ein eigenständiges visuelles Zentrum. |
| **b) Menschliches Studio oder KI-Standard?** | **Eher KI-Standard mit guter gestalterischer Führung** | Gleichförmige Karten, schematische Diagramme, austauschbare Navigation und sehr gleichmäßige Gestaltung über alle sechs Ansichten. Es fehlt eine mutige, produktspezifische Entscheidung. Das ist ein Eindruck, keine Aussage über die tatsächliche Urheberschaft. |
| **c) Ähnlichkeit zu Strava?** | **Gering** | Weder orange Markenwelt noch Karten- und Feed-Dominanz. Das ist gelungen. |
| **Wirkt es austauschbar?** | **Noch ja** | Ohne App-Namen könnte es auch eine Schrittzähler-, Fahrradcomputer- oder allgemeine Fitness-App sein. |

### Bewertung der einzelnen Bildschirme von B

| Bildschirm | Punkte | Hauptkritik |
|---|---:|---|
| Heute | 76 | Wochenziel statt Produktversprechen im Mittelpunkt. |
| Aufzeichnen | 84 | Sehr gute Konzentration auf den Zeitabstand, aber zu dünne Ziffern und unklare Positionsdarstellung. |
| Auswertung | 86 | Bester Bildschirm; verständlicher Vergleich und konkrete Erkenntnis statt bloßer Datensammlung. |
| Hausrunden | 82 | Gute Struktur, aber die winzigen Diagramme und Streckenumrisse bleiben unter ihren Möglichkeiten. |
| Verlauf | 77 | Blasse Balken, schwache visuelle Hierarchie, wenig Charakter. |
| Ich | 80 | Ruhig und übersichtlich, der Plus-Bereich wirkt allerdings wie eine nachträglich eingefügte Preisliste. |

**Wichtiger sachlicher Befund:** Bei 40 Metern Abstand auf einer 7,4-km-Strecke liegen die beiden Positionen auf einer 340 Pixel breiten Gesamtstreckenanzeige rechnerisch nur rund **1,8 Pixel** auseinander. Die gezeichneten Marker können diesen Abstand nicht sinnvoll vermitteln. Das ist ein Informationsdesignproblem, kein Farbproblem.

---

## 3. Drei eigene leichte Grundstile

**Einschränkung:** Die vollständige Akzentliste aus `frage-name-laufen-1` liegt nicht vor. Sicher bekannt ist nur das vergebene Kobalt `#1F4FD8`. Meine drei Akzente unterscheiden sich bewusst davon sowie von Strava-Orange und den semantischen Farben Rot und Grün. Die Überschneidungsfreiheit mit weiteren eigenen Apps bleibt ungeprüft.

Meine drei Entwürfe unterscheiden sich nicht nur in der Farbe, sondern auch in der visuellen Hierarchie, der Formensprache und der Darstellung der Hausrunden.

### Übersicht

| Merkmal | D – Doppelspur | E – Takt | F – Höhenlinie |
|---|---|---|---|
| Grundidee | Deine Strecke als persönliche Signatur | Sportliche Präzision ohne Fitness-Kitsch | Die Landschaft als Teil deiner Leistung |
| Hintergrund | `#F5F5F9` | `#FFFFFF` | `#F1F6F7` |
| Fläche | `#FFFFFF` | `#F4F5F6` | `#FFFFFF` |
| Schrift | `#191821` | `#171819` | `#12262C` |
| Nebentext | `#616170` | `#5E6267` | `#526970` |
| **Akzent** | **`#713DCE`** | **`#FFCF32`** | **`#007B91`** |
| Zweitfarbe | `#EEE8FC` | `#FFF4C9` | `#DDF2F5` |
| Schrift | SF Pro Display / Text | Helvetica Neue | Avenir Next |
| Kartenradius | 24 px | 14 px | 20 px |
| Knopfradius | 18 px | 14 px | 28 px |
| Markenzeichen | Doppelte Streckenspur | Zwei schräge Taktstriche | Durchgehende Höhenkontur |

Die Zweitfarbe ist jeweils eine helle Abstufung des Akzents, kein konkurrierender Markenakzent.

Für alle drei gilt: **Zeitverlust `#C73B41`, Zeitgewinn `#078458`**. Diese Farben werden ausschließlich für Leistungsabweichungen verwendet.

Die folgenden HTML-Entwürfe sind statische, eigenständige Bildschirmmodelle mit Beispieldaten, jeweils 390 × 844 Pixel, Inline-CSS und ohne externe Abhängigkeiten. Die Systembereiche oben und unten sind berücksichtigt. Darstellung und Dateigröße sind nicht per Browser beziehungsweise Bytezählung überprüft.

### D – Doppelspur

**Idee:** Die eigene Hausrunde und die mitlaufende Bestzeit bilden eine persönliche Doppelspur, die sich als wiedererkennbares Motiv durch die gesamte App zieht.

Das ist mein Favorit. Die App bekommt ein Zeichen, das unmittelbar aus ihrer Funktion entsteht. Keine beliebige Illustration, kein künstliches Maskottchen, keine dekorative Landkarte.

```html
<!doctype html>
<html lang="de">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Hausrunde – Doppelspur</title>
<body style="margin:0;background:#ddd">
<main style="position:relative;margin:auto;width:390px;height:844px;background:#F5F5F9;color:#191821;font:15px -apple-system,BlinkMacSystemFont,Arial,sans-serif;font-variant-numeric:tabular-nums;overflow:hidden">
<div style="padding:17px 31px;font-weight:600">9:41</div>

<header style="position:absolute;top:59px;left:20px">
<div style="font-size:14px;color:#616170">Samstag, 13. Dezember</div>
<div style="font-size:32px;font-weight:700;letter-spacing:-1.3px;margin-top:5px">Guten Morgen</div>
</header>

<section style="position:absolute;top:138px;left:20px;width:350px;height:231px;background:white;border-radius:24px;overflow:hidden">
<div style="padding:21px">
<div style="color:#713DCE;font-size:13px;font-weight:600">Deine letzte Hausrunde</div>
<div style="font-size:27px;font-weight:650;letter-spacing:-.8px;margin-top:10px">Seerunde</div>
<div style="color:#616170;margin-top:4px">7,4 km · Laufen</div>
<div style="font-size:33px;font-weight:600;letter-spacing:-1px;margin-top:15px">38:12</div>
<div style="color:#616170;font-size:13px;margin-top:2px">Deine Bestzeit</div>
</div>
<svg style="position:absolute;right:11px;top:28px" width="143" height="143" viewBox="0 0 150 150" fill="none">
<path d="M35 112Q8 78 40 43Q59 24 84 25L107 17Q125 19 126 41L119 65Q136 96 108 115L80 128Q56 137 35 112Z" stroke="#EEE8FC" stroke-width="16"/>
<path d="M35 112Q8 78 40 43Q59 24 84 25L107 17Q125 19 126 41L119 65Q136 96 108 115L80 128Q56 137 35 112Z" stroke="#713DCE" stroke-width="3.6" stroke-linejoin="round"/>
<path d="M42 107Q20 79 46 50Q63 32 86 34L108 26Q119 27 117 42L110 66Q127 91 103 107L77 119Q58 128 42 107Z" stroke="#713DCE" stroke-opacity=".48" stroke-width="2" stroke-dasharray="4 5"/>
<circle cx="35" cy="112" r="6" fill="white" stroke="#713DCE" stroke-width="3"/>
</svg>
<div style="position:absolute;bottom:0;width:100%;background:#EEE8FC;color:#5829AA;padding:17px 20px;font-size:13px;font-weight:600;box-sizing:border-box">Beim nächsten Mal läuft deine Bestzeit mit.</div>
</section>

<section style="position:absolute;top:383px;left:20px;background:white;width:310px;padding:19px 20px 14px;border-radius:24px">
<div style="display:flex;justify-content:space-between;align-items:center">
<b style="font-size:16px">Diese Woche</b>
<span style="font-size:13px;color:#616170">Noch 6,4 km</span>
</div>
<div style="margin-top:7px;color:#616170"><strong style="font-size:31px;color:#191821;letter-spacing:-1px">23,6</strong> / 30 km</div>
<svg width="310" height="81" viewBox="0 0 310 81">
<path d="M19 53V44M64 53V52M109 53V5M154 53V52M199 53V39M289 53V52" stroke="#BAB0CE" stroke-width="13" stroke-linecap="round"/>
<path d="M244 53V21" stroke="#713DCE" stroke-width="13" stroke-linecap="round"/>
<g font-size="12" fill="#616170" text-anchor="middle">
<text x="19" y="77">Mo</text><text x="64" y="77">Di</text>
<text x="109" y="77">Mi</text><text x="154" y="77">Do</text>
<text x="199" y="77">Fr</text><text x="244" y="77" fill="#713DCE" font-weight="700">Sa</text>
<text x="289" y="77">So</text></g>
</svg>
</section>

<div style="position:absolute;top:590px;left:20px;display:flex;background:#E8E8EF;border-radius:15px;padding:4px;width:342px;text-align:center;font-weight:600">
<div style="flex:1;background:white;border-radius:12px;padding:12px">Laufen</div>
<div style="flex:1;color:#616170;padding:12px">Radfahren</div>
</div>
<button style="position:absolute;top:652px;left:20px;width:350px;height:58px;border:0;border-radius:18px;background:#713DCE;color:white;font:600 17px -apple-system,Arial,sans-serif">▶　Lauf starten</button>

<nav style="position:absolute;bottom:0;background:white;width:100%;height:109px;border-top:1px solid #E9E9EF">
<svg style="display:block;margin:14px auto 5px" width="350" height="24" fill="none" stroke="#616170" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M34 11L44 3L54 11V21H47V14H41V21H34Z" stroke="#713DCE" fill="#EEE8FC"/>
<path d="M123 16Q118 6 129 4L138 5Q145 12 138 19Q128 24 123 16Z"/>
<path d="M210 20V13M218 20V5M226 20V9"/>
<circle cx="306" cy="7" r="4"/><path d="M297 21Q297 13 306 13Q315 13 315 21"/>
</svg>
<div style="display:flex;text-align:center;font-size:12px;color:#616170;padding:0 20px">
<b style="flex:1;color:#713DCE">Heute</b><span style="flex:1">Runden</span><span style="flex:1">Verlauf</span><span style="flex:1">Ich</span>
</div></nav>
<div style="position:absolute;bottom:9px;left:128px;width:134px;height:5px;background:#191821;border-radius:5px"></div>
</main></body></html>
```

**Warum das funktioniert:** Die Strecke ist bereits vor dem Start emotional und visuell präsent. Die Doppelspur lässt sich auf dem Live-Bildschirm, in der Auswertung, als App-Symbol und in den App-Store-Bildern weiterführen.

**Risiko:** Violett kann schnell nach Wellness- oder KI-App aussehen. Deshalb ausschließlich präzise Linien, keine Verläufe, keine Leuchteffekte.

---

### E – Takt

**Idee:** Ein weißes, typografisch selbstbewusstes Trainingsjournal mit schwarzen Messwerten und einem einzelnen sportlichen Gelb als Startsignal.

Hier verzichten wir weitgehend auf Karten. Das Ergebnis soll sich eher wie ein hochwertiges Sportmagazin oder ein gut gestaltetes Messinstrument anfühlen.

```html
<!doctype html>
<html lang="de">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Hausrunde – Takt</title>
<body style="margin:0;background:#ddd">
<main style="position:relative;margin:auto;width:390px;height:844px;overflow:hidden;background:#FFF;color:#171819;font:15px 'Helvetica Neue',Arial,sans-serif;font-variant-numeric:tabular-nums">
<div style="padding:17px 31px;font-weight:600">9:41</div>

<header style="position:absolute;top:63px;left:22px;right:22px;display:flex;justify-content:space-between;align-items:center">
<div style="font-weight:700;font-size:27px;letter-spacing:-1px">Heute</div>
<div style="color:#5E6267;font-size:14px">Sa, 13. Dezember</div>
</header>

<section style="position:absolute;top:121px;left:22px;right:22px">
<div style="display:flex;align-items:center;gap:9px;font-size:14px;font-weight:600">
<svg width="20" height="16"><path d="M0 16L6 0H12L6 16ZM10 16L16 0H22L16 16Z" fill="#FFCF32"/></svg>
Diese Woche
</div>
<div style="display:flex;align-items:baseline;gap:13px;margin-top:4px">
<strong style="font-size:76px;line-height:1.1;letter-spacing:-4px;font-weight:600">23,6</strong>
<span style="color:#5E6267;font-size:21px">/ 30 km</span>
</div>

<svg width="346" height="111" viewBox="0 0 346 111">
<path d="M0 79H346" stroke="#DCE0E2"/>
<path d="M12 79V69L34 65V79ZM62 79V76H84V79ZM112 79V9L134 5V79ZM162 79V76H184V79ZM212 79V60L234 56V79ZM312 79V76H334V79Z" fill="#777F86"/>
<path d="M262 79V34L284 30V79Z" fill="#FFCF32"/>
<path d="M262 34L284 30" stroke="#171819" stroke-width="3"/>
<g font-size="13" fill="#5E6267" text-anchor="middle">
<text x="23" y="102">Mo</text><text x="73" y="102">Di</text>
<text x="123" y="102">Mi</text><text x="173" y="102">Do</text>
<text x="223" y="102">Fr</text><text x="273" y="102" font-weight="700" fill="#171819">Sa</text>
<text x="323" y="102">So</text>
</g></svg>
<div style="font-size:14px;color:#5E6267;margin-top:5px">Noch <b style="color:#171819">6,4 km</b> bis zum Wochenziel.</div>
</section>

<section style="position:absolute;top:383px;left:22px;right:22px">
<div style="display:flex;justify-content:space-between;align-items:baseline;margin-bottom:13px">
<strong style="font-size:21px;letter-spacing:-.6px">Hausrunden</strong>
<span style="color:#5E6267;font-size:13px">Bestzeit</span>
</div>
<div style="border-top:1px solid #DDE0E2;display:flex;align-items:center;gap:15px;height:63px">
<svg width="41" height="36" fill="none" stroke="#171819" stroke-width="2.5">
<path d="M5 21Q2 7 17 5L29 4Q40 10 35 23L23 31Q9 34 5 21Z"/><circle cx="5" cy="21" r="4" fill="#FFCF32" stroke="none"/>
</svg>
<div style="flex:1"><b style="font-size:16px">Seerunde</b><div style="color:#5E6267;font-size:13px;margin-top:4px">7,4 km · Laufen</div></div>
<strong style="font-size:22px;letter-spacing:-.5px">38:12</strong>
</div>
<div style="border-top:1px solid #E6E8E9;display:flex;align-items:center;gap:15px;height:63px">
<svg width="41" height="36" fill="none" stroke="#171819" stroke-width="2.5">
<path d="M5 27L11 11L22 14L30 5L37 21L20 30Z"/><circle cx="5" cy="27" r="4" fill="#FFCF32" stroke="none"/>
</svg>
<div style="flex:1"><b style="font-size:16px">Kirchberg-Schleife</b><div style="color:#5E6267;font-size:13px;margin-top:4px">5,1 km · Laufen</div></div>
<strong style="font-size:22px;letter-spacing:-.5px">27:48</strong>
</div>
<div style="border-top:1px solid #E6E8E9;border-bottom:1px solid #E6E8E9;display:flex;align-items:center;gap:15px;height:63px">
<svg width="41" height="36" fill="none" stroke="#171819" stroke-width="2.5">
<path d="M4 30L13 25L16 17L27 16L37 5"/><circle cx="4" cy="30" r="4" fill="#FFCF32" stroke="none"/>
</svg>
<div style="flex:1"><b style="font-size:16px">Arbeitsweg</b><div style="color:#5E6267;font-size:13px;margin-top:4px">11,2 km · Radfahren</div></div>
<strong style="font-size:22px;letter-spacing:-.5px">26:40</strong>
</div>
</section>

<div style="position:absolute;top:641px;left:22px;right:22px;display:flex;gap:10px">
<button style="width:117px;height:59px;border:0;background:#F4F5F6;border-radius:14px;font-size:15px;font-weight:600;color:#171819">Laufen ⌄</button>
<button style="flex:1;border:0;background:#FFCF32;border-radius:14px;font-size:18px;font-weight:700;color:#171819">Starten　▶</button>
</div>

<nav style="position:absolute;top:738px;left:22px;right:22px;border-top:1px solid #DDE0E2;display:flex;justify-content:space-between;align-items:center;padding-top:18px;font-size:14px;font-weight:500;color:#5E6267">
<b style="color:#171819;border-bottom:4px solid #FFCF32;padding:7px 0">Heute</b>
<span>Runden</span><span>Verlauf</span><span>Ich</span>
</nav>
<div style="position:absolute;bottom:9px;left:128px;width:134px;height:5px;background:#171819;border-radius:5px"></div>
</main></body></html>
```

**Warum das funktioniert:** Starke Lesbarkeit, ungewöhnlich wenig Benutzeroberfläche, klare sportliche Identität. Der Rhythmus der abgeschrägten Säulen und die beiden Taktstriche schaffen eine gemeinsame Formensprache.

**Risiko:** Die App kann etwas technisch und weniger persönlich wirken. Gelb darf nicht zu einer flächigen Baustellenästhetik werden. Schwarze Schrift auf Gelb, niemals weiße.

---

### F – Höhenlinie

**Idee:** Eine ruhige, nordisch wirkende Outdoor-App, in der das tatsächliche Höhenprofil der Hausrunde zur visuellen Unterschrift wird.

Dieser Stil soll vor allem Menschen ansprechen, die gleichermaßen Freude an ihrer Strecke und an ihrer Leistung haben.

```html
<!doctype html>
<html lang="de">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Hausrunde – Höhenlinie</title>
<body style="margin:0;background:#ddd">
<main style="position:relative;margin:auto;width:390px;height:844px;background:#F1F6F7;overflow:hidden;color:#12262C;font:15px 'Avenir Next',-apple-system,Arial,sans-serif;font-variant-numeric:tabular-nums">
<div style="padding:17px 31px;font-weight:600">9:41</div>

<header style="position:absolute;top:57px;left:21px;right:21px;display:flex;justify-content:space-between;align-items:center">
<div>
<div style="color:#526970;font-size:14px">Samstag, 13. Dezember</div>
<div style="font-size:30px;font-weight:650;letter-spacing:-1px;margin-top:3px">Guten Morgen</div>
</div>
<svg width="47" height="39" fill="none" stroke="#007B91" stroke-linecap="round" stroke-width="2.4">
<path d="M2 27L14 15L20 21L32 6L45 23"/>
<path d="M2 34L14 22L20 28L32 13L45 30" stroke-opacity=".4"/>
</svg>
</header>

<section style="position:absolute;top:135px;left:20px;width:350px;height:151px;background:white;border-radius:20px">
<div style="position:absolute;top:19px;left:19px">
<b style="font-size:15px">Diese Woche</b>
<div style="font-size:37px;font-weight:600;letter-spacing:-1.5px;margin-top:8px">23,6<span style="font-size:17px;font-weight:500;letter-spacing:0"> km</span></div>
<div style="font-size:13px;color:#526970;margin-top:4px">Ziel: 30 km</div>
</div>
<svg style="position:absolute;right:13px;top:25px" width="180" height="98" viewBox="0 0 180 98">
<path d="M12 68V58M38 68V67M64 68V8M90 68V67M116 68V50M168 68V67" stroke="#93B5BD" stroke-width="10" stroke-linecap="round"/>
<path d="M142 68V29" stroke="#007B91" stroke-width="10" stroke-linecap="round"/>
<g fill="#526970" font-size="11" text-anchor="middle">
<text x="12" y="93">Mo</text><text x="38" y="93">Di</text>
<text x="64" y="93">Mi</text><text x="90" y="93">Do</text>
<text x="116" y="93">Fr</text><text x="142" y="93" fill="#007B91" font-weight="700">Sa</text>
<text x="168" y="93">So</text>
</g></svg>
</section>

<div style="position:absolute;top:312px;left:21px;font-size:19px;font-weight:650;letter-spacing:-.4px">Deine Hausrunde</div>
<section style="position:absolute;top:350px;left:20px;background:white;width:350px;height:228px;border-radius:20px;overflow:hidden">
<div style="padding:18px 20px;display:flex;justify-content:space-between;align-items:flex-start">
<div>
<div style="font-size:25px;font-weight:650;letter-spacing:-.7px">Seerunde</div>
<div style="font-size:14px;color:#526970;margin-top:3px">7,4 km · 86 Höhenmeter</div>
</div>
<div style="text-align:right">
<div style="font-size:25px;font-weight:600;letter-spacing:-.7px">38:12</div>
<div style="font-size:13px;color:#526970;margin-top:3px">Bestzeit</div>
</div>
</div>
<svg style="position:absolute;bottom:0;left:0" width="350" height="144" viewBox="0 0 350 144">
<path d="M0 85L20 82L36 76L56 77L73 66L92 61L105 49L121 46L138 31L153 25L168 9L182 17L197 31L217 38L232 53L246 55L265 67L281 65L302 78L324 76L350 85V144H0Z" fill="#DDF2F5"/>
<path d="M0 85L20 82L36 76L56 77L73 66L92 61L105 49L121 46L138 31L153 25L168 9L182 17L197 31L217 38L232 53L246 55L265 67L281 65L302 78L324 76L350 85" fill="none" stroke="#007B91" stroke-width="2.6" stroke-linejoin="round"/>
<path d="M168 9V88" stroke="#007B91" stroke-opacity=".45" stroke-dasharray="3 4"/>
<circle cx="168" cy="9" r="5" fill="white" stroke="#007B91" stroke-width="2.5"/>
<text x="168" y="103" fill="#526970" font-size="11" text-anchor="middle">km 3,6</text>
<text x="20" y="128" fill="#005F70" font-size="13" font-weight="600">Deine Bestzeit läuft beim nächsten Mal mit.</text>
</svg>
</section>

<div style="position:absolute;top:601px;left:20px;right:20px;display:flex;align-items:center;justify-content:center;gap:28px;height:39px">
<b style="color:#007B91;border-bottom:2px solid #007B91;padding:7px 8px">Laufen</b>
<span style="color:#526970;padding:7px 8px">Radfahren</span>
</div>
<button style="position:absolute;top:654px;left:20px;width:350px;height:56px;border:none;border-radius:28px;background:#007B91;color:white;font:600 17px 'Avenir Next',Arial,sans-serif">▶　Lauf starten</button>

<nav style="position:absolute;bottom:0;width:100%;height:107px;background:white">
<svg style="display:block;margin:14px auto 5px" width="350" height="24" fill="none" stroke="#526970" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
<path d="M34 11L44 3L54 11V21H47V15H41V21H34Z" fill="#DDF2F5" stroke="#007B91"/>
<path d="M121 17L127 6L140 4L143 15L134 21Z"/>
<path d="M208 19L215 10L221 14L229 4"/>
<circle cx="306" cy="7" r="4"/>
<path d="M297 21Q297 13 306 13Q315 13 315 21"/>
</svg>
<div style="display:flex;text-align:center;padding:0 20px;font-size:12px;color:#526970">
<b style="flex:1;color:#007B91">Heute</b><span style="flex:1">Runden</span><span style="flex:1">Verlauf</span><span style="flex:1">Ich</span>
</div></nav>
<div style="position:absolute;bottom:9px;left:128px;width:134px;height:5px;background:#12262C;border-radius:5px"></div>
</main></body></html>
```

**Warum das funktioniert:** Ruhiger, erwachsener Outdoor-Charakter, ohne sich optisch an Strava anzulehnen. Das Höhenprofil bringt eine natürliche, datenbasierte Form in die Oberfläche.

**Risiko:** Bei flachen Hausrunden fehlt dem Höhenprofil die visuelle Kraft. Außerdem muss das Höhenprofil tatsächlich aus den Streckendaten stammen; künstlich dramatisierte Berge wären irreführend.

---

## 4. Gemeinsame Rangliste und Bauempfehlung

Die eigenen Entwürfe bewerte ich als **Designkonzepte**, nicht als bereits durchgestaltete Sechs-Bildschirm-Systeme. Ihre Bewertungen sind daher unsicherer. Insbesondere die Live-Ansicht muss sich noch bewähren.

| Platz | Grundstil | Punkte | Eigenständigkeit | Wichtigster Vorteil | Größtes Risiko |
|---:|---|---:|---|---|---|
| **1** | **D – Doppelspur** | **90** | Sehr hoch | Das Produkt selbst wird zur Marke. | Violett kippt bei falschem Einsatz Richtung Wellness. |
| 2 | E – Takt | 86 | Hoch | Präzise, sportlich, hervorragend lesbar. | Weniger persönlich. |
| 3 | B – Schwarz/Limette | 82 | Mittel | Beste vorhandene Grundlage über alle sechs Ansichten. | Kontrast und Austauschbarkeit. |
| 4 | F – Höhenlinie | 81 | Hoch | Ruhige, glaubwürdige Outdoor-Identität. | Schwächer auf flachen Strecken. |
| 5 | A – Blau | 77 | Niedrig | Vertraut und unkompliziert. | Kobalt-Kollision, wenig eigenes Profil. |
| 6 | C – Rot | 61 | Niedrig | Sichtbarer, energischer Startknopf. | Grundsätzlicher Farbkonflikt. |

### Empfehlung zum Bauen

**D – Doppelspur bauen, mit der guten funktionalen Reduktion der Live-Ansicht und Auswertung von B.**

Nicht sämtliche Bildschirme neu erfinden. B besitzt bereits eine brauchbare Informationsarchitektur. Was fehlt, ist eine unverwechselbare visuelle Identität.

| Bildschirm | Empfohlene Umsetzung |
|---|---|
| Heute | D: große persönliche Streckenspur, Wochenband, beschrifteter Startknopf. |
| Aufzeichnen | B: konzentrierter Zeitabstand, kräftigere Ziffern und Doppelspur als Vergleichsmotiv. |
| Auswertung | B: Kilometervergleich, echte Höhenkontur und konkrete Erkenntnis. |
| Hausrunden | D: größere, individuelle Streckensilhouetten statt generischer Mini-Symbole. |
| Verlauf | E: präzise, kontrastreiche Balken und reduzierte Listen. |
| Ich | B: ruhige Einstellungen ohne dekorative Überladung. |

Alle sechs Bildschirme verwenden anschließend **ausschließlich das Farbsystem und die Typografie von D**. Keine Mischung aus Violett, Limette und Gelb.

### Acht konkrete Änderungen vor dem Einbau

| Nr. | Änderung | Konkrete Vorgabe |
|---:|---|---|
| **1** | Alleinstellungsmerkmal nach vorne | Auf Heute die letzte beziehungsweise häufigste Hausrunde mit echter Streckensilhouette und Bestzeit zeigen. Ohne Hausrunde stattdessen verständlicher Erstnutzungshinweis. |
| **2** | Markenfarbe und Leistungsfarben trennen | Violett ausschließlich für Marke, Auswahl und Hauptaktion. Rot ausschließlich für Zeitverlust, Grün ausschließlich für Zeitgewinn. Dazu immer Vorzeichen und verständlicher Text. |
| **3** | Live-Vergleich korrigieren | Statt überlappender Positionsmarker eine eigene, vergrößerte Abstandsskala um die Bestzeit verwenden. Gesamtfortschritt separat anzeigen. Beispielsweise: **+12 s · 40 m zurück**. |
| **4** | Typografie für Bewegung optimieren | Live-Zeitabstand mit ungefähr 84–96 pt und mittlerer Schriftstärke testen, Messwerte mit tabellarischen Ziffern. Keine hauchdünnen Zahlen. |
| **5** | Navigation fertig gestalten | Vier unterschiedliche, verständliche Symbole. Den unbeschrifteten mittleren Play-Kreis durch einen großen, eindeutig beschrifteten Startknopf ersetzen. |
| **6** | Diagramme als Informationen behandeln | Vergangene Säulen deutlich abdunkeln, Nulltage von aktiven Tagen unterscheiden, Wochentage zweibuchstabig beschriften und sämtliche Beispieldaten rechnerisch konsistent halten. |
| **7** | Handlung und Sportart klären | Laufen/Radfahren direkt vor dem Start auswählbar machen. Während der Aufzeichnung genau eine dominante Aktion: Pause. Beenden gegen versehentliche Bedienung sichern. |
| **8** | Plus am tatsächlichen Nutzen zeigen | Nicht nur unter „Ich“ eine Preisliste platzieren. Beim ersten erkannten Wiederholungslauf den Live-Vergleich nachvollziehbar demonstrieren und dort den Mehrwert von Plus erklären. |

**Mein Schlussurteil:** B ist der beste vorhandene Entwurf. D ist die bessere strategische Richtung für eine eigenständige Abo-App.

Ich würde nicht noch eine Runde mit drei neuen Akzentfarben beauftragen. Ich würde jetzt die sechs Bildschirme in Doppelspur ausarbeiten und insbesondere den Live-Vergleich auf einem echten iPhone in Bewegung testen.

Der wichtigste Wiedererkennungseffekt sollte sein: **Das ist meine Strecke. Und dort vorne bin ich selbst.**
