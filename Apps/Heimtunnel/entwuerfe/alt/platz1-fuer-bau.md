# Platz 1 für den Bau – Heimtunnel (Fassung 2, 14.12.2026; nach Astra-Abstimmung ggf. anpassen)

Alles Aussehen nur über zentrale Stil-Werte (Theme), damit Grundstil oder Bildschirm-Variante ohne Umbau wechseln können (17:00 Nr. 1, 18:15 A).
Vorlage je Bildschirm: `bilder/<Bildschirm>-2.jpg`, HTML in `quellen/bildschirme.json` (Variante 2). Andere Stile: `quellen/stile.json`.

## Grundstil „Statuslampen“ (Hauptstil)

| Wert | Hell (Standard) | Verwendung |
|---|---|---|
| bg | `#DDE0E3` Gehäusegrau | Hintergrund |
| fg / line / ac | `#16181A` Gehäuseschwarz | Text, Rahmen, Wippschalter-Fläche, Tasten, Leitungen (13,4:1 auf bg) |
| on-ac | `#F2F4F5` | Schrift auf Schwarz |
| mute | `#4A5056` | Nebentext (6,2:1 auf bg) |
| card | `#ECEEF0` | Anzeige-Feld, „aus“-Hälfte des Wippschalters, Fahrkarte |
| hair | `#B4BAC0` | Trennlinien, Tunnel-aus-Strecke |
| ok (Leuchte grün) | `#1E9E4A` | bereit / geschützt / aktiver Reiter – nur als Punkt, nie als Text |
| ac2 (Leuchte bernstein) | `#F29100` | vermutet / läuft gerade – nur als Punkt |
| warn (Leuchte rot) | `#B3241D` | ungeschützt / nicht erreichbar – Punkt, Rahmen, kurzer Text (5,0:1 auf bg) |
| Dunkelmodus (Vorschlag) | bg `#17191B`, fg `#E9ECEE`, card `#232629`, mute `#A3AAB1`, hair `#3A3F44`, ac `#E9ECEE`, on-ac `#17191B`, Leuchten gleich, warn `#FF5A4E` | gleiche Rollen |

Schriften (Google Fonts, OFL, als Dateien einbinden):
- Titel: **Bai Jamjuree** 600/700 – Ort/Bildschirmtitel 22–26 pt (bewusst nicht riesig), Wippschalter 20 pt, Preis 52 pt, Frage im Einrichten 23 pt.
- Text: **Geologica** 400/500/700 – Fließtext 15–17 pt, Nebentext 12–13 pt.
- Zahlen/Herkunft: **Sometype Mono** 400/600 – Zählwerk „11/12“ 64 pt, Uhrzeiten, Herkunfts-Etiketten („gemessen“, „vermutet“) 11 pt mit 1-pt-Rahmen.
- Keine Versalien-Dachzeilen; Rangordnung je Bildschirm verschieden (siehe unten).

Formen: Ecken 4 pt (Etiketten 2–3 pt); Rahmen 2 pt; Leuchte Ø 12 pt; Strecken-Leitung 4 pt, gestrichelt 3/9 für ungeschützt; Stationen als 24-pt-Quadrate
mit 3-pt-Rahmen (Zuhause gefüllt schwarz mit grüner Leuchte); **Wippschalter** 72 pt hoch: links 74 pt „aus“ (card), rechts Schwarz mit Titel + Ziel;
**Taste** (Einrichten) 2-pt-Rahmen, Unterkante 6 pt; **Schiebeschalter** 58×30 pt eckig, an = schwarzer Schieber rechts + grüne Leuchte links.
Keine Schatten, Verläufe, Karten-Stapel, Symbole im Kreis.

Menüleiste: **Unterwegs · Zuhause · Tagebuch · Ich**, eigene Linien-Symbole (Weg mit zwei Punkten, Haus mit Schlüsselstrich, Heft, Person), 2-pt-Strich,
Name 11 pt darunter; aktiver Reiter fett + grüne Leuchte (8 pt) darüber. Höhe 84 pt.

## Bildschirme (Platz 1 = Variante 2)

1. **Unterwegs (Start)** – Kopfzeile: WLAN-/Ortsname 22 pt + Uhrzeit rechts. Anzeige-Feld (card, 1-pt-Rahmen) mit Strecke iPhone · Café-WLAN · Zuhause
   (Abschnitt 1 rot gestrichelt „ungeschützt“, Abschnitt 2 grau „Tunnel aus“; verbunden: beide schwarz durchgezogen, Beschriftung „Tunnel an“).
   Satz mit Leuchte („Hier geht Ihr Verkehr gerade offen durchs Café.“). Drei Prüf-Leuchten-Zeilen mit Herkunfts-Etikett:
   rot „Offenes WLAN, kein Kennwort“ [von iOS] · bernstein „Anmeldeseite: vermutlich keine“ [vermutet] · grün „Zuhause gefunden: Wien 7.“ [Adresse ok].
   Zeile „Ziel FRITZ!Box 7590 · Wien 7. ändern“, Wippschalter „aus | Nach Hause tunneln – Ziel: FRITZ!Box Wien 7.“ (1 Tipp).
