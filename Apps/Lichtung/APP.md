# Lichtung (Arbeitsname, Projekt-id „speicher“)

**Zweck:** Die Foto-Mediathek ehrlich aufräumen, ohne Angst-Warnungen und ohne Wochenabo. Lichtung findet, was wirklich weg kann,
und sagt bei jedem Vorschlag **warum**: abgelaufene Screenshots (Bordkarte von gestern, Konzertticket vom Mai, Paketcode, Einmal-Code),
doppelte und fast gleiche Fotos mit dem besten Bild je Serie (scharf, Augen offen), große Videos. Gelöscht wird immer erst nach
Bestätigung, die Bilder landen 30 Tage in „Zuletzt gelöscht“.

**Zielgruppe:** iPhone-Nutzer (DACH zuerst, dann 8 Sprachen), deren Speicher voll ist oder die ihre Mediathek leid sind, und die
den aggressiven „Cleaner“-Apps mit Wochenabo misstrauen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.lichtung` (Vorschlag) |
| Proxy-ID | formal `lichtung` (vom Kern verlangt), wird nie aufgerufen – alles läuft auf dem iPhone (Bilderkennung von Apple) |
| Leitbild | Cleanup: Speicher-Reiniger (Codeway), Abgleich Swipewipe, Slidebox (`LEITBILD.md`) |
| Abos | `lichtung.premium.yearly` 19,99 €/Jahr (7 Tage gratis), `lichtung.premium.monthly` 2,99 €/Monat; kein Wochenabo (Einmalkauf 34,99 € aus SOLL.md vorerst nicht gebaut) |
| Gratis | Durchsicht und Megabyte-Anzeige unbegrenzt; Löschen bis 150 Bilder/Monat gratis (Annahme) |
| Bereiche | siehe `SOLL.md` |

| Aufbau | Grundstil „Kontaktbogen“ (Entwürfe v1); Start = Entwurf 5 „Nächster Schritt zuerst“ + MB-Maßstab aus Entwurf 2; Ich = Entwurf 5 (ruhig, Bezahlblatt erst an der Gratis-Grenze); übrige Bildschirme Entwurf 2. Kern: `Theme.premium`, Leiste `.dock` mit „Durchgang“ in der Mitte, Bezahlseite `.calm`, Profil `.list` |
| Datenblatt | Nichts wird übertragen. Fotozugriff (voll oder begrenzt). Auf dem iPhone: Bilanz je Monat, Gratis-Zähler, Sprache, Erinnerung |

Stand: 14.12.2026, erste Testversion gebaut (Code). Soll-Konzept: `SOLL.md`.

## Wünsche an den Kern
1. `CoreSettingsView`: Datenschutz-Block zeigt immer Zeilen zur KI-Zustimmung. Für Apps ohne KI im Internet abschaltbar machen
   (Lichtung überschreibt die Texte und nennt „Apple“ als Bilderkennung auf dem Gerät).
2. Eigener Gratis-Zähler: Lichtung zählt Löschungen je Monat (150), nicht Auswertungen. Profil und Bezahlseite sollten einen
   App-eigenen Zähler anzeigen können (jetzt `freeScans: 0` und eigene Zeile im Profil).
3. Kern-Texte nur DE/EN: Bezahlseite und Profil-Blöcke erscheinen in FR/ES/IT/PT/NL/PL englisch.
4. Schriften Geist / Geist Mono (Entwurf) sind nicht eingebunden; `Style.swift` nutzt Systemschrift + Monospace.
