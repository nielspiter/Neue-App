# Gegenlesen: frage-design-rezepte-entwurf-1

Stand: 2026-12-14 20:41 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-rezepte-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-rezepte-soll.md docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-1.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-2.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-3.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-4.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-5.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-6.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-7.jpg docs/qualitaet/gegenlesen/eingabe/design-rezepte/m-8.jpg · geschätzte Kosten: 0.95 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

### Passzettel

**Inspiration:** Der Abreißbon am Küchenpass trifft auf die kräftige Typografie eines gedruckten Speiseplans – mit klarer Hierarchie, sichtbaren Mengen und einer leuchtenden Markierung für das, was gerade ansteht.

| Merkmal | Entscheidung |
|---|---|
| Überschriften | **Bitter**, Gewicht 700 und 800 – kräftige Slab-Serifen, bewusst keine schmale Versalschrift |
| Leseschrift | **DM Sans**, Gewicht 400, 500 und 700 |
| Zahlen | DM Sans 700 mit Tabellenziffern |
| Farbwelt | Kühles Papierweiß, tiefes Tintenblau, kräftiges Ultramarin, leuchtendes Zitronengelb |
| Markenzeichen 1 | **Tagesfahne:** gelber, rechts eingekerbter Datumsstreifen |
| Markenzeichen 2 | **Minutenbruch:** große Zeitangabe über einem kurzen Strich, darunter die Einheit |
| Gestaltung | Flächen statt Karten, Satzspiegel statt Kachelraster, wenige kräftige Trennlinien, bewusst unterschiedliche Bildschirmkompositionen |
| Bedienung | Ganze Zeilen als Tippflächen, beschriftete Aktionen statt Symbolrätsel, besonders große Bedienelemente beim Kochen |
| Bildstrategie | Kein Fotozwang. Ein Rezept muss auch nach einem reinen Textimport vollständig und hochwertig aussehen. |

```css
:root {
  --bg: #F1F2FA;
  --card: #FFFFFF;
  --ink: #151832;
  --sub: #505573;
  --line: #B5BBD1;
  --hair: 1px solid var(--line);
  --ac: #3026B9;
  --onac: #FFFFFF;
  --ac2: #ECFF68;
  --warn: #A51D48;
  --ok: #006353;
  --tint: #E1E3FF;
  --radius: 5px;
  --rule: 3px solid var(--ink);
  --font: "DM Sans", sans-serif;
  --font-head: "Bitter", serif;
  --font-num: "DM Sans", sans-serif;
}
```

**Einordnung der Sicherheit:**

- **Sicher:** Die acht gelieferten Vergleichsbilder, die funktionalen Anforderungen und die ausgeschlossenen Schriftfamilien. Die Entwürfe verwenden weder deren Fotoaufbau noch deren wiederkehrendes Karten- und Navigationsmuster.
- **Aus dem Gedächtnis:** Bitter und DM Sans sind bei Google Fonts erhältlich und unterstützen lateinische Erweiterungen. Die konkreten einzubindenden Font-Dateien einschließlich polnischer Zeichen würde ich vor Freigabe prüfen.
- **Entwurfsentscheidung:** Farben, Schriftgrößen, Hierarchien und sämtliche Beispielinhalte. Die Rezeptzahlen und Importstände sind Beispieldaten, keine Nutzungsstatistiken.
- **Nicht nachgewiesen:** Lesbarkeit aus 60 cm, tatsächliche Umbrüche aller acht Sprachen und pixelgenaue Darstellung. Dafür braucht es gerenderte Geräteproben. Aus Graustufen-Nachzeichnungen lässt sich außerdem die tatsächliche Farbwelt des Marktführers nicht zuverlässig bestimmen.

Die HTML-Blöcke setzen die obigen Variablen und die im umgebenden Dokument geladenen Schriften voraus. Ein CSS-Pixel steht im Entwurf für einen iPhone-Layoutpunkt. Die Menüleiste liegt auf den vier Hauptseiten; Import, Prüfung, Rezeptlektüre und Kochmodus sind eigenständige Arbeitsansichten. Die statischen Flächen illustrieren die Bedienung, implementieren sie aber nicht.

## 2. Bildschirmvarianten

### 1-a Der heutige Bon: Das unmittelbar anstehende Abendessen wird zur großen Arbeitsfläche, während die gespeicherten Rezepte als typografisches Verzeichnis statt als Fotogitter erscheinen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:46px 20px 12px;display:flex;align-items:center;justify-content:space-between">
    <div style="font:800 30px var(--font-head)">Rezeptheft</div>
    <div style="font-size:16px;font-weight:700;line-height:48px;color:var(--ac)">Profil</div>
  </div>
  <div style="background:var(--ac);color:var(--onac);padding:22px 22px 24px">
    <div style="display:flex;justify-content:space-between;align-items:start">
      <div style="margin-left:-22px;padding:9px 27px 9px 22px;background:var(--ac2);color:var(--ink);font-size:16px;font-weight:700;clip-path:polygon(0 0,100% 0,91% 50%,100% 100%,0 100%)">Montag · 14. Dez.</div>
      <div style="width:58px;text-align:center;font-family:var(--font-num);font-variant-numeric:tabular-nums">
        <div style="font-size:36px;font-weight:700;line-height:40px;border-bottom:var(--hair);border-color:var(--onac)">35</div>
        <div style="font-size:15px;font-weight:700;line-height:25px">Min.</div>
      </div>
    </div>
    <div style="font-size:17px;margin-top:3px">Heute Abend</div>
    <div style="font:800 36px/1.15 var(--font-head);margin:7px 0 19px">Zitronenrisotto</div>
    <div style="background:var(--ac2);color:var(--ink);border-radius:var(--radius);text-align:center;font-size:20px;font-weight:700;line-height:58px">Jetzt kochen</div>
  </div>
  <div style="padding:0 20px">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:64px;border-bottom:var(--rule)">
      <b style="font-size:19px">Rezept suchen</b>
      <span style="font-size:23px;color:var(--ac)">→</span>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:12px;min-height:51px">
      <b style="font:700 24px var(--font-head)">Zuletzt abgelegt</b>
      <b style="color:var(--ac);line-height:48px">Alle</b>
    </div>
    <div style="min-height:62px;border-bottom:var(--hair);display:flex;align-items:center;justify-content:space-between">
      <div><b style="font-size:20px">Tomatensuppe</b><div style="color:var(--sub);font-size:15px">Webseite</div></div><b>20 Min.</b>
    </div>
    <div style="min-height:62px;border-bottom:var(--hair);display:flex;align-items:center;justify-content:space-between">
      <div><b style="font-size:20px">Zitronenhuhn</b><div style="color:var(--sub);font-size:15px">Kochbuchseite</div></div><b>45 Min.</b>
    </div>
    <div style="min-height:62px;display:flex;align-items:center;justify-content:space-between">
      <div><b style="font-size:20px">Pfannkuchen</b><div style="color:var(--sub);font-size:15px">Von Hand</div></div><b>25 Min.</b>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--card);border-top:var(--rule);padding-bottom:30px;display:grid;grid-template-columns:60px 98px 86px 56px 90px;text-align:center;font-size:15px;font-weight:700;line-height:56px">
    <div style="background:var(--ac);color:var(--onac)">Start</div><div>Kochbücher</div><div style="background:var(--ac2)">+ Rezept</div><div>Plan</div><div>Einkauf</div>
  </div>
