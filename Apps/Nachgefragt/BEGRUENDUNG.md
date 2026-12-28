# Klarilo (Ordner Nachgefragt, Projekt „kichat“): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 · Zweig `claude/kichat-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (Zweig cznay1).
Bilder der gewählten Fassung: `docs/screenshots/Nachgefragt-*.jpg` (Zweig wie oben, vom Bildschirmfoto-Lauf im Simulator).
Alternativen als Bilder: `entwuerfe/v2/bilder/` (A = Orchidee, B = Smaragd = gewählt, C = Pflaume; Auswahlseite `entwuerfe/v2/auswahl.html`),
ältere Entwürfe `entwuerfe/alt/v1/bilder/` (5 Stile × 5 Bildschirme, Stil „Rätselheft“ – nach dem Projektstandard Design nicht mehr erlaubt).
Entscheidungsweg: `koordination/entscheidungen/kichat.md` (Zweig cznay1).

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck / Nische | KI-Helfer für Menschen ab 60: Frage sprechen oder Foto zeigen, kurze große vorgelesene Antwort; Betrugs-Check für verdächtige Nachrichten; ohne Konto | „Noch ein Chat“ wäre Apple-Regel 4.3. ChatGPT-Bewertungen: Ältere klagen über Fachwörter, kleine Symbole, lange Antworten, Konto (`LEITBILD.md`); 45 Videos bestätigen (`SOLL.md` 15) | Allgemeiner Chat für alle (größerer Markt, aber 4.3-Gefahr und gegen ChatGPT chancenlos); reiner Betrugs-Prüfer (schmaler, weniger täglicher Nutzen) | – |
| Name | **Klarilo** | Claude-Bewertung 4,50 von 5 (Platz 1 von 13, `marke/NAMEN.md`), Runde 2 blind erneut Platz 1; in allen 8 Sprachen „kla-RI-lo“ und mit „klar/clear/claro/chiaro/klaar“ verwandt; Websuche: nichts Gleichnamiges | „Foluma“ (Astra-Favorit Runde 1; besser, wenn Klarilo markenrechtlich nicht frei ist), „Lumilo“ (zu nah an Protons KI „Lumo“), Arbeitsname „Nachgefragt“ (nur deutsch verständlich) | Interner Ordner und Bundle-ID bleiben `Nachgefragt`/`com.nielspiter.nachgefragt`; Umbenennen = nur `texte/texte.py` + `project.yml` (Anzeigename) |
| Logo | Runde Sprechblase mit drei Schritt-Zeilen in Smaragd (`marke/logo/v2-hell.png`, `v2-dunkel.png`) | Passt zum Markenzeichen „Zettel mit nummerierten Schritten“; ohne Stempel (Projektstandard verbietet Stempel) | Entwürfe A–D (`marke/logo/claude-*.png`, Probe auf dem Startbildschirm `start-*.png`); D „Stempel“ war v1-Platz 1, jetzt verboten | alle SVG/PNG liegen bereit, `marke/logo_v2.py` erzeugt das Symbol neu |
| Grundstil | **„Smaragd leicht“**: Weiß, Flächen `#F6F7F9`, feine Linie `#E6E8EC`, Radius 20, SF Pro, Akzent Smaragd `#0E7C53` nur auf Sprech-Knopf, Hauptknöpfen, Auswahl | Projektstandard Design (Cal-AI-Richtung, 14.12.); Claude-Blindtest v2 Platz 1 von 3: leicht ja, eher menschlich, keiner eigenen App ähnlich (`entwuerfe/v2/bewertung.md`); Smaragd unterscheidet sich von Mint/Bleiglas-Smaragd anderer Apps | A Orchidee `#A4268F` (wärmer, aber nah an Tinten-Lila einer anderen App), C Pflaume `#6E2A8C` mit schwarzem Hauptknopf (eleganter, im Blindtest „KI-typisch Lila“) | **umschaltbar im Code:** Startargument `-accentVariant orchidee` bzw. `pflaume` (`Sources/Style.swift`), Vergleichsfotos `Nachgefragt-9-alt-*.jpg` |
| Schriftgröße | Groß ab Werk, wächst mit der iPhone-Einstellung; eigene Stufe im Profil | Zielgruppe 60+; Bewertungen und Videos: „zu klein“ | Normale Größe ab Werk (mehr passt auf den Bildschirm) | Profil → Schriftgröße (4 Stufen) |
| Anrede | Sie-Form, ruhig, keine Fachwörter („Zettel“ statt „Chat“) | Zielgruppe; `SOLL.md` 6 Nr. 4 | Du-Form (jünger, wie andere Apps der Familie) | alle Texte in `texte/texte.py` |
| Bezahlmodell | 3 Fragen täglich gratis; Abo 4,99 €/Monat oder 39,99 €/Jahr, kein Wochenabo; Betrugs-Check zählt wie eine Frage | Deutlich unter ChatGPT Plus (ca. 23 €); ehrliche Bezahlseite (Messlatte), kein Wochenabo | Nur Jahresabo mit Probewoche (mehr Umsatz je Kunde, schwerer verständlich für Ältere); Einmalkauf (passt nicht zu laufenden KI-Kosten) | Preise in App Store Connect änderbar ohne Code |
| Datenweg | Text der Frage und gezeigte Fotos gehen über den eigenen Vermittler (Proxy, speichert nichts) an den KI-Dienst; Sprache wird **auf dem iPhone** in Text umgewandelt; Zettel, Einstellungen, Vertrauensperson bleiben auf dem iPhone | Kernfunktion, im Datenblatt (Inhaber 14.12. 19:00) | Spracherkennung beim Anbieter (genauer bei Dialekt, aber Stimme verlässt das Gerät) | – |
| Sprachen | 8 (DE EN FR ES IT PT NL PL) + Sprachwahl im Profil; Antwortsprache = App-Sprache | Inhaber 14.12. | – | `texte/texte.py` → `Resources/*.lproj` |

