# Pakuno – Begründung je Bildschirm und vorbereitete Alternativen

Stand 17.12.2026 · App „Pakuno“ (Ordner und Arbeitsname `Paketlotse`) · Regel: `koordination/ENTSCHEIDUNGSWEG.md` Nr. 9 und 10 (Zweig cznay1).

Wofür diese Seite da ist: Für jeden Bildschirm steht hier, **was gewählt wurde, warum, welche Annahmen darin stecken und
welche Alternativen fertig in der Schublade liegen**. Wenn du (Niels) etwas anders willst, kannst du direkt auf eine
Alternative zeigen: „Start bitte wie Bild X“. Alle Bildpfade sind relativ zu diesem Ordner.

**Kurz zu den Quellen** (alle in diesem Ordner):
- Marktführer **pkge** und Nr. 2 **Parcel**: `LEITBILD.md`. Achtung: App Store und pkge.net waren aus der Arbeitsumgebung
  gesperrt. Was dort steht, stammt aus Suchauszügen und Bewertungs-Sammlungen; Unbelegtes ist als „vermutet“ markiert.
  Die Nachzeichnungen von pkge (`entwuerfe/stil2/grau/*-marktfuehrer.png`) sind deshalb **vermutete** Aufbauten, keine Bildschirmfotos.
- **Abstimmungsrunden** mit Astra (zweites KI-Modell): `entwuerfe/stil2/abstimmung.md`. Runde 1 (Briefmarke gewinnt Ø 3,74 zu 3,41),
  Runde 2 („Leicht“ in Pink gewinnt 7:1, Ø 75,0 zu 67,4). **Runde 3 ist entfallen** (Astra-Guthaben aufgebraucht, 17.12.);
  es gilt das Ergebnis von Runde 2. Kommt Astra zurück, wird Runde 3 nachgeholt.
- **Blindprüfung** (ein Claude-Prüfer ohne Vorwissen): `entwuerfe/stil2/bewertung.md` (alle 8 Bildschirme „klar andere App“ als pkge)
  und `entwuerfe/leicht/bewertung.md` („leicht/modern: ja, mit Abstrichen“, „eher menschlich“, keine verbotenen Muster).
- **Apple-Regeln**: 4.3 (jede App braucht eigenen Nutzen), 3.1.2 (Abos ehrlich darstellen), 5.1.1 (Datenschutz), 2.3.7 (keine fremden
  Markennamen in Stichwörtern).

**Ehrlicher Hinweis zu den Bildern:** Die Bilder in `entwuerfe/leicht/bilder/` sind Entwurfsbilder (am Rechner nachgebaut, nicht vom
iPhone). Die App ist danach an einigen Stellen weiter verbessert worden; wo Bild und App abweichen, steht es beim Bildschirm.
Echte Bildschirmfotos vom iPhone fehlen noch (Prüflauf für Fotos zweimal abgebrochen, `UEBERGABE.md`).

---

## Teil A – Die ganze App

### A1. Name: **Pakuno**
- **Warum:** „Paketlotse“ ist ein deutsches Wort und funktioniert in den anderen sieben Sprachen nicht. Gesucht war ein Name, der in
  DE, EN, FR, ES, IT, PT, NL und PL gleich gut klingt. Pakuno = „Pak(et)“ + „uno“ (eins): **alle Pakete an einem Ort**.
  Astra hatte Pakuno auf Platz 1 (17 Punkte), Claude nach Astras Einwand auch → Einigung (`marke/README.md`, `marke/namen-astra.md`).
- **Annahme / offen:** Ob der Name als Marke frei ist (deutsches und europäisches Markenamt, USA), ob er im App Store frei ist und ob
  die Internetadressen frei sind, ist **noch nicht geprüft** (aus der Arbeitsumgebung nicht möglich). Risiko: Verwechslung mit
  „Packuno/Pacuno“ beim Hören; „UNO“ ist als Kartenspiel bekannt.
- **Alternativen** (`marke/namen-claude.md`, `marke/namen-astra.md`):
  - **Stampo** (Claude-Platz 1, Astra-Platz 2) – besser, wenn wir zurück zum Briefmarken-Stil gehen; Name und Stil passen dann aus einem Guss.
  - **Paqo** (Claude-Platz 2) – besser, wenn Pakuno bei der Markenprüfung durchfällt und ein sehr kurzer Name gewünscht ist (Risiko: evtl. schon belegt).
  - **Colibox**, **Trakora**, **Timbra** – Reserve, falls beide oben belegt sind.
- **Vorbereitet:** Der Anzeigename steht an **einer** Stelle (`Sources/Recipe.swift`, `displayName: "Pakuno"`); die Store-Texte in
  `STORE.md` müssten mit geändert werden (dort steht teils noch der Arbeitsname „Paketlotse“).

