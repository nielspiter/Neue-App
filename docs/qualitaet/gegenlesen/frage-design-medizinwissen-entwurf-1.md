# Gegenlesen: frage-design-medizinwissen-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-medizinwissen-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-medizinwissen-soll.md · geschätzte Kosten: 1.00 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigener Grundstil

### Schnittregister

**Inspiration:** Eine aufgeschlagene Lernkartei neben einem annotierten Vorlesungsskript, mit geschnittenen Registerkanten, schmalen Satzspiegeln, Korrekturzeichen und einem Prüfungslineal wie auf einem technischen Arbeitsblatt.

| Bestandteil | Entscheidung |
|---|---|
| Hauptschrift | **Atkinson Hyperlegible**, Regular 400 und Bold 700 |
| Überschriften und Zahlen | **Barlow Condensed**, SemiBold 600 und Bold 700 |
| Grundfarbe | Kühles Papiergrau, fast schwarze Druckfarbe |
| Leitfarbe | Sattes Zinnoberrot – ausschließlich für Handlungen, Fälligkeit und Orientierung |
| Zweitfarbe | Gedämpftes Schieferviolett für Lernstoff, Quellen und Fachzuordnung |
| Formensprache | Fast rechtwinklige Papierflächen, offene Register, versetzte Kanten, sichtbare Satzlinien |
| Eigenes Zeichen | Zwei unterschiedlich lange Schnittlinien am Registeranfang, kein medizinisches Symbol |
| Eigenes Diagramm | Karteikarten-Register mit einzeln ablesbaren Lernergebnissen statt Prozentbalken |
| Tonfall | Fachlich präzise, knapp, studentisch, ohne Motivationsfloskeln |

```css
:root {
  --bg: #ECEEF1;
  --card: #FFFFFF;
  --ink: #20212B;
  --sub: #535564;
  --line: #C4C6D0;
  --hair: 1px solid var(--line);
  --ac: #BC3016;
  --onac: #FFFFFF;
  --ac2: #514675;
  --warn: #922A13;
  --ok: #344D77;
  --tint: #E6E3F1;
  --radius: 3px;
  --rule: 2px solid var(--ink);
  --font: "Atkinson Hyperlegible", sans-serif;
  --font-head: "Barlow Condensed", sans-serif;
  --font-num: "Barlow Condensed", sans-serif;
}
```

**Kennzeichnung der Belastbarkeit:**

- **[S] Sicher:** Direkt aus dem Auftrag, dem Soll-Konzept oder dem vorliegenden Entwurf ableitbar.
- **[G] Gedächtnis:** Fachwissen beziehungsweise Kenntnis externer Angebote oder Regeln, hier nicht aktuell nachgeprüft.
- **[E] Einschätzung:** Eigene gestalterische, produktstrategische oder wirtschaftliche Bewertung.
- **[M] Musterinhalt:** Sämtliche Lernstände, Fachverteilungen, Kartenzahlen, Uhrzeiten und Prüfungstermine in den Entwürfen sind illustrative Beispieldaten, keine Untersuchungsergebnisse.

**[G]** Beide Schriftfamilien sind nach meiner Kenntnis über Google Fonts verfügbar. Die benötigten lateinischen Sprachvarianten und konkreten Font-Dateien würde ich vor der Implementierung prüfen.

**[E] Warum dieser Stil:** Ich würde Lernvisite ausdrücklich nicht wie eine digitale medizinische Fachbibliothek aussehen lassen. Der Nutzer soll innerhalb einer Sekunde **sein eigenes Arbeitsmaterial** wiedererkennen. Das ist die stärkere Differenzierung als eine andere Akzentfarbe oder eine modernere Fragenbank.

**[S] Wichtige Einschränkung des Auftrags:** Die Definitionen der Kriterien A–F fehlen. Ich verwende deshalb für die Empfehlung unter Punkt 3 ein ausdrücklich offengelegtes Ersatzraster mit den vorgegebenen Gewichten. Auch liegt für AMBOSS nur die mitgelieferte Beschreibung vor. Einen visuellen Abstand zu unbekannten Originalbildschirmen kann ich nicht als geprüft ausgeben.

---

## 2. Bildschirmvarianten

Alle Entwürfe verwenden die Variablen aus Abschnitt 1. Die beiden Schriftfamilien müssen im darstellenden Dokument geladen sein. Die Fotoflächen sind typografische Faksimiles eigener Skriptseiten, keine externen Bilder.

Die Bildschirme sind statische Entwurfsansichten. Bedienelemente sind entsprechend nicht funktional. Oben und unten bleibt Platz für die iPhone-Systembereiche. Die Navigation fehlt bewusst in fokussierten Foto- und Lernabläufen.

### 1-a Tagesstapel: Statt Suchfeld und Empfehlungen dominiert ein physischer Fälligkeitsstapel mit unmittelbar anschließendem Prüfungslineal.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:end;border-bottom:var(--rule);padding-bottom:10px">
      <b style="font:700 31px/1 var(--font-head)">LERNVISITE</b>
      <span style="font-size:15px;color:var(--sub)">Di, 15. Dezember</span>
    </div>
    <div style="margin-top:26px;display:flex;align-items:end">
      <b style="background:var(--ac);color:var(--onac);padding:7px 17px;font-size:15px">HEUTE FÄLLIG</b>
      <span style="padding:6px 12px;color:var(--sub);font-size:14px">3 Fächer</span>
    </div>
    <div style="background:var(--card);border-top:var(--rule);padding:16px 19px 18px">
      <div style="display:flex;align-items:center;gap:22px">
        <b style="font:700 116px/.95 var(--font-num)">24</b>
        <div style="font-size:17px;line-height:1.55;border-left:var(--hair);padding-left:17px">
          <b>16</b> Karten<br><b>8</b> Fallfragen<br>
          <span style="color:var(--sub)">ca. 18 Min.</span>
        </div>
      </div>
      <div style="margin-top:17px;background:var(--ac);color:var(--onac);padding:15px 18px;border-radius:var(--radius);display:flex;justify-content:space-between;font-size:20px">
        <b>Jetzt lernen</b><b>→</b>
      </div>
    </div>
    <div style="margin:0 3px;height:4px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin:0 6px;height:4px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin:0 9px;height:4px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin:0 12px;height:4px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin:0 15px;height:4px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin:0 18px;height:4px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin-top:32px">
      <div style="display:flex;justify-content:space-between;align-items:end">
        <b style="font:700 27px/1 var(--font-head)">M2-EXAMEN</b>
        <b style="font-size:17px">15.04.2027</b>
      </div>
      <div style="display:flex;align-items:baseline;gap:10px;margin:8px 0 13px">
        <b style="font:700 48px/1 var(--font-num);color:var(--ac)">121</b>
        <span style="font-size:19px">Tage bis zur Prüfung</span>
      </div>
      <div style="border-top:var(--rule);display:flex;justify-content:space-between;font:600 16px/1 var(--font-num)">
        <span style="border-left:var(--rule);border-color:var(--ac);padding:8px 0 0 4px;color:var(--ac)">121</span>
        <span style="border-left:var(--hair);padding:8px 0 0 4px">90</span>
        <span style="border-left:var(--hair);padding:8px 0 0 4px">60</span>
        <span style="border-left:var(--hair);padding:8px 0 0 4px">30</span>
        <span style="border-right:var(--rule);padding:8px 4px 0 0">0</span>
      </div>
      <div style="display:flex;font-size:14px;margin-top:8px">
        <b style="flex:1;background:var(--tint);color:var(--ac2);padding:7px">Niere</b>
        <span style="flex:1;padding:7px">Herz</span>
        <span style="flex:1;padding:7px">Pharma</span>
        <span style="padding:7px">Probe</span>
      </div>
      <div style="border-top:var(--hair);margin-top:13px;padding-top:13px;display:flex;justify-content:space-between;font-size:16px">
        <span>Nächster Abschnitt</span><b style="color:var(--ac2)">Nephrologie →</b>
      </div>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--card);border-top:var(--rule);height:58px;padding-bottom:34px;display:grid;grid-template-columns:1fr 1fr 112px 1fr 1fr;align-items:center;text-align:center;font-size:14px">
    <b style="color:var(--ac);border-top:var(--rule);border-color:var(--ac);padding:18px 0">Heute</b>
    <span>Stapel</span>
    <b style="background:var(--ac);color:var(--onac);padding:10px 0;line-height:19px">Skript<br>fotografieren</b>
    <span>Analyse</span><span>Profil</span>
  </div>
