# Gegenlesen: frage-design-folenda-2

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-folenda-v2-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-hausakte-soll.md docs/leitbild/videos/Hausakte/BILDSCHIRME.md · geschätzte Kosten: 1.15 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Drei eigene Grundstile

**Meine Wahl: „Fundlinie“ mit Amethyst.** Folenda sollte auf den ersten Blick wie eine App aussehen, mit der man seine Angelegenheiten im Griff hat – nicht wie eine App, mit der man Dokumente fotografiert. Das unterscheidet sie stärker von CamScanner als jede andere Farbe.

**Kennzeichnung der Aussagen:**

- **[S] Sicher:** unmittelbar aus dem Auftrag, den gelieferten Unterlagen oder dem nachfolgenden Entwurf ableitbar. Die Richtigkeit der maschinellen Videoauswertung selbst ist damit nicht bestätigt.
- **[G] Gedächtnis:** technisches oder gestalterisches Wissen ohne aktuelle externe Gegenprüfung.
- **[E] Einschätzung:** mein Entwurf, meine Bewertung oder eine zu prüfende Annahme. Keine erhobenen Nutzerdaten.

### 1.1 Stilübersicht

| Grundstil | Akzent | Idee | Markenzeichen |
|---|---|---|---|
| **Fundlinie** | Amethyst `#9A3BD9` | Die App verbindet das wichtige Datum sichtbar mit der Stelle im Dokument, aus der es stammt. | Offene Fundklammer an Textstellen; schmale Datumsspur mit großen Tageszahlen. |
| **Lichtung** | Blattgrün `#216B40` | Eine ruhige, großzügige Haushaltsübersicht, die auch bei vielen Dokumenten übersichtlich bleibt. | Versetzte, feine Mappenlinien; rechtsbündige Dokumentenzahlen in einer durchgehenden Achse. |
| **Takt** | Bordeaux `#842744` | Die Akte wird wie ein persönlicher Terminkalender gelesen, nicht wie ein Dateisystem. | Große geteilte Datumszeile; kurze horizontale Linien zwischen Datum und Dokument. |

**[E] Zur Farbwahl:** Amethyst ist ausdrücklich vorgeschlagen und deshalb meine erste Wahl. Blattgrün und Bordeaux sind nach der gelieferten Belegungsliste nicht ausdrücklich vergeben. Die tatsächliche Abgrenzung zu den übrigen Portfolio-Apps muss dennoch anhand ihrer Bildschirmbilder geprüft werden. Bordeaux liegt außerdem zu nah an einer Warnfarbe.

Der neue Projektstandard hat Vorrang vor Abschnitt 9 des alten Soll-Konzepts. Ich übernehme dessen sinnvolle Idee der Registratur, aber **nicht** die Stempel, die harte Papierästhetik oder das Verbot gerundeter Karten.

### 1.2 Fundlinie – empfohlen

Die Fundklammer ist kein dekoratives Logo vor jeder Zeile. Sie erscheint dort, wo Folenda einen Zusammenhang belegt: Dokument → Textstelle → Frist. Dadurch trägt das Markenzeichen eine Funktion.

```css
:root, .fundlinie {
  --bg: #F7F8FA;
  --card: #FFFFFF;
  --ink: #20212A;
  --sub: #6B7280;
  --line: #ECEDF0;
  --hair: #DDE0E6;
  --ac: #9A3BD9;
  --onac: #FFFFFF;
  --ac2: #7625AB;
  --warn: #B42336;
  --ok: #7625AB;
  --tint: #F5ECFD;
  --radius: 20px;
  --rule: 1px solid var(--line);
  --font: -apple-system, 'SF Pro Text', 'Helvetica Neue', Arial, sans-serif;
  --font-head: -apple-system, 'SF Pro Display', 'Helvetica Neue', Arial, sans-serif;
  --font-num: 'SF Pro Rounded', ui-rounded, -apple-system, Arial, sans-serif;
  --pill: 999px;
  --small-radius: 16px;
}
```

### 1.3 Lichtung

Die Mappen stehen stärker im Vordergrund als die Fristen. Das Grün wirkt weniger technisch, könnte aber die Abgrenzung zu CamScanner erschweren.

```css
.lichtung {
  --bg: #F6F8FA;
  --card: #FFFFFF;
  --ink: #202825;
  --sub: #6B7280;
  --line: #ECEDF0;
  --hair: #DCE3DF;
  --ac: #216B40;
  --onac: #FFFFFF;
  --ac2: #175331;
  --warn: #B42336;
  --ok: #216B40;
  --tint: #EAF6EE;
  --radius: 24px;
  --rule: 1px solid var(--line);
  --font: -apple-system, 'SF Pro Text', 'Helvetica Neue', Arial, sans-serif;
  --font-head: -apple-system, 'SF Pro Display', 'Helvetica Neue', Arial, sans-serif;
  --font-num: 'SF Pro Rounded', ui-rounded, -apple-system, Arial, sans-serif;
  --pill: 999px;
  --small-radius: 16px;
}
```

### 1.4 Takt

Dieser Stil ist typografisch etwas präziser und dichter. Er eignet sich besser für vertragsreiche Haushalte, schlechter als universelles Erscheinungsbild einer freundlichen Familien-App.

```css
.takt {
  --bg: #F8F8FA;
  --card: #FFFFFF;
  --ink: #25232A;
  --sub: #6B7280;
  --line: #ECEDF0;
  --hair: #E0DFE5;
  --ac: #842744;
  --onac: #FFFFFF;
  --ac2: #691C35;
  --warn: #B42336;
  --ok: #842744;
  --tint: #F9EDF2;
  --radius: 16px;
  --rule: 1px solid var(--line);
  --font: -apple-system, 'SF Pro Text', 'Helvetica Neue', Arial, sans-serif;
  --font-head: -apple-system, 'SF Pro Display', 'Helvetica Neue', Arial, sans-serif;
  --font-num: 'SF Pro Rounded', ui-rounded, -apple-system, Arial, sans-serif;
  --pill: 999px;
  --small-radius: 16px;
}
```

**[E] Entscheidung nach Produkteignung:**

| Kriterium | Fundlinie | Lichtung | Takt |
|---|---|---|---|
| Eigenständigkeit im Scanner-Markt | Sehr gut | Mittel | Gut |
| Vertrauen bei persönlichen Unterlagen | Sehr gut | Sehr gut | Gut |
| Fristen als erkennbarer Produktvorteil | Sehr gut | Gut | Sehr gut |
| Leichtigkeit nach Projektstandard | Sehr gut | Sehr gut | Gut |
| Risiko der Verwechslung im Portfolio | Mittel | Gering bis mittel | Mittel |
| Entscheidung | **Weiterentwickeln** | Reserve | Zurückstellen |

---

## 2. Vierzehn statische HTML-Entwürfe

**Gemeinsame Festlegungen [E]:**

- Alle Blöcke verwenden die CSS-Variablen von **Fundlinie** aus Abschnitt 1.2.
- Die fiktive Beispielsituation spielt am **15. Dezember 2026**. Lea und Martin Faber haben zwölf Dokumente abgelegt. Der Glasfaservertrag ist das neueste Dokument.
- Die normalen Ansichten erhalten die beschriftete Menüleiste. Scannen und Ablegen sind zusammenhängende modale Arbeitsschritte ohne zusätzliche Menüleiste. Das vermeidet versehentliche Abbrüche.
- Die Kamerabilder und PDF-Seiten sind ausschließlich mit HTML und Inline-SVG nachgebildete Gebrauchsmuster.
- Der obere Freiraum ist für die iPhone-Systemanzeige reserviert; die Statusleiste wird nicht künstlich nachgebaut.
- Die sechs Aufbau-Punkte sind im gelieferten Auftrag nicht einzeln definiert. Ich verwende daher für die Abgrenzung: **Kopf, dominantes Objekt, Inhaltsgliederung, Informationsdarstellung, Hauptaktion, Navigation**.
- Alle Varianten sind statische Entwürfe, keine getesteten Implementierungen. Insbesondere die Darstellung mit größerer iOS-Systemschrift muss später separat geprüft werden.

**Wichtiger technischer Einwand [G]:** Die vorgegebene VisionKit-Dokumentkamera lässt sich meines Wissens nicht beliebig mit einem eigenen Sucher und eigenen Bedienelementen gestalten. Die Entwürfe 2-a und 2-b sind Zielbilder. Wer sie pixelgenau umsetzen will, muss die technische Machbarkeit eines eigenen Kameraflusses prüfen. Das Vier-Tipp-Ziel ist mit der unveränderten Systemkamera nicht durch diese Entwürfe bewiesen.

