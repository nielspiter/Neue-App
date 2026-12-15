# Gegenlesen: frage-design-wegbuch-v2

Stand: 2026-12-15 01:45 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-wegbuch-v2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-wegbuch-v2/bildschirm-1.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch-v2/bildschirm-2.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch-v2/bildschirm-3.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch-v2/bildschirm-4.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch-v2/bildschirm-5.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch-v2/bildschirm-6.jpg docs/qualitaet/gegenlesen/eingabe/design-wegbuch-v2/bildschirm-7.jpg · geschätzte Kosten: 1.19 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Blindtest S1–S3 nach Standard §4

**Kennzeichnung:** **[S]** = im gelieferten Material sicher feststellbar oder rechnerisch überprüfbar. **[G]** = Vergleich aus dem Gedächtnis, ohne aktuelle Referenzprüfung. **[E]** = meine gestalterische Einschätzung beziehungsweise Prognose.

Der Blindtest ist hier ein **Expertenurteil**, kein tatsächlich durchgeführter Nutzertest. Ich kenne keine Empfehlung für einen der drei Entwürfe. Ob ein Entwurf wirklich von einem Menschen stammt, lässt sich am Bild nicht feststellen – nur, wonach er aussieht.

| Stil | (a) Leicht, modern, hochwertig? | (b) Menschlich oder KI-Standard? | (c) Ähnlichkeit mit bekannter App? | Bestanden |
|---|---|---|---|---|
| **S1** | **Nein.** [E] Die extrem dünnen Zahlen wirken stellenweise eher unfertig als teuer. Der leuchtende Startkreis mit Schatten widerspricht der ansonsten feinen Gestaltung. | **Menschlich.** [E] Die kleinen Kilometerpfosten in der Tachokette und die konsequente Verbindung von Fahrzeug und Typografie zeigen einen eigenen gestalterischen Gedanken. | **Nein.** [G] Gelb, schwarze Streckenführung und Kilometerpfosten ergeben insgesamt keine unmittelbar erkennbare Driversnote-Anmutung. | **Nein** |
| **S2** | **Ja.** [E] Gute Schriftgewichte, ruhige Flächen, klare Handlungsaufforderungen. Der Startkreis bleibt ein qualitativer Ausreißer. | **KI-Standard.** [E] Schwarze Pille, graue Karte, Fortschrittsring und schwebende Navigation sind eine sehr vorhersehbare Kombination. Der App fehlt eine unverwechselbare gestalterische Handschrift. | **Nein.** [G] Keine auffällige Nähe zu einer einzelnen Fahrtenbuch-App; eher allgemeine Nähe zu modernen Tracking-Apps. | **Nein** |
| **S3** | **Ja.** [E] Die beste Hierarchie der drei, insbesondere bei Kilometerwerten, Vorschlagskarte und Fahrzeugtafel. Die etwas kräftigeren Zahlen helfen der Zielgruppe. | **Menschlich.** [E] Knapp. Die durchgehende Gestaltung von Tacho, Kennzeichen und Tachokette rettet den Entwurf vor dem austauschbaren Kartenbaukasten. | **Ja, tendenziell.** [G/E] Blau-weiße Fahrtenlisten, blaue Streckenpunkte und blaue Aktionsflächen bewegen sich im visuellen Gebiet von Driversnote. Keine erkennbare Kopie, aber zu geringe Distanz. | **Nein** |

### Was mir über alle drei Entwürfe hinweg auffällt

**[S] Es sind keine drei wirklich unabhängigen Grundstile.** Es handelt sich weitgehend um dieselbe Gestaltung mit unterschiedlichen Farben, Schriftgewichten und Kartenoberflächen. Das macht den Vergleich sauber, begrenzt aber die Suche nach einer eigenständigen Lösung.

| Bildschirm | Strenges Urteil |
|---|---|
| **1 Eingang** | „Bis morgen“ und der Ring „1 Tag übrig“ sagen dasselbe. Der Ring nimmt wertvollen Platz ein, ohne eine zusätzliche Entscheidung zu ermöglichen. |
| **2 Einordnen** | „Partner fehlt“, aber der Hauptknopf sieht uneingeschränkt aktiv aus. Das ist mindestens eine unklare Zustandsdarstellung. |
| **3 Plus** | **Alle drei verletzen den neuen Standard:** großer runder Startknopf statt Pillen-Hauptknopf. Dazu unnötiger Leuchtschatten. Die Rollenziffern geraten in Richtung Retro. |
| **4 Fahrten** | Der stärkste Bildschirm aller drei Entwürfe. Die Tachokette ist nicht bloß Dekoration, sondern visualisiert ein echtes Produktmerkmal. S1 hat hier die eigenständigste Idee. |
| **5 Bericht** | Der Ring zeigt offenbar die Verteilung der bereits eingeordneten Kilometer, nicht die Vollständigkeit des Monats. Das kann leicht verwechselt werden. CSV sieht trotz offener Fahrten verfügbar aus. |
| **6 Mehr** | Gute Fahrzeugtafel. Das Kennzeichen muss aber nicht wie ein verkleinertes amtliches Blech aussehen, um als Kennzeichen erkannt zu werden. |
| **7 Ersteinrichtung** | Die Wiederaufnahme des Tachometers ist richtig. Dicke schwarze Kennzeichenumrandung und mechanische Ziffernfelder passen nicht optimal zum neuen Standard. |

**Zusätzlicher eindeutiger Regelverstoß:** [S] S1 verwendet Gelb als dauerhafte Aktionsfarbe, unter anderem für Weiter, Übernehmen und Plus. Reserviert ist Gelb ausdrücklich nur für Frist/offen. S1 ist deshalb unabhängig von seinem Blindtest in dieser Form nicht baubar.

**Mein wichtigster Widerspruch:** Kilovia sollte sich nicht durch auffälligere Farben von Driversnote absetzen. Die Farbe ist bereits festgelegt. Die Differenzierung muss aus der **Darstellung von Fahrt, Kilometerstand und Zusammenhang** entstehen.

---

## 2. Drei eigene Grundstile

Ich entwerfe drei unterschiedliche visuelle Ordnungen, nicht drei Farbfassungen desselben Bildschirms.

- **A1:** Das Fahrtenbuch als fortlaufende Aufzeichnung.
- **A2:** Das Fahrtenbuch als präzises Messinstrument.
- **A3:** Das Fahrtenbuch als Verbindung zweier Punkte.

### Gestaltungsregister

| Merkmal | A1 – Buchfalz | A2 – Messfeld | A3 – Kehre |
|---|---|---|---|
| Akzent | Kobalt `#1F4FD8` | Kobalt `#1F4FD8` | Tiefkobalt `#1B46BE` |
| Tönung | `#EAF0FD` | `#EAF0FD` | `#EAF0FD` |
| Gelb | `#FFC72C`, ausschließlich offen/Frist | `#FFC72C`, ausschließlich offen/Frist | Keines |
| Grund | Weiß `#FFFFFF` | Kühlgrau `#F6F7F9` | Weiß `#FFFFFF` |
| Schrift | SF Pro, Zahlen regular | SF Pro, Zahlen regular | SF Pro, Zahlen light/regular |
| Große Zahlen | 44–48 pt | 48–52 pt | 48–56 pt |
| Kartenradius | 16 pt | 24 pt | 20 pt |
| Hauptknopf | Schwarz `#111318`, Pille, 56 pt | Kobalt, Pille, 56 pt | Tiefkobalt, Pille, 56 pt |
| Markenzeichen 1 | Blaue doppelte Buchfalz | Feine Messklammer | Offener Startpunkt, geschlossener Zielpunkt |
| Markenzeichen 2 | Eigene Kilometer-Randspalte | Große Messzahl mit kleiner hochgesetzter Einheit | Geschwungene Verbindung der beiden Punkte |

### A1 – Buchfalz

Die linke Randspalte gibt Kilometerständen, Tagen und anderen Bezugsgrößen einen festen Platz. Eine feine blaue Doppellinie trennt diese vom eigentlichen Eintrag und übersetzt die Straßenbuch-Idee des App-Symbols in die Bedienoberfläche.

Der Entwurf soll sich wie ein sorgfältig geführtes digitales Verzeichnis anfühlen – ausdrücklich **ohne Papierästhetik**. Seine stärkste Eigenschaft ist die Wiedererkennbarkeit auch dann, wenn App-Name und Farbe entfernt werden.

### A2 – Messfeld

Große, ruhige Messwerte stehen auf weißen Flächen mit einer feinen, offenen Messklammer darunter. Die Klammer verbindet jeweils zwei tatsächlich zusammenhängende Größen, beispielsweise Anfangs- und Endkilometerstand.

Dieser Entwurf priorisiert Ablesbarkeit und großzügige Bedienelemente. Er ist der pragmatischste Kandidat, allerdings etwas näher an der allgemeinen Cal-AI-Ästhetik.

### A3 – Kehre

Eine kleine, geschwungene Verbindung aus offenem und geschlossenem Punkt bildet die wiederkehrende Bildsprache. Sie steht für Start und Ziel und wird auch für Anfangs- und Endzustände eingesetzt.

Zentrierte Kennzahlen und großzügige Weißräume sollen dem Produkt eine ruhigere, freundlichere Wirkung geben. Der Ansatz ist am wenigsten bürokratisch, hat aber Nachteile bei informationsreichen Listen.

### Umsetzungshinweise für alle 21 HTML-Entwürfe

- **[S]** Die folgenden Dokumente sind eigenständig, verwenden ausschließlich Inline-Styles, CSS-Variablen am Wurzelelement und gegebenenfalls eingebettetes SVG.
- Format jeweils **390 × 844 CSS-Pixel**, einschließlich reservierter oberer und unterer Sicherheitsabstände. Betriebssystem-Statusleiste und Home-Indikator werden nicht nachgezeichnet.
- Die Inhaltsbereiche können bei Platzmangel scrollen. Hauptknöpfe und Navigation stehen im Flex-Fluss, nicht über dem Inhalt.
- Statische Gestaltungsmuster, keine funktionierende App. Die Schrift fällt ohne installiertes Inter auf die Systemschrift zurück.
- **[E]** Die Entwürfe sind hier nicht in einem Browser gerendert worden. Die späteren Bewertungen ihrer visuellen Wirkung sind entsprechend Prognosen.
- Einheitliche Beispieldaten: Dezember 2025, 869 erfasste Kilometer, davon 703 eingeordnet und 166 offen. Zusätzlich besteht eine Lücke von 51 km. [S] Die rechnerischen Werte stimmen zusammen. Die sieben Tage behandle ich als vorgegebene Produktlogik, nicht als hier überprüfte steuerrechtliche Aussage.