### A2. Logo (App-Symbol): **„P-Marke“**
- **Was:** Weißes P mit einem kleinen Statuspunkt auf Pakuno-Pink (`marke/symbol.svg`).
- **Warum:** Astras Empfehlung A (28 von 30 Punkten, vor D 24, C 23, B 20; `marke/namen-astra.md` Abschnitt 4.5). Die Briefmarken-Zacken
  wurden entfernt, weil der Projektstandard „Leicht“ keine Stempel-/Papier-Optik mehr erlaubt. Bei 120, 60 und 40 Pixeln gut lesbar (Probe).
- **Alternativen** (nur als Beschreibung und Zeichen-Code in `marke/namen-astra.md` Abschnitt 4, **keine fertigen Bilddateien**):
  - **D „Sendungsspur“** – besser, wenn das Symbol eher „Weg/Verfolgung“ zeigen soll als den Namen.
  - **C „Statusstempel“** – besser nur bei Rückkehr zum Briefmarken-Stil.
  - **B „Abholschein“** – besser, wenn „Abholen“ das Hauptversprechen werden soll.
- **Vorbereitet:** Nur `marke/symbol.svg` ist fertig und eingebaut. Die alten Fassungen (violetter Würfel) wurden gelöscht.

### A3. Grundstil: **„Leicht“**
- **Was:** Weiß bzw. sehr helles Grau, feine Linien statt Schatten, Systemschrift des iPhones, große klare Überschriften als Satz
  („Heute 2, abholen 1.“), **eine** Akzentfarbe. Zwei Markenzeichen: Wochen-Ankunftsband und Abholkarte mit großem Code.
- **Warum:** Projektstandard des Inhabers („leicht wie Cal AI“, `koordination/DESIGN_STANDARD.md`). Gewann Astra-Runde 2 mit 7:1.
  Blindprüfung: „eher menschlich“, keine typischen KI-Muster (keine Zahlenkacheln, kein Symbol im Farbkreis, keine Verläufe).
- **Annahme:** „Leicht“ wirkt hochwertig genug. Beide Prüfer sagten in Runde 2 noch „mit Abstrichen“ (Schrift zu klein, zu gedrängt);
  das wurde danach verbessert, aber **nicht mehr von Astra nachgeprüft** (Runde 3 entfallen).
- **Alternativen:**
  - **Briefmarke** (Zinnober-Rot, Serifenschrift, Zackenrand) – `entwuerfe/stil2/bilder/briefmarke-start.png` (alle 8 Bildschirme vorhanden).
    Besser, wenn die App verspielter und unverwechselbarer wirken soll; war Sieger der Runde 1, wurde nur wegen des neuen Standards abgelöst.
  - **Astra „Zweischlag“** (Violett, schmale Schrift, Abfahrtstafel-Gefühl) – `entwuerfe/astra/bilder/1-a.png` (16 Bilder).
    Besser, wenn die App sachlicher, „wie eine Anzeigetafel“, wirken soll.
  - **Frachtbrief**, **Packstation bei Nacht**, **Luftpost**, **Sortierband** – nur je ein Startbild:
    `entwuerfe/stil2/bilder/frachtbrief-start.png`, `packstation-start.png`, `luftpost-start.png`, `sortierband-start.png`.
    Besser nur bei einem ganz neuen Stil-Wunsch; „Sortierband“ galt im Blindtest als generisch.
  - Frühe Grunddesigns (Kontrast-Violett, Nachtlicht, Sand und Petrol, Bonbon, Polar) – klickbar in `entwuerfe/auswahl.html`;
    als Bilder nur die älteren Sätze `entwuerfe/bilder/a/` (A1 Sand/Petrol hell, A2 dunkel) und `entwuerfe/bilder/b/` (B1 Papier, B2 Nachtblau).
- **Vorbereitet:** Alle Farben stehen nur in `Palette` (`Sources/Recipe.swift`), Schriftgrößen nur in `Typo` (`Sources/Views/Brand.swift`).
  Ein Farbwechsel ist dort ein kleiner Eingriff. Ein Stilwechsel zu „Briefmarke“ wäre mehr: Schriften und Zackenrand müssten wieder eingebaut
  werden (der alte Stand liegt in der Versionsgeschichte, nicht als Schalter).

### A4. Farbe: **Pakuno-Pink `#C41E6E`** (dunkel `#FF5FA2`)
- **Warum:** Kein Paketdienst benutzt Pink (DHL gelb/rot, Hermes blau, DPD rot, Amazon orange, UPS braun), pkge vermutlich Blau/Weiß.
  Violett (frühere Empfehlung) stufte die Blindprüfung als „KI-Standardfarbe“ ein. Astra wählte in Runde 2 Pink vor Violett.
  Pink nur für Handlungen und Auswahl; Dringendes wird durch fette Schrift und Text gezeigt, nicht durch eine zweite Farbe (Astra Runde 2).
- **Alternativen:** Violett `#5B2EE6` (Bilder `entwuerfe/astra/bilder/*`) – besser, wenn Pink als zu weiblich empfunden wird;
  Zinnober `#E5482D` (Bilder `entwuerfe/stil2/bilder/briefmarke-*`) – besser mit dem Briefmarken-Stil; Petrol `#0F6A6E` (`entwuerfe/bilder/a/Start-A1.png`) – besser, wenn es ruhiger wirken soll.