### 1-a Akte – Die nächsten drei: Statt Werkzeugraster und Scanverlauf eröffnet eine persönliche Fristenspur die Haushaltsakte.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font:600 35px var(--font-head);letter-spacing:-1.2px">Akte</div>
      <div style="display:flex;align-items:center;gap:7px;color:var(--ac2);font-size:18px;font-weight:600">
        <svg width="24" height="26" viewBox="0 0 24 26" style="fill:none;stroke:var(--ac);stroke-width:2;stroke-linecap:round">
          <path d="M9 3H4V23H9M20 7H10M17 13H10M14 19H10"/>
        </svg>Folenda
      </div>
    </div>
    <div style="display:flex;gap:12px;align-items:center;background:var(--card);border:var(--rule);border-radius:var(--pill);padding:0 16px;height:46px;margin-top:16px;color:var(--sub);font-size:17px">
      <svg width="20" height="20" viewBox="0 0 24 24" style="fill:none;stroke:var(--sub);stroke-width:1.8;stroke-linecap:round">
        <circle cx="10" cy="10" r="7"/><path d="M15 15L21 21"/>
      </svg>Dokumente und Text suchen
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:22px 2px 10px">
      <span style="font:600 21px var(--font-head)">Nächste Fristen</span>
      <span style="font-size:16px;color:var(--ac2)">Alle ansehen ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:6px 16px">
      <div style="display:flex;align-items:center;gap:16px;height:71px">
        <div style="width:49px;text-align:center;color:var(--warn);font:400 30px/28px var(--font-num)">18<div style="font:500 15px var(--font)">Dez.</div></div>
        <div style="border-left:2px solid var(--ac);padding-left:13px">
          <div style="font-size:18px;font-weight:600">Glasfaservertrag</div>
          <div style="font-size:15px;color:var(--sub);margin-top:5px">„Kündigung bis 18.12.2026“</div>
        </div>
      </div>
      <div style="display:flex;align-items:center;gap:16px;height:69px;border-top:var(--rule)">
        <div style="width:49px;text-align:center;font:400 30px/28px var(--font-num)">31<div style="font:500 15px var(--font)">Jan.</div></div>
        <div style="border-left:2px solid var(--hair);padding-left:13px">
          <div style="font-size:18px;font-weight:600">Reisepass · Martin</div>
          <div style="font-size:15px;color:var(--sub);margin-top:5px">„Gültig bis 31.01.2027“</div>
        </div>
      </div>
      <div style="display:flex;align-items:center;gap:16px;height:69px;border-top:var(--rule)">
        <div style="width:49px;text-align:center;font:400 30px/28px var(--font-num)">03<div style="font:500 15px var(--font)">Apr.</div></div>
        <div style="border-left:2px solid var(--hair);padding-left:13px">
          <div style="font-size:18px;font-weight:600">Waschmaschine</div>
          <div style="font-size:15px;color:var(--sub);margin-top:5px">„Garantie bis 03.04.2027“</div>
        </div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:20px 2px 9px">
      <span style="font:600 21px var(--font-head)">Meine Mappen</span>
      <span style="color:var(--ac2);font-size:16px">Alle 7 ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:0 16px;font-size:17px">
      <div style="display:flex;justify-content:space-between;align-items:center;height:48px">
        <span style="font-weight:500">Wohnen</span><span style="color:var(--sub)">3 Dokumente ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:48px;border-top:var(--rule)">
        <span>Versicherung</span><span style="color:var(--sub)">2 Dokumente ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:48px;border-top:var(--rule)">
        <span>Ausweise</span><span style="color:var(--sub)">2 Dokumente ›</span>
      </div>
    </div>
    <div style="font:600 20px var(--font-head);margin:19px 2px 9px">Zuletzt abgelegt</div>
    <div style="display:flex;justify-content:space-between;align-items:center;padding:0 2px;font-size:17px">
      <div>Glasfaservertrag<div style="font-size:15px;color:var(--sub);margin-top:5px">Wohnen · Lea Faber</div></div>
      <span style="color:var(--sub);font-size:15px">Heute ›</span>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Akte</span>
    <span>Fristen</span>
    <span style="height:48px;background:var(--ac);color:var(--onac);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span>Notfallmappe</span><span>Ich</span>
  </div>
</div>
```

### 1-b Akte – Das Mappenregal: Sieben schmale Aktenrücken ersetzen das Werkzeugraster und machen den Umfang des Haushalts sichtbar.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <div style="font:600 35px var(--font-head);letter-spacing:-1px">Akte</div>
      <div style="color:var(--sub);font-size:16px">12 Dokumente</div>
    </div>
    <div style="display:flex;align-items:center;gap:12px;background:var(--card);border:var(--rule);height:46px;border-radius:var(--pill);margin:16px 0 22px;padding:0 16px;color:var(--sub);font-size:17px">
      <svg width="20" height="20" viewBox="0 0 24 24" style="stroke:var(--sub);fill:none;stroke-width:1.8;stroke-linecap:round">
        <circle cx="10" cy="10" r="7"/><path d="M15 15L21 21"/>
      </svg>In der Akte suchen
    </div>
    <div style="font:600 21px var(--font-head);margin-bottom:11px">Meine Mappen</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:16px 7px 14px;display:grid;grid-template-columns:repeat(7,1fr);font-size:16px;text-align:center">
      <div>
        <div style="writing-mode:vertical-rl;transform:rotate(180deg);height:123px;margin:auto;text-align:left">Ausweise</div>
        <div style="font:400 24px var(--font-num);margin-top:12px">2</div>
      </div>
      <div style="border-left:var(--rule);color:var(--ac2)">
        <div style="writing-mode:vertical-rl;transform:rotate(180deg);height:123px;margin:auto;text-align:left;font-weight:600">Wohnen</div>
        <div style="font:500 24px var(--font-num);margin-top:12px">3</div>
      </div>
      <div style="border-left:var(--rule)">
        <div style="writing-mode:vertical-rl;transform:rotate(180deg);height:123px;margin:auto;text-align:left">Versicherung</div>
        <div style="font:400 24px var(--font-num);margin-top:12px">2</div>
      </div>
      <div style="border-left:var(--rule)">
        <div style="writing-mode:vertical-rl;transform:rotate(180deg);height:123px;margin:auto;text-align:left">Auto</div>
        <div style="font:400 24px var(--font-num);margin-top:12px">1</div>
      </div>
      <div style="border-left:var(--rule)">
        <div style="writing-mode:vertical-rl;transform:rotate(180deg);height:123px;margin:auto;text-align:left">Gesundheit</div>
        <div style="font:400 24px var(--font-num);margin-top:12px">2</div>
      </div>
      <div style="border-left:var(--rule)">
        <div style="writing-mode:vertical-rl;transform:rotate(180deg);height:123px;margin:auto;text-align:left">Arbeit</div>
        <div style="font:400 24px var(--font-num);margin-top:12px">1</div>
      </div>
      <div style="border-left:var(--rule)">
        <div style="writing-mode:vertical-rl;transform:rotate(180deg);height:123px;margin:auto;text-align:left">Garantien</div>
        <div style="font:400 24px var(--font-num);margin-top:12px">1</div>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin:12px 2px 20px;font-size:15px">
      <span style="color:var(--sub)">Wohnen: Mietvertrag abgelegt</span>
      <span style="color:var(--ac2)">Prüfen ›</span>
    </div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin-bottom:9px">
      <span style="font:600 21px var(--font-head)">Nächste Fristen</span><span style="color:var(--ac2);font-size:16px">Alle ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:5px 16px">
      <div style="display:flex;align-items:center;gap:14px;height:55px">
        <span style="font:500 18px var(--font-num);color:var(--warn);width:56px">18.12.</span>
        <div style="font-size:17px">Glasfaservertrag<div style="font-size:14px;color:var(--sub)">„Kündigung bis 18.12.2026“</div></div>
      </div>
      <div style="display:flex;align-items:center;gap:14px;height:55px;border-top:var(--rule)">
        <span style="font:400 18px var(--font-num);width:56px">31.01.</span>
        <div style="font-size:17px">Reisepass · Martin<div style="font-size:14px;color:var(--sub)">„Gültig bis 31.01.2027“</div></div>
      </div>
      <div style="display:flex;align-items:center;gap:14px;height:55px;border-top:var(--rule)">
        <span style="font:400 18px var(--font-num);width:56px">03.04.</span>
        <div style="font-size:17px">Waschmaschine<div style="font-size:14px;color:var(--sub)">„Garantie bis 03.04.2027“</div></div>
      </div>
    </div>
    <div style="font:600 20px var(--font-head);margin:18px 0 9px">Zuletzt abgelegt</div>
    <div style="display:flex;justify-content:space-between;font-size:17px">
      <span>Glasfaservertrag</span><span style="color:var(--sub)">Wohnen ›</span>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Akte</span><span>Fristen</span>
    <span style="height:48px;background:var(--ac);color:var(--onac);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span>Notfallmappe</span><span>Ich</span>
  </div>
</div>
```

