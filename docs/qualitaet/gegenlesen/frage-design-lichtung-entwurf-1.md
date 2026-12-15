# Gegenlesen: frage-design-lichtung-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-lichtung-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-lichtung-soll.md · geschätzte Kosten: 1.11 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Name: Prüfrand**

**Inspiration:** Eine Mischung aus Druckfahne, fotografischem Kontaktbogen und präzisem Messwerkzeug – was entfernt werden könnte, wird am Rand markiert und mit einem nachvollziehbaren Grund versehen.

**Schriftpaar (Google Fonts):**

- **Barlow Semi Condensed**, 400–700: Hauptschrift und Überschriften. Platzsparend, aber nicht so schmal wie eine typische Plakatschrift.
- **IBM Plex Mono**, 400–700: Megabyte, Datumsangaben, Bildnummern und Prüfvermerke.

Die Schriften sollen mit der App ausgeliefert werden. Kein Abruf von Google-Servern zur Laufzeit.

```css
:root {
  --bg: #F3F6F7;
  --card: #FFFFFF;
  --ink: #14262B;
  --sub: #455A62;
  --line: #AABEC5;
  --hair: #D5E0E3;
  --ac: #A5104B;
  --onac: #FFFFFF;
  --ac2: #00636B;
  --warn: #94233B;
  --ok: #005F54;
  --tint: #D1E9EA;
  --radius: 3px;
  --rule: 1px;
  --font: "Barlow Semi Condensed", sans-serif;
  --font-head: "Barlow Semi Condensed", sans-serif;
  --font-num: "IBM Plex Mono", monospace;
}
```

### Gestaltungsprinzipien

| Element | Gestaltung | Funktion |
|---|---|---|
| Messstreifen | Petrolfarbene, proportional lange Flächen mit Abschlussstrich | Größenunterschiede tatsächlich zeigen |
| Prüfvermerk | Eckiger, umrandeter Stempel in Schreibmaschinenschrift | Erkennungsgrund direkt am betroffenen Objekt |
| Prüfrand | Durchgehende farbige Randlinie für markierte Inhalte | Auswahl auch ohne Häkchen erkennbar |
| Bildnummer | Zweistellige Nummer am Bildrand | Orientierung innerhalb einer Serie |
| Farbe | Karmin für Auswahl und Handlung, Petrol für Messwerte, dunkles Grün für Behalten | Verlässliche Bedeutung statt wechselnder Dekoration |
| Flächen | Kühles Papierweiß, einzelne reinweiße Arbeitsflächen | Trennung ohne Schatten und Kartenstapel |
| Navigation | Typografische Registerleiste, `[Durchgang]` als mittleres Werkzeug | Wiedererkennbarkeit ohne fünf austauschbare Standardsymbole |

**Eigene Markenzeichen auf dem Start:** Messstreifen, datierter Prüfvermerk und durchgehender Prüfrand. Drei statt der geforderten zwei.

### Verbindliche Einordnung für die Entwürfe

| Status | Einordnung |
|---|---|
| **Sicher – Auftragslage** | Bildschirmumfang, Preise, Freikontingent und Funktionsumfang stammen aus dem gelieferten SOLL. Die Beschreibung von Cleanup ist die einzige Vergleichsgrundlage. |
| **Sicher – fachlich** | Die Summe ausgewählter Dateigrößen ist nicht gleich dem tatsächlich frei werdenden lokalen Speicher. Die Oberflächen unterscheiden deshalb zwischen Dateigröße, Löschpotenzial und tatsächlicher Freigabe. |
| **Gedächtnis – Apple** | iCloud-Fotos, optimierte Speicherung und „Zuletzt gelöscht“ beeinflussen die lokale Speicherfreigabe. Auch die pauschale Aussage, Apples Duplikaterkennung erfasse ausschließlich exakt gleiche Dateien, ist meines Wissens falsch. Aktuelle Dokumentation und Richtlinientexte wurden hier nicht live geprüft. |
| **Entwurfsannahme** | Sämtliche Mediatheksdaten sind konsistente Beispieldaten, keine Messergebnisse. Bezugsdatum ist der 14.12.2026. Die Bildschirmtexte zeigen einen möglichen Zustand nach erteilter Fotoberechtigung. |
| **Offen** | Das vollständige Stilregister, reale Cleanup-Bildschirme sowie Definitionen der Bewertungskriterien A–F liegen nicht vor. Die Abgrenzung ist daher eine begründete Entwurfsprüfung, keine bestätigte Wettbewerbs- oder Markenprüfung. |

Ich widerspreche insbesondere der geforderten prominenten Aussage „freizugebende MB“, sofern damit eine garantierte lokale Speicherersparnis gemeint ist. **Eine ehrliche App darf hier nicht dieselbe Ungenauigkeit wie ihre Wettbewerber verkaufen.**

## 2. Bildschirmentwürfe

Alle Blöcke verwenden die gemeinsamen CSS-Variablen aus Abschnitt 1. Die oberen Freiräume sind für die iPhone-Systemanzeige vorgesehen. Foto- und Videoflächen sind bewusst abstrakt gehalten. Die Entwürfe sind statisch, einschließlich der dargestellten Auswahlzustände.