- **Vorbereitet:** **Hell/Dunkel ist ein echter Schalter in der App** (Ich → Aussehen: Wie das iPhone · Hell · Dunkel). Jede Farbe hat
  eine helle und eine dunkle Fassung. Eine andere Akzentfarbe ist kein Schalter, sondern eine Zeile in `Palette`.

### A5. Bezahlmodell: **Gratis mit Grenze + „Plus“ als Abo**
- **Was:** Gratis bis 5 offene Sendungen und 2 offene Rücksendungen, alle Grundfunktionen, **keine Werbung, kein Konto**.
  Plus: 9,99 €/Jahr (7 Tage gratis testen) oder 1,99 €/Monat; **kein Wochenabo**.
- **Warum:** Häufigste Klagen bei pkge: Werbung und Abo-Ärger (Abbuchung nach Kündigung, Test zu früh abgerechnet; `LEITBILD.md`).
  Parcel nimmt ca. 4,99 $/Jahr, aber gratis nur 3 Sendungen; Mitbewerber in DE 59,99 €/Jahr bzw. 6,99 €/Woche. Wir liegen günstig
  und ehrlich dazwischen. Die Rücksende-Funktion bleibt gratis nutzbar, damit der eigene Nutzen sichtbar ist (Astra-Sperrpunkt).
  Apple 3.1.2: Preis, Laufzeit und Kündigungsweg stehen offen da.
- **Annahmen:** Die Preise sind ein **Vorschlag**; sie sind noch nicht in App Store Connect angelegt und nicht am iPhone mit pkge verglichen.
  Ob der 7-Tage-Test angezeigt wird, muss später der App Store sagen (nicht jeder darf ihn nutzen).
- **Alternativen:** Einmalkauf (wie ParcelTrack, ca. 3,49 €) – besser, wenn Abo-Angst bei der Zielgruppe überwiegt; nur Jahresabo –
  einfacher, aber ohne günstigen Einstieg; strengere Gratisgrenze (3 wie Parcel) – mehr Einnahmen, weniger Wohlwollen.
- **Vorbereitet:** Gratisgrenzen je **eine Zahl** im Code (`Ledger.freeOpenShipments = 5`, `Ledger.freeOpenReturns = 2` in `Sources/Models.swift`);
  Preise und Abo-Kennungen in `Sources/Recipe.swift`. Die Bezahlseite selbst kommt aus dem gemeinsamen Kern und hat **vier fertige
  Aufbauten als Schalter** (`paywall: .timeline` gewählt; `.comparison` = Tabelle Gratis/Plus, `.spotlight` = farbiger Kopf mit Kacheln,
  `.calm` = ruhig wie eine Apple-Seite).

### A6. Datenweg: **Alles bleibt auf dem iPhone; nur die Sendungsnummer geht auf Tippen zum Paketdienst**
- **Was heute gebaut ist:** Sendungen, Namen, Codes, Beträge und Notizen liegen nur in der App. Die Kamera liest die Nummer direkt auf dem
  iPhone (Texterkennung von Apple), kein Bild wird gespeichert oder verschickt. „Bei DHL ansehen“ öffnet die Seite des Dienstes mit der
  Nummer – erst wenn man tippt. Den Stand trägt man per Fingertipp ein; jeder Eintrag zeigt, ob er „vom Dienst“ oder „von dir“ stammt.
- **Warum:** Nutzerdaten nur lokal (Projektregel, Apple 5.1.1). Inhaber-Ja (14.12.): Sendungsnummer + Paketdienst dürfen für eine
  automatische Abfrage hinaus. Kein Konto, kein Postfach-Zugriff (pkge-Kritik, „Vermeiden“ in `SOLL.md`).
- **Offen / ehrlich:** Die **automatische Abfrage ist noch nicht gebaut**. Es fehlt ein Abfrage-Schlüssel (Frage `paket-schluessel`).
  Die DHL-Schnittstelle erlaubt Fremd-Apps nur 250 Abfragen pro Tag; für viele Nutzer bräuchte es einen Sammeldienst
  (z. B. 17TRACK, ca. 119 $/Jahr laut Mitbewerber-Angabe, **ungeprüft**). Bis dahin ist die App kein „Automatik-Tracker“ – das steht auch so in den Texten.
- **Alternativen:** (1) wie heute, ohne Abfrage – besser, solange kein Schlüssel da ist; (2) DHL-Schnittstelle über unseren eigenen
  Vermittler (`proxy/`) – besser für den Start mit wenigen Nutzern; (3) Sammeldienst – besser für viele Nutzer und viele Dienste;
  (4) E-Mail-Import wie bei manchen Mitbewerbern – **bewusst nie** (Postfach-Zugriff).
- **Vorbereitet:** Jeder Verlaufseintrag hat schon eine Herkunft („Dienst“ oder „Nutzer“) im Datenmodell; die Abfrage selbst gibt es noch nicht.