</div>
```

### 1-b Randfahrplan: Ein senkrechter Prüfungskalender teilt den Start asymmetrisch in Zeitachse und aktiven Lernauftrag statt in Such- und Empfehlungsbereiche.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:55px 21px 20px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 34px/1 var(--font-head)">DIENSTAG</b>
      <span style="font-size:16px">15.12.2026</span>
    </div>
    <div style="margin-top:10px;font-size:16px">M2-Examen am 15.04.2027</div>
  </div>
  <div style="display:grid;grid-template-columns:109px 1fr;min-height:470px">
    <div style="padding:20px 12px 0 18px;background:var(--tint);color:var(--ac2)">
      <b style="font:700 48px/1 var(--font-num)">121</b>
      <div style="font-size:15px;margin-bottom:18px">Tage noch</div>
      <div style="border-left:var(--rule);border-color:var(--ac2);font-size:14px">
        <div style="padding:0 0 29px 10px;border-top:var(--rule);border-color:var(--ac)">
          <b style="color:var(--ac)">Heute</b><br>Niere
        </div>
        <div style="padding:5px 0 29px 10px;border-top:var(--hair)">
          <b>90</b><br>Herz
        </div>
        <div style="padding:5px 0 29px 10px;border-top:var(--hair)">
          <b>60</b><br>Pharma
        </div>
        <div style="padding:5px 0 29px 10px;border-top:var(--hair)">
          <b>30</b><br>Probe
        </div>
        <div style="padding:5px 0 0 10px;border-top:var(--rule)">
          <b>0</b><br>Examen
        </div>
      </div>
    </div>
    <div style="padding:24px 18px 0 16px">
      <div style="font-size:15px;color:var(--sub)">DEINE LERNKARTEI</div>
      <div style="margin-top:17px;background:var(--card);border-top:var(--rule);padding:14px 15px 17px">
        <b style="font:700 94px/.95 var(--font-num);color:var(--ac)">12</b>
        <div style="font:700 29px/1.1 var(--font-head)">heute fällig</div>
        <div style="margin:18px 0;border-top:var(--hair);font-size:16px">
          <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair)"><span>Nephrologie</span><b>7</b></div>
          <div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:var(--hair)"><span>Kardiologie</span><b>3</b></div>
          <div style="display:flex;justify-content:space-between;padding:10px 0"><span>Pharmakologie</span><b>2</b></div>
        </div>
        <div style="background:var(--ac);color:var(--onac);padding:15px;font-size:18px;border-radius:var(--radius)">
          <b>Lernen →</b>
        </div>
      </div>
      <div style="margin:0 4px;height:5px;border-top:var(--hair);background:var(--card)"></div>
      <div style="margin:0 8px;height:5px;border-top:var(--hair);background:var(--card)"></div>
      <div style="margin:0 12px;height:5px;border-top:var(--hair);background:var(--card)"></div>
      <div style="font-size:15px;margin-top:17px;color:var(--sub)">Ca. 10 Minuten Lernzeit</div>
    </div>
  </div>
  <div style="margin:21px 21px 0;border-top:var(--rule);padding-top:13px;display:flex;justify-content:space-between;align-items:center">
    <div><b style="font-size:18px">Neue Unterlagen?</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Bis zu 4 Fotos je Stapel</div></div>
    <b style="font-size:24px;color:var(--ac)">↓</b>
  </div>
  <div style="position:absolute;inset:auto 0 0;height:58px;padding-bottom:34px;background:var(--ink);color:var(--onac);display:grid;grid-template-columns:1fr 1fr 112px 1fr 1fr;align-items:center;text-align:center;font-size:14px">
    <b style="text-decoration:underline">Heute</b><span>Stapel</span>
    <b style="background:var(--ac);padding:13px 0;line-height:19px">Skript<br>fotografieren</b>
    <span>Analyse</span><span>Profil</span>
  </div>
</div>
```

### 2-a Quellenabzug: Statt aus einer redaktionellen Fragenbank auszuwählen, kontrolliert man erzeugte Lerninhalte unmittelbar unter dem eigenen fotografierten Skriptausschnitt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;font-size:16px">
      <b>‹ Fotos</b><span style="color:var(--sub)">2 von 4 Fotos</span>
    </div>
    <div style="display:flex;gap:8px;margin:22px 0 18px;font-size:15px">
      <span style="flex:1;border-top:var(--rule);padding-top:6px">1 Aufnahme</span>
      <span style="flex:1;border-top:var(--rule);padding-top:6px">2 Auswertung</span>
      <b style="flex:1;border-top:var(--rule);border-color:var(--ac);color:var(--ac);padding-top:6px">3 Prüfen</b>
    </div>
    <div style="font:700 37px/1 var(--font-head)">NEPHROLOGIE</div>
    <div style="font-size:17px;margin:7px 0 17px">8 Karten und 3 Fallfragen erstellt</div>
    <div style="background:var(--ink);padding:13px 14px 15px;color:var(--onac)">
      <div style="display:flex;justify-content:space-between;font-size:14px;margin-bottom:10px">
        <b>FOTO 1 · DEINE VORLAGE</b><span>Vergrößern ↗</span>
      </div>
      <div style="background:var(--card);color:var(--ink);padding:12px 15px;transform:rotate(-1deg);font-size:15px;line-height:1.45">
        <b style="font-size:17px">4.2 Schleifendiuretika</b>
        <div style="border-top:var(--hair);margin:5px 0"></div>
        <span style="background:var(--tint)">Furosemid hemmt den Na⁺-K⁺-2Cl⁻-Cotransporter (NKCC2)</span> im dicken aufsteigenden Ast der Henle-Schleife.
      </div>
    </div>
    <div style="display:flex;margin-top:20px;align-items:end;font-size:15px">
      <b style="background:var(--card);padding:10px 18px;border-top:var(--rule);border-color:var(--ac)">Karte 1 / 8</b>
      <span style="padding:10px 16px;color:var(--sub)">3 Fallfragen</span>
    </div>
    <div style="background:var(--card);padding:15px 17px 17px">
      <b style="font-size:21px;line-height:1.25">Welchen Transporter hemmt Furosemid?</b>
      <div style="border-top:var(--hair);padding-top:12px;margin-top:13px;font-size:18px;line-height:1.35">
        Den Na⁺-K⁺-2Cl⁻-Cotransporter <b>(NKCC2).</b>
      </div>
      <div style="margin-top:13px;color:var(--ac2);font-size:15px">
        <b>Quelle:</b> Foto 1 · Abschnitt 4.2
      </div>
      <div style="display:flex;justify-content:space-between;margin-top:17px;padding-top:12px;border-top:var(--hair);font-size:16px">
        <b>Bearbeiten</b><b style="color:var(--warn)">Verwerfen</b><b>Weiter ›</b>
      </div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:12px;line-height:1.35">KI-Auswertung abgeschlossen. Vor dem Lernen mit der Vorlage abgleichen.</div>
  </div>
  <div style="position:absolute;inset:auto 0 0;padding:13px 20px 35px;background:var(--card);border-top:var(--hair)">
    <div style="display:flex;justify-content:space-between;align-items:center;gap:14px">
      <b style="font-size:16px">Abbrechen</b>
      <b style="flex:1;background:var(--ac);color:var(--onac);padding:16px 12px;text-align:center;border-radius:var(--radius);font-size:17px">11 Inhalte speichern</b>
    </div>
  </div>
</div>
```

### 2-b Lektoratsbogen: Eine fortlaufende Korrekturansicht verbindet Foto, Fundstelle und KI-Erzeugnis durch einen gemeinsamen nummerierten Rand statt durch Bibliotheksfilter und Sitzungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--card);padding:52px 20px 17px;border-bottom:var(--rule)">
    <div style="display:flex;justify-content:space-between;font-size:16px">
      <b>‹ Aufnahme</b><b style="color:var(--ac2)">Stapel umbenennen</b>
    </div>
    <div style="font:700 37px/1 var(--font-head);margin-top:17px">ELEKTROLYTE</div>
    <div style="display:flex;gap:9px;margin-top:16px">
      <div style="flex:1;padding:8px;background:var(--bg);border-bottom:var(--rule);border-color:var(--ac)">
        <b style="font-size:13px">01 · Kalium</b>
        <div style="margin-top:5px;border-top:var(--hair);padding-top:4px;font-size:12px">Hämolyse …</div>
      </div>
      <div style="flex:1;padding:8px;background:var(--bg)">
        <b style="font-size:13px">02 · Natrium</b>
        <div style="margin-top:5px;border-top:var(--hair);padding-top:4px;font-size:12px">Osmolalität …</div>
      </div>
      <div style="flex:1;padding:8px;border:var(--hair);font-size:14px;color:var(--sub)">Weiteres Foto<br><b>2 / 4</b></div>
    </div>
    <div style="margin-top:12px;font-size:14px;color:var(--warn)">Nur Lernmaterial. Keine Patientendaten fotografieren.</div>
  </div>
  <div style="padding:18px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:15px">
      <b style="font:700 27px/1 var(--font-head)">AUS FOTO 01</b>
      <span style="font-size:15px">4 Karten · 2 Fragen</span>
    </div>
    <div style="display:grid;grid-template-columns:41px 1fr;background:var(--card)">
      <b style="font:700 26px/1 var(--font-num);color:var(--ac2);padding:15px 7px;background:var(--tint)">01</b>
      <div style="padding:14px 13px">
        <div style="font-size:14px;color:var(--sub)">KARTE · Bearbeiten</div>
        <b style="display:block;font-size:18px;margin:6px 0">Was ist eine Pseudohyperkaliämie?</b>
        <div style="font-size:16px;line-height:1.3">Ein falsch hoher Kalium-Messwert.</div>
        <div style="margin-top:9px;background:var(--bg);padding:8px;font-size:14px;border-left:var(--rule);border-color:var(--ac2)">
          <b>Foto 01:</b> „… kann zu falsch hohen Kaliumwerten führen.“
        </div>
        <div style="margin-top:9px;text-align:right;color:var(--warn);font-size:15px">Verwerfen</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:41px 1fr;background:var(--card);margin-top:11px">
      <b style="font:700 26px/1 var(--font-num);padding:15px 7px;background:var(--tint);color:var(--ac2)">02</b>
      <div style="padding:13px">
        <div style="font-size:14px;color:var(--sub)">FALLFRAGE · Bearbeiten</div>
        <b style="display:block;font-size:18px;margin:6px 0">Eine Probe ist hämolytisch. Welcher Wert kann erhöht erscheinen?</b>
        <div style="font-size:15px;color:var(--ac2)"><b>Foto 01:</b> „Hämolyse … Kaliumwerte“</div>
        <div style="display:flex;justify-content:space-between;margin-top:12px;font-size:15px">
          <b>Antworten prüfen ›</b><span style="color:var(--warn)">Verwerfen</span>
        </div>
      </div>
    </div>
    <div style="font-size:15px;margin-top:15px;color:var(--sub)">Weitere 4 Ergebnisse aus Foto 01 ↓</div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--ink);color:var(--onac);padding:13px 20px 34px;display:flex;align-items:center;justify-content:space-between">
    <div style="font-size:15px"><b>2 Fotos</b><br>11 Inhalte</div>
    <b style="background:var(--ac);padding:16px 19px;font-size:17px;border-radius:var(--radius)">Stapel speichern →</b>
  </div>
</div>
```