</div>
```

### 1-b Das aufgeschlagene Heft: Eine redaktionelle Einstiegsseite stellt das zuletzt gespeicherte Rezept und die nächsten beiden Kochtermine vor die eigentliche Sammlung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:45px 20px 0;background:var(--card)">
    <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:var(--rule)">
      <div style="font:800 29px var(--font-head)">Rezeptheft</div>
      <b style="line-height:53px;color:var(--ac)">Profil</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding-top:20px">
      <div style="font-size:17px;color:var(--sub)">Zuletzt gespeichert</div>
      <div style="min-width:54px;text-align:center;color:var(--ac);font-family:var(--font-num)">
        <div style="font-size:32px;font-weight:700;border-bottom:var(--rule);border-color:var(--ac)">20</div>
        <b style="font-size:14px">Min.</b>
      </div>
    </div>
    <div style="font:800 39px/1.1 var(--font-head);margin:4px 0 12px">Tomaten&shy;suppe</div>
    <div style="font-size:18px;color:var(--sub)">2 Portionen · Schnell &amp; warm</div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:65px;color:var(--ac);font-size:19px;font-weight:700">
      <span>Rezept aufschlagen</span><span>→</span>
    </div>
  </div>
  <div style="padding:22px 20px 0">
    <div style="font:800 26px var(--font-head);margin-bottom:16px">Als Nächstes</div>
    <div style="display:grid;grid-template-columns:97px 1fr;gap:12px;align-items:center;min-height:86px;border-bottom:var(--hair)">
      <b style="background:var(--ac2);padding:11px 12px 11px 8px;clip-path:polygon(0 0,100% 0,90% 50%,100% 100%,0 100%)">Mo · 14.</b>
      <div><div style="font-size:16px;color:var(--sub)">Heute Abend</div><b style="font:700 22px var(--font-head)">Zitronenrisotto</b></div>
    </div>
    <div style="display:grid;grid-template-columns:97px 1fr;gap:12px;align-items:center;min-height:86px;border-bottom:var(--hair)">
      <b style="padding-left:8px">Di · 15.</b>
      <div><div style="font-size:16px;color:var(--sub)">Abendessen</div><b style="font:700 22px var(--font-head)">Zitronenhuhn</b></div>
    </div>
    <div style="margin-top:21px;background:var(--ac);color:var(--onac);padding:18px 16px;display:flex;justify-content:space-between;align-items:center;border-radius:var(--radius)">
      <b style="font-size:19px">Im Rezeptheft suchen</b><span style="font-size:23px">→</span>
    </div>
    <div style="font-size:16px;line-height:50px;color:var(--sub)">42 Rezepte in 5 Kochbüchern</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--card);border-top:var(--rule);padding-bottom:30px;display:grid;grid-template-columns:60px 98px 86px 56px 90px;text-align:center;font-size:15px;font-weight:700;line-height:56px">
    <div style="background:var(--ac);color:var(--onac)">Start</div><div>Kochbücher</div><div style="background:var(--ac2)">+ Rezept</div><div>Plan</div><div>Einkauf</div>
  </div>
</div>
```

### 2-a Der erkannte Link: Der konkrete Inhalt der Zwischenablage erhält eine eigene Hauptaktion auf einer vollständigen Seite statt eines allgemeinen Auswahlblatts mit gleichwertigen Symbolzeilen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:44px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:51px">
      <b style="color:var(--ac);line-height:48px">Abbrechen</b>
      <span style="font-size:16px;font-weight:700">Diese Woche</span>
    </div>
    <div style="font:800 34px/1.13 var(--font-head);margin:9px 0 16px">Rezept aufnehmen</div>
  </div>
  <div style="background:var(--ac);color:var(--onac);padding:22px 20px 24px">
    <div style="display:inline-block;margin-left:-20px;background:var(--ac2);color:var(--ink);font-weight:700;padding:8px 25px 8px 20px;clip-path:polygon(0 0,100% 0,93% 50%,100% 100%,0 100%)">Link kopiert</div>
    <div style="font:700 25px var(--font-head);margin:16px 0 5px">küche.example</div>
    <div style="font-size:17px;margin-bottom:18px">/rezepte/tomatensuppe</div>
    <div style="background:var(--ac2);color:var(--ink);text-align:center;font-size:20px;font-weight:700;line-height:58px;border-radius:var(--radius)">Link einlesen</div>
  </div>
  <div style="padding:0 20px">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:65px;border-bottom:var(--rule)">
      <b style="font-size:18px">3 von 5 Importen frei</b>
      <div style="display:flex;gap:4px">
        <span style="width:10px;height:23px;background:var(--ac)"></span><span style="width:10px;height:23px;background:var(--ac)"></span><span style="width:10px;height:23px;background:var(--ac)"></span><span style="width:10px;height:23px;background:var(--line)"></span><span style="width:10px;height:23px;background:var(--line)"></span>
      </div>
    </div>
    <div style="font:700 23px var(--font-head);padding:17px 0 7px">Andere Quelle</div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px;border-bottom:var(--hair);font-size:19px"><b>Text einfügen</b><span>→</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px;border-bottom:var(--hair);font-size:19px"><b>Kochbuchseite fotografieren</b><span>→</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px;border-bottom:var(--hair);font-size:19px"><b>Bildschirmfoto auswählen</b><span>→</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px;font-size:19px"><b>Von Hand schreiben</b><span>→</span></div>
    <div style="margin-top:12px;color:var(--sub);font-size:16px;line-height:1.4">Auf diesem iPhone eingelesen.<br>Kein Konto nötig.</div>
  </div>
</div>
```

### 2-b Die Quellenwerkstatt: Der Import ist nach Lesen, Fotografieren und Schreiben gegliedert, mit einem separaten Eingabefeld und einer stets sichtbaren Importbilanz am unteren Rand.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:45px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px">
      <div style="font:800 31px var(--font-head)">Neue Seite</div>
      <b style="color:var(--ac);line-height:48px">Abbrechen</b>
    </div>
    <div style="margin-top:20px;border-top:var(--rule);padding-top:15px">
      <b style="font:700 23px var(--font-head)">Aus dem Internet</b>
      <div style="font-size:16px;color:var(--sub);margin:7px 0 14px">Instagram, TikTok oder Webseite</div>
      <div style="background:var(--card);padding:15px 12px;border:var(--hair);border-radius:var(--radius)">
        <div style="font-size:15px;font-weight:700;color:var(--ok)">Kopierter Link</div>
        <div style="font-size:18px;margin-top:5px;overflow-wrap:anywhere">küche.example/tomatensuppe</div>
      </div>
      <div style="background:var(--ac);color:var(--onac);font-size:19px;font-weight:700;text-align:center;line-height:55px;margin-top:10px;border-radius:var(--radius)">Rezept einlesen</div>
    </div>
    <div style="margin-top:23px;border-top:var(--rule);padding-top:13px">
      <div style="font:700 23px var(--font-head)">Aus einem Bild</div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:55px;border-bottom:var(--hair)"><b style="font-size:18px">Kochbuchseite aufnehmen</b><span>→</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:55px"><b style="font-size:18px">Bildschirmfoto öffnen</b><span>→</span></div>
    </div>
    <div style="border-top:var(--rule);padding-top:13px">
      <div style="font:700 23px var(--font-head)">Mit eigenen Worten</div>
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:12px;text-align:center;font-size:17px;font-weight:700">
        <div style="border:var(--hair);background:var(--card);padding:16px 4px">Text einfügen</div>
        <div style="background:var(--tint);padding:16px 4px">Selbst schreiben</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--ink);color:var(--onac);padding:17px 20px 38px">
    <div style="font-size:19px;font-weight:700;color:var(--ac2)">3 von 5 Importen frei</div>
    <div style="font-size:16px;margin-top:5px">Diese Woche · Verarbeitung auf dem iPhone</div>
  </div>
</div>
```

**Strenger Hinweis zu 2-a und 2-b:** Der sichtbare Link ist ein Zustand nach zulässiger Erkennung beziehungsweise Freigabe. Aus dem Gedächtnis: iOS kann beim appübergreifenden Zugriff auf die Zwischenablage eine Erlaubnis verlangen. „Immer in zwei Tipps“ wäre deshalb ein unredliches Produktversprechen. Zwei Tipps sind der Zielpfad bis zum Einlesen, nicht zwingend bis zum fertig geprüften und gespeicherten Rezept.