### A1 – Buchfalz: sieben Bildschirme

#### A1-1 — Eingang

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--i:#111318;--m:#626B79;--l:1px solid #ECEDF0;--f:3px double #1F4FD8;--r:16px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Eingang</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:24px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<div style="color:var(--m);font-size:14px">Sonntag, 14. Dezember</div>
<h1 style="font-size:34px;font-weight:600;margin:4px 0 32px">Eingang</h1>
<div style="display:grid;grid-template-columns:80px 1fr;align-items:center">
<div style="font-size:48px;line-height:1">15.<div style="font-size:15px;color:var(--m);margin-top:8px">Dez.</div></div>
<div style="border-left:var(--f);padding:4px 0 4px 16px"><span style="color:var(--m)">Nächste Frist</span><div style="font-size:29px;font-weight:600">Morgen</div><span style="font-size:15px">4 Fahrten · 166 km offen</span></div>
</div>
<div style="height:1px;background:#ECEDF0;margin:32px 0 24px"></div>
<div style="display:grid;grid-template-columns:80px 1fr;font-size:15px">
<div>8. Dez.<br><span style="color:var(--m)">14 km</span></div>
<div style="border-left:var(--f);padding:0 0 24px 16px"><b>Zuhause Gauting</b><br><span style="color:var(--m)">Arbeitsweg?</span><div style="margin-top:5px"><i style="display:inline-block;width:9px;height:9px;border-radius:50%;background:var(--y)"></i> Bis morgen prüfen</div></div>
<div>10. Dez.<br><span style="color:var(--m)">81 km</span></div>
<div style="border-left:var(--f);padding:0 0 24px 16px"><b>Brandl Metallbau</b><br><span style="color:var(--m)">Dienstlich?</span></div>
<div>10. Dez.<br><span style="color:var(--m)">9 km</span></div>
<div style="border-left:var(--f);padding:0 0 24px 16px"><b>Baumarkt Manching</b><br><span style="color:var(--m)">Privat?</span></div>
<div>12. Dez.<br><span style="color:var(--m)">62 km</span></div>
<div style="border-left:var(--f);padding-left:16px"><b>Kessler GmbH, Dachau</b><br><span style="color:var(--m)">Dienstlich?</span></div>
</div>
</main>
<button style="border:0;border-radius:99px;background:var(--i);color:white;min-height:56px;font:600 17px -apple-system,Inter,system-ui,sans-serif">4 Fahrten prüfen</button>
<nav style="display:flex;align-items:center;justify-content:space-between;color:var(--m);font-size:14px;min-height:48px"><b style="color:var(--a);border-bottom:var(--f);padding:10px 0">Eingang</b><span>Fahrten</span><span>Bericht</span><span>Mehr</span><span style="font-size:26px;color:var(--a);background:var(--t);border-radius:50%;width:44px;text-align:center;line-height:44px">+</span></nav>
</body></html>
```

#### A1-2 — Einordnen

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--i:#111318;--m:#626B79;--l:1px solid #ECEDF0;--f:3px double #1F4FD8;--r:16px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Einordnen</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:16px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<header style="display:flex;justify-content:space-between;align-items:center;height:44px"><span style="font-size:26px">×</span><span style="color:var(--m)">Fahrt 4 von 4</span></header>
<main style="flex:1;overflow:auto">
<div style="display:flex;align-items:baseline;justify-content:space-between;margin:8px 0 24px"><span style="font-size:48px;line-height:1.2">62 <small style="font-size:19px;color:var(--m)">km</small></span><span style="font-size:14px">Bis 19. Dez. prüfen</span></div>
<div style="display:grid;grid-template-columns:80px 1fr">
<div>07:42</div><div style="border-left:var(--f);padding:0 0 24px 16px"><b>Manching</b><br><span style="color:var(--m)">Freitag, 12. Dezember</span></div>
<div>08:39</div><div style="border-left:var(--f);padding-left:16px"><b>Dachau</b><br><span style="color:var(--m)">Kessler GmbH</span></div>
</div>
<section style="margin-top:32px;padding:20px;border:var(--l);border-radius:var(--r)">
<div style="color:var(--m);font-size:14px">Vorschlag</div>
<div style="color:var(--a);font-size:28px;font-weight:600">Dienstlich</div>
<p style="margin:8px 0 20px;font-size:15px">Kalendertermin „Kessler, Dachau“ um 09:00 Uhr.</p>
<div style="border-top:var(--l);padding-top:16px"><span style="color:var(--m)">Zweck</span><br>Angebot besprechen</div>
<div style="margin-top:16px"><span style="display:inline-block;background:var(--y);width:9px;height:9px;border-radius:50%"></span> Geschäftspartner fehlt</div>
<div style="color:var(--a);font-weight:600;padding-top:10px">Kessler GmbH einsetzen</div>
</section>
</main>
<div style="display:flex;justify-content:space-around;align-items:center;background:#F6F7F9;border-radius:16px;padding:4px;font-size:15px"><b style="padding:12px;background:white;color:var(--a);border-radius:13px">Dienstlich</b><span>Privat</span><span>Arbeitsweg</span></div>
<button disabled style="border:0;border-radius:99px;min-height:56px;background:#E9EBEF;color:#626B79;font:600 17px -apple-system,Inter,system-ui,sans-serif">Übernehmen</button>
</body></html>
```

#### A1-3 — Plus

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--i:#111318;--m:#626B79;--l:1px solid #ECEDF0;--f:3px double #1F4FD8;--r:16px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Neu</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums;overflow:auto">
<header style="display:flex;align-items:center;justify-content:space-between"><h1 style="font-size:34px;font-weight:600;margin:0">Neu</h1><span style="font-size:26px">×</span></header>
<div style="color:var(--m);margin-top:40px">VW Passat Variant</div>
<div style="display:grid;grid-template-columns:80px 1fr;align-items:center;margin:16px 0 40px">
<div style="font-size:14px;color:var(--m)">Letzter<br>Stand</div>
<div style="border-left:var(--f);padding-left:16px;font-size:44px;letter-spacing:-1px">48.215 <span style="font-size:17px;color:var(--m)">km</span></div>
</div>
<section style="padding:20px;border:var(--l);border-radius:var(--r)">
<div style="font-size:22px;font-weight:600">Jetzt losfahren</div>
<p style="color:var(--m);margin:8px 0 24px">Startzeit und Strecke werden ab dem Start aufgezeichnet.</p>
<button style="width:100%;border:0;border-radius:99px;min-height:56px;background:var(--i);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">Fahrt starten</button>
</section>
<div style="display:grid;grid-template-columns:80px 1fr;margin-top:40px">
<div style="color:var(--a);font-size:24px">↶</div>
<div style="border-left:var(--f);padding:0 0 32px 16px"><b>Fahrt nachtragen</b><span style="float:right">›</span><div style="color:var(--m);font-size:14px;margin-top:5px">Zuletzt: Dachau, Manching</div></div>
<div style="color:var(--a);font-size:24px">＋</div>
<div style="border-left:var(--f);padding-left:16px"><b>Kilometerstand erfassen</b><span style="float:right">›</span><div style="font-size:14px;margin-top:6px"><i style="display:inline-block;width:8px;height:8px;background:var(--y);border-radius:50%"></i> Fällig bis 31. Dezember</div></div>
</div>
</body></html>
```

#### A1-4 — Fahrten

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--i:#111318;--m:#626B79;--l:1px solid #ECEDF0;--f:3px double #1F4FD8;--r:16px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Fahrten</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:16px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<header style="display:flex;align-items:center;justify-content:space-between"><h1 style="font-size:34px;font-weight:600;margin:0">Fahrten</h1><span style="font-size:15px">M · WB 2741⌄</span></header>
<div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:16px"><b style="font-size:21px">Dezember</b><span style="font-size:40px">869 <small style="font-size:16px;color:var(--m)">km</small></span></div>
<div style="font-size:14px;color:var(--m);margin-bottom:22px">1 Lücke · 4 offen · Änderungsprotokoll ›</div>
<div style="display:grid;grid-template-columns:80px 1fr;font-size:15px">
<div>47.943</div>
<div style="border-left:var(--f);padding:0 0 19px 14px"><span style="float:right">14 km</span><b>Büro → Gauting</b><br><span style="color:var(--m)">8. Dez. · offen</span></div>
<div>47.957</div>
<div style="border-left:var(--f);padding:0 0 19px 14px"><span style="float:right">55 km</span><b>Gauting → Freising</b><div style="color:var(--m)">9. Dez. · dienstlich</div><div style="color:var(--a);font-size:13px">Zweck am 12. Dez. ergänzt</div></div>
<div>48.012</div>
<div style="border-left:3px dashed var(--y);padding:0 0 16px 14px">
<div style="padding:10px 12px;border-radius:var(--r);background:#FFF7DF"><b>51 km fehlen</b><span style="float:right;color:var(--a)">Prüfen</span><div style="font-size:13px">Bis zum Stand 48.063</div></div></div>
<div>48.063</div>
<div style="border-left:var(--f);padding:0 0 19px 14px"><span style="float:right">81 km</span><b>München → Ingolstadt</b><div style="color:var(--m)">10. Dez. · offen</div></div>
<div>48.144</div>
<div style="border-left:var(--f);padding:0 0 19px 14px"><span style="float:right">9 km</span><b>Ingolstadt → Manching</b><div style="color:var(--m)">10. Dez. · offen</div></div>
<div>48.153</div>
<div style="border-left:var(--f);padding:0 0 19px 14px"><span style="float:right">62 km</span><b>Manching → Dachau</b><div style="color:var(--m)">12. Dez. · offen</div></div>
<b>48.215</b><div style="border-left:var(--f);padding-left:14px;color:var(--a)">Letzter Stand</div>
</div>
</main>
<nav style="display:flex;align-items:center;justify-content:space-between;color:var(--m);font-size:14px;min-height:48px"><span>Eingang</span><b style="color:var(--a);border-bottom:var(--f);padding:10px 0">Fahrten</b><span>Bericht</span><span>Mehr</span><span style="font-size:26px;color:var(--a);background:var(--t);border-radius:50%;width:44px;text-align:center;line-height:44px">+</span></nav>
</body></html>
```

