# Gegenlesen: frage-design-nachgefragt-entwurf-1

Stand: 2026-12-15 01:13 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/design-nachgefragt-entwurf-auftrag.md docs/qualitaet/gegenlesen/eingabe/design-nachgefragt-soll.md docs/qualitaet/gegenlesen/eingabe/design-nachgefragt/m-1-start.jpg docs/qualitaet/gegenlesen/eingabe/design-nachgefragt/m-2-antwort.jpg docs/qualitaet/gegenlesen/eingabe/design-nachgefragt/m-3-betrug.jpg docs/qualitaet/gegenlesen/eingabe/design-nachgefragt/m-4-verlauf.jpg docs/qualitaet/gegenlesen/eingabe/design-nachgefragt/m-5-profil.jpg · geschätzte Kosten: 0.83 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Grundstil

**Name: Eselsohr – die freundliche Gebrauchsanleitung**

**Inspiration:** Ein gut gestaltetes Nachschlagewerk für den Alltag, mit kräftigen Registerfarben, gefalteten Papierecken und der klaren Beschriftung eines vertrauten Haushaltsgeräts.

| Merkmal | Festlegung |
|---|---|
| Leseschrift | **Atkinson Hyperlegible**, Regular und Bold – unterscheidbare Buchstabenformen, auch bei eingeschränktem Sehvermögen |
| Überschriften | **Barlow Semi Condensed**, Bold und ExtraBold – platzsparend, kräftig, ohne technische Anmutung |
| Farbwelt | Helles Mintpapier, dunkle Tintenfarbe, warme Aprikose als Handlungsfarbe |
| Eigenes Erkennungszeichen | Weißer Antwortzettel mit aprikosenfarbener umgefalteter Ecke und dunklem Heftrand |
| Zweites Erkennungszeichen | Rechteckiger, doppelt eingefasster Prüfstempel mit ausgeschriebenem Urteil |
| Bedienprinzip | Die wichtigste Handlung ist die größte Fläche. Nebenhandlungen sind deutlich kleiner, aber niemals winzig. |
| Schriftgrößen | 18–19 px für Nebeninformationen, 20–23 px für Antworten, 28–38 px für Überschriften |
| Formen | Flache Flächen, sichtbare Trennlinien, fast rechtwinklige Knöpfe, keine Schatten |

```css
--bg: #DCF5ED;
--fg: #181A36;
--mute: #40465E;
--ac: #292657;
--ac2: #FFB477;
--on-ac: #FFFFFF;
--on-ac2: #181A36;
--card: #FFFFFF;
--line: #59617A;
--warn: #9D1933;
--wait: #774900;
--ok: #176139;
--radius: 6px;
--font: "Atkinson Hyperlegible", sans-serif;
--font-head: "Barlow Semi Condensed", sans-serif;
```

**Einordnung der Sicherheit meiner Aussagen:**

- **Sicher:** Die Entwürfe orientieren sich an den fünf tatsächlich mitgelieferten Vergleichsbildern und den im Auftrag genannten Ausschlüssen.
- **Aus dem Gedächtnis:** Beide Schriftfamilien sind über Google Fonts erhältlich. Atkinson Hyperlegible wurde mit besonderem Augenmerk auf die Unterscheidbarkeit von Buchstaben entwickelt.
- **Gestaltungsurteil:** Die Kombination aus Mintpapier, Tintenfarbe, Aprikose und Eselsohr ist eigenständig genug, um auch ohne App-Namen wiedererkennbar zu werden.
- **Nicht überprüfbar:** Das vollständige STILREGISTER.md und die Definitionen der Bewertungskriterien A–F liegen nicht vor. Eine vollständige Kollisionsprüfung mit den übrigen Apps wäre deshalb vorgetäuscht.

**Bewusste Abweichungen vom Vorschlag:**

1. Der Betrugs-Check gehört auf dem Start sowohl ins Menü als auch in eine eigene, verständlich beschriftete Fläche. Ein Menüpunkt allein ist für das wichtigste Alleinstellungsmerkmal zu wenig.
2. Das Profil öffnet sich als abgeschlossener Einstellungsbildschirm mit „Fertig“. Dort braucht es kein konkurrierendes Hauptmenü.
3. „Bis der Balken voll ist“ übernehme ich nicht wörtlich: Maximale Lautstärke ist kein vernünftiges allgemeines Ziel. Auch einen mechanischen Stummschalter haben nicht alle aktuellen Geräte.
4. „Kein Konto“ und „Verlauf nur auf diesem Gerät“ sind gute Aussagen. „Ihre Daten bleiben auf diesem Gerät“ wäre dagegen angesichts der vorgesehenen KI-Auswertung falsch.

---

## 2. Bildschirmentwürfe

Die folgenden Blöcke verwenden ausschließlich die oben definierten Gestaltungsvariablen. Die Schriften müssen im umgebenden Vergleichsdokument geladen sein. Oben sind 48 px für die Systemanzeige freigehalten, unten ist Platz für die Bedienung des iPhones vorgesehen.

Es handelt sich um statische Zustandsbilder, nicht um funktionsfähige Oberflächen. Die Darstellung ist für 390 × 844 px angelegt, aber nicht in einem Browser vermessen worden.

### 1-a Sprechpult: Statt eines leeren Gesprächs mit Eingabezeile steht ein ausdrücklich beschrifteter Sprechknopf über zwei Eingabewegen und einem echten Antwortzettel.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;font-size:19px;line-height:1.24">
    <header style="display:flex;align-items:center;justify-content:space-between;height:50px">
      <strong style="font:800 35px var(--font-head)">Nachgefragt</strong>
      <button style="background:var(--bg);color:var(--ac);border:2px solid var(--ac);border-radius:var(--radius);height:46px;padding:0 15px;font:700 19px var(--font)">Profil</button>
    </header>
    <div style="margin-top:8px;color:var(--mute);font-size:18px">3 Gratis-Fragen am Tag · Noch 2 frei</div>
    <button style="display:flex;align-items:center;justify-content:center;gap:17px;width:100%;height:150px;margin-top:20px;background:var(--ac);color:var(--on-ac);border:0;border-radius:var(--radius);text-align:left">
      <svg width="61" height="82" viewBox="0 0 61 82" fill="none" aria-hidden="true">
        <path d="M19 17C19 1 42 1 42 17V39C42 55 19 55 19 39Z" stroke="var(--on-ac)" stroke-width="5"/>
        <path d="M8 34V40C8 69 53 69 53 40V34M30.5 62V76M16 76H45" stroke="var(--ac2)" stroke-width="5"/>
      </svg>
      <span>
        <span style="display:block;font:800 33px var(--font-head)">Frage sprechen</span>
        <span style="display:block;margin-top:6px;font:400 19px var(--font)">Tippen, dann sprechen.</span>
      </span>
    </button>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:12px">
      <button style="height:63px;background:var(--ac2);color:var(--on-ac2);border:0;border-radius:var(--radius);font:700 21px var(--font)">Foto zeigen</button>
      <button style="height:63px;background:var(--bg);color:var(--ac);border:2px solid var(--ac);border-radius:var(--radius);font:700 21px var(--font)">Frage tippen</button>
    </div>
    <button style="display:block;width:100%;text-align:left;margin-top:22px;padding:12px 15px;background:var(--card);color:var(--fg);border:0;border-left:7px solid var(--warn)">
      <span style="display:block;color:var(--warn);font:800 26px var(--font-head)">Betrugs-Check</span>
      <span style="display:block;margin-top:3px;font:400 19px var(--font)">SMS, E-Mail oder Anruf prüfen</span>
    </button>
    <div style="margin:24px 0 9px;font:700 23px var(--font-head)">Ihr letzter Zettel</div>
    <button style="position:relative;display:block;width:100%;padding:15px 18px;text-align:left;background:var(--card);color:var(--fg);border:0;border-left:5px solid var(--ac)">
      <svg style="position:absolute;right:0;top:0" width="30" height="30" viewBox="0 0 30 30" aria-hidden="true">
        <path d="M0 0H30V30Z" fill="var(--bg)"/>
        <path d="M0 0V30H30Z" fill="var(--ac2)"/>
      </svg>
      <span style="display:block;font:700 24px var(--font-head)">Handy lauter stellen</span>
      <span style="display:block;margin:6px 0 9px;font:400 19px var(--font)">1. Drücken Sie links die obere der beiden Lautstärketasten.</span>
      <span style="font:700 18px var(--font);color:var(--ac);text-decoration:underline">Zettel öffnen</span>
    </button>
    <div style="margin-top:17px;color:var(--mute);font-size:18px">Die KI kann sich irren.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:94px 150px 146px;height:60px;padding-bottom:32px;background:var(--ac)">
    <button aria-current="page" style="border:0;background:var(--ac2);color:var(--on-ac2);font:700 18px var(--font)">Fragen</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Betrugs-Check</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Meine Zettel</button>
  </nav>