### 3-a Der Korrekturabzug: Eine echte Mengentabelle mit einer unmittelbar zugeordneten Rückfrage ersetzt die große Bildfläche und die unstrukturierten Zutatenzeilen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:44px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:50px">
      <b style="color:var(--ac);line-height:48px">Abbrechen</b>
      <b style="color:var(--warn)">1 Rückfrage</b>
    </div>
    <div style="font:800 31px/1.15 var(--font-head);margin-top:9px">Tomatensuppe</div>
    <div style="font-size:17px;color:var(--sub);margin:8px 0 18px">2 Portionen · 20 Min. · Webseite</div>
    <div style="border-top:var(--rule);display:grid;grid-template-columns:75px 80px 1fr;font-size:15px;color:var(--sub);font-weight:700;padding:13px 0">
      <div>Menge</div><div>Einheit</div><div>Zutat</div>
    </div>
    <div style="background:var(--card);border-left:var(--rule);border-color:var(--warn);margin:0 -8px;padding:0 8px">
      <div style="display:grid;grid-template-columns:75px 80px 1fr;align-items:center;min-height:52px;font-size:20px;font-weight:700">
        <div>1</div><div>Dose</div><div>Tomaten</div>
      </div>
      <div style="color:var(--warn);font-weight:700;font-size:17px;line-height:1.35;padding:0 0 8px">1 Dose – welche Größe?</div>
      <div style="background:var(--tint);color:var(--ac);padding:13px 12px;font-size:17px;font-weight:700;display:flex;justify-content:space-between">
        <span>Grammzahl ergänzen</span><span>→</span>
      </div>
      <div style="height:9px"></div>
    </div>
    <div style="display:grid;grid-template-columns:75px 80px 1fr;align-items:center;min-height:52px;border-bottom:var(--hair);font-size:19px"><b>1</b><span>Stück</span><span>Zwiebel</span></div>
    <div style="display:grid;grid-template-columns:75px 80px 1fr;align-items:center;min-height:52px;border-bottom:var(--hair);font-size:19px"><b>1</b><span>EL</span><span>Olivenöl</span></div>
    <div style="display:grid;grid-template-columns:75px 80px 1fr;align-items:center;min-height:52px;border-bottom:var(--hair);font-size:19px"><b>200</b><span>ml</span><span>Gemüsebrühe</span></div>
    <div style="display:grid;grid-template-columns:75px 80px 1fr;align-items:center;min-height:52px;border-bottom:var(--hair);font-size:19px"><span>–</span><span>–</span><span>Salz</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:52px;color:var(--ac);font-size:17px;font-weight:700"><span>Zubereitung prüfen</span><span>3 Schritte →</span></div>
    <div style="background:var(--card);border:var(--hair);padding:10px 13px;display:flex;align-items:center;justify-content:space-between">
      <div><div style="font-size:15px;color:var(--sub)">Kochbuch</div><b style="font-size:19px">Schnell &amp; warm</b></div><span style="font-size:23px">⌄</span>
    </div>
  </div>
  <div style="position:absolute;bottom:35px;left:20px;right:20px;background:var(--ac);color:var(--onac);text-align:center;font-size:20px;font-weight:700;line-height:60px;border-radius:var(--radius)">Rezept speichern</div>
</div>
```

### 3-b Die offene Frage: Die unsichere Mengenangabe steht als eigenständiger Korrekturschritt vor der kompakten Zutatenübersicht, statt im importierten Rezept unterzugehen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:44px 20px 13px;background:var(--card)">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:49px">
      <b style="color:var(--ac)">Abbrechen</b><span style="font-size:16px">Import prüfen</span>
    </div>
    <div style="font:800 30px var(--font-head)">Tomatensuppe</div>
    <div style="font-size:16px;color:var(--sub);margin-top:5px">2 Portionen · 20 Minuten</div>
  </div>
  <div style="background:var(--ac);color:var(--onac);padding:18px 20px 19px">
    <div style="color:var(--ac2);font-size:16px;font-weight:700">Nicht eindeutig gelesen</div>
    <div style="font:700 25px/1.2 var(--font-head);margin:9px 0 15px">Wie groß ist die Dose Tomaten?</div>
    <div style="display:grid;grid-template-columns:64px 83px 1fr;gap:8px;font-size:15px;margin-bottom:6px">
      <span>Menge</span><span>Einheit</span><span>Zutat</span>
    </div>
    <div style="display:grid;grid-template-columns:64px 83px 1fr;gap:8px;font-size:19px;font-weight:700;color:var(--ink)">
      <div style="background:var(--card);padding:13px 10px">1</div><div style="background:var(--card);padding:13px 8px">Dose</div><div style="background:var(--card);padding:13px 10px">Tomaten</div>
    </div>
    <div style="background:var(--ac2);color:var(--ink);font-size:18px;font-weight:700;text-align:center;line-height:51px;margin-top:12px;border-radius:var(--radius)">Doseninhalt ergänzen</div>
    <div style="text-align:center;font-weight:700;line-height:45px">Weiter ohne Größenangabe</div>
  </div>
  <div style="padding:12px 20px">
    <div style="font:700 21px var(--font-head);margin-bottom:4px">Weitere Zutaten</div>
    <div style="display:grid;grid-template-columns:65px 75px 1fr;align-items:center;min-height:46px;border-bottom:var(--hair);font-size:18px"><b>1</b><span>Stück</span><span>Zwiebel</span></div>
    <div style="display:grid;grid-template-columns:65px 75px 1fr;align-items:center;min-height:46px;border-bottom:var(--hair);font-size:18px"><b>1</b><span>EL</span><span>Olivenöl</span></div>
    <div style="display:grid;grid-template-columns:65px 75px 1fr;align-items:center;min-height:46px;border-bottom:var(--hair);font-size:18px"><b>200</b><span>ml</span><span>Gemüsebrühe</span></div>
    <div style="display:grid;grid-template-columns:65px 75px 1fr;align-items:center;min-height:46px;border-bottom:var(--hair);font-size:18px"><span>–</span><span>–</span><span>Salz</span></div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px;font-size:17px"><span>Kochbuch</span><b style="color:var(--ac)">Schnell &amp; warm ⌄</b></div>
  </div>
  <div style="position:absolute;bottom:35px;left:20px;right:20px;background:var(--ink);color:var(--onac);font-size:20px;font-weight:700;line-height:58px;text-align:center;border-radius:var(--radius)">Rezept speichern</div>
</div>
```

### 4-a Das Mengenblatt: Portionen und umgerechnete Zutaten bilden den Hauptinhalt, ohne Bildkopf, Nährwertkästchen oder eine Umschaltung zwischen zwei isolierten Rezeptteilen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:43px 20px 0;background:var(--card)">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:52px;color:var(--ac);font-weight:700;font-size:17px">
      <span>← Zurück</span><span>Bearbeiten</span>
    </div>
    <div style="font:800 34px/1.14 var(--font-head);margin:9px 0 8px">Zitronenrisotto</div>
    <div style="font-size:17px;color:var(--sub)">35 Minuten · Schnell &amp; warm</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:18px 0">
      <div style="font-size:18px;font-weight:700">Portionen</div>
      <div style="display:grid;grid-template-columns:53px 58px 53px;text-align:center;line-height:53px;font-size:24px;font-weight:700">
        <div style="background:var(--tint);color:var(--ac)">−</div><div style="background:var(--bg)">2</div><div style="background:var(--tint);color:var(--ac)">+</div>
      </div>
    </div>
  </div>
  <div style="padding:0 20px">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:64px;border-bottom:var(--rule)">
      <b style="font:700 25px var(--font-head)">Zutaten</b><b style="color:var(--ac);line-height:48px">Zum Einkauf</b>
    </div>
    <div style="font-size:20px;font-variant-numeric:tabular-nums">
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:49px;border-bottom:var(--hair)"><span>Risottoreis</span><b>160 g</b></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:49px;border-bottom:var(--hair)"><span>Gemüsebrühe</span><b>500 ml</b></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:49px;border-bottom:var(--hair)"><span>Zitrone</span><b>1 Stück</b></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:49px;border-bottom:var(--hair)"><span>Schalotte</span><b>1 Stück</b></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:49px;border-bottom:var(--hair)"><span>Parmesan</span><b>30 g</b></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:49px;border-bottom:var(--hair)"><span>Butter</span><b>20 g</b></div>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:63px;font-size:18px;color:var(--ac);font-weight:700">
      <span>Zubereitung lesen</span><span>3 Schritte →</span>
    </div>
  </div>
  <div style="position:absolute;left:20px;right:20px;bottom:35px;display:grid;grid-template-columns:112px 1fr;gap:10px;text-align:center;font-size:19px;font-weight:700;line-height:62px">
    <div style="background:var(--card);border:var(--hair);border-radius:var(--radius)">Planen</div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--radius)">Jetzt kochen</div>
  </div>
