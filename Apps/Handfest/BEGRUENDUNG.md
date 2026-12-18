# Metriva – Begründung je Bildschirm (Entscheidungsweg, Stand 18.12.2026)

Nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 9 (Zweig `claude/project-thread-cznay1`). Für jeden Bildschirm steht hier,
was er leisten soll, warum er so gebaut ist, welche Annahmen darin stecken, welche Alternativen es gibt und was davon schon
vorbereitet ist. Gebaut ist immer die bevorzugte Fassung (Testversion 1.0.0 (17)).

**Bilder:**
- Gewählte Fassung: Bildschirmfotos aus der echten App, `docs/screenshots/Handfest-*.jpg`.
- Alternativen im Aufbau (Varianten): `entwuerfe/alternativen/<bildschirm>-B…E.png`. Sie stammen aus der Entwurfsrunde vom 14.12.
  und zeigen den **Aufbau**. Die Farben sind die des alten Entwurfsstils „Farbfächer“; gebaut würde jede Variante im heutigen Metriva-Stil.
- Die zwei nächstbesten je wichtigem Bildschirm, neu gezeichnet im heutigen Metriva-Stil (18.12.): `entwuerfe/alternativen/v2-*.png` (Quelle `metriva-alternativen.html`).
- Untervarianten im heutigen Stil (Feinschliff in 3 Runden): `entwuerfe/v2/runde1|2|3/metriva-v2-s1…s7.png`, Schlussfassung `entwuerfe/v2/metriva-v2-s1…s7.png`.
- Punktzahlen: `entwuerfe/bewertung.md` (Gewichte A Hauptaufgabe 25 %, B lesbar 20 %, C ehrlich 15 %, D bewährter Ablauf 10 %,
  E eigenständig 20 %, F baubar 10 %; zwei Bewerter). Abstimmung mit Astra und Blindprüfung: `entwuerfe/abstimmung.md`.

**Belege:**
- Leitbild: Invoice Simple, also Marktführer und Vorlage (`LEITBILD.md`).
- Die Recherche aus 46 Videos: `entwuerfe/nachbesserung-46-videos.md`.
- Soll und Messlatte: `SOLL.md` Abschnitt 0 und `FREIGABE.md`.

---