**[E] Strenger Einwand zum Fotoablauf:** Ein Kamerahinweis und eine Aufforderung an die KI, Namen nicht zu übernehmen, sind kein ausreichender Schutz vor der Übermittlung von Patientendaten. Zu diesem Zeitpunkt hat die KI die Eingabe bereits erhalten. Ich würde vor der Übermittlung eine lokale Sichtprüfung und Zuschneidemöglichkeit vorsehen, möglichst ergänzt durch lokale Erkennung verdächtiger personenbezogener Angaben. Beide Entwürfe zeigen den Ergebniszustand; diese vorherige Kontrollstufe ist zusätzlich erforderlich.

### 3-a Antwortbogen: Eine zweiteilige Lernkarte mit seitlicher Buchstabenspalte, aufgeschlagener Originalquelle und eigener Wiederholungsentscheidung ersetzt den bibliotheksverlinkten Fragebildschirm.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 19px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:16px">
      <b>‹ Beenden</b><span>Nephrologie</span><b>04 / 12</b>
    </div>
    <div style="display:flex;gap:4px;margin-top:13px">
      <i style="height:4px;background:var(--ac2);flex:3"></i>
      <i style="height:4px;background:var(--ac);flex:1"></i>
      <i style="height:4px;background:var(--line);flex:8"></i>
    </div>
    <div style="margin-top:20px;display:flex;align-items:end">
      <b style="background:var(--ink);color:var(--onac);padding:6px 13px;font-size:14px">FALLFRAGE</b>
      <span style="font-size:14px;padding:6px 12px;color:var(--sub)">Lernmodus · eine Antwort</span>
    </div>
    <div style="padding:16px 15px;background:var(--card)">
      <div style="font-size:19px;line-height:1.3">
        Am Nephronmodell soll NKCC2 im dicken aufsteigenden Ast gehemmt werden. <b>Welcher Wirkstoff passt?</b>
      </div>
      <div style="margin-top:14px;border-top:var(--rule);font-size:17px">
        <div style="display:flex;justify-content:space-between;padding:9px 10px;border-bottom:var(--hair)">
          <span>Amilorid</span><b>A</b>
        </div>
        <div style="display:flex;justify-content:space-between;padding:9px 10px;border-bottom:var(--hair)">
          <span>Hydrochlorothiazid</span><b>B</b>
        </div>
        <div style="display:flex;justify-content:space-between;padding:9px 10px;background:var(--tint);color:var(--ac2);border-left:var(--rule);border-color:var(--ac2)">
          <b>Furosemid · richtig</b><b>C</b>
        </div>
        <div style="display:flex;justify-content:space-between;padding:9px 10px;border-bottom:var(--hair)">
          <span>Spironolacton</span><b>D</b>
        </div>
        <div style="display:flex;justify-content:space-between;padding:9px 10px;border-bottom:var(--hair)">
          <span>Acetazolamid</span><b>E</b>
        </div>
      </div>
    </div>
    <div style="margin-top:16px;display:grid;grid-template-columns:32px 1fr">
      <b style="font:700 28px/1 var(--font-head);color:var(--ac2)">C</b>
      <div>
        <b style="font-size:17px">Warum Furosemid?</b>
        <div style="font-size:16px;line-height:1.35;margin-top:5px">Es hemmt den Na⁺-K⁺-2Cl⁻-Cotransporter im dicken aufsteigenden Ast.</div>
      </div>
    </div>
    <div style="margin-top:14px;background:var(--card);border-left:var(--rule);border-color:var(--ac2);padding:11px 13px">
      <div style="display:flex;justify-content:space-between;color:var(--ac2);font-size:14px">
        <b>DEIN FOTO 1 · ABSCHNITT 4.2</b><b>↗</b>
      </div>
      <div style="font-size:15px;line-height:1.35;margin-top:6px">„Furosemid hemmt den … <span style="background:var(--tint)">NKCC2 im dicken aufsteigenden Ast</span> …“</div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:9px">Fallrahmen und Antwortalternativen: KI-generiert.</div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--card);border-top:var(--rule);padding:13px 18px 34px">
    <b style="font-size:16px">Wie sicher warst du?</b>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px;margin-top:11px;font-size:16px;text-align:center">
      <b style="padding:15px 0;color:var(--warn);border:var(--hair);border-radius:var(--radius)">Nochmal</b>
      <b style="padding:15px 0;border:var(--hair);border-radius:var(--radius)">Knapp</b>
      <b style="padding:15px 0;background:var(--ac2);color:var(--onac);border-radius:var(--radius)">Sicher</b>
    </div>
  </div>
</div>
```

### 3-b Korrekturrand: Eine untereinander gesetzte Gegenüberstellung von eigener und richtiger Antwort rückt die Fehlerkorrektur mit Fotobeleg vor das bloße Durcharbeiten einer Fragenbank.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:51px 20px 18px">
    <div style="display:flex;justify-content:space-between;font-size:15px">
      <span>‹ Runde verlassen</span><b>06 / 12</b>
    </div>
    <div style="margin-top:17px;font:700 30px/1 var(--font-head)">KALIUM IM LABOR</div>
    <div style="font-size:18px;line-height:1.35;margin-top:10px">Im Praktikum ist nur die hämolytische Probe auffällig kaliumreich. Was erklärt den Unterschied?</div>
  </div>
  <div style="padding:16px 19px 0">
    <div style="background:var(--card);border-top:var(--rule)">
      <div style="display:grid;grid-template-columns:39px 1fr;align-items:center;border-bottom:var(--hair);font-size:16px">
        <b style="padding:9px 12px;background:var(--bg)">A</b><span style="padding:0 10px">Verdünnung der Probe</span>
      </div>
      <div style="display:grid;grid-template-columns:39px 1fr;align-items:center;border-bottom:var(--hair);font-size:16px;color:var(--warn)">
        <b style="padding:10px 12px;background:var(--bg)">B</b>
        <div style="padding:5px 10px"><b>Kaliumabbau</b> · deine Wahl</div>
      </div>
      <div style="display:grid;grid-template-columns:39px 1fr;align-items:center;border-bottom:var(--hair);font-size:16px">
        <b style="padding:9px 12px;background:var(--bg)">C</b><span style="padding:0 10px">Vermehrte Wasserbindung</span>
      </div>
      <div style="display:grid;grid-template-columns:39px 1fr;align-items:center;background:var(--tint);color:var(--ac2);font-size:16px">
        <b style="padding:12px;background:var(--ac2);color:var(--onac)">D</b><b style="padding:5px 10px">Kaliumfreisetzung · richtig</b>
      </div>
      <div style="display:grid;grid-template-columns:39px 1fr;align-items:center;font-size:16px">
        <b style="padding:9px 12px;background:var(--bg)">E</b><span style="padding:0 10px">Natriumverlust der Probe</span>
      </div>
    </div>
    <div style="display:flex;align-items:baseline;gap:13px;margin-top:19px">
      <b style="font:700 32px/1 var(--font-head);color:var(--ac)">B → D</b>
      <b style="font:700 25px/1 var(--font-head)">KORREKTUR</b>
    </div>
    <div style="font-size:17px;line-height:1.35;margin-top:8px">Bei der Hämolyse wird Kalium aus den Zellen freigesetzt. Der Messwert kann dadurch falsch hoch sein.</div>
    <div style="margin-top:12px;background:var(--card);padding:10px 12px;border-left:var(--rule);border-color:var(--ac2)">
      <b style="color:var(--ac2);font-size:14px">FOTO 01 · LABORPRAKTIKUM ↗</b>
      <div style="font-size:15px;margin-top:5px;line-height:1.3">„Hämolyse führt zur Freisetzung von Kalium und ggf. zu falsch hohen Messwerten.“</div>
    </div>
    <div style="margin-top:11px;font-size:14px;line-height:1.3;color:var(--warn)">
      <b>Ergänzung, nicht aus Ihrer Vorlage – bitte im Lehrbuch prüfen:</b> Der Effekt wird auch als Pseudohyperkaliämie bezeichnet.
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;padding:12px 19px 34px;background:var(--card);border-top:var(--rule)">
    <div style="display:flex;justify-content:space-between;font-size:15px;margin-bottom:11px">
      <b>Wiederholung</b><span style="color:var(--sub)">Empfohlen: Nochmal</span>
    </div>
    <div style="display:flex;gap:7px;text-align:center;font-size:16px">
      <b style="flex:1.2;background:var(--ac);color:var(--onac);padding:15px 0;border-radius:var(--radius)">Nochmal</b>
      <b style="flex:1;padding:15px 0;border:var(--hair)">Knapp</b>
      <b style="flex:1;padding:15px 0;border:var(--hair)">Sicher</b>
    </div>
  </div>
</div>
```