#### A1-5 — Bericht

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--i:#111318;--m:#626B79;--l:1px solid #ECEDF0;--f:3px double #1F4FD8;--r:16px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Bericht</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:20px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<header style="display:flex;justify-content:space-between;align-items:center"><h1 style="margin:0;font-size:34px;font-weight:600">Bericht</h1><span>2025⌄</span></header>
<div style="display:flex;justify-content:space-between;align-items:center;margin:20px 0 28px;color:var(--m)"><span>Sep.</span><span>Okt.</span><span>Nov.</span><b style="color:var(--a);border-bottom:var(--f);padding:8px">Dez.</b></div>
<div style="font-size:46px;line-height:1.2">703 <span style="font-size:19px;color:var(--m)">von 869 km</span></div>
<div style="color:var(--m);margin-top:4px">Erfasste Kilometer eingeordnet</div>
<div style="height:6px;border-radius:8px;background:#ECEDF0;margin:16px 0 28px"><div style="width:80.9%;background:var(--a);height:100%;border-radius:8px"></div></div>
<div style="display:grid;grid-template-columns:80px 1fr">
<div>572 km</div><div style="border-left:var(--f);padding:0 0 16px 16px">Dienstlich</div>
<div>70 km</div><div style="border-left:var(--f);padding:0 0 16px 16px">Arbeitsweg</div>
<div>61 km</div><div style="border-left:var(--f);padding-left:16px">Privat</div>
</div>
<section style="margin-top:28px;padding:16px;border:var(--l);border-radius:var(--r)">
<b>Monat noch unvollständig</b>
<div style="margin-top:8px">4 Fahrten offen · 166 km</div>
<div style="margin-top:5px">1 Lücke · 51 km <span style="float:right;color:var(--a)">Prüfen</span></div>
</section>
<div style="display:flex;justify-content:space-between;margin-top:20px;font-size:15px"><span>Änderungsprotokoll</span><span style="color:var(--a)">214 Einträge ›</span></div>
<p style="color:var(--m);font-size:14px">PDF und CSV sind verfügbar, sobald der Monat vollständig ist.</p>
</main>
<button style="font:600 17px -apple-system,Inter,system-ui,sans-serif;border:0;border-radius:99px;min-height:56px;background:var(--i);color:white">4 Fahrten prüfen</button>
<nav style="display:flex;align-items:center;justify-content:space-between;color:var(--m);font-size:14px"><span>Eingang</span><span>Fahrten</span><b style="color:var(--a);border-bottom:var(--f);padding:10px 0">Bericht</b><span>Mehr</span><span style="font-size:26px;color:var(--a);background:var(--t);border-radius:50%;width:44px;text-align:center;line-height:44px">+</span></nav>
</body></html>
```

#### A1-6 — Mehr

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--i:#111318;--m:#626B79;--l:1px solid #ECEDF0;--f:3px double #1F4FD8;--r:16px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Mehr</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:20px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<h1 style="margin:0 0 24px;font-size:34px;font-weight:600">Mehr</h1>
<section style="border:var(--l);border-radius:var(--r);padding:16px">
<span style="float:right;color:var(--a);font-size:15px">Wechseln</span><b>VW Passat Variant</b>
<div style="color:var(--m);font-size:14px;margin-top:5px">Dienstwagen seit 1. Januar 2025</div>
<div style="display:grid;grid-template-columns:80px 1fr;align-items:center;margin-top:20px">
<div style="font-weight:600">M · WB<br>2741</div>
<div style="border-left:var(--f);padding-left:14px;font-size:40px">48.215 <span style="font-size:15px;color:var(--m)">km</span></div>
</div>
</section>
<h2 style="font-size:19px;font-weight:600;margin:32px 0 8px">Vorschläge und Erinnerungen</h2>
<div style="padding:16px 0;border-bottom:var(--l)"><input aria-label="Arbeitszeiten berücksichtigen" type="checkbox" checked style="float:right;width:24px;height:24px;accent-color:var(--a)">Arbeitszeiten berücksichtigen<div style="color:var(--m);font-size:14px">Mo–Fr, 7–18 Uhr</div></div>
<div style="padding:16px 0;border-bottom:var(--l)"><input aria-label="Kundenorte erkennen" type="checkbox" checked style="float:right;width:24px;height:24px;accent-color:var(--a)">Kundenorte erkennen<div style="color:var(--m);font-size:14px">5 gespeicherte Orte</div></div>
<div style="padding:16px 0"><input aria-label="Erinnerungen" type="checkbox" checked style="float:right;width:24px;height:24px;accent-color:var(--a)">An offene Fahrten erinnern<div style="color:var(--m);font-size:14px">Nach 5 Tagen</div></div>
<div style="margin-top:20px"><b>Noch keine Sicherung</b><div style="font-size:14px;color:var(--m)">Deine Fahrten liegen nur auf diesem iPhone.</div></div>
</main>
<button style="font:600 17px -apple-system,Inter,system-ui,sans-serif;border:0;border-radius:99px;min-height:56px;background:var(--i);color:white">Sicherung erstellen</button>
<nav style="display:flex;align-items:center;justify-content:space-between;color:var(--m);font-size:14px"><span>Eingang</span><span>Fahrten</span><span>Bericht</span><b style="color:var(--a);border-bottom:var(--f);padding:10px 0">Mehr</b><span style="font-size:26px;color:var(--a);background:var(--t);border-radius:50%;width:44px;text-align:center;line-height:44px">+</span></nav>
</body></html>
```

#### A1-7 — Ersteinrichtung

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--i:#111318;--m:#626B79;--l:1px solid #ECEDF0;--f:3px double #1F4FD8;--r:16px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Erster Eintrag</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:20px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<header style="display:flex;justify-content:space-between;align-items:center;height:44px"><span style="color:var(--m)">Schritt 1 von 2</span><span>Deutsch⌄</span></header>
<main style="flex:1;overflow:auto">
<h1 style="font-size:33px;font-weight:600;line-height:1.15;margin:24px 0 12px">Dein erster Eintrag</h1>
<p style="color:var(--m);margin:0">Mit Kennzeichen und Kilometerstand beginnt dein Fahrtenbuch.</p>
<section style="padding:20px 16px;border:var(--l);border-radius:var(--r);margin-top:40px">
<div style="display:grid;grid-template-columns:80px 1fr;align-items:center">
<div style="font-size:14px;color:var(--m)">Fahrzeug</div>
<div style="border-left:var(--f);padding:8px 0 24px 14px"><label style="color:var(--m);font-size:14px">Kennzeichen</label><input aria-label="Kennzeichen" value="M WB 2741" style="display:block;width:100%;box-sizing:border-box;border:0;background:white;padding:4px 0;color:var(--i);font:600 25px -apple-system,Inter,system-ui,sans-serif"></div>
<div style="font-size:14px;color:var(--m)">14. Dez.<br>2025</div>
<div style="border-left:var(--f);padding:8px 0 8px 14px"><label style="font-size:14px;color:var(--m)">Tachostand heute</label><input aria-label="Tachostand in Kilometern" inputmode="numeric" value="48.215" style="width:100%;border:0;box-sizing:border-box;padding:4px 0;color:var(--i);font:400 42px -apple-system,Inter,system-ui,sans-serif"><div style="font-size:14px;color:var(--m)">Ganze Kilometer</div></div>
</div>
</section>
<div style="background:var(--t);border-radius:var(--r);padding:16px;margin-top:24px;color:var(--a)">48.215 km sind der Ausgangspunkt deiner Tachokette.</div>
</main>
<div style="color:var(--m);text-align:center;font-size:14px">Kein Konto nötig. Alles bleibt auf diesem iPhone.</div>
<button style="border:0;border-radius:99px;min-height:56px;background:var(--i);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">Weiter</button>
</body></html>
```

---

### A2 – Messfeld: sieben Bildschirme

#### A2-1 — Eingang

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--g:#F6F7F9;--i:#111318;--m:#5F6876;--l:1px solid #ECEDF0;--k:1.5px solid #1F4FD8;--r:24px;--s:0 3px 12px #14234A05">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Eingang</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 20px 32px;display:flex;flex-direction:column;gap:16px;background:var(--g);color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<div style="color:var(--m);font-size:14px">Sonntag, 14. Dezember</div>
<h1 style="font-size:34px;font-weight:600;margin:4px 0 20px">Eingang</h1>
<section style="background:white;padding:20px;border-radius:var(--r);box-shadow:var(--s)">
<div style="font-size:15px;color:var(--m)">Nächste Frist</div>
<div style="font-size:48px;line-height:1.2;letter-spacing:-1.5px;margin:4px 0 12px">Morgen</div>
<div style="height:8px;border:var(--k);border-top:0;border-radius:0 0 5px 5px"></div>
<div style="display:flex;justify-content:space-between;margin-top:8px"><span>4 Fahrten offen</span><b>166 km</b></div>
</section>
<section style="background:white;margin-top:16px;padding:4px 20px;border-radius:var(--r);box-shadow:var(--s)">
<div style="padding:15px 0;border-bottom:var(--l)"><span style="float:right;font-size:21px">14 <small style="font-size:13px;color:var(--m)">km</small></span><b>Zuhause Gauting</b><div style="font-size:14px;color:var(--m);margin-top:4px"><i style="display:inline-block;width:9px;height:9px;border-radius:50%;background:var(--y)"></i> 8. Dez. · Arbeitsweg?</div></div>
<div style="padding:15px 0;border-bottom:var(--l)"><span style="float:right;font-size:21px">81 <small style="font-size:13px;color:var(--m)">km</small></span><b>Brandl Metallbau</b><div style="font-size:14px;color:var(--m);margin-top:4px">10. Dez. · Dienstlich?</div></div>
<div style="padding:15px 0;border-bottom:var(--l)"><span style="float:right;font-size:21px">9 <small style="font-size:13px;color:var(--m)">km</small></span><b>Baumarkt Manching</b><div style="font-size:14px;color:var(--m);margin-top:4px">10. Dez. · Privat?</div></div>
<div style="padding:15px 0"><span style="float:right;font-size:21px">62 <small style="font-size:13px;color:var(--m)">km</small></span><b>Kessler GmbH</b><div style="font-size:14px;color:var(--m);margin-top:4px">12. Dez. · Dienstlich?</div></div>
</section>
</main>
<button style="border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">4 Fahrten prüfen</button>
<nav style="display:flex;justify-content:space-around;align-items:center;background:white;border-radius:24px;padding:8px 4px;font-size:14px;color:var(--m)"><b style="color:var(--a)">Eingang</b><span>Fahrten</span><span>Bericht</span><span>Mehr</span><span style="font-size:25px;color:var(--a);background:var(--t);width:40px;border-radius:50%;text-align:center;line-height:40px">+</span></nav>
</body></html>
```