## A · Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Name | **Metriva** | Blinde Abstimmung Claude + Astra, Schnitt 19,0 von 20 (`marke/abstimmung-name.md`). Der Name ist in 8 Sprachen gut sprechbar und hat keinen Handwerks-Klischee. | „Handfest“: deutsch, aber im Ausland schwer, und es gibt ähnliche Marken. Weitere Namen aus der Liste in `marke/`: besser, falls die Markenprüfung für Metriva scheitert. | Der Name steht an einer Stelle (`Recipe.swift` `displayName`, Store-Texte). Ein Wechsel dauert etwa 1 Stunde. |
| Logo | „Gelenk-M auf Limette“ (C2) | Erinnert an den Gliedermaßstab und passt zum Namen. In der Blindprüfung wirkte es nicht wie ein KI-Standardbild (`marke/`). | Astras „Faltmaß-M“ (ruhiger) und zwei Claude-Entwürfe in `marke/`. Besser, wenn das Symbol auf dunklem Grund stärker wirken soll. | Alle Symbole liegen als SVG in `marke/`. `icon_motif.py` erzeugt den Satz für die App. |
| Grundstil | Weiß und kühles Grau, feine Karten, Systemschrift, schwarze Pillenknöpfe, ein Akzent **Limette #A3E635** | Projektstandard `DESIGN_STANDARD.md` (Vorbild Cal AI). Gelb war schon vergeben, Limette ist frisch und auf Weiß gut sichtbar (`STILREGISTER.md`). | Die 5 alten Grundstile (Zollstock, Baustellenschild, Durchschreibeblock, Farbfächer, Kanaldeckel; `entwuerfe/auswahl.html`). Sie sind nach dem Projektstandard ausgeschieden (zu schwer oder zu „Claude-Look“). Ein anderer Akzent, etwa Türkis, wäre besser, wenn Limette mit einer anderen App kollidiert. | Alle Farben stehen zentral in `Sources/Recipe.swift` (`ink`, `lime`, `Palette`). Ein neuer Akzent ist eine Änderung an einer Stelle. |
| Bezahlmodell | Frei: 3 Angebote/Rechnungen und 3 Foto-Vorschläge, dazu E-Rechnung, Umwandeln und Übersicht. Danach Abo monatlich oder jährlich, 7 Tage Test nur beim Jahresabo. Vorschlag: 12,99 € / 134,99 € | Man kann die App mit echten Kunden ausprobieren, bevor man zahlt. Die Bezahlseite zeigt ehrlich frei gegen Abo (`Recipe.swift` `paywall`, Sperre in `NewDocumentSheet`). Preisvorschlag in `STORE.md`/`FREIGABE.md`. | Mehr freie Rechnungen, z. B. 5 oder 10 im Monat: besser für die Verbreitung, schlechter für den Umsatz. Nur Jahresabo: einfacher, aber höhere Hürde. Einmalkauf passt nicht zu laufenden KI-Kosten. | Die Grenzen stehen als Zahlen im Code (`freeDocuments`, `freeScans: 3`), die Abo-Produkte in `SubscriptionConfig`. Die Preise legt Niels in App Store Connect fest. |
| Datenweg | Alles bleibt auf dem iPhone. Nur das Foto für „Aus Foto“ geht nach Zustimmung über den Proxy zur KI und wird dort nicht gespeichert | Regel „nur lokal“ (CLAUDE.md), Messlatte A17, Datenblatt in `APP.md` mit Tests (`DataSheetTests`). | Abgleich über iCloud: als „2. Schritt“ geplant (`SOLL.md`), besser für Nutzer mit iPad oder Mac. | Die Daten liegen in einer Datei (`BillingStore`). Damit ist ein späterer iCloud-Abgleich ohne Umbau möglich. |
| E-Rechnung | XRechnung 3.0 (CII), automatisch vorgeschlagen bei Firmenkunden, je Rechnung umschaltbar | Seit 2025 Pflicht im Geschäftsverkehr in Deutschland. Mit Mustang 2.27 geprüft: alle 4 Beispiele sind gültig (`ergebnisse/xrechnung/PRUEFUNG.md`). | ZUGFeRD (PDF mit eingebetteter XML): zurückgestellt (Annahme in `entscheidungen/handfest.md`). Besser für Kunden, die nur ein PDF wollen. | Der XML-Erzeuger ist eigenständig (`XRechnung.swift`) und kann auch für ZUGFeRD wiederverwendet werden. |

---

## B · Bildschirme

### 1 · Start „Rechnungen“
![gewählt](../../docs/screenshots/Handfest-3-rechnungen.jpg)
- **Nutzerziel:** auf einen Blick sehen, wie viel Geld noch fehlt und welche Rechnung man anmahnen muss.
- **Warum so:**
  - Oben steht die große, leichte Summe „Noch offen“, darunter eine Leiste schwarz (im Ziel) gegen rot (überfällig).
  - Die Liste ist in Gruppen geteilt: Überfällig (mit „Erinnern“), Offen, Zuletzt bezahlt.
  - In den 46 Videos war „Wer schuldet mir noch?“ die häufigste Frage. Invoice Simple zeigt nur eine Liste mit Filtern.
  - Die Gruppen mit „Erinnern“ (Variante D, 3,95 Punkte) und die Summe oben (Variante B, 3,98 Punkte) sind in der Schlussfassung v2 verbunden. Das wurde in 3 Runden geschliffen.
- **Annahmen:**
  - Handwerker schauen vor allem auf das, was offen ist, nicht auf den Umsatz.
  - Drei Gruppen genügen; mehr Filter werden auf Polnisch oder Deutsch zu eng.