</div>
```

### 1-b Werkbank: Statt einer mittigen Frage mit Vorschlägen bietet eine asymmetrische Bedienfläche drei unmittelbar sichtbare Eingabearten und einen erklärenden Beispielzettel.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;font-size:19px;line-height:1.25">
    <header style="display:flex;align-items:center;justify-content:space-between;height:48px">
      <strong style="font:800 32px var(--font-head)">Nachgefragt</strong>
      <button style="height:46px;border:0;background:var(--bg);color:var(--ac);font:700 20px var(--font);text-decoration:underline">Profil</button>
    </header>
    <div style="margin-top:19px;font:800 32px/1.12 var(--font-head)">Was möchten Sie wissen?</div>
    <div style="display:grid;grid-template-columns:202px 140px;gap:12px;height:180px;margin-top:16px">
      <button style="display:flex;flex-direction:column;align-items:center;justify-content:center;gap:10px;border:0;background:var(--ac);color:var(--on-ac);border-radius:var(--radius)">
        <svg width="53" height="70" viewBox="0 0 53 70" fill="none" aria-hidden="true">
          <path d="M17 14C17 1 36 1 36 14V32C36 47 17 47 17 32Z" stroke="var(--on-ac)" stroke-width="5"/>
          <path d="M6 29V34C6 60 47 60 47 34V29M26 54V66M13 66H40" stroke="var(--ac2)" stroke-width="5"/>
        </svg>
        <span style="font:800 30px var(--font-head)">Sprechen</span>
        <span style="font:400 18px var(--font)">Hier tippen</span>
      </button>
      <div style="display:grid;grid-template-rows:1fr 1fr;gap:12px">
        <button style="border:0;background:var(--ac2);color:var(--on-ac2);border-radius:var(--radius);font:700 23px var(--font)">Foto<br>zeigen</button>
        <button style="border:2px solid var(--ac);background:var(--bg);color:var(--ac);border-radius:var(--radius);font:700 23px var(--font)">Frage<br>tippen</button>
      </div>
    </div>
    <div style="margin:12px 0 22px;color:var(--mute);font-size:18px">3 Gratis-Fragen am Tag</div>
    <button style="display:flex;width:100%;align-items:center;gap:13px;padding:14px 0;background:var(--bg);color:var(--fg);border:0;border-top:2px solid var(--line);border-bottom:2px solid var(--line);text-align:left">
      <span style="padding:6px 9px;border:4px double var(--warn);color:var(--warn);font:800 22px/1.07 var(--font-head)">Betrugs-<br>Check</span>
      <span style="font:700 19px/1.24 var(--font)">Verdächtige Nachricht oder Anruf?<br><span style="text-decoration:underline">Jetzt prüfen</span></span>
    </button>
    <div style="margin:19px 0 8px;font:700 22px var(--font-head)">So sieht eine Antwort aus</div>
    <div style="position:relative;background:var(--card);border-left:5px solid var(--ac);padding:15px 20px">
      <svg style="position:absolute;right:0;top:0" width="30" height="30" viewBox="0 0 30 30" aria-hidden="true">
        <path d="M0 0H30V30Z" fill="var(--bg)"/>
        <path d="M0 0V30H30Z" fill="var(--ac2)"/>
      </svg>
      <div style="font:700 18px var(--font);color:var(--mute)">Beispielzettel</div>
      <div style="margin:5px 0;font:800 25px var(--font-head)">„Update verfügbar“</div>
      <div style="font-size:20px">Für Ihr Gerät gibt es eine neue Version der Software.</div>
    </div>
    <div style="margin-top:15px;color:var(--mute);font-size:18px">Die KI kann sich irren.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:94px 150px 146px;height:60px;padding-bottom:32px;background:var(--ac)">
    <button aria-current="page" style="border:0;background:var(--ac2);color:var(--on-ac2);font:700 18px var(--font)">Fragen</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Betrugs-Check</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Meine Zettel</button>
  </nav>
</div>
```