## Begrüßung (Erststart) – `docs/screenshots/Nachgefragt-1-begruessung.jpg`, `-1-schrift.jpg`
- **Ziel:** in wenigen ruhigen Schritten verstehen, was die App kann, und die Schriftgröße wählen – ohne Konto.
- **Warum so:** Kern-Fragebogen mit eigenem Inhalt: Willkommen, dann Schriftgröße (Bewertungen: „zu klein“), dann „Sollen Antworten vorgelesen werden?“. Kein Konto, keine Anmeldung
  (Videos: überraschende Anmeldung schreckt ab). Annahme: drei bis vier Fragen reichen, mehr ermüdet.
- **Alternativen:** gar kein Fragebogen, direkt der Sprech-Knopf (besser für Angehörige, die einrichten); Video-Erklärung (besser für sehr unsichere Nutzer, aber teuer zu pflegen in 8 Sprachen).
- **Vorbereitet:** Fragen in `Sources/Recipe.swift`, Aufbau-Variante kommt aus dem Kern (`LayoutVariants`).

## Fragen (Start) – `docs/screenshots/Nachgefragt-2-fragen.jpg`
- **Ziel:** in einem Tipp eine Frage sprechen; alternativ Foto zeigen oder schreiben; den letzten Zettel wiederfinden.
- **Warum so:** Riesiger runder Sprech-Knopf (Markenzeichen 1, 150 pt) als einziger Blickfang, darunter „Foto zeigen“ und „Schreiben“ als Knöpfe
  mit Wort (Videos: Symbole ohne Wort werden nicht gefunden). Freigabetest im Soll: 75-Jährige stellt in ≤ 2 Tipps eine Frage.
  Status in Worten („Sprechen Sie jetzt …“) statt pulsierender Kugel. Blindtest v2: keine Doppelringe, Knöpfe in einer Reihe.
- **Alternativen:** Eingabezeile unten wie ChatGPT (`entwuerfe/alt/v1/bilder/Fragen-1.jpg`; besser für geübte Nutzer), Orchidee
  (`entwuerfe/v2/bilder/A-Fragen.jpg`), Pflaume mit schwarzem Knopf (`C-Fragen.jpg`), Rätselheft (`alt/v1/bilder/Fragen-2.jpg`, verboten).
- **Vorbereitet:** Akzent umschaltbar (`-accentVariant`), Vergleichsfotos `Nachgefragt-9-alt-orchidee.jpg`, `-9-alt-pflaume.jpg`.

## Erklärseite vor der Mikrofon-Abfrage – `Sources/Views/MicIntroSheet.swift`
- **Ziel:** verstehen, warum gleich zwei Apple-Fragen kommen, bevor sie kommen.
- **Warum so:** Video-Empfehlung 8 (`SOLL.md` 15): Ältere tippen Apples Abfrage sonst weg und finden die Einstellung nie wieder.
- **Alternative:** Apples Abfrage direkt (ein Schritt weniger, aber häufiger abgelehnt).

## Zustimmung zur KI-Auswertung – `docs/screenshots/Nachgefragt-2-zustimmung.jpg` (Kern-Baustein)
- **Ziel:** vor der ersten Frage klar sagen, was zum KI-Dienst geht. **Warum:** Apple-Regel 5.1.2 (i), Projektregel. **Alternative:** keine.

## Antwort-Zettel – `docs/screenshots/Nachgefragt-3-zettel.jpg`, dunkel `-8-zettel-dunkel.jpg`
- **Ziel:** die Antwort beim ersten Lesen verstehen; vorlesen lassen; einfacher oder ausführlicher nachfragen; an eine Vertrauensperson schicken.
- **Warum so:** Zettel statt Chat-Blase (Markenzeichen 2): Überschrift in eigenen Worten, höchstens 5 Sätze, nummerierte Schritte, Vorlese-Leiste
  oben (Antwort wird automatisch vorgelesen, abschaltbar, Tempo einstellbar). Knöpfe „Nochmal einfacher“ / „Ausführlicher“ mit Wort; darunter
  steht, dass jeder als Frage zählt (ehrlich). Bei Gesundheit, Geld, Recht: Hinweis, wen man fragen kann, statt Rat. „Kann sich irren“ sichtbar.