- **Alternativen:**
  - [C Große Geld-Karte mit Balken](entwuerfe/alternativen/start-C.png) (3,9): besser, wenn der Überblick über alles wichtiger ist als einzelne Mahnungen.
  - [E „Heute zu tun“ zuerst](entwuerfe/alternativen/start-E.png) (3,65): besser für Betriebe mit vielen Rechnungen am Tag.
  - Reine Liste mit Filtern ([B](entwuerfe/alternativen/start-B.png)): näher am Marktführer, falls Nutzer das Vertraute vermissen.
  - Untervarianten der gewählten Fassung: `entwuerfe/v2/runde1|2|3/metriva-v2-s1.png` (Legende, Stärke des Limetten-Strichs).
- **Die zwei nächstbesten im heutigen Metriva-Stil** (Geld-Karte, „Heute zu tun“): [Bild 1](entwuerfe/alternativen/v2-start-C.png) · [Bild 2](entwuerfe/alternativen/v2-start-E.png)
- **Vorbereitet:**
  - Gruppen und Summen kommen aus `BillingStore.openSummary`/`paidThisMonth`; jede Anordnung kann sie nutzen.
  - Die Liste ist eine einzige Datei (`InvoiceListView.swift`).

### 2 · Neu (Plus in der Mitte)
![gewählt](../../docs/screenshots/Handfest-3-neu.jpg)
- **Nutzerziel:** in einem Tipp entscheiden, ob man eine Rechnung oder ein Angebot schreibt, oder ob man aus einem Foto startet.
- **Warum so:**
  - Das Plus in der Mitte öffnet zwei Karten mit der nächsten Nummer und der Zeile „Zuletzt: …“. Das war Platz 1 mit 4,3 Punkten.
  - Die Nummer schon vorher zu sehen, schafft Vertrauen: Sie wird nie doppelt vergeben (geprüft).
- **Annahme:** Rechnungen sind häufiger als Angebote, darum ist die Rechnung die schwarze Karte.
- **Alternativen:**
  - [C Wege stapeln sich über dem Plus](entwuerfe/alternativen/leiste-C.png) (3,27): schneller, aber leicht zu verfehlen.
  - [E Kamera in der Mitte](entwuerfe/alternativen/leiste-E.png) (3,6): besser, wenn „Aus Foto“ der Hauptweg wird.
  - [D Drei Reiter und breiter Knopf](entwuerfe/alternativen/leiste-D.png) (3,4).
- **Vorbereitet:**
  - Die Menüleiste kommt aus dem Kern und ist mit einer Zeile in `Recipe.swift` (`shell:`) umschaltbar: `.dock` (gewählt), `.floating`, `.classic`, `.quiet`.

### 3 · Rechnung schreiben
![gewählt](../../docs/screenshots/Handfest-4-rechnung-schreiben.jpg)
- **Nutzerziel:** eine korrekte Rechnung in unter einer Minute, auch mit Handschuhen.
- **Warum so:**
  - Oben steht die Kundenkarte mit Leistungsdatum und Zahlungsziel, darunter die Positionen als Liste und „+ Position“ als Zeile.
  - „Positionen aus Foto vorschlagen“ ist ein hellgrüner Knopf. Die Summen stehen offen ohne Karte, unten ist ein schwarzer Knopf „Weiter zum Senden“.
  - In der Bewertung lag „Foto zuerst“ (D) vorn. Die KI ist aber nur eine Hilfe, das Formular ist der Normalfall. Darum ist das Foto hier ein Knopf und nicht der Start.
  - Abschlag (10–50 %), Storno, Fotos und Unterschrift gibt es nur über das Menü „…“, damit das Formular kurz bleibt (Videos: Zeitdruck beim Kunden).
- **Annahme:** Die meisten Positionen wiederholen sich. Darum werden Artikel gemerkt und sind über „oder aus Artikeln“ erreichbar.
- **Alternativen:**
  - [C Drei Schritte mit großem Betrag](entwuerfe/alternativen/rechnung-C.png) (3,88): besser für Neulinge und kleinere Bildschirme.
  - [D Foto zuerst](entwuerfe/alternativen/rechnung-D.png) (4,12): besser, wenn die Fotoschätzung sehr verlässlich wird.
  - [E Direkt auf dem Blatt](entwuerfe/alternativen/rechnung-E.png) (3,12).
  - Untervarianten: `entwuerfe/v2/runde1|2|3/metriva-v2-s2.png`.