### 2-a Gebrauchszettel: Statt einer Frageblase mit anschließendem Fließtext erscheint eine abgeschlossene Anleitung mit großen Schrittnummern, Vorleseleiste und ausgeschriebenen Folgehandlungen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;font-size:19px;line-height:1.25">
    <header style="height:48px;display:flex;justify-content:space-between;align-items:center">
      <button style="padding:0;height:46px;border:0;background:var(--bg);color:var(--ac);font:700 19px var(--font);text-decoration:underline">Zurück</button>
      <strong style="font:800 25px var(--font-head)">Ihr Zettel</strong>
      <button style="padding:0;height:46px;border:0;background:var(--bg);color:var(--ac);font:700 19px var(--font);text-decoration:underline">Profil</button>
    </header>
    <article style="position:relative;margin-top:12px;background:var(--card);border-left:6px solid var(--ac);padding:20px 17px 10px">
      <svg style="position:absolute;right:0;top:0" width="36" height="36" viewBox="0 0 36 36" aria-hidden="true">
        <path d="M0 0H36V36Z" fill="var(--bg)"/>
        <path d="M0 0V36H36Z" fill="var(--ac2)"/>
      </svg>
      <div style="font:800 32px/1.1 var(--font-head);padding-right:15px">Handy lauter stellen</div>
      <button style="width:100%;height:55px;display:flex;align-items:center;gap:12px;margin:17px 0 6px;padding:0 14px;background:var(--ac);color:var(--on-ac);border:0;border-radius:var(--radius)">
        <svg width="24" height="28" viewBox="0 0 24 28" aria-hidden="true">
          <path d="M2 2H9V26H2ZM15 2H22V26H15Z" fill="var(--ac2)"/>
        </svg>
        <span style="font:700 20px var(--font)">Vorlesen anhalten</span>
      </button>
      <div style="display:grid;grid-template-columns:38px 1fr;padding:14px 0;gap:5px">
        <strong style="font:800 34px/1 var(--font-head);color:var(--ac)">1.</strong>
        <span style="font-size:21px">Drücken Sie links die obere der beiden Lautstärketasten.</span>
      </div>
      <div style="display:grid;grid-template-columns:38px 1fr;padding:14px 0;gap:5px;border-top:1px solid var(--line)">
        <strong style="font:800 34px/1 var(--font-head);color:var(--ac)">2.</strong>
        <span style="font-size:21px">Drücken Sie mehrmals, bis es laut genug ist.</span>
      </div>
      <div style="display:grid;grid-template-columns:38px 1fr;padding:14px 0;gap:5px;border-top:1px solid var(--line)">
        <strong style="font:800 34px/1 var(--font-head);color:var(--ac)">3.</strong>
        <span style="font-size:21px">Kein Klingelton? Prüfen Sie den Schalter „Ton aus“, falls vorhanden.</span>
      </div>
    </article>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:15px">
      <button style="height:71px;border:0;border-radius:var(--radius);background:var(--ac2);color:var(--on-ac2);font:700 20px/1.1 var(--font)">Nochmal<br>einfacher</button>
      <button style="height:71px;border:2px solid var(--ac);border-radius:var(--radius);background:var(--bg);color:var(--ac);font:700 20px var(--font)">Ausführlicher</button>
    </div>
    <button style="width:100%;margin-top:12px;height:54px;background:var(--bg);color:var(--ac);border:2px solid var(--ac);border-radius:var(--radius);font:700 20px var(--font)">Mit Anna Berger teilen</button>
    <div style="margin-top:15px;color:var(--mute);font-size:18px">Die KI kann sich irren.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:94px 150px 146px;height:60px;padding-bottom:32px;background:var(--ac)">
    <button aria-current="page" style="border:0;background:var(--ac2);color:var(--on-ac2);font:700 18px var(--font)">Fragen</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Betrugs-Check</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Meine Zettel</button>
  </nav>
</div>
```

### 2-b Leseblatt: Statt eines fortlaufenden Gesprächs trennt eine dunkle Kopfzone die ursprüngliche Frage und die Vorlesefunktion von einem hellen, zeilenweise gegliederten Antwortblatt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 18px;background:var(--ac);color:var(--on-ac)">
    <header style="height:46px;display:flex;justify-content:space-between;align-items:center">
      <button style="height:46px;border:0;padding:0;background:var(--ac);color:var(--on-ac);font:700 19px var(--font);text-decoration:underline">Zurück</button>
      <button style="height:46px;border:0;padding:0;background:var(--ac);color:var(--on-ac);font:700 19px var(--font);text-decoration:underline">Profil</button>
    </header>
    <div style="margin-top:6px;font:400 18px var(--font);color:var(--ac2)">Ihre Frage</div>
    <div style="margin-top:5px;font:800 33px/1.1 var(--font-head)">Wie stelle ich mein Handy lauter?</div>
    <button style="margin-top:14px;width:100%;height:51px;background:var(--ac2);color:var(--on-ac2);border:0;border-radius:var(--radius);font:700 20px var(--font)">Noch einmal vorlesen</button>
  </div>
  <div style="padding:15px 18px 0;font-size:19px;line-height:1.23">
    <article style="background:var(--card);padding:15px 15px 7px;position:relative">
      <svg style="position:absolute;right:0;top:0" width="32" height="32" viewBox="0 0 32 32" aria-hidden="true">
        <path d="M0 0H32V32Z" fill="var(--bg)"/>
        <path d="M0 0V32H32Z" fill="var(--ac2)"/>
      </svg>
      <div style="font:800 28px var(--font-head);margin-bottom:8px">Mehr Lautstärke</div>
      <div style="display:flex;gap:13px;padding:10px 0;border-top:2px solid var(--ac)">
        <span style="font:800 25px var(--font-head);color:var(--ac)">1.</span>
        <div style="font-size:20px">Drücken Sie links die obere der beiden Lautstärketasten.</div>
      </div>
      <div style="display:flex;gap:13px;padding:10px 0;border-top:1px solid var(--line)">
        <span style="font:800 25px var(--font-head);color:var(--ac)">2.</span>
        <div style="font-size:20px">Beobachten Sie den Balken und drücken Sie weiter, bis es laut genug ist.</div>
      </div>
      <div style="display:flex;gap:13px;padding:10px 0;border-top:1px solid var(--line)">
        <span style="font:800 25px var(--font-head);color:var(--ac)">3.</span>
        <div style="font-size:20px">Falls es nicht klingelt, prüfen Sie die Einstellung „Lautlos“.</div>
      </div>
    </article>
    <div style="display:flex;align-items:stretch;margin-top:13px">
      <button style="flex:1;height:62px;border:0;background:var(--ac);color:var(--on-ac);font:700 19px/1.1 var(--font)">Nochmal<br>einfacher</button>
      <button style="flex:1;height:62px;border:2px solid var(--ac);background:var(--bg);color:var(--ac);font:700 19px var(--font)">Ausführlicher</button>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:10px">
      <button style="height:48px;padding:0;background:var(--bg);color:var(--ac);border:0;text-decoration:underline;font:700 19px var(--font)">Mit Anna teilen</button>
      <span style="font-size:18px;color:var(--mute)">KI kann sich irren.</span>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:94px 150px 146px;height:60px;padding-bottom:32px;background:var(--ac)">
    <button aria-current="page" style="border:0;background:var(--ac2);color:var(--on-ac2);font:700 18px var(--font)">Fragen</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Betrugs-Check</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Meine Zettel</button>
  </nav>
</div>
```

