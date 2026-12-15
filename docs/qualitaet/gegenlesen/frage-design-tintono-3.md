# Gegenlesen: frage-design-tintono-3

Stand: 2026-12-15 02:10 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-tintono-3-auftrag.md · geschätzte Kosten: 0.60 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Urteil zum Akzent

**Nein. Lavendelblau #4F5BD5 ist eine gute Farbe für eine Schlaf-App, aber keine ausreichend eigenständige Farbe für dieses App-Portfolio.** Insbesondere gegenüber Indigo ist der Abstand zu gering.

Zur Einordnung meiner Aussagen:

- **[Sicher]** Vorgaben aus dem Auftrag sowie unmittelbar berechenbare Eigenschaften.
- **[Erinnerung]** Gestaltungs- und Plattformwissen aus dem Gedächtnis, nicht aktuell nachgeschlagen.
- **[Urteil]** Meine gestalterische Einschätzung, keine empirisch nachgewiesene Nutzerpräferenz.

### Farbvergleich

| Farbe | Hex | Farbwinkel HSL | Abstand zu Lavendelblau |
|---|---|---:|---:|
| Indigo | `#2D3A9E` | 233° | 2° |
| Kobalt | `#1F4FD8` | 224° | 11° |
| **Lavendelblau** | **`#4F5BD5`** | **235°** | — |
| Violett | `#6A4BE0` | 252° | 18° |
| Amethyst | `#9A3BD9` | 276° | 41° |

**[Sicher]** Gerundete, aus den Hexwerten berechnete Farbwinkel. Der HSL-Farbwinkel allein ist kein wahrnehmungsgetreues Maß für Farbunterschiede.

**[Urteil]** Auf einer großen Farbfläche kann man Indigo und Lavendelblau unterscheiden. Bei einem kleinen App-Symbol, einer aktiven Menübeschriftung oder einem Knopf auf weißem Grund gehören sie jedoch eindeutig derselben Familie an. Noch eine blaue App würde ich nicht genehmigen.

### Meine Wahl: Tannentinte

| Verwendung | Farbe |
|---|---|
| **Akzent** | **`#216B46`** |
| **Tönung** | **`#EAF5EE`** |
| Grundlage | `#F6F7F9` |
| Karten | `#FFFFFF` |
| Hauptschrift | `#191C23` |
| Nebenschrift | `#656A74` |
| Linien | `#ECEDF0` |
| Nachtbildschirm | `#0B0B0F` |

**[Sicher]** Tannentinte hat einen HSL-Farbwinkel von 150° und einen rechnerischen Kontrast von ungefähr 6,45:1 zu Weiß. Weißer Knopftext ist damit auch in normaler Schriftgröße kontrastreich.

**[Urteil]** Ein gedecktes Füllfederhaltergrün passt besser zur Markenidee als Lavendelblau:

- **Tinte:** erinnert an hochwertiges Schreibmaterial und gebundene Notizbücher.
- **Ruhe:** vermittelt Zurückhaltung, ohne das übliche Schlaf-App-Violett zu bedienen.
- **Eigenständigkeit:** besetzt die Lücke zwischen Petrol und Limette.
- **Wiedererkennung:** funktioniert sowohl als kleine Beschriftung als auch als große Symbolfläche.

Einschränkung: Die exakten Hexwerte der bereits belegten Petrol- und Limettenfarbe fehlen. Den endgültigen Abstand zu diesen beiden Apps kann ich deshalb nicht freigeben. Tannentinte ist mein stärkster Kandidat auf Grundlage der verfügbaren Angaben.

**Gestaltungsregel:** Grün bedeutet Handlung, Auswahl oder eingetragene Information. Es bedeutet ausdrücklich nicht „guter Schlaf“. Schlechte Nächte bekommen weder rote Schrift noch Warnfarben.

---

## 2. Fünf eigene Entwürfe

Alle fünf Entwürfe verwenden Tannentinte. Das wiederkehrende Gestaltungselement ist die **Tonleiter aus aufsteigenden, abgerundeten Tintenstrichen**. Sie entsteht aus der tatsächlichen Weckerfunktion und nicht aus dekorativen Schlafsymbolen.

**Umsetzung:** Jeweils ein eigenständiger HTML-Block mit 390 × 844 Pixeln, Inline-Styles, ohne Bilder, JavaScript oder externe Ressourcen. Die Systembereiche oben und unten sind freigehalten, nicht nachgezeichnet. Wegen der strikten Schriftvorgabe verwende ich ausschließlich `-apple-system`; die leicht gerundeten Ziffern würde ich im nativen iOS-Entwurf ergänzen.