- **Die zwei nächstbesten im heutigen Metriva-Stil** (Drei Schritte, Foto zuerst): [Bild 1](entwuerfe/alternativen/v2-rechnung-C.png) · [Bild 2](entwuerfe/alternativen/v2-rechnung-D.png)
- **Vorbereitet:**
  - Der Foto-Weg ist voll gebaut (`PhotoSuggestionView`). Ein Start mit dem Foto wäre nur eine andere Reihenfolge im Plus-Blatt.

### 4 · Aus Foto (KI-Vorschlag)
![gewählt](../../docs/screenshots/Handfest-9-aus-foto.jpg) · Zustimmung: ![Zustimmung](../../docs/screenshots/Handfest-9-zustimmung.jpg)
- **Nutzerziel:** aus einem Foto der Arbeit eine erste Liste mit Preisspanne bekommen, ohne dass etwas ungeprüft auf die Rechnung kommt.
- **Warum so:**
  - Jede Zeile ist als „Vorschlag – bitte prüfen“ markiert und zeigt eine Spanne.
  - Vorschläge zählen erst nach dem Bestätigen. Das ist mit Tests abgesichert: Summe, PDF, XML, CSV und Storno (`SperrfehlerTests`).
  - Ein Sicherheitshinweis erscheint bei Strom, Gas, Statik oder Asbest. Kleinunternehmer sehen keine Mehrwertsteuer.
  - Vor dem ersten Foto fragt die App nach Zustimmung (Apple-Regel 5.1.2).
- **Annahme:** Eine Spanne ist ehrlicher als ein einzelner Preis (Messlatte A7). In der Zeile steht die Mitte als Startwert.
- **Alternativen:**
  - Nur die Arbeit erkennen, ohne Preis: besser, falls die Preisschätzung im Freigabetest oft daneben liegt.
  - Der Preis als Spanne direkt in der Zeile (A7 vollständig): mehr Text pro Zeile.
- **Vorbereitet:**
  - Spanne und Mitte entstehen in `PhotoItems.lineItems`; die Anzeige ist dort mit einer Änderung umstellbar.

### 5 · Senden und E-Rechnung
![gewählt](../../docs/screenshots/Handfest-5-senden.jpg)
- **Nutzerziel:** sicher sein, dass die Rechnung vollständig ist, und sie in einem Schritt verschicken.
- **Warum so:**
  - Oben ein kleines Belegblatt als Vorschau, darunter die Prüfliste „9 von 9“ (fehlende Angaben rot mit direktem Sprung) und der Schalter XRechnung.
  - Unten steht nur **ein** Hauptknopf: per Mail senden (Adresse und Anhänge vorbelegt), sonst Teilen.
  - Das war Platz 1 mit 4,15 Punkten und 6 von 6 Punkten anders als beim Marktführer.
  - Den Knopf gibt es seit Build 16; vorher lag er hinter der Menüleiste.
- **Annahme:** Die meisten verschicken per Mail. WhatsApp und Ähnliches laufen über „Teilen“.
- **Alternativen:**
  - [D Umschalter „Nur PDF / PDF + E-Rechnung“](entwuerfe/alternativen/senden-D.png) (3,85): klarer für Leute, die nie E-Rechnungen schicken.
  - [C Zwei Dateikarten und drei Wege](entwuerfe/alternativen/senden-C.png) (3,65): besser, wenn mehrere Versandwege gleich wichtig sind.
  - [E Ring „erst fertig machen“](entwuerfe/alternativen/senden-E.png) (3,27).
  - Untervarianten: `entwuerfe/v2/runde1|2|3/metriva-v2-s5.png`.
- **Die zwei nächstbesten im heutigen Metriva-Stil** (Umschalter, drei Wege): [Bild 1](entwuerfe/alternativen/v2-senden-D.png) · [Bild 2](entwuerfe/alternativen/v2-senden-C.png)
- **Vorbereitet:**
  - Mail und Teilen sind getrennt gebaut (`MailComposer`, `ShareLink`). Eine Auswahl wie in Variante C wäre nur Anordnung.