#### A2-2 — Einordnen

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--g:#F6F7F9;--i:#111318;--m:#5F6876;--l:1px solid #ECEDF0;--k:1.5px solid #1F4FD8;--r:24px;--s:0 3px 12px #14234A05">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Einordnen</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 20px 32px;display:flex;flex-direction:column;gap:16px;background:var(--g);color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<header style="display:flex;align-items:center;justify-content:space-between"><span style="font-size:25px;background:white;width:44px;text-align:center;line-height:44px;border-radius:50%">×</span><span style="color:var(--m)">Fahrt 4 von 4</span></header>
<main style="flex:1;overflow:auto">
<section style="background:white;border-radius:var(--r);padding:20px;box-shadow:var(--s)">
<div style="display:flex;justify-content:space-between;align-items:center"><div style="font-size:52px;line-height:1.1">62<sup style="font-size:17px;color:var(--m);margin-left:6px">km</sup></div><span style="font-size:14px;color:var(--m)">12. Dezember</span></div>
<div style="height:8px;border:var(--k);border-top:0;border-radius:0 0 5px 5px;margin:20px 0 8px"></div>
<div style="display:flex;justify-content:space-between"><div><b>Manching</b><br><span style="color:var(--m)">07:42</span></div><div style="text-align:right"><b>Dachau</b><br><span style="color:var(--m)">08:39</span></div></div>
</section>
<section style="background:white;border-radius:var(--r);padding:20px;margin-top:16px;box-shadow:var(--s)">
<div style="font-size:15px;color:var(--m)">Vorschlag · bis 19. Dez. prüfen</div>
<div style="font-size:28px;color:var(--a);font-weight:600;margin:4px 0">Dienstlich</div>
<div style="font-size:15px">Kalendertermin „Kessler, Dachau“ um 09:00 Uhr.</div>
<div style="border-top:var(--l);margin-top:16px;padding-top:16px"><span style="color:var(--m)">Zweck</span><div>Angebot besprechen</div></div>
<div style="margin:16px 0 8px"><i style="display:inline-block;background:var(--y);width:9px;height:9px;border-radius:50%"></i> Geschäftspartner fehlt</div>
<b style="color:var(--a)">Kessler GmbH einsetzen</b>
</section>
</main>
<div style="display:flex;justify-content:space-around;align-items:center;background:white;border-radius:20px;padding:5px;font-size:15px"><b style="padding:12px;background:var(--t);color:var(--a);border-radius:16px">Dienstlich</b><span>Privat</span><span>Arbeitsweg</span></div>
<button disabled style="border:0;border-radius:99px;min-height:56px;background:#E2E5EB;color:var(--m);font:600 17px -apple-system,Inter,system-ui,sans-serif">Übernehmen</button>
</body></html>
```

#### A2-3 — Plus

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--g:#F6F7F9;--i:#111318;--m:#5F6876;--l:1px solid #ECEDF0;--k:1.5px solid #1F4FD8;--r:24px;--s:0 3px 12px #14234A05">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Neu</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 20px 32px;background:var(--g);color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums;overflow:auto">
<header style="display:flex;justify-content:space-between;align-items:center"><h1 style="font-size:34px;font-weight:600;margin:0">Neu</h1><span style="font-size:25px;background:white;width:44px;text-align:center;line-height:44px;border-radius:50%">×</span></header>
<section style="background:white;border-radius:var(--r);padding:24px;margin-top:28px;box-shadow:var(--s)">
<div style="color:var(--m)">Letzter Kilometerstand</div>
<div style="font-size:50px;letter-spacing:-1px;margin:8px 0 12px">48.215<sup style="font-size:17px;color:var(--m);margin-left:6px">km</sup></div>
<div style="height:8px;border:var(--k);border-top:0;border-radius:0 0 5px 5px"></div>
<div style="display:flex;justify-content:space-between;margin-top:12px"><b>VW Passat</b><span>M · WB 2741</span></div>
<p style="margin:32px 0 20px;color:var(--m)">Ab dem Start zeichnet Kilovia Zeit und Strecke auf.</p>
<button style="width:100%;border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">Fahrt starten</button>
</section>
<section style="background:white;border-radius:var(--r);padding:4px 20px;margin-top:16px;box-shadow:var(--s)">
<div style="padding:20px 0;border-bottom:var(--l)"><span style="float:right;font-size:22px;color:var(--m)">›</span><b style="font-size:17px">Fahrt nachtragen</b><div style="font-size:14px;color:var(--m);margin-top:5px">Zuletzt: Dachau, Manching</div></div>
<div style="padding:20px 0"><span style="float:right;font-size:22px;color:var(--m)">›</span><b style="font-size:17px">Kilometerstand erfassen</b><div style="font-size:14px;margin-top:5px"><i style="display:inline-block;width:9px;height:9px;border-radius:50%;background:var(--y)"></i> Fällig bis 31. Dezember</div></div>
</section>
</body></html>
```

#### A2-4 — Fahrten

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--g:#F6F7F9;--i:#111318;--m:#5F6876;--l:1px solid #ECEDF0;--k:1.5px solid #1F4FD8;--r:24px;--s:0 3px 12px #14234A05">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Fahrten</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 20px 32px;display:flex;flex-direction:column;gap:16px;background:var(--g);color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<header style="display:flex;justify-content:space-between;align-items:center"><h1 style="font-size:34px;font-weight:600;margin:0">Fahrten</h1><span>M · WB 2741⌄</span></header>
<section style="background:white;border-radius:var(--r);padding:16px 20px;margin:16px 0;box-shadow:var(--s)">
<div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:20px">Dezember</b><span style="font-size:40px">869<sup style="font-size:15px;color:var(--m)"> km</sup></span></div>
<div style="height:6px;border:var(--k);border-top:0;border-radius:0 0 4px 4px"></div>
<div style="display:flex;justify-content:space-between;margin-top:8px;font-size:14px"><span>1 Lücke · 4 offen</span><span style="color:var(--a)">Protokoll ›</span></div>
</section>
<section style="background:white;border-radius:var(--r);padding:20px 16px;box-shadow:var(--s);display:grid;grid-template-columns:67px 1fr;font-size:14px">
<div>47.943</div><div style="border-left:var(--k);padding:0 0 18px 12px"><span style="float:right">14 km</span><b>Büro → Gauting</b><div style="color:var(--m);margin-top:3px">8. Dez. · offen</div></div>
<div>47.957</div><div style="border-left:var(--k);padding:0 0 18px 12px"><span style="float:right">55 km</span><b>Gauting → Freising</b><div style="color:var(--m)">9. Dez. · dienstlich</div><div style="color:var(--a);font-size:13px">Zweck am 12. Dez. ergänzt</div></div>
<div>48.012</div><div style="border-left:2px dashed var(--y);padding:0 0 16px 12px"><div style="background:#FFF7DF;border-radius:16px;padding:10px"><b>51 km fehlen</b><span style="float:right;color:var(--a)">Prüfen</span><div>Bis 48.063 km</div></div></div>
<div>48.063</div><div style="border-left:var(--k);padding:0 0 18px 12px"><span style="float:right">81 km</span><b>München → Ingolstadt</b><div style="color:var(--m)">10. Dez. · offen</div></div>
<div>48.144</div><div style="border-left:var(--k);padding:0 0 18px 12px"><span style="float:right">9 km</span><b>Ingolstadt → Manching</b><div style="color:var(--m)">10. Dez. · offen</div></div>
<div>48.153</div><div style="border-left:var(--k);padding:0 0 18px 12px"><span style="float:right">62 km</span><b>Manching → Dachau</b><div style="color:var(--m)">12. Dez. · offen</div></div>
<b>48.215</b><div style="color:var(--a);padding-left:13px">Letzter Stand</div>
</section>
</main>
<nav style="display:flex;justify-content:space-around;align-items:center;background:white;border-radius:24px;padding:8px 4px;font-size:14px;color:var(--m)"><span>Eingang</span><b style="color:var(--a)">Fahrten</b><span>Bericht</span><span>Mehr</span><span style="font-size:25px;color:var(--a);background:var(--t);width:40px;border-radius:50%;text-align:center;line-height:40px">+</span></nav>
</body></html>
```

#### A2-5 — Bericht

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--g:#F6F7F9;--i:#111318;--m:#5F6876;--l:1px solid #ECEDF0;--k:1.5px solid #1F4FD8;--r:24px;--s:0 3px 12px #14234A05">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Bericht</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 20px 32px;display:flex;flex-direction:column;gap:16px;background:var(--g);color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<header style="display:flex;justify-content:space-between;align-items:center"><h1 style="font-size:34px;font-weight:600;margin:0">Bericht</h1><span>2025⌄</span></header>
<div style="display:flex;align-items:center;justify-content:space-around;color:var(--m);margin:16px 0"><span>Sep.</span><span>Okt.</span><span>Nov.</span><b style="padding:9px 20px;color:var(--a);background:white;border-radius:20px">Dez.</b></div>
<section style="background:white;padding:20px;border-radius:var(--r);box-shadow:var(--s)">
<div style="color:var(--m)">Eingeordnete Kilometer</div>
<div style="font-size:50px;letter-spacing:-1px;line-height:1.3">703<sup style="font-size:16px;color:var(--m)"> km</sup><span style="font-size:19px;color:var(--m)"> von 869</span></div>
<div style="height:8px;border:var(--k);border-top:0;border-radius:0 0 5px 5px;margin:8px 0 16px"></div>
<div style="display:flex;justify-content:space-between;font-size:14px">
<div><b style="font-size:21px">572</b> km<br><span style="color:var(--m)">Dienstlich</span></div>
<div><b style="font-size:21px">70</b> km<br><span style="color:var(--m)">Arbeitsweg</span></div>
<div><b style="font-size:21px">61</b> km<br><span style="color:var(--m)">Privat</span></div>
</div>
</section>
<section style="background:white;margin-top:16px;border-radius:var(--r);padding:20px;box-shadow:var(--s)">
<b>Zum Abschluss fehlt noch:</b>
<div style="padding:14px 0;border-bottom:var(--l)"><span style="float:right">166 km</span>4 offene Fahrten</div>
<div style="padding:14px 0"><span style="float:right;color:var(--a)">Prüfen</span>1 Lücke · 51 km</div>
<div style="color:var(--m);font-size:14px">PDF und CSV erst nach vollständigem Monatsabschluss.</div>
</section>
<div style="display:flex;justify-content:space-between;margin:20px 4px;font-size:15px"><span>Änderungsprotokoll</span><span style="color:var(--a)">214 Einträge ›</span></div>
</main>
<button style="border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">4 Fahrten prüfen</button>
<nav style="display:flex;justify-content:space-around;align-items:center;background:white;border-radius:24px;padding:8px 4px;font-size:14px;color:var(--m)"><span>Eingang</span><span>Fahrten</span><b style="color:var(--a)">Bericht</b><span>Mehr</span><span style="font-size:25px;color:var(--a);background:var(--t);width:40px;border-radius:50%;text-align:center;line-height:40px">+</span></nav>
</body></html>
```