### 2-a Scannen – Das nächste Blatt: Ein beschrifteter Auslöser und der Seitenstand ersetzen Aufnahme-Modi, Galerieknopf und das unbeschriftete Kamerasymbol.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between;height:42px;font-size:17px">
      <span style="color:var(--ac2)">Abbrechen</span>
      <span style="font-weight:600;font-size:19px">Scannen</span>
      <span style="color:var(--ac2)">Blitz: Auto</span>
    </div>
    <div style="font:600 27px var(--font-head);letter-spacing:-.6px;margin:19px 0 7px">Seite 2 aufnehmen</div>
    <div style="color:var(--sub);font-size:17px">Eine Seite ist bereits aufgenommen.</div>
    <div style="position:relative;height:414px;margin-top:22px;background:var(--hair);border-radius:var(--radius);overflow:hidden">
      <div style="position:absolute;left:48px;top:29px;width:251px;height:350px;background:var(--card);transform:rotate(-2deg);box-sizing:border-box;padding:26px 20px">
        <div style="font-size:12px;color:var(--sub);display:flex;justify-content:space-between">
          <span>Elbufer Netz</span><span>Seite 2 von 2</span>
        </div>
        <div style="font-size:19px;font-weight:600;margin-top:28px">Vertragslaufzeit</div>
        <div style="font-size:13px;line-height:1.55;margin-top:14px">
          Vertragsbeginn: 01.02.2025<br>
          Vertragsende: 31.01.2027
        </div>
        <div style="border-top:var(--rule);margin-top:17px;padding-top:15px;font-size:13px;line-height:1.55">
          Kündigung bis 18.12.2026<br>
          Maßgeblich ist der Eingang der Kündigung.
        </div>
        <div style="margin-top:22px;font-size:12px;line-height:1.6;color:var(--sub)">
          Bitte geben Sie bei Rückfragen Ihre Vertragsnummer an.
        </div>
        <div style="margin-top:24px;font-size:12px">Freundliche Grüße<br>Ihr Elbufer-Team</div>
      </div>
      <svg width="350" height="414" viewBox="0 0 350 414" style="position:absolute;inset:0;fill:none;stroke:var(--ac);stroke-width:2.5;stroke-linecap:round;stroke-linejoin:round">
        <path d="M66 25L35 26L36 57M265 17L304 16L305 49M46 355L47 391L80 390M277 382L314 381L313 346"/>
      </svg>
    </div>
    <div style="display:flex;justify-content:center;align-items:center;gap:9px;margin-top:15px;font-size:17px;color:var(--ac2)">
      <svg width="20" height="19" viewBox="0 0 22 20" style="fill:none;stroke:var(--ac2);stroke-width:1.8;stroke-linecap:round;stroke-linejoin:round">
        <path d="M3 10L8 15L19 4"/>
      </svg>Alle vier Kanten erkannt
    </div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--pill);height:56px;display:flex;align-items:center;justify-content:center;font-size:19px;font-weight:600;margin-top:22px">
      Seite 2 aufnehmen
    </div>
    <div style="text-align:center;font-size:17px;color:var(--ac2);padding:18px 0">Fertig mit 1 Seite</div>
    <div style="display:flex;justify-content:center;align-items:center;gap:8px;color:var(--sub);font-size:15px;margin-top:3px">
      <svg width="16" height="19" viewBox="0 0 18 21" style="fill:none;stroke:var(--sub);stroke-width:1.5">
        <rect x="3" y="9" width="12" height="10" rx="2"/><path d="M5 9V6A4 4 0 0 1 13 6V9"/>
      </svg>Der Scan bleibt auf dem iPhone.
    </div>
  </div>
</div>
```

### 2-b Scannen – Der Seitenstapel: Eine automatische Aufnahme mit sichtbarer Seitenfolge stellt das vollständige Dokument statt einzelner Kamerafunktionen in den Mittelpunkt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;font-size:17px;height:42px">
      <span style="color:var(--ac2)">Abbrechen</span>
      <span style="font-weight:600">Scannen</span>
      <span style="color:var(--ac2)">Manuell</span>
    </div>
    <div style="display:flex;align-items:baseline;gap:12px;margin-top:18px">
      <span style="font:300 46px/50px var(--font-num);color:var(--ac2)">2</span>
      <span style="font:600 23px var(--font-head)">Seiten aufgenommen</span>
    </div>
    <div style="position:relative;height:352px;background:var(--hair);border-radius:var(--radius);overflow:hidden;margin-top:16px">
      <div style="position:absolute;top:20px;left:62px;width:225px;height:310px;background:var(--card);box-sizing:border-box;padding:22px 18px">
        <div style="display:flex;justify-content:space-between;font-size:11px;color:var(--sub)">
          <span>Elbufer Netz</span><span>2 / 2</span>
        </div>
        <div style="font-size:17px;font-weight:600;margin-top:25px">Vertragslaufzeit</div>
        <div style="font-size:12px;line-height:1.6;margin-top:18px">
          Vertragsbeginn: 01.02.2025<br>
          Vertragsende: 31.01.2027
        </div>
        <div style="font-size:12px;line-height:1.65;margin-top:18px">
          Kündigung bis 18.12.2026<br>
          Maßgeblich ist der Eingang der Kündigung.
        </div>
        <div style="font-size:11px;line-height:1.6;color:var(--sub);margin-top:22px">
          Bitte geben Sie bei Rückfragen Ihre Vertragsnummer an.
        </div>
      </div>
      <svg width="350" height="352" viewBox="0 0 350 352" style="position:absolute;inset:0;fill:none;stroke:var(--ac);stroke-width:2;stroke-linecap:round">
        <path d="M84 14H55V43M266 14H294V43M55 307V337H84M266 337H294V307"/>
      </svg>
    </div>
    <div style="font-size:16px;text-align:center;color:var(--sub);margin-top:13px">Nächstes Blatt ins Bild legen</div>
    <div style="display:flex;align-items:center;gap:13px;margin-top:16px;height:88px">
      <div style="height:78px;width:58px;background:var(--card);border:var(--rule);padding:10px 8px;box-sizing:border-box">
        <div style="height:3px;background:var(--sub);width:80%"></div>
        <div style="height:1px;background:var(--hair);margin-top:9px"></div>
        <div style="height:1px;background:var(--hair);margin-top:5px"></div>
        <div style="height:1px;background:var(--hair);margin-top:5px"></div>
        <div style="font-size:13px;margin-top:11px">1</div>
      </div>
      <div style="height:78px;width:58px;background:var(--card);border:2px solid var(--ac);padding:9px 7px;box-sizing:border-box">
        <div style="height:3px;background:var(--sub);width:65%"></div>
        <div style="height:1px;background:var(--hair);margin-top:9px"></div>
        <div style="height:1px;background:var(--hair);margin-top:5px"></div>
        <div style="height:1px;background:var(--hair);margin-top:5px"></div>
        <div style="font-size:13px;margin-top:11px;color:var(--ac2)">2</div>
      </div>
      <div style="margin-left:5px;font-size:16px;line-height:1.65;color:var(--ac2)">
        Seiten prüfen ›<br>Filter und Zuschnitt ›
      </div>
    </div>
    <div style="background:var(--ac);color:var(--onac);border-radius:var(--pill);text-align:center;line-height:56px;font-size:19px;font-weight:600;margin-top:18px">Fertig mit 2 Seiten</div>
    <div style="text-align:center;color:var(--sub);font-size:15px;margin:19px 0">Alle Aufnahmen bleiben auf dem iPhone.</div>
  </div>
</div>
```

### 3-a Ablegen – Ein Vorschlag: Statt Filterauswahl und technischer Dateibenennung bestätigt man Mappe, Person und belegte Frist gemeinsam.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between;height:38px;font-size:17px;color:var(--ac2)">
      <span>‹ Zur Kamera</span><span>2 Seiten ansehen ›</span>
    </div>
    <div style="font:600 34px var(--font-head);letter-spacing:-1px;margin-top:19px">Ablegen</div>
    <div style="font-size:17px;color:var(--sub);margin:8px 0 21px">Bitte prüfen Sie den Vorschlag.</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:0 16px;font-size:17px">
      <div style="display:flex;align-items:center;justify-content:space-between;height:61px">
        <span style="color:var(--sub)">Art</span><span style="font-weight:500">Glasfaservertrag <span style="color:var(--ac2)">›</span></span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:61px;border-top:var(--rule)">
        <span style="color:var(--sub)">Mappe</span><span style="font-weight:500">Wohnen <span style="color:var(--ac2)">›</span></span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:61px;border-top:var(--rule)">
        <span style="color:var(--sub)">Person</span><span style="font-weight:500">Lea Faber <span style="color:var(--ac2)">›</span></span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:23px 2px 10px">
      <span style="font:600 21px var(--font-head)">Erkannte Frist</span><span style="font-size:16px;color:var(--ac2)">Ändern ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:17px 16px">
      <div style="font-size:17px">Kündigung bis</div>
      <div style="font:400 32px var(--font-num);color:var(--warn);margin-top:4px;letter-spacing:-.5px">18. Dezember 2026</div>
      <div style="display:flex;align-items:stretch;gap:10px;background:var(--tint);border-radius:var(--small-radius);padding:13px 12px;margin:15px 0 13px">
        <svg width="13" height="48" viewBox="0 0 13 48" style="flex-shrink:0;fill:none;stroke:var(--ac);stroke-width:2;stroke-linecap:round;stroke-linejoin:round">
          <path d="M11 2H3V46H11"/>
        </svg>
        <div style="font-size:16px;line-height:1.45">
          „Kündigung bis 18.12.2026“
          <div style="color:var(--ac2);font-size:15px;margin-top:3px">Seite 2 · Textstelle öffnen ›</div>
        </div>
      </div>
      <div style="font-size:15px;color:var(--sub)">Lesesicherheit: hoch</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:15px;border-top:var(--rule);padding-top:15px;font-size:16px">
        <span>Erinnerung</span><span style="color:var(--ac2)">16.12., 09:00 Uhr ›</span>
      </div>
    </div>
    <div style="position:absolute;bottom:48px;left:20px;right:20px">
      <div style="background:var(--ac);color:var(--onac);border-radius:var(--pill);font-size:19px;font-weight:600;text-align:center;line-height:56px">In „Wohnen“ ablegen</div>
      <div style="text-align:center;color:var(--sub);font-size:15px;margin-top:14px">Als PDF mit Frist und Erinnerung</div>
    </div>
  </div>