---

## Teil B – Die Bildschirme

### B1. Start „Sendungen“

![Start](entwuerfe/leicht/bilder/start.png)

- **Nutzerziel:** Ein Blick genügt: Was kommt heute? Was muss ich abholen? Was kommt diese Woche?
- **Warum so:** Die Überschrift ist die Antwort als Satz („Heute 2, abholen 1.“). Darunter zuerst die **heutigen** Pakete mit Namen,
  Dienst und Stand (Astra Runde 1: „das Heute zuerst“), dann die Abholkarte mit Code und Frist, dann das **Wochenband**, dann „Später“.
  pkge zeigt (vermutet) eine flache Liste mit Suchfeld und Werbebanner (`entwuerfe/stil2/grau/start-marktfuehrer.png`); Kritik dort:
  „Status hängt“, „737.000 Tage unterwegs“. Darum zeigt Pakuno **keine Tage-Zähler** und keine erfundenen Zeiten, nur „erwartet laut Amazon“.
  Paketdienste als kleiner Farbpunkt + Name, keine fremden Logos (Blindprüfung Nr. 5).
- **Annahmen:** Die meisten Nutzer haben 2–8 Pakete gleichzeitig; das Wochenband lohnt sich erst ab 2–3 Paketen mit Termin.
  Ein „erwartet“-Datum gibt es nur, wenn der Nutzer oder der Dienst es nennt – ohne Abfrage bleibt das Band oft leer.
- **Alternativen:**
  - Briefmarke, Runde-2-Sieger: `entwuerfe/stil2/bilder/briefmarke-start.png` – besser, wenn das Wochenband ganz oben das Erste sein soll.
  - Astra 1-a „Wochenregister“: `entwuerfe/astra/bilder/1-a.png` – besser, wenn Geld (Erstattungen offen) schon auf dem Start stehen soll.
  - Astra 1-b „Tagesausgabe“: `entwuerfe/astra/bilder/1-b.png` – besser für Leute mit wenigen Paketen (ein großer Satz, darunter Aufgaben).
  - Karten mit Filtern „Alle · Abholen · Rücksendungen“: `entwuerfe/bilder/a/Start-A1.png` – besser für Nutzer, die viel sortieren wollen.
  - Dichte Zeilen, dunkel: `entwuerfe/bilder/b/Start-B2.png` – besser für Wiederverkäufer mit sehr vielen Paketen.
  - Briefmarke Runde 1 (vor Astras Einwänden): `entwuerfe/stil2/alt/start-runde1.png`.
- **Vorbereitet:** Das Wochenband **verschwindet automatisch** bei sehr großer Schrift (Bedienungshilfe); dann bleibt nur die Liste.
  Sonst keine umschaltbare Variante im Code – die Alternativen sind Bilder.

### B2. Sendung hinzufügen

![Hinzufügen](entwuerfe/leicht/bilder/add.png)

- **Nutzerziel:** Neue Sendung in **höchstens drei Tipps**: Etikett scannen oder Nummer einfügen → Dienst erkannt → speichern.
- **Warum so:** Sucher oben, Nummer groß darunter mit „Einfügen“, Hinweis „Erkannt: DHL – am Nummernmuster, ohne Abfrage“ und
  immer „Ändern“ daneben (Astra-Sperrpunkt: bei Zweifel fragt die App, nie still falsch). pkge: Formular mit offener Tastatur (vermutet,
  `entwuerfe/stil2/grau/add-marktfuehrer.png`); Parcel hat einen Scanner (belegt). Einfügen und Eintippen gehen **auch ohne Kamera-Erlaubnis**.
- **Annahmen:** Die Erkennung am Nummernmuster klappt für DHL, Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichische und Schweizer Post
  meistens; bei mehrdeutigen Nummern muss der Nutzer wählen (dann sind es 4 Tipps). Die Tipp-Zählung ist geschätzt, noch nicht am iPhone gemessen.
- **Alternativen:**
  - Astra 2-a „Lesefenster“: `entwuerfe/astra/bilder/2-a.png` – fast gleich; besser, wenn das Ergebnis direkt im Sucher stehen soll.
  - Astra 2-b „Nummer zuerst“: `entwuerfe/astra/bilder/2-b.png` – besser für Leute, die fast immer aus der Versandmail kopieren.
  - Drei nummerierte Schritte als Karten: `entwuerfe/bilder/b/Hinzufuegen-B1.png` – besser für Ungeübte (Ablauf sofort klar, aber ohne Sucher).
  - Scanner groß mit Blatt darunter: `entwuerfe/bilder/b/Hinzufuegen-B2.png` – besser, wenn fast nur gescannt wird.
  - Briefmarke mit Stempel „Erkannt“: `entwuerfe/stil2/bilder/briefmarke-add.png`.
- **Vorbereitet:** Kein Schalter. Wenn das Gerät nicht scannen kann, zeigt die App automatisch nur Einfügen/Eintippen.

