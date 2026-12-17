# Fonotinta – die App in Kürze

Stand 17.12.2026 · Ordner `Apps/Wortlaut` · Zweig `claude/mitschrift-leitbild`

## Was die App kann
- **Gespräche aufnehmen und mitschreiben**, während gesprochen wird: Arzttermin, Besprechung, Vorlesung, Elterngespräch.
- **Alles bleibt auf dem iPhone.** Kein Konto, kein Server. Abgeschrieben wird mit der Spracherkennung des iPhones im Modus „nur auf dem Gerät“.
- **Abschrift zum Nachlesen** mit Zeitmarken, Sprecher-Namen, Markierungen und Abspielen ab jeder Stelle. Absätze lassen sich korrigieren.
- **Zusammenfassung** auf dem iPhone, wo Apple Intelligence verfügbar ist.
- **Suche** über alle Gespräche, Treffer mit Stelle und Zeit.
- **Ordner** (z. B. Gesundheit, Arbeit, Schule).
- **Teilen** als PDF, Text, Untertitel oder Ton.
- **Hinweis zur Zustimmung** vor jeder Aufnahme (auf Wunsch abschaltbar), weil heimliches Aufnehmen strafbar sein kann.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL), umschaltbar in der App; Erkennung in 12 Sprachvarianten.
- **Gratis:** 3 Gespräche pro Woche, beliebig lang. **Fonotinta Plus:** unbegrenzt, mehr Ordner, PDF/Untertitel, Zusammenfassung (Annahme: 4,99 €/Monat oder 29,99 €/Jahr, 7 Tage gratis).

## Bilder
![Start](../../docs/screenshots/Wortlaut-store-de-1-start.jpg) ![Aufnahme](../../docs/screenshots/Wortlaut-store-de-2-aufnahme.jpg) ![Abschrift](../../docs/screenshots/Wortlaut-store-de-3-abschrift.jpg) ![Suche](../../docs/screenshots/Wortlaut-store-de-4-suche.jpg) ![Ich](../../docs/screenshots/Wortlaut-store-de-5-ich.jpg)

Alle 40 App-Store-Fotos (8 Sprachen × 5): `docs/screenshots/Wortlaut-store-*.jpg`.

## Wichtigste Entscheidungen (alle mit Alternativen in [BEGRUENDUNG.md](BEGRUENDUNG.md))
| Frage | Gewählt | Warum, kurz |
|---|---|---|
| Name | Fonotinta | in 8 Sprachen lesbar, Ton + Tinte; Websuche ohne Treffer |
| Logo | Tintentropfen C2 | Wellenzug wird zur Schriftzeile; Einigung Claude + Astra |
| Grundstil | Hellzeile, Akzent Kopiertinte (Lila) | hell und leicht wie Cal AI, Farbe im Stilregister frei |
| Datenweg | nur auf dem iPhone | Hauptunterschied zu Otter, der alles hochlädt |
| Preis | Abo, deutlich unter Otter | keine Serverkosten |
| iCloud-Sicherung | mitsichern | sonst Verlust beim Gerätewechsel |

Entscheidungsweg mit Zeitpunkten: `koordination/entscheidungen/wortlaut.md` (Zweig `cznay1`).

## Stand
- Prüfungen bei GitHub (Bauen + Tests) grün.
- App-Store-Texte in 8 Sprachen, 40 App-Store-Fotos, Datenschutz- und Hilfeseite fertig (Betreiberangaben fehlen).
- **TestFlight:** Die App wird fertig gebaut, der Upload scheitert, weil es den App-Eintrag bei Apple noch nicht gibt. Was Sie dafür tun müssen (ca. 3 Minuten), steht in `koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt „mitschrift“.