</div>
```

### 3-b Ablegen – Erst der Beleg: Der vergrößerte Originalausschnitt steht oberhalb der Ablagedaten und macht die Erkennung unmittelbar kontrollierbar.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:55px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:38px;font-size:17px;color:var(--ac2)">
      <span>‹ Zur Kamera</span><span>2 Seiten ›</span>
    </div>
    <div style="font:600 30px var(--font-head);letter-spacing:-.7px;margin:18px 0 8px">Stimmt diese Frist?</div>
    <div style="font-size:17px;color:var(--sub)">Aus dem Vertrag von Elbufer Netz</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);margin-top:20px;padding:20px 16px">
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:15px;color:var(--sub)">
        <span>Original · Seite 2 von 2</span><span style="color:var(--ac2)">Vergrößern ›</span>
      </div>
      <div style="margin:22px 0 16px;font-size:17px;line-height:1.65">
        Vertragsende: 31.01.2027
        <div style="display:flex;align-items:center;gap:7px;margin:6px -4px;background:var(--tint);padding:8px 4px">
          <svg width="13" height="30" viewBox="0 0 13 30" style="fill:none;stroke:var(--ac);stroke-width:2;stroke-linecap:round">
            <path d="M11 2H3V28H11"/>
          </svg>
          <span style="font-weight:600">Kündigung bis 18.12.2026</span>
        </div>
        Maßgeblich ist der Eingang der Kündigung.
      </div>
      <div style="border-top:var(--rule);padding-top:15px;display:flex;justify-content:space-between;align-items:center">
        <span style="font-size:15px;color:var(--sub)">Lesesicherheit: hoch</span>
        <span style="color:var(--ac2);font-size:16px">Korrigieren ›</span>
      </div>
    </div>
    <div style="margin:18px 2px 11px;display:flex;align-items:baseline;justify-content:space-between">
      <span style="font:600 20px var(--font-head)">Ablagevorschlag</span>
      <span style="font-size:16px;color:var(--ac2)">Ändern ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:16px">
      <div style="font-size:20px;font-weight:600">Glasfaservertrag</div>
      <div style="font-size:17px;color:var(--sub);margin-top:7px">Wohnen · Lea Faber</div>
      <div style="display:flex;align-items:center;justify-content:space-between;border-top:var(--rule);margin-top:16px;padding-top:15px;font-size:16px">
        <span>Erinnern am</span><span style="color:var(--ac2)">16.12., 09:00 Uhr ›</span>
      </div>
    </div>
    <div style="position:absolute;bottom:43px;left:20px;right:20px">
      <div style="font-size:16px;color:var(--ac2);text-align:center;margin-bottom:18px">Ohne Frist ablegen</div>
      <div style="font-size:18px;font-weight:600;color:var(--onac);background:var(--ac);border-radius:var(--pill);line-height:56px;text-align:center">Bestätigen und ablegen</div>
    </div>
  </div>
</div>
```

### 4-a Dokument – Die Fundstelle: Eine lesbare Dokumentseite mit verknüpfter Frist ersetzt das Miniaturenraster und die Sammlung von PDF-Werkzeugen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between;height:40px;color:var(--ac2);font-size:17px">
      <span>‹ Wohnen</span><span>Bearbeiten</span>
    </div>
    <div style="font:600 29px var(--font-head);letter-spacing:-.7px;margin-top:13px">Glasfaservertrag</div>
    <div style="color:var(--sub);font-size:16px;margin-top:7px">Lea Faber · Elbufer Netz · 2 Seiten</div>
    <div style="display:flex;align-items:center;gap:27px;margin:23px 0 12px;font-size:17px">
      <span style="font-weight:600;color:var(--ac2);padding-bottom:8px;border-bottom:2px solid var(--ac)">Seiten</span>
      <span style="padding-bottom:8px">Erkannter Text</span>
      <span style="margin-left:auto;color:var(--sub);padding-bottom:8px">‹ 2 / 2 ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:21px 19px">
      <div style="display:flex;justify-content:space-between;font-size:14px;color:var(--sub)">
        <span>Elbufer Netz</span><span>Seite 2 von 2</span>
      </div>
      <div style="font-size:20px;font-weight:600;margin-top:24px">Vertragslaufzeit</div>
      <div style="font-size:16px;line-height:1.6;margin-top:12px">
        Vertragsbeginn: 01.02.2025<br>
        Vertragsende: 31.01.2027
      </div>
      <div style="position:relative;margin:13px -8px 7px;background:var(--tint);padding:10px 8px 10px 25px;font-size:16px;font-weight:600">
        <svg width="12" height="32" viewBox="0 0 12 32" style="position:absolute;left:7px;top:4px;stroke:var(--ac);fill:none;stroke-width:2;stroke-linecap:round">
          <path d="M10 2H3V30H10"/>
        </svg>Kündigung bis 18.12.2026
      </div>
      <div style="font-size:16px;line-height:1.5">Maßgeblich ist der Eingang der Kündigung.</div>
      <div style="font-size:15px;color:var(--ac2);text-align:right;margin-top:15px">Ganze Seite öffnen ›</div>
    </div>
    <div style="margin:17px 1px;display:flex;align-items:center;gap:16px">
      <div style="font:400 33px/32px var(--font-num);text-align:center;color:var(--warn);min-width:54px">18<div style="font:500 15px var(--font)">Dez.</div></div>
      <div style="flex:1">
        <div style="font-size:17px;font-weight:600">Kündigungsfrist</div>
        <div style="font-size:15px;color:var(--sub);margin-top:5px">Erinnerung am 16.12., 09:00 Uhr</div>
      </div>
      <span style="color:var(--ac2);font-size:23px">›</span>
    </div>
    <div style="border-radius:var(--pill);background:var(--ac);color:var(--onac);height:54px;display:flex;align-items:center;justify-content:center;gap:10px;font-size:18px;font-weight:600;margin-top:19px">
      <svg width="20" height="22" viewBox="0 0 22 24" style="fill:none;stroke:var(--onac);stroke-width:1.7;stroke-linecap:round;stroke-linejoin:round">
        <path d="M11 15V2M6 7L11 2L16 7M6 10H3V22H19V10H16"/>
      </svg>PDF teilen
    </div>
    <div style="color:var(--sub);text-align:center;font-size:15px;margin-top:12px">Beide Seiten · ohne Wasserzeichen</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Akte</span><span>Fristen</span>
    <span style="height:48px;background:var(--tint);color:var(--ac2);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span>Notfallmappe</span><span>Ich</span>
  </div>
</div>
```

### 4-b Dokument – Der Lesemodus: Die wichtigste Vertragsinformation und durchsuchbarer Text erscheinen vor der grafischen Seitenansicht.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:53px 20px 0">
    <div style="display:flex;justify-content:space-between;align-items:center;height:40px;font-size:17px;color:var(--ac2)">
      <span>‹ Wohnen</span><span>Bearbeiten</span>
    </div>
    <div style="font:600 29px var(--font-head);letter-spacing:-.7px;margin-top:13px">Glasfaservertrag</div>
    <div style="font-size:16px;color:var(--sub);margin-top:7px">Lea Faber · 2 Seiten · PDF</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:17px 16px;margin-top:20px">
      <div style="display:flex;align-items:center;justify-content:space-between;font-size:17px">
        <span>Kündigung bis</span><span style="color:var(--ac2);font-size:16px">Frist öffnen ›</span>
      </div>
      <div style="font:400 33px var(--font-num);letter-spacing:-.7px;color:var(--warn);margin-top:7px">18. Dezember 2026</div>
      <div style="border-left:2px solid var(--ac);padding-left:11px;margin-top:13px;font-size:16px;line-height:1.5">
        „Kündigung bis 18.12.2026“<br>
        <span style="font-size:15px;color:var(--ac2)">Im Original ansehen · Seite 2 ›</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:22px 1px 10px">
      <span style="font:600 21px var(--font-head)">Erkannter Text</span>
      <span style="font-size:16px;color:var(--ac2)">Suchen ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:16px 17px">
      <div style="font-size:15px;color:var(--sub)">Seite 2 von 2</div>
      <div style="margin-top:11px;font-size:18px;font-weight:600">Vertragslaufzeit</div>
      <div style="margin-top:9px;font-size:17px;line-height:1.55">
        Vertragsbeginn: 01.02.2025<br>
        Vertragsende: 31.01.2027<br>
        Kündigung bis 18.12.2026
      </div>
      <div style="font-size:17px;line-height:1.5;margin-top:9px">Maßgeblich ist der Eingang der Kündigung.</div>
      <div style="display:flex;align-items:center;justify-content:space-between;border-top:var(--rule);padding-top:13px;margin-top:13px;color:var(--ac2);font-size:16px">
        <span>Beide Seiten ansehen</span><span>Text kopieren</span>
      </div>
    </div>
    <div style="font-size:18px;font-weight:600;color:var(--onac);background:var(--ac);border-radius:var(--pill);text-align:center;line-height:54px;margin-top:18px">PDF teilen</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Akte</span><span>Fristen</span>
    <span style="height:48px;background:var(--tint);color:var(--ac2);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span>Notfallmappe</span><span>Ich</span>
  </div>
</div>
```