2. **WLAN-Prüfung** – Name 26 pt + „2,4 GHz · geprüft um 14:32“. Gerahmtes Protokoll (2 pt) mit Kopf „Prüfpunkt und Befund | Aussage“, 5 Zeilen:
   Kennwort/Sicherheitsart (gemessen, `NEHotspotNetwork.securityType`), Anmeldeseite (vermutet), Zuhause (Name auflösbar → gemessen),
   Ob jemand mitliest (nicht prüfbar), Schon hier gewesen (Tagebuch). Urteil als rot gerahmtes Feld über dem Wippschalter; „Als vertraut merken“ nur für eigene WLANs.
3. **Meine Zuhause** – Titel 24 pt + „3 Ziele“. Netzplan: senkrechte Leitung ab „Dieses iPhone“, je Ziel Abzweig mit Name 19 pt (+ Etikett STANDARD),
   Leuchte + Zustand + Router + Verfahren, „Im Heimnetz: …“, rechts Knopf „Verbinden“ (bzw. „Prüfen“ bei rot). Ende: gestrichelter Abzweig „+ Zuhause hinzufügen“.
4. **Einrichten** – (Schritt 0 aus Einrichten-3: „Welcher Router?“). Leuchtenreihe oben mit 4 Feldern (Box öffnen ✓ grün · Zugang anlegen bernstein, hervorgehoben ·
   QR scannen · Probe). Frage 23 pt, Satz mit **fritz.box**, Menüweg als Tasten „Internet › Freigaben › VPN (WireGuard) › Verbindung hinzufügen › Einzelgerät“,
   schwarzer Kamera-Sucher mit bernsteinfarbenen Ecken, Ausweg „IPSec-Daten eintippen“, Taste „Code steht da – scannen“.
5. **Tagebuch** – Zählwerk „11/12“ (Mono 64 pt) + „fremde WLANs diese Woche geschützt“. Gerahmtes Feld mit 7 Tagesbändern (0–24 Uhr; Tunnel an = schwarzer Balken,
   fremdes WLAN ohne Tunnel = rot gestrichelt) + Legende. Heute als Zeilen: Uhrzeit (Mono) · Ort · Art · Dauer (keine Datenmengen). Fuß: „Nur auf diesem iPhone“ · „Als Tabelle teilen“.
6. **Ich** – Titel 24 pt. „Von selbst“: Sätze mit Schiebeschaltern (fremde WLANs an, Mobilfunk aus). „Vertraute WLANs – hier kein Tunnel“: gerahmte Etiketten + „+ hinzufügen“.
   Zeilen „Sprache – Wie das iPhone (Deutsch) ›“ (Liste mit 8 Sprachen dahinter, sofort wirksam) und „Heimtunnel Plus – gekauft am … ›“.
   Gerahmter Satz „Bei uns gespeichert: nichts. Kein Konto. Zugangsdaten im Schlüsselbund dieses iPhones …“ + Datenblatt.
7. **Bezahlseite** – Titel 24 pt „Heimtunnel Plus: einmal zahlen, kein Abo.“ Fahrkarte (card, 2-pt-Rahmen, gestrichelte Abrisslinie mit zwei Kerben):
   Preis 52 pt (aus StoreKit, lokalisiert) + „einmal – keine Verlängerung, keine Probezeit“; Spalten „Bleibt gratis“ | „Plus gibt dazu“.
   Zeilen „Server-Abo 0 € – Ihr Router ist der Server“, „Konto keins“, „Wer sieht Ihren Verkehr? nur Ihr eigener Router“.
   Knöpfe: „Für 9,99 € kaufen“ (schwarz, volle Breite), darunter gleich groß „Gratis weiter“ und „Kauf wiederherstellen“.

## Offen für den Bau
- Familienfreigabe / Kauf auch auf iPad erst behaupten, wenn in App Store Connect eingestellt.
- Sicherheitsart des WLANs nur mit Ortungs-Erlaubnis bzw. Hotspot-Berechtigung lesbar; ohne sie Zeile „nicht prüfbar (Erlaubnis fehlt)“.
- OFL-Lizenztexte der drei Schriften mitliefern.