- **Alternativen:** Chat-Verlauf mit Blasen wie ChatGPT (`entwuerfe/alt/v1/bilder/Antwort-Zettel-1.jpg`; besser für lange Gespräche),
  Orchidee/Pflaume (`entwuerfe/v2/bilder/A-Antwort.jpg`, `C-Antwort.jpg`).
- **Vorbereitet:** Akzent umschaltbar; Länge der Antwort im Proxy-Rezept `proxy/src/recipes/askhelper.ts` (eine Zeile).

## Betrugs-Check – `docs/screenshots/Nachgefragt-4-betrugs-check.jpg`, Ergebnis `-4b-stempel.jpg`
- **Ziel:** verdächtige SMS, Mail oder Anruf-Notiz zeigen und sofort wissen: Vorsicht / Unklar / Kein klares Zeichen gefunden – bei Verdacht mit bis zu drei Gründen und was jetzt zu tun ist.
- **Warum so:** Markenzeichen 1 und wichtigster Unterschied zu ChatGPT (dort nur auf Nachfrage). Urteil als feine dreiteilige Ampel-Leiste
  mit Punkt **und Wort** (nie nur Farbe; Blindtest v2: Akzentfarbe bedeutet nie „sicher“). Handlung zuerst („Nicht klicken, Bank selbst anrufen“).
  Annahme: ein Bildschirmfoto der Nachricht ist für Ältere machbar; sonst Foto vom Bildschirm mit der Kamera.
- **Alternativen:** großer Ampel-Kreis (`entwuerfe/alt/v1/bilder/Betrugs-Check-3.jpg`; auffälliger, aber „KI-Ring“), Stempel (v1, verboten),
  Orchidee/Pflaume (`entwuerfe/v2/bilder/A-Betrugs-Check.jpg`, `C-Betrugs-Check.jpg`).
- **Vorbereitet:** Farben der drei Urteile zentral in `Look.caution/unclear/harmless`.

## Meine Zettel (Verlauf) – `docs/screenshots/Nachgefragt-5-meine-zettel.jpg`
- **Ziel:** frühere Antworten wiederfinden, löschen, teilen; alles bleibt auf dem iPhone.
- **Warum so:** nach Tagen gruppiert, Suchfeld (auch per Sprechen), Filter „Alle“ / „Nur Prüfungen“ mit Anzahl; „Alles löschen“ gut sichtbar (Datenschutz-Sorge in Bewertungen).
- **Alternativen:** Kacheln (`entwuerfe/v2/bilder/A-Meine-Zettel.jpg`, `C-Meine-Zettel.jpg`; schöner, aber weniger Text je Zettel), Suche oben (besser ab vielen Zetteln).
- **Vorbereitet:** Abgleich über die iCloud des Nutzers als zweiter Schritt (`SOLL.md` 11), noch nicht gebaut.

## Profil – `docs/screenshots/Nachgefragt-6-profil.jpg`
- **Ziel:** Sprache, Schriftgröße, Vorlesen und Tempo, Vertrauensperson, Abo, Datenschutz, alles löschen.
- **Warum so:** eine Liste mit Wörtern, große Zeilen; Hinweis „App löschen beendet das Abo nicht“ mit Kündigungsweg (Video-Empfehlung 9). Abo- und Datenschutz-Blöcke aus dem Kern.
- **Alternativen:** Einstellungen auf mehrere Seiten verteilt (aufgeräumter, aber mehr Tipps); Profil als eigener Menüpunkt unten statt oben rechts.

## Bezahlseite – `docs/screenshots/Nachgefragt-7-bezahlseite.jpg` (Kern)
- **Warum so:** ehrlich: Preis, Laufzeit, Kündigung sichtbar; kein Wochenabo; Gratis-Fragen bleiben jeden Tag. **Alternative:** Probezeit statt täglicher Gratis-Fragen.

## Menü unten
- **Gewählt:** eigenes Menü mit drei Wörtern „Fragen · Betrugs-Check · Meine Zettel“, Profil oben rechts.
- **Warum:** ChatGPT hat keine Menüleiste (Seitenleiste ist für Ältere schwer zu finden, Videos); der Kern-`TabShell` zeigt bei großer Schrift nur Symbole.
- **Alternative:** Kern-Menü (`TabShell`) – besser, sobald der Kern Wörter auch bei großer Schrift zeigt (Wunsch an den Kern in `APP.md`).

## Offen / bewusst nicht gebaut
- Live-Sprachmodus und Echtzeit-Kamera wie ChatGPT (teuer, für die Zielgruppe verwirrend), Gedächtnis beim Anbieter (wir speichern dort nichts).
- Abgleich über iCloud (Schritt 2), Tagesgrenze im Abo (40) nach erster Kostenmessung prüfen.