### 3-a Prüfbescheid: Statt einer langen Einschätzung unter einer Nachrichtenblase zeigt ein markanter Warnstempel zuerst das Urteil, unmittelbar danach die Schutzhandlung und erst anschließend die drei Gründe.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;font-size:19px;line-height:1.23">
    <header style="height:48px;display:flex;align-items:center;justify-content:space-between">
      <strong style="font:800 33px var(--font-head)">Betrugs-Check</strong>
      <button style="height:46px;padding:0 12px;border:2px solid var(--ac);border-radius:var(--radius);background:var(--bg);color:var(--ac);font:700 19px var(--font)">Profil</button>
    </header>
    <article style="margin-top:13px;padding:17px 16px 14px;background:var(--card);border-left:7px solid var(--warn);position:relative">
      <div style="display:flex;align-items:center;gap:15px">
        <strong style="display:inline-block;padding:3px 13px;border:6px double var(--warn);transform:rotate(-2deg);color:var(--warn);font:800 37px/1.15 var(--font-head)">Vorsicht</strong>
        <span style="font:700 19px/1.2 var(--font)">Paket-SMS<br>geprüft</span>
      </div>
      <div style="margin-top:20px;font:800 26px var(--font-head)">Was Sie jetzt tun</div>
      <div style="margin-top:7px;font:700 22px/1.2 var(--font);color:var(--warn)">1. Tippen Sie nicht auf den Link.</div>
      <div style="margin-top:9px;font-size:20px">2. Prüfen Sie Ihr Paket direkt beim Paketdienst.</div>
      <div style="margin:17px 0 13px;border-top:2px solid var(--line)"></div>
      <div style="color:var(--mute);font-size:18px">SMS von +44 7700 912345</div>
      <div style="font-size:18px;margin-top:4px">„Ihr Paket konnte nicht zugestellt werden …“</div>
      <div style="font-size:18px;color:var(--mute);overflow-wrap:anywhere">paket-zustellung-de.info/k8z</div>
      <div style="margin:15px 0 7px;font:800 24px var(--font-head)">Drei Warnzeichen</div>
      <div style="display:grid;grid-template-columns:25px 1fr;gap:7px 4px;font-size:19px">
        <b>1.</b><span>Kein Paketdienst genannt.</span>
        <b>2.</b><span>Keine Sendungsnummer zu sehen.</span>
        <b>3.</b><span>Die Internetadresse lässt keine Firma erkennen.</span>
      </div>
    </article>
    <div style="display:grid;grid-template-columns:137px 1fr;gap:11px;margin-top:14px">
      <button style="height:59px;border:2px solid var(--ac);border-radius:var(--radius);background:var(--bg);color:var(--ac);font:700 19px var(--font)">Vorlesen</button>
      <button style="height:59px;border:0;border-radius:var(--radius);background:var(--ac);color:var(--on-ac);font:700 19px var(--font)">Mit Anna teilen</button>
    </div>
    <div style="margin-top:13px;font-size:18px;color:var(--mute)">Die KI kann sich irren.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:94px 150px 146px;height:60px;padding-bottom:32px;background:var(--ac)">
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Fragen</button>
    <button aria-current="page" style="border:0;background:var(--ac2);color:var(--on-ac2);font:700 18px var(--font)">Betrugs-Check</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Meine Zettel</button>
  </nav>
</div>
```

### 3-b Warnband: Statt eines Gesprächs mit eingebettetem Bildschirmfoto gliedert ein farbiges Urteilsband den Bildschirm in Ergebnis, Nachricht, Begründung und Handlungsanweisung.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;font-size:19px">
    <header style="display:flex;align-items:center;justify-content:space-between;height:48px">
      <strong style="font:800 32px var(--font-head)">Betrugs-Check</strong>
      <button style="height:46px;border:0;background:var(--bg);color:var(--ac);font:700 19px var(--font);text-decoration:underline">Profil</button>
    </header>
  </div>
  <div style="display:flex;align-items:center;gap:18px;padding:16px 18px;background:var(--warn);color:var(--on-ac);margin-top:10px">
    <strong style="padding:5px 10px;border:5px double var(--on-ac);font:800 34px/1.1 var(--font-head)">Vorsicht</strong>
    <strong style="font:700 20px/1.2 var(--font)">Nicht auf den Link tippen!</strong>
  </div>
  <div style="padding:16px 18px 0;font-size:19px;line-height:1.22">
    <div style="background:var(--card);padding:12px 15px;border-left:5px solid var(--ac)">
      <div style="font:700 18px var(--font)">SMS · +44 7700 912345</div>
      <div style="margin-top:5px">„Ihr Paket konnte nicht zugestellt werden …“</div>
      <div style="color:var(--mute);font-size:18px;margin-top:3px">paket-zustellung-de.info/k8z</div>
    </div>
    <div style="font:800 27px var(--font-head);margin:17px 0 6px">Warum Vorsicht?</div>
    <div style="display:grid;grid-template-columns:31px 1fr;gap:9px 3px;padding:10px 0 14px;border-top:2px solid var(--ac)">
      <b style="color:var(--warn)">1.</b><span>Der Paketdienst fehlt im Text.</span>
      <b style="color:var(--warn)">2.</b><span>Eine Sendungsnummer fehlt im Ausschnitt.</span>
      <b style="color:var(--warn)">3.</b><span>Es ist unklar, wem die Internetadresse gehört.</span>
    </div>
    <div style="background:var(--ac);color:var(--on-ac);padding:13px 16px">
      <div style="font:800 25px var(--font-head);color:var(--ac2)">Was Sie jetzt tun</div>
      <div style="margin-top:6px;font-size:20px">1. Öffnen Sie den Link nicht.</div>
      <div style="margin-top:6px;font-size:20px">2. Fragen Sie selbst beim Paketdienst nach.</div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:10px">
      <button style="height:49px;padding:0 14px;border:2px solid var(--ac);border-radius:var(--radius);background:var(--bg);color:var(--ac);font:700 19px var(--font)">Vorlesen</button>
      <button style="height:49px;padding:0 14px;border:0;border-radius:var(--radius);background:var(--ac2);color:var(--on-ac2);font:700 19px var(--font)">Mit Anna teilen</button>
    </div>
    <div style="margin-top:12px;color:var(--mute);font-size:18px">Die KI kann sich irren.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:94px 150px 146px;height:60px;padding-bottom:32px;background:var(--ac)">
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Fragen</button>
    <button aria-current="page" style="border:0;background:var(--ac2);color:var(--on-ac2);font:700 18px var(--font)">Betrugs-Check</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Meine Zettel</button>
  </nav>
</div>
```

**Fachlicher Einwand zum Betrugs-Check:** Die drei Gründe dürfen keine erfundenen Tatsachen sein. Insbesondere ist eine britische Vorwahl kein Betrugsbeweis. Auch fehlende Angaben im sichtbaren Ausschnitt beweisen keinen Betrug. Der Stempel bewertet das Risiko, nicht die Identität des Absenders.

Für die anderen beiden Zustände würde ich dieselbe Stempelform mit `var(--wait)` für **Unklar** und `var(--ok)` für **Wohl harmlos** verwenden. Niemals „Sicher“, „Geprüft und sicher“ oder eine grüne Freigabe zum Anklicken anzeigen.