Die Beispielnächte sind zwischen Tagebuch und Verlauf konsistent. Einträge werden dem Kalendertag des Aufwachens zugeordnet. Die Beispielzeiten beschreiben Bettzeiten, keine gemessene Schlafdauer.

### 1 Start: Die Weckzeit beherrscht den Bildschirm, während eine echte Lautstärke-Treppe den besonderen Wecker auf einen Blick erklärt.

```html
<div class="ph" lang="de" style="width:390px;height:844px;box-sizing:border-box;position:relative;overflow:hidden;background:#F6F7F9;color:#191C23;font-family:-apple-system;padding:58px 20px 0">
  <div style="display:flex;align-items:baseline;justify-content:space-between;padding:0 4px;line-height:40px">
    <b style="font-size:34px;letter-spacing:-1.5px">Tintono</b>
    <span style="font-size:15px;color:#656A74">Sonntag, 13. Dez.</span>
  </div>
  <div style="margin-top:24px;background:#FFF;border:1px solid #ECEDF0;border-radius:20px;box-shadow:0 4px 16px rgba(0,0,0,.05);padding:22px 22px 20px">
    <div style="display:flex;justify-content:space-between;line-height:22px;font-size:16px">
      <span style="font-weight:600">Weckzeit</span>
      <span style="color:#216B46;font-weight:500">Ändern</span>
    </div>
    <div style="text-align:center;margin-top:7px;font-size:96px;line-height:108px;font-weight:600;letter-spacing:-5px;font-variant-numeric:tabular-nums">07:00</div>
    <div style="text-align:center;font-size:16px;line-height:22px;color:#656A74">Morgen, 14. Dezember</div>
    <div style="margin-top:23px;border-top:1px solid #ECEDF0;padding-top:18px;display:flex;align-items:center;justify-content:space-between;font-size:16px;line-height:22px">
      <span style="font-weight:600">Weckton</span>
      <span style="color:#216B46">Lichtung&nbsp; ›</span>
    </div>
    <div style="height:44px;display:flex;align-items:flex-end;gap:7px;margin-top:15px">
      <i style="flex:1;height:6px;background:#216B46;border-radius:5px"></i>
      <i style="flex:1;height:13px;background:#216B46;border-radius:5px"></i>
      <i style="flex:1;height:20px;background:#216B46;border-radius:5px"></i>
      <i style="flex:1;height:27px;background:#216B46;border-radius:5px"></i>
      <i style="flex:1;height:34px;background:#216B46;border-radius:5px"></i>
      <i style="flex:1;height:41px;background:#216B46;border-radius:5px"></i>
    </div>
    <div style="display:flex;justify-content:space-between;font-size:14px;line-height:20px;margin-top:10px;color:#656A74">
      <span>5 %</span><span>In 10 Minuten</span><span>60 %</span>
    </div>
  </div>
  <div style="margin-top:16px;background:#FFF;border:1px solid #ECEDF0;border-radius:20px;box-shadow:0 4px 16px rgba(0,0,0,.05);padding:18px 22px">
    <div style="display:flex;align-items:center;justify-content:space-between;font-size:17px;line-height:23px">
      <span style="font-weight:600">Erinnerung</span>
      <span style="color:#216B46;font-weight:500">22:15&nbsp; ›</span>
    </div>
    <div style="margin-top:5px;color:#656A74;font-size:15px;line-height:21px">Zeit, ins Bett zu gehen.</div>
  </div>
  <div style="position:absolute;left:20px;right:20px;top:620px;height:62px;border-radius:31px;background:#216B46;color:white;font-size:20px;font-weight:600;line-height:62px;text-align:center">Gute Nacht</div>
  <div style="position:absolute;top:697px;left:0;width:100%;text-align:center;font-size:14px;color:#656A74">Merkt sich die Bettzeit und stellt den Wecker.</div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:97px;border-top:1px solid #ECEDF0;background:white;display:grid;grid-template-columns:1fr 1.25fr 1fr .75fr;padding:0 14px;text-align:center;font-size:15px;line-height:62px;color:#656A74">
    <b style="color:#216B46;text-decoration:underline;text-underline-offset:9px;text-decoration-thickness:2px">Nacht</b>
    <span>Tagebuch</span><span>Verlauf</span><span>Ich</span>
  </div>
</div>
```

### 2 Morgen-Eintrag: Eine einzige persönliche Frage und fünf großzügige Wortzeilen erlauben den vollständigen Eintrag mit einem Tipp.