### 1-a Lichtung – Messfahne: Eine vertikale Megabyte-Rechnung mit vorgeschaltetem Prüfvermerk ersetzt die gleichgewichtige Kategorienübersicht des Marktführers.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 22px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font-size:30px;letter-spacing:-1px">Lichtung</b>
      <span style="font-size:15px;color:var(--ac2)">Begrenzter Zugriff ›</span>
    </div>
    <div style="margin-top:27px;font-size:19px;font-weight:600">Zum Aufräumen gefunden</div>
    <div style="display:flex;align-items:baseline;gap:12px;line-height:1.13">
      <b style="font:700 78px var(--font-num);letter-spacing:-6px">2.480</b>
      <b style="font-size:30px;color:var(--ac2)">MB</b>
    </div>
    <div style="font-size:16px;color:var(--sub)">Dateigröße der Vorschläge. Wie viel Platz frei wird, hängt auch von iCloud ab.</div>
    <div style="margin-top:23px;padding:14px 13px 15px 16px;background:var(--card);border-left:calc(5 * var(--rule)) solid var(--ac)">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <b style="font-size:25px">Abgelaufen</b>
        <b style="font:600 18px var(--font-num)">48 MB</b>
      </div>
      <div style="margin:8px 0 12px;font-size:17px">12 Screenshots mit vergangenem Datum</div>
      <div style="display:flex;align-items:center;justify-content:space-between">
        <span style="color:var(--ac);border:var(--rule) solid var(--ac);padding:4px 6px;font:600 12px var(--font-num)">FLUG VORBEI · 03.11.</span>
        <b style="color:var(--ac);font-size:18px">Prüfen →</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;margin:25px 0 4px;color:var(--sub);font:500 12px var(--font-num)">
      <span>NACH DATEIGRÖSSE</span><span>MAX. 1.560 MB</span>
    </div>
    <div style="border-top:var(--rule) solid var(--ink);padding:12px 0">
      <div style="display:flex;justify-content:space-between;font-size:21px"><b>Große Videos</b><span style="font:600 18px var(--font-num)">1.560 MB</span></div>
      <div style="height:12px;background:var(--hair);margin-top:8px"><div style="height:100%;width:100%;background:var(--ac2)"></div></div>
    </div>
    <div style="padding:9px 0 12px">
      <div style="display:flex;justify-content:space-between;font-size:21px"><b>Ähnliche Serien</b><span style="font:600 18px var(--font-num)">520 MB</span></div>
      <div style="height:12px;background:var(--hair);margin-top:8px"><div style="height:100%;width:33.33%;background:var(--ac2)"></div></div>
    </div>
    <div style="padding:9px 0 12px">
      <div style="display:flex;justify-content:space-between;font-size:21px"><b>Duplikate</b><span style="font:600 18px var(--font-num)">280 MB</span></div>
      <div style="height:12px;background:var(--hair);margin-top:8px"><div style="height:100%;width:17.95%;background:var(--ac2)"></div></div>
    </div>
    <div style="padding:9px 0 12px">
      <div style="display:flex;justify-content:space-between;font-size:21px"><b>Ältere Screenshots</b><span style="font:600 18px var(--font-num)">72 MB</span></div>
      <div style="height:12px;background:var(--hair);margin-top:8px"><div style="height:100%;width:4.62%;background:var(--ac2)"></div></div>
    </div>
    <div style="margin-top:13px;padding-top:12px;border-top:var(--rule) solid var(--line);display:flex;justify-content:space-between;font-size:17px">
      <span>November durchsehen</span><b style="color:var(--ac)">Noch 112 →</b>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <b style="color:var(--ac)">Lichtung</b><span>Abgelaufen</span><b>[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 1-b Lichtung – Speicherlot: Ein seitlicher, maßstäblicher Speicherstab und ein konkreter Fund bilden den Einstieg anstelle einer Sammlung gleichartiger Bereichskacheln.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:var(--rule) solid var(--ink);padding-bottom:12px">
      <b style="font-size:29px">Lichtung</b>
      <span style="font:500 12px var(--font-num);color:var(--sub)">14.12.2026</span>
    </div>
    <div style="margin-top:19px;display:flex;align-items:baseline;justify-content:space-between">
      <b style="font:700 61px var(--font-num);letter-spacing:-4px">2.480</b>
      <span style="font-size:28px;font-weight:600">MB</span>
    </div>
    <div style="font-size:16px;color:var(--sub)">Vorschläge in deiner Fotoauswahl · Zugriff ändern ›</div>
    <div style="margin-top:22px;background:var(--tint);padding:16px 16px 17px;border-top:calc(3 * var(--rule)) solid var(--ac2)">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span style="font:600 12px var(--font-num);border:var(--rule) solid var(--ac);padding:4px 6px;color:var(--ac)">ABGELAUFEN</span>
        <b style="font:600 17px var(--font-num)">48 MB</b>
      </div>
      <div style="font-size:25px;font-weight:600;margin-top:10px">Bordkarte VIE→BER</div>
      <div style="font-size:17px;margin-top:3px">Flug vom 3.11. · seit 41 Tagen vorbei</div>
      <div style="margin-top:14px;font-size:18px;font-weight:700;color:var(--ac)">Diesen und 11 weitere Funde prüfen →</div>
    </div>
    <div style="display:flex;gap:20px;margin-top:25px">
      <div style="width:46px;height:296px;display:flex;flex-direction:column;gap:2px">
        <div style="flex:1560;background:var(--ac2)"></div>
        <div style="flex:520;background:var(--ink)"></div>
        <div style="flex:280;background:var(--line)"></div>
        <div style="flex:72;background:var(--tint);border:var(--rule) solid var(--line)"></div>
        <div style="flex:48;background:var(--ac)"></div>
      </div>
      <div style="flex:1">
        <div style="font:500 12px var(--font-num);color:var(--sub);margin-bottom:7px">ANTEIL AM PRÜFUMFANG</div>
        <div style="border-top:var(--rule) solid var(--ink);padding:12px 0">
          <div style="font-size:22px;font-weight:600">Große Videos ›</div>
          <b style="font:600 20px var(--font-num);color:var(--ac2)">1.560 MB</b>
        </div>
        <div style="border-top:var(--rule) solid var(--line);padding:10px 0">
          <div style="display:flex;justify-content:space-between;font-size:19px"><b>Serien</b><span style="font:500 16px var(--font-num)">520 MB</span></div>
          <span style="font-size:15px;color:var(--sub)">Ähnliche Fotos vergleichen</span>
        </div>
        <div style="border-top:var(--rule) solid var(--line);padding:12px 0;display:flex;justify-content:space-between;font-size:19px"><b>Duplikate</b><span style="font:500 16px var(--font-num)">280 MB</span></div>
        <div style="border-top:var(--rule) solid var(--line);padding:12px 0;display:flex;justify-content:space-between;font-size:18px"><b>Alte Screenshots</b><span style="font:500 16px var(--font-num)">72 MB</span></div>
        <div style="border-top:var(--rule) solid var(--line);padding:10px 0;display:flex;justify-content:space-between;font-size:17px;color:var(--ac)"><b>Abgelaufen</b><span style="font:500 16px var(--font-num)">48 MB</span></div>
      </div>
    </div>
    <div style="margin-top:19px;font-size:16px;line-height:1.3;color:var(--sub)">Dateigrößen sind nicht gleich freier Speicher. Lokal gespeicherte Kopien können kleiner sein.</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <b style="color:var(--ac)">Lichtung</b><span>Abgelaufen</span><b>[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 2-a Abgelaufen – Belegprüfung: Der erkannte Beleg samt Datum und Ablaufgrund steht vor der Löschentscheidung, nicht die Anzahl vorausgewählter Screenshots.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font-size:35px;letter-spacing:-1px">Abgelaufen</b>
      <b style="font:600 17px var(--font-num)">48 MB</b>
    </div>
    <div style="font-size:17px;color:var(--sub);margin-top:5px">12 Screenshots · Datum im Bild erkannt</div>
    <div style="margin-top:17px;padding:11px 0;border-block:var(--rule) solid var(--ink);display:flex;justify-content:space-between;font-size:17px">
      <b>3 ausgewählt</b><span style="color:var(--ac)">Auswahl aufheben</span>
    </div>
    <div style="display:flex;gap:13px;background:var(--card);border-left:calc(4 * var(--rule)) solid var(--ac);margin-top:15px;padding:12px 9px">
      <div style="width:71px;height:108px;background:var(--tint);display:flex;align-items:center;justify-content:center">
        <div style="width:53px;background:var(--card);padding:10px 3px;font:600 10px var(--font-num);text-align:center">VIE→BER<div style="border-top:var(--rule) dashed var(--line);margin:12px 0"></div>03.11.26</div>
      </div>
      <div style="flex:1">
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:20px">Bordkarte VIE→BER</b><b style="color:var(--ac);font:600 16px var(--font-num)">[×]</b></div>
        <div style="font-size:16px;margin:4px 0">3.11.2026 · Flug vorbei</div>
        <span style="display:inline-block;font:600 12px var(--font-num);color:var(--ac);border:var(--rule) solid var(--ac);padding:3px 5px">SEIT 41 TAGEN</span>
        <div style="margin-top:7px;color:var(--sub);font-size:15px">Abflugdatum erkannt · 4 MB</div>
      </div>
    </div>
    <div style="display:flex;gap:13px;background:var(--card);border-left:calc(4 * var(--rule)) solid var(--ac);margin-top:8px;padding:12px 9px">
      <div style="width:71px;height:108px;background:var(--line);display:flex;align-items:center;justify-content:center">
        <div style="background:var(--card);padding:12px 5px;font:600 12px var(--font-num)">418-22</div>
      </div>
      <div style="flex:1">
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:20px">Abholcode Paketshop</b><b style="color:var(--ac);font:600 16px var(--font-num)">[×]</b></div>
        <div style="font-size:16px;margin:4px 0">418-22 · Frist bis 9.12.2026</div>
        <span style="display:inline-block;font:600 12px var(--font-num);color:var(--ac);border:var(--rule) solid var(--ac);padding:3px 5px">SEIT 5 TAGEN</span>
        <div style="margin-top:7px;color:var(--sub);font-size:15px">Abholfrist erkannt · 3 MB</div>
      </div>
    </div>
    <div style="display:flex;gap:13px;background:var(--card);border-left:calc(4 * var(--rule)) solid var(--ac);margin-top:8px;padding:12px 9px">
      <div style="width:71px;height:108px;background:var(--tint);display:flex;align-items:center;justify-content:center">
        <div style="border-block:var(--rule) solid var(--ink);padding:12px 0;font:600 12px var(--font-num)">12.05.</div>
      </div>
      <div style="flex:1">
        <div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:20px">Konzert Stadthalle</b><b style="color:var(--ac);font:600 16px var(--font-num)">[×]</b></div>
        <div style="font-size:16px;margin:4px 0">12.5.2026 · Konzert vorbei</div>
        <span style="display:inline-block;font:600 12px var(--font-num);color:var(--ac);border:var(--rule) solid var(--ac);padding:3px 5px">SEIT 216 TAGEN</span>
        <div style="margin-top:7px;color:var(--sub);font-size:15px">Veranstaltungsdatum · 5 MB</div>
      </div>
    </div>
    <div style="padding:12px 0;font-size:16px;color:var(--ac2)">Weitere 9 Funde anzeigen ↓</div>
  </div>
  <div style="position:absolute;bottom:90px;left:20px;right:20px">
    <div style="font-size:15px;color:var(--sub);margin-bottom:10px">Bei iCloud-Fotos auch auf verbundenen Geräten. iOS fragt vor dem Löschen noch einmal.</div>
    <div style="background:var(--ac);color:var(--onac);padding:14px 16px;display:flex;justify-content:space-between;align-items:center;border-radius:var(--radius)">
      <b style="font-size:20px">3 Screenshots löschen</b><b style="font:600 17px var(--font-num)">12 MB</b>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <span>Lichtung</span><b style="color:var(--ac)">Abgelaufen</b><b>[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 2-b Abgelaufen – Zeitkante: Eine nach Zeitabstand gegliederte Belegchronik mit einzeln markierbaren Funden ersetzt die herkömmliche gruppenweise Fotoauswahl.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="font:500 13px var(--font-num);color:var(--ac2)">14.12.2026 · 12 FUNDE</div>
    <div style="font-size:37px;font-weight:700;margin-top:5px">Abgelaufen</div>
    <div style="font-size:17px;line-height:1.3;color:var(--sub);margin-top:5px">Das Datum ist vorbei. Ob du den Beleg noch brauchst, entscheidest du.</div>
    <div style="margin-top:23px;display:flex;justify-content:space-between;font-size:16px;padding-bottom:10px;border-bottom:var(--rule) solid var(--ink)">
      <b>Nach Ablaufdatum ↓</b><span style="font:500 15px var(--font-num)">48 MB</span>
    </div>
    <div style="display:grid;grid-template-columns:77px 1fr;margin-top:17px">
      <div style="padding-right:10px;text-align:right">
        <b style="font:600 17px var(--font-num)">09.12.</b>
        <div style="font-size:15px;color:var(--sub)">vor 5 Tagen</div>
      </div>
      <div style="border-left:calc(3 * var(--rule)) solid var(--ac);padding:0 0 23px 13px">
        <div style="display:flex;align-items:flex-start;gap:12px">
          <div style="width:53px;height:86px;background:var(--tint);display:flex;align-items:center;justify-content:center;font:600 11px var(--font-num)">418-22</div>
          <div style="flex:1">
            <b style="font-size:20px">Abholcode<br>Paketshop 418-22</b>
            <div style="font-size:16px;color:var(--sub);margin-top:3px">Abholfrist vorbei</div>
            <div style="margin-top:8px;color:var(--ac);font-size:17px;font-weight:600">[×] Markiert · 3 MB</div>
          </div>
        </div>
      </div>
      <div style="padding-right:10px;text-align:right">
        <b style="font:600 17px var(--font-num)">03.11.</b>
        <div style="font-size:15px;color:var(--sub)">vor 41 Tagen</div>
      </div>
      <div style="border-left:calc(3 * var(--rule)) solid var(--line);padding:0 0 23px 13px">
        <div style="display:flex;gap:12px">
          <div style="width:53px;height:86px;background:var(--line);display:flex;align-items:center;justify-content:center;font:600 10px var(--font-num)">VIE→BER</div>
          <div style="flex:1">
            <b style="font-size:20px">Bordkarte<br>VIE→BER</b>
            <div style="font-size:16px;color:var(--sub);margin-top:3px">Flug vom 3.11. vorbei</div>
            <div style="margin-top:8px;font-size:17px;font-weight:600">[ ] Markieren · 4 MB</div>
          </div>
        </div>
      </div>
      <div style="padding-right:10px;text-align:right">
        <b style="font:600 17px var(--font-num)">12.05.</b>
        <div style="font-size:15px;color:var(--sub)">vor 216 Tagen</div>
      </div>
      <div style="border-left:calc(3 * var(--rule)) solid var(--line);padding:0 0 10px 13px">
        <div style="display:flex;gap:12px">
          <div style="width:53px;height:86px;background:var(--tint);display:flex;align-items:center;justify-content:center;font:600 11px var(--font-num)">12.05.</div>
          <div style="flex:1">
            <b style="font-size:20px">Konzert<br>Stadthalle</b>
            <div style="font-size:16px;color:var(--sub);margin-top:3px">Konzerttermin vorbei</div>
            <div style="margin-top:8px;font-size:17px;font-weight:600">[ ] Markieren · 5 MB</div>
          </div>
        </div>
      </div>
    </div>
    <div style="margin:12px 0 0 92px;color:var(--ac2);font-size:17px">9 weitere Belege ↓</div>
  </div>
  <div style="position:absolute;left:22px;right:22px;bottom:91px;border-top:var(--rule) solid var(--ink);padding-top:12px">
    <div style="font-size:15px;color:var(--sub);margin-bottom:12px">Gilt auch für synchronisierte iCloud-Fotos. Bestätigung durch iOS erforderlich.</div>
    <div style="display:flex;justify-content:space-between;align-items:center">
      <div><b style="font:600 23px var(--font-num)">3 MB</b><div style="font-size:15px">1 ausgewählt</div></div>
      <div style="padding:14px 21px;background:var(--ac);color:var(--onac);font-size:19px;font-weight:600;border-radius:var(--radius)">Screenshot löschen</div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <span>Lichtung</span><b style="color:var(--ac)">Abgelaufen</b><b>[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 3-a Serie – Kontaktabzug: Ein groß gezeigtes Behaltebild mit begründeter Empfehlung führt den Vergleich an, während die sechs Alternativen einen untergeordneten Kontaktbogen bilden.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:29px">‹ Serie mit 7 Fotos</b>
      <span style="font:500 13px var(--font-num);color:var(--sub)">04 / 18</span>
    </div>
    <div style="font-size:16px;color:var(--sub);margin:5px 0 15px">16. November · 14:32 Uhr · innerhalb von 8 Sek.</div>
    <div style="position:relative;height:238px;background:var(--tint);border-bottom:calc(4 * var(--rule)) solid var(--ok)">
      <div style="position:absolute;inset:27px 65px 28px 65px;background:var(--line)"></div>
      <div style="position:absolute;top:12px;left:12px;background:var(--card);padding:5px 9px;font:600 15px var(--font-num)">03 / 07</div>
      <div style="position:absolute;bottom:12px;right:12px;color:var(--ok);background:var(--card);padding:7px 10px;border:var(--rule) solid var(--ok);font:600 13px var(--font-num)">BEHALTEN</div>
    </div>
    <div style="margin-top:13px;display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:24px">Bild 3 ist am besten.</b>
      <span style="color:var(--ac2);font-size:16px">Vergleichen ›</span>
    </div>
    <div style="margin-top:4px;font-size:17px;line-height:1.3">Schärfstes Gesicht, beide Augen offen. Bei den anderen ist mindestens eines davon schlechter.</div>
    <div style="margin-top:19px;display:flex;justify-content:space-between;font-size:16px">
      <b>Zum Löschen markiert</b>
      <span style="color:var(--ac)">Alle abwählen</span>
    </div>
    <div style="display:flex;gap:5px;margin-top:9px">
      <div style="flex:1;height:76px;background:var(--line);border-top:calc(3 * var(--rule)) solid var(--ac);padding:5px;box-sizing:border-box"><b style="font:600 12px var(--font-num)">01</b><div style="margin-top:23px;font-size:15px;color:var(--ac)">[×]</div></div>
      <div style="flex:1;height:76px;background:var(--tint);border-top:calc(3 * var(--rule)) solid var(--ac);padding:5px;box-sizing:border-box"><b style="font:600 12px var(--font-num)">02</b><div style="margin-top:23px;font-size:15px;color:var(--ac)">[×]</div></div>
      <div style="flex:1;height:76px;background:var(--line);border-top:calc(3 * var(--rule)) solid var(--ac);padding:5px;box-sizing:border-box"><b style="font:600 12px var(--font-num)">04</b><div style="margin-top:23px;font-size:15px;color:var(--ac)">[×]</div></div>
      <div style="flex:1;height:76px;background:var(--tint);border-top:calc(3 * var(--rule)) solid var(--ac);padding:5px;box-sizing:border-box"><b style="font:600 12px var(--font-num)">05</b><div style="margin-top:23px;font-size:15px;color:var(--ac)">[×]</div></div>
      <div style="flex:1;height:76px;background:var(--line);border-top:calc(3 * var(--rule)) solid var(--ac);padding:5px;box-sizing:border-box"><b style="font:600 12px var(--font-num)">06</b><div style="margin-top:23px;font-size:15px;color:var(--ac)">[×]</div></div>
      <div style="flex:1;height:76px;background:var(--tint);border-top:calc(3 * var(--rule)) solid var(--ac);padding:5px;box-sizing:border-box"><b style="font:600 12px var(--font-num)">07</b><div style="margin-top:23px;font-size:15px;color:var(--ac)">[×]</div></div>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:9px;line-height:1.3">01, 04, 06: unschärfer · 02, 05: Augen zu<br>07: Gesicht teilweise verdeckt</div>
    <div style="margin-top:12px;font-size:17px;font-weight:600;color:var(--ac2)">Anderes Bild behalten ›</div>
  </div>
  <div style="position:absolute;bottom:91px;left:20px;right:20px">
    <div style="font-size:15px;color:var(--sub);margin-bottom:9px">Bild 3 bleibt. iOS bestätigt das Löschen.</div>
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="font-size:18px;font-weight:600">Überspringen</span>
      <div style="background:var(--ac);color:var(--onac);padding:14px 16px;font-size:19px;font-weight:600;border-radius:var(--radius)">6 löschen · 24 MB</div>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <span>Lichtung</span><span>Abgelaufen</span><b>[Durchgang]</b><b style="color:var(--ac)">Serien</b><span>Ich</span>
  </nav>
</div>
```

### 3-b Serie – Bildprotokoll: Eine vergleichende Prüftabelle macht die Entscheidung für jedes einzelne Bild sichtbar, statt ähnliche Fotos lediglich als vorausgewählte Gruppe zu präsentieren.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 19px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:30px">‹ Sieben ähnliche Fotos</b>
      <span style="font:500 13px var(--font-num)">16.11.</span>
    </div>
    <div style="margin-top:13px;padding:13px 15px;background:var(--ink);color:var(--card)">
      <div style="font:500 12px var(--font-num);color:var(--tint)">EMPFEHLUNG · BILD 03</div>
      <div style="font-size:23px;font-weight:600;margin-top:4px">Scharf, beide Augen offen.</div>
      <div style="font-size:16px;margin-top:3px">Das einzige Bild mit beiden Merkmalen.</div>
    </div>
    <div style="display:flex;justify-content:space-between;font:500 12px var(--font-num);margin-top:18px;padding:0 4px 7px;color:var(--sub)">
      <span>BILD</span><span>PRÜFGRUND</span><span>AKTION</span>
    </div>
    <div style="display:flex;align-items:center;gap:10px;padding:6px 3px;border-top:var(--rule) solid var(--line)">
      <div style="width:61px;height:47px;background:var(--tint);padding:4px;box-sizing:border-box;font:600 13px var(--font-num)">01</div>
      <span style="flex:1;font-size:17px">Gesicht unschärfer</span><b style="color:var(--ac);font-size:16px">[×] Weg</b>
    </div>
    <div style="display:flex;align-items:center;gap:10px;padding:6px 3px;border-top:var(--rule) solid var(--line)">
      <div style="width:61px;height:47px;background:var(--line);padding:4px;box-sizing:border-box;font:600 13px var(--font-num)">02</div>
      <span style="flex:1;font-size:17px">Augen geschlossen</span><b style="color:var(--ac);font-size:16px">[×] Weg</b>
    </div>
    <div style="display:flex;align-items:center;gap:10px;padding:7px 5px;background:var(--tint);border-left:calc(4 * var(--rule)) solid var(--ok)">
      <div style="width:61px;height:59px;background:var(--line);padding:4px;box-sizing:border-box;font:600 13px var(--font-num)">03</div>
      <b style="flex:1;font-size:17px">Scharf &amp;<br>Augen offen</b><b style="color:var(--ok);font-size:16px">Behalten</b>
    </div>
    <div style="display:flex;align-items:center;gap:10px;padding:6px 3px;border-bottom:var(--rule) solid var(--line)">
      <div style="width:61px;height:47px;background:var(--tint);padding:4px;box-sizing:border-box;font:600 13px var(--font-num)">04</div>
      <span style="flex:1;font-size:17px">Leicht verwackelt</span><b style="color:var(--ac);font-size:16px">[×] Weg</b>
    </div>
    <div style="display:flex;align-items:center;gap:10px;padding:6px 3px;border-bottom:var(--rule) solid var(--line)">
      <div style="width:61px;height:47px;background:var(--line);padding:4px;box-sizing:border-box;font:600 13px var(--font-num)">05</div>
      <span style="flex:1;font-size:17px">Augen geschlossen</span><b style="color:var(--ac);font-size:16px">[×] Weg</b>
    </div>
    <div style="display:flex;align-items:center;gap:10px;padding:6px 3px;border-bottom:var(--rule) solid var(--line)">
      <div style="width:61px;height:47px;background:var(--tint);padding:4px;box-sizing:border-box;font:600 13px var(--font-num)">06</div>
      <span style="flex:1;font-size:17px">Gesicht unschärfer</span><b style="color:var(--ac);font-size:16px">[×] Weg</b>
    </div>
    <div style="display:flex;align-items:center;gap:10px;padding:6px 3px;border-bottom:var(--rule) solid var(--ink)">
      <div style="width:61px;height:47px;background:var(--line);padding:4px;box-sizing:border-box;font:600 13px var(--font-num)">07</div>
      <span style="flex:1;font-size:17px">Gesicht verdeckt</span><b style="color:var(--ac);font-size:16px">[×] Weg</b>
    </div>
    <div style="font-size:16px;color:var(--ac2);margin-top:12px">Foto antippen, um es groß zu vergleichen.</div>
  </div>
  <div style="position:absolute;left:19px;right:19px;bottom:91px;display:flex;justify-content:space-between;align-items:center">
    <div><b style="font:600 23px var(--font-num)">24 MB</b><div style="font-size:15px;color:var(--sub)">1 von 7 bleibt</div></div>
    <span style="font-size:16px;color:var(--ac2)">Abwählen</span>
    <div style="background:var(--ac);color:var(--onac);font-size:19px;font-weight:600;padding:14px 17px;border-radius:var(--radius)">6 löschen</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <span>Lichtung</span><span>Abgelaufen</span><b>[Durchgang]</b><b style="color:var(--ac)">Serien</b><span>Ich</span>
  </nav>
</div>
```

### 4-a Durchgang – Monatsabzug: Ein einzelnes Foto auf einer offenen Arbeitsfläche mit zwei gleichwertigen Wischrichtungen ersetzt die kategorieweise Auswahl und den unmittelbaren Löschknopf.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:30px">November 2026</b>
      <span style="color:var(--ac2);font-size:17px">Monat ändern ›</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:10px">
      <b style="font:600 24px var(--font-num)">noch 112</b>
      <span style="font-size:16px;color:var(--sub)">16 von 128 durchgesehen</span>
    </div>
    <div style="height:5px;margin-top:10px;background:var(--hair)">
      <div style="height:100%;width:12.5%;background:var(--ac2)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:19px;font-size:16px">
      <span style="font-weight:600;color:var(--ac)">Abgelaufenes zuerst</span>
      <span style="color:var(--sub)">Screenshot · 4 MB</span>
    </div>
    <div style="height:320px;background:var(--tint);position:relative;margin-top:9px;display:flex;justify-content:center;align-items:center">
      <div style="width:180px;height:269px;background:var(--line);padding:16px 12px;box-sizing:border-box">
        <div style="background:var(--card);padding:16px 11px">
          <div style="font:500 11px var(--font-num);color:var(--sub)">BORDKARTE</div>
          <div style="font:600 24px var(--font-num);margin:22px 0">VIE→BER</div>
          <div style="border-top:var(--rule) dashed var(--line);padding-top:14px;font:500 15px var(--font-num)">03.11.2026</div>
          <div style="margin-top:10px;font-size:15px">Abflug 16:45</div>
        </div>
      </div>
      <div style="position:absolute;bottom:13px;left:12px;background:var(--card);padding:7px 9px;font:600 13px var(--font-num);border:var(--rule) solid var(--ac);color:var(--ac)">FLUG VORBEI · 41 TAGE</div>
    </div>
    <div style="font-size:22px;font-weight:600;margin-top:13px">Bordkarte VIE→BER</div>
    <div style="font-size:16px;color:var(--sub);margin-top:3px">Das Abflugdatum liegt in der Vergangenheit.</div>
    <div style="display:flex;margin-top:17px;gap:12px">
      <div style="flex:1;padding:13px 8px;border:var(--rule) solid var(--ac);color:var(--ac);text-align:center;font-size:19px;font-weight:600;border-radius:var(--radius)">← Vormerken</div>
      <div style="flex:1;padding:13px 8px;border:var(--rule) solid var(--ok);color:var(--ok);text-align:center;font-size:19px;font-weight:600;border-radius:var(--radius)">Behalten →</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px;margin-top:14px">
      <span style="color:var(--ac2)">↶ Letztes zurück</span>
      <span style="color:var(--sub)">Wischen oder tippen</span>
    </div>
  </div>
  <div style="position:absolute;bottom:89px;left:21px;right:21px;border-top:var(--rule) solid var(--ink);padding-top:12px;display:flex;justify-content:space-between;align-items:center">
    <div><b style="font-size:19px">7 vorgemerkt · 28 MB</b><div style="font-size:15px;color:var(--sub)">Noch nichts gelöscht.</div></div>
    <b style="font-size:19px;color:var(--ac)">Prüfen →</b>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <span>Lichtung</span><span>Abgelaufen</span><b style="color:var(--ac)">[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 4-b Durchgang – Filmtransport: Ein horizontaler Filmstreifen mit sichtbar vorherigem und folgendem Bild macht den Monatsdurchgang zu einem fortlaufenden Arbeitsweg statt zu einer Löschliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 21px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <span style="font-size:19px;color:var(--ac2)">‹ Monate</span>
      <b style="font:600 13px var(--font-num)">NOVEMBER 2026</b>
      <span style="font-size:17px;color:var(--ac2)">Pause</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:10px;margin-top:15px">
      <span style="font-size:27px">noch</span>
      <b style="font:700 57px var(--font-num);letter-spacing:-3px;line-height:1">112</b>
      <span style="font-size:18px;color:var(--sub)">von 128</span>
    </div>
  </div>
  <div style="margin-top:18px;background:var(--ink);padding:13px 0">
    <div style="display:flex;gap:8px;height:287px;align-items:center">
      <div style="width:28px;height:244px;background:var(--line);border-right:calc(3 * var(--rule)) solid var(--ok)"></div>
      <div style="flex:1;position:relative;height:287px;background:var(--tint)">
        <div style="position:absolute;inset:39px 25px;background:var(--line)"></div>
        <div style="position:absolute;top:10px;left:10px;font:600 13px var(--font-num);background:var(--card);padding:5px 8px">017</div>
        <div style="position:absolute;left:10px;bottom:10px;background:var(--card);font:600 12px var(--font-num);padding:6px 8px;color:var(--ac2)">SERIE · 03 / 07</div>
      </div>
      <div style="width:28px;height:244px;background:var(--line)"></div>
    </div>
    <div style="display:flex;justify-content:space-between;padding:10px 22px 0;color:var(--card);font:500 12px var(--font-num)">
      <span>016</span><span>16.11. · 14:32 · 4 MB</span><span>018</span>
    </div>
  </div>
  <div style="padding:17px 21px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <b style="font-size:23px">Bild 3 behalten?</b>
      <span style="font-size:16px;color:var(--ac2)">Serie ansehen ›</span>
    </div>
    <div style="font-size:17px;margin-top:5px;color:var(--sub)">Schärfstes Bild der Serie, Augen offen.</div>
    <div style="display:flex;border-block:var(--rule) solid var(--ink);margin-top:19px">
      <div style="flex:1;padding:15px 0;font-size:20px;font-weight:600;color:var(--ac)">← Vormerken</div>
      <div style="flex:1;padding:15px 0;text-align:right;font-size:20px;font-weight:600;color:var(--ok)">Behalten →</div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:15px;font-size:16px">
      <span style="color:var(--ac2)">↶ Rückgängig</span>
      <span style="color:var(--sub)">Wischen oder tippen</span>
    </div>
  </div>
  <div style="position:absolute;bottom:90px;left:21px;right:21px;display:flex;align-items:center;justify-content:space-between">
    <div><b style="font:600 21px var(--font-num)">28 MB</b><div style="font-size:15px;color:var(--sub)">Nur vorgemerkt</div></div>
    <div style="background:var(--ac);color:var(--onac);padding:14px 19px;font-size:18px;font-weight:600;border-radius:var(--radius)">7 gemeinsam prüfen →</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <span>Lichtung</span><span>Abgelaufen</span><b style="color:var(--ac)">[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 5-a Bilanz – Löschbeleg: Eine nachvollziehbare Quittung trennt die entfernten Dateien von der tatsächlichen Speicherfreigabe, anstatt eine große Erfolgszahl als Speicherzustand auszugeben.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:29px">Bilanz</b>
      <span style="font:500 13px var(--font-num);color:var(--sub)">14.12.2026</span>
    </div>
    <div style="margin-top:22px;background:var(--card);border-top:calc(4 * var(--rule)) solid var(--ink);padding:17px 17px 19px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span style="font:500 12px var(--font-num)">LÖSCHBELEG</span>
        <span style="padding:5px 7px;color:var(--ok);font:600 12px var(--font-num);border:var(--rule) solid var(--ok)">BESTÄTIGT</span>
      </div>
      <div style="margin-top:10px;display:flex;align-items:baseline;gap:10px">
        <b style="font:700 74px var(--font-num);letter-spacing:-5px">12</b>
        <b style="font-size:28px;color:var(--ac2)">MB</b>
      </div>
      <div style="font-size:19px;font-weight:600">3 Screenshots aus der Mediathek entfernt</div>
      <div style="margin-top:17px;border-top:var(--rule) dashed var(--line);padding-top:13px">
        <div style="display:flex;justify-content:space-between;font-size:17px;margin-bottom:9px"><span>Bordkarte VIE→BER</span><span style="font:500 15px var(--font-num)">4 MB</span></div>
        <div style="display:flex;justify-content:space-between;font-size:17px;margin-bottom:9px"><span>Abholcode Paketshop</span><span style="font:500 15px var(--font-num)">3 MB</span></div>
        <div style="display:flex;justify-content:space-between;font-size:17px"><span>Konzert Stadthalle</span><span style="font:500 15px var(--font-num)">5 MB</span></div>
      </div>
      <div style="display:flex;justify-content:space-between;border-top:var(--rule) solid var(--ink);padding-top:11px;margin-top:13px;font-size:17px">
        <b>Jetzt tatsächlich frei</b><span style="color:var(--sub)">Nicht gemessen</span>
      </div>
    </div>
    <div style="margin-top:23px;padding-left:15px;border-left:calc(4 * var(--rule)) solid var(--ac2)">
      <b style="font-size:23px">Noch nicht endgültig weg.</b>
      <div style="font-size:17px;line-height:1.35;margin-top:5px">In „Zuletzt gelöscht“ bleiben die Bilder bis zu 30 Tage wiederherstellbar. Erst nach dem endgültigen Löschen kann der belegte Platz vollständig frei werden.</div>
    </div>
    <div style="margin-top:19px;font-size:18px;font-weight:600;color:var(--ac2)">So findest du „Zuletzt gelöscht“ ↓</div>
    <div style="font-size:16px;color:var(--sub);margin-top:5px;line-height:1.3">Fotos öffnen → „Zuletzt gelöscht“ → entsperren → auswählen → endgültig löschen.</div>
  </div>
  <div style="position:absolute;bottom:91px;left:22px;right:22px">
    <div style="padding:14px 16px;background:var(--ac2);color:var(--onac);font-size:20px;font-weight:600;display:flex;justify-content:space-between;border-radius:var(--radius)">
      <span>Zurück zur Lichtung</span><span>→</span>
    </div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <b style="color:var(--ac)">Lichtung</b><span>Abgelaufen</span><b>[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 5-b Bilanz – Monatsbuch: Die Löschung wird als einzelner Vorgang in einer monatlichen Zu- und Abgangsrechnung dargestellt, nicht als isolierter Reinigungserfolg.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:28px">Dezemberbilanz</b>
      <span style="font:500 13px var(--font-num)">01.–14.12.</span>
    </div>
    <div style="margin-top:24px;font:600 12px var(--font-num);color:var(--ok)">GERADE ENTFERNT</div>
    <div style="display:flex;align-items:baseline;gap:13px;margin-top:3px">
      <b style="font:700 65px var(--font-num);letter-spacing:-4px">12 MB</b>
    </div>
    <div style="font-size:20px;font-weight:600">3 abgelaufene Screenshots</div>
    <div style="font-size:16px;color:var(--sub);margin-top:5px">Von iOS zum Löschen übernommen.</div>
    <div style="margin-top:25px;padding:17px 0 18px;border-block:var(--rule) solid var(--ink)">
      <div style="font-size:23px;font-weight:600">Diesen Monat</div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:15px">
        <span style="font-size:17px">Neu in der Mediathek</span>
        <b style="font:600 19px var(--font-num)">640 MB</b>
      </div>
      <div style="height:20px;background:var(--line);margin-top:7px"></div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:17px">
        <span style="font-size:17px">Mit Lichtung entfernt</span>
        <b style="font:600 19px var(--font-num);color:var(--ac2)">212 MB</b>
      </div>
      <div style="height:20px;background:var(--hair);margin-top:7px">
        <div style="height:100%;width:33.125%;background:var(--ac2)"></div>
      </div>
      <div style="margin-top:11px;font-size:15px;line-height:1.3;color:var(--sub)">Die 12 MB von gerade eben sind enthalten. Verglichen werden Dateigrößen, nicht der freie Gerätespeicher.</div>
    </div>
    <div style="margin-top:20px;padding:15px 16px;background:var(--tint)">
      <span style="font:600 13px var(--font-num);color:var(--ac2)">BIS ZU 30 TAGE</span>
      <div style="margin-top:4px;font-size:22px;font-weight:600">„Zuletzt gelöscht“</div>
      <div style="margin-top:6px;font-size:17px;line-height:1.3">Dort kannst du die Bilder wiederherstellen. Für eine frühere endgültige Freigabe musst du sie dort löschen.</div>
      <div style="margin-top:10px;font-size:17px;font-weight:600;color:var(--ac2)">Anleitung für die Fotos-App ›</div>
    </div>
  </div>
  <div style="position:absolute;bottom:92px;left:22px;right:22px;display:flex;justify-content:space-between;align-items:center">
    <span style="font-size:17px;color:var(--ac2)">Monatsverlauf ›</span>
    <div style="font-size:19px;font-weight:600;background:var(--ink);color:var(--card);padding:14px 26px;border-radius:var(--radius)">Fertig</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <b style="color:var(--ac)">Lichtung</b><span>Abgelaufen</span><b>[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 6-a Große Videos – Gewichtsprobe: Jedes Video erhält eine proportional lange Größenmessung und eine getrennte Vorschauaktion statt einer bloßen Medienkachel mit Dateigröße.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:31px">‹ Große Videos</b>
      <span style="font:600 17px var(--font-num)">1.560 MB</span>
    </div>
    <div style="font-size:17px;color:var(--sub);line-height:1.3;margin-top:8px">Drei große Dateien. Keine ist automatisch zum Löschen ausgewählt.</div>
    <div style="margin-top:21px;display:flex;justify-content:space-between;border-bottom:var(--rule) solid var(--ink);padding-bottom:9px">
      <b style="font-size:17px">Größte zuerst ↓</b>
      <span style="font:500 12px var(--font-num);color:var(--sub)">MASSSTAB 920 MB</span>
    </div>
    <div style="padding:17px 0 15px;border-bottom:var(--rule) solid var(--line)">
      <div style="display:flex;gap:13px">
        <div style="width:115px;height:77px;background:var(--tint);position:relative">
          <div style="position:absolute;inset:12px 24px;background:var(--line)"></div>
          <span style="position:absolute;bottom:5px;left:5px;background:var(--ink);color:var(--card);padding:3px 5px;font:500 13px var(--font-num)">08:42</span>
        </div>
        <div style="flex:1">
          <b style="font:600 25px var(--font-num)">920 MB</b>
          <div style="font-size:17px">22.11. · 18:42 Uhr</div>
          <div style="font-size:15px;color:var(--sub)">Längstes Video der Liste</div>
        </div>
      </div>
      <div style="height:10px;background:var(--ac2);margin-top:12px"></div>
      <div style="display:flex;justify-content:space-between;margin-top:10px;font-size:17px">
        <span style="color:var(--ac2)">Vorschau ansehen ›</span><b style="color:var(--ac)">[×] Markiert</b>
      </div>
    </div>
    <div style="padding:15px 0;border-bottom:var(--rule) solid var(--line)">
      <div style="display:flex;gap:13px">
        <div style="width:115px;height:77px;background:var(--line);position:relative">
          <div style="position:absolute;inset:16px 21px;background:var(--tint)"></div>
          <span style="position:absolute;bottom:5px;left:5px;background:var(--ink);color:var(--card);padding:3px 5px;font:500 13px var(--font-num)">04:16</span>
        </div>
        <div style="flex:1">
          <b style="font:600 25px var(--font-num)">440 MB</b>
          <div style="font-size:17px">17.10. · 12:03 Uhr</div>
          <div style="font-size:15px;color:var(--sub)">Zweitgrößte Datei</div>
        </div>
      </div>
      <div style="height:10px;background:var(--hair);margin-top:12px"><div style="height:100%;width:47.83%;background:var(--ac2)"></div></div>
      <div style="display:flex;justify-content:space-between;margin-top:10px;font-size:17px">
        <span style="color:var(--ac2)">Vorschau ansehen ›</span><b>[ ] Markieren</b>
      </div>
    </div>
    <div style="padding:15px 0">
      <div style="display:flex;gap:13px">
        <div style="width:115px;height:77px;background:var(--tint);position:relative">
          <div style="position:absolute;inset:8px 33px;background:var(--line)"></div>
          <span style="position:absolute;bottom:5px;left:5px;background:var(--ink);color:var(--card);padding:3px 5px;font:500 13px var(--font-num)">00:59</span>
        </div>
        <div style="flex:1">
          <b style="font:600 25px var(--font-num)">200 MB</b>
          <div style="font-size:17px">04.09. · 09:17 Uhr</div>
          <div style="font-size:15px;color:var(--sub)">200 MB für 59 Sekunden</div>
        </div>
      </div>
      <div style="height:10px;background:var(--hair);margin-top:12px"><div style="height:100%;width:21.74%;background:var(--ac2)"></div></div>
      <div style="display:flex;justify-content:space-between;margin-top:10px;font-size:17px">
        <span style="color:var(--ac2)">Vorschau ansehen ›</span><b>[ ] Markieren</b>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:91px;left:21px;right:21px;display:flex;justify-content:space-between;align-items:center;border-top:var(--rule) solid var(--ink);padding-top:13px">
    <div><b style="font:600 21px var(--font-num)">920 MB</b><div style="font-size:15px">1 Video ausgewählt</div></div>
    <div style="padding:14px 20px;background:var(--ac);color:var(--onac);font-size:19px;font-weight:600;border-radius:var(--radius)">Video löschen</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <b style="color:var(--ac)">Lichtung</b><span>Abgelaufen</span><b>[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 6-b Große Videos – Schnittplatz: Das größte Video erhält einen eigenen Sichtungsplatz mit Abspielbereich, während die übrigen Dateien in einem kompakten Größenindex folgen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 21px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <b style="font-size:31px">‹ Große Videos</b>
      <span style="font:500 14px var(--font-num)">01 / 03</span>
    </div>
    <div style="font-size:17px;color:var(--sub);margin-top:5px">Nach Dateigröße · zusammen 1.560 MB</div>
  </div>
  <div style="background:var(--ink);margin-top:18px;padding:14px 21px 16px">
    <div style="height:181px;position:relative;background:var(--tint)">
      <div style="position:absolute;inset:16px 58px;background:var(--line)"></div>
      <div style="position:absolute;left:14px;bottom:15px;background:var(--card);padding:8px 12px;font-size:17px;font-weight:600;color:var(--ink)">Vorschau abspielen</div>
      <div style="position:absolute;right:10px;top:10px;background:var(--ink);padding:5px 8px;font:600 14px var(--font-num);color:var(--card)">08:42</div>
    </div>
    <div style="display:flex;gap:12px;margin-top:13px;align-items:center;font:500 12px var(--font-num);color:var(--card)">
      <span>00:00</span><div style="height:4px;flex:1;background:var(--line)"></div><span>08:42</span>
    </div>
  </div>
  <div style="padding:14px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 37px var(--font-num);letter-spacing:-2px">920 MB</b>
      <div style="font-size:16px;text-align:right">22. November 2026<br>18:42 Uhr</div>
    </div>
    <div style="margin-top:5px;font-size:17px;color:var(--sub)">Größtes der drei Videos. Vor dem Löschen ansehen.</div>
    <div style="margin-top:13px;padding:12px 14px;display:flex;justify-content:space-between;align-items:center;border:var(--rule) solid var(--ac);font-size:18px;color:var(--ac);font-weight:600">
      <span>Dieses Video vormerken</span><span>[ ]</span>
    </div>
    <div style="margin-top:22px;font:500 12px var(--font-num);color:var(--sub)">WEITERE VIDEOS · GRÖSSTE ZUERST</div>
    <div style="display:flex;align-items:center;gap:12px;border-block:var(--rule) solid var(--line);padding:10px 0;margin-top:8px">
      <div style="width:78px;height:51px;background:var(--line);display:flex;align-items:flex-end">
        <span style="font:500 12px var(--font-num);padding:3px;background:var(--ink);color:var(--card)">04:16</span>
      </div>
      <div style="flex:1"><b style="font:600 18px var(--font-num)">440 MB</b><div style="font-size:15px;color:var(--sub)">17.10. · 12:03 Uhr</div></div>
      <b style="font-size:18px;color:var(--ac2)">Ansehen ›</b>
    </div>
    <div style="display:flex;align-items:center;gap:12px;border-bottom:var(--rule) solid var(--line);padding:10px 0">
      <div style="width:78px;height:51px;background:var(--tint);display:flex;align-items:flex-end">
        <span style="font:500 12px var(--font-num);padding:3px;background:var(--ink);color:var(--card)">00:59</span>
      </div>
      <div style="flex:1"><b style="font:600 18px var(--font-num)">200 MB</b><div style="font-size:15px;color:var(--sub)">04.09. · 09:17 Uhr</div></div>
      <b style="font-size:18px;color:var(--ac2)">Ansehen ›</b>
    </div>
  </div>
  <div style="position:absolute;bottom:94px;left:21px;right:21px;display:flex;justify-content:space-between;align-items:center">
    <span style="font-size:16px;color:var(--sub)">Noch nichts ausgewählt.</span>
    <b style="font-size:18px;color:var(--ac2)">Nächstes Video →</b>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <b style="color:var(--ac)">Lichtung</b><span>Abgelaufen</span><b>[Durchgang]</b><span>Serien</span><span>Ich</span>
  </nav>
</div>
```

### 7-a Ich – Offene Preisliste: Die kostenlose Leistung und das verbleibende Kontingent stehen vor zwei direkt vergleichbaren Kaufmöglichkeiten, die erst im freiwillig geöffneten Profil erscheinen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:34px">Ich</b>
      <span style="font-size:16px;color:var(--ac2)">Käufe wiederherstellen</span>
    </div>
    <div style="margin-top:14px;padding:13px 15px;background:var(--tint);border-left:calc(4 * var(--rule)) solid var(--ac2)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Kostenlos</b>
        <b style="font:600 16px var(--font-num)">36 / 150</b>
      </div>
      <div style="height:6px;background:var(--card);margin-top:9px"><div style="height:100%;width:24%;background:var(--ac2)"></div></div>
      <div style="font-size:16px;margin-top:7px">Noch 114 Fotos im Dezember gratis löschen.</div>
    </div>
    <div style="margin-top:11px;font-size:17px;line-height:1.3">Durchsicht, Megabyte und Begründungen bleiben immer gratis.</div>
    <div style="margin-top:18px;display:flex;align-items:baseline;justify-content:space-between">
      <b style="font-size:26px">Lichtung Voll</b>
      <span style="font-size:16px;color:var(--sub)">Kein Wochenabo</span>
    </div>
    <div style="font-size:17px;margin-top:3px">Ohne monatliche Löschgrenze.</div>
    <div style="margin-top:12px;padding:13px 0;border-block:var(--rule) solid var(--ink)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Einmalkauf</b>
        <b style="font:600 23px var(--font-num)">34,99 €</b>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;margin-top:8px">
        <span style="font-size:16px;color:var(--sub)">Einmal bezahlen.<br>Keine Verlängerung.</span>
        <div style="background:var(--ac);color:var(--onac);padding:12px 16px;font-weight:600;font-size:17px;border-radius:var(--radius)">Einmalig kaufen</div>
      </div>
    </div>
    <div style="padding:13px 0;border-bottom:var(--rule) solid var(--ink)">
      <div style="display:flex;justify-content:space-between;align-items:baseline">
        <b style="font-size:21px">Jahresabo</b>
        <b style="font:600 21px var(--font-num)">19,99 €/Jahr</b>
      </div>
      <div style="font-size:16px;margin-top:5px;line-height:1.25">7 Tage gratis bei Berechtigung. Danach automatische Verlängerung für 19,99 € pro Jahr, bis du kündigst.</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:9px">
        <span style="font-size:15px;color:var(--ac2)">Erinnerung einstellen ›</span>
        <div style="border:var(--rule) solid var(--ac);color:var(--ac);padding:11px 15px;font-weight:600;font-size:17px;border-radius:var(--radius)">7 Tage testen</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;margin-top:13px;font-size:15px;color:var(--ac2)">
      <span>Abo verwalten</span><span>Datenschutz</span><span>Nutzungsbedingungen</span>
    </div>
    <div style="margin-top:18px;display:flex;justify-content:space-between;padding-bottom:11px;border-bottom:var(--rule) solid var(--line);font-size:18px">
      <b>Sprache</b><span style="color:var(--ac2)">Deutsch · 8 Sprachen ›</span>
    </div>
    <div style="margin-top:11px;font-size:16px;line-height:1.25"><b>Auf diesem iPhone.</b> Lichtung versendet keine Fotos. Kein Konto, kein Tracking.</div>
    <div style="margin-top:10px;font-weight:600;color:var(--ac2);font-size:17px">Kostenlos weitermachen →</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <span>Lichtung</span><span>Abgelaufen</span><b>[Durchgang]</b><span>Serien</span><b style="color:var(--ac)">Ich</b>
  </nav>
</div>
```

### 7-b Ich – Vertragsvergleich: Eine sachliche Gegenüberstellung von Gratisnutzung, Jahresabo und Einmalkauf ersetzt den sofortigen, auf einen einzigen Abschluss ausgerichteten Bezahldialog.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:51px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font-size:32px">Ich</b>
      <span style="font-size:17px;color:var(--ac2)">Zurück zur Lichtung →</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:14px;padding:11px 0;border-block:var(--rule) solid var(--line);font-size:18px">
      <b>Sprache</b><span style="color:var(--ac2)">Deutsch ›</span>
    </div>
    <div style="font:500 13px var(--font-num);color:var(--sub);margin-top:8px">DE · EN · FR · ES · IT · PT · NL · PL</div>
    <div style="margin-top:13px;font-size:17px;line-height:1.3"><b>Deine Bilder bleiben privat.</b> Lichtung verarbeitet sie auf dem iPhone. Kein Konto, keine Analyse-Dienste.</div>
    <div style="margin-top:21px;background:var(--ink);color:var(--card);padding:15px 16px">
      <div style="font:500 12px var(--font-num);color:var(--tint)">DEIN AKTUELLER TARIF</div>
      <div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:5px">
        <b style="font-size:24px">Gratis</b><b style="font:600 23px var(--font-num)">0 €</b>
      </div>
      <div style="margin-top:6px;font-size:16px;line-height:1.3">Unbegrenzt durchsehen und vergleichen.<br>150 Fotos monatlich löschen · noch 114 übrig.</div>
    </div>
    <div style="margin-top:18px">
      <b style="font-size:25px">Lichtung Voll</b>
      <div style="font-size:17px;margin-top:3px">Unbegrenzt löschen. Zwei Wege, kein Wochenabo.</div>
    </div>
    <div style="margin-top:13px;border-block:var(--rule) solid var(--ink);display:flex">
      <div style="width:50%;box-sizing:border-box;padding:13px 12px 14px 0;border-right:var(--rule) solid var(--line)">
        <b style="font-size:19px">Pro Jahr</b>
        <div style="font:600 23px var(--font-num);margin-top:5px">19,99 €</div>
        <div style="font-size:16px;line-height:1.25;margin-top:6px;min-height:63px">7 Tage gratis, falls berechtigt. Dann jährlich.</div>
        <div style="margin-top:10px;padding:12px 5px;border:var(--rule) solid var(--ac);color:var(--ac);font-weight:600;text-align:center;font-size:17px;border-radius:var(--radius)">Abo testen</div>
      </div>
      <div style="width:50%;box-sizing:border-box;padding:13px 0 14px 13px">
        <b style="font-size:19px">Einmalig</b>
        <div style="font:600 23px var(--font-num);margin-top:5px">34,99 €</div>
        <div style="font-size:16px;line-height:1.25;margin-top:6px;min-height:63px">Keine automatische Verlängerung.</div>
        <div style="margin-top:10px;padding:12px 5px;border:var(--rule) solid var(--ac);color:var(--ac);font-weight:600;text-align:center;font-size:17px;border-radius:var(--radius)">Einmal kaufen</div>
      </div>
    </div>
    <div style="font-size:15px;line-height:1.3;margin-top:11px;color:var(--sub)">Das Abo verlängert sich automatisch für 19,99 € jährlich, bis du es in den Apple-Abos kündigst.</div>
    <div style="display:flex;justify-content:space-between;font-size:16px;color:var(--ac2);margin-top:12px"><span>Erinnerung vor Ablauf ›</span><span>Käufe wiederherstellen</span></div>
    <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--ac2);margin-top:13px"><span>Datenschutz</span><span>Nutzungsbedingungen</span><span>Abos</span></div>
    <div style="padding:12px 0;margin-top:13px;border-top:var(--rule) solid var(--line);font-weight:600;font-size:18px;color:var(--ac2)">Bei Gratis bleiben →</div>
  </div>
  <nav style="position:absolute;inset:auto 0 0;display:flex;justify-content:space-evenly;align-items:baseline;padding:16px 0 34px;border-top:var(--rule) solid var(--ink);background:var(--card);font-size:16px">
    <span>Lichtung</span><span>Abgelaufen</span><b>[Durchgang]</b><span>Serien</span><b style="color:var(--ac)">Ich</b>
  </nav>
</div>
```

## 3. Empfehlung je Bildschirm

### Bewertungsgrundlage A–F

Im Auftrag stehen die Gewichtungen, aber keine ausdrücklichen Definitionen für A–F. Ich verwende deshalb die sechs genannten Aufbaupunkte in ihrer vorgegebenen Reihenfolge. Das ist eine **offengelegte Bewertungsannahme**, keine Behauptung über ein vorhandenes internes Bewertungsraster.

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Hauptelement | 25 % | Ist die wichtigste Information sofort sichtbar, verständlich und eigenständig gestaltet? |
| B – Anordnung | 20 % | Ist die Reihenfolge für die tatsächliche Aufgabe sinnvoll und unterscheidbar? |
| C – Diagrammart | 15 % | Passt die visuelle Darstellung zu den Daten beziehungsweise zur Entscheidung? |
| D – Lage/Form der Hauptknöpfe | 10 % | Sind Handlungen erreichbar, eindeutig und gegen Fehlbedienung abgesichert? |
| E – Gruppierung | 20 % | Werden zusammengehörige Informationen und Gründe sinnvoll verbunden? |
| F – Bildschirmaufteilung | 10 % | Funktioniert die Flächenverteilung einschließlich Navigation und längerer Texte? |

Bewertet wird auf einer Skala von 0 bis 10. Bei Bildschirmen ohne sinnvollen Einsatz eines klassischen Diagramms bewertet C die alternative Informationsdarstellung – beispielsweise Kontaktbogen oder Belegchronik. Ein unnötiges Diagramm würde die Bewertung verschlechtern.

**Alle folgenden Punktzahlen sind meine Entwurfsschätzungen.** Keine Nutzertestergebnisse, keine gemessenen Conversion-Raten, keine vorgetäuschte empirische Genauigkeit.

### 3.1 Gesamtwertung der 14 Varianten

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet / 10 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Lichtung | **a – Messfahne** | 9 | 9 | 10 | 8 | 9 | 9 | **9,05** |
| | b – Speicherlot | 9 | 8 | 7 | 8 | 8 | 7 | 8,00 |
| 2 Abgelaufen | **a – Belegprüfung** | 9 | 9 | 9 | 8 | 10 | 8 | **9,00** |
| | b – Zeitkante | 8 | 9 | 9 | 9 | 8 | 7 | 8,35 |
| 3 Serie | **a – Kontaktabzug** | 10 | 9 | 9 | 8 | 8 | 9 | **8,95** |
| | b – Bildprotokoll | 7 | 8 | 8 | 8 | 10 | 7 | 8,05 |
| 4 Durchgang | **a – Monatsabzug** | 9 | 9 | 9 | 10 | 9 | 9 | **9,10** |
| | b – Filmtransport | 9 | 8 | 9 | 8 | 8 | 8 | 8,40 |
| 5 Bilanz | **a – Löschbeleg** | 10 | 9 | 9 | 9 | 10 | 9 | **9,45** |
| | b – Monatsbuch | 8 | 8 | 9 | 9 | 8 | 8 | 8,25 |
| 6 Große Videos | **a – Gewichtsprobe** | 9 | 9 | 10 | 8 | 9 | 8 | **8,95** |
| | b – Schnittplatz | 9 | 8 | 7 | 9 | 8 | 8 | 8,20 |
| 7 Ich + Bezahlseite | **a – Offene Preisliste** | 9 | 9 | 8 | 9 | 9 | 8 | **8,75** |
| | b – Vertragsvergleich | 9 | 8 | 9 | 8 | 9 | 6 | 8,40 |

Dass siebenmal **a** gewinnt, ist kein Grund, künstlich eine b-Variante aufzuwerten. Die b-Entwürfe untersuchen jeweils die radikalere Alternative; die a-Entwürfe priorisieren die unmittelbare Kernaufgabe. Mehrere b-Entwürfe sind allerdings als Folgezustände wertvoll.

### 3.2 Einzelbegründung nach A–F

#### 1. Lichtung – Empfehlung: a · Messfahne

| Kriterium | Urteil |
|---|---|
| **A · 25 %** | Die 2.480 MB beantworten die Einstiegsfrage unmittelbar. Das Speicherlot konkurriert stärker mit dieser Hauptinformation. |
| **B · 20 %** | Erst Gesamtpotenzial, dann der besondere Fund, anschließend die Größenrangfolge. Die Ausnahme „Abgelaufen zuerst“ ist absichtlich und nachvollziehbar. |
| **C · 15 %** | Vier Streifen mit gemeinsamer Ausgangslinie sind leichter vergleichbar als Segmente eines vertikalen Stapels. |
| **D · 10 %** | „Prüfen“ statt „Jetzt reinigen“. Erst wird der Grund gezeigt, dann entschieden. Die gesamte Fundfläche sollte antippbar sein. |
| **E · 20 %** | Der besondere Nutzen wird nicht zwischen Videos und Duplikaten begraben. Das ist für die Positionierung entscheidend. |
| **F · 10 %** | Die volle Breite bleibt für Übersetzungen verfügbar. Keine schmale zweite Spalte durch das Speicherlot. |

**Strenges Urteil:** Die Startseite darf keine bloße Neuverkleidung von Cleanup werden. Wenn bei einem kurzen Blick nur „große MB-Zahl und Kategorien“ hängen bleibt, ist die Produktidee nicht angekommen. Der konkrete Ablaufgrund muss deshalb sichtbar bleiben, auch wenn der Fund lediglich 4 MB groß ist.

**Übernahme aus b:** Den konkreten Beleg „Bordkarte VIE→BER“ zusätzlich zum Prüfvermerk in a aufnehmen.

#### 2. Abgelaufen – Empfehlung: a · Belegprüfung

| Kriterium | Urteil |
|---|---|
| **A · 25 %** | Belegart und erkannter Inhalt stehen im Vordergrund. Nutzer suchen ihren Screenshot, nicht primär einen Zeitachsenpunkt. |
| **B · 20 %** | Erkennen → Grund lesen → auswählen. Das ist die richtige Reihenfolge für sensible persönliche Inhalte. |
| **C · 15 %** | Vermerke wie „SEIT 41 TAGEN“ liefern eine nützliche zweite Informationsebene, ohne die Erkennung zu verschleiern. |
| **D · 10 %** | Zahl und Dateigröße im Löschknopf machen den Umfang verständlich. Auswahl und endgültige Handlung bleiben getrennt. |
| **E · 20 %** | Das Foto, das erkannte Datum und die konkrete Bedeutung des Datums bilden eine Einheit. Stärkster Vorteil gegenüber einer gewöhnlichen Screenshot-Liste. |
| **F · 10 %** | Mehr Breite für Belegnamen und Fristformulierungen als in b. Das hilft insbesondere bei französischen und polnischen Texten. |

**Wichtiger Widerspruch zum SOLL:** Ein vergangenes Datum allein beweist keinen Ablauf. Auf einer Rechnung, einer Garantie, einer dauerhaften Eintrittskarte oder einer Buchungsbestätigung können mehrere Daten vorkommen.

Die produktive Entscheidung muss mindestens folgende Fälle trennen:

| Erkennung | Zulässige Darstellung |
|---|---|
| Flugdatum eindeutig vergangen | „Flug vorbei“ |
| Explizite Abholfrist vergangen | „Abholfrist vorbei“ |
| Veranstaltungsdatum eindeutig vergangen | „Termin vorbei“ |
| Datum erkannt, Bedeutung unklar | „Datum vermutlich vergangen – prüfen“ |
| Nur Aufnahmedatum des Screenshots bekannt | Kein Ablaufvorschlag |
| Kein Datum erkannt | Nicht in „Abgelaufen“ aufnehmen |

Der Entwurf zeigt einen Zustand **nach manueller Markierung**. Abgelaufene Belege würde ich nicht standardmäßig vorauswählen.

#### 3. Serie – Empfehlung: a · Kontaktabzug

| Kriterium | Urteil |
|---|---|
| **A · 25 %** | Das empfohlene Foto ist tatsächlich groß genug, um die Empfehlung visuell zu hinterfragen. |
| **B · 20 %** | Zuerst das Bild, das bleibt; erst danach die sechs Löschkandidaten. Richtige psychologische Reihenfolge. |
| **C · 15 %** | Der Kontaktbogen ist eine dem Medium entsprechende Vergleichsdarstellung. Keine künstliche Qualitätsanzeige in Prozent. |
| **D · 10 %** | „Anderes Bild behalten“ und „Überspringen“ sind echte Alternativen zum Löschen. |
| **E · 20 %** | b ist bei Einzelgründen überlegen. a gewinnt insgesamt trotzdem, weil eine Serie in erster Linie visuell beurteilt werden muss. |
| **F · 10 %** | Die wichtigste Bildfläche erhält den größten Raum. Die Alternativen bleiben zugleich sichtbar. |

**Strenges Urteil:** „Bild 3 ist am besten“ ist als absolute Aussage zu selbstsicher. Für die Umsetzung würde ich den Text in **„Vorschlag: Bild 3 behalten“** ändern. Die App kann technische Merkmale bewerten, nicht den persönlichen Wert einer Aufnahme.

Außerdem gilt für die Vorauswahl:

- Das Behaltebild darf nie gleichzeitig Löschkandidat sein.
- Behaltebild wechseln muss die Auswahl nachvollziehbar aktualisieren.
- Unsichere Serien nicht automatisch bis auf ein Bild reduzieren.
- Ein bewusst als Favorit markiertes oder geschütztes Bild nicht stillschweigend vorauswählen.
- Bei mehreren Gesichtern muss der Grund präzisieren, auf welches beziehungsweise wie viele Gesichter er zutrifft.

**Übernahme aus b:** Das Bildprotokoll als aufklappbare Detailansicht „Alle Gründe“ verwenden. Dafür ist b ausgezeichnet.

#### 4. Durchgang – Empfehlung: a · Monatsabzug

| Kriterium | Urteil |
|---|---|
| **A · 25 %** | Das aktuelle Bild dominiert. Die Aufgabe bleibt ruhig und eindeutig. |
| **B · 20 %** | Monat → Fortschritt → Foto → Begründung → Entscheidung → Sammelauswahl. |
| **C · 15 %** | Ein einfacher linearer Fortschritt ist hier sachlich korrekt. 16 von 128 ergeben 12,5 %. |
| **D · 10 %** | Beschriftete Schaltflächen zusätzlich zum Wischen, Rückgängig und getrennte Sammelprüfung sind die beste Bedienkombination der Entwürfe. |
| **E · 20 %** | Laufende Einzelentscheidungen und spätere Löschung sind sichtbar voneinander getrennt. |
| **F · 10 %** | Kein Platzverlust durch angeschnittene Nachbarbilder. Breitere Darstellung für Hochformat-Screenshots. |

**Unbedingt beibehalten:** „Vormerken“, nicht unmittelbar „Löschen“. Der Nutzer muss nicht nach jedem Wischen befürchten, bereits endgültig gehandelt zu haben.

Der Monatsdurchgang darf zudem keinen künstlichen Abschlussdruck erzeugen. Fortschritt lokal speichern, jederzeit unterbrechen und beim nächsten Öffnen fortsetzen.

**Übernahme aus b:** Die Möglichkeit, unmittelbar in die zugehörige Serie zu wechseln.

#### 5. Bilanz – Empfehlung: a · Löschbeleg

| Kriterium | Urteil |
|---|---|
| **A · 25 %** | Die Zahl steht ausdrücklich für entfernte Dateien. Der semantische Unterschied zu „12 MB jetzt frei“ ist sichtbar. |
| **B · 20 %** | Erst bestätigen, was passiert ist. Danach erklären, was iOS noch aufbewahrt. |
| **C · 15 %** | Eine Rechnung mit Einzelposten ist hier besser als ein Diagramm. Sie lässt sich überprüfen. |
| **D · 10 %** | Rückkehr zur App statt eines aggressiven zweiten Löschaufrufs. Keine automatische endgültige Vernichtung. |
| **E · 20 %** | Der Zusammenhang zwischen den drei zuvor ausgewählten Screenshots und den 12 MB ist vollständig nachvollziehbar. |
| **F · 10 %** | Die Erklärung zu „Zuletzt gelöscht“ erhält ausreichend Raum und wird nicht ins Kleingedruckte verdrängt. |

**Das ist der stärkste eigenständige Bildschirm des gesamten Entwurfs.** Nicht weil er spektakulär wirkt, sondern weil er ein Versprechen nachprüfbar einlöst.

Ich würde allerdings „Jetzt tatsächlich frei – Nicht gemessen“ nur verwenden, solange tatsächlich keine belastbare Messung existiert. Keinesfalls eine errechnete Differenz als Gerätemessung verkaufen.

**b nicht verwerfen:** Das Monatsbuch gehört als eigene Verlaufsansicht ins Profil. Dort erfüllt es V3 wesentlich besser als unmittelbar nach einer einzelnen Löschung.

#### 6. Große Videos – Empfehlung: a · Gewichtsprobe

| Kriterium | Urteil |
|---|---|
| **A · 25 %** | Die Größe ist der Grund, warum sich der Nutzer in diesem Bereich befindet. Sie muss das Hauptelement sein. |
| **B · 20 %** | Absteigende Dateigröße ohne versteckte Sortierung oder zusätzliche Ebene. |
| **C · 15 %** | Die Messstreifen zeigen unmittelbar, dass 920 MB ungefähr doppelt so viel wie 440 MB sind. |
| **D · 10 %** | „Vorschau ansehen“ muss unabhängig von „Markieren“ funktionieren. Keine Vorauswahl großer Videos. |
| **E · 20 %** | Thumbnail, Dateigröße, Aufnahmezeit und Länge stehen unmittelbar zusammen. |
| **F · 10 %** | Alle drei Kandidaten sind vergleichbar. b verwendet zu viel Fläche für die erste Sichtung. |

**Strenges Urteil:** Die Bezeichnung „zweitgrößte Datei“ ist korrekt, aber kein besonders wertvoller Grund. Es ist auch kein Grund dafür, das Video zu löschen. Lichtung sollte hier offen sagen: **„Wegen der Dateigröße angezeigt“**, nicht so tun, als hätte sie den persönlichen Nutzen des Videos beurteilt.

Die erste Darstellung darf nicht „automatisch ausgewählt“ suggerieren. Das gezeigte markierte Video ist ein Zustand nach Nutzerauswahl.

**Übernahme aus b:** Den Schnittplatz als Vorschau nach Antippen eines Videos öffnen. Das ist die richtige zweite Ebene.

#### 7. Ich + Bezahlseite – Empfehlung: a · Offene Preisliste

| Kriterium | Urteil |
|---|---|
| **A · 25 %** | Das bestehende kostenlose Kontingent steht vor dem Kaufangebot. Das stützt das Vertrauensversprechen. |
| **B · 20 %** | Erst kostenlose Leistung, dann Leistungsunterschied, anschließend Preis und Vertragsform. |
| **C · 15 %** | Der Kontingentstreifen visualisiert tatsächliche Nutzung. b gewinnt beim reinen Preisvergleich, verliert aber an anderer Stelle. |
| **D · 10 %** | Je Vertragsform ein eindeutig beschrifteter Knopf. Kein versteckter Wechsel zwischen Laufzeiten. |
| **E · 20 %** | Preis, Zahlungsrhythmus und Verlängerung stehen jeweils zusammen. |
| **F · 10 %** | Die vertikale Preisliste lässt langen Übersetzungen mehr Platz als die zwei schmalen Spalten von b. |

**Meine Empfehlung für die tatsächlich umgesetzte Fassung:** a als Grundlage, aber die beiden Kaufknöpfe optisch gleichwertig gestalten. Der ausgefüllte Einmalkaufknopf im Entwurf ist bewusst ein Test der Einmalkaufpriorisierung, keine bereits begründete Geschäftsentscheidung.

Das Profil darf vertikal scrollen. Das künstliche Zusammenpressen von Datenschutz, Vertragsbedingungen, Sprachauswahl und Tarifwahl auf eine einzige Bildschirmhöhe wäre ein Fehler.

### 3.3 Abgrenzungsprüfung gegenüber dem beschriebenen Marktführer

Die Buchstaben entsprechen den sechs Aufbaupunkten. Ich zähle nur Unterschiede, die sich aus dem jeweiligen Entwurf sinnvoll begründen lassen, nicht jede Farb- oder Schriftänderung.

| Variante | Eigenständige Aufbaupunkte | Anzahl | Tragender Unterschied |
|---|---|---:|---|
| 1a | A, B, C, E, F | 5 | Messfahne, Ablaufbeleg, maßstäbliche Rangfolge |
| 1b | A, B, C, E, F | 5 | Speicherlot und konkreter Beleg als Einstieg |
| 2a | A, B, C, E | 4 | Belegprüfung statt primärer Fotoauswahl |
| 2b | A, B, C, D, E, F | 6 | Zeitkante mit Einzelentscheidungen |
| 3a | A, B, C, D, E, F | 6 | Behaltebild als hierarchischer Mittelpunkt |
| 3b | A, B, C, D, E | 5 | Vergleichsprotokoll mit Begründung je Foto |
| 4a | A, B, C, D, E, F | 6 | Einzelbild, Monatsfortschritt, getrennte Sammelprüfung |
| 4b | A, B, C, D, E, F | 6 | Filmtransport und sichtbare Bildfolge |
| 5a | A, B, C, D, E | 5 | Löschbeleg statt Speichererfolgsanzeige |
| 5b | A, B, C, E, F | 5 | Monatliche Zu- und Abgangsrechnung |
| 6a | A, C, D, E | 4 | Größenmessung und getrennte Vorschau |
| 6b | A, B, C, D, E, F | 6 | Sichtungsplatz mit nachgeordnetem Index |
| 7a | A, B, D, E, F | 5 | Kostenkontingent und freiwillige vertikale Preisliste |
| 7b | A, B, C, D, E, F | 6 | Vertragsvergleich im Profil |

**Ergebnis: Alle 14 Entwürfe erfüllen die geforderte Mindestabweichung nach meiner konzeptionellen Einschätzung.** Sicher beweisen lässt sich das ohne reale Vergleichsbilder nicht. Besonders für Durchgang, Bilanz und Videoansicht ist die Beschreibung des Wettbewerbers zu lückenhaft, um eine belastbare visuelle Freigabe auszusprechen.

### 3.4 Freigabevorbehalte zur empfohlenen Kombination

Diese Punkte beeinflussen direkt, ob ich die gewählten Bildschirme für eine Umsetzung freigeben würde.

| Priorität | Gegenstand | Urteil |
|---|---|---|
| **P0** | Echte Megabyte | **Gedächtnis/technisch zu prüfen:** `PHAssetResource` bedeutet nicht automatisch, dass eine zuverlässige öffentliche Dateigrößenabfrage für sämtliche Ressourcentypen verfügbar ist. Keine Lösung auf Basis eines undokumentierten `fileSize`-KVC-Zugriffs einplanen. Öffentliche APIs, lokal verfügbare Ressourcendaten und Kosten der Ermittlung vorab prototypisieren. |
| **P0** | Größenberechnung | **Sicher:** Kategorien können sich überschneiden. Ein abgelaufener Screenshot kann zugleich Duplikat und alter Screenshot sein. Vor der Summierung eindeutige Assets beziehungsweise relevante Ressourcen bestimmen. Sonst ist die große Startzahl falsch. |
| **P0** | Datenschutzversprechen | **Sicher:** „Nichts verlässt das iPhone“ ist als globale Aussage zu weitgehend, unter anderem wegen möglicher iCloud-Synchronisation und Kaufabwicklung. Belastbarer: „Lichtung verarbeitet deine Fotos auf dem Gerät und lädt sie nicht auf eigene Server hoch.“ |
| **P0** | Ablaufqualität | **Sicher:** 20 Testbilder mit 80 % richtigen Ergebnissen sind keine ausreichende Vertrauensfreigabe. Vier falsche Ergebnisse wären mit dem genannten Testziel vereinbar. Falsch positive Ablaufvorschläge und übersehene Treffer getrennt bewerten; mehrsprachige Negativbeispiele einbeziehen. |
| **P0** | Löschen mit vier Tipps | **Entwurfsziel:** Start → Abgelaufen → einen Beleg markieren → Löschen → iOS bestätigen entspricht vier Tipps nach dem Start. Keine zusätzliche eigene Bestätigungsseite für diesen einfachen Fall. Der tatsächliche iOS-Ablauf muss auf Geräten geprüft werden. |
| **P0** | Abo-Vertragsdaten | **Gedächtnis – Apple:** Preise, Währung und Angebotsberechtigung aus StoreKit übernehmen. Bei fehlender Testberechtigung darf der Knopf nicht „7 Tage testen“ versprechen. Automatische Verlängerung, Laufzeit, Wiederherstellung, Datenschutz und Nutzungsbedingungen müssen zugänglich bleiben. |
| **P1** | Erinnerung vor Testende | **Sicher:** Eine lokale Benachrichtigung kann ohne Berechtigung nicht zuverlässig zugestellt werden. Keine garantierte Erinnerung versprechen. Deshalb „Erinnerung einstellen“ statt „Wir erinnern dich sicher“. |
| **P1** | Freikontingent | **Offen im SOLL:** Es ist nicht definiert, wie Videos gegen die 150 Gratisbilder zählen. Vor Produktumsetzung verbindlich festlegen und auf der Preisansicht erklären. Keine überraschende Videosperre. |
| **P1** | Übersetzungen und Bedienung | **Entwurfsprüfung ausstehend:** Statische HTML-Blöcke sind kein Nachweis für Dynamic Type, VoiceOver, ausreichende Trefferflächen, alle acht Sprachen oder tatsächliche Textumbrüche. Besonders 2a, 3a und 7a auf Geräten prüfen. |
| **P1** | App-Store-Abgrenzung | **Gedächtnis – Apple:** Eine andere Bildschirmaufteilung allein beseitigt kein Risiko unter 4.3. Die eigenständige Funktion muss funktionieren und für die Prüfung reproduzierbar sein. Die pauschale Zuordnung sämtlicher Angsttexte zu 2.3.1 würde ich ohne aktuellen Richtlinienabgleich ebenfalls nicht übernehmen. |
| **P1** | Monatsbilanz | **Sicher:** „Neu hinzugekommen“ erfordert eine sauber definierte Vergleichsbasis. Bei eingeschränktem Fotozugriff oder später erweiterten Berechtigungen nicht so tun, als sei eine vollständige Mediatheksbilanz bekannt. |

### 3.5 Preis- und Vertrauensurteil zu Bildschirm 7

**Die Bezahlseite ist gestalterisch brauchbar. Das Geschäftsmodell ist noch nicht validiert.**

Die rechnerische Gegenüberstellung ist eindeutig, sofern die genannten Preise unverändert bleiben:

| Kaufentscheidung | Zahlung |
|---|---:|
| Ein Jahreszeitraum | 19,99 € |
| Zwei bezahlte Jahreszeiträume | 39,98 € |
| Einmalkauf | 34,99 € |
| Preisvorteil des Einmalkaufs gegenüber zwei Jahreszahlungen | 4,99 € |

Der Einmalkauf kostet ungefähr das **1,75-Fache** eines Jahresabos. Für einen abomisstrauischen Nutzer mit wiederkehrendem Bedarf ist er bereits vor der zweiten Jahreszahlung attraktiv.

Das ist kundenfreundlich, aber wirtschaftlich nicht automatisch klug.

- **150 kostenlose Bilder pro Monat** könnten für regelmäßige Nutzer bereits ausreichen. Dann monetarisiert die App hauptsächlich den ersten großen Aufräumvorgang.
- **Sieben kostenlose Testtage zusätzlich zum großzügigen Freikontingent** ermöglichen unter Umständen eine nahezu vollständige einmalige Problemlösung ohne Zahlung.
- **Ein Jahresabo braucht wiederkehrenden Nutzen.** Monatsdurchgang, neue Ablaufbelege, nachvollziehbare Verlaufsdaten und optionale Erinnerungen müssen diesen Nutzen tatsächlich liefern.
- Die im SOLL genannten Marktumsätze und Bewertungsanteile sind ohne zugängliche Quellen für mich keine belastbare Grundlage zur Preisfreigabe.

Ich würde die vorgegebenen Preise für den ersten Test beibehalten, aber ausdrücklich **gegen einen Test ohne zusätzliche Gratis-Testwoche** stellen. Das kostenlose Durchsehen, die Begründungen und das Freikontingent bleiben in beiden Fällen erhalten. Keine versteckte Bezahlsperre, kein künstlicher Zeitdruck.

**Endempfehlung:** 1a · 2a · 3a · 4a · 5a · 6a · 7a als zusammenhängende Hauptstrecke. Dazu 3b als Detailvergleich, 5b als Monatsverlauf und 6b als Videovorschau. Der stärkste Differenzierungshebel ist nicht die Farbwelt, sondern die durchgehende Kette **Fund → nachvollziehbarer Grund → bewusste Auswahl → überprüfbarer Löschbeleg**. Diese Kette würde ich vor jeder weiteren Wachstums- oder Bezahlseitenoptimierung absichern.