#### A2-6 — Mehr

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--y:#FFC72C;--g:#F6F7F9;--i:#111318;--m:#5F6876;--l:1px solid #ECEDF0;--k:1.5px solid #1F4FD8;--r:24px;--s:0 3px 12px #14234A05">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Mehr</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 20px 32px;display:flex;flex-direction:column;gap:16px;background:var(--g);color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<h1 style="font-size:34px;font-weight:600;margin:0 0 20px">Mehr</h1>
<section style="background:white;padding:20px;border-radius:var(--r);box-shadow:var(--s)">
<span style="float:right;color:var(--a)">Wechseln</span><b>VW Passat Variant</b>
<div style="font-size:46px;line-height:1.3;margin-top:12px">48.215<sup style="font-size:16px;color:var(--m)"> km</sup></div>
<div style="height:8px;border:var(--k);border-top:0;border-radius:0 0 5px 5px"></div>
<div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px"><b>M · WB 2741</b><span style="color:var(--m);font-size:14px">Seit 1.1.2025</span></div>
</section>
<section style="background:white;padding:4px 20px;border-radius:var(--r);margin-top:16px;box-shadow:var(--s)">
<div style="padding:16px 0;border-bottom:var(--l)"><input aria-label="Arbeitszeiten" checked type="checkbox" style="float:right;accent-color:var(--a);width:24px;height:24px">Arbeitszeiten berücksichtigen<div style="font-size:14px;color:var(--m)">Mo–Fr, 7–18 Uhr</div></div>
<div style="padding:16px 0;border-bottom:var(--l)"><input aria-label="Kundenorte" checked type="checkbox" style="float:right;accent-color:var(--a);width:24px;height:24px">Kundenorte erkennen<div style="font-size:14px;color:var(--m)">5 gespeicherte Orte</div></div>
<div style="padding:16px 0"><input aria-label="Erinnerung" checked type="checkbox" style="float:right;accent-color:var(--a);width:24px;height:24px">An offene Fahrten erinnern<div style="font-size:14px;color:var(--m)">Nach 5 Tagen</div></div>
</section>
<section style="margin:16px 0 0;background:white;border-radius:var(--r);padding:18px 20px">
<b>Noch keine Sicherung</b><div style="font-size:14px;color:var(--m);margin-top:4px">Deine Fahrten liegen nur auf diesem iPhone.</div>
</section>
</main>
<button style="border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">Sicherung erstellen</button>
<nav style="display:flex;justify-content:space-around;align-items:center;background:white;border-radius:24px;padding:8px 4px;font-size:14px;color:var(--m)"><span>Eingang</span><span>Fahrten</span><span>Bericht</span><b style="color:var(--a)">Mehr</b><span style="font-size:25px;color:var(--a);background:var(--t);width:40px;border-radius:50%;text-align:center;line-height:40px">+</span></nav>
</body></html>
```

#### A2-7 — Ersteinrichtung

```html
<!doctype html>
<html lang="de" style="--a:#1F4FD8;--t:#EAF0FD;--g:#F6F7F9;--i:#111318;--m:#5F6876;--l:1px solid #ECEDF0;--k:1.5px solid #1F4FD8;--r:24px;--s:0 3px 12px #14234A05">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Erster Eintrag</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 20px 32px;display:flex;flex-direction:column;gap:20px;background:var(--g);color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<header style="display:flex;justify-content:space-between;align-items:center;height:44px"><span style="display:flex;gap:6px"><i style="width:36px;height:4px;border-radius:4px;background:var(--a)"></i><i style="width:36px;height:4px;border-radius:4px;background:#DCE1EB"></i></span><span>Deutsch⌄</span></header>
<main style="flex:1;overflow:auto">
<h1 style="font-size:32px;font-weight:600;line-height:1.2;margin:24px 0 12px">Dein erstes Fahrzeug</h1>
<div style="color:var(--m)">Zwei Angaben für den Start deines Fahrtenbuchs.</div>
<section style="background:white;border-radius:var(--r);box-shadow:var(--s);padding:24px;margin-top:32px">
<label style="font-size:15px;color:var(--m)">Kennzeichen</label>
<input aria-label="Kennzeichen" value="M WB 2741" style="box-sizing:border-box;width:100%;background:white;color:var(--i);border:0;padding:12px 0;font:600 30px -apple-system,Inter,system-ui,sans-serif;letter-spacing:1px">
<div style="height:8px;border:var(--k);border-top:0;border-radius:0 0 5px 5px"></div>
</section>
<section style="background:white;border-radius:var(--r);box-shadow:var(--s);padding:24px;margin-top:16px">
<label style="font-size:15px;color:var(--m)">Tachostand heute</label>
<div style="display:flex;align-items:center"><input aria-label="Tachostand" inputmode="numeric" value="48.215" style="box-sizing:border-box;width:85%;background:white;color:var(--i);border:0;padding:8px 0;font:400 48px -apple-system,Inter,system-ui,sans-serif"><span style="color:var(--m)">km</span></div>
<div style="height:8px;border:var(--k);border-top:0;border-radius:0 0 5px 5px"></div>
<div style="color:var(--m);font-size:14px;margin-top:12px">Ganze Kilometer wie auf deinem Tacho.</div>
</section>
</main>
<div style="color:var(--m);text-align:center;font-size:14px">Kein Konto nötig. Alles bleibt auf diesem iPhone.</div>
<button style="border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">Weiter</button>
</body></html>
```

---

### A3 – Kehre: sieben Bildschirme

#### A3-1 — Eingang

```html
<!doctype html>
<html lang="de" style="--a:#1B46BE;--t:#EAF0FD;--i:#111318;--m:#606A78;--l:1px solid #ECEDF0;--r:20px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Eingang</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:20px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<header style="display:flex;justify-content:space-between;align-items:baseline"><h1 style="font-size:32px;font-weight:600;margin:0">Eingang</h1><span style="font-size:14px;color:var(--m)">So., 14. Dez.</span></header>
<section style="margin:24px 0;padding:20px;border-radius:var(--r);background:var(--t);text-align:center">
<div style="font-size:15px;color:var(--m)">Nächste Frist</div>
<div style="font-size:48px;line-height:1.2;letter-spacing:-1.5px;font-weight:400;color:var(--a);margin:4px 0 16px">Morgen</div>
<div style="display:inline-flex;gap:12px;align-items:center;text-align:left">
<svg width="30" height="64" viewBox="0 0 30 64" fill="none" stroke="var(--a)" stroke-width="1.6"><path d="M23 12H21a20 20 0 0 0 0 40h2"/><circle cx="24" cy="12" r="4" fill="white"/><circle cx="24" cy="52" r="4" fill="var(--a)"/></svg>
<div style="line-height:40px;font-size:15px">Älteste Fahrt: 8. Dezember<br><b>Prüfen bis 15. Dezember</b></div>
</div>
</section>
<div style="display:flex;justify-content:space-between;margin-bottom:8px"><b>4 offene Fahrten</b><span style="color:var(--m)">166 km</span></div>
<div style="padding:13px 0;border-bottom:var(--l)"><span style="float:right;font-size:20px">14 km</span><b>Zuhause Gauting</b><div style="color:var(--m);font-size:14px">8. Dez. · Arbeitsweg?</div></div>
<div style="padding:13px 0;border-bottom:var(--l)"><span style="float:right;font-size:20px">81 km</span><b>Brandl Metallbau</b><div style="color:var(--m);font-size:14px">10. Dez. · Dienstlich?</div></div>
<div style="padding:13px 0;border-bottom:var(--l)"><span style="float:right;font-size:20px">9 km</span><b>Baumarkt Manching</b><div style="color:var(--m);font-size:14px">10. Dez. · Privat?</div></div>
<div style="padding:13px 0"><span style="float:right;font-size:20px">62 km</span><b>Kessler GmbH</b><div style="color:var(--m);font-size:14px">12. Dez. · Dienstlich?</div></div>
</main>
<button style="border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">Fahrten prüfen</button>
<nav style="display:flex;justify-content:space-between;align-items:center;font-size:14px;color:var(--m)"><b style="color:var(--a)">Eingang</b><span>Fahrten</span><span>Bericht</span><span>Mehr</span><span style="border:1px solid #D4DEFA;color:var(--a);border-radius:50%;width:42px;line-height:42px;text-align:center;font-size:25px">+</span></nav>
</body></html>
```

#### A3-2 — Einordnen

```html
<!doctype html>
<html lang="de" style="--a:#1B46BE;--t:#EAF0FD;--i:#111318;--m:#606A78;--l:1px solid #ECEDF0;--r:20px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Einordnen</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:16px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<header style="display:flex;justify-content:space-between;align-items:center;height:44px"><span style="font-size:26px">×</span><span style="color:var(--m)">Fahrt 4 von 4</span></header>
<main style="flex:1;overflow:auto">
<div style="text-align:center;color:var(--m)">Freitag, 12. Dezember</div>
<div style="text-align:center;font-size:54px;font-weight:400;line-height:1.25;margin:4px 0 16px">62 <span style="font-size:20px;color:var(--m)">km</span></div>
<div style="display:flex;align-items:center;gap:14px;padding:0 16px">
<svg width="32" height="88" viewBox="0 0 32 88" fill="none" stroke="var(--a)" stroke-width="1.6"><path d="M25 15H21Q3 15 3 33V55Q3 73 21 73H25"/><circle cx="25" cy="15" r="5" fill="white"/><circle cx="25" cy="73" r="5" fill="var(--a)"/></svg>
<div style="flex:1;display:flex;flex-direction:column;gap:34px"><div><span style="float:right;color:var(--m)">07:42</span><b>Manching</b></div><div><span style="float:right;color:var(--m)">08:39</span><b>Dachau</b></div></div>
</div>
<section style="background:var(--t);border-radius:var(--r);padding:20px;margin-top:24px">
<div style="font-size:14px;color:var(--m)">Vorschlag</div>
<div style="font-size:27px;font-weight:600;color:var(--a)">Dienstlich</div>
<div style="margin-top:6px;font-size:15px">Kalendertermin „Kessler, Dachau“ um 09:00 Uhr.</div>
</section>
<div style="margin-top:20px"><span style="float:right">Angebot besprechen</span><span style="color:var(--m)">Zweck</span></div>
<div style="margin-top:16px;border-top:var(--l);padding-top:16px">Geschäftspartner fehlt<div style="color:var(--a);font-weight:600;margin-top:6px">Kessler GmbH einsetzen</div></div>
</main>
<div style="display:flex;justify-content:space-around;align-items:center;padding:5px;border-radius:18px;background:#F6F7F9;font-size:15px"><b style="color:var(--a);background:white;border-radius:14px;padding:12px">Dienstlich</b><span>Privat</span><span>Arbeitsweg</span></div>
<button disabled style="border:0;border-radius:99px;min-height:56px;background:#E9EBEF;color:var(--m);font:600 17px -apple-system,Inter,system-ui,sans-serif">Übernehmen</button>
</body></html>
```

#### A3-3 — Plus

```html
<!doctype html>
<html lang="de" style="--a:#1B46BE;--t:#EAF0FD;--i:#111318;--m:#606A78;--l:1px solid #ECEDF0;--r:20px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Neu</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums;overflow:auto">
<header style="display:flex;justify-content:space-between;align-items:center"><h1 style="font-size:32px;font-weight:600;margin:0">Neu</h1><span style="font-size:26px">×</span></header>
<section style="text-align:center;margin:48px 0 32px">
<div style="color:var(--m)">VW Passat Variant</div>
<div style="font-size:50px;line-height:1.3;margin:8px 0">48.215 <span style="font-size:18px;color:var(--m)">km</span></div>
<div style="font-size:14px;color:var(--m)">Letzter eingetragener Stand</div>
</section>
<section style="padding:20px;background:var(--t);border-radius:var(--r)">
<div style="display:flex;align-items:center;gap:14px">
<svg width="32" height="80" viewBox="0 0 32 80" fill="none" stroke="var(--a)" stroke-width="1.6"><path d="M25 14H20Q3 14 3 31V49Q3 66 20 66H25"/><circle cx="25" cy="14" r="4.5" fill="white"/><circle cx="25" cy="66" r="4.5" fill="var(--a)"/></svg>
<div style="display:flex;flex-direction:column;gap:25px"><b>Startzeit festhalten</b><span>Strecke aufzeichnen</span></div>
</div>
<button style="margin-top:24px;width:100%;border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">Fahrt starten</button>
</section>
<div style="margin-top:24px;padding:20px 0;border-bottom:var(--l)"><span style="float:right;font-size:23px;color:var(--m)">›</span><b>Fahrt nachtragen</b><div style="color:var(--m);font-size:14px;margin-top:5px">Zuletzt: Dachau, Manching</div></div>
<div style="padding:20px 0"><span style="float:right;font-size:23px;color:var(--m)">›</span><b>Kilometerstand erfassen</b><div style="color:var(--m);font-size:14px;margin-top:5px">Fällig bis 31. Dezember</div></div>
</body></html>
```

#### A3-4 — Fahrten

```html
<!doctype html>
<html lang="de" style="--a:#1B46BE;--t:#EAF0FD;--i:#111318;--m:#606A78;--l:1px solid #ECEDF0;--r:20px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Fahrten</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:16px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<header style="display:flex;justify-content:space-between;align-items:center"><h1 style="font-size:32px;font-weight:600;margin:0">Fahrten</h1><span>M · WB 2741⌄</span></header>
<section style="display:flex;justify-content:space-between;align-items:center;margin:20px 0 24px;padding:16px;background:var(--t);border-radius:var(--r)">
<div><b>Dezember</b><div style="font-size:14px;color:var(--m)">1 Lücke · 4 offen</div></div><div style="font-size:40px">869 <span style="font-size:16px;color:var(--m)">km</span></div>
</section>
<div style="display:grid;grid-template-columns:66px 22px 1fr;font-size:14px">
<div>47.943</div><div style="border-left:1.5px solid var(--a);color:var(--a)"><i style="display:block;width:9px;height:9px;border:1.5px solid;border-radius:50%;background:white;margin-left:-6px"></i></div><div style="padding-bottom:20px"><span style="float:right">14 km</span><b>Büro → Gauting</b><div style="color:var(--m)">8. Dez. · offen</div></div>
<div>47.957</div><div style="border-left:1.5px solid var(--a);color:var(--a)"><i style="display:block;width:9px;height:9px;border:1.5px solid;border-radius:50%;background:white;margin-left:-6px"></i></div><div style="padding-bottom:20px"><span style="float:right">55 km</span><b>Gauting → Freising</b><div style="color:var(--m)">9. Dez. · dienstlich</div><div style="color:var(--a);font-size:13px">Zweck am 12. Dez. ergänzt</div></div>
<div>48.012</div>
<div><svg width="22" height="72" viewBox="0 0 22 72" fill="none" stroke="var(--a)" stroke-width="1.5" stroke-dasharray="3 4"><path d="M1 0Q19 0 19 18V54Q19 72 1 72"/></svg></div>
<div style="padding:8px 12px;margin:0 0 16px 6px;border:1px solid #D4DEFA;border-radius:16px"><b>51 km fehlen</b><span style="float:right;color:var(--a)">Prüfen</span><div style="color:var(--m)">Bis zum Stand 48.063</div></div>
<div>48.063</div><div style="border-left:1.5px solid var(--a);color:var(--a)"><i style="display:block;width:9px;height:9px;border:1.5px solid;border-radius:50%;background:white;margin-left:-6px"></i></div><div style="padding-bottom:20px"><span style="float:right">81 km</span><b>München → Ingolstadt</b><div style="color:var(--m)">10. Dez. · offen</div></div>
<div>48.144</div><div style="border-left:1.5px solid var(--a);color:var(--a)"><i style="display:block;width:9px;height:9px;border:1.5px solid;border-radius:50%;background:white;margin-left:-6px"></i></div><div style="padding-bottom:20px"><span style="float:right">9 km</span><b>Ingolstadt → Manching</b><div style="color:var(--m)">10. Dez. · offen</div></div>
<div>48.153</div><div style="border-left:1.5px solid var(--a);color:var(--a)"><i style="display:block;width:9px;height:9px;border:1.5px solid;border-radius:50%;background:white;margin-left:-6px"></i></div><div style="padding-bottom:20px"><span style="float:right">62 km</span><b>Manching → Dachau</b><div style="color:var(--m)">12. Dez. · offen</div></div>
<b>48.215</b><div><i style="display:block;width:11px;height:11px;background:var(--a);border-radius:50%;margin-left:-5px"></i></div><span style="color:var(--a)">Letzter Stand</span>
</div>
<div style="margin-top:24px;color:var(--a);font-size:15px">Änderungsprotokoll ansehen ›</div>
</main>
<nav style="display:flex;justify-content:space-between;align-items:center;font-size:14px;color:var(--m)"><span>Eingang</span><b style="color:var(--a)">Fahrten</b><span>Bericht</span><span>Mehr</span><span style="border:1px solid #D4DEFA;color:var(--a);border-radius:50%;width:42px;line-height:42px;text-align:center;font-size:25px">+</span></nav>
</body></html>
```

#### A3-5 — Bericht

```html
<!doctype html>
<html lang="de" style="--a:#1B46BE;--t:#EAF0FD;--i:#111318;--m:#606A78;--l:1px solid #ECEDF0;--r:20px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Bericht</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:20px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<header style="display:flex;justify-content:space-between;align-items:center"><h1 style="font-size:32px;font-weight:600;margin:0">Bericht</h1><span>2025⌄</span></header>
<div style="display:flex;align-items:center;justify-content:space-around;margin:20px 0;color:var(--m)"><span>Sep.</span><span>Okt.</span><span>Nov.</span><b style="padding:9px 20px;color:var(--a);background:var(--t);border-radius:18px">Dez.</b></div>
<section style="text-align:center;padding:12px 0 24px">
<div style="font-size:54px;line-height:1.25;font-weight:400">703 <span style="font-size:20px;color:var(--m)">km</span></div>
<div style="color:var(--m)">von 869 erfassten km eingeordnet</div>
</section>
<div style="display:flex;justify-content:space-between;text-align:center;padding:16px 0;border-top:var(--l);border-bottom:var(--l);font-size:14px">
<div><span style="font-size:22px">572</span> km<br><span style="color:var(--m)">Dienstlich</span></div>
<div><span style="font-size:22px">70</span> km<br><span style="color:var(--m)">Arbeitsweg</span></div>
<div><span style="font-size:22px">61</span> km<br><span style="color:var(--m)">Privat</span></div>
</div>
<section style="padding:20px;background:var(--t);border-radius:var(--r);margin-top:24px">
<b>Monat noch nicht vollständig</b>
<div style="display:flex;align-items:center;gap:12px;margin-top:8px">
<svg width="30" height="64" viewBox="0 0 30 64" fill="none" stroke="var(--a)" stroke-width="1.6"><path d="M23 12H21a20 20 0 0 0 0 40h2"/><circle cx="24" cy="12" r="4" fill="white"/><circle cx="24" cy="52" r="4" fill="var(--a)"/></svg>
<div style="line-height:40px;font-size:15px">4 Fahrten offen · 166 km<br>1 Lücke · 51 km <b style="color:var(--a)">Prüfen</b></div>
</div>
<div style="color:var(--m);font-size:14px;margin-top:12px">PDF und CSV erst nach Abschluss.</div>
</section>
<div style="display:flex;justify-content:space-between;margin-top:20px;font-size:15px"><span>Änderungsprotokoll</span><span style="color:var(--a)">214 Einträge ›</span></div>
</main>
<button style="border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">4 Fahrten prüfen</button>
<nav style="display:flex;justify-content:space-between;align-items:center;font-size:14px;color:var(--m)"><span>Eingang</span><span>Fahrten</span><b style="color:var(--a)">Bericht</b><span>Mehr</span><span style="border:1px solid #D4DEFA;color:var(--a);border-radius:50%;width:42px;line-height:42px;text-align:center;font-size:25px">+</span></nav>
</body></html>
```

#### A3-6 — Mehr

```html
<!doctype html>
<html lang="de" style="--a:#1B46BE;--t:#EAF0FD;--i:#111318;--m:#606A78;--l:1px solid #ECEDF0;--r:20px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Mehr</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:20px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<main style="flex:1;overflow:auto">
<h1 style="font-size:32px;font-weight:600;margin:0 0 24px">Mehr</h1>
<section style="background:var(--t);border-radius:var(--r);padding:20px;text-align:center">
<div style="display:flex;justify-content:space-between"><b>VW Passat Variant</b><span style="color:var(--a)">Wechseln</span></div>
<div style="font-size:46px;margin:16px 0 4px;line-height:1.2">48.215 <span style="font-size:17px;color:var(--m)">km</span></div>
<div style="display:inline-flex;align-items:center;gap:12px;text-align:left;margin-top:8px">
<svg width="30" height="64" viewBox="0 0 30 64" fill="none" stroke="var(--a)" stroke-width="1.6"><path d="M23 12H21a20 20 0 0 0 0 40h2"/><circle cx="24" cy="12" r="4" fill="white"/><circle cx="24" cy="52" r="4" fill="var(--a)"/></svg>
<div style="line-height:40px;font-size:15px">Dienstwagen seit 1.1.2025<br><b>M · WB 2741</b></div>
</div>
</section>
<div style="margin-top:16px">
<div style="padding:16px 0;border-bottom:var(--l)"><input aria-label="Arbeitszeiten" type="checkbox" checked style="float:right;width:24px;height:24px;accent-color:var(--a)">Arbeitszeiten berücksichtigen<div style="color:var(--m);font-size:14px">Mo–Fr, 7–18 Uhr</div></div>
<div style="padding:16px 0;border-bottom:var(--l)"><input aria-label="Kundenorte" type="checkbox" checked style="float:right;width:24px;height:24px;accent-color:var(--a)">Kundenorte erkennen<div style="color:var(--m);font-size:14px">5 gespeicherte Orte</div></div>
<div style="padding:16px 0;border-bottom:var(--l)"><input aria-label="Erinnerungen" type="checkbox" checked style="float:right;width:24px;height:24px;accent-color:var(--a)">An offene Fahrten erinnern<div style="color:var(--m);font-size:14px">Nach 5 Tagen</div></div>
</div>
<div style="margin-top:20px"><b>Noch keine Sicherung</b><div style="font-size:14px;color:var(--m);margin-top:4px">Deine Fahrten liegen nur auf diesem iPhone.</div></div>
</main>
<button style="border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">Sicherung erstellen</button>
<nav style="display:flex;justify-content:space-between;align-items:center;font-size:14px;color:var(--m)"><span>Eingang</span><span>Fahrten</span><span>Bericht</span><b style="color:var(--a)">Mehr</b><span style="border:1px solid #D4DEFA;color:var(--a);border-radius:50%;width:42px;line-height:42px;text-align:center;font-size:25px">+</span></nav>
</body></html>
```

#### A3-7 — Ersteinrichtung

```html
<!doctype html>
<html lang="de" style="--a:#1B46BE;--t:#EAF0FD;--i:#111318;--m:#606A78;--l:1px solid #ECEDF0;--r:20px">
<meta charset="utf-8"><meta name="viewport" content="width=390"><title>Kilovia · Erster Eintrag</title>
<body style="margin:0;width:390px;height:844px;box-sizing:border-box;padding:56px 24px 32px;display:flex;flex-direction:column;gap:20px;background:white;color:var(--i);font:16px/1.4 -apple-system,Inter,system-ui,sans-serif;font-variant-numeric:tabular-nums">
<header style="display:flex;justify-content:space-between;align-items:center;height:44px">
<svg width="74" height="24" viewBox="0 0 74 24" fill="none" stroke="var(--a)" stroke-width="1.6"><path d="M9 12H64"/><circle cx="9" cy="12" r="5" fill="var(--a)"/><circle cx="64" cy="12" r="5" fill="white"/></svg>
<span>Deutsch⌄</span></header>
<main style="flex:1;overflow:auto">
<div style="text-align:center;margin-top:32px">
<h1 style="font-size:32px;line-height:1.2;font-weight:600;margin:0 0 12px">Dein erster Eintrag</h1>
<div style="color:var(--m)">Hier beginnt dein Fahrtenbuch.</div>
</div>
<section style="display:flex;align-items:center;gap:12px;padding:24px 16px;background:var(--t);border-radius:var(--r);margin-top:40px">
<svg width="32" height="192" viewBox="0 0 32 192" fill="none" stroke="var(--a)" stroke-width="1.6"><path d="M25 32H21Q3 32 3 50V142Q3 160 21 160H25"/><circle cx="25" cy="32" r="5" fill="white"/><circle cx="25" cy="160" r="5" fill="var(--a)"/></svg>
<div style="flex:1;min-width:0">
<label style="display:block;font-size:15px;color:var(--m)">Kennzeichen</label>
<input aria-label="Kennzeichen" value="M WB 2741" style="width:100%;box-sizing:border-box;padding:8px 0;border:0;background:transparent;color:var(--i);font:600 29px -apple-system,Inter,system-ui,sans-serif">
<div style="height:1px;background:#CBD8F7;margin:20px 0"></div>
<label style="display:block;font-size:15px;color:var(--m)">Tachostand heute</label>
<div style="display:flex;align-items:center"><input aria-label="Kilometerstand" inputmode="numeric" value="48.215" style="width:85%;box-sizing:border-box;border:0;padding:8px 0;background:transparent;color:var(--i);font:400 42px -apple-system,Inter,system-ui,sans-serif"><span style="color:var(--m)">km</span></div>
</div>
</section>
<div style="text-align:center;color:var(--m);font-size:14px;margin-top:16px">Trage ganze Kilometer wie auf dem Tacho ein.</div>
</main>
<div style="text-align:center;font-size:14px;color:var(--m)">Kein Konto nötig. Alles bleibt auf diesem iPhone.</div>
<button style="border:0;border-radius:99px;min-height:56px;background:var(--a);color:white;font:600 17px -apple-system,Inter,system-ui,sans-serif">Weiter</button>
</body></html>
```

---

## 3. Gleichberechtigte Bewertung aller sechs Grundstile

### Bewertungsmethode

**[E]** Alle Einzelwertungen sind Experteneinschätzungen auf derselben Skala. Keine davon ist eine gemessene Nutzungszeit oder ein Ergebnis einer Nutzerstudie.

Dabei bedeutet:

- **5:** sehr überzeugend, kein wesentlicher gestalterischer Einwand.
- **4:** gut, mit überschaubaren Schwächen.
- **3:** brauchbar, aber deutlicher Verbesserungsbedarf.
- **2:** erhebliche Schwäche.
- **1:** für die Aufgabe ungeeignet.

**[S] Gewichtungsformel:**

\[
\text{Gesamtpunkte}=5A+4B+3C+2D+4E+2F
\]

Maximal 100 Punkte.

Die Beurteilung von B meint die Ablesbarkeit im stehenden Fahrzeug beziehungsweise bei wechselndem Umgebungslicht, nicht die Bedienung während der Fahrt.

### Punktetabelle

| Rang | Stil | A schnell 25 % | B lesbar 20 % | C ehrlich 15 % | D vertraut 10 % | E eigenständig 20 % | F baubar 10 % | **/100** |
|---:|---|---:|---:|---:|---:|---:|---:|---:|
| **1** | **A1 Buchfalz** | 5 | 4 | 5 | 5 | 5 | 3 | **92** |
| **2** | **A2 Messfeld** | 4 | 5 | 5 | 5 | 4 | 4 | **89** |
| 3 | A3 Kehre | 4 | 4 | 5 | 4 | 4 | 3 | **81** |
| 4 | S3 | 4 | 4 | 3 | 5 | 4 | 3 | **77** |
| 5 | S2 | 4 | 3 | 3 | 5 | 3 | 3 | **69** |
| 6 | S1 | 4 | 2 | 3 | 4 | 4 | 3 | **67** |

### Blindtest in der Gesamtwertung

| Stil | (a) Spitzen-App | (b) Herkunftswirkung | (c) Ähnlichkeit | Besteht §4? |
|---|---|---|---|---|
| S1 | Nein | Menschlich | Nein | Nein |
| S2 | Ja | KI-Standard | Nein | Nein |
| S3 | Ja | Menschlich | Ja | Nein |
| **A1 Buchfalz** | **Ja** | **Menschlich** | **Nein** | **Voraussichtlich ja** |
| A2 Messfeld | Ja | Menschlich, knapp | Nein | Voraussichtlich ja |
| A3 Kehre | Ja | Menschlich | Ja, tendenziell | Nein |

Bei A3 sehe ich trotz der individuellen Kurve noch zu viel Nähe zur üblichen blauen Routenvisualisierung von Mobilitäts-Apps. [G/E]

### Begründung der Einzelwertungen

| Stil | Größte Stärke | Entscheidender Abzug |
|---|---|---|
| **A1** | Die Randspalte verbindet Fristen, Einträge und Kilometerstände zu einer durchgängigen visuellen Sprache. | Die zweispaltige Struktur benötigt eine ausdrücklich gestaltete Alternative für sehr große Schrift und lange Übersetzungen. |
| **A2** | Beste unmittelbare Ablesbarkeit, großzügige Bedienelemente und technisch einfache Flächen. | Mehr Karten, mehr vertikaler Platzbedarf und weniger Eigenständigkeit. Die Messklammer allein trägt die Marke noch nicht vollständig. |
| **A3** | Verständliche Visualisierung des Weges zwischen zwei Zuständen. | Auf Mehr und Plus wirkt der Verbindungsbogen stellenweise erzwungen. Zentrierte Kennzahlen verlangsamen das Scannen längerer Listen. |
| **S3** | Beste typografische Balance unter den gelieferten Entwürfen. Besonders solide Fahrzeugtafel. | Branchenübliche Blau-Weiß-Erscheinung, dekorativer Startkreis, zu wenig sichtbare Trennung zwischen vollständigen und unvollständigen Zuständen. |
| **S2** | Vertrauter Bedienungsstil, sehr klare schwarze Hauptaktion. | Austauschbare Gestaltung und teilweise zu geringer Kontrast zwischen kleinen Nebentexten und grauen Flächen. |
| **S1** | Die Kilometerpfosten sind ein außergewöhnlich guter Einfall. | Dünne Ziffern, Gelb als Hauptaktion, leuchtende Bedienflächen und teilweise mechanische Anmutung. |

### Ehrlicher Vergleich: Wo meine eigenen Entwürfe einen Vorteil haben

Ich würde die Tabelle **nicht ungeprüft als Beweis für die Überlegenheit meiner eigenen Gestaltung verkaufen**.

Es gibt zwei methodische Unterschiede:

1. Für S1–S3 liegen tatsächlich gerenderte Bilder vor. Für A1–A3 liegen hier HTML-Entwürfe vor. Meine eigenen Stilwertungen sind daher mit größerer Unsicherheit behaftet.
2. Ich habe bei A1–A3 die visuelle Darstellung unvollständiger Zustände bereits korrigiert. Diesen Vorteil kann man auch den gelieferten Entwürfen zugestehen.

Deshalb zusätzlich eine Kontrollrechnung:

**[S/E]** Wenn bei S1–S3 ausschließlich die Ehrlichkeitswertung von 3 auf 5 steigt, weil Übernehmen und Export korrekt als noch nicht verfügbar dargestellt werden, ergibt sich:

| Stil | Ursprünglich | Mit korrigierter Zustandsdarstellung |
|---|---:|---:|
| S1 | 67 | 73 |
| S2 | 69 | 75 |
| S3 | 77 | **83** |
| A1 Buchfalz | 92 | 92 |
| A2 Messfeld | 89 | 89 |
| A3 Kehre | 81 | 81 |

Damit überholt S3 bereits A3. Auch das halte ich für plausibel.

Die Korrektur allein beseitigt aber nicht den visuellen Abstand zwischen S3 und A1.

### Platz 1: A1 – Buchfalz

**Meine Bauempfehlung.**

Der entscheidende Unterschied ist nicht die blaue Linie. Es ist die Kombination aus **fester Bezugsgröße links und bestätigbarem Eintrag rechts**.

Das passt fachlich zu Kilovia:

| Produktmerkmal | Visuelle Übersetzung |
|---|---|
| Fristen | Datum links, zugehörige Fahrt rechts |
| Nachvollziehbarkeit | Kilometerstand links, Eintrag rechts |
| Lückenlose Tachokette | Fortlaufende Falz |
| Fehlende Kilometer | Sichtbare Unterbrechung der Falz |
| Monatsbericht | Kilometerwert links, Zuordnung rechts |
| Erster Eintrag | Beginn derselben Ordnung, die später fortgeführt wird |
| Straßenbuch-Symbol | Buchfalz wird zur sichtbaren Straße durch das Fahrtenbuch |

**[E]** Das ist eine wesentlich belastbarere Markenidee als ein Fortschrittsring, ein besonderer Blauton oder ein hervorgehobener Plusknopf.

Auch für App-Store-Screenshots halte ich A1 für den stärksten Kandidaten: Die eigene, fachlich begründete Darstellung der Tachokette lässt sich bereits auf einem einzelnen Screenshot zeigen. Eine tatsächlich höhere Conversion ist damit nicht nachgewiesen.

### Platz 2: A2 – Messfeld

A2 ist die konservativere Wahl. Falls die Randspalte von A1 auf kleinen Geräten, in langen Übersetzungen oder bei großer Bedienungshilfenschrift nicht überzeugend funktioniert, würde ich A2 bauen.

A2 ist **nicht** bloß ein schlechteres A1. Für eine Zielgruppe mit höherem Bedarf an großzügigen, besonders einfach ablesbaren Flächen kann A2 die bessere praktische Lösung sein.

**Der Abstand von drei Punkten ist eine Präferenz, kein belastbarer Messunterschied.**

---

## 4. Die fünf wichtigsten Änderungen für Platz 1

A1 würde ich als Grundstil freigeben, aber nicht die HTML-Fassung unverändert in SwiftUI übertragen.

### 4.1 Die fünf verbindlichen Verfeinerungen

| Priorität | Bildschirm | Konkrete Änderung | Warum |
|---:|---|---|---|
| **1** | **4 Fahrten** | Die Doppelfalz durch ein eigenes kleines SwiftUI-Shape ersetzen: zwei sehr feine parallele Fahrbahnkanten, gezielte Unterbrechungen bei fehlenden Kilometern. Anfang und Ende mit einem kleinen abgerundeten Kilometerpfosten markieren. | Hier entsteht das eigentliche Kilovia-Markenzeichen. Der gute Kilometerpfosten aus S1 darf als funktionale Idee übernommen werden, ohne dessen Retrogestaltung zu übernehmen. |
| **2** | **1 Eingang** | Die Fristzeile stärker auf die tatsächlich nächste betroffene Fahrt beziehen. Links „15. Dez.“, rechts „Morgen“, darunter „1 Fahrt fällig · 4 insgesamt offen“. Nur die zuerst fällige Fahrt erhält den gelben Punkt. | Verhindert die Fehlinterpretation, dass alle vier Fahrten morgen fällig seien. Schafft eine deutlichere Hierarchie ohne zweiten Ring oder zusätzliche Karte. |
| **3** | **2 Einordnen** | Die Vorschlagskarte optisch verfeinern: Grund weiß, Linie `#ECEDF0`, Radius 20, „Dienstlich“ in Kobalt, Begründung direkt darunter. Fehlender Partner als unmittelbare Eingabeaktion, deaktiviertes Übernehmen bis zur erforderlichen Ergänzung. | Der Bildschirm ist das tägliche Vertrauenszentrum der App. Er darf weder wie eine automatische Steuerentscheidung noch wie ein beliebiges KI-Ergebnis aussehen. |
| **4** | **3 Plus und 7 Ersteinrichtung** | Dieselbe native Kilometerkomponente verwenden: 46–48 pt Regular, tabellarische Ziffern, kleinere Einheit, eine feine blaue Falz. Keine einzeln umrahmten Ziffern, kein Rollentacho und kein nachgebautes Kennzeichenblech. | Gibt dem Produkt beim ersten Öffnen und späteren Nachtragen dieselbe hochwertige Handschrift. Beseitigt den größten Retro-Risikofaktor. |
| **5** | **Alle sieben, besonders 4 und 6** | Adaptive Randspalte, native Schalter und echte feinlinige Navigationssymbole. Ab großer Schrift zweispaltige Einträge in einen gestapelten Eintrag umwandeln. In der Navigation die aktive Registerkarte durch Symbol und Kobalt kennzeichnen, Plus nur getönt, nicht als zweite Hauptaktion. | Verhindert abgeschnittene Übersetzungen und bewahrt die Lesbarkeit. Die HTML-Checkboxen und Textnavigation sind keine Gestaltungsvorgabe für die native App. |