### B3. Sendung (Detail mit Verlauf)

![Detail](entwuerfe/leicht/bilder/detail.png)

- **Nutzerziel:** Wo ist mein Paket, wann kommt es – und wer sagt das?
- **Warum so:** Oben Nummer (zum Kopieren) und „Erwartet“; darunter Stationen nur, wenn sie passen; dann der Verlauf, **jeder Eintrag mit
  Herkunft** („laut DHL · zuletzt abgerufen …“ bzw. „von dir eingetragen“). Darunter groß „Paket ist angekommen“ und „Beim Paketdienst ansehen“.
  Belege: pkge-Kritik „Status hängt“, „Live-Verfolgung versprochen, die es nicht gibt“; Parcel-Nutzer wünschen sich den direkten Sprung
  zur Seite des Dienstes (zum Umleiten). Keine Karte (bei pkge umstritten, bei uns ohne Ortsdaten unehrlich).
- **Abweichung Bild ↔ App:** Im Bild steht noch „Fahrplan“; in der App heißt es „Sendungsverlauf“, dazu neue Stände „Zustellversuch“ und
  „Verzögert“, und „Als erhalten markieren“ ist eine Nebenaktion (Astra-Bau-Liste Punkt 3, gebaut 16.12.).
- **Annahme:** Ohne automatische Abfrage stammen die Einträge vorerst **vom Nutzer**; der Bildschirm ist für die spätere Abfrage gebaut.
- **Alternativen:**
  - Astra 3-a „Laufzettel“: `entwuerfe/astra/bilder/3-a.png` – besser, wenn Stand-Knöpfe direkt oben stehen sollen.
  - Astra 3-b „Wegstrecke“: `entwuerfe/astra/bilder/3-b.png` – besser, wenn die Stationen waagerecht im Vordergrund stehen sollen.
  - Große Statuskarte + breiter Dienst-Knopf: `entwuerfe/bilder/b/Detail-B1.png` – besser, wenn „beim Dienst umleiten“ die Hauptsache ist.
  - Protokoll mit Zeitspalte, Knöpfe unten: `entwuerfe/bilder/b/Detail-B2.png` – besser bei sehr langen Verläufen (Auslandspakete).
  - Briefmarke „Etikett-Kasten“: `entwuerfe/stil2/bilder/briefmarke-detail.png`.
- **Vorbereitet:** Kein Schalter. Die Stationen-Leiste blendet sich je nach Stand selbst aus.

### B4. Abholen

![Abholen](entwuerfe/leicht/bilder/pickup.png)

- **Nutzerziel:** An der Packstation oder im Paketshop den Code schnell zeigen; die Frist nicht verpassen.
- **Warum so:** Eigener Bereich – bei pkge gibt es das nicht (dort nur eine Meldung im Verlauf, `entwuerfe/stil2/grau/pickup-marktfuehrer.png`).
  Der Code ist das Größte auf dem Bildschirm, rechts die Tage bis zur Frist, darunter Ort, Inhalt, Dienst. Antippen → **Vollbild-Code
  mit voller Helligkeit** und „Abgeholt“. Erinnerung am Tag vor der Frist. Astra nannte den Abholschein den „besten Einzelbildschirm“.
  Das ist einer der beiden Gründe, warum Pakuno eigenen Nutzen hat (Apple 4.3).
- **Abweichung Bild ↔ App:** Im Bild stehen noch die alten Wörter „Scheine“ und „Hell drehen“; die App sagt „Antippen zeigt den Code im
  Vollbild“ und zeigt zusätzlich das Datum („bis Fr., 18.12. · noch 3 Tage“).
- **Annahmen / Risiko:** DHL zeigt für Packstationen teils **wechselnde Codes nur in der eigenen App**. Pakuno zeigt nur, was der Nutzer
  einträgt, und erfindet keinen Code; bei wechselnden Codes hilft nur „Beim Paketdienst ansehen“. Vor dem Einreichen im Hilfetext erwähnen.
- **Alternativen:**
  - Briefmarke „Abholschein mit Abrisskante“: `entwuerfe/stil2/bilder/briefmarke-pickup.png` – besser, wenn der Schein wie ein echter Zettel wirken soll.
  - Astra 4-a „Schalterzettel“: `entwuerfe/astra/bilder/4-a.png` – besser, wenn immer nur ein Paket abgeholt wird (ein Schein ganz groß).
  - Astra 4-b „Abholrunde“: `entwuerfe/astra/bilder/4-b.png` – besser bei vielen Paketen an verschiedenen Orten (nach Ort sortiert).
  - Leuchtkarte für die Sonne: `entwuerfe/bilder/b/Abholen-B2.png` – besser für draußen bei grellem Licht.
  - Code mit Erinnerungsschalter in einer Ansicht: `entwuerfe/bilder/b/Abholen-B1.png`.
- **Vorbereitet:** Vollbild-Code ist gebaut. Sonst kein Schalter; Alternativen nur als Bild.

### B5. Retouren (Rücksende-Wächter)