**[E] Widerspruch zum Soll-Konzept:** Die Kennzeichnung allein genügt nicht, wenn eine KI-Antwort unbelegt oder die Fundstelle falsch ist. Ich würde drei ausdrücklich unterschiedliche Zustände verwenden:

| Zustand | Darstellung | Verhalten |
|---|---|---|
| Aussage im Foto gefunden | Fundstelle und fotografierter Ausschnitt | Regulär lernbar |
| Zusätzliche KI-Aussage | Vollständiger Ergänzungshinweis unmittelbar an der Aussage | Gesondert prüfbar, nicht stillschweigend der Quelle zugerechnet |
| Fundstelle unklar oder widersprüchlich | „Quelle nicht eindeutig“ | Nicht automatisch in die Lernrunde übernehmen |

Eine richtige Auswahl und eine Selbsteinschätzung sind außerdem zwei verschiedene Datenpunkte. Eine falsch beantwortete Frage darf nicht allein durch Antippen von „Sicher“ statistisch zur richtigen Antwort werden.

### 4-a Registerleiste: Eine beschriftete Aufnahmefläche unterbricht vier textbasierte Register und ersetzt die bibliotheksorientierte Navigation durch einen direkten Erzeugungsweg.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:end">
      <b style="font:700 44px/1 var(--font-head)">STAPEL</b>
      <b style="font-size:16px;color:var(--ac2)">Auswählen</b>
    </div>
    <div style="margin-top:17px;border-bottom:var(--rule);padding:14px 0;display:flex;justify-content:space-between;font-size:17px;color:var(--sub)">
      <span>Eigene Karten durchsuchen</span><b>↗</b>
    </div>
    <div style="margin-top:24px;display:flex;gap:22px;font-size:16px">
      <b style="padding-bottom:7px;border-bottom:var(--rule);border-color:var(--ac)">Zuletzt gelernt</b>
      <span>Nach Fach</span><span>A–Z</span>
    </div>
    <div style="margin-top:24px;display:inline-block;background:var(--ac2);color:var(--onac);padding:7px 14px;font-size:15px"><b>N · NEPHROLOGIE</b></div>
    <div style="background:var(--card);border-top:var(--rule);padding:17px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:700 28px/1 var(--font-head)">ELEKTROLYTE</b><b style="color:var(--ac)">7 fällig</b>
      </div>
      <div style="margin-top:8px;font-size:16px;color:var(--sub)">32 Karten · 12 Fallfragen</div>
      <div style="margin-top:17px;border-top:var(--hair);padding-top:12px;display:flex;justify-content:space-between;font-size:15px">
        <span>Aus 4 Skriptseiten</span><b>Öffnen →</b>
      </div>
    </div>
    <div style="margin:0 5px;height:5px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin:0 10px;height:5px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin-top:23px;display:inline-block;background:var(--tint);color:var(--ac2);padding:7px 14px;font-size:15px"><b>P · PHARMAKOLOGIE</b></div>
    <div style="background:var(--card);padding:16px;border-top:var(--rule)">
      <b style="font:700 25px/1 var(--font-head)">DIURETIKA</b>
      <div style="font-size:16px;margin-top:7px">18 Karten · 6 Fallfragen</div>
    </div>
    <div style="margin-top:26px;border-top:var(--hair);padding-top:15px;display:flex;justify-content:space-between;font-size:16px">
      <span>8 Stapel auf diesem iPhone</span><b>Ordnen</b>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--card);border-top:var(--rule);padding-bottom:34px">
    <div style="display:grid;grid-template-columns:1fr 1fr 112px 1fr 1fr;align-items:stretch;text-align:center;font-size:14px">
      <div style="padding:12px 0">
        <div style="width:19px;height:13px;margin:0 auto 6px;border:var(--rule);border-top:var(--rule)"></div>
        Heute
      </div>
      <b style="background:var(--tint);border-top:var(--rule);border-color:var(--ac);padding:10px 0;color:var(--ac)">
        <span style="display:block;width:21px;height:11px;margin:0 auto 6px;border-top:var(--rule);border-bottom:var(--rule);border-color:var(--ac)"></span>
        Stapel
      </b>
      <div style="background:var(--ac);color:var(--onac);padding:8px 0 9px">
        <div style="width:25px;height:9px;margin:0 auto 4px;border-left:var(--rule);border-right:var(--rule);border-color:var(--onac)"></div>
        <b style="line-height:17px">Skript<br>fotografieren</b>
      </div>
      <div style="padding:12px 0">
        <div style="display:flex;gap:3px;align-items:end;justify-content:center;height:16px;margin-bottom:6px">
          <i style="width:4px;height:7px;background:var(--ink)"></i><i style="width:4px;height:16px;background:var(--ink)"></i><i style="width:4px;height:11px;background:var(--ink)"></i>
        </div>Analyse
      </div>
      <div style="padding:12px 0">
        <div style="width:18px;height:13px;margin:0 auto 6px;border-left:var(--rule);border-bottom:var(--rule)"></div>Profil
      </div>
    </div>
  </div>
</div>
```

### 4-b Werkzeugschiene: Zwei Navigationspaare flankieren eine höhere rechteckige Fototaste auf einer dunklen Arbeitsleiste anstelle fünf gleichwertiger Bibliotheksziele.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 22px 0">
    <div style="display:flex;justify-content:space-between;color:var(--sub);font-size:15px;border-bottom:var(--rule);padding-bottom:11px">
      <b>DEINE SAMMLUNG</b><span>8 Stapel</span>
    </div>
    <div style="font:700 45px/1 var(--font-head);margin-top:21px">LERNKARTEI</div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:20px;font-size:17px">
      <b style="color:var(--ac2)">Nach Fach ↓</b><span>Karten suchen ↗</span>
    </div>
    <div style="margin-top:25px;display:grid;grid-template-columns:48px 1fr">
      <b style="font:700 36px/1 var(--font-head);color:var(--ac2);padding:11px 0">K</b>
      <div style="border-top:var(--rule);padding:13px 0">
        <b style="font-size:20px">Kardiologie</b>
        <div style="margin-top:12px;padding:13px;background:var(--card);font-size:16px">
          <b>Herzinsuffizienz</b>
          <div style="display:flex;justify-content:space-between;margin-top:6px"><span>23 Karten</span><b style="color:var(--ac)">3 fällig</b></div>
        </div>
      </div>
      <b style="font:700 36px/1 var(--font-head);color:var(--ac2);padding:11px 0">N</b>
      <div style="border-top:var(--rule);padding:13px 0">
        <b style="font-size:20px">Nephrologie</b>
        <div style="margin-top:12px;background:var(--card);padding:13px;font-size:16px">
          <b>Elektrolyte</b>
          <div style="margin-top:6px;display:flex;justify-content:space-between"><span>44 Inhalte</span><b style="color:var(--ac)">7 fällig</b></div>
          <div style="margin-top:13px;border-top:var(--hair);padding-top:12px">
            <b>Glomeruläre Filtration</b>
            <div style="color:var(--sub);margin-top:5px">18 Karten · 5 Fragen</div>
          </div>
        </div>
      </div>
      <b style="font:700 36px/1 var(--font-head);color:var(--ac2);padding:11px 0">P</b>
      <div style="border-top:var(--rule);padding-top:13px">
        <b style="font-size:20px">Pharmakologie</b>
        <div style="font-size:16px;margin-top:10px">Diuretika · 24 Inhalte</div>
      </div>
    </div>
    <div style="margin-top:25px;border-top:var(--hair);padding-top:12px;color:var(--sub);font-size:15px">Neue Skriptseite hinzufügen? Unten fotografieren.</div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--ink);color:var(--onac);padding:0 6px 34px">
    <div style="display:grid;grid-template-columns:1fr 1fr 118px 1fr 1fr;text-align:center;align-items:center;font-size:14px">
      <span style="padding:23px 0">Heute</span>
      <b style="padding:19px 0;border-bottom:var(--rule);border-color:var(--onac)">Stapel</b>
      <div style="position:relative;margin-top:-16px;background:var(--ac);padding:12px 0 15px;border-radius:var(--radius)">
        <div style="margin:0 auto 7px;width:24px;height:13px;border:var(--rule);border-color:var(--onac)">
          <div style="margin:3px auto;width:6px;height:6px;background:var(--onac)"></div>
        </div>
        <b style="font-size:15px;line-height:17px">Skript<br>fotografieren</b>
      </div>
      <span style="padding:23px 0">Analyse</span>
      <span style="padding:23px 0">Profil</span>
    </div>
  </div>
</div>
```

**[E] Navigation:** Die Mitte ist eine Aktion, kein fünfter dauerhafter Inhaltsbereich. Nach „Abbrechen“ muss der Nutzer beispielsweise wieder in seinem zuvor geöffneten Stapel landen. Die Fototaste darf nicht wie ein dauerhaft ausgewählter Tab funktionieren.