### 5-a Fristen – Die Datumsspur: Statt eines chronologischen Dateiverlaufs ordnet ein vertikaler Zeitstrahl die anstehenden Verpflichtungen mit ihren Quellen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <div style="font:600 35px var(--font-head);letter-spacing:-1px">Fristen</div>
      <div style="font-size:16px;color:var(--ac2)">Alle Personen ›</div>
    </div>
    <div style="font-size:17px;color:var(--sub);margin-top:8px">3 anstehende Fristen</div>
    <div style="display:flex;gap:29px;align-items:center;font-size:17px;margin-top:23px">
      <span style="padding-bottom:10px;border-bottom:2px solid var(--ac);color:var(--ac2);font-weight:600">Anstehend</span>
      <span style="padding-bottom:10px;color:var(--sub)">Erledigt</span>
    </div>
    <div style="display:flex;gap:13px;margin-top:18px">
      <div style="width:62px;text-align:center;flex-shrink:0;padding-top:14px;color:var(--warn)">
        <div style="font:300 39px/40px var(--font-num)">18</div>
        <div style="font-size:16px;margin-top:4px">Dez.</div>
        <div style="font-size:14px;color:var(--sub);margin-top:3px">2026</div>
        <div style="height:53px;width:1px;background:var(--hair);margin:11px auto 0"></div>
      </div>
      <div style="flex:1;background:var(--card);border:var(--rule);border-radius:var(--radius);padding:15px 13px">
        <div style="font-size:18px;font-weight:600">Glasfaservertrag</div>
        <div style="font-size:15px;color:var(--warn);margin-top:6px">Kündigung · noch 3 Tage</div>
        <div style="font-size:15px;line-height:1.4;border-left:2px solid var(--ac);padding-left:8px;margin-top:12px">„Kündigung bis 18.12.2026“</div>
        <div style="font-size:14px;margin-top:5px;color:var(--sub)">Seite 2 · Lea Faber</div>
        <div style="font-size:15px;color:var(--ac2);border-top:var(--rule);padding-top:11px;margin-top:12px">Erinnerung: 16.12., 09:00 ›</div>
      </div>
    </div>
    <div style="display:flex;gap:13px;margin-top:14px">
      <div style="width:62px;text-align:center;flex-shrink:0;padding-top:14px">
        <div style="font:300 39px/40px var(--font-num)">31</div>
        <div style="font-size:16px;margin-top:4px">Jan.</div>
        <div style="font-size:14px;color:var(--sub);margin-top:3px">2027</div>
        <div style="height:53px;width:1px;background:var(--hair);margin:11px auto 0"></div>
      </div>
      <div style="flex:1;background:var(--card);border:var(--rule);border-radius:var(--radius);padding:15px 13px">
        <div style="font-size:18px;font-weight:600">Reisepass</div>
        <div style="font-size:15px;color:var(--sub);margin-top:6px">Gültigkeit endet</div>
        <div style="font-size:15px;line-height:1.4;border-left:2px solid var(--ac);padding-left:8px;margin-top:12px">„Gültig bis 31.01.2027“</div>
        <div style="font-size:14px;margin-top:5px;color:var(--sub)">Seite 1 · Martin Faber</div>
        <div style="font-size:15px;color:var(--ac2);border-top:var(--rule);padding-top:11px;margin-top:12px">Erinnerung: 02.01., 09:00 ›</div>
      </div>
    </div>
    <div style="display:flex;gap:13px;margin-top:14px">
      <div style="width:62px;text-align:center;flex-shrink:0;padding-top:14px">
        <div style="font:300 39px/40px var(--font-num)">03</div>
        <div style="font-size:16px;margin-top:4px">Apr.</div>
        <div style="font-size:14px;color:var(--sub);margin-top:3px">2027</div>
      </div>
      <div style="flex:1;background:var(--card);border:var(--rule);border-radius:var(--radius);padding:15px 13px">
        <div style="font-size:18px;font-weight:600">Waschmaschine</div>
        <div style="font-size:15px;color:var(--sub);margin-top:6px">Garantie endet</div>
        <div style="font-size:15px;line-height:1.4;border-left:2px solid var(--ac);padding-left:8px;margin-top:12px">„Garantie bis 03.04.2027“</div>
        <div style="font-size:14px;margin-top:5px;color:var(--sub)">Seite 1 · Lea Faber</div>
        <div style="font-size:15px;color:var(--ac2);border-top:var(--rule);padding-top:11px;margin-top:12px">Erinnerung: 20.03., 09:00 ›</div>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span>Akte</span><span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Fristen</span>
    <span style="height:48px;background:var(--ac);color:var(--onac);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span>Notfallmappe</span><span>Ich</span>
  </div>
</div>
```

### 5-b Fristen – Was zuerst ansteht: Eine große, unmittelbar bearbeitbare Frist ersetzt gleichgewichtete Dateizeilen und technische Schnellaktionen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;align-items:baseline;justify-content:space-between">
      <div style="font:600 35px var(--font-head);letter-spacing:-1px">Fristen</div>
      <div style="color:var(--ac2);font-size:16px">Erledigte ›</div>
    </div>
    <div style="font-size:17px;color:var(--sub);margin-top:8px">Heute ist der 15. Dezember 2026.</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:19px 17px;margin-top:22px">
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span style="font-size:19px;font-weight:600">Glasfaservertrag</span>
        <span style="font-size:16px;color:var(--warn)">Noch 3 Tage</span>
      </div>
      <div style="font-size:17px;margin-top:19px">Kündigung bis</div>
      <div style="font:300 36px var(--font-num);letter-spacing:-1px;color:var(--warn);margin-top:5px">18. Dezember</div>
      <div style="font-size:16px;color:var(--sub);margin-top:6px">2026 · Lea Faber</div>
      <div style="display:flex;align-items:center;gap:9px;background:var(--tint);border-radius:var(--small-radius);padding:13px 12px;margin-top:17px">
        <svg width="13" height="44" viewBox="0 0 13 44" style="fill:none;stroke:var(--ac);stroke-width:2;stroke-linecap:round">
          <path d="M11 2H3V42H11"/>
        </svg>
        <div style="font-size:16px;line-height:1.5">„Kündigung bis 18.12.2026“<div style="font-size:15px;color:var(--ac2)">Original auf Seite 2 ›</div></div>
      </div>
      <div style="font-size:16px;display:flex;justify-content:space-between;align-items:center;margin:18px 0">
        <span>Erinnerung</span><span style="color:var(--ac2)">16.12., 09:00 Uhr ›</span>
      </div>
      <div style="border-radius:var(--pill);background:var(--ac);color:var(--onac);line-height:50px;text-align:center;font-weight:600;font-size:17px">Als erledigt markieren</div>
      <div style="font-size:14px;color:var(--sub);text-align:center;margin-top:11px">Der Vertrag wird dadurch nicht gekündigt.</div>
    </div>
    <div style="font:600 21px var(--font-head);margin:21px 1px 10px">Danach</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:3px 15px">
      <div style="height:66px;display:flex;align-items:center;gap:14px">
        <div style="font:400 19px var(--font-num);width:61px">31.01.</div>
        <div style="font-size:17px;flex:1">Reisepass · Martin<div style="font-size:14px;color:var(--sub);margin-top:4px">„Gültig bis 31.01.2027“</div></div>
        <span style="color:var(--ac2)">›</span>
      </div>
      <div style="height:66px;display:flex;align-items:center;gap:14px;border-top:var(--rule)">
        <div style="font:400 19px var(--font-num);width:61px">03.04.</div>
        <div style="font-size:17px;flex:1">Waschmaschine<div style="font-size:14px;color:var(--sub);margin-top:4px">„Garantie bis 03.04.2027“</div></div>
        <span style="color:var(--ac2)">›</span>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span>Akte</span><span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Fristen</span>
    <span style="height:48px;background:var(--tint);color:var(--ac2);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span>Notfallmappe</span><span>Ich</span>
  </div>
</div>
```