```html
<div class="ph" lang="de" style="width:390px;height:844px;box-sizing:border-box;position:relative;overflow:hidden;background:#F6F7F9;color:#191C23;font-family:-apple-system;padding:62px 20px 0">
  <div style="padding:0 4px;display:flex;justify-content:space-between;align-items:center;font-size:16px;line-height:23px;color:#656A74">
    <span>Montag, 14. Dezember</span>
    <span style="color:#216B46;font-weight:500">Später</span>
  </div>
  <div style="margin:45px 4px 0;font-size:33px;line-height:41px;font-weight:700;letter-spacing:-1.25px">Wie war deine Nacht?</div>
  <div style="margin:9px 4px 0;font-size:16px;line-height:23px;color:#656A74">Ein Tipp speichert deinen Eintrag.</div>
  <div style="margin-top:30px;background:white;border:1px solid #ECEDF0;border-radius:20px;box-shadow:0 4px 16px rgba(0,0,0,.05);padding:0 22px">
    <div style="display:flex;align-items:center;justify-content:space-between;height:72px;border-bottom:1px solid #ECEDF0">
      <span style="font-size:21px;font-weight:500;letter-spacing:-.4px">Sehr gut</span>
      <span style="font-size:17px;color:#216B46;font-weight:500">5/5</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:72px;border-bottom:1px solid #ECEDF0">
      <span style="font-size:21px;font-weight:500;letter-spacing:-.4px">Gut</span>
      <span style="font-size:17px;color:#216B46;font-weight:500">4/5</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:72px;border-bottom:1px solid #ECEDF0">
      <span style="font-size:21px;font-weight:500;letter-spacing:-.4px">Mittel</span>
      <span style="font-size:17px;color:#216B46;font-weight:500">3/5</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:72px;border-bottom:1px solid #ECEDF0">
      <span style="font-size:21px;font-weight:500;letter-spacing:-.4px">Schlecht</span>
      <span style="font-size:17px;color:#216B46;font-weight:500">2/5</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;height:72px">
      <span style="font-size:21px;font-weight:500;letter-spacing:-.4px">Sehr schlecht</span>
      <span style="font-size:17px;color:#216B46;font-weight:500">1/5</span>
    </div>
  </div>
  <div style="margin:29px 4px 12px;color:#656A74;font-size:15px;line-height:20px">Freiwillig</div>
  <div style="background:white;border:1px solid #ECEDF0;border-radius:20px;box-shadow:0 4px 16px rgba(0,0,0,.05);padding:0 22px;font-size:17px">
    <div style="height:60px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid #ECEDF0">
      <span>Im Bett</span>
      <span style="color:#216B46;font-variant-numeric:tabular-nums">22:30–07:00&nbsp; ›</span>
    </div>
    <div style="height:60px;display:flex;align-items:center;justify-content:space-between">
      <span>Notiz hinzufügen</span>
      <span style="color:#216B46;font-size:21px">›</span>
    </div>
  </div>
</div>
```

### 3 Tagebuch: Eine ruhige, typografisch präzise Monatsliste macht die eigenen Nächte lesbar wie die Seiten eines gedruckten Protokolls.