</div>
```

### 4-b Das Ablaufrezept: Zutaten stehen direkt bei den nummerierten Arbeitsschritten, sodass man vor dem Kochen den gesamten Ablauf statt einer separaten Zutatenliste überblickt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:45px 20px 18px;background:var(--ac);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:48px;font-size:17px;font-weight:700"><span>← Zurück</span><span>Bearbeiten</span></div>
    <div style="font:800 33px/1.15 var(--font-head);margin:10px 0 14px">Zitronenrisotto</div>
    <div style="display:flex;justify-content:space-between;align-items:center">
      <b style="font-size:18px">35 Minuten</b>
      <div style="display:grid;grid-template-columns:48px 99px 48px;text-align:center;line-height:49px;font-size:17px;font-weight:700;background:var(--ac2);color:var(--ink)">
        <div style="font-size:23px">−</div><div>2 Portionen</div><div style="font-size:23px">+</div>
      </div>
    </div>
  </div>
  <div style="padding:0 20px">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:60px;border-bottom:var(--rule);font-size:17px;color:var(--ac);font-weight:700">
      <span>Alle Zutaten</span><span>Zum Einkauf →</span>
    </div>
    <div style="display:grid;grid-template-columns:40px 1fr;gap:9px;padding:17px 0;border-bottom:var(--hair)">
      <b style="font:800 31px var(--font-head);color:var(--ac)">1</b>
      <div>
        <b style="font:700 22px var(--font-head)">Anschwitzen</b>
        <div style="font-size:18px;line-height:1.36;margin-top:6px">1 Schalotte in 10 g Butter dünsten. 160 g Risottoreis kurz mitrösten.</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:40px 1fr;gap:9px;padding:17px 0;border-bottom:var(--hair)">
      <b style="font:800 31px var(--font-head);color:var(--ac)">2</b>
      <div>
        <b style="font:700 22px var(--font-head)">Brühe angießen</b>
        <div style="font-size:18px;line-height:1.36;margin-top:6px">500 ml heiße Gemüsebrühe nach und nach einrühren. Etwa 18 Minuten garen.</div>
      </div>
    </div>
    <div style="display:grid;grid-template-columns:40px 1fr;gap:9px;padding:17px 0">
      <b style="font:800 31px var(--font-head);color:var(--ac)">3</b>
      <div>
        <b style="font:700 22px var(--font-head)">Abschmecken</b>
        <div style="font-size:18px;line-height:1.36;margin-top:6px">Abrieb und Saft von 1 Zitrone, 30 g Parmesan und 10 g Butter unterheben.</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:35px;left:20px;right:20px;display:flex;align-items:center;gap:12px;font-size:18px;font-weight:700;text-align:center">
    <div style="width:100px;line-height:59px;color:var(--ac)">Planen</div>
    <div style="flex:1;background:var(--ink);color:var(--onac);line-height:59px;border-radius:var(--radius)">Kochmodus öffnen</div>
  </div>
</div>
```

### 5-a Der Küchenanschlag: Ein kontraststarker Vollflächenmodus trennt Arbeitsanweisung, benötigte Menge und nächste Aktion deutlich voneinander und verzichtet auf Fortschrittsbalken und runde Pfeiltasten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="position:absolute;inset:0;background:var(--ac);color:var(--onac);padding:45px 22px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:54px;font-size:17px">
      <b>Zitronenrisotto</b>
      <b style="line-height:50px">Beenden</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:20px">
      <div style="margin-left:-22px;background:var(--ac2);color:var(--ink);font-size:18px;font-weight:700;padding:12px 32px 12px 22px;clip-path:polygon(0 0,100% 0,92% 50%,100% 100%,0 100%)">Schritt 2 von 3</div>
      <div style="text-align:center;width:68px">
        <div style="font:700 43px/1.1 var(--font-num);border-bottom:var(--hair);border-color:var(--onac)">18</div>
        <b style="font-size:17px;line-height:29px">Min.</b>
      </div>
    </div>
    <div style="font:800 41px/1.12 var(--font-head);margin-top:32px">Brühe<br>angießen.</div>
    <div style="font-size:28px;line-height:1.31;font-weight:500;margin-top:24px">Immer eine Kelle dazugeben. Rühren, bis der Reis die Flüssigkeit aufgenommen hat.</div>
    <div style="border-top:var(--hair);border-color:var(--onac);margin-top:26px;padding-top:17px">
      <div style="font-size:17px">Für diesen Schritt</div>
      <div style="font-size:24px;line-height:1.3;font-weight:700;margin-top:7px;color:var(--ac2)">500 ml heiße Gemüsebrühe</div>
    </div>
    <div style="position:absolute;bottom:37px;left:22px;right:22px">
      <div style="font-size:16px;margin-bottom:14px">Der Bildschirm bleibt an.</div>
      <div style="display:grid;grid-template-columns:110px 1fr;gap:12px;text-align:center;line-height:74px;font-size:22px;font-weight:700">
        <div style="border:var(--hair);border-color:var(--onac);border-radius:var(--radius)">Zurück</div>
        <div style="background:var(--ac2);color:var(--ink);border-radius:var(--radius)">Weiter →</div>
      </div>
    </div>
  </div>
</div>
```

### 5-b Das Zeitblatt: Die Garzeit steht als dominierende Kücheninformation über dem Arbeitsschritt, während eine seitliche Schrittleiste die Orientierung ohne horizontalen Fortschrittsbalken übernimmt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:45px 20px 0;background:var(--card)">
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:54px;border-bottom:var(--rule);font-size:17px;font-weight:700">
      <span>Zitronenrisotto</span><span style="color:var(--ac)">Beenden</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:12px;padding:14px 0 7px">
      <b style="font:700 93px/1.05 var(--font-num);letter-spacing:-4px;color:var(--ac)">18</b>
      <b style="font:700 28px var(--font-head)">Minuten</b>
    </div>
    <div style="padding-bottom:19px;font-size:17px;color:var(--sub)">Ungefähre Garzeit · Schritt 2 von 3</div>
  </div>
  <div style="display:grid;grid-template-columns:54px 1fr;gap:17px;padding:25px 20px 0 0">
    <div style="font-size:23px;font-weight:700;text-align:center">
      <div style="line-height:64px;color:var(--ok)">1</div>
      <div style="line-height:76px;background:var(--ac);color:var(--onac)">2</div>
      <div style="line-height:64px;color:var(--sub)">3</div>
    </div>
    <div>
      <div style="font:800 30px/1.15 var(--font-head)">Brühe angießen</div>
      <div style="font-size:26px;line-height:1.35;margin-top:17px">Eine Kelle heiße Brühe zum Reis geben und rühren.</div>
      <div style="font-size:26px;line-height:1.35;margin-top:18px">Erst nachgießen, wenn der Reis die Brühe aufgenommen hat.</div>
    </div>
  </div>
  <div style="margin:22px 20px 0 71px;border-top:var(--rule);padding-top:14px">
    <b style="font-size:23px;line-height:1.3">500 ml Gemüsebrühe</b>
  </div>
  <div style="position:absolute;bottom:35px;left:20px;right:20px">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:50px">
      <b style="font-size:18px;color:var(--ac)">← Zurück</b><span style="font-size:16px;color:var(--sub)">Bildschirm bleibt an</span>
    </div>
    <div style="background:var(--ink);color:var(--onac);font-size:22px;text-align:center;font-weight:700;padding:23px 6px;border-radius:var(--radius)">Weiter: Abschmecken →</div>
  </div>
</div>
```