### 6-a Notfallmappe – Bewusst auswählen: Die Auswahl persönlicher Mappen und eine sofort verständliche Inhaltsvorschau ersetzen das Raster aus Exportformaten und Versandkanälen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="font:600 32px var(--font-head);letter-spacing:-.9px">Notfallmappe</div>
    <div style="font-size:17px;line-height:1.4;color:var(--sub);margin-top:8px">Wichtige Unterlagen für Angehörige als eine PDF.</div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:20px 1px 10px">
      <span style="font:600 21px var(--font-head)">Mappen auswählen</span>
      <span style="font-size:15px;color:var(--ac2)">Alle 7 ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:0 15px">
      <div style="display:flex;align-items:center;gap:13px;height:57px">
        <svg width="24" height="24" viewBox="0 0 24 24" style="fill:none;stroke:var(--ac);stroke-width:1.8;stroke-linejoin:round;stroke-linecap:round">
          <rect x="2" y="2" width="20" height="20" rx="5"/><path d="M6 12L10 16L18 8"/>
        </svg>
        <span style="font-size:17px;flex:1">Gesundheit</span><span style="font-size:15px;color:var(--sub)">2 Dokumente</span>
      </div>
      <div style="display:flex;align-items:center;gap:13px;height:57px;border-top:var(--rule)">
        <svg width="24" height="24" viewBox="0 0 24 24" style="fill:none;stroke:var(--ac);stroke-width:1.8;stroke-linejoin:round;stroke-linecap:round">
          <rect x="2" y="2" width="20" height="20" rx="5"/><path d="M6 12L10 16L18 8"/>
        </svg>
        <span style="font-size:17px;flex:1">Versicherung</span><span style="font-size:15px;color:var(--sub)">2 Dokumente</span>
      </div>
      <div style="display:flex;align-items:center;gap:13px;height:57px;border-top:var(--rule)">
        <svg width="24" height="24" viewBox="0 0 24 24" style="fill:none;stroke:var(--sub);stroke-width:1.5">
          <rect x="2" y="2" width="20" height="20" rx="5"/>
        </svg>
        <span style="font-size:17px;flex:1">Ausweise</span><span style="font-size:15px;color:var(--sub)">2 Dokumente</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:20px 1px 10px">
      <span style="font:600 20px var(--font-head)">Inhaltsverzeichnis</span>
      <span style="font-size:15px;color:var(--ac2)">Prüfen ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:13px 16px;font-size:16px;line-height:31px">
      <div style="display:flex;justify-content:space-between"><span>Medikamentenplan</span><span style="color:var(--sub)">S. 2</span></div>
      <div style="display:flex;justify-content:space-between"><span>Vorsorgevollmacht</span><span style="color:var(--sub)">S. 3</span></div>
      <div style="display:flex;justify-content:space-between"><span>Haftpflichtversicherung</span><span style="color:var(--sub)">S. 5</span></div>
      <div style="display:flex;justify-content:space-between"><span>Auslandskrankenversicherung</span><span style="color:var(--sub)">S. 7</span></div>
    </div>
    <div style="font-size:15px;color:var(--sub);margin:13px 2px 0;line-height:1.4">Enthält Gesundheitsdaten. Bitte vor dem Teilen die Auswahl prüfen.</div>
    <div style="font-size:18px;font-weight:600;text-align:center;line-height:54px;border-radius:var(--pill);background:var(--ac);color:var(--onac);margin-top:14px">PDF teilen · 7 Seiten</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span>Akte</span><span>Fristen</span>
    <span style="height:48px;background:var(--tint);color:var(--ac2);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Notfallmappe</span><span>Ich</span>
  </div>
</div>
```

### 6-b Notfallmappe – Das fertige Inhaltsverzeichnis: Eine vollständige Vorschau der zusammengeführten PDF tritt an die Stelle einer technischen Exportseite.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="font:600 32px var(--font-head);letter-spacing:-.9px">Notfallmappe</div>
    <div style="font-size:17px;color:var(--sub);margin-top:8px">4 Dokumente aus 2 Mappen</div>
    <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;margin:20px 0 16px;font-size:16px">
      <span>Gesundheit, Versicherung</span>
      <span style="color:var(--ac2);font-weight:500">Ändern ›</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:23px 19px">
      <div style="display:flex;justify-content:space-between;align-items:center;color:var(--sub);font-size:15px">
        <span>Vorschau der PDF</span><span>Seite 1 von 7</span>
      </div>
      <div style="font:600 25px var(--font-head);letter-spacing:-.5px;margin-top:26px">Lea Faber</div>
      <div style="font-size:17px;margin-top:6px;color:var(--sub)">Notfallmappe · 15.12.2026</div>
      <div style="font-size:19px;font-weight:600;margin-top:25px">Inhaltsverzeichnis</div>
      <div style="margin-top:17px;font-size:17px;font-weight:600;color:var(--ac2)">Gesundheit</div>
      <div style="display:flex;justify-content:space-between;font-size:16px;line-height:34px;margin-top:5px">
        <span>Medikamentenplan</span><span style="font-family:var(--font-num)">2</span>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:16px;line-height:34px">
        <span>Vorsorgevollmacht</span><span style="font-family:var(--font-num)">3</span>
      </div>
      <div style="border-top:var(--rule);padding-top:15px;margin-top:12px;font-size:17px;font-weight:600;color:var(--ac2)">Versicherung</div>
      <div style="display:flex;justify-content:space-between;font-size:16px;line-height:34px;margin-top:5px">
        <span>Haftpflichtversicherung</span><span style="font-family:var(--font-num)">5</span>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:16px;line-height:34px">
        <span>Auslandskrankenversicherung</span><span style="font-family:var(--font-num)">7</span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;border-top:var(--rule);padding-top:16px;margin-top:18px;font-size:16px;color:var(--ac2)">
        <span>Alle Seiten prüfen</span><span>1 / 7 ›</span>
      </div>
    </div>
    <div style="margin:16px 3px;color:var(--sub);font-size:15px;line-height:1.4">Die PDF enthält persönliche Gesundheitsdaten. Der Empfänger erhält eine eigene Kopie.</div>
    <div style="font-size:18px;font-weight:600;text-align:center;line-height:54px;border-radius:var(--pill);background:var(--ac);color:var(--onac)">Notfallmappe als PDF teilen</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span>Akte</span><span>Fristen</span>
    <span style="height:48px;background:var(--tint);color:var(--ac2);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Notfallmappe</span><span>Ich</span>
  </div>
</div>
```

### 7-a Ich – Mein Haushalt: Personen und der Schutz der eigenen Dokumente stehen vor Kaufoptionen und ersetzen das Konto- und Cloud-Profil.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div style="font:600 35px var(--font-head);letter-spacing:-1px">Ich</div>
      <div style="display:flex;align-items:center;gap:7px;color:var(--ac2);font-size:18px;font-weight:600">
        <svg width="24" height="26" viewBox="0 0 24 26" style="fill:none;stroke:var(--ac);stroke-width:2;stroke-linecap:round">
          <path d="M9 3H4V23H9M20 7H10M17 13H10M14 19H10"/>
        </svg>Folenda
      </div>
    </div>
    <div style="font-size:17px;color:var(--sub);margin-top:8px">Ihre Akte auf diesem iPhone</div>
    <div style="display:flex;align-items:baseline;justify-content:space-between;margin:23px 1px 10px">
      <span style="font:600 21px var(--font-head)">Mein Haushalt</span>
      <span style="color:var(--ac2);font-size:16px">Hinzufügen</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:0 16px">
      <div style="display:flex;align-items:center;justify-content:space-between;height:58px">
        <span style="font-size:18px;font-weight:500">Lea Faber</span><span style="color:var(--sub);font-size:16px">8 Dokumente ›</span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:58px;border-top:var(--rule)">
        <span style="font-size:18px;font-weight:500">Martin Faber</span><span style="color:var(--sub);font-size:16px">4 Dokumente ›</span>
      </div>
    </div>
    <div style="font:600 21px var(--font-head);margin:22px 1px 10px">Einstellungen</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:0 16px;font-size:17px">
      <div style="display:flex;align-items:center;justify-content:space-between;height:55px">
        <span>Mit Face ID sperren</span>
        <div style="background:var(--ac);border-radius:var(--pill);height:30px;width:50px;position:relative">
          <div style="position:absolute;right:3px;top:3px;width:24px;height:24px;background:var(--card);border-radius:var(--pill)"></div>
        </div>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:55px;border-top:var(--rule)">
        <span>Sprache</span><span style="color:var(--sub)">Deutsch ›</span>
      </div>
      <div style="display:flex;align-items:center;justify-content:space-between;height:55px;border-top:var(--rule)">
        <span>Datenschutz</span><span style="color:var(--ac2)">Ansehen ›</span>
      </div>
    </div>
    <div style="font:600 21px var(--font-head);margin:22px 1px 10px">Folenda Voll</div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:16px">
      <div style="font-size:17px;font-weight:500">12 von 15 Dokumenten abgelegt</div>
      <div style="font-size:15px;color:var(--sub);line-height:1.45;margin-top:7px">Kostenlos: 15 Dokumente und eine Notfallmappe.</div>
      <div style="font-size:16px;margin-top:13px">19,99 € einmalig oder 9,99 € pro Jahr</div>
      <div style="font-size:16px;color:var(--ac2);font-weight:500;margin-top:12px">Kaufmöglichkeiten ansehen ›</div>
    </div>
    <div style="font-size:15px;text-align:center;color:var(--sub);margin-top:16px">Kein Konto. Keine Werbung.</div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span>Akte</span><span>Fristen</span>
    <span style="height:48px;background:var(--ac);color:var(--onac);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span>Notfallmappe</span><span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Ich</span>
  </div>
