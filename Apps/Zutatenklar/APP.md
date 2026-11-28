# Zutatenklar

**Zweck:** Zutatenliste einer Packung fotografieren und für jede Zutat sehen, ob sie zur eigenen Ernährung
(halal, koscher, vegetarisch, vegan) passt, fraglich ist oder nicht passt, mit Grund und einer fertigen Frage an den
Hersteller, wenn die Herkunft unklar ist.

**Zielgruppe:** Menschen, die halal, koscher, vegetarisch oder vegan einkaufen, auch auf Reisen und bei Importware
(kein Barcode nötig).

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Zutatenklar` / „Zutatenklar“ |
| Bundle-ID | `com.nielspiter.zutatenklar` |
| Proxy-ID | `halal` (`proxy/src/recipes/halal.ts`) |
| Abos | `zutatenklar.premium.yearly` (Vorschlag 19,99 €, 7 Tage gratis), `zutatenklar.premium.monthly` (2,99 €). **Kein Wochenabo.** |
| Gratis | 10 Prüfungen; Lexikon, Hersteller-Fragen und Regal immer frei |
| Aufbau | Menü klassisch, Fragebogen mit Abschnitten, Kacheln, Titel links, Fragen → Prüfprofil → App, Bezahlseite „Zeitleiste“, Analyse als Liste zum Abhaken, kein Kamerarahmen, Fahrplan als Punkte-Leiste, Karten mit Schatten, Knöpfe abgerundet mit Verlauf, Hintergrund schlicht, Schrift mit Serifen/halbfett |
| Farben | Tintenblau `#243B5A`, Bernstein `#D99A2B` |

## So funktioniert es
- Die KI **liest nur**: Text der Zutatenliste, jede Zutat einzeln, E-Nummer, Herkunft (wenn sie draufsteht), Alkohol,
  Siegel, „kann Spuren enthalten“, Lesbarkeit.
- Das **Urteil rechnet die App selbst** auf dem iPhone mit ihrer Zutaten-Tabelle (`Resources/Lexicon.json`, 97
  Einträge, erzeugt mit `tools/make_lexicon.py`) und dem Profil. Gleicher Text ergibt immer dasselbe Ergebnis.
- Das **Profil wird nie verschickt** (die Ernährungsweise verrät die Religion). Der Proxy bekommt nur das Foto, die
  Sprache und das Land.

## Eigener Nutzen
- Je Ernährungsweise eine Stufe: „Keine fragliche Zutat gefunden“ / „Fraglich“ / „Passt nicht“. Nie „ist halal“.
- Je auffälliger Zutat: Stufe je Profil, Grund („Weil …“), woher die Einstufung stammt (Tabelle, Packung, eigene
  Angabe, KI-Vermutung) und „wird unterschiedlich gesehen“ bei strittigen Zutaten.
- Strenge einstellbar (übliche Auslegung / streng), z. B. Alkohol als Trägerstoff im Aroma, Karmin, Schellack,
  Meeresfrüchte.
- Fertige Frage an den Hersteller (kopieren, teilen), Erinnerung nach einer Woche, Antwort eintragen („Ich weiß
  mehr“) und sofort neu abgleichen.
- Gelesener Text mit farbig markierten Zutaten zum Vergleich mit der Packung; Text berichtigen und neu prüfen.
- E-Nummern- und Zutaten-Lexikon ohne Netz und ohne Abo, mit Stand und Quelle; Schnellsuche auf dem Start.
- Regal: Verlauf aller Prüfungen, gemerkte Produkte, „Warten auf Antwort“.
- Koscher: erkennt nur unpassende Zutaten (und Fleisch mit Milch), sagt immer, dass nur ein Siegel koscher belegt.
- Siegel auf der Packung werden als „Siegel gesehen, nicht von uns geprüft“ genannt und ändern die Stufe nicht.
- Unvollständig lesbare Liste: höchstens „fraglich“, mit Bitte um neues Foto.

## Besonderheiten
- Kein Mindestalter, keine Gesundheits-Hinweise nötig. Kein religiöses Urteil (Text auf jedem Ergebnis).
- Neutrale Gestaltung für alle vier Profile (keine religiösen Symbole, keine Klischee-Farben).
- Quelle der Tabelle: Namen und Nummern nach EU-Zusatzstoffliste (VO (EG) 1333/2008); Herkunft und Einstufung von
  Zutatenklar nach allgemeinem Fachwissen zusammengestellt, ohne Gewähr. Vor dem Einreichen von einer fachkundigen
  Person gegenlesen lassen (siehe SOLL.md).

## Offene Punkte
- Name im App Store und Marke prüfen (Niels).
- Name und Anschrift in `docs/zutatenklar/privacy.html` und Support-Adresse in `support.html` eintragen (Niels).

## Wünsche an den Kern
- **Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (Messlatte A21).** Bis dahin steht der ehrliche
  Datenschutz-Satz auf der Prüfprofil-Seite und als Tipp vor der Kamera.
- **Tägliche Gratis-Prüfungen** statt einer festen Zahl (Bauvorgabe V4). Bis dahin 10 Gratis-Prüfungen.
- Später weitere Sprachen (Türkisch, Arabisch, Indonesisch); Arabisch braucht Schreibrichtung von rechts nach links.