### 6-a Der Wochenbogen: Eine echte Wochenmatrix stellt alle drei Mahlzeiten und sämtliche sieben Tage gleichzeitig dar, anstatt nur bereits belegte Abendessen untereinander aufzulisten.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:45px 14px 0">
    <div style="font:800 31px var(--font-head);padding-left:4px">Wochenplan</div>
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:65px;border-bottom:var(--rule);font-size:18px;font-weight:700">
      <div style="width:48px;text-align:center;line-height:48px;color:var(--ac);font-size:24px">←</div>
      <span>14.–20. Dezember</span>
      <div style="width:48px;text-align:center;line-height:48px;color:var(--ac);font-size:24px">→</div>
    </div>
    <div style="display:grid;grid-template-columns:54px repeat(3,1fr);text-align:center;align-items:center;font-size:15px;font-weight:700;min-height:49px;color:var(--sub)">
      <span>Tag</span><span>Frühstück</span><span>Mittag</span><span>Abend</span>
    </div>
    <div style="display:grid;grid-template-columns:54px repeat(3,1fr);grid-auto-rows:62px;gap:2px;background:var(--line);font-size:16px;text-align:center;font-weight:700;overflow-wrap:anywhere">
      <div style="background:var(--ac2);display:grid;place-items:center">Mo<br>14.</div>
      <div style="background:var(--card);display:grid;place-items:center">Porridge</div>
      <div style="background:var(--card);display:grid;place-items:center;color:var(--sub)">+</div>
      <div style="background:var(--ac);color:var(--onac);display:grid;place-items:center">Zitronen&shy;risotto</div>
      <div style="background:var(--bg);display:grid;place-items:center">Di<br>15.</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--tint);display:grid;place-items:center">Risotto&shy;reste</div>
      <div style="background:var(--tint);display:grid;place-items:center">Zitronen&shy;huhn</div>
      <div style="background:var(--bg);display:grid;place-items:center">Mi<br>16.</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--tint);display:grid;place-items:center">Tomaten&shy;suppe</div>
      <div style="background:var(--bg);display:grid;place-items:center">Do<br>17.</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--bg);display:grid;place-items:center">Fr<br>18.</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--tint);display:grid;place-items:center">Linsen&shy;dal</div>
      <div style="background:var(--bg);display:grid;place-items:center">Sa<br>19.</div>
      <div style="background:var(--tint);display:grid;place-items:center">Pfann&shy;kuchen</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--bg);display:grid;place-items:center">So<br>20.</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--card);display:grid;place-items:center">+</div>
      <div style="background:var(--tint);display:grid;place-items:center">Ofenfeta</div>
    </div>
    <div style="font-size:16px;color:var(--sub);padding:13px 3px">+ Mahlzeit planen oder frei lassen</div>
    <div style="background:var(--ac);color:var(--onac);text-align:center;font-size:18px;font-weight:700;line-height:54px;border-radius:var(--radius)">Einkauf für die Woche</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--card);border-top:var(--rule);padding-bottom:30px;display:grid;grid-template-columns:60px 98px 86px 56px 90px;text-align:center;font-size:15px;font-weight:700;line-height:56px">
    <div>Start</div><div>Kochbücher</div><div style="background:var(--ac2)">+ Rezept</div><div style="background:var(--ac);color:var(--onac)">Plan</div><div>Einkauf</div>
  </div>
</div>
```

### 6-b Der Tagesschnitt: Eine horizontale Tageswahl öffnet einen großzügigen Tagesplan mit drei unterschiedlich behandelten Mahlzeiten anstelle einer fortlaufenden Wochenliste.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:44px 20px 20px;background:var(--ac);color:var(--onac)">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:54px">
      <b style="font:800 29px var(--font-head)">Diese Woche</b>
      <b style="font-size:17px;line-height:48px">Wechseln</b>
    </div>
    <div style="font-size:17px;margin-bottom:20px">14.–20. Dezember</div>
    <div style="display:grid;grid-template-columns:repeat(7,1fr);text-align:center;font-size:15px;font-weight:700">
      <div style="background:var(--ac2);color:var(--ink);padding:10px 0">Mo<div style="font-size:22px;margin-top:5px">14</div></div>
      <div style="padding:10px 0">Di<div style="font-size:22px;margin-top:5px">15</div></div>
      <div style="padding:10px 0">Mi<div style="font-size:22px;margin-top:5px">16</div></div>
      <div style="padding:10px 0">Do<div style="font-size:22px;margin-top:5px">17</div></div>
      <div style="padding:10px 0">Fr<div style="font-size:22px;margin-top:5px">18</div></div>
      <div style="padding:10px 0">Sa<div style="font-size:22px;margin-top:5px">19</div></div>
      <div style="padding:10px 0">So<div style="font-size:22px;margin-top:5px">20</div></div>
    </div>
  </div>
  <div style="padding:22px 20px 0">
    <div style="font:800 28px var(--font-head);padding-bottom:16px;border-bottom:var(--rule)">Montag, 14. Dezember</div>
    <div style="padding:16px 0;border-bottom:var(--hair)">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div><span style="font-size:16px;color:var(--sub)">Frühstück</span><div style="font:700 23px var(--font-head);margin-top:5px">Apfelporridge</div></div>
        <b style="color:var(--ac);line-height:50px">Ändern</b>
      </div>
      <div style="font-size:16px;color:var(--sub);margin-top:5px">10 Min. · 2 Portionen</div>
    </div>
    <div style="padding:15px 0;border-bottom:var(--hair);display:flex;align-items:center;justify-content:space-between">
      <div><div style="font-size:16px;color:var(--sub)">Mittagessen</div><div style="font-size:21px;margin-top:5px">Noch frei</div></div>
      <b style="font-size:18px;line-height:54px;color:var(--ac)">+ Planen</b>
    </div>
    <div style="padding:17px 0">
      <div style="font-size:16px;color:var(--sub)">Abendessen</div>
      <div style="font:800 27px var(--font-head);margin:6px 0">Zitronenrisotto</div>
      <div style="font-size:17px">35 Min. · 2 Portionen</div>
      <div style="display:flex;gap:23px;min-height:55px;align-items:center;font-size:17px;color:var(--ac);font-weight:700"><span>Rezept öffnen</span><span>Ändern</span></div>
    </div>
    <div style="background:var(--ink);color:var(--onac);text-align:center;font-size:18px;font-weight:700;line-height:55px;border-radius:var(--radius)">Wocheneinkauf ansehen</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--card);border-top:var(--rule);padding-bottom:30px;display:grid;grid-template-columns:60px 98px 86px 56px 90px;text-align:center;font-size:15px;font-weight:700;line-height:56px">
    <div>Start</div><div>Kochbücher</div><div style="background:var(--ac2)">+ Rezept</div><div style="background:var(--ac);color:var(--onac)">Plan</div><div>Einkauf</div>
  </div>
</div>
```