</div>
```

### 7-b Ich – Meine Daten: Der lokale Speicherort und die tatsächliche Gratisnutzung ersetzen das klassische Benutzerkonto mit Premium-Krone.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">
  <div style="padding:54px 20px 0">
    <div style="font:600 35px var(--font-head);letter-spacing:-1px">Ich</div>
    <div style="display:flex;align-items:baseline;gap:11px;margin-top:20px">
      <span style="font:300 49px/52px var(--font-num);letter-spacing:-1.5px">12</span>
      <span style="font:600 23px var(--font-head)">Dokumente</span>
    </div>
    <div style="font-size:17px;color:var(--sub);margin-top:7px">2 Personen · 7 Mappen</div>
    <div style="margin-top:20px;background:var(--tint);border-radius:var(--radius);padding:17px 16px;display:flex;gap:15px">
      <svg width="25" height="32" viewBox="0 0 25 32" style="flex-shrink:0;stroke:var(--ac2);stroke-width:1.8;fill:none;stroke-linecap:round;stroke-linejoin:round">
        <rect x="3" y="13" width="19" height="16" rx="3"/><path d="M6 13V9A6.5 6.5 0 0 1 19 9V13M12.5 19V23"/>
      </svg>
      <div>
        <div style="font-size:18px;font-weight:600">Auf diesem iPhone</div>
        <div style="font-size:16px;line-height:1.45;margin-top:6px">Ihre Akte benötigt kein Konto. Die Texterkennung läuft auf dem Gerät.</div>
        <div style="color:var(--ac2);font-size:16px;margin-top:11px">Datenschutz ansehen ›</div>
      </div>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:0 16px;margin-top:18px;font-size:17px">
      <div style="display:flex;justify-content:space-between;align-items:center;height:55px">
        <span>Personen verwalten</span><span style="color:var(--sub)">Lea, Martin ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:55px;border-top:var(--rule)">
        <span>Face ID</span><span style="color:var(--ac2);font-weight:500">Aktiviert ›</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:55px;border-top:var(--rule)">
        <span>Sprache</span><span style="color:var(--sub)">Deutsch ›</span>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin:21px 1px 9px">
      <span style="font:600 21px var(--font-head)">Mein Tarif</span>
      <span style="font-size:16px;color:var(--sub)">Kostenlos</span>
    </div>
    <div style="background:var(--card);border:var(--rule);border-radius:var(--radius);padding:15px 16px">
      <div style="font-size:17px;font-weight:500">Noch 3 Dokumente kostenlos</div>
      <div style="font-size:15px;color:var(--sub);margin-top:7px">Eine Notfallmappe inklusive.</div>
      <div style="font-size:16px;margin-top:14px">Voll: 19,99 € einmalig</div>
      <div style="font-size:16px;margin-top:5px">oder 9,99 € jährlich</div>
      <div style="display:flex;justify-content:space-between;font-size:15px;color:var(--ac2);margin-top:14px">
        <span>Tarife ansehen ›</span><span>Kauf wiederherstellen</span>
      </div>
    </div>
  </div>
  <div style="position:absolute;bottom:0;left:0;right:0;height:95px;background:var(--card);border-top:var(--rule);display:grid;grid-template-columns:56px 70px 94px 120px 50px;text-align:center;padding-top:12px;box-sizing:border-box;font-size:15px;line-height:48px">
    <span>Akte</span><span>Fristen</span>
    <span style="height:48px;background:var(--ac);color:var(--onac);border-radius:var(--pill);font-weight:600;font-size:17px">Scannen</span>
    <span>Notfallmappe</span><span style="color:var(--ac2);font-weight:600;text-decoration:underline;text-underline-offset:8px">Ich</span>
  </div>
</div>
```

---

## 3. Empfehlung je Bildschirm und Blindtest-Antworten

### 3.1 Bewertungsmaßstab

**[S] Im gelieferten Auftrag stehen die Gewichte A–F, aber keine Definition der sechs Bewertungskriterien.** Ich werde keine angeblich vorhandene Projektdefinition erfinden.

Für diese Bewertung verwende ich folgende ausdrücklich eigene Zuordnung:

| Kriterium | Gewicht | Bewertungsfrage |
|---|---:|---|
| A – Leichtigkeit und visuelle Hierarchie | 25 % | Wirkt die Ansicht hochwertig, ruhig und unmittelbar verständlich? |
| B – Verständlichkeit für 60+ | 20 % | Sind Schrift, Begriffe, Reihenfolge und Bedienziele gut erfassbar? |
| C – Effizienz | 15 % | Kommt der Nutzer ohne unnötige Entscheidungen zum Ziel? |
| D – Markencharakter | 10 % | Ist die Ansicht als Folenda wiedererkennbar? |
| E – Produktnutzen und Vertrauen | 20 % | Werden belegte Fristen, richtige Ablage und Datenschutz glaubwürdig vermittelt? |
| F – Abstand zum Marktführer | 10 % | Ist der Aufbau eigenständig, ohne schlechter bedienbar zu werden? |

Bewertung von **1 bis 5**, einschließlich der gewichteten Umrechnung auf 100 Punkte.

`Gesamt = 5A + 4B + 3C + 2D + 4E + 2F`

Alle folgenden Bewertungen sind **[E] gestalterische Experteneinschätzungen**, keine gemessenen Ergebnisse.

### 3.2 Einzelbewertung der 14 Varianten

| Bildschirm | A | B | C | D | E | F | Gesamt |
|---|---:|---:|---:|---:|---:|---:|---:|
| **1-a Die nächsten drei** | 5 | 5 | 4 | 5 | 5 | 5 | **97** |
| 1-b Das Mappenregal | 4 | 2 | 4 | 5 | 4 | 5 | 76 |
| 2-a Das nächste Blatt | 5 | 5 | 4 | 4 | 4 | 5 | 91 |
| **2-b Der Seitenstapel** | 5 | 4 | 5 | 4 | 5 | 5 | **94** |
| **3-a Ein Vorschlag** | 5 | 5 | 5 | 5 | 5 | 5 | **100** |
| 3-b Erst der Beleg | 4 | 5 | 4 | 5 | 5 | 5 | 92 |
| **4-a Die Fundstelle** | 5 | 4 | 5 | 5 | 5 | 5 | **96** |
| 4-b Der Lesemodus | 4 | 5 | 4 | 4 | 4 | 5 | 86 |
| **5-a Die Datumsspur** | 5 | 4 | 5 | 5 | 5 | 5 | **96** |
| 5-b Was zuerst ansteht | 5 | 4 | 4 | 4 | 4 | 5 | 87 |
| **6-a Bewusst auswählen** | 4 | 5 | 5 | 4 | 5 | 5 | **93** |
| 6-b Das fertige Inhaltsverzeichnis | 5 | 5 | 4 | 4 | 4 | 5 | 91 |
| **7-a Mein Haushalt** | 5 | 5 | 5 | 4 | 5 | 5 | **98** |
| 7-b Meine Daten | 4 | 5 | 4 | 4 | 5 | 5 | 90 |

**Einordnung:** Die 100 Punkte von 3-a bedeuten, dass ich diese Variante innerhalb dieses Bewertungsrasters in allen sechs Kriterien bevorzuge. Sie bedeuten nicht, dass die Ansicht fertig, fehlerfrei oder durch Nutzertests validiert ist. Die relativ hohen Werte ergeben sich auch daraus, dass beide Varianten jeweils bereits für den konkreten Auftrag entworfen wurden, nicht als zufällige Konkurrenzentwürfe.

### 3.3 Verbindliche Auswahl für die nächste Entwurfsrunde

| Nr. | Wahl | Begründung | Was ich vom Gegenentwurf übernehme |
|---|---|---|---|
| **1 Akte** | **a** | Die Fristen sind der erkennbare Mehrwert. Die normalen Mappennamen lassen sich ohne Kopfdrehen lesen. | Dokumentenzahl und Vollständigkeitsprüfung aus b, aber innerhalb der geöffneten Mappe. |
| **2 Scannen** | **b** | Automatische Erfassung und Seitenkontrolle passen besser zum Mehrseitenscan. | Den beschrifteten manuellen Auslöser aus a als direkt erreichbare Alternative. |
| **3 Ablegen** | **a** | Mappe, Art und Person sind einzeln verständlich und änderbar. Die Frist steht mit ihrer Quelle im gleichen Blickfeld. | Die vergrößerte Originalstelle aus b bei unsicherer Erkennung. |
| **4 Dokument** | **a** | Ein Dokument ist zunächst sein Original, nicht das Ergebnis der Texterkennung. | Den gut lesbaren Textmodus aus b als zweiten Reiter. |
| **5 Fristen** | **a** | Drei Termine bleiben vergleichbar. Auch der zweite und dritte Termin erhalten eine sichtbare Erinnerung. | Die ausführliche Bearbeitung aus b nach Öffnen einer einzelnen Frist. |
| **6 Notfallmappe** | **a** | Vor der Weitergabe persönlicher Dokumente muss die Auswahl unmittelbar kontrollierbar sein. | Das vollständige Inhaltsverzeichnis und den Kopie-Hinweis aus b. |
| **7 Ich** | **a** | Der Haushalt steht im Mittelpunkt, nicht die Gratisgrenze. Weniger Verkaufsdruck, bessere Orientierung. | Kaufwiederherstellung und die konkrete Erklärung zur lokalen Texterkennung. |

**Ergebnis: 1-a · 2-b · 3-a · 4-a · 5-a · 6-a · 7-a.**

