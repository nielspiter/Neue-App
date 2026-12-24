# Soll-Konzept Preiswacht (preisalarme)

Stand 14.12.2026 · Grundlage LEITBILD.md · Vorlage docs/SOLL_VORLAGE.md (gekürzt).

## 1. Versprechen
„Jeder Preis, den Sie finden, wird bewacht – im Laden, im Netz, auch nach dem Kauf.“

## 2. Zielgruppe
Sparsame Käufer in DACH/EU, die größere Anschaffungen planen (Technik, Haushalt, Kinder, Sport) und nicht nur bei einem Händler kaufen.

## 3. Kernfunktionen (Menüführung wie Leitbild, eigenes Aussehen)
| Nr | Funktion | Leitbild | Unser Soll |
|---|---|---|---|
| P1 | Produkt anlegen | Suche/Barcode im Katalog | **Foto** (Preisschild, Bildschirmfoto) → KI liest Name, Preis, Laden; **Link** einfügen/teilen; Hand-Eingabe |
| P2 | Aktueller Preis | Angebotsliste | Preis je gespeichertem Angebot (mehrere Läden je Produkt), günstigstes oben, Versand optional |
| P3 | Wunschpreis-Alarm | Preiswecker | Zielpreis (Vorschlag −10 %), Mitteilung bei Erreichen; Prüfung im Hintergrund (BackgroundTasks) und beim Öffnen |
| P4 | Preisverlauf | Linie | eigene Darstellung „Preistreppe“ (Stufen statt Linie, Tiefpunkt markiert) aus selbst erfassten Messpunkten |
| P5 | Merkliste | Merkzettel | „Wache“-Liste: Abstand zum Wunschpreis als Hauptinfo |
| P6 | Nachkauf-Wache (eigen) | – | gekauft am, Preis, Frist (Rückgabe/Preisgarantie) → Alarm bei Preissenkung, Erinnerung vor Fristende |
| P7 | Fehler melden (Wunsch der Bewertungen) | fehlt | Preis von Hand korrigieren, Messpunkt löschen |

Menüleiste (4): Wache · Hinzufügen (Mitte, Kamera) · Gekauft (Nachkauf-Wache) · Profil.

## 4. Daten, die das Handy verlassen (Kernfunktion, Inhaber 14.12. 19:00)
- Foto zum Auslesen → Proxy → KI (wie alle Foto-Apps), nichts gespeichert. Datenblatt: „Fotos (zur Auswertung)“.
- Preisabruf: das iPhone ruft **nur die vom Nutzer gespeicherten Produktseiten** direkt beim Shop ab (wie Safari), liest den Preis aus den
  Strukturdaten der Seite (schema.org Offer / Open-Graph), kein eigener Server, keine Weitergabe. Datenblatt: keine Erhebung durch uns.
- Alles andere (Liste, Verlauf, Fristen) nur auf dem Gerät.

## 5. Eigener Nutzen gegen Apple 4.3
Keine Katalog-App: Preiswacht arbeitet mit beliebigen Läden und Ladenpreisen per Foto und hat die Nachkauf-Wache (Geld zurück bei Preissenkung).
Unterschied zur Familien-App Kaufradar (Gebrauchtpreis fair?): Kaufradar bewertet einen Preis einmal, Preiswacht beobachtet über Zeit.

## 6. Kein KI-Look (Nachtrag 18:15 B, feste Anforderung)
- Verbotene Muster vermeiden (Karten mit weichem Schatten, 2×2-Kacheln, Symbolkreise, Ring, Verläufe, Emoji, Funkel-Symbole, Creme+Grün).
- Pflicht: ungleiches Raster (Preis riesig, Rest klein), 3 Schriftstufen mit eigenem Schriftpaar, eigene Symbole (Preisschild-Lochung, Stempel),
  Diagramm „Preistreppe“ statt Standardlinie, echte Beispielprodukte, Tonfall: knapp, schlau-sparsam („Noch 23 € bis zu Ihrem Preis“).
- Details mit Absicht: Preisschild-Ecken mit Lochung, Durchstreich-Preise, Kassenbon-Kanten bei der Nachkauf-Wache.
- Blindprüfung durch Unter-Agent und Astra (Agentur? / ähnelt anderer App?).

## 7. Sprachen
DE, EN, FR, ES, IT, PT, NL, PL; Sprachauswahl im Profil (Wie das iPhone + 8), sofort wirksam; Store-Texte je Sprache.

## 8. Bezahlmodell (ehrlich)
Gratis: 3 Wachen. Plus: unbegrenzt, Nachkauf-Wache, Hintergrundprüfung stündlich. 1,99 €/Monat, 12,99 €/Jahr, 7 Tage Probe.

## 9. Zweiter Schritt (leitbild_info: idealo hat Web + Konto)
Webversion + Anmeldung mit Apple-ID + Abgleich über die iCloud des Nutzers (CloudKit privat). Nicht im ersten Bau.

## 10. Hürden (koordination/HUERDEN.md, nie anhalten)
- Recht: AGB einzelner Shops untersagen teils automatisiertes Auslesen (Amazon u. a.) → Prüfung vor Veröffentlichung; Annahme: Abruf einzelner, vom
  Nutzer gespeicherter Seiten in Nutzerfrequenz (≤ 1×/Std.) ist wie ein Browserbesuch.
- Recht: Preisangaben ohne Gewähr, Hinweis in der App. Markennamen der Shops nur als Text (Domain), keine Logos.
- Daten: Foto an KI (Datenblatt).