### 7-a Die zusammengezählte Liste: Mengen stehen groß vor der Ware, gleiche Zutaten werden zusammengeführt und die Abhakflächen wandern für die Einhandbedienung nach rechts.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:45px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px">
      <div style="font:800 30px var(--font-head)">Einkaufsliste</div>
      <b style="font-size:17px;color:var(--ac);line-height:48px">+ Artikel</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:52px;border-bottom:var(--rule);font-size:17px">
      <span>5 Artikel offen</span><b style="color:var(--ac)">Nach Gängen ⌄</b>
    </div>
  </div>
  <div style="margin-top:15px;background:var(--tint);padding:12px 20px;font:700 21px var(--font-head)">Obst und Gemüse</div>
  <div style="padding:0 20px;background:var(--card)">
    <div style="display:grid;grid-template-columns:1fr 52px;align-items:center;min-height:82px;border-bottom:var(--hair)">
      <div><b style="font-size:24px">3 Zitronen</b><div style="font-size:16px;color:var(--sub);margin-top:4px">aus 2 Rezepten</div></div>
      <div style="height:58px;display:grid;place-items:center"><div style="width:25px;height:25px;border:var(--rule)"></div></div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 52px;align-items:center;min-height:72px;border-bottom:var(--hair)">
      <div><b style="font-size:22px">1 Schalotte</b><div style="font-size:16px;color:var(--sub)">Zitronenrisotto</div></div>
      <div style="height:58px;display:grid;place-items:center"><div style="width:25px;height:25px;border:var(--rule)"></div></div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 52px;align-items:center;min-height:72px">
      <div><b style="font-size:22px">2 rote Paprika</b><div style="font-size:16px;color:var(--sub)">aus 2 Rezepten</div></div>
      <div style="height:58px;display:grid;place-items:center"><div style="width:25px;height:25px;border:var(--rule)"></div></div>
    </div>
  </div>
  <div style="background:var(--tint);padding:12px 20px;font:700 21px var(--font-head)">Kühlregal</div>
  <div style="padding:0 20px;background:var(--card)">
    <div style="display:grid;grid-template-columns:1fr 52px;align-items:center;min-height:72px;border-bottom:var(--hair)">
      <div><b style="font-size:22px">30 g Parmesan</b><div style="font-size:16px;color:var(--sub)">Zitronenrisotto</div></div>
      <div style="height:58px;display:grid;place-items:center"><div style="width:25px;height:25px;border:var(--rule)"></div></div>
    </div>
    <div style="display:grid;grid-template-columns:1fr 52px;align-items:center;min-height:72px">
      <div><b style="font-size:22px">6 Eier</b><div style="font-size:16px;color:var(--sub)">aus 2 Rezepten</div></div>
      <div style="height:58px;display:grid;place-items:center"><div style="width:25px;height:25px;border:var(--rule)"></div></div>
    </div>
  </div>
  <div style="margin:16px 20px 0;border-top:var(--rule);display:flex;justify-content:space-between;align-items:center;min-height:59px;color:var(--ok);font-size:18px;font-weight:700"><span>✓ 4 Artikel im Wagen</span><span>Anzeigen</span></div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--card);border-top:var(--rule);padding-bottom:30px;display:grid;grid-template-columns:60px 98px 86px 56px 90px;text-align:center;font-size:15px;font-weight:700;line-height:56px">
    <div>Start</div><div>Kochbücher</div><div style="background:var(--ac2)">+ Rezept</div><div>Plan</div><div style="background:var(--ac);color:var(--onac)">Einkauf</div>
  </div>
</div>
```

### 7-b Der Gangmodus: Die Einkaufsliste konzentriert sich jeweils auf einen Supermarktgang und macht die Herkunft zusammengerechneter Mengen direkt nachvollziehbar.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:45px 20px 20px;background:var(--ink);color:var(--onac)">
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:51px">
      <b style="font-size:18px">Einkauf</b><b style="color:var(--ac2);line-height:48px">Alle Gänge</b>
    </div>
    <div style="font:800 31px/1.15 var(--font-head);margin:10px 0">Obst und Gemüse</div>
    <div style="font-size:17px">3 Artikel in diesem Gang</div>
  </div>
  <div style="padding:0 20px">
    <div style="padding:17px 0;border-bottom:var(--rule)">
      <div style="display:flex;align-items:center;justify-content:space-between">
        <div><b style="font:800 26px var(--font-head)">3 Zitronen</b><div style="font-size:17px;color:var(--sub);margin-top:4px">aus 2 Rezepten</div></div>
        <div style="background:var(--ac);color:var(--onac);width:65px;line-height:65px;text-align:center;font-size:30px;font-weight:700;border-radius:var(--radius)">✓</div>
      </div>
      <div style="margin-top:14px;padding:10px 13px;background:var(--tint);font-size:17px;line-height:1.6">
        <div style="display:flex;justify-content:space-between"><span>Zitronenrisotto</span><b>1</b></div>
        <div style="display:flex;justify-content:space-between"><span>Zitronenhuhn</span><b>2</b></div>
      </div>
    </div>
    <div style="min-height:97px;display:flex;align-items:center;justify-content:space-between;border-bottom:var(--hair)">
      <div><b style="font-size:23px">1 Schalotte</b><div style="color:var(--sub);font-size:16px;margin-top:5px">Zitronenrisotto</div></div>
      <div style="background:var(--ac);color:var(--onac);width:65px;line-height:65px;text-align:center;font-size:30px;font-weight:700;border-radius:var(--radius)">✓</div>
    </div>
    <div style="min-height:97px;display:flex;align-items:center;justify-content:space-between;border-bottom:var(--hair)">
      <div><b style="font-size:23px">2 rote Paprika</b><div style="color:var(--sub);font-size:16px;margin-top:5px">aus 2 Rezepten</div></div>
      <div style="background:var(--ac);color:var(--onac);width:65px;line-height:65px;text-align:center;font-size:30px;font-weight:700;border-radius:var(--radius)">✓</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:61px;font-size:17px;font-weight:700">
      <span style="color:var(--ok)">4 im Wagen</span><span style="color:var(--ac)">+ Artikel</span>
    </div>
    <div style="background:var(--ac2);color:var(--ink);display:flex;justify-content:space-between;align-items:center;padding:14px 15px">
      <div><div style="font-size:15px">Nächster Gang</div><b style="font-size:21px">Kühlregal · 2 Artikel</b></div><b style="font-size:25px">→</b>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--card);border-top:var(--rule);padding-bottom:30px;display:grid;grid-template-columns:60px 98px 86px 56px 90px;text-align:center;font-size:15px;font-weight:700;line-height:56px">
    <div>Start</div><div>Kochbücher</div><div style="background:var(--ac2)">+ Rezept</div><div>Plan</div><div style="background:var(--ac);color:var(--onac)">Einkauf</div>
  </div>
</div>
```

### 8-a Das Inhaltsverzeichnis: Kochbücher erscheinen als durchsuchbares alphabetisches Register mit Rezeptbeispielen und rechtsbündigen Bestandszahlen statt als zweispaltiges Albumraster.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:45px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:54px">
      <div style="font:800 30px var(--font-head)">Kochbücher</div>
      <b style="color:var(--ac);line-height:48px;font-size:17px">Suchen</b>
    </div>
    <div style="margin-top:16px;border-top:var(--rule);border-bottom:var(--rule);display:flex;align-items:center;justify-content:space-between;min-height:88px">
      <div><b style="font:700 23px var(--font-head)">Alle Rezepte</b><div style="font-size:16px;color:var(--sub);margin-top:4px">Auch ohne Kochbuch</div></div>
      <b style="font:700 43px var(--font-num);color:var(--ac)">42</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:53px;font-size:16px;color:var(--sub)">
      <span>5 eigene Kochbücher</span><b style="color:var(--ac)">A–Z ⌄</b>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr 35px;align-items:center;min-height:78px;border-bottom:var(--hair)">
      <b style="color:var(--ac);font:700 19px var(--font-head)">B</b>
      <div><b style="font-size:21px">Backen</b><div style="font-size:16px;color:var(--sub);margin-top:4px">Apfelkuchen, Hefezopf</div></div>
      <b style="font-size:23px;text-align:right">9</b>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr 35px;align-items:center;min-height:78px;border-bottom:var(--hair)">
      <b style="color:var(--ac);font:700 19px var(--font-head)">F</b>
      <div><b style="font-size:21px">Für Gäste</b><div style="font-size:16px;color:var(--sub);margin-top:4px">Zitronenhuhn, Tiramisu</div></div>
      <b style="font-size:23px;text-align:right">5</b>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr 35px;align-items:center;min-height:78px;border-bottom:var(--hair)">
      <b style="color:var(--ac);font:700 19px var(--font-head)">S</b>
      <div><b style="font-size:21px">Schnell &amp; warm</b><div style="font-size:16px;color:var(--sub);margin-top:4px">Risotto, Tomatensuppe</div></div>
      <b style="font-size:23px;text-align:right">12</b>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr 35px;align-items:center;min-height:78px;border-bottom:var(--hair)">
      <span></span>
      <div><b style="font-size:21px">Sonntag</b><div style="font-size:16px;color:var(--sub);margin-top:4px">Schmorbraten, Knödel</div></div>
      <b style="font-size:23px;text-align:right">7</b>
    </div>
    <div style="display:grid;grid-template-columns:32px 1fr 35px;align-items:center;min-height:78px">
      <b style="color:var(--ac);font:700 19px var(--font-head)">W</b>
      <div><b style="font-size:20px">Weihnachtsbäckerei</b><div style="font-size:16px;color:var(--sub);margin-top:4px">Zimtsterne, Vanillekipferl</div></div>
      <b style="font-size:23px;text-align:right">6</b>
    </div>
    <div style="margin-top:16px;line-height:56px;background:var(--ac);color:var(--onac);border-radius:var(--radius);text-align:center;font-size:19px;font-weight:700">+ Kochbuch anlegen</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--card);border-top:var(--rule);padding-bottom:30px;display:grid;grid-template-columns:60px 98px 86px 56px 90px;text-align:center;font-size:15px;font-weight:700;line-height:56px">
    <div>Start</div><div style="background:var(--ac);color:var(--onac)">Kochbücher</div><div style="background:var(--ac2)">+ Rezept</div><div>Plan</div><div>Einkauf</div>
  </div>