![Retouren](entwuerfe/leicht/bilder/returns.png)

- **Nutzerziel:** Keine Rücksendefrist verpassen und sehen, wo noch Geld aussteht.
- **Warum so:** Oben zwei Summen („Noch zurückschicken 49,90 €“, „Erstattung ausstehend 89,90 €“), darunter je Rücksendung Shop, Zustand,
  Betrag und **die nächste Handlung** („Bis Fr 18.12. abschicken“, „Erstattung prüfen – üblich bis 21.12.“). So muss niemand rechnen.
  Das gibt es bei pkge nicht (dort steht an dieser Stelle das Archiv, `entwuerfe/stil2/grau/returns-marktfuehrer.png`) – zweiter Grund für
  eigenen Nutzen (Apple 4.3). Das frühere Frist-Lineal wurde gestrichen: Astra fand, man verwechselt vergangene Zeit leicht mit Fortschritt.
- **Annahmen:** Ohne Angabe rechnet die App mit Erstattung **14 Tage nach dem Abschicken** – eine Schätzung, keine Rechtsauskunft
  (steht so in der App). Teilerstattungen und der Zustand „beim Shop angekommen“ sind noch nicht gebaut (offen aus Bau-Liste Punkt 5).
- **Alternativen:**
  - Astra 5-a „Offene Rechnung“: `entwuerfe/astra/bilder/5-a.png` – besser, wenn jede Erstattung einzeln abgehakt werden soll.
  - Astra 5-b „Fristenlineal“: `entwuerfe/astra/bilder/5-b.png` – besser für sehr bildliche Menschen (Zeitachse), aber missverständlicher.
  - Briefmarke mit Frist-Lineal: `entwuerfe/stil2/bilder/briefmarke-returns.png`.
  - Dunkle Summenkarte + drei Datumsfelder je Rücksendung: `entwuerfe/bilder/b/Ruecksendungen-B1.png` – besser, wenn alle Daten sichtbar sein sollen.
  - Riesige Summe, schmale Zeilen: `entwuerfe/bilder/b/Ruecksendungen-B2.png` – besser bei sehr vielen Rücksendungen.
- **Vorbereitet:** Die Erinnerungen (Rücksendefrist 2 Tage vorher, Erstattung prüfen) sind **einzeln abschaltbar** (Ich → Erinnerungen).

### B6. Ich (Profil und Einstellungen)

![Ich](entwuerfe/leicht/bilder/profile.png)

- **Nutzerziel:** Sehen, wie viel gratis noch geht; Sprache, Erinnerungen, Aussehen einstellen; nachlesen, welche Daten wohin gehen.
- **Warum so:** Kein Konto, keine Werbung oben (pkge zeigt vermutet zuerst Premium-Werbung, `entwuerfe/stil2/grau/profile-marktfuehrer.png`).
  Oben der Gratis-Stand als Balken („4 von 5 aktiven Sendungen“) mit dem Satz, wann ein Platz frei wird, und „Plus ansehen“; darunter
  Einstellungen und „Datenschutz“ in Klartext.
- **Abweichung Bild ↔ App:** Im Bild steht noch „Ihr Lotse“, „Datenblatt“ und „Sie“; in der App heißt es „Einstellungen“, „Datenschutz“
  und durchgehend „du“ (Astra-Bau-Liste Punkt 6, gebaut 16.12.).
- **Annahme:** Der Satz „nichts wird dort gespeichert“ über den Abfragedienst gilt erst, wenn dessen Bedingungen geprüft sind (Astra-Sperrpunkt) –
  bis zur automatischen Abfrage geht ohnehin nur beim Tippen auf „Bei … ansehen“ etwas hinaus.
- **Alternativen:**
  - Astra 6-a „Datenbeleg“: `entwuerfe/astra/bilder/6-a.png` – besser, wenn Datenschutz das Hauptargument der App werden soll.
  - Astra 6-b „Erinnerungsplan“: `entwuerfe/astra/bilder/6-b.png` – besser, wenn Nutzer die Erinnerungszeiten oft ändern.
  - Plus-Angebot zuerst: `entwuerfe/bilder/b/Profil-B1.png` – besser für mehr Abo-Abschlüsse, wirkt aber werblich.
  - Schlichte Plus-Karte und Zeilen mit Symbolen: `entwuerfe/bilder/b/Profil-B2.png`.
  - Briefmarke: `entwuerfe/stil2/bilder/briefmarke-profile.png`.
- **Vorbereitet (echte Schalter in der App):** **Sprache** (Wie das iPhone + 8 Sprachen, sofort wirksam), **Aussehen** (Wie das iPhone · Hell · Dunkel),
  **Erinnerungen** gesamt und vier einzeln (Liefertag, Abholfrist, Rücksendefrist, Erstattung).

### B7. Einstieg (erster Start)

![Einstieg](entwuerfe/leicht/bilder/welcome.png)