### 4-a Zettelmappe: Statt einer seitlich eingeschobenen chronologischen Gesprächsliste gibt es eine eigenständige Ablage mit aufgeschlagenem letztem Zettel und getrennten Sachgruppen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;font-size:19px;line-height:1.22">
    <header style="display:flex;align-items:center;justify-content:space-between;height:48px">
      <strong style="font:800 35px var(--font-head)">Meine Zettel</strong>
      <button style="height:46px;padding:0 12px;background:var(--bg);color:var(--ac);border:2px solid var(--ac);border-radius:var(--radius);font:700 19px var(--font)">Profil</button>
    </header>
    <div style="margin:7px 0 17px;color:var(--mute);font-size:18px">Verlauf nur auf diesem Gerät</div>
    <button style="position:relative;width:100%;display:block;background:var(--card);color:var(--fg);padding:15px 17px;border:0;border-left:6px solid var(--ac);text-align:left">
      <svg style="position:absolute;right:0;top:0" width="34" height="34" viewBox="0 0 34 34" aria-hidden="true">
        <path d="M0 0H34V34Z" fill="var(--bg)"/>
        <path d="M0 0V34H34Z" fill="var(--ac2)"/>
      </svg>
      <span style="display:block;font:700 18px var(--font);color:var(--mute)">Zuletzt geöffnet</span>
      <span style="display:block;margin:4px 0;font:800 27px var(--font-head)">Handy lauter stellen</span>
      <span style="display:block;font:400 19px/1.2 var(--font)">1. Drücken Sie links die obere der beiden Lautstärketasten.</span>
      <span style="display:block;margin-top:8px;font:700 18px var(--font);color:var(--ac);text-decoration:underline">Weiterlesen</span>
    </button>
    <div style="margin:20px 0 5px;font:800 26px var(--font-head)">Weitere Fragen</div>
    <div style="border-top:3px solid var(--ac)">
      <button style="display:block;width:100%;min-height:59px;padding:10px 0;text-align:left;background:var(--bg);color:var(--fg);border:0;border-bottom:1px solid var(--line);font:700 20px var(--font)">Was heißt „Update verfügbar“?</button>
      <button style="display:flex;align-items:center;justify-content:space-between;width:100%;min-height:59px;padding:10px 0;text-align:left;background:var(--bg);color:var(--fg);border:0;border-bottom:1px solid var(--line);font:700 20px var(--font)">
        <span>Bus 23: Fahrplan lesen</span>
        <span style="font:400 18px var(--font);color:var(--mute)">Foto</span>
      </button>
      <button style="display:block;width:100%;min-height:70px;padding:8px 0;text-align:left;background:var(--bg);color:var(--fg);border:0;border-bottom:1px solid var(--line);font:700 20px var(--font)">Tablette teilen?<span style="display:block;color:var(--mute);font:400 18px var(--font)">In der Apotheke fragen</span></button>
    </div>
    <div style="margin:19px 0 5px;font:800 26px var(--font-head)">Betrugs-Checks</div>
    <div style="border-top:3px solid var(--warn)">
      <button style="display:flex;align-items:center;justify-content:space-between;width:100%;height:62px;padding:0;text-align:left;background:var(--bg);color:var(--fg);border:0;border-bottom:1px solid var(--line);font:700 20px var(--font)">
        <span>Paket-SMS</span>
        <span style="padding:3px 8px;border:4px double var(--warn);color:var(--warn);font:800 20px var(--font-head)">Vorsicht</span>
      </button>
      <button style="display:flex;align-items:center;justify-content:space-between;width:100%;height:62px;padding:0;text-align:left;background:var(--bg);color:var(--fg);border:0;border-bottom:1px solid var(--line);font:700 19px var(--font)">
        <span>Anruf „Enkel in Not“</span>
        <span style="padding:3px 8px;border:4px double var(--warn);color:var(--warn);font:800 20px var(--font-head)">Vorsicht</span>
      </button>
    </div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:94px 150px 146px;height:60px;padding-bottom:32px;background:var(--ac)">
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Fragen</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Betrugs-Check</button>
    <button aria-current="page" style="border:0;background:var(--ac2);color:var(--on-ac2);font:700 18px var(--font)">Meine Zettel</button>
  </nav>
</div>
```

### 4-b Registerbuch: Statt einer Seitenleiste mit allgemeinen App-Funktionen zeigt eine vollflächige, durchsuchbare Ablage große Register und unmittelbar erkennbare Prüfurteile.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;font-size:19px;line-height:1.2">
    <header style="height:48px;display:flex;justify-content:space-between;align-items:center">
      <strong style="font:800 35px var(--font-head)">Meine Zettel</strong>
      <button style="height:46px;padding:0;border:0;background:var(--bg);color:var(--ac);text-decoration:underline;font:700 19px var(--font)">Profil</button>
    </header>
    <button style="display:flex;align-items:center;gap:14px;width:100%;height:57px;padding:0 15px;margin-top:13px;border:2px solid var(--ac);border-radius:var(--radius);background:var(--card);color:var(--fg);text-align:left;font:400 20px var(--font)">
      <svg width="28" height="28" viewBox="0 0 28 28" fill="none" aria-hidden="true">
        <circle cx="11" cy="11" r="8" stroke="var(--ac)" stroke-width="3"/>
        <path d="M17 17L26 26" stroke="var(--ac)" stroke-width="4"/>
      </svg>
      Zettel suchen
    </button>
    <div style="display:grid;grid-template-columns:76px 101px 1fr;margin-top:17px">
      <button aria-pressed="true" style="height:52px;background:var(--ac);color:var(--on-ac);border:0;font:700 19px var(--font)">Alle</button>
      <button style="height:52px;background:var(--bg);color:var(--ac);border:2px solid var(--ac);border-right:0;font:700 19px var(--font)">Fotos</button>
      <button style="height:52px;background:var(--bg);color:var(--ac);border:2px solid var(--ac);font:700 18px var(--font)">Betrugs-Checks</button>
    </div>
    <div style="background:var(--card);border-top:5px solid var(--ac);padding:0 14px">
      <button style="display:block;width:100%;height:67px;padding:0;text-align:left;border:0;border-bottom:1px solid var(--line);background:var(--card);color:var(--fg);font:700 21px var(--font)">Handy lauter stellen</button>
      <button style="display:flex;align-items:center;justify-content:space-between;width:100%;height:70px;padding:0;text-align:left;border:0;border-bottom:1px solid var(--line);background:var(--card);color:var(--fg);font:700 20px var(--font)">
        <span>Paket-SMS</span>
        <span style="padding:3px 8px;border:4px double var(--warn);color:var(--warn);font:800 20px var(--font-head)">Vorsicht</span>
      </button>
      <button style="display:block;width:100%;height:71px;padding:0;text-align:left;border:0;border-bottom:1px solid var(--line);background:var(--card);color:var(--fg);font:700 20px var(--font)">Was heißt „Update verfügbar“?</button>
      <button style="display:block;width:100%;height:73px;padding:0;text-align:left;border:0;border-bottom:1px solid var(--line);background:var(--card);color:var(--fg);font:700 20px var(--font)">Bus 23: Fahrplan lesen<span style="display:block;margin-top:3px;color:var(--mute);font:400 18px var(--font)">Frage mit Foto</span></button>
      <button style="display:block;width:100%;height:73px;padding:0;text-align:left;border:0;border-bottom:1px solid var(--line);background:var(--card);color:var(--fg);font:700 20px var(--font)">Tablette teilen?<span style="display:block;margin-top:3px;color:var(--mute);font:400 18px var(--font)">Apotheke fragen</span></button>
      <button style="display:flex;align-items:center;justify-content:space-between;width:100%;height:78px;padding:0;text-align:left;border:0;background:var(--card);color:var(--fg);font:700 19px var(--font)">
        <span>Anruf<br>„Enkel in Not“</span>
        <span style="padding:3px 8px;border:4px double var(--warn);color:var(--warn);font:800 20px var(--font-head)">Vorsicht</span>
      </button>
    </div>
    <div style="margin-top:17px;color:var(--mute);font-size:18px">Verlauf nur auf diesem Gerät.</div>
  </div>
  <nav style="position:absolute;bottom:0;left:0;right:0;display:grid;grid-template-columns:94px 150px 146px;height:60px;padding-bottom:32px;background:var(--ac)">
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Fragen</button>
    <button style="border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font)">Betrugs-Check</button>
    <button aria-current="page" style="border:0;background:var(--ac2);color:var(--on-ac2);font:700 18px var(--font)">Meine Zettel</button>
  </nav>
</div>
```