### 4.2 Verbindliche Designwerte für die Umsetzung

| Element | Festlegung |
|---|---|
| Hintergrund hell | `#FFFFFF` |
| Hintergrund dunkel | `#101116` |
| Haupttext hell | `#111318` |
| Nebentext hell | `#626B79` |
| Akzent | `#1F4FD8` |
| Akzentfläche | `#EAF0FD` |
| Offen/Frist | `#FFC72C` ausschließlich als kleiner Hinweis, immer mit verständlichem Text |
| Karten | Weiß, Radius 16–20, Linie `#ECEDF0`, grundsätzlich ohne sichtbaren Schlagschatten |
| Seitlicher Abstand | 24 pt, bei knappen Breiten adaptiv 16 pt |
| Randspalte | Ausgangswert 80 pt, nicht starr bei Dynamic Type |
| Haupttitel | SF Pro 34 Semibold |
| Große Messwerte | SF Pro 44–48 Regular, tabellarische Ziffern |
| Fließtext | SF Pro 16–17 Regular |
| Zusatzinformationen | SF Pro 14–15 Regular, skalierbar |
| Hauptknopf | Neutral schwarz, 56 pt Mindesthöhe, volle verfügbare Breite, vollständig gerundet |
| Plus | Kobalt auf heller Tönung, kein Leuchtschatten |
| Symbole | Feinlinig, möglichst native SF Symbols |
| Markenzeichen | Ausschließlich **Buchfalz und Kilometer-Randspalte** |

Die angegebenen dunklen Farbwerte sind eine Gestaltungsvorgabe für die Grundfläche, keine vollständig geprüfte Dark-Mode-Palette.

### 4.3 Meine endgültige Entscheidung

**A1 Buchfalz bauen. A2 Messfeld als Rückfalloption behalten.**

Ich würde weder den alten Straßenatlas wiederbeleben noch einfach S3 mit einem schwarzen Hauptknopf versehen. Letzteres wäre eine bequeme, aber gestalterisch zu schwache Lösung.

Kilovia hat mit der Tachokette bereits etwas, das die meisten generischen Tracking-Oberflächen nicht haben: **Eine fachliche Struktur, aus der sich die gesamte visuelle Identität ableiten lässt.**

Genau diese Struktur sollte die Gestaltung tragen.

Einen sicheren Blindtest-Erfolg kann ich ohne gerenderte Fassungen und unabhängige Betrachter nicht versprechen. Unter den vorliegenden Ansätzen hat A1 nach meinem Urteil aber die beste begründete Chance darauf.