</div>
```

### 8-b Das Bücherregal: Unterschiedlich breite typografische Buchrücken und ein aufgeklapptes Kochbuch ermöglichen die Auswahl und Rezeptvorschau auf derselben Seite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:45px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between;min-height:55px">
      <div style="font:800 30px var(--font-head)">Mein Regal</div>
      <b style="color:var(--ac);line-height:48px">+ Kochbuch</b>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:56px;border-bottom:var(--rule);font-size:18px;font-weight:700">
      <span>Alle 42 Rezepte</span><span style="color:var(--ac)">Suchen →</span>
    </div>
  </div>
  <div style="margin:20px 20px 0">
    <div style="background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:space-between;padding:0 15px;min-height:65px;border-left:var(--rule);border-color:var(--ink)">
      <b style="font:700 23px var(--font-head)">Schnell &amp; warm</b><b style="font-size:18px">12 ⌃</b>
    </div>
    <div style="background:var(--card);padding:5px 15px 6px;border-left:var(--rule);border-color:var(--ac)">
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:55px;border-bottom:var(--hair);font-size:18px"><b>Zitronenrisotto</b><span>35 Min.</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:55px;border-bottom:var(--hair);font-size:18px"><b>Tomatensuppe</b><span>20 Min.</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;min-height:55px;border-bottom:var(--hair);font-size:18px"><b>Linsen-Dal</b><span>30 Min.</span></div>
      <div style="line-height:54px;font-size:17px;font-weight:700;color:var(--ac)">Alle 12 Rezepte öffnen →</div>
    </div>
    <div style="background:var(--ac2);margin-top:10px;margin-right:34px;min-height:62px;display:flex;align-items:center;justify-content:space-between;padding:0 15px;border-left:var(--rule)">
      <b style="font:700 23px var(--font-head)">Backen</b><b style="font-size:19px">9</b>
    </div>
    <div style="background:var(--ink);color:var(--onac);margin-top:7px;margin-right:12px;min-height:60px;display:flex;align-items:center;justify-content:space-between;padding:0 15px;border-left:var(--rule);border-color:var(--ac)">
      <b style="font:700 22px var(--font-head)">Sonntag</b><b style="font-size:19px">7</b>
    </div>
    <div style="background:var(--tint);margin-top:7px;min-height:66px;display:flex;align-items:center;justify-content:space-between;padding:0 15px;border-left:var(--rule)">
      <b style="font:700 21px var(--font-head)">Weihnachtsbäckerei</b><b style="font-size:19px">6</b>
    </div>
    <div style="background:var(--card);margin-top:7px;margin-right:25px;min-height:58px;display:flex;align-items:center;justify-content:space-between;padding:0 15px;border-left:var(--rule);border-bottom:var(--hair)">
      <b style="font:700 22px var(--font-head)">Für Gäste</b><b style="font-size:19px">5</b>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;background:var(--card);border-top:var(--rule);padding-bottom:30px;display:grid;grid-template-columns:60px 98px 86px 56px 90px;text-align:center;font-size:15px;font-weight:700;line-height:56px">
    <div>Start</div><div style="background:var(--ac);color:var(--onac)">Kochbücher</div><div style="background:var(--ac2)">+ Rezept</div><div>Plan</div><div>Einkauf</div>
  </div>
</div>
```

## 3. Empfehlung je Bildschirm nach A–F

**Im Auftrag fehlen die inhaltlichen Definitionen von A–F.** Die Gewichte sind angegeben, die Kriterien nicht. Ich kann daher keine angeblich vorgegebene Bewertungsmatrix anwenden. Stattdessen verwende ich folgende offengelegte Arbeitsdefinitionen mit exakt den verlangten Gewichten.

| Kriterium | Gewicht | Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Aufgabenerfüllung: Wie direkt und vollständig wird der Hauptzweck erfüllt? |
| B | 20 % | Bedienbarkeit: Lesbarkeit, Tippflächen, Küchen- und Einhandtauglichkeit |
| C | 15 % | Eigenständigkeit des Aufbaus gegenüber dem Vergleich |
| D | 10 % | Visuelle Identität und Wiedererkennbarkeit |
| E | 20 % | Informationsqualität, Verständlichkeit und Fehlervermeidung |
| F | 10 % | Robustheit für acht Sprachen, variable Inhalte und größere Schrift |

### 3.1 Gewichtete Bewertung

**Schätzung:** Gestalterische Expertenbewertung auf einer Skala von 1 bis 5, keine Nutzertests. Die Gesamtpunkte sind daraus rechnerisch gewichtet, nicht empirisch gemessen.

| Bildschirm | Variante | A | B | C | D | E | F | Gesamt / 100 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Start | **1-a** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | 1-b | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| Rezept speichern | **2-a** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | 2-b | 4 | 4 | 5 | 4 | 5 | 3 | 85 |
| Import prüfen | **3-a** | 5 | 4 | 5 | 4 | 5 | 4 | **92** |
| | 3-b | 4 | 4 | 5 | 5 | 4 | 3 | 83 |
| Rezeptansicht | **4-a** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | 4-b | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| Kochmodus | **5-a** | 5 | 5 | 5 | 5 | 5 | 4 | **98** |
| | 5-b | 4 | 4 | 5 | 4 | 4 | 3 | 81 |
| Wochenplan | 6-a | 5 | 3 | 5 | 4 | 4 | 2 | 80 |
| | **6-b** | 4 | 5 | 5 | 5 | 4 | 5 | **91** |
| Einkaufsliste | **7-a** | 5 | 5 | 4 | 4 | 5 | 5 | **95** |
| | 7-b | 4 | 4 | 5 | 5 | 4 | 4 | 85 |
| Kochbücher | **8-a** | 5 | 5 | 5 | 4 | 5 | 5 | **98** |
| | 8-b | 4 | 4 | 5 | 5 | 4 | 3 | 83 |

### 3.2 Begründung nach A–F

| Bildschirm | A · Aufgabe | B · Bedienung | C · Aufbau | D · Identität | E · Information | F · Robustheit |
|---|---|---|---|---|---|---|
| **1-a** | Geplantes Gericht direkt kochen | Große, eindeutige Hauptaktion | Dominante Tagesfläche statt Fotogitter | Beide Markenzeichen sofort sichtbar | Tagesplan und Sammlung sauber getrennt | Rezeptnamen können über zwei Zeilen laufen |
| **2-a** | Der erkannte Link ist sofort nutzbar | Eine dominante Aktion, vier klare Alternativen | Vollseite mit Inhaltsvorschau statt Auswahlblatt | Fahne und kräftiger Quellenblock | Restkontingent bleibt während der Entscheidung sichtbar | Einzelne Quellenzeilen sind leichter übersetzbar als geteilte Knöpfe |
| **3-a** | Gesamtes Rezept gemeinsam prüfen | Kurze Wege zur fehlerhaften Zeile | Mengentabelle statt Bild und Fließliste | Redaktioneller Korrekturabzug | Ungewissheit wird konkret benannt, nicht durch eine vermutete Menge ersetzt | Mehrere Rückfragen lassen sich untereinander darstellen |
| **4-a** | Mengen prüfen, Portionen ändern, einkaufen und kochen | Große Mengenwerte und getrennte Aktionen | Mengenblatt statt Foto und Nährwertblock | Zurückhaltende Arbeitsseite innerhalb derselben Markenwelt | Alle sechs Zutaten sind unabhängig von den Schritten erfassbar | Zweispaltige Zeilen vertragen lange Zutaten besser |
| **5-a** | Konzentration auf genau einen Arbeitsschritt | Größte Hauptaktion und stark kontrastierende Schrift | Vollflächen-Arbeitsmodus statt gewöhnlicher Rezeptseite | Fahne und Minutenbruch besonders prägnant | Zeit, Anweisung und Menge bleiben getrennt | Keine seitliche Leiste, die wertvolle Textbreite verbraucht |
| **6-b** | Tagesplanung sehr gut, Wochenüberblick eingeschränkt | Große Mahlzeitenflächen statt schmaler Zellen | Tageswahl und Detailfläche statt Wochenliste | Deutlich eigener Kalenderkopf | Freie und belegte Mahlzeiten klar unterscheidbar | Wesentlich besser für lange Rezeptnamen |
| **7-a** | Alle offenen Artikel ohne Gangwechsel erreichbar | Ganze Zeilen nutzbar, große rechte Abhakzone | Zusammengeführte Warenliste mit Gangüberschriften | Weniger spektakulär, dafür zweckmäßig | Menge und Anzahl der Quellrezepte direkt sichtbar | Lange Warennamen können umbrechen |
| **8-a** | Sammlung durchsuchen und Kochbuch anlegen | Große, gleichwertig bedienbare Registerzeilen | Inhaltsverzeichnis statt Albumgitter | Charakteristische Buchstaben und Bestandszahlen | Rezeptbeispiele helfen bei ähnlichen Kochbuchtiteln | Keine künstlich begrenzten Buchrücken |