### 5-a Einstellpult: Statt einer verschachtelten Kontoverwaltung lassen sich Lesbarkeit und Vorlesen direkt über beschriftete Auswahlfelder und einen Probezettel einstellen.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 0;font-size:19px;line-height:1.2">
    <header style="display:flex;align-items:center;justify-content:space-between;height:48px">
      <strong style="font:800 35px var(--font-head)">Profil</strong>
      <button style="height:48px;padding:0 22px;background:var(--ac);color:var(--on-ac);border:0;border-radius:var(--radius);font:700 20px var(--font)">Fertig</button>
    </header>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:14px;padding:9px 0;border-bottom:2px solid var(--line)">
      <strong style="font:700 22px var(--font)">Sprache</strong>
      <button style="height:47px;padding:0 14px;border:2px solid var(--ac);border-radius:var(--radius);background:var(--bg);color:var(--ac);font:700 18px var(--font)">Deutsch · Ändern</button>
    </div>
    <div style="position:relative;background:var(--card);border-left:6px solid var(--ac);margin-top:16px;padding:14px 17px">
      <svg style="position:absolute;right:0;top:0" width="30" height="30" viewBox="0 0 30 30" aria-hidden="true">
        <path d="M0 0H30V30Z" fill="var(--bg)"/>
        <path d="M0 0V30H30Z" fill="var(--ac2)"/>
      </svg>
      <div style="font:700 23px var(--font)">So groß ist die Schrift.</div>
      <button style="height:47px;margin-top:9px;padding:0 17px;border:0;border-radius:var(--radius);background:var(--ac2);color:var(--on-ac2);font:700 19px var(--font)">Probe hören</button>
    </div>
    <div style="margin:17px 0 7px;font:800 23px var(--font-head)">Schriftgröße</div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1.15fr">
      <button aria-pressed="true" style="height:51px;border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font);text-decoration:underline">Groß</button>
      <button style="height:51px;border:2px solid var(--ac);border-right:0;background:var(--bg);color:var(--ac);font:700 19px var(--font)">Größer</button>
      <button style="height:51px;border:2px solid var(--ac);background:var(--bg);color:var(--ac);font:700 18px var(--font)">Sehr groß</button>
    </div>
    <div style="margin:17px 0 7px;font:800 23px var(--font-head)">Vorlesetempo</div>
    <div style="display:grid;grid-template-columns:1fr 1fr 1fr">
      <button style="height:51px;border:2px solid var(--ac);background:var(--bg);color:var(--ac);font:700 18px var(--font)">Langsam</button>
      <button aria-pressed="true" style="height:51px;border:0;background:var(--ac);color:var(--on-ac);font:700 18px var(--font);text-decoration:underline">Normal</button>
      <button style="height:51px;border:2px solid var(--ac);background:var(--bg);color:var(--ac);font:700 18px var(--font)">Schnell</button>
    </div>
    <div style="display:flex;align-items:center;justify-content:space-between;margin-top:18px">
      <strong style="font:700 19px/1.16 var(--font)">Automatisch<br>vorlesen</strong>
      <div style="display:flex">
        <button aria-pressed="true" style="width:72px;height:50px;border:0;background:var(--ac);color:var(--on-ac);font:700 19px var(--font);text-decoration:underline">An</button>
        <button style="width:72px;height:50px;border:2px solid var(--ac);background:var(--bg);color:var(--ac);font:700 19px var(--font)">Aus</button>
      </div>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;margin-top:18px;padding:15px 0;border-top:2px solid var(--line);border-bottom:2px solid var(--line)">
      <div><strong style="font:800 22px var(--font-head)">Vertrauensperson</strong><div style="margin-top:4px;font-size:18px">Anna Berger · Tochter</div></div>
      <button style="height:48px;padding:0 12px;border:2px solid var(--ac);border-radius:var(--radius);background:var(--bg);color:var(--ac);font:700 18px var(--font)">Ändern</button>
    </div>
    <div style="margin:18px 0 10px;color:var(--mute);font-size:18px">Kein Konto. Verlauf nur auf dem Gerät.</div>
    <button style="width:100%;height:54px;border:2px solid var(--warn);border-radius:var(--radius);background:var(--bg);color:var(--warn);font:700 20px var(--font)">Alles löschen</button>
  </div>
</div>
```

### 5-b Mein Lesegerät: Statt einer Liste technischer Einstellungen bildet eine große Lese- und Hörprobe den Ausgangspunkt, während jede persönliche Einstellung ihren aktuellen Wert und eine ausgeschriebene Änderungshandlung zeigt.

```html
<div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">
  <div style="padding:48px 18px 20px;background:var(--ac);color:var(--on-ac)">
    <header style="display:flex;align-items:center;justify-content:space-between;height:48px">
      <strong style="font:800 34px var(--font-head)">Mein Profil</strong>
      <button style="height:47px;padding:0 20px;border:2px solid var(--on-ac);border-radius:var(--radius);background:var(--ac);color:var(--on-ac);font:700 19px var(--font)">Fertig</button>
    </header>
    <div style="position:relative;margin-top:16px;background:var(--card);color:var(--fg);padding:15px 17px">
      <svg style="position:absolute;right:0;top:0" width="32" height="32" viewBox="0 0 32 32" aria-hidden="true">
        <path d="M0 0H32V32Z" fill="var(--ac)"/>
        <path d="M0 0V32H32Z" fill="var(--ac2)"/>
      </svg>
      <div style="font:700 18px var(--font);color:var(--mute)">Ihre Leseprobe</div>
      <div style="margin:6px 0 12px;font:700 24px/1.2 var(--font)">So lesen und hören Sie Ihre Antworten.</div>
      <button style="height:48px;padding:0 17px;background:var(--ac2);color:var(--on-ac2);border:0;border-radius:var(--radius);font:700 19px var(--font)">Probe vorlesen</button>
    </div>
  </div>
  <div style="padding:12px 18px 0;font-size:19px;line-height:1.2">
    <div style="font:800 27px var(--font-head)">Lesen und hören</div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:68px;border-bottom:1px solid var(--line)">
      <div><strong>Schriftgröße</strong><div style="color:var(--mute);margin-top:3px">Groß</div></div>
      <button style="height:47px;padding:0 12px;background:var(--bg);color:var(--ac);border:2px solid var(--ac);border-radius:var(--radius);font:700 18px var(--font)">Ändern</button>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:68px;border-bottom:1px solid var(--line)">
      <div><strong>Vorlesetempo</strong><div style="color:var(--mute);margin-top:3px">Normal</div></div>
      <button style="height:47px;padding:0 12px;background:var(--bg);color:var(--ac);border:2px solid var(--ac);border-radius:var(--radius);font:700 18px var(--font)">Ändern</button>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:76px;border-bottom:1px solid var(--line)">
      <div><strong>Automatisch<br>vorlesen</strong><span style="margin-left:8px;color:var(--ok);font:700 18px var(--font)">An</span></div>
      <button style="height:48px;padding:0 10px;background:var(--bg);color:var(--ac);border:2px solid var(--ac);border-radius:var(--radius);font:700 18px var(--font)">Ausschalten</button>
    </div>
    <div style="display:flex;justify-content:space-between;align-items:center;min-height:68px">
      <div><strong>Sprache</strong><div style="color:var(--mute);margin-top:3px">Deutsch</div></div>
      <button style="height:47px;padding:0 12px;background:var(--bg);color:var(--ac);border:2px solid var(--ac);border-radius:var(--radius);font:700 18px var(--font)">Ändern</button>
    </div>
    <div style="margin-top:10px;border-top:3px solid var(--ac);padding-top:11px">
      <div style="font:800 25px var(--font-head)">Vertrauensperson</div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:5px">
        <span style="font-size:19px">Anna Berger (Tochter)</span>
        <button style="height:46px;padding:0 10px;border:0;background:var(--bg);color:var(--ac);text-decoration:underline;font:700 19px var(--font)">Ändern</button>
      </div>
    </div>
    <div style="margin-top:12px;padding-top:12px;border-top:2px solid var(--line)">
      <div style="font-size:18px;color:var(--mute)">Kein Konto. Verlauf nur auf dem Gerät.</div>
      <button style="margin-top:11px;width:100%;height:53px;background:var(--bg);color:var(--warn);border:2px solid var(--warn);border-radius:var(--radius);font:700 20px var(--font)">Alles löschen</button>
    </div>
  </div>