### 6 · Angebote und „In Rechnung umwandeln“
![Liste](../../docs/screenshots/Handfest-6-angebote.jpg) ![Umwandeln](../../docs/screenshots/Handfest-6-angebot-umwandeln.jpg)
- **Nutzerziel:** ein angenommenes Angebot ohne Abtippen abrechnen, auch in Teilen.
- **Warum so:**
  - Jeder Zustand ist Punkt plus Wort: angenommen in Limette, gesendet schwarz, Entwurf grau, abgelehnt rot.
  - Im geöffneten Angebot steht „In Rechnung umwandeln“ ganz oben, dazu der Abschlag frei von 10 bis 50 %. Das war Platz 1 mit 4,0 Punkten.
  - Teil- und Schlussrechnung sind fachlich richtig (Abzug der Teilzahlungen), mit Tests.
- **Annahme:** 30 % ist als Abschlag üblich. Er ist unter „Mehr“ änderbar.
- **Alternativen:**
  - [C Kennzahlen und „Nachfassen“](entwuerfe/alternativen/angebote-C.png) (3,8): besser für Betriebe mit vielen offenen Angeboten.
  - [D Aufklappen in der Zeile](entwuerfe/alternativen/angebote-D.png) (3,7).
  - [E Tafel mit Spalten](entwuerfe/alternativen/angebote-E.png) (2,88).
- **Die zwei nächstbesten im heutigen Metriva-Stil** (Nachfassen, Aufklappen): [Bild 1](entwuerfe/alternativen/v2-angebote-C.png) · [Bild 2](entwuerfe/alternativen/v2-angebote-D.png)
- **Vorbereitet:**
  - Die Zeitleiste „Auftrag im Verlauf“ (`JobTimelineView`, v2 s7) verbindet Angebot, Teilrechnungen und Schlussrechnung. Daraus ließe sich die Tafel (E) bauen.

### 7 · Kunden
![gewählt](../../docs/screenshots/Handfest-7-kunden.jpg)
- **Nutzerziel:** Kunden schnell finden oder aus den Kontakten übernehmen und ihre Aufträge sehen.
- **Warum so:**
  - Eine einfache Liste mit Suche. Jeder Kunde zeigt seine offenen Beträge und Aufträge.
  - „Aus Kontakten“ funktioniert ohne Kontakte-Freigabe, weil die App nur den gewählten Kontakt sieht.
- **Annahme:** Weniger als 200 Kunden, eine Liste genügt.
- **Alternativen:**
  - Kundenkarten mit Umsatz: besser für Betriebe mit Stammkunden.
  - Gruppen nach Ort.
- **Vorbereitet:** Die Umsätze je Kunde kommen schon aus den Daten (`CustomerJobsSection`).

### 8 · Mehr (Firma, Sprache, Abo)
![gewählt](../../docs/screenshots/Handfest-8-mehr.jpg)
- **Nutzerziel:** Firmendaten, Logo, Sprache, Abschlag, Erinnerungen und Abo an einem Ort.
- **Warum so:**
  - Oben der Briefkopf als gesetztes Blatt (Astras Gegenentwurf in Runde 2), darunter gruppierte Zeilen.
  - Dazu die Übersicht mit CSV für den Steuerberater und der Sprachwahl (8 Sprachen, sofort wirksam).
- **Annahme:** Die Firmendaten trägt man einmal ein; danach ist „Mehr“ selten.
- **Alternativen:**
  - [E Suche und „Bereit für E-Rechnung“](entwuerfe/alternativen/mehr-E.png) (3,9): besser, falls viele Nutzer an fehlenden Angaben scheitern.
  - [C Briefkopf-Karte oben](entwuerfe/alternativen/mehr-C.png) (3,77, kommt der Wahl nahe).
  - [D Kacheln mit Umsatz](entwuerfe/alternativen/mehr-D.png) (3,12).