### 5-a Fächerregister: Einzelne beantwortete Lernkarten bilden ein lesbares Ergebnisregister je Fach statt Prozentbalken und einer Rangordnung gegenüber anderen Studierenden.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:end;border-bottom:var(--rule);padding-bottom:11px">
      <b style="font:700 37px/1 var(--font-head)">LERNSTAND</b>
      <span style="font-size:15px">Fallfragen ↓</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:12px;margin-top:15px">
      <b style="font:700 66px/1 var(--font-num)">23<span style="font-size:38px;color:var(--sub)">/30</span></b>
      <span style="font-size:18px">richtig beantwortet</span>
    </div>
    <div style="font-size:15px;color:var(--sub);margin-top:5px">Die letzten 10 Antworten je Fach</div>
    <div style="display:flex;gap:19px;margin:17px 0;font-size:14px">
      <b style="color:var(--ok)">R = richtig</b><b style="color:var(--warn)">F = falsch</b><span>älter → neuer</span>
    </div>
    <div style="background:var(--card);padding:15px 14px 18px;border-top:var(--rule)">
      <div style="display:flex;justify-content:space-between;font-size:17px"><b>Nephrologie</b><b>6 / 10</b></div>
      <div style="display:flex;gap:4px;margin-top:10px;text-align:center;font:700 17px/33px var(--font-num);color:var(--ok)">
        <b style="flex:1;background:var(--tint)">R</b><b style="flex:1;border:var(--hair);color:var(--warn)">F</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;border:var(--hair);color:var(--warn)">F</b><b style="flex:1;border:var(--hair);color:var(--warn)">F</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;border:var(--hair);color:var(--warn)">F</b><b style="flex:1;background:var(--tint)">R</b>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:17px;margin-top:17px"><b>Kardiologie</b><b>8 / 10</b></div>
      <div style="display:flex;gap:4px;margin-top:10px;text-align:center;font:700 17px/33px var(--font-num);color:var(--ok)">
        <b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;border:var(--hair);color:var(--warn)">F</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;border:var(--hair);color:var(--warn)">F</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:17px;margin-top:17px"><b>Pharmakologie</b><b>9 / 10</b></div>
      <div style="display:flex;gap:4px;margin-top:10px;text-align:center;font:700 17px/33px var(--font-num);color:var(--ok)">
        <b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;border:var(--hair);color:var(--warn)">F</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b><b style="flex:1;background:var(--tint)">R</b>
      </div>
    </div>
    <div style="margin-top:20px;border-left:var(--rule);border-color:var(--ac);padding-left:13px">
      <b style="font:700 24px/1 var(--font-head)">ALS NÄCHSTES</b>
      <div style="font-size:17px;margin-top:7px"><b>Hyperkaliämie</b> · 3 Fehler zuletzt</div>
      <div style="font-size:15px;color:var(--sub);margin-top:5px">Wiederhole zuerst diese drei Fallfragen.</div>
    </div>
    <div style="margin-top:15px;background:var(--ac);color:var(--onac);padding:15px 17px;display:flex;justify-content:space-between;font-size:18px;border-radius:var(--radius)">
      <b>Fehler wiederholen</b><b>→</b>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--card);border-top:var(--rule);height:58px;padding-bottom:34px;display:grid;grid-template-columns:1fr 1fr 112px 1fr 1fr;align-items:center;text-align:center;font-size:14px">
    <span>Heute</span><span>Stapel</span>
    <b style="background:var(--ac);color:var(--onac);padding:10px 0;line-height:19px">Skript<br>fotografieren</b>
    <b style="color:var(--ac)">Analyse</b><span>Profil</span>
  </div>
</div>
```

### 5-b Fehlerprotokoll: Ein nach Wiederholungsbedarf sortiertes Themenprotokoll mit aufklappbarer Fächerbilanz ersetzt die vergleichende Leistungsübersicht des Marktführers.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--card);padding:54px 21px 19px">
    <div style="display:flex;justify-content:space-between;align-items:baseline">
      <b style="font:700 34px/1 var(--font-head)">FEHLERPROTOKOLL</b>
      <span style="font-size:15px">7 Tage ↓</span>
    </div>
    <div style="margin-top:17px;display:grid;grid-template-columns:82px 1fr;align-items:center">
      <b style="font:700 84px/.95 var(--font-num);color:var(--ac)">7</b>
      <div style="font-size:19px;line-height:1.25">
        offene Fehler<br><span style="font-size:16px;color:var(--sub)">aus 30 beantworteten Fragen</span>
      </div>
    </div>
  </div>
  <div style="padding:19px 21px">
    <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--sub);padding-bottom:8px;border-bottom:var(--rule)">
      <b>THEMA</b><b>FEHLFRAGEN</b>
    </div>
    <div style="display:grid;grid-template-columns:1fr 94px;gap:12px;align-items:center;padding:15px 0;border-bottom:var(--hair)">
      <div><b style="font-size:20px">Hyperkaliämie</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Nephrologie</div></div>
      <div style="display:flex;gap:4px;font:700 17px/38px var(--font-num);text-align:center;color:var(--onac)">
        <b style="flex:1;background:var(--ac)">1</b><b style="flex:1;background:var(--ac)">2</b><b style="flex:1;background:var(--ac)">3</b>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 94px;gap:12px;align-items:center;padding:14px 0;border-bottom:var(--hair)">
      <div><b style="font-size:19px">Herzinsuffizienz</b><div style="font-size:15px;color:var(--sub);margin-top:3px">Kardiologie</div></div>
      <div style="display:flex;gap:4px;font:700 17px/38px var(--font-num);text-align:center;color:var(--onac)">
        <b style="width:28px;background:var(--ac2)">1</b><b style="width:28px;background:var(--ac2)">2</b>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-bottom:var(--hair);font-size:17px">
      <span>Filtration · Nephrologie</span><b>1</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:14px 0;border-bottom:var(--hair);font-size:17px">
      <span>Diuretika · Pharmakologie</span><b>1</b>
    </div>
    <div style="margin-top:19px;background:var(--tint);color:var(--ac2);padding:13px 15px">
      <b style="font-size:16px">TREFFER JE FACH</b>
      <div style="display:grid;grid-template-columns:1fr 1fr 1fr;margin-top:10px;font-size:14px">
        <div>Niere<br><b style="font:700 28px/1 var(--font-num)">6 / 10</b></div>
        <div>Herz<br><b style="font:700 28px/1 var(--font-num)">8 / 10</b></div>
        <div>Pharma<br><b style="font:700 28px/1 var(--font-num)">9 / 10</b></div>
      </div>
    </div>
    <div style="margin-top:17px;display:flex;justify-content:space-between;align-items:center">
      <div style="font-size:15px"><span style="color:var(--sub)">Als Nächstes</span><br><b>Hyperkaliämie</b></div>
      <b style="padding:15px 18px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">3 Fragen lernen →</b>
    </div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--card);border-top:var(--rule);height:58px;padding-bottom:34px;display:grid;grid-template-columns:1fr 1fr 112px 1fr 1fr;align-items:center;text-align:center;font-size:14px">
    <span>Heute</span><span>Stapel</span>
    <b style="background:var(--ac);color:var(--onac);padding:10px 0;line-height:19px">Skript<br>fotografieren</b>
    <b style="color:var(--ac)">Analyse</b><span>Profil</span>
  </div>
</div>
```

**[S] Produktlogik:** Trefferquote bei Fallfragen, Selbsteinschätzung bei Karteikarten und Fälligkeit sind unterschiedliche Messgrößen. Die vorgeschlagene Analyse darf sie nicht in einen scheinbar präzisen gemeinsamen „Wissensstand“ umrechnen.

**[E]** Bei nur zwei beantworteten Fragen würde ich beispielsweise „1 von 2 richtig · noch wenig Daten“ anzeigen, nicht „50 % beherrscht“. Auch eine geschätzte Bestehenswahrscheinlichkeit würde ich in Fassung 1 nicht anbieten.