Gewichteter Mittelwert der sieben gewählten Ansichten bei gleicher Bildschirmgewichtung: **96,3 von 100 Punkten** nach dem oben definierten Entwurfsraster. Das ist eine interne Auswahlhilfe und ausdrücklich keine Prognose für App-Store-Bewertungen oder Kaufquoten.

### 3.4 Prüfung des Abstands zu CamScanner

**[S/E]** Grundlage ist der gelieferte Bildschirmkatalog. Die Unterschiede selbst sind im HTML überprüfbar; die Wahl der Vergleichsansichten und die Bewertung der Eigenständigkeit sind meine Einschätzung.

| Nr. | Vergleich | Unverwechselbare Aufbauunterschiede beider Varianten | Erkennbare Unterschiede |
|---|---|---|---:|
| 1 | B1 Start | Haushaltskopf statt Synchronisationskopf; Fristen beziehungsweise Mappen statt Werkzeugraster; keine technische Dateiliste; beschrifteter Scan-Knopf; andere Navigationsziele | 5/6 |
| 2 | B4 Kamera | Seitenstand als Leitinformation; keine Modus-Wischleiste; beschriftete Aktionen; zusammenhängende Seitenkontrolle; lokaler Verarbeitungshinweis | 5/6 |
| 3 | B5/B6 Speichern | Inhaltliche Bestätigung statt Bildfilter; Mappe und Person; Textbeleg; Frist mit Erinnerung; benannte Ablageaktion | 5/6 |
| 4 | B7/B8/B9 Dokument | Lesbare Einzelseite oder Vertragstext statt Raster; Haushaltsbezug; verknüpfte Frist; ein PDF-Knopf; Haushaltsnavigation | 5/6 |
| 5 | B1/B7 als nächster Vergleich | Datum statt Datei; zukünftige Ereignisse statt Scanverlauf; Quellen; Erinnerungen; eigener Fristenbereich | 5/6 |
| 6 | B10 Export | Haushaltsmappen statt Formate; Inhaltsverzeichnis; Dokumentenauswahl; sensible Inhalte sichtbar; ein bestimmtes Exportziel | 5/6 |
| 7 | B11/B12 Einstellungen | Haushalt statt Benutzerkonto; Personenverwaltung; lokale Sperre als Hauptthema; verständlicher Kaufstatus; eigener Menüpunkt | 5/6 |

Für Fristen und Notfallmappe fehlt im gelieferten Katalog eine direkt gleichwertige CamScanner-Ansicht. Ich werte das als **konzeptionellen Abstand**, nicht als Beweis, dass CamScanner diese Funktionen in keiner Version besitzt.

### 3.5 Blindtest-Antworten

**Ehrliche Einschränkung:** Ich kenne den Auftrag und meine eigenen Entwürfe. Damit bin ich kein unabhängiger Blindtester. Die folgende Tabelle beantwortet die Blindtest-Fragen als simulierte Ersteinschätzung. Ein tatsächlicher Blindtest mit fremden Personen oder einem unabhängigen Prüfer steht aus.

| Variante | Leicht und modern wie Cal AI? | Eher menschlich oder KI-typisch? | Erster Eindruck |
|---|---|---|---|
| **1-a** | Ja | Menschlich | „Hier sehe ich, worum ich mich kümmern muss.“ |
| 1-b | Eingeschränkt | Menschlich, aber konstruiert | „Schöne Idee, aber warum muss ich die Schrift drehen?“ |
| 2-a | Ja | Menschlich | „Ich weiß, welche Seite ich gerade aufnehme.“ |
| **2-b** | Ja | Menschlich | „Ich kann mehrere Seiten direkt hintereinander erfassen.“ |
| **3-a** | Ja, sehr | Menschlich | „Ich erkenne sofort, wo das Dokument landet und was ich bestätigen soll.“ |
| 3-b | Ja | Menschlich | „Die App zeigt mir nachvollziehbar, woher das Datum kommt.“ |
| **4-a** | Ja | Menschlich | „Ich sehe meinen Vertrag, nicht eine Werkzeugkiste.“ |
| 4-b | Überwiegend | Etwas generischer | „Angenehm zu lesen, aber wo ist das eigentliche Dokument?“ |
| **5-a** | Ja | Menschlich | „Meine nächsten Termine sind ordentlich aufgereiht.“ |
| 5-b | Ja | Leicht KI-typisch | „Sehr große Karte mit großer Zahl und großem Knopf.“ |
| **6-a** | Überwiegend | Menschlich | „Ich entscheide selbst, was meine Angehörigen bekommen.“ |
| 6-b | Ja, sehr | Menschlich | „Das sieht tatsächlich wie ein fertiges Inhaltsverzeichnis aus.“ |
| **7-a** | Ja | Menschlich | „Ein sinnvoll aufgebautes iPhone-Menü ohne Anmeldung.“ |
| 7-b | Überwiegend | Leicht KI-typisch | „Große Zahl, farbige Datenschutzkarte, Tarifkarte – schon oft gesehen.“ |

**[E] Gesamturteil zur gestalterischen Richtung:** Fundlinie erfüllt die gewünschte Leichtigkeit am überzeugendsten dort, wo die Gestaltung aus dem Dokument selbst entsteht. Die Fundstelle, das Datum und die Haushaltszuordnung sind produktspezifisch. Je mehr eine Ansicht dagegen nur aus einer großen Kennzahl und mehreren allgemeinen Karten besteht, desto austauschbarer wirkt sie.

### 3.6 Was ich vor der Designfreigabe ausdrücklich korrigieren würde

Diese Punkte betreffen unmittelbar die Bewertung und Umsetzbarkeit der gewählten Bildschirme.

| Priorität | Einwand | Konsequenz für den Entwurf |
|---|---|---|
| **Sperrgrund** | **[S] „Alles bleibt auf dem iPhone“ widerspricht der im Soll vorgesehenen Übertragung von Seitenbildern an einen Foto-KI-Anbieter.** | Für die erste Version ausschließlich lokale Verarbeitung empfehlen. Bei späterer externer Verarbeitung die Aussage präzisieren und vor jeder Übertragung verständlich informieren. Keine absolute Datenschutzbehauptung, die technisch nicht stimmt. |
| **Sperrgrund** | **[S] Ein Datum im Dokument ist nicht automatisch die richtige Kündigungsfrist.** | Vertragsende, Kündigungsfrist und Erinnerungsdatum getrennt speichern und darstellen. Keine ungeprüfte Ableitung aus einer bloßen Jahreszahl. Bei unklarer Quelle ausdrücklich „Nicht sicher erkannt – bitte eintragen“. |
| **Sperrgrund** | **[E] Eine bereits ausgewählte Notfallmappe kann zur unbeabsichtigten Weitergabe sensibler Dokumente führen.** | Beim ersten Öffnen keine Mappen vorauswählen. 6-a zeigt einen Zustand nach bewusster Auswahl. Auch einzelne Dokumente müssen abwählbar sein. |
| **Hoch** | **[G] Die VisionKit-Systemkamera ist keine frei gestaltbare Kamera-Komponente.** | Zuerst den tatsächlichen Scanweg auf einem iPhone prüfen. Entweder Systemkamera akzeptieren oder den Aufwand für eine eigene Kamera ausdrücklich einplanen. |
| **Hoch** | **[E] Das Aktenrücken-Regal ist als Idee attraktiver als in der Bedienung.** | V2 aus dem Soll nicht als Pflicht zur gedrehten Beschriftung auslegen. Variante 1-b zurückstellen. Sieben lesbare Mappen sind wertvoller als eine originelle Regalmetapher. |
| **Hoch** | **[E] Die fünf Wörter der Menüleiste sind bei 390 Pixeln bereits knapp.** | In acht Sprachen und mit vergrößerter Systemschrift testen. Keine pauschale Verkleinerung auf kaum lesbare Schrift. Für große Schrift eine alternative, höher gebaute Navigation vorsehen. |
| **Hoch** | **[S] Die angegebenen Preise und Gratisgrenzen sind Annahmen des Soll-Konzepts.** | Die Kaufangaben in 7-a und 7-b sind Entwurfsinhalte. Den Einmalkauf erst anzeigen, wenn er tatsächlich angeboten und wiederhergestellt werden kann. |
| **Hoch** | **[G/E] Apple 4.3 lässt sich nicht durch eine andere Farbwelt erledigen.** | In App, Screenshots und Prüferhinweisen die tatsächlich funktionierende Haushaltsablage, Quellenverknüpfung und Notfallmappe demonstrieren. Eine bestimmte Prüfentscheidung ist nicht vorhersagbar. |

**Mein abschließendes Urteil:** Die wichtigste Ansicht der gesamten App ist **nicht die Kamera, sondern 3-a „Ablegen“**. Dort entscheidet sich, ob Folenda ein weiterer Scanner ist oder ein eigenständiges Produkt, für das ein Haushalt Geld ausgibt. Wenn der Nutzer nach dem Fotografieren eine sinnvolle Mappe, die richtige Person und eine verständlich belegte Frist mit einem Tipp übernehmen kann, hat Folenda einen glaubwürdigen Grund, neben Apple Notizen und Dateien zu existieren. Die Gestaltung muss genau diesen Moment sichtbar machen.