## 11. Marke und Gestaltung (Nachtrag 19:50, Reihenfolge Name → Idee → Logo → Grundstil → Bildschirme)
- Name: **Lowtag** („low price tag“), in allen 8 Sprachen sprechbar; Websuche ohne gleichnamige Marke (marke/NAMEN.md). Amtliche Recherche = Hürde.
- Markenidee: Das Preisschild, das sich merkt, wie tief der Preis fallen soll – Anhänger mit gelber Kerbe auf Wunschpreis-Höhe. Ruhig, wachsam, sachlich.
- Logo: „Kerbe“ (marke/logo/a-kerbe.svg), Platz 1 Claude + blind; App-Symbol gesetzt.
- Grundstil folgt der Idee: seit Runde 2 (15.12.) „Klarwasser“ statt „Pegellatte“ (zu schwer, siehe Punkt 12): Türkis = Schild-Grund,
  Zitronengelb ausschließlich Wunschpreis-Kerbe/-Linie. Formen aus dem Logo: Kerbe (kleines Dreieck) als Wunschpreis-Marke, Preistreppe als Diagramm.
- Sprachumschalter von Anfang an (Profil → Sprache, 8 Sprachen).
- Offen: Astra-Runde zu Name/Logo/Stil (bis 3 Runden), sobald OpenAI-Guthaben da ist; Ergebnis übernimmt ohne Rückfrage.

## 12. Grundstil leicht und modern (Nachträge 22:55 / 23:00 / 23:05, Pflicht)
- Vorbild Cal AI (nicht kopieren): Weiß #FFFFFF, kühle Flächen #F4F8FA, Onest 300–600, große leichte Zahlen, 1-px-Haarlinien, weiche Schatten,
  Radius 22 px, Pillen-Knöpfe, schwebende Menüleiste. Verboten: dicke Linien, Teilstrich-Leisten, Großbuchstaben-Marken, Beige/Creme, Buch-Serifen.
- Runde 2: 3 Claude-Grundstile (Klarwasser, Mintkante, Abendindigo) + 24 Bildschirme (entwuerfe/gen_v2.py, auswahl.html); alte in entwuerfe/alt/.
- Blindprüfung (Unter-Agent): Klarwasser 8,0 – leicht & modern ja, KI-Look nein; Abendindigo fällt (KI-Look ja). Astra Fassung 2 läuft (3 Stile + 12 Varianten).
- Eingebaut (vorläufig Platz 1): Klarwasser in Brand.swift (Farben, Onest, Kerben-Leiste, Pillen-Knöpfe, keine Großbuchstaben).

## 13. Nachtrag 22.12.2026 (Funktions- und Design-Prüfung)
- Treffer werden sofort zugestellt (auch bei offener App) und gelten erst dann als gemeldet; Ausführung passend zum Link, sonst Rückfrage; nicht lieferbar = kein Alarm.
- Mehrere Shops je Produkt, Teilen aus Safari (App-Gruppe `group.com.nielspiter.preiswacht`), drei Seiten gleichzeitig, 8 s je Seite.
- Nachkauf-Wache bleibt gratis (so war das Verhalten schon immer); die Bezahlseite sagt das jetzt. Plus = unbegrenzte Wachen und Fotos, Prüfung im Hintergrund.
- Offen: Prüfung an 20 echten Shop-Seiten (Shop-Bedingungen klärt der Inhaber).

## Nachtrag 24.12.2026 (Runde 7)
- „Gekauft“ hat früh und spät denselben Aufbau: Name, Resttage, Betrag, Bild, Knopf. Der Betrag steht nicht mehr neben der Klammer.
- Der Knopf nennt den Laden, zu dem er führt („Zu shop-c.example“), der Treffer auch in der Zeile darunter.
- Kauftag und Frist gelten in der Zeitzone des Kaufs (neues, freiwilliges Feld `purchaseZone`; ältere Käufe ohne das Feld rechnen wie bisher).
- Die nachgebende Linie bewegt sich einmal beim ersten Eindruck und einmal je Treffer, sonst nirgends.

## Nachtrag 24.12.2026 (Runde 8)
- Der Satz zum Foto heißt überall gleich: „Wir speichern das Foto nicht. Der KI-Dienst nutzt es nur zum Auslesen und kann es kurz zur Missbrauchsabwehr vorhalten.“ „Nicht gespeichert“ über den KI-Dienst nie wieder schreiben (Test `testPhotoSentenceIsTheSameEverywhere`).
- Entschieden: Die zufällige Kennung wird bei Apple als „Geräte-ID“ angegeben (App-Funktion, nicht verknüpft, kein Tracking); Tabelle in `STORE.md`.
- „Alle Daten löschen“ nimmt alles mit außer Kennung und Zahl der Gratis-Fotos (Schlüsselbund); die Rückfrage sagt das.
- Der Reiter Link zeigt dasselbe Preisschild an derselben Stelle wie der Reiter Foto, mit einer Beispiel-Adresse statt des Preises. Feld und Knopf stehen unten am Daumen. Die Adresse endet auf „.example“, damit kein echter Shop gemeint sein kann.
- Eine andere Adresse ist ein anderes Produkt: Vor ihrem Abruf geht alles, was die vorige Seite eingetragen hat.
- Genau drei Ziffern nach dem einzigen Trennzeichen: Es zählt das Dezimalzeichen der Region, mit führender Null immer Nachkommastellen.
