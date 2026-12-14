# Platz 1 für den Bau – Heimtunnel (Stand 14.12.2026, Runde 0; nach Astra-Abstimmung ggf. anpassen)

Alles Aussehen nur über zentrale Stil-Werte (Theme), damit Grundstil oder Bildschirm-Variante ohne Umbau wechseln können (17:00 Nr. 1, 18:15 A).
Vorlage je Bildschirm: `bilder/<Bildschirm>-2.jpg`, HTML in `quellen/bildschirme.json` (Variante 2). Andere Stile: `quellen/stile.json`.

## Grundstil „Liniennetz“ (Empfehlung)

| Wert | Hell (Standard) | Verwendung |
|---|---|---|
| bg | `#FFFFFF` | Hintergrund, keine Karten |
| fg / line | `#16131A` | Text, Linien, Haltestellen-Ring, Menüleisten-Linie |
| mute | `#5F5A68` | Nebentext, Etiketten (Kontrast 6,7:1 auf Weiß) |
| ac (Linienviolett) | `#7A2E9E` | geschützte Strecke, Hauptknopf, aktive Haltestelle (Weiß darauf 7,7:1) |
| on-ac | `#FFFFFF` | Schrift auf Violett |
| ac2 (Umstieg-Orange) | `#F59B00` | nur Unterstreichung des Urteils / Hinweis, nie Text auf Weiß |
| warn | `#D2361E` | „ungeschützt“, „nicht erreichbar“, gestrichelte Strecke (4,9:1 auf Weiß) |
| card | `#F3F1F6` | QR-Sucherfläche, sehr sparsam |
| hair | `#D8D4DE` | Haarlinien zwischen Zeilen, Tunnel-aus-Strecke |
| Dunkelmodus (Vorschlag) | bg `#121015`, fg `#F2EEF5`, mute `#A9A2B3`, ac `#B57AD6`, warn `#FF6A4D`, hair `#34303A` | gleiche Rollen |

Schriften (Google Fonts, OFL, als Dateien in die App einbinden):
- Titel: **Funnel Display** 700/800 – Ortsname Start 36 pt, Bildschirmtitel 28–32 pt, Knopf 21 pt, Preis 54 pt.
- Text: **Funnel Sans** 400/500/700 – Fließtext 15–17 pt, Etiketten 11 pt Versalien +12 % Laufweite (bei langen Sprachen ohne Versalien).
- Werte: **Fragment Mono** 400 – Zeiten, Antwortzeit (32 ms), Router-Typ.
- Rangordnung: ≥ 3 Stufen je Bildschirm (Titel 28–36 / Text 15–17 / Etikett 11–13). Dynamic Type: alle Größen relativ (`.relativeTo`).

Formen: Ecken 6 pt (Knopf, Etiketten-Rahmen 3 pt); Strecken- und Menüleisten-Linie 6 pt dick, runde Enden; Haltestelle Ø 22 pt mit 4-pt-Ring;
aktive Haltestelle gefüllt Violett + 4 pt Weißabstand + 2 pt Violett-Ring; gestrichelte Strecke 2/12 pt; Trennlinien 1 pt `hair`, Abschnittslinie 2 pt `fg`.
Keine Schatten, keine Verläufe, keine Karten, keine Symbole im Kreis.

Menüleiste (eigene Leiste, Kern `TabShell` nur über Theme/Variante): vier Haltestellen auf einer Linie – **Strecke · Zuhause · Tagebuch · Ich**,
Name unter der Haltestelle 12 pt; Höhe 84 pt inkl. Home-Balken.

## Bildschirme (Platz 1 = Variante 2)

1. **Start „Strecke“** – Kopf: Etikett „UNTERWEGS · Ort, Uhrzeit“, WLAN-Name als großer Titel, ein Satz Zustand („… ist gerade ungeschützt“).
   Darunter die Strecke (3 Halte: Dieses iPhone · WLAN · Zuhause; Abschnitt 1 gestrichelt `warn` = ungeschützt bzw. durchgezogen `ac` = Tunnel;
   Abschnitt 2 Haarlinie = Tunnel aus). Dann „WLAN-Zeugnis“ (2-pt-Linie oben, 3 Zeilen: Frage links 13 pt, Antwort fett + Satz rechts),
   Zeile „Auto-Schutz an: …“, Zeile „Ziel: FRITZ!Box 7590 · Wien 7. – ändern“, unten breiter Knopf „Nach Hause tunneln“ (64 pt, 1 Tipp).
   Verbunden: Strecke durchgezogen violett, Knopf „Tunnel trennen“ (Umriss). Hotel-Fall (aus WLAN-5): Knopf „Anmeldeseite öffnen“, danach Tunnel von selbst.