### 3.3 Prüfung der geforderten gestalterischen Distanz

Die folgenden Angaben sind mein **Entwurfsabgleich** mit den bereitgestellten Nachzeichnungen. Die Farbwelt zähle ich ausdrücklich nicht als nachgewiesenen Unterschied, weil die Vergleichsbilder grau sind.

**Aufbau:** H = Hauptelement, A = Anordnung, D = Diagramm- oder Darstellungsart, K = Hauptknöpfe, G = Gruppierung, T = Bildschirmaufteilung.

**Sichtbar:** S = Schriftbild, F = Formen, Y = Symbolsprache, E = Einstiegsanordnung, W = Wortwahl.

| Variante | Geänderte Aufbaupunkte | Anzahl | Geänderte sichtbare Punkte | Anzahl |
|---|---|---:|---|---:|
| 1-a | H, A, D, K, G, T | 6 | S, F, Y, E, W | 5 |
| 1-b | H, A, D, K, G, T | 6 | S, F, Y, E, W | 5 |
| 2-a | H, A, K, G, T | 5 | S, F, Y, E, W | 5 |
| 2-b | H, A, K, G, T | 5 | S, F, Y, E, W | 5 |
| 3-a | H, A, D, K, G, T | 6 | S, F, E, W | 4 |
| 3-b | H, A, D, K, G, T | 6 | S, F, E, W | 4 |
| 4-a | H, A, K, G, T | 5 | S, F, Y, E, W | 5 |
| 4-b | H, A, D, K, G, T | 6 | S, F, Y, E, W | 5 |
| 5-a | A, D, K, G, T | 5 | S, F, Y, E, W | 5 |
| 5-b | H, A, D, K, G, T | 6 | S, F, Y, E, W | 5 |
| 6-a | H, A, D, K, G, T | 6 | S, F, Y, E, W | 5 |
| 6-b | H, A, D, K, G, T | 6 | S, F, Y, E, W | 5 |
| 7-a | A, K, G, T | 4 | S, F, Y, E, W | 5 |
| 7-b | H, A, K, G, T | 5 | S, F, Y, E, W | 5 |
| 8-a | H, A, D, K, G, T | 6 | S, F, Y, E, W | 5 |
| 8-b | H, A, D, K, G, T | 6 | S, F, Y, E, W | 5 |

**7-a ist der kritischste Fall.** Eine Einkaufsliste bleibt sinnvollerweise eine Einkaufsliste. Ich würde ihre Bedienung nicht durch eine ungewöhnliche Darstellung verschlechtern, nur um einen weiteren Unterschiedspunkt zu erzielen. Die Aggregation, die rechtsseitige Bedienung, die Gangflächen und die Trennung bereits gekaufter Artikel sind die sachlich begründeten Unterschiede.

Die Zählung ist eine interne Designprüfung, kein Nachweis rechtlicher Unbedenklichkeit oder einer bestimmten App-Store-Entscheidung.

### 3.4 Was ich vor der Umsetzung noch korrigieren würde

| Priorität | Thema | Entscheidung |
|---|---|---|
| **P0** | Importzähler | Die Woche und den Restbestand stets zusammen anzeigen. Bei 2-a gehört „Diese Woche“ unmittelbar über „3 von 5 Importen frei“, nicht oben in die Kopfzeile. |
| **P0** | Unsichere Mengen | Bei 3-a zusätzlich die explizite Möglichkeit aus 3-b übernehmen, eine unbekannte Größe bewusst offen zu lassen. Keine automatisch erfundenen 400 g. |
| **P0** | Einkaufsaggregation | Nur kompatible Mengen zusammenrechnen. „1 Dose Tomaten“ und „400 g Tomaten“ dürfen ohne bekannte Dosengröße nicht automatisch zu „800 g Tomaten“ werden. |
| **P0** | Kochmodus | Für lange Schritte eine kontrolliert scrollbare Textfläche vorsehen. Die Aktion „Weiter“ muss sichtbar bleiben, ohne Text zu verdecken. |
| **P0** | Acht Sprachen | Die statische deutsche Menüleiste nicht unverändert in acht Sprachen übernehmen. Lokalisierte Kurzbezeichnungen und zweizeilige Beschriftungen testen, niemals durch pauschales Verkleinern der Schrift lösen. |
| **P0** | Tippflächen | Die vollständigen Zeilen und beschrifteten Aktionen interaktiv machen, nicht nur das sichtbare Quadrat, den Pfeil oder einzelne Buchstaben. Mindestgröße im realen Layout prüfen. |
| **P1** | Start ohne Plan | Statt eines zentrierten Leerzustands den nächsten sinnvollen Inhalt an derselben Stelle zeigen: zuletzt geöffnetes Rezept oder die konkrete Aktion „Abendessen planen“. |
| **P1** | Wochenüberblick | 6-b als Standard verwenden, die Matrix aus 6-a als zusätzliche Übersicht anbieten. Ein Tagesplan allein ist noch kein ausreichend guter Wochenplan. |
| **P1** | Einkauf mit linker Hand | Bei 7-a muss auch ein Tipp auf die Warenzeile abhaken können. Rechtsseitige Kontrollflächen allein lösen die Einhandbedienung nicht. |
| **P1** | Rezeptprüfung | Bei 3-b ist die Zubereitungsprüfung nicht ausreichend sichtbar. Das ist ein funktionaler Nachteil, kein kosmetischer. |
| **P1** | Geräteprobe | Alle 16 Entwürfe mit geladenen Schriften rendern, anschließend die acht Gewinner mit großen Systemschriftstufen, langen polnischen und deutschen Bezeichnungen sowie auf kleineren iPhones prüfen. |

### Gesamtentscheidung

**Meine Produktlinie: 1-a · 2-a · 3-a · 4-a · 5-a · 6-b · 7-a · 8-a.**

Ich würde bewusst **nicht** die jeweils dekorativste Variante auswählen. Das aufgeklappte Bücherregal, die große Garzeitanzeige und der separate Supermarktgang sind attraktive Präsentationsmotive. Sie sind aber nicht automatisch die besseren täglichen Werkzeuge.

Die stärkste Eigenheit von Rezeptheft sollte sein, dass ein aus irgendeiner Quelle gespeichertes Rezept **sofort zu einem brauchbaren Küchenzettel wird**: nachvollziehbare Mengen, verständliche Korrekturen, umrechenbare Portionen, zusammengezählter Einkauf und ein Kochmodus, den man tatsächlich aus einiger Entfernung lesen kann. Die Gestaltung muss diesen Produktvorteil sichtbar machen, nicht durch zusätzliche Dekoration ersetzen.