### 6-a Prüfungsakte: Statt eines allgemeinen Kontobereichs steht ein editierbarer Prüfungsauftrag über einem kompakten Einstellungsverzeichnis ohne Kontozwang.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:end">
      <b style="font:700 39px/1 var(--font-head)">PROFIL</b>
      <span style="font-size:15px;color:var(--sub)">Ohne Konto</span>
    </div>
    <div style="margin-top:22px;display:inline-block;padding:7px 13px;background:var(--ac2);color:var(--onac);font-size:14px"><b>01 · DEINE PRÜFUNG</b></div>
    <div style="background:var(--card);border-top:var(--rule);padding:14px 16px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <b style="font:700 28px/1 var(--font-head)">M2-EXAMEN</b><b style="color:var(--ac2);font-size:15px">Ändern</b>
      </div>
      <div style="font:700 41px/1 var(--font-num);margin-top:9px">15.04.2027</div>
      <div style="font-size:15px;color:var(--sub);margin-top:7px">Humanmedizin · noch 121 Tage</div>
    </div>
    <div style="margin-top:22px;font-size:14px;color:var(--sub);padding-bottom:7px;border-bottom:var(--rule)"><b>02 · LERNALLTAG</b></div>
    <div style="font-size:17px">
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair)">
        <span>Tagesziel</span><b>20 Minuten ›</b>
      </div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair)">
        <span>Erinnerung</span><b>18:30 Uhr ›</b>
      </div>
      <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair)">
        <span>Sprache</span><b>Wie das iPhone ›</b>
      </div>
    </div>
    <div style="margin-top:20px;font-size:14px;color:var(--sub);padding-bottom:7px;border-bottom:var(--rule)"><b>03 · ABO UND DATEN</b></div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0;border-bottom:var(--hair)">
      <div><b style="font-size:18px">Premium</b><div style="font-size:15px;color:var(--sub);margin-top:4px">Gratis · 1 von 3 Fotos übrig</div></div>
      <b style="font-size:16px;color:var(--ac2)">Ansehen ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;padding:13px 0;font-size:17px">
      <b>Datenschutz</b><b>›</b>
    </div>
    <div style="background:var(--card);padding:11px 13px;font-size:15px;line-height:1.3;border-left:var(--rule);border-color:var(--ac2)">
      Lernstand auf diesem iPhone. Fotos werden zur KI-Auswertung übertragen.
    </div>
    <div style="margin-top:13px;font-size:16px"><b>Lernhilfe, keine Diagnose.</b></div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--card);border-top:var(--rule);height:58px;padding-bottom:34px;display:grid;grid-template-columns:1fr 1fr 112px 1fr 1fr;align-items:center;text-align:center;font-size:14px">
    <span>Heute</span><span>Stapel</span>
    <b style="background:var(--ac);color:var(--onac);padding:10px 0;line-height:19px">Skript<br>fotografieren</b>
    <span>Analyse</span><b style="color:var(--ac)">Profil</b>
  </div>
</div>
```

### 6-b Lernvertrag: Ein persönlicher Tagesplan mit getrenntem Bereich für Daten und Nutzungsumfang ersetzt die übliche identitäts- und kontobezogene Profilhierarchie.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="background:var(--ink);color:var(--onac);padding:54px 21px 23px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font:700 31px/1 var(--font-head)">MEIN LERNPLAN</b>
      <span style="font-size:15px">Bearbeiten ›</span>
    </div>
    <div style="display:flex;gap:18px;margin-top:19px;align-items:center">
      <b style="font:700 72px/.95 var(--font-num)">20</b>
      <div style="font-size:18px;line-height:1.35">Minuten täglich<br><span style="font-size:15px">Erinnerung um 18:30 Uhr</span></div>
    </div>
    <div style="margin-top:15px;padding-top:12px;border-top:var(--hair);display:flex;justify-content:space-between;font-size:17px">
      <b>M2-Examen</b><b>15.04.2027 ›</b>
    </div>
  </div>
  <div style="padding:20px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:var(--rule);padding-bottom:11px">
      <b style="font:700 26px/1 var(--font-head)">NUTZUNG</b><b style="font-size:15px">Gratis</b>
    </div>
    <div style="display:grid;grid-template-columns:99px 1fr;gap:14px;align-items:center;margin:16px 0">
      <div style="display:flex;gap:5px;font:700 18px/41px var(--font-num);text-align:center">
        <b style="flex:1;background:var(--ac2);color:var(--onac)">1</b>
        <b style="flex:1;background:var(--ac2);color:var(--onac)">2</b>
        <b style="flex:1;border:var(--hair)">3</b>
      </div>
      <div style="font-size:16px;line-height:1.3"><b>1 Foto übrig</b><br>in diesem Monat</div>
    </div>
    <div style="background:var(--card);padding:13px 15px">
      <div style="display:flex;justify-content:space-between;font-size:17px">
        <b>Premium entdecken</b><b style="color:var(--ac)">→</b>
      </div>
      <div style="font-size:15px;line-height:1.35;margin-top:6px;color:var(--sub)">Mehr Fotos, Prüfungsmodus und Fahrplan. Deine bisherigen Karten bleiben gratis lernbar.</div>
    </div>
    <div style="margin-top:22px;font:700 25px/1 var(--font-head);border-bottom:var(--rule);padding-bottom:9px"><b>APP UND DATEN</b></div>
    <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair);font-size:17px">
      <span>Sprache</span><b>Deutsch ›</b>
    </div>
    <div style="display:flex;justify-content:space-between;padding:13px 0;border-bottom:var(--hair);font-size:17px">
      <b>Datenschutz und KI</b><b>›</b>
    </div>
    <div style="margin-top:12px;font-size:15px;line-height:1.35;color:var(--sub)">Kein Konto. Lernstand lokal. Für die Auswertung werden deine Fotos an die KI übertragen.</div>
    <div style="margin-top:11px;font-size:16px"><b>Lernhilfe, keine Diagnose.</b></div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--card);border-top:var(--rule);height:58px;padding-bottom:34px;display:grid;grid-template-columns:1fr 1fr 112px 1fr 1fr;align-items:center;text-align:center;font-size:14px">
    <span>Heute</span><span>Stapel</span>
    <b style="background:var(--ac);color:var(--onac);padding:10px 0;line-height:19px">Skript<br>fotografieren</b>
    <span>Analyse</span><b style="color:var(--ac)">Profil</b>
  </div>
</div>
```

**[E] Abo-Einwand:** „Unbegrenzt Fotos“ ist bei variablen KI-Kosten eine unbewiesene wirtschaftliche Zusage. Deshalb verwende ich in 6-b bewusst keine unbegrenzte Leistungszusage. Vor einer solchen Zusage müssen insbesondere Kosten pro ausgewerteter Seite, intensive Nutzung kurz vor Prüfungen und Mehrfachübermittlungen kalkuliert sein.

**[S]** Die genannten 6,99 €/Monat und 39,99 €/Jahr sind im Soll-Konzept ausdrücklich Annahmen. Ich würde sie nicht als validierte Preise in diese Entwürfe einbauen.

### 7-a Die belegte Lernkarte: Ein einzelner Lernbildschirm zeigt die vollständige Verbindung aus eigenem Skript, daraus erzeugter Frage und persönlicher Wiederholung statt einer redaktionellen Wissensdatenbank.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 21px 0">
    <div style="display:flex;justify-content:space-between;align-items:end;border-bottom:var(--rule);padding-bottom:10px">
      <b style="font:700 30px/1 var(--font-head)">LERNVISITE</b>
      <span style="font-size:15px">04 / 24 · Heute</span>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:19px">
      <span style="font-size:16px">‹ Nephrologie</span>
      <b style="color:var(--ac2);font-size:15px">Karte bearbeiten</b>
    </div>
    <div style="margin-top:20px;display:flex;align-items:end">
      <b style="background:var(--ac2);color:var(--onac);font-size:14px;padding:7px 13px">KARTE 04</b>
      <span style="padding:7px 12px;font-size:14px;color:var(--sub)">Aus deinem Skript</span>
    </div>
    <div style="background:var(--card);border-top:var(--rule);padding:18px 18px 19px">
      <div style="font:700 33px/1.08 var(--font-head)">Wo wirkt Furosemid im Nephron?</div>
      <div style="border-top:var(--hair);margin-top:18px;padding-top:14px">
        <div style="font-size:14px;color:var(--sub);margin-bottom:7px"><b>ANTWORT</b></div>
        <div style="font-size:20px;line-height:1.35">Am <b style="background:var(--tint);color:var(--ac2)">dicken aufsteigenden Ast</b> der Henle-Schleife.</div>
        <div style="font-size:16px;line-height:1.4;margin-top:10px">Dort hemmt es den Na⁺-K⁺-2Cl⁻-Cotransporter NKCC2.</div>
      </div>
    </div>
    <div style="margin:0 4px;height:5px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin:0 8px;height:5px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin:0 12px;height:5px;background:var(--card);border-top:var(--hair)"></div>
    <div style="margin-top:22px;display:flex;justify-content:space-between;align-items:end">
      <b style="font:700 25px/1 var(--font-head)">DEINE QUELLE</b>
      <b style="font-size:15px;color:var(--ac2)">Foto öffnen ↗</b>
    </div>
    <div style="margin-top:10px;display:grid;grid-template-columns:46px 1fr;background:var(--ink);padding:13px 13px 13px 0">
      <div style="color:var(--onac);font:700 24px/1 var(--font-num);text-align:center;padding-top:9px">01</div>
      <div style="background:var(--card);padding:12px 14px;transform:rotate(-1deg);font-size:15px;line-height:1.4">
        <b>4.2 Schleifendiuretika</b>
        <div style="margin:5px 0;border-top:var(--hair)"></div>
        Furosemid hemmt den NKCC2 im <span style="background:var(--tint)">dicken aufsteigenden Ast der Henle-Schleife.</span>
      </div>
    </div>
    <div style="margin-top:11px;font-size:15px;color:var(--sub)">Pharmakologie · Vorlesung 8 · Foto 1</div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--card);border-top:var(--rule);padding:14px 20px 34px">
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:18px">Wie sicher warst du?</b>
      <span style="font-size:14px;color:var(--sub)">Wiederholung</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px;margin-top:12px;text-align:center;font-size:17px">
      <b style="padding:16px 0;border:var(--hair);color:var(--warn);border-radius:var(--radius)">Nochmal</b>
      <b style="padding:16px 0;border:var(--hair);border-radius:var(--radius)">Knapp</b>
      <b style="padding:16px 0;background:var(--ac2);color:var(--onac);border-radius:var(--radius)">Sicher</b>
    </div>
  </div>