```html
<div class="ph" lang="de" style="width:390px;height:844px;box-sizing:border-box;position:relative;overflow:hidden;background:#F6F7F9;color:#191C23;font-family:-apple-system;padding:58px 20px 0">
  <div style="display:flex;align-items:baseline;justify-content:space-between;padding:0 4px;line-height:40px">
    <b style="font-size:34px;letter-spacing:-1.5px">Tagebuch</b>
    <span style="font-size:16px;color:#216B46;font-weight:500">+ Eintrag</span>
  </div>
  <div style="height:44px;margin-top:17px;display:flex;align-items:center;justify-content:space-between;padding:0 9px">
    <span style="font-size:30px;color:#216B46">‹</span>
    <b style="font-size:19px;letter-spacing:-.4px">Dezember 2026</b>
    <span style="font-size:30px;color:#AEB2BA">›</span>
  </div>
  <div style="margin-top:15px;background:white;border:1px solid #ECEDF0;border-radius:20px;box-shadow:0 4px 16px rgba(0,0,0,.05);overflow:hidden">
    <div style="display:grid;grid-template-columns:86px 1fr 64px;height:46px;align-items:center;padding:0 18px;font-size:14px;color:#656A74;border-bottom:1px solid #ECEDF0">
      <span>Tag</span><span style="text-align:center">Im Bett</span><span style="text-align:right">Gefühl</span>
    </div>
    <div style="height:480px;overflow-y:auto">
      <table style="width:100%;border-collapse:collapse;font-size:16px;font-variant-numeric:tabular-nums;table-layout:fixed;text-align:center">
        <colgroup><col style="width:102px"><col><col style="width:80px"></colgroup>
        <tbody>
          <tr style="height:48px;background:#EAF5EE;color:#216B46;font-weight:600">
            <td>Mo., 14.</td><td>22:30–07:00</td><td>4/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>So., 13.</td><td>00:15–08:15</td><td>5/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Sa., 12.</td><td>23:45–08:15</td><td>4/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Fr., 11.</td><td>23:30–06:30</td><td>2/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Do., 10.</td><td>22:15–06:45</td><td>4/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Mi., 9.</td><td>23:15–06:45</td><td>3/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Di., 8.</td><td>22:45–06:45</td><td>4/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Mo., 7.</td><td>22:30–06:30</td><td>3/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>So., 6.</td><td>23:00–08:30</td><td>5/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Sa., 5.</td><td>00:30–08:00</td><td>3/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Fr., 4.</td><td>22:45–06:30</td><td>4/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Do., 3.</td><td>23:15–07:00</td><td>3/5</td>
          </tr>
          <tr style="height:48px;border-bottom:1px solid #ECEDF0">
            <td>Mi., 2.</td><td>22:15–06:30</td><td>4/5</td>
          </tr>
          <tr style="height:48px">
            <td>Di., 1.</td><td>23:00–06:45</td><td>4/5</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
  <div style="margin:13px 4px;font-size:13px;color:#656A74">Der Tag bezeichnet den Morgen.</div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:97px;border-top:1px solid #ECEDF0;background:white;display:grid;grid-template-columns:1fr 1.25fr 1fr .75fr;padding:0 14px;text-align:center;font-size:15px;line-height:62px;color:#656A74">
    <span>Nacht</span>
    <b style="color:#216B46;text-decoration:underline;text-underline-offset:9px;text-decoration-thickness:2px">Tagebuch</b>
    <span>Verlauf</span><span>Ich</span>
  </div>
</div>
```

### 4 Verlauf: Sieben Bettzeiten liegen wie Tintenstriche auf derselben Uhrzeitachse und zeigen Regelmäßigkeit ohne erfundenen Schlafwert.

```html
<div class="ph" lang="de" style="width:390px;height:844px;box-sizing:border-box;position:relative;overflow:hidden;background:#F6F7F9;color:#191C23;font-family:-apple-system;padding:58px 20px 0">
  <div style="padding:0 4px;font-size:34px;font-weight:700;letter-spacing:-1.5px;line-height:40px">Verlauf</div>
  <div style="height:44px;margin-top:17px;display:flex;align-items:center;justify-content:space-between;padding:0 9px">
    <span style="font-size:30px;color:#216B46">‹</span>
    <b style="font-size:19px;letter-spacing:-.4px">8.–14. Dezember 2026</b>
    <span style="font-size:30px;color:#AEB2BA">›</span>
  </div>
  <div style="margin-top:15px;background:white;border:1px solid #ECEDF0;border-radius:20px;box-shadow:0 4px 16px rgba(0,0,0,.05);padding:22px 20px">
    <div style="display:flex;align-items:baseline;justify-content:space-between;line-height:29px">
      <b style="font-size:20px;letter-spacing:-.5px">Zeit im Bett</b>
      <span style="font-size:20px;font-weight:600;color:#216B46">Ø 8 Std.</span>
    </div>
    <div style="margin:5px 0 0;font-size:14px;color:#656A74">7 eingetragene Nächte</div>
    <div style="margin:27px 0 0 34px;width:276px;display:flex;justify-content:space-between;font-size:12px;line-height:18px;font-variant-numeric:tabular-nums;color:#656A74">
      <span>21:00</span><span>00:00</span><span>03:00</span><span>06:00</span><span>09:00</span>
    </div>
    <div style="display:grid;grid-template-columns:52px 241px;grid-auto-rows:48px;align-items:center;margin-top:9px;font-size:14px;background:repeating-linear-gradient(90deg,#ECEDF0 0 1px,transparent 1px 60px) 52px 0/241px 100% no-repeat">
      <span>Di. 8.</span>
      <div style="margin-left:35px;width:160px;height:15px;background:#216B46;border-radius:8px"></div>
      <span>Mi. 9.</span>
      <div style="margin-left:45px;width:150px;height:15px;background:#216B46;border-radius:8px"></div>
      <span>Do. 10.</span>
      <div style="margin-left:25px;width:170px;height:15px;background:#216B46;border-radius:8px"></div>
      <span>Fr. 11.</span>
      <div style="margin-left:50px;width:140px;height:15px;background:#216B46;border-radius:8px"></div>
      <span>Sa. 12.</span>
      <div style="margin-left:55px;width:170px;height:15px;background:#216B46;border-radius:8px"></div>
      <span>So. 13.</span>
      <div style="margin-left:65px;width:160px;height:15px;background:#216B46;border-radius:8px"></div>
      <b style="color:#216B46">Mo. 14.</b>
      <div style="margin-left:30px;width:170px;height:15px;background:#216B46;border-radius:8px;box-shadow:0 0 0 5px #EAF5EE"></div>
    </div>
    <div style="margin-top:12px;padding-top:17px;border-top:1px solid #ECEDF0;display:flex;align-items:center;justify-content:space-between;font-size:16px;line-height:24px">
      <span style="font-weight:600">Mo., 14. Dez.</span>
      <span style="font-variant-numeric:tabular-nums;color:#216B46;font-weight:500">22:30–07:00</span>
    </div>
  </div>
  <div style="margin:15px 5px;font-size:14px;line-height:20px;color:#656A74">Die Balken zeigen deine Bettzeiten, nicht die tatsächliche Schlafdauer.</div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:97px;border-top:1px solid #ECEDF0;background:white;display:grid;grid-template-columns:1fr 1.25fr 1fr .75fr;padding:0 14px;text-align:center;font-size:15px;line-height:62px;color:#656A74">
    <span>Nacht</span><span>Tagebuch</span>
    <b style="color:#216B46;text-decoration:underline;text-underline-offset:9px;text-decoration-thickness:2px">Verlauf</b>
    <span>Ich</span>
  </div>
</div>
```