- **Nutzerziel:** In wenigen Sekunden verstehen, was die App kann und was sie kostet – dann gleich das erste Paket eintragen.
- **Warum so:** Eine Aussage („Alle Pakete an einem Ort“), drei Versprechen (Dienst wird erkannt · Abholcode groß · bis 5 Pakete gratis,
  ohne Konto, ohne Werbung) und **ein** Knopf „Paket hinzufügen“. Keine Abo-Seite vor dem ersten Nutzen (Astra 7-a „Erst ausprobieren“;
  pkge-Kritik Abo-Ärger). Die Gratisgrenze steht offen da (Apple 3.1.2, ehrliche Bezahlseite).
- **Abweichung Bild ↔ App (ehrlich):** In der App kommt der Einstieg aus dem gemeinsamen Fragebogen des Kerns: Seite 1 mit Symbol, Titel und den
  drei Versprechen, Seite 2 die Frage „Was ist dir am wichtigsten?“ (Ankommen · Abholen · Rücksendungen · alles), dann direkt das Hinzufügen.
  Die Abholkarte als Vorschau aus dem Bild ist **nicht** gebaut. Die Antwort auf die Frage wird gespeichert, **ändert aber noch nichts** in der App.
  Astras Titelvorschlag „Heute geliefert. Rechtzeitig abgeholt.“ ist nicht übernommen.
- **Alternativen:**
  - Astra 7-a „Erst ausprobieren“: `entwuerfe/astra/bilder/7-a.png` – besser, wenn eine echte Vorschau der App gezeigt werden soll.
  - Astra 7-b „Tarifblatt“: `entwuerfe/astra/bilder/7-b.png` – besser, wenn Gratis/Plus schon am Anfang verglichen werden sollen.
  - Begrüßung mit Weg-Zeichnung: `entwuerfe/bilder/b/Gesamtbild-B1.png` – besser für ein freundlicheres, bildhaftes Willkommen.
  - Große Schrift, nummeriert: `entwuerfe/bilder/b/Gesamtbild-B2.png` – besser für sehr schnelles Lesen.
  - Briefmarke: `entwuerfe/stil2/bilder/briefmarke-welcome.png`.
- **Vorbereitet (Kern-Schalter in `Sources/Recipe.swift`):** Ablauf `entry: .straightToScan` (gewählt); fertig sind auch `.planThenMain`
  und `.planThenPaywall` (dann käme die Bezahlseite nach dem Fragebogen – nicht empfohlen). Fortschrittsanzeige `.segments` (auch `.bar`, `.counter`),
  Antworten als `.tiles` (auch `.rows`).

### B8. Menüleiste und Plus-Knopf

![Menü mit Plus-Blatt](entwuerfe/leicht/bilder/menu.png)

- **Nutzerziel:** Alle Bereiche mit dem Daumen erreichen; neues Paket oder neue Rücksendung mit einem Griff.
- **Warum so:** Fünf beschriftete Ziele – Sendungen · Abholen · ＋ · Retouren · Ich (Pflicht P1 in `SOLL.md`), Plus in der Mitte im
  Daumenbereich statt oben rechts wie bei pkge (vermutet, `entwuerfe/stil2/grau/menu-marktfuehrer.png`). Plus öffnet ein helles Blatt
  mit zwei Wegen (Paket hinzufügen · Rücksendung eintragen) – Astra Runde 2: verlangt keine Kamera, bevor man scannen will.
  „Retouren“ statt „Rücksendungen“, weil das lange Wort in 8 Sprachen auf 390 Pixel Breite zu eng wird (Astra-Hinweis).
- **Annahme:** Ein Tipp mehr (Plus → Paket hinzufügen) ist es wert, weil Rücksendungen gleich wichtig sind. Lange Wörter in FR/PL bei großer
  Schrift sind noch nicht am iPhone geprüft.
- **Alternativen:**
  - Astra 8-a „Werkzeuglade“: `entwuerfe/astra/bilder/8-a.png` – fast gleich, dunkle Leiste; besser, wenn die Leiste stärker hervortreten soll.
  - Astra 8-b „Direktleser“: `entwuerfe/astra/bilder/8-b.png` – Plus öffnet sofort den Scanner; besser, wenn fast nur gescannt wird (spart einen Tipp).
  - Dunkle Kapsel, nur aktives Ziel beschriftet: `entwuerfe/bilder/b/Leiste-B2.png` – besser für ein sehr ruhiges Bild, aber schlechter lesbar.
  - Schwebende weiße Leiste mit erhöhtem Plus: `entwuerfe/bilder/b/Leiste-B1.png` bzw. `entwuerfe/bilder/a/Leiste-A1.png`.
  - Briefmarke, flache Leiste: `entwuerfe/stil2/bilder/briefmarke-menu.png`.
- **Vorbereitet:** Die Leiste ist eine eigene Leiste der App (`Sources/Views/RootView.swift`), weil der Mittelknopf des Kerns die Foto-Auswertung
  startet. Die vier Kern-Leisten (`dock`, `floating`, `classic`, `quiet`) sind deshalb hier **nicht** umschaltbar. Plus-Blatt ist gebaut;
  einen direkten Sprung ins Hinzufügen (ohne Blatt, wie Astra 8-b) gibt es nur beim allerersten Start nach dem Einstieg, nicht als Schalter.