</div>
```

### 7-b Vom Skript zur Prüfung: Eine einzige aufgeschlagene Skriptseite mit zwei sichtbar daraus abgeleiteten Lernformaten inszeniert die Erzeugung statt die Auswahl vorhandener Fachinhalte.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:52px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:end">
      <b style="font:700 29px/1 var(--font-head)">LERNVISITE</b>
      <span style="font-size:15px">‹ Zu den Stapeln</span>
    </div>
    <div style="margin-top:20px;border-top:var(--rule);padding-top:15px">
      <b style="font:700 37px/1 var(--font-head)">ELEKTROLYTE</b>
      <div style="font-size:16px;margin-top:6px;color:var(--sub)">Aus 2 Fotos · 8 Karten · 3 Fallfragen</div>
    </div>
    <div style="margin-top:16px;background:var(--ink);padding:12px 15px 15px">
      <div style="display:flex;justify-content:space-between;color:var(--onac);font-size:14px;margin-bottom:10px">
        <b>DEIN SKRIPT · FOTO 01</b><span>Öffnen ↗</span>
      </div>
      <div style="background:var(--card);padding:13px 15px;transform:rotate(-1deg);font-size:15px;line-height:1.4">
        <b style="font-size:18px">2.3 Kalium und Hämolyse</b>
        <div style="border-top:var(--hair);margin:6px 0"></div>
        Bei Hämolyse wird <span style="background:var(--tint)">Kalium aus den Zellen freigesetzt.</span> Der Messwert kann dadurch falsch erhöht sein.
      </div>
    </div>
    <div style="margin-left:17px;height:22px;border-left:var(--rule);border-color:var(--ac2)"></div>
    <div style="display:grid;grid-template-columns:35px 1fr">
      <div style="border-right:var(--rule);border-color:var(--ac2);margin-right:16px"></div>
      <div>
        <div style="background:var(--card);padding:13px 15px;border-top:var(--rule)">
          <div style="display:flex;justify-content:space-between;color:var(--ac2);font-size:14px">
            <b>KARTE 01</b><span>Quelle: Foto 01</span>
          </div>
          <b style="display:block;font-size:18px;line-height:1.25;margin-top:9px">Was kann Hämolyse beim Kalium-Messwert bewirken?</b>
          <div style="margin-top:9px;border-top:var(--hair);padding-top:9px;font-size:17px">Einen falsch hohen Messwert.</div>
        </div>
        <div style="margin-top:14px;background:var(--card);padding:13px 15px;border-top:var(--rule);border-color:var(--ac2)">
          <div style="display:flex;justify-content:space-between;color:var(--ac2);font-size:14px">
            <b>FALLFRAGE 01</b><span>Quelle: Foto 01</span>
          </div>
          <div style="font-size:17px;line-height:1.3;margin-top:8px">Zwei Proben werden verglichen. Eine ist hämolytisch. Welche Abweichung ist zu erwarten?</div>
          <div style="display:flex;justify-content:space-between;margin-top:12px;color:var(--ac2);font-size:15px">
            <b>A – E</b><b>Frage öffnen →</b>
          </div>
        </div>
      </div>
    </div>
    <div style="font-size:14px;color:var(--sub);margin-top:13px">KI-generierte Lernformen · Fundstellen im eigenen Foto</div>
  </div>
  <div style="position:absolute;inset:auto 0 0;background:var(--card);padding:13px 20px 34px;border-top:var(--rule)">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:11px;font-size:15px">
      <b>M2-Examen · 15.04.2027</b><span>121 Tage</span>
    </div>
    <div style="background:var(--ac);color:var(--onac);display:flex;justify-content:space-between;padding:16px 18px;font-size:18px;border-radius:var(--radius)">
      <b>Diesen Stapel lernen</b><b>→</b>
    </div>
  </div>
</div>
```

---

## 3. Empfehlung je Bildschirm mit Begründung nach A–F

### Bewertungsmaßstab

**[S]** Vorgegeben sind die Gewichte, nicht die Bedeutungen der sechs Kriterien. Ich erfinde deshalb keine angeblich bereits vereinbarte Bewertungsdefinition.

Für eine dennoch entscheidungsfähige Auswertung verwende ich folgendes **vorläufiges Ersatzraster [E]**:

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| **A – Produktnutzen** | 25 % | Versteht der Nutzer unmittelbar, welchen Nutzen die App liefert und welche Aufgabe er erledigen kann? |
| **B – Eigenständigkeit** | 20 % | Ist der Aufbau gegenüber dem beschriebenen Marktführer und üblichen KI-App-Schablonen eigenständig? |
| **C – Bedienung** | 15 % | Sind Hauptaktion, nächste Handlung, Orientierung und Fehlerkorrektur verständlich? |
| **D – Markenbildung** | 10 % | Entsteht eine charakteristische, wiedererkennbare Lernvisite-Gestaltung? |
| **E – Lesbarkeit und Vertrauen** | 20 % | Sind Lernstoff, Quellen, Datenlage und wichtige Hinweise lesbar und eindeutig? |
| **F – Umsetzbarkeit** | 10 % | Funktioniert die Richtung voraussichtlich mit acht Sprachen, großen Textgrößen und vertretbarem Entwicklungsaufwand? |

Skala: 1 bis 10 Punkte je Kriterium. Die Gesamtnote ist das gewichtete arithmetische Mittel. **Alle Einzelnoten sind Experteneinschätzungen, keine gemessenen Nutzerdaten.**

### 3.1 Bewertungsmatrix

| Bildschirm | Variante | A | B | C | D | E | F | Gewichtet / 10 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 1 Start | **a Tagesstapel** | 10 | 9 | 10 | 10 | 9 | 9 | **9,50** |
| | b Randfahrplan | 9 | 10 | 8 | 10 | 8 | 6 | 8,65 |
| 2 Foto | **a Quellenabzug** | 10 | 10 | 9 | 9 | 9 | 8 | **9,35** |
| | b Lektoratsbogen | 9 | 10 | 8 | 9 | 8 | 7 | 8,65 |
| 3 Lernen | **a Antwortbogen** | 10 | 8 | 9 | 9 | 9 | 8 | **8,95** |
| | b Korrekturrand | 9 | 9 | 9 | 9 | 8 | 7 | 8,60 |
| 4 Menüleiste | **a Registerleiste** | 9 | 8 | 9 | 9 | 9 | 8 | **8,70** |
| | b Werkzeugschiene | 9 | 9 | 8 | 9 | 8 | 7 | 8,45 |
| 5 Analyse | a Fächerregister | 9 | 10 | 8 | 10 | 8 | 8 | 8,85 |
| | **b Fehlerprotokoll** | 10 | 9 | 10 | 8 | 9 | 9 | **9,30** |
| 6 Profil | **a Prüfungsakte** | 9 | 8 | 10 | 8 | 10 | 9 | **9,05** |
| | b Lernvertrag | 8 | 9 | 8 | 9 | 9 | 8 | 8,50 |
| 7 Gesamtbild | a Belegte Lernkarte | 9 | 9 | 10 | 10 | 10 | 9 | 9,45 |
| | **b Vom Skript zur Prüfung** | 10 | 10 | 9 | 10 | 9 | 8 | **9,45** |

Bei Bildschirm 7 herrscht rechnerischer Gleichstand. Ich entscheide zugunsten von 7-b, weil das Gesamtbild vor allem das spezifische Produktversprechen transportieren muss.

### 3.2 Entscheidungen je Bildschirm

| Nr. | Wahl | A – Nutzen | B – Eigenständigkeit | C – Bedienung |
|---|---|---|---|---|
| **1** | **a** | Fällige Inhalte und Lernzeit werden sofort verständlich. | Stapel und Prüfungslineal statt Wissenssuche. | Eine eindeutige Hauptaktion, keine Entscheidung zwischen fünf Lernangeboten. |
| **2** | **a** | Die eigene Vorlage wird sichtbar zum Lerninhalt. | Fotobeleg und Ergebnis stehen in direkter räumlicher Beziehung. | Kontrollieren, bearbeiten, verwerfen und speichern sind klar getrennt. |
| **3** | **a** | Die Abfolge Frage – Erklärung – Beleg – Wiederholung ist verständlich. | Antwortbogen und Quellenabzug statt Artikelverlinkung. | Weniger visuelle Konkurrenz als beim Korrekturrand. |
| **4** | **a** | Die Erzeugung neuer Inhalte bleibt jederzeit erreichbar. | Register und beschriftete Mittelaktion unterscheiden sich von fünf Inhaltszielen. | Ruhiger als die herausragende Werkzeugschiene. |
| **5** | **b** | Beantwortet die entscheidende Frage: Was soll ich jetzt lernen? | Thematisch sortierte Fehler statt Vergleichsstatistik. | Unmittelbarer Start einer passenden Wiederholungsrunde. |
| **6** | **a** | Prüfung, Tagesziel und Datenschutz werden unmittelbar auffindbar. | Prüfungsakte statt persönlicher Kontodarstellung. | Alle zentralen Einstellungen sind einzeln erreichbar. |
| **7** | **b** | Zeigt den vollständigen eigenen Nutzen in einem Bildschirm. | Eine Vorlage, zwei Lernformen, gemeinsame Fundstelle. | Die Verbindung zwischen Erzeugung und Lernen ist anschaulich. |