### 5 Nachtbildschirm: Eine gedämpfte Weckzeit bestätigt das Wesentliche und lässt den restlichen Bildschirm bewusst dunkel.

```html
<div class="ph" lang="de" style="width:390px;height:844px;box-sizing:border-box;position:relative;overflow:hidden;background:#0B0B0F;color:#B9BBC1;font-family:-apple-system;text-align:center">
  <div style="position:absolute;top:209px;left:0;right:0">
    <div style="display:flex;align-items:flex-end;justify-content:center;gap:5px;height:28px;margin-bottom:29px">
      <i style="width:12px;height:4px;border-radius:3px;background:#65676E"></i>
      <i style="width:12px;height:8px;border-radius:3px;background:#65676E"></i>
      <i style="width:12px;height:12px;border-radius:3px;background:#65676E"></i>
      <i style="width:12px;height:16px;border-radius:3px;background:#65676E"></i>
      <i style="width:12px;height:20px;border-radius:3px;background:#65676E"></i>
      <i style="width:12px;height:24px;border-radius:3px;background:#65676E"></i>
    </div>
    <div style="font-size:17px;line-height:24px;color:#898B93">Wecker für morgen</div>
    <div style="margin-top:7px;font-size:90px;line-height:104px;font-weight:500;letter-spacing:-4px;font-variant-numeric:tabular-nums;color:#B9BBC1">07:00</div>
    <div style="margin-top:12px;font-size:16px;color:#898B93">Lichtung · 10 Minuten</div>
  </div>
  <div style="position:absolute;bottom:154px;left:0;right:0;font-size:15px;color:#858790;font-variant-numeric:tabular-nums">Seit 22:30 im Bett</div>
  <div style="position:absolute;bottom:73px;left:48px;right:48px;border:1px solid #3B3C43;border-radius:30px;line-height:58px;font-size:18px;font-weight:500;color:#AEB0B7;background:#15151B">Ich bin wach</div>
</div>
```

**Wichtiger Vorbehalt zur Umsetzung:** Die angezeigten Lautstärkewerte, die Weckdauer und der Tonname sind Beispielinhalte, keine Aussage darüber, welche Weckfunktionen unter iOS technisch garantiert werden können. Die Oberfläche darf insbesondere „stellt den Wecker“ erst versprechen, wenn die entsprechende Funktion zuverlässig verfügbar ist. Der Nachtbildschirm darf nicht den Eindruck erwecken, dass der Benutzer das Display eingeschaltet lassen muss.

---

## 3. Blindtest der eigenen Entwürfe nach §4

Der vollständige Projektstandard liegt mir nicht vor. Ich prüfe deshalb exakt die drei im Auftrag genannten Kriterien.

**[Urteil]** Das ist eine kritische Selbstprüfung anhand der Entwürfe, kein echter verblindeter Nutzertest. Ich kenne die Urheberschaft, habe keine unabhängigen Testpersonen und konnte die HTML-Blöcke hier nicht in einem iPhone-Browser visuell prüfen. Alles andere als einen simulierten Blindtest zu behaupten wäre unehrlich.