### B9. Bezahlseite „Plus“ (aus dem Kern)
- **Bild:** kein eigenes Entwurfsbild; Aufbau `.timeline` des gemeinsamen Kerns (Vorteile als Liste, Zeitleiste für den Gratis-Test), Inhalte aus `Sources/Recipe.swift`:
  unbegrenzt Sendungen (gratis 5), unbegrenzt Rücksendungen (gratis 2), Erinnerungen, keine Werbung.
- **Nutzerziel:** Ehrlich sehen, was Plus kostet, was es bringt und wann abgebucht wird.
- **Warum so:** Die Zeitleiste zeigt, **wann** der Test endet – genau dort lag pkges Abo-Ärger („Test einen Tag zu früh abgerechnet“).
- **Alternativen / vorbereitet:** `.comparison` (Tabelle Gratis gegen Plus, entspricht Astra 7-b) – besser, wenn Nutzer vergleichen wollen;
  `.calm` (ruhig, Tag der ersten Abbuchung und Gratis-Umfang über den Abos) – besser, wenn es noch zurückhaltender wirken soll;
  `.spotlight` (farbiger Kopf, Kacheln) – passt weniger zu „Leicht“. Alle drei sind **fertige Schalter** (eine Zeile in `Recipe.swift`).
  Wegen des Einstiegs `.straightToScan` erscheint die Bezahlseite nicht nach dem Fragebogen, sondern nur über „Plus ansehen“ oder an der Gratisgrenze.

### B10. Kleine Neben-Bildschirme (ohne eigene Entwurfsbilder)
- **Vollbild-Code** (aus Abholen): Code riesig, Helligkeit hoch, „Abgeholt“. Nur im Code, kein Bild.
- **Rücksendung eintragen/bearbeiten**: Was geht zurück, Shop, Betrag, Frist, abgeschickt, Geld erwartet bis, Geld angekommen. Formular im iPhone-Standard.
- **Abholung bearbeiten**: Code, Ort (Packstation, Filiale, Paketshop, Nachbar, anderer), „Abholen bis“.
- **Archiv** (auf dem Start unten aufklappbar): zugestellte Sendungen, wiederherstellen oder löschen.
- Für diese Bildschirme gibt es keine Alternativen als Bild; sie folgen dem iPhone-Standard, damit sie vertraut wirken.

---

## Teil C – Was bei einem Änderungswunsch wie schnell geht

| Wunsch | Wie vorbereitet | Aufwand |
|---|---|---|
| Hell/Dunkel, Sprache, Erinnerungen | echte Schalter in der App (Ich) | keiner – der Nutzer stellt es selbst ein |
| Bezahlseite anders aufbauen | Kern-Schalter `.comparison` / `.calm` / `.spotlight` | eine Zeile |
| Gratisgrenze oder Preise ändern | je eine Zahl im Code; Preise zusätzlich in App Store Connect | klein |
| Akzentfarbe (z. B. Violett, Petrol) | nur in `Palette` | klein, Bilder neu machen |
| Einzelner Bildschirm wie eine Alternative | nur als Bild vorhanden | mittel (neu bauen, Prüflauf) |
| Zurück zum Stil „Briefmarke“ | Bilder aller 8 Bildschirme; alter Code in der Versionsgeschichte | groß |
| Anderer Name (z. B. Stampo) | eine Stelle im Code + Store-Texte + Symbol | mittel, Markenprüfung nötig |
| Anderes Symbol (Astra B/C/D) | nur als Beschreibung/Zeichen-Code | mittel |

## Teil D – Offene Annahmen auf einen Blick
1. Name **Pakuno**: Marke, App-Store-Name und Internetadressen **ungeprüft**.
2. Preise 9,99 €/Jahr und 1,99 €/Monat sind ein **Vorschlag**, nicht in App Store Connect angelegt.
3. **Automatische Abfrage beim Paketdienst noch nicht gebaut** (Schlüssel fehlt; DHL nur 250 Abfragen/Tag; Sammeldienst-Preis ungeprüft).
4. **Astra Runde 3 entfallen** – die letzten Verbesserungen (Einstieg, Ich, Detail, mehr Luft oben) hat kein zweites Modell mehr geprüft.
5. pkge-Bildschirme sind **vermutet** (App Store gesperrt); die Nachzeichnungen sind keine echten Fotos.
6. DHL-Packstation: wechselnde Codes nur in der DHL-App – Pakuno kann sie nicht ersetzen.
7. Entwurfsbilder sind teils älter als die App (Wörter in Detail, Abholen, Ich, Einstieg); echte iPhone-Fotos fehlen noch.
8. Die Antwort auf die Einstiegsfrage („Was ist dir am wichtigsten?“) wird gespeichert, wirkt aber noch nicht.