- **Die zwei nächstbesten im heutigen Metriva-Stil** (Bereit für E-Rechnung, kompakte Karte): [Bild 1](entwuerfe/alternativen/v2-mehr-E.png) · [Bild 2](entwuerfe/alternativen/v2-mehr-C.png)
- **Vorbereitet:** Die Prüfung „bereit für E-Rechnung“ gibt es schon (`Checklist.readyForEInvoice`); sie wäre auf „Mehr“ sofort anzeigbar.

### 9 · Einstieg (Fragebogen und „Ihr Betrieb“)
![Fragebogen](../../docs/screenshots/Handfest-1-fragebogen.jpg) ![Ihr Betrieb](../../docs/screenshots/Handfest-2-betrieb.jpg)
- **Nutzerziel:** in 3 Fragen (Gewerk, Umsatzsteuer, Kundenart) eine passend eingestellte App bekommen.
- **Warum so:**
  - Kleinunternehmer stellen sofort ohne Mehrwertsteuer aus, und für Firmenkunden wird die E-Rechnung vorgeschlagen.
  - „So geht es los“ in 3 Schritten. Der Kern-Baustein ist „planThenMain“.
  - Die Fortschrittsleiste und die Antworten als Zeilen kommen aus dem Kern.
- **Alternativen:**
  - Den Fragebogen ganz weglassen und gleich mit einer Beispielrechnung starten: schneller, aber dann kann die Steuer falsch eingestellt sein.
  - Kern-Varianten: Antworten als Kacheln statt Zeilen, Fortschritt als Punkte statt Leiste.
- **Vorbereitet:**
  - Alles ist in `Recipe.swift` umschaltbar (`onboardingOptions`, `onboardingProgress`, `entry`).

### 10 · Bezahlseite
![gewählt](../../docs/screenshots/Handfest-10-bezahlseite.jpg) · größte Schrift: ![groß](../../docs/screenshots/Handfest-bezahlseite-groesste-schrift.jpg)
- **Nutzerziel:** ehrlich sehen, was es kostet, wann abgebucht wird und wie man kündigt.
- **Warum so:**
  - Die Kern-Bezahlseite „timeline“ zeigt Preis, Zeitraum, Testzeit, den Tag der ersten Abbuchung, „Wiederherstellen“ und Schließen (Messlatte A3).
  - Das angeschnittene dritte Element unten zeigt, dass man scrollen kann; es ist kein Fehler.
- **Annahme:** 7 Tage Test nur beim Jahresabo. Die Fotos zeigen noch Beispielpreise, bis die Produkte in App Store Connect angelegt sind.
- **Alternativen:**
  - Andere Kern-Bezahlseiten (Vergleichstabelle, schlichte Liste): besser, wenn die Testzeit weniger wichtig ist.
- **Vorbereitet:** Die Bezahlseite ist mit einer Zeile umschaltbar (`paywall:` in `Recipe.swift`).

### 11 · Dunkle Darstellung
![dunkel](../../docs/screenshots/Handfest-11-rechnungen-dunkel.jpg)
- **Warum:** für die Arbeit abends und für Nutzer mit dunkler Einstellung. Limette bleibt auch dort gut lesbar.
- **Vorbereitet:** Die Farben gelten für hell und dunkel und stehen zentral in `Palette`.

---

## C · Was bei einer Änderung schnell geht

| Wunsch | Aufwand | Wo |
|---|---|---|
| Andere Akzentfarbe | etwa 30 Minuten | `Sources/Recipe.swift` (`lime`), danach neue Fotos |
| Andere Menüleiste, Bezahlseite oder Fragebogen-Form | 1 Zeile | `Recipe.swift` `LayoutVariants` |
| Start als Geld-Karte (C) oder „Heute zu tun“ (E) | etwa 2–3 Stunden | `InvoiceListView.swift`, gleiche Daten |
| Senden mit Auswahl „Nur PDF / PDF + E-Rechnung“ (D) | etwa 1 Stunde | `SendView.swift` |
| Anderer Name | etwa 1 Stunde und neue Fotos | `Recipe.swift`, `STORE.md`, Texte |

Alle Entscheidungen mit Datum: `koordination/entscheidungen/handfest.md` (Zweig `claude/project-thread-cznay1`).