### 3a. Leicht, modern, hochwertig wie Cal AI?

**[Erinnerung]** Als Referenz an Cal AI verstehe ich vor allem die klare Rangordnung, großzügige Flächen, starke Typografie und die Reduktion auf wenige unmittelbar verständliche Handlungen. Nicht die Übernahme einzelner Komponenten.

| Bildschirm | Urteil | Was funktioniert | 1–2 Verbesserungen |
|---|---|---|---|
| **1 Start** | **Ja, mit Abstrichen** | Die große Uhrzeit und der grüne Hauptknopf ergeben eine sofort erkennbare Rangordnung. Die Treppe erklärt das Produkt. | 1. Treppe und Lautstärkebeschriftung im gerenderten Entwurf optisch enger zusammenführen. 2. Hinweis unter dem Knopf nach der ersten erfolgreichen Nacht entfallen lassen. |
| **2 Morgen** | **Ja** | Eine Frage, fünf Antworten, kein Formularzwang. Der großzügigste und wahrscheinlich stärkste Bildschirm. | 1. Zahlen rechts versuchsweise neutral statt grün setzen. 2. Prüfen, ob die Frage in allen acht Sprachen ohne ungünstigen Umbruch funktioniert. |
| **3 Tagebuch** | **Bedingt** | Klar, sachlich und schnell durchsuchbar. | 1. Erste Spalte konsequent linksbündig statt zentriert setzen. 2. Zahlen und Spaltenüberschriften exakt auf dieselben Achsen bringen. |
| **4 Verlauf** | **Ja** | Eine einzige Grafik beantwortet eine echte Frage. Keine künstlichen Kennzahlen oder dekorativen Diagramme. | 1. Beschriftung der Zeitachse etwas größer testen. 2. Den ausgewählten Balken noch eindeutiger mit der Detailzeile verbinden. |
| **5 Nacht** | **Ja** | Sehr wenige Elemente, keine leuchtend weiße Fläche, klarer Zweck. | 1. Helligkeit am echten Gerät im dunklen Raum prüfen. 2. Die Tonbezeichnung gegebenenfalls vollständig entfernen. |

**Gesamturteil:** Die Richtung stimmt. Start und Morgen erreichen die gewünschte Leichtigkeit am ehesten. Das Tagebuch ist noch zu nah an einer ordentlich gestalteten Datentabelle und zu weit von einem wirklich hochwertigen persönlichen Journal entfernt.

Der Abstand zu einem sehr guten Studioentwurf entsteht hier nicht durch fehlende Funktionen, sondern durch typografische Feinheiten.

### 3b. Menschliches Studio oder KI-Standard?

| Bildschirm | Blindurteil | Auffälligkeit | 1–2 Verbesserungen |
|---|---|---|---|
| **1 Start** | Eher Studio | Die funktionale Treppe ist ein eigener Gedanke. Die Kombination aus weißer Karte, Schatten und Pillenknopf ist dagegen austauschbar. | 1. Treppe mit einer eigenen, verbindlichen Geometrie gestalten. 2. Datum und Weckzeit noch eindeutiger als zusammengehörigen Satz behandeln. |
| **2 Morgen** | Eher Studio | Der Verzicht auf Emojis, Stimmungsbilder und zusätzliche Bestätigung wirkt erwachsen. | 1. Die Antwortzeilen haptisch hochwertig reagieren lassen. 2. Nach dem Speichern eine unaufdringliche Korrekturmöglichkeit anbieten. |
| **3 Tagebuch** | Eher Standard | Weißer Tabellenblock mit hervorgehobener erster Zeile ist eine naheliegende Musterlösung. | 1. Monatsüberschrift und Spalten wie einen sorgfältig gesetzten Buchsatz behandeln. 2. Grün nur für die tatsächlich ausgewählte Zeile verwenden, nicht automatisch für den neuesten Eintrag. |
| **4 Verlauf** | Eher Studio | Die gemeinsame Zeitachse zeigt, dass jemand die fachliche Aufgabe verstanden hat. | 1. Strichenden und Strichstärken an die Tonleiter des Startbildschirms angleichen. 2. Überflüssige Erklärungstexte nach dem ersten Verständnis ausblenden. |
| **5 Nacht** | Eher Studio | Der Verzicht auf Mond, Sterne und Farbverläufe wirkt bewusst. | 1. Die kleine Tonleiter nur behalten, wenn sie als Markenmotiv etabliert wird. 2. Den Nachtknopf auf versehentliche Berührungen im Halbschlaf testen. |

