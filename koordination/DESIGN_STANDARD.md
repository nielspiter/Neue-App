# Projektstandard Design (Inhaber, 14.12.2026 – gilt für ALLE Apps, Milchglas und Webseiten, beide Konten)

**Design (Inhaber 28.12.2026, bindend für jedes Projekt, neu wie fertig):** zuerst `docs/design/DESIGN_ARBEITSANWEISUNG.md` lesen (Zweig `claude/project-thread-cznay1`). Sie geht älteren Design-Regeln vor; Ziel mindestens 9 von 10.

Inhaber: „Das Design sieht insgesamt nicht gut aus … fast alle Apps grün, braun, rot … schwerfällig … sieht aus, als wenn man alles mit KI, mit Claude gemacht hat …
billig … Ich möchte ein individuelles, leichtes Design, eher wie Cal AI oder GainPlate (frühere Fassung) … nicht Papyrus, altbacken, schwer … Es muss menschlich aussehen.“
Dieser Standard hat Vorrang vor allen älteren Stil-Beispielen (SOLL.md 15:40, 16:30, 18:15 B). Ergänzt 22:55 und 23:00.

## 1. Grundlage (für jede App gleich – das ist das „leichte“ Gefühl)
- Hintergrund: Weiß #FFFFFF oder sehr helles kühles Grau (#F6F7F9 … #FAFAFB). Dunkelmodus: echtes Dunkel (#0B0B0F … #16171C), kein Braun.
- Flächen/Karten: weiß auf hellgrauem Grund ODER hellgrau auf weißem Grund, Radius 16–24, Schatten sehr leicht (z. B. 0 4 16 rgba(0,0,0,.05)) oder feine Linie
  (#ECEDF0). So sauber wie bei Cal AI – das ist erwünscht, nicht „KI-Look“ (die frühere Sperre gegen weiße Karten gilt nicht mehr, sofern so fein umgesetzt).
- Schrift: iOS-Systemschrift SF Pro (Text/Display, gern SF Pro Rounded für Zahlen) oder eine moderne Grotesk (Inter, Manrope, Plus Jakarta Sans, Satoshi-ähnlich).
  Keine Serifen-Titel. Hierarchie: große Zahlen leicht/regular (z. B. 40–56 pt), Titel semibold, Text regular, Nebentext grau (#6B7280).
- Viel Weißraum, ruhige Abstände (8er-Raster), wenige Elemente je Bildschirm, ein klarer Hauptknopf (schwarz oder Akzentfarbe, Pillenform).
- Symbole: SF Symbols bzw. feine Linien-Symbole, einheitliche Strichstärke; keine Clipart, keine Emojis.
- Diagramme: klar, fein, mit viel Luft (Ringe, Balken, Linien dürfen sein – sauber und leicht gezeichnet).

## 2. Individualität (damit nicht jede App gleich aussieht)
- Je App EINE eigene Akzentfarbe (+ ggf. eine helle Tönung davon) und 1–2 Markenzeichen (eigenes Diagramm, eigene Eingabe, eigene Illustration/Fotowelt).
- Akzent-Familien zur Auswahl, keine zwei Apps mit derselben: Schwarz/Monochrom, Kobaltblau, Himmelblau, Violett, Lila-Pink, Koralle, Orange, Petrol-Türkis (kühl),
  Limette (frisch, nicht oliv), Gelb (sparsam). Grün, Braun, Weinrot, Ocker, Oliv, Terrakotta sind als AKZENT erlaubt (einzelne Elemente, Knöpfe, Diagramm-Teile, Status) – aber NIE durchgezogen als Hintergrund oder als großflächiger Grundton (Klarstellung Inhaber 14.12. 23:35).
- Stilregister (koordination/STILREGISTER.md) führt Akzentfarbe je App; Doppelungen sind verboten.

## 3. Verboten (wirkt schwer, altbacken, „von Claude/ChatGPT gemacht“, billig)
- Beige, Creme, Sand, Papyrus, Pergament, warmes Off-White als Hintergrund; Braun-, Ocker-, Oliv-, Weinrot-, Terrakotta- oder Grün-Töne als HINTERGRUND oder großflächiger Grundton (als kleiner Akzent erlaubt).
- Serifen-/Buchschriften als Titel, Kapitälchen-Etiketten in Großbuchstaben über jedem Kasten.
- Dicke dunkle Rahmen, dunkle Bänder, Stempel, Papier, Etiketten, Retro-Texturen, „Folien“-Optik mit großen einfarbigen Kästen, klobige Knöpfe, überladene Flächen.
- Negativbeispiel: alter Fundwert-Entwurf „Platz 1“ (Beige, Weinrot/Ocker, Serifen, dicker Rahmen).

## 4. Prüfung (Pflicht vor Platz 1)
- Automatisch: Hintergrund im erlaubten Bereich (Weiß/kühles Grau), keine verbotene Farbfamilie als Akzent, keine Serifen-Titel.
- Blindtest durch Claude-Unter-Agent UND Astra mit dem Cal-AI-Bezug: (a) „Wirkt das leicht, modern und hochwertig wie eine aktuelle Spitzen-App?“ (b) „Sieht das aus
  wie von einem menschlichen Design-Studio gemacht – oder wie KI-/Claude-/ChatGPT-Standard?“ (c) „Ähnelt es einer unserer anderen Apps?“ Nur ja / menschlich / nein besteht.

## 5. Umsetzung
- ALLE Apps (und Milchglas) überarbeiten ihr Design jetzt nach diesem Standard: Grundstil, alle Bildschirme, Logo-Farben. Claude und Astra entwerfen beide, Abstimmung
  bis 3 Runden, Platz 1 wird ohne Rückfrage eingebaut. Funktionen und Abläufe bleiben. Vorrang: Stau-Stufe 2 (vor Verfeinerung).
- Ergebnis je App als neue Entwurfs-Frage zum Ansehen (fragen/<id>-entwuerfe-v2.json, vorab freigegeben).

## Bewegung und feine Details (Checkliste, 30.12.2026)

Quelle: Auswertung der Videos des Inhabers. Er wünscht die Übernahme (30.12.2026, 18:09 UTC). Bestehendes Design bleibt; hier geht es nur um Rückmeldung und Sorgfalt.

- **Knopfdruck:** Jeder Hauptknopf reagiert sofort sichtbar (leicht kleiner oder dunkler) und leise spürbar.
- **Reiter:** Die Markierung gleitet zum neuen Reiter, sie springt nicht.
- **Zahlen:** Ändert sich eine wichtige Zahl durch den Nutzer, läuft sie zum neuen Wert (`contentTransition(.numericText())`). Nie beim ersten Anzeigen künstlich hochzählen, wenn man die Zahl sofort braucht.
- **Karten:** Was sich öffnet, öffnet sich an seiner Stelle. Kein Sprung, kein Verschieben der Seite unter dem Finger.
- **Listen:** Hinzufügen, Löschen und Sortieren sind animiert, damit man sieht, wohin etwas geht.
- **Rückgängig:** Nach dem Löschen lieber einige Sekunden „Rückgängig“ als eine Rückfrage. Bei großen oder endgültigen Löschungen bleibt die Rückfrage.
- **Unterbrechbar:** Keine Bewegung sperrt die Bedienung; höchstens etwa 0,3 Sekunden.
- **„Bewegung reduzieren“** wird immer beachtet (dann nur sanftes Überblenden).
- **Radius:** Innerer Radius = äußerer Radius minus Abstand.
- Nicht übernehmen: magnetische Knöpfe, Lichtkegel, Effekte beim Darüberfahren (nur für Webseiten), Glücksrad, Zeitdruck.

## Einstieg und Bezahlseite (30.12.2026, gleiche Quelle)

- Nach dem Ziel fragen; nur Fragen, deren Antwort das erste Ergebnis sichtbar ändert. Keine Geschlechtsfrage ohne Grund, keine künstliche Länge.
- So schnell wie möglich zum ersten eigenen Ergebnis.
- Wo es stimmt, die Hilfe im Ernstfall betonen (Frist, Verlust, Beleg), nur mit vorhandenen Funktionen.

## Belastungsprüfung (feste Prüfliste, 30.12.2026; zuerst die zehn wichtigsten Apps)

Je App am Simulator durchgehen, Ergebnis in ABLAUF.md. Abgestürzt, abgeschnitten, leer ohne Erklärung oder Eingaben verloren = Fehler, erst beheben, dann hochladen.

1. **Eingaben:** leere Felder, nur Leerzeichen, Emoji, sehr langer Text, zwei schnelle Tipps auf jeden Hauptknopf (nichts doppelt).
2. **Anzeige:** größte Schrift, Dunkelmodus, Querlage, Arabisch (von rechts nach links), langes Deutsch auf dem kleinsten iPhone.
3. **Netz:** Flugmodus während einer KI-Anfrage, sehr langsames Netz. Foto und Eingaben bleiben erhalten, „Erneut versuchen“ geht.
4. **Berechtigungen:** jede einzeln ablehnen (Kamera, Fotos, Mitteilungen, Ort, Mikrofon). Die App sagt, was dann fehlt und wie es ohne geht.
5. **Abbrechen:** Einführung mittendrin beenden, beim Bezahlen zurückgehen, App während der Auswertung schließen.
6. **Zeit:** andere Zeitzone, 24- und 12-Stunden-Anzeige, Monats- und Jahreswechsel, Zeitumstellung.
7. **Kleinstes iPhone (375 x 667):** Haupttaste auf Einstieg und Bezahlseite ohne Rollen sichtbar, beide Tarife erkennbar, nichts hinter der Uhr. Dasselbe mit größter Schrift: Überschrift ganz lesbar.
8. **Fremder Kalender (Region Saudi-Arabien):** Datum, Jahr, Berichte und Rechnungen bleiben gregorianisch (`Calendar.current` und Datumsanzeigen ohne Kalenderangabe sind dort islamisch). Vorbild: Pulsbuch `L10n.swift`, JagdKarte.
9. **Eigene Blätter** in halber Höhe mit deckendem Hintergrund (`presentationBackground`), sonst scheinen dunkle Knöpfe durch. Kurzes Datum nie ans Satzende (deutsch „27.12.“ plus Punkt).
10. **Neuanfang:** alle Daten löschen, App löschen und neu laden, Sicherung einlesen, Käufe wiederherstellen.

Bezahlseite dazu: Jahresabo vorausgewählt, Ablauf „heute, Erinnerung, Abbuchung“ sichtbar, Preis und „jederzeit kündbar“ beim Knopf, Schließen immer möglich. Keine erfundenen Bewertungen, keine Angebote beim Weggehen. Tage der Probezeit kommen vom Apple-Produkt, nie fest im Text.

Geräte: Alle Apps sind nur für das iPhone freigegeben (geprüft 30.12.2026); das bleibt zum Start so.

## Von Anfang an richtig (Lehren vom 30.12.2026, gilt für alle künftigen Apps)

- Speichern meldet jeden Fehler und lässt die Eingabe stehen. Löschen hat „Rückgängig“. Angefangene Eingaben gehen beim Wegwischen nicht verloren. Doppeltipp legt nichts doppelt an.
- „Käufe wiederherstellen“ unterscheidet: gefunden, nicht gefunden, abgebrochen, kein Netz.
- Kleines iPhone: Weiter-Taste, beide Tarife und Kauftaste sind in normaler und in größter Schrift ohne Rollen sichtbar.
- Seitenwechsel auf Unterseiten nur über den Pfad (`navigationDestination(for:)`), sonst kann die Seite weiß bleiben.
- Großes Motiv nur, wenn es selbst die Antwort gibt, und nie auf Kosten von Angaben oder Bedienung.

## Vor der Veröffentlichung je App prüfen

Rechtliche Angaben, Datenschutzseite und Etikett, Bildrechte (`BILDNACHWEISE.md`), Barrierefreiheit (Vorlesefunktion, größte Schrift, Kontrast), keine Schlüssel im Code, KI-Dienst mit Tagesgrenze veröffentlicht. Veröffentlicht wird erst mit dem Ja des Inhabers.