| Nr. | Wahl | D – Markenbildung | E – Lesbarkeit und Vertrauen | F – Umsetzbarkeit |
|---|---|---|---|---|
| **1** | **a** | Stapelkante und Lineal funktionieren als dauerhafte Signatur. | Große Zahl, danach klare inhaltliche Aufteilung. | Horizontale Zeitachse benötigt weniger sprachabhängige Breite als der Randfahrplan. |
| **2** | **a** | Der dunkle Fotoabzug ist ein starkes wiederkehrendes Element. | Originalmaterial steht in voller Breite über dem Ergebnis. | Einzelprüfung verträgt lange Lerntexte besser als ein enger Ergebnisbogen. |
| **3** | **a** | Registerreiter und Antwortbogen bleiben erkennbar. | Bessere Bedingungen für längere Antwortalternativen und Erklärungen. | Ein durchgängiger vertikaler Lesefluss ist einfacher skalierbar. |
| **4** | **a** | Die zentrale Aufnahmefläche ist ausreichend charakteristisch. | Heller Hintergrund und beschriftete Aktionen reduzieren Missverständnisse. | Weniger Sondergeometrie und einfachere Anpassung an Systembereiche. |
| **5** | **b** | Fehlerprotokoll ist weniger spektakulär, aber sachlich passend. | Konkrete Fehlerzahlen und Themen sind verständlicher als 30 kleine Zeichen. | Themenlisten lassen sich leichter lokalisieren und dynamisch erweitern. |
| **6** | **a** | Übernimmt das Registermotiv unaufdringlich. | Bessere Trennung von Gratisumfang, Daten und medizinischem Hinweis. | Klassische Einstellungszeilen sind für große Schrift einfacher. |
| **7** | **b** | Der sichtbare Ableitungsweg kann zum prägenden Produktmotiv werden. | Quelle und generierte Inhalte bleiben unterscheidbar. | Etwas anspruchsvoller als eine einzelne Lernkarte, aber als Stapelvorschau gerechtfertigt. |

### 3.3 Prüfung des Mindestabstands zum Marktführer

**[S]** Vergleichsgrundlage ist ausschließlich die mitgelieferte Beschreibung. Auf dieser Basis ergibt sich folgende strukturelle Abgrenzung.

**H** = Hauptelement · **A** = Anordnung · **D** = Diagrammart · **K** = Hauptknöpfe · **G** = Gruppierung · **T** = Bildschirmaufteilung.

| Bildschirm | Variante a – abweichende Punkte | Variante b – abweichende Punkte |
|---|---|---|
| 1 Start | **H, A, D, K, G:** Fälligkeitsstapel, Prüfungslineal, direkte Lernaktion | **H, A, D, K, T:** vertikaler Zeitrand und seitlicher Lernauftrag |
| 2 Foto | **H, A, K, G, T:** Originalfoto, Einzelprüfung, Speichern | **H, A, K, G, T:** Fotoindex, erzeugte Inhalte im Korrekturbogen |
| 3 Lernen | **A, K, G, T:** Buchstaben rechts, abgesetzte Quelle, Wiederholungsleiste | **H, A, K, G, T:** Fehlergegenüberstellung, Korrekturrand, Wiederholung |
| 4 Menü | **H, A, K, G:** zentrale Erzeugungsaktion, Registerhierarchie, vier Inhaltsziele | **H, A, K, G, T:** erhöhte Werkzeugtaste zwischen zwei Navigationspaaren |
| 5 Analyse | **H, A, D, K, G:** Einzelergebnisregister, thematische Folgeaktion | **H, A, D, K, G:** Fehlerprotokoll, Themenpriorisierung, direkte Wiederholung |
| 6 Profil | **H, A, G, T:** Prüfung als Kopf, Lernalltag und Daten als getrennte Abschnitte | **H, A, D, G, T:** Tagesziel als Kopf, Fotokontingent und Datenteil |
| 7 Gesamtbild | **H, A, K, G, T:** eigene Lernkarte und Quellenabzug | **H, A, K, G, T:** Skriptseite mit abgeleiteten Lernformaten |

**[E]** Die eigene Mindestabstandsregel erscheint konzeptionell erfüllt. Sie ist aber kein Beweis für eine tatsächliche visuelle Abgrenzung und erst recht kein Nachweis einer App-Store-Freigabe. Am wenigsten belastbar ist der Vergleich beim Profil und beim Fotoablauf, weil für diese Bereiche kein entsprechender AMBOSS-Aufbau beschrieben wurde.

### 3.4 Was ich vor der Umsetzung verbindlich ändern würde

| Priorität | Entscheidung | Strenge Begründung |
|---|---|---|
| **1** | **Quellenbezug als Produktoberfläche, nicht als Zusatzfunktion** | Wenn der Originalausschnitt nur über mehrere Untermenüs erreichbar ist, verschwindet der wichtigste vertrauensbildende Unterschied. |
| **2** | **Fotoübermittlung vor dem Versand kontrollierbar machen** | Ein nachträglicher KI-Hinweis verhindert keine versehentliche Datenübermittlung. |
| **3** | **Fotokontingent und Stapelgröße aufeinander abstimmen** | Drei Gratisfotos pro Monat und vier Fotos pro Stapel sind für Erstnutzer widersprüchlich. Die Kamera muss vor der Aufnahme das tatsächlich verfügbare Kontingent anzeigen. |
| **4** | **Gratis- und Premium-Fahrplan sauber trennen** | Im Einstieg wird ein Fahrplan versprochen, später ist er Premium. Ich würde Prüfungsdatum, Countdown und einfachen Tagesbedarf gratis lassen; den adaptiven Fahrplan als Premiumfunktion ausweisen. |
| **5** | **Karteikarten und Fallfragen getrennt messen** | „Sicher“ ist kein objektiv richtig beantworteter Prüfungsfall. Eine gemeinsame Trefferquote wäre irreführend. |
| **6** | **Keine künstliche Prüfungsreife prognostizieren** | Die App kennt die eigenen Unterlagen, nicht automatisch die Vollständigkeit des benötigten Prüfungsstoffs. |
| **7** | **Übersetzungen im echten Layout prüfen** | Vor allem der mittlere Fotoknopf ist mit acht Sprachen kritisch. 112 Pixel sind ein Entwurfsmaß, keine belastbare Lokalisierungslösung. |
| **8** | **Profil nicht zum Verkaufsbildschirm machen** | Eine Lernhilfe gewinnt Vertrauen durch zugängliche Einstellungen, nachvollziehbare Datenverarbeitung und langfristig nutzbare Karten, nicht durch permanente Abo-Erinnerungen. |

### 3.5 App-Store- und Qualitätsurteil

**[G] Apple:** Nach meinem Kenntnisstand sind insbesondere die Bereiche App Review Guidelines 4.3 (Spam), 4.2 (Mindestfunktionalität), 3.1 (Geschäftsmodelle und Käufe), 5.1 (Datenschutz) sowie 1.4 (mögliche körperliche Schäden und medizinischer Kontext) relevant. Die zum Einreichungszeitpunkt gültigen Fassungen müssen separat geprüft werden.

**[E]** Ich widerspreche der impliziten Vorstellung, ein ausreichend anderer Bildschirmaufbau löse das Problem von Apple 4.3. Apple bewertet nicht anhand der hier definierten sechs Aufbaupunkte. Der stärkere Nachweis eines eigenständigen Produkts ist die zusammenhängende Funktion:

> Eigenes Skript fotografieren → belegte Lerninhalte erzeugen → mit der fotografierten Fundstelle kontrollieren → persönlich wiederholen → auf eine konkrete Prüfung hinarbeiten.

Die Gestaltung muss diese Funktion sichtbar machen, nicht ersetzen.

**[S]** Ebenso folgt aus dem Satz „Lernhilfe, keine Diagnose“ allein keine abschließende Wahrheit über die medizinprodukterechtliche Einordnung. Die im Soll-Konzept vorgesehene Prüfung vor Einreichung ist richtig.

**[E] Technische Abnahme:** Die HTML-Entwürfe sind keine gerenderten oder auf echten Geräten geprüften Produktionsansichten. Vor Freigabe würde ich mindestens Textvergrößerung, VoiceOver, kleine iPhones, echte Skriptfotos, lange Antwortalternativen, alle acht Sprachen, adaptive Dunkeldarstellung und die tatsächlichen Farbkontraste prüfen. Die kleinen Beschriftungen innerhalb der Fotofaksimiles dürfen dabei niemals die einzige lesbare Fassung einer medizinischen Aussage sein.

---

**Meine verbindliche Designempfehlung: Schnittregister mit 1-a · 2-a · 3-a · 4-a · 5-b · 6-a · 7-b.**

Das stärkste einzelne Motiv ist **7-b**, der wichtigste tägliche Bildschirm **1-a**, der entscheidende Vertrauensbildschirm **2-a**. Ich würde diese drei als Erstes mit echten Unterlagen prototypisch umsetzen. Wenn Nutzer darin den Zusammenhang zwischen ihrem Skript, den erzeugten Fragen und der Fundstelle nicht unmittelbar erkennen, ist die Produktidee noch nicht überzeugend genug gestaltet – unabhängig davon, wie gut einzelne Farben und Schriftkombinationen aussehen.