**Mein strengster Einwand:** Der verbindliche Designstandard selbst enthält bereits mehrere typische Merkmale generierter App-Entwürfe:

- sehr helle graue Grundlage;
- weiße Karten mit 20 Pixel Radius;
- dezente Schatten;
- einfarbige Pillenknöpfe;
- viele großzügige Zwischenräume.

Diese Kombination ist nicht schlecht. Aber sie erzeugt **keine eigene Identität**. Ein weiterer schöner Farbton löst dieses Problem ebenfalls nicht.

Die menschliche Handschrift muss aus drei Dingen kommen:

1. **Die Tonleiter:** sechs aufsteigende Striche mit wiedererkennbaren Proportionen.
2. **Der Buchsatz:** ruhige, exakt ausgerichtete Zeit- und Tagebucheinträge.
3. **Die Sprache:** kurze, menschliche Sätze ohne Gesundheitsmarketing.

Ich würde keine zusätzlichen Illustrationen, kleinen dekorativen Symbole oder Motivationssprüche einsetzen, um vermeintlich mehr Persönlichkeit zu erzeugen.

### 3c. Ähnlichkeit mit anderen Apps

**[Urteil]** Eine konkrete Ähnlichkeit mit euren anderen Apps kann ich ohne deren Bildschirmansichten nicht zuverlässig beurteilen. Die Farbfamilien und verbreiteten Gestaltungsmuster lassen sich dagegen einschätzen.

| Bildschirm | Verwechslungsrisiko | Mögliche Assoziation | 1–2 Verbesserungen |
|---|---|---|---|
| **1 Start** | Niedrig bis mittel | Minimalistischer Wecker oder Gewohnheits-App | Tonleiter als unverwechselbares Hauptmotiv beibehalten; keine zusätzlichen Weckersymbole ergänzen. |
| **2 Morgen** | Mittel | Fragebogen, Stimmungstagebuch oder Gesundheits-App | Wortwahl konsequent auf die vergangene Nacht beziehen; keine farbige Bewertungsskala einführen. |
| **3 Tagebuch** | Mittel | Gesundheitsprotokoll, Arbeitszeiterfassung oder Haushaltsbuch | Buchtypografie stärken; die persönliche Notiz beim Öffnen einer Zeile sichtbar machen. |
| **4 Verlauf** | Mittel | Schlafprotokoll anderer Anbieter | Zeitspannen statt Schlafstadien beibehalten; keine zusätzlichen Diagrammfarben verwenden. |
| **5 Nacht** | Hoch | Fast jeder minimalistische Nachtwecker | Wiederkehrendes Tonleitermotiv und identische Zifferngeometrie wie auf dem Startbildschirm verwenden. |

#### Abstand im Farbportfolio

| Bereits belegte Farbe | Erwarteter Abstand zu Tannentinte |
|---|---|
| Indigo, Kobalt, Violett, Amethyst | Sehr deutlich |
| Himmelblau | Deutlich |
| Petrol | **Prüfen – möglicherweise zu nah** |
| Limette | Voraussichtlich deutlich |
| Koralle, Orange, Mandarine, Rot, Pink, Gelb | Sehr deutlich |
| Grafit | Deutlich, sofern Grün ausreichend gesättigt bleibt |

### Gesamtentscheidung nach dem Blindtest

| Bestandteil | Entscheidung |
|---|---|
| Tannentinte | **Weiterverfolgen, Petrol-Abgleich ausstehend** |
| Start | Freigabe für visuelle Feinbearbeitung |
| Morgen | Freigabe für Prototyp |
| Tagebuch | Eine weitere typografische Runde erforderlich |
| Verlauf | Freigabe für Prototyp |
| Nacht | Freigabe unter Vorbehalt eines echten Dunkelraumtests |
| Gesamtidentität | Gut angelegt, noch nicht unverwechselbar |

**Ich würde diese Entwürfe noch nicht als endgültiges Store-Design freigeben.** Sie sind konsistent und produktbezogen, aber der Unterschied zwischen „sehr ordentlich“ und „erkennbar Tintono“ muss vor allem über die Tonleiter und den Tagebuchsatz entstehen.

---

## 4. App-Symbol für Tintono

Beide Entwürfe verwenden ausschließlich Weiß und Tannentinte. Keine Verläufe, Schatten, Texturen, Buchstabenbeschriftungen, Sterne oder Monde.

**[Erinnerung]** Für das klassische App-Symbol würde ich die Grundfläche vollständig quadratisch anlegen, ohne die iOS-Ecken selbst in die Grafik einzubauen. Die konkrete Export- und App-Icon-Konfiguration ist anschließend im verwendeten Xcode-Projekt zu prüfen.