</div>
```

Bei beiden Profilvarianten öffnet „Sprache ändern“ eine Auswahl mit **Deutsch, English, Français, Español, Italiano, Português, Nederlands und Polski**. Die Sprachen werden in ihrer jeweiligen eigenen Schreibweise angeboten. „Alles löschen“ öffnet zwingend eine Bestätigung mit konkreter Aufzählung der betroffenen Daten.

---

## 3. Empfehlungen und Bewertung

### Bewertungsgrundlage

**Wichtig:** Die Gewichtung A–F ist vorgegeben, ihre inhaltliche Definition fehlt jedoch. Ich verwende deshalb für diesen Vergleich folgende ausdrücklich vorläufige Kriterien. Das ist keine Behauptung über den Inhalt eurer MESSLATTE.md.

| Kriterium | Gewicht | Meine Arbeitsdefinition |
|---|---:|---|
| A | 25 % | Aufgabenerfüllung und unmittelbare Verständlichkeit |
| B | 20 % | Lesbarkeit und Bedienbarkeit für Menschen ab 60 |
| C | 15 % | Eigenständigkeit gegenüber dem Marktführer |
| D | 10 % | Visuelle Qualität und Wiedererkennbarkeit |
| E | 20 % | Vertrauen, Fehlervermeidung und ehrliche Nutzerführung |
| F | 10 % | Robustheit bei längeren Inhalten, Übersetzungen und wachsender Nutzung |

**Skala:** 1 = ungeeignet, 2 = deutliche Schwächen, 3 = brauchbar, 4 = gut, 5 = sehr gut.

Die Einzelwerte sind **geschätzte Expertenurteile**, keine Ergebnisse eines Nutzertests. Die gewichteten Gesamtwerte sind daraus rechnerisch abgeleitet.

### 3.1 Bewertungsmatrix

| Bildschirm | A | B | C | D | E | F | Gewichtet / 5 |
|---|---:|---:|---:|---:|---:|---:|---:|
| **1-a Sprechpult** | **5** | **5** | **5** | **5** | **4** | **4** | **4,70** |
| 1-b Werkbank | 4 | 4 | 5 | 5 | 5 | 3 | 4,35 |
| **2-a Gebrauchszettel** | **5** | **5** | **5** | **5** | **4** | **4** | **4,70** |
| 2-b Leseblatt | 4 | 4 | 4 | 5 | 4 | 3 | 4,00 |
| **3-a Prüfbescheid** | **5** | **5** | **5** | **5** | **5** | **4** | **4,90** |
| 3-b Warnband | 4 | 4 | 5 | 4 | 4 | 4 | 4,15 |
| 4-a Zettelmappe | 4 | 5 | 5 | 5 | 4 | 3 | 4,35 |
| **4-b Registerbuch** | **5** | **4** | **4** | **4** | **5** | **4** | **4,45** |
| 5-a Einstellpult | 5 | 4 | 5 | 4 | 4 | 3 | 4,30 |
| **5-b Mein Lesegerät** | **4** | **5** | **4** | **5** | **5** | **5** | **4,60** |

### 3.2 Entscheidung je Bildschirm

| Bildschirm | Empfehlung | Begründung nach A–F |
|---|---|---|
| **1. Fragen** | **a** | **A:** Der Einstieg ist unmissverständlich. **B:** Der große waagerechte Sprechknopf verlangt wenig Zielgenauigkeit. **C:** Keine Gesprächseingabe, sondern ein Bedienpult. **D:** Mikrofonzeichnung und echter Zettel bilden eine eigene Identität. **E:** Freikontingent und Fehlbarkeit sichtbar. **F:** Waagerechte Anordnung ist übersetzungsfreundlicher als die schmale rechte Spalte bei b. |
| **2. Antwort-Zettel** | **a** | **A:** Die Antwort steht an erster Stelle. **B:** Große Nummern erleichtern das Wiederfinden nach Unterbrechungen. **C:** Das abgeschlossene Blatt unterscheidet sich strukturell vom Gespräch. **D:** Stärkster Einsatz des Eselsohrs. **E:** Vorlesen unmittelbar anhaltbar. **F:** Weniger Platzverbrauch durch Wiederholung der ursprünglichen Frage. |
| **3. Betrugs-Check** | **a** | **A:** Das wichtigste Verhalten steht direkt unter dem Urteil. **B:** Wenig Suchaufwand. **C:** Eigenständiger Prüfbescheid statt Textantwort. **D:** Der Stempel ist ein echtes Produktmerkmal. **E:** Die gefährliche Handlung wird zuerst unterbunden. **F:** Das Schema funktioniert auch für Anrufe und E-Mails. |
| **4. Meine Zettel** | **b** | **A:** Gezieltes Wiederfinden statt Durchblättern. **B:** Große Zeilen, allerdings etwas dichter als a. **C:** Eigene Register und Vollbildablage. **D:** Etwas konventioneller, aber passend. **E:** Warnungen bleiben beim Wiederfinden sichtbar. **F:** Mit vielen gespeicherten Zetteln deutlich tragfähiger. |
| **5. Profil** | **b** | **A:** Für Änderungen ist teilweise ein zusätzlicher Tipp nötig. **B:** Dafür sind die aktuellen Einstellungen leichter abzulesen. **C:** Die große Leseprobe ersetzt die typische Kontoverwaltung. **D:** Gute Verbindung zum Antwortzettel. **E:** „Ausschalten“ nennt die tatsächliche Handlung. **F:** Erheblich besser für längere Übersetzungen und größere Schrift geeignet. |

**Meine Kombination für die erste Testversion: 1a · 2a · 3a · 4b · 5b.**

Eine Ausnahme: Beim allerersten Start würde ich in 1a anstelle des noch nicht vorhandenen letzten Zettels den **Beispielzettel aus 1b** einsetzen. Kein leerer Verlauf, keine erfundene persönliche Vorgeschichte.

### 3.3 Prüfung der geforderten Eigenständigkeit

Die folgende Tabelle bewertet die strukturelle Abweichung vom jeweils mitgelieferten Marktführer-Bild. Sie ist keine rechtliche oder App-Store-Zertifizierung.

| Variante | Hauptelement | Anordnung | Diagrammart | Hauptknöpfe | Gruppierung | Aufteilung | Unterschiede |
|---|:---:|:---:|:---:|:---:|:---:|:---:|---:|
| 1a | Ja | Ja | – | Ja | Ja | Ja | 5/6 |
| 1b | Ja | Ja | – | Ja | Ja | Ja | 5/6 |
| 2a | Ja | Ja | – | Ja | Ja | Ja | 5/6 |
| 2b | Ja | Ja | – | Ja | Ja | Ja | 5/6 |
| 3a | Ja | Ja | Ja | Ja | Ja | Ja | 6/6 |
| 3b | Ja | Ja | Ja | Ja | Ja | Ja | 6/6 |
| 4a | Ja | Ja | – | Ja | Ja | Ja | 5/6 |
| 4b | Nein | Ja | – | Ja | Ja | Ja | 4/6 |
| 5a | Ja | Ja | – | Ja | Ja | Ja | 5/6 |
| 5b | Ja | Ja | – | Ja | Ja | Ja | 5/6 |

„–“ bedeutet: keine sinnvolle Diagrammart vorhanden; dafür vergebe ich keinen künstlichen Unterschied.

Bei 4b bleibt das Hauptelement ehrlich betrachtet eine Liste gespeicherter Fragen. Die Register, die Ergebnisstempel, die Navigation und die eigene Vollbildstruktur reichen trotzdem für eine deutliche Abgrenzung.

### 3.4 Was ich vor einer Freigabe ändern würde

| Priorität | Einwand | Konkrete Konsequenz |
|---|---|---|
| **P0** | Der Freigabetest „gesprochene Frage in höchstens zwei Tipps“ kollidiert beim ersten Start mit der vorgesehenen Zustimmung zur KI-Auswertung und möglichen Systemberechtigungen. | Ersteinrichtung und wiederkehrende Nutzung getrennt testen. Die Zwei-Tipp-Anforderung gilt nach abgeschlossener Einrichtung. |
| **P0** | 18 richtige Bewertungen von 20 Betrugsnachrichten sind allein kein ausreichender Sicherheitsnachweis. | Gefährliche Falschfreigaben getrennt auswerten. Eine echte Betrugsnachricht als „Wohl harmlos“ einzustufen ist erheblich schlimmer als eine harmlose Nachricht als „Unklar“. |
| **P0** | Genau drei Gründe erzwingen kann bei Informationsmangel zu erfundenen Begründungen führen. | Drei belegbare Beobachtungen beziehungsweise ausdrücklich benannte Informationslücken zulassen. Bei unzureichender Grundlage „Unklar“ statt erfundener Gewissheit. |
| **P0** | Die Antwortlänge von fünf Sätzen garantiert nicht, dass der Text auf den Bildschirm passt. | Zusätzlich kurze Satzlängen anstreben; bei größerer Schrift vertikal scrollen, niemals abschneiden oder automatisch verkleinern. |
| **P0** | Automatisches Vorlesen kann private Inhalte in Bus, Wartezimmer oder Familie preisgeben. | Bei der Einrichtung deutlich erklären, jederzeit sichtbar anhaltbar machen und die Abschaltung leicht erreichbar halten. |
| **P0** | „Mit Anna teilen“ könnte als sofortiges Verschicken verstanden werden. | Vor dem Versand Empfänger und freigegebenen Inhalt anzeigen. Keine automatische Weiterleitung des ursprünglichen Fotos oder der vollständigen Nachricht. |
| **P1** | Das Menü kann in anderen Sprachen oder bei vergrößerter Schrift zu eng werden. | Zweizeilige Beschriftungen und dynamische Höhen vorsehen. Keine Verkleinerung unter die festgelegte Grundschrift. |
| **P1** | Drei kostenlose Fragen täglich können die Zahlungsbereitschaft schwächen. | In der Testversion sauber definieren, ob Vereinfachen, Vorlesen und erneutes Öffnen das Kontingent belasten. Vorlesen und erneutes Öffnen sollten kostenlos bleiben. |
| **P1** | Ausgerechnet im akuten Betrugsverdacht eine Bezahlschranke zu zeigen wäre ein Vertrauensbruch. | Für den Betrugs-Check ein eigenes, verantwortbares Freikontingent prüfen und unabhängig davon grundlegende Sicherheitshinweise kostenlos zugänglich machen. |

**Zur Abogestaltung:** 4,99 € monatlich und 39,99 € jährlich sind plausible Testpreise, aber keine nachgewiesene Zahlungsbereitschaft. Der Jahrespreis entspricht rechnerisch rund **33,2 % Ersparnis** gegenüber zwölf Monatszahlungen. Ich würde den Preis nicht auf diesen fünf Kernbildschirmen aggressiv bewerben. Kostenklarheit ja, Verkaufsdruck nein.

**Zur App-Store-Abgrenzung:** Aus dem Gedächtnis betrifft Apples Richtlinie 4.3 insbesondere Spam und die Veröffentlichung wenig differenzierter Apps. Die exakte aktuelle Fassung habe ich nicht live geprüft. Die interne Drei-von-sechs-Regel ist eine sinnvolle Gestaltungsprüfung, aber kein mir bekannter offizieller Apple-Freigabemaßstab. Der eigenständige funktionale Nutzen zählt mehr als die Zahl anders platzierter Knöpfe.

### 3.5 Wirkt der Grundstil wie KI-Standard oder wie von einer Agentur?

**Mein Urteil: eher wie von einer Agentur – mit einer wichtigen Einschränkung.**

Für den Agentureindruck sprechen:

- Das **Eselsohr ist nicht bloße Dekoration**, sondern kennzeichnet konsequent die Antwort als aufbewahrbares Dokument.
- Der **Prüfstempel gehört zur Fachfunktion** und ist kein austauschbarer Statuspunkt.
- Die Farbverteilung folgt einer Bedeutung: Tinte für Bedienung, Aprikose für Hervorhebung, Warnfarben ausschließlich für Risikoinformationen beziehungsweise destruktive Handlungen.
- Die Seiten besitzen unterschiedliche Schwerpunkte: Sprechpult, Gebrauchsanleitung, Prüfbescheid, Registerbuch und Leseprobe.
- Die App versucht nicht, durch eine künstliche Persönlichkeit sympathisch zu erscheinen.

Die Einschränkung: **4b und insbesondere die unteren Einstellungszeilen von 5b sind noch relativ konventionell.** Das ist für Bedienoberflächen nicht grundsätzlich schlecht. Ein erzwungen origineller Einstellungsbildschirm wäre für die Zielgruppe schlechter als ein vertrauter, gut lesbarer.

Der größte Fehler wäre jetzt, diese Gestaltung nachträglich mit Illustrationen, dekorativen Symbolkreisen, Schatten oder einem ständig sichtbaren Abo-Banner „aufzuwerten“.

**Nachgefragt sollte aussehen wie ein gut gemachtes Hilfsmittel, das man seinen Eltern ohne Erklärung in die Hand geben kann – nicht wie eine weitere KI-App, die beweisen möchte, wie modern sie ist.**