2. **WLAN-Prüfung** – Etikett „WLAN-ZEUGNIS · geprüft 14:32“, Name + Band/Signal, Urteil als Satz 32 pt mit Orange-Unterstreichung
   („Nur mit Tunnel benutzen.“ / „Sicher – Tunnel nicht nötig.“). Vier Zeilen mit 6-pt-Farbstrich links (rot = schlecht, violett = gut, grau = Info):
   Verschlüsselung, Anmeldeseite, Zuhause erreichbar, Schon einmal hier. Unten „Als vertraut merken?“ (nur für eigene WLANs) und Hauptknopf.
3. **Meine Zuhause** – Titel + „3 Ziele“; Netzplan: senkrechte Linie vom Punkt „Dieses iPhone“, je Zuhause ein Abzweig mit Ring (violett bereit,
   rot nicht erreichbar), Name 21 pt, Router · Verfahren · Antwortzeit in Mono, „Im Heimnetz: …“, Etikett STANDARD; Ende gestrichelter Abzweig
   „+ Zuhause hinzufügen“. Antippen = verbinden, Wischen = bearbeiten.
4. **Einrichten** – (Schritt 0 aus Einrichten-3: „Welcher Router?“) dann Haltestellen-Leiste senkrecht mit 4 Halten (fritz.box öffnen · WireGuard-Zugang
   anlegen · QR-Code scannen · Probe-Verbindung), aktueller Halt mit Menüweg als Kästchen „Internet › Freigaben › VPN (WireGuard) › Verbindung hinzufügen“,
   Kamera-Sucher (Fläche `card`, Ecken violett), Ausweg „Kein QR-Code? IPSec-Daten eintippen“, Knopf „QR-Code scannen“. Danach iOS-Abfrage (systemseitig).
5. **Tagebuch** – Etikett Woche, Satz „Diese Woche 11 von 12 fremden WLANs geschützt.“ (Zahl violett), 7 Tagesbänder (0–24 Uhr, Haarlinie,
   geschützte Zeiten 6-pt-violett, ungeschützte Abschnitte rot gestrichelt), Achse 0/6/12/18/24; darunter „Heute“ als Fahrtenbuch-Zeilen
   (Zeit in Mono · Ort fett · Art · Datenmenge). Fuß: „Nur auf diesem iPhone gespeichert“ · „Als Tabelle teilen“ (CSV).
6. **Ich (Profil)** – Abschnitte mit 2-pt-Linie: Auto-Schutz als ganze Sätze mit Linien-Schalter (Linie + Haltestelle, an = violett rechts);
   Vertraute WLANs als umrandete Etiketten + „+ hinzufügen“ (gestrichelt); Sprache „wie das iPhone (Deutsch)“ + 8 Kürzel-Felder (aktiv schwarz gefüllt);
   Heimtunnel Plus (gekauft am … / kaufen); „Kein Konto. Alles bleibt auf diesem iPhone.“ + Datenblatt.
7. **Bezahlseite** – Etikett „HEIMTUNNEL PLUS“, Titel „Ihr Zuhause als Schutz – einmal zahlen.“, Fahrkarte (2-pt-Rahmen, gestrichelte Abrisslinie mit
   zwei Halbkreis-Kerben): links Preis 54 pt „9,99 €“ + „einmal · kein Abo“, rechts „Plus – einmal kaufen, für immer frei“; unten zwei Spalten
   „Bleibt gratis“ (1 Zuhause, Verbinden von Hand, WLAN-Zeugnis) | „Plus gibt dazu“ (Auto-Schutz, mehrere Zuhause, Tagebuch, Widget).
   Drei ehrliche Sätze (keine Probezeit, keine Server von uns, kein Konto), Knopf „Für 9,99 € kaufen“, darunter „Kauf wiederherstellen“ · „Gratis weiter“.
   Preis aus StoreKit (lokalisiert), nie fest im Text.

## Offen für den Bau
- Familienfreigabe / Kauf auch auf iPad: erst nach Einstellung im App Store Connect behaupten.
- Doto/Funnel-Dateien: Lizenz OFL prüfen und `OFL.txt` mitliefern.