### Variante A – Das klingende Buch

**Meine Empfehlung.** Die linke Hälfte ist eine aufgeschlagene Buchseite, die rechte Hälfte besteht aus drei aufsteigenden Tonstufen. Beide zusammen ergeben die Silhouette eines geöffneten Tagebuchs.

Die drei statt sechs Stufen sind eine bewusste Vereinfachung für das kleine Symbol.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#216B46"/>

  <g fill="#FFFFFF">
    <path d="
      M 170 248
      C 279 248 393 278 480 345
      L 480 796
      C 390 736 282 706 174 706
      C 151 706 136 690 136 668
      L 136 284
      C 136 263 149 248 170 248
      Z"/>

    <path d="
      M 544 454
      Q 544 428 570 417
      L 617 397
      Q 644 386 644 414
      L 644 735
      Q 592 754 544 796
      Z"/>

    <path d="
      M 670 354
      Q 670 328 695 320
      L 744 304
      Q 770 296 770 324
      L 770 709
      Q 718 714 670 728
      Z"/>

    <path d="
      M 796 277
      Q 796 251 822 249
      L 854 247
      Q 888 245 888 281
      L 888 668
      Q 888 706 852 706
      L 796 706
      Z"/>
  </g>
</svg>
```

| Kriterium | Einschätzung |
|---|---|
| Tinte und Tagebuch | Stark |
| Ton und Wecker | Stark durch die aufsteigenden Stufen |
| Wiedererkennung | Hoch |
| Lesbarkeit bei 60 px | Voraussichtlich gut; kräftige Hauptflächen |
| Schwäche | Kann zunächst auch als Hörbuch- oder Lern-App verstanden werden |

**Feinschliff:** Bei der tatsächlichen 60-Pixel-Probe insbesondere die beiden Zwischenräume der rechten Buchhälfte prüfen. Sie entsprechen rechnerisch jeweils ungefähr 1,5 Pixeln. Falls die Stufen optisch zusammenlaufen, müssen die Zwischenräume größer werden.

### Variante B – Das Tinten-T

Ein eigenständiges, kräftiges T, dessen Stamm in einer Füllfederhalterspitze endet. Das Zeichen steht für den Namen Tintono und dessen Herkunft aus dem Schreiben.

```svg
<svg xmlns="http://www.w3.org/2000/svg"
     viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#FFFFFF"/>

  <path fill="#216B46" d="
    M 232 176
    H 792
    C 836 176 872 212 872 256
    C 872 300 836 336 792 336
    H 594
    V 438
    L 691 612
    Q 707 641 686 670
    L 536 861
    Q 512 891 488 861
    L 338 670
    Q 317 641 333 612
    L 430 438
    V 336
    H 232
    C 188 336 152 300 152 256
    C 152 212 188 176 232 176
    Z"/>

  <circle cx="512" cy="615" r="53" fill="#FFFFFF"/>

  <path d="M 512 645 V 879"
        fill="none"
        stroke="#FFFFFF"
        stroke-width="38"
        stroke-linecap="round"/>
</svg>
```

| Kriterium | Einschätzung |
|---|---|
| Tinte und Tagebuch | Sehr stark |
| Ton und Wecker | Schwach |
| Bezug zum Namen | Sehr stark |
| Lesbarkeit bei 60 px | Voraussichtlich sehr gut |
| Schwäche | Erinnert stärker an eine Schreib- oder Notizen-App als an eine Schlaf-App |

### Direkter Vergleich

| Kriterium | A – Klingendes Buch | B – Tinten-T |
|---|---|---|
| Markenidee „Tinte + Ton“ | **Besser** | Schwächer |
| Reduktion | Gut | **Besser** |
| Eigenständigkeit der Form | **Besser** | Gut |
| Wirkung auf hellem Homescreen | **Besser** | Zurückhaltender |
| Verbindung zum Startbildschirm | **Direkt** | Indirekt |
| Gefahr einer falschen Produktassoziation | Hörbuch | Schreibprogramm |
| Langfristige Empfehlung | **Hauptsymbol** | Reserve |

**Endentscheidung: Variante A auf Tannentinte.** Sie verbindet als einzige der beiden Varianten den funktionalen Unterschied des Produkts mit seiner Markenidee. Genau diese Verbindung fehlt vielen ansonsten schönen App-Symbolen.

Ich würde Variante A nicht weiter ausschmücken. Den nächsten Aufwand würde ich ausschließlich in die Silhouette, die Zwischenräume bei 60 Pixeln und den direkten Vergleich mit euren bestehenden App-Symbolen investieren.
