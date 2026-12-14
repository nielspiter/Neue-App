# Soll-Konzept: Monatsrest (Projekt „haushaltsbuch“)

Stand 14.12.2026 · Grundlage: `Apps/Monatsrest/LEITBILD.md` (Leitbild Finanzguru für Aufbau und Übersicht, Money Manager für die Hand-Eingabe),
Branchenreport 4.12. (Kategorie „Haushaltsbuch & Budget“). Regel Leitbild-Verfahren Schritt 3: Funktionen und Menüführung des Leitbilds in den
Kernfunktionen; eigenes Aussehen, eigener Name, eigene Texte. Bankanbindung gibt es nicht (Lizenz und Geld; nur mit Ja des Inhabers).

## 1. Ein Satz
Kassenbon fotografieren oder Betrag tippen – Monatsrest ordnet ein und zeigt jeden Tag, wie viel vom Monat noch übrig ist und wie viel pro Tag
bleibt; Fixkosten und Verträge stehen schon drin. Kein Bankzugang, kein Konto, alles auf dem iPhone.

## 2. Menüleiste (Leitbild Finanzguru: Übersicht · Verträge · Analysen · Versicherungen · Mehr; Money Manager: Trans. · Stats · Accounts · More + schwebendes Plus; hier eigene Reihenfolge, Erfassen in der Mitte)
| Platz | Monatsrest | Leitbild (Finanzguru) | Inhalt |
| --- | --- | --- | --- |
| 1 | **Monat** (Start) | Übersicht/Dashboard | Monatsrest als große Zahl, „pro Tag noch“, Tagesstreifen des Monats, nächste Fixkosten, letzte Buchungen |
| 2 | **Buchungen** | Umsätze | Liste nach Tag, Suche, Filter Kategorie/Topf, Bearbeiten, Bon-Foto im Detail (nur lokal) |
| Mitte | **＋** | (bei Finanzguru keine Eingabe, bei Money Manager Plus) | Bon fotografieren · Ausgabe tippen · Einnahme tippen |
| 3 | **Töpfe** | Analysen (Budgets nur mit Plus) | Töpfe je Kategorie mit Stand, Monatsvergleich, Kategorien-Auswertung |
| 4 | **Fix** | Verträge | Fixkosten und Verträge von Hand: Betrag, Rhythmus, nächster Termin, Kündigungsfrist, Jahressumme |
| – | Profil (oben rechts) | Mehr/Profil | Monatsbeginn (z. B. Gehaltstag), Währung, Sprache, Sicherung/Export CSV, Abo, Datenschutz, Hilfe |

## 3. Kernabläufe (Tipps: Leitbild → Monatsrest)
| Ablauf | Leitbild | Monatsrest (Ziel) |
| --- | --- | --- |
| Ausgabe von Hand | Money Manager 5–6 (Plus, Betrag, Kategorie, Konto, Speichern) | 3 (＋, Betrag, Kategorie-Tipp speichert sofort; Datum heute, letzte Kategorie oben) |
| Kassenbon | (keiner der Führer mit Bon-KI) | 3 (＋ → Bon, Auslösen, „Stimmt“) – Summe, Geschäft, Kategorie vorausgefüllt, „bitte prüfen“ |
| Monatsstand ansehen | 1 (Start) | 0 (Start zeigt Monatsrest und pro Tag) |
| Topf (Budget) setzen | 4–5 | 3 (Töpfe → Topf → Betrag) |
| Fixkosten eintragen | Finanzguru automatisch aus Bank | 4 (Fix → ＋ → Betrag/Rhythmus/Tag → fertig), Vorschläge häufiger Verträge (Miete, Strom, Handy, Streaming) |
| Export | 4–6 | 3 (Profil → Export → Teilen) |

## 4. Übernommen / weggelassen / eigener Nutzen
- **Übernommen (Ablauf):** Monatsübersicht mit Einnahmen/Ausgaben, Kategorien mit Auswertung, Budgets je Kategorie, Vertragsliste mit
  Rhythmus und Kündigungsfrist, Prognose „Was bleibt am Monatsende“ (Finanzguru: Kontostandsprognose), schnelle Plus-Eingabe (Money Manager),
  Monatsbeginn frei wählbar, CSV-Export.
- **Weggelassen:** Bankanbindung, Konto/Anmeldung, Web, Kündigungsdienst, Versicherungs-/Kredit-Vermittlung (Finanzguru-Geschäftsmodell),
  Werbung; keine Bilder, Farben, Texte oder Namen der Leitbilder.
- **Eigener Nutzen (Apple 4.3):** Kassenbon-Foto mit KI (Summe, Geschäft, Kategorie, auf Wunsch Posten) ohne Bankzugang; die Kernzahl
  „Monatsrest“ und „pro Tag noch“ statt Kontostand; Tagesstreifen statt Kreisdiagramm; Fixkosten sind vorab vom Rest abgezogen;
  rein lokal ohne Konto, Familie/Paar teilt höchstens per Export. Nische: Menschen, die ihr Bankkonto keiner App geben wollen.

## 5. Erster Stand (Testversion 1)
Monat, Buchungen, ＋ (Hand + Bon-Foto mit Proxy-Rezept `receipt`), Töpfe, Fix, Profil mit Monatsbeginn/Währung/Sprache/Export,
Ersteinrichtung (Monatsbeginn, Einkommen grob, 2–3 Fixkosten), ehrliche Bezahlseite, 8 Sprachen. Später: Haushalt teilen per Datei,
Widget „pro Tag noch“, wiederkehrende Einnahmen, Sparziele.

## 6. Aufbau-Variante (`docs/VARIANTEN.md`)
Eigene Menüleiste wie Wegbuch (eigener Stil, Leiste unten mit ＋ in der Mitte), Kern-Bausteine für Bezahlseite, Profil-Unterseiten,
Kamera (ScanFlow mit einem Foto). Zeile für `docs/VARIANTEN.md` meldet der App-Chat an die Steuerung.

## 7. Preis (Vorschlag, Geld entscheidet der Inhaber)
Jahr 29,99 €, Monat 3,99 €, 7 Tage gratis, kein Wochenabo. Gratis: Hand-Eingabe unbegrenzt, Monat, Buchungen, 3 Töpfe, 10 Bon-Fotos im Monat.
Premium: unbegrenzt Bon-Fotos, beliebig viele Töpfe, Fix-Erinnerungen an Kündigungsfristen, Export, Posten-Ansicht.

## 8. Design-Regeln 14.12.2026 (SOLL.md Nachträge 15:40–18:35)
- **Kein KI-Look** (Nachtrag 18:15 B, feste Anforderung): keine gleich runden Karten mit weichem Schatten, kein 2×2-Kachelraster, keine Symbole
  im farbigen Kreis, keine Begrüßung als Kopf, kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji- oder Funkel-Symbole,
  keine Creme-Grün-Welt, keine zentrierten Standard-Leerzustände. Pflicht: bewusste Ungleichheit, mind. 3 Schriftstufen, eigene Symbole,
  Diagramme aus der Sache (Kassenbon-Streifen, Tagesstreifen, Topf-Füllstand, Kalender der Fixkosten), echte Beispielinhalte (REWE-ähnliche
  Bons ohne fremde Marken: „Markt am Eck“, „Bäckerei Kranz“), Tonfall: nüchtern, freundlich, nie belehrend.
- **Eigenständig** (15:40–17:30): 5 eigene Grundstile mit eigenem Schriftpaar (Stilregister), je Bildschirm 5 Varianten inkl. Marktführer-Nachzeichnung
  (Finanzguru); Platz 1 nur mit ≥ 4/6 sichtbaren und ≥ 3/6 Aufbau-Unterschieden, 2 Markenzeichen auf dem Start (Monatsrest-Zahl mit „pro Tag noch“,
  Tagesstreifen), Bewertung A25 B20 C15 D10 E20 F10.
- **Design-Team Claude + Astra** (17:45/18:15/18:35): Astra entwirft unabhängig mit, gemeinsame Bewertung, bis zu 3 Runden; Platz 1 wird ohne
  Rückfrage gebaut. Alle anderen Entwürfe bleiben in `entwuerfe/` und sind über zentrale Stil-Werte austauschbar.

## 9. Schutz und Ehrlichkeit
Keine Finanz- oder Anlageberatung, keine Schuldnerberatung; bei sehr negativem Monatsrest ruhiger Hinweis auf kostenlose Schuldnerberatung
(Verbraucherzentrale) ohne Druck. KI-Bonlesung ist eine Schätzung („bitte prüfen“), nie automatisch gebucht ohne Bestätigung.

## Grundstil leicht und modern (Inhaber 14.12.2026 22:55/23:00, bindend)
Hell und luftig wie eine aktuelle Spitzen-App (Stil-Vorbild Cal AI, nicht kopieren): reines Weiß oder kühles Hellgrau, moderne Grotesk, große leichte Zahlen,
feine Linien oder dezente Schatten, sanft gerundete Flächen, wenige Akzente. Verboten: schwere Bänder/Rahmen, harte Kanten als Grundmotiv, Papier-/Stempel-/
Formular-Optik (der bisherige Stil „Überweisungsträger“ fällt deshalb weg), Folien-Optik, Beige/Creme/Papyrus, Buch-Serifen. Sperrkriterium in E: wirkt ein
Entwurf schwer oder altbacken, kann er nicht Platz 1 werden (Blindprüfung Claude-Unter-Agent + Astra).
