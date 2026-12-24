# LimitBell – Begründung je Seite (Stand 18.12.2026)

Projekt „preisalarme“, Ordner `Apps/Preiswacht` (der Ordner behält den Arbeitsnamen, sichtbar heißt die App **LimitBell**).
Entscheidungsweg mit Datum: `koordination/entscheidungen/preisalarme.md` (Zweig `claude/project-thread-cznay1`).
Bildschirmfotos der gebauten App: `docs/screenshots/Preiswacht-*.jpg` (Simulator, Beispiel-Wachen, deutsch).
Entwürfe und Alternativen: `Apps/Preiswacht/entwuerfe/bilder/` (Claude-Varianten `*-V1..V3`, Marktführer-Nachzeichnung `*-M`, Astra `astra-*`).

Bewertung immer nach der festen Messlatte A–F (A 25 % Eigenständigkeit, B 20 % Klarheit, C 15 % Nutzen, D 10 % Barrierefreiheit,
E 20 % leicht und modern / kein KI-Look, F 10 % Umsetzbarkeit), zwei Bewerter (Claude-Unteragent blind, Astra in drei Runden).

---

## Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) |
|---|---|---|---|
| **Name** | LimitBell | Astra Runde 2 Platz 1 (4,5/5), Claude einverstanden: sagt in allen 8 Sprachen „Grenze + Klingel“ = Wunschpreis-Alarm; Websuche ohne gleichnamige App/Marke. | Lowtag (Claude Runde 1; besser, wenn der Fokus auf „Preisschild“ liegt, „Tag“ heißt aber im Deutschen auch Tag), Prezilo (Astra, frei; besser für romanische Märkte), Preiswacht (nur deutsch – fällt wegen 8 Sprachen). `marke/NAMEN.md` |
| **Logo** | „Schwellenklang“: Glocke über einer Schwellenlinie, Türkis + Gelb | Blind 23/25, Astra 22/25; passt wörtlich zum Namen, kein Standard-Preisschild-Symbol. | A „Kerbe“ (Anhänger mit gelber Kerbe, 19/25 – besser zum Namen Lowtag), B „Treppe“ (zu nah an Keepa-Kurven), F „Glockenmarke“. Bilder: `marke/logo/runde3-uebersicht.png`, `marke/logo/uebersicht.png` |
| **Grundstil** | „Tiefenlot“ mit LimitBell-Türkis `#007C89`, Weiß, kühle Flächen, Schrift Onest, Gelb `#F5C400` nur für den Wunschpreis | Astra und Blindprüfung einig (5 von 6 Bildschirmen); erfüllt DESIGN_STANDARD (weiß, feine Linien, ein frischer Akzent, kein Beige/Grün). Türkis statt Astras Kobalt, weil Blau im Stilregister mehrfach belegt ist und das Logo türkis ist. | Klarwasser (Claude, blind 8,0 – fast gleich, etwas kühler; als Farbsatz leicht umstellbar), Mintkante (7,0 – freundlicher, weniger sachlich), Abendindigo (KI-Look → verworfen). Bilder: `entwuerfe/bilder/stil-*.png` |
| **Bezahlmodell** | Gratis 3 Wachen; Plus 1,99 €/Monat oder 12,99 €/Jahr, 7 Tage Probe | idealo ist gratis (Werbung/Provision) – ein Abo trägt nur mit klarem Mehrwert: unbegrenzte Wachen, Nachkauf-Wache, Hintergrundprüfung. Niedriger Preis, weil Sparer die Zielgruppe sind. | Einmalkauf 19,99 € (besser, falls Abo-Abneigung in Bewertungen auffällt), nur Jahresabo (höherer Umsatz je Nutzer, aber härter für Sparer). Preise legt Niels in App Store Connect fest (FUER_NIELS_AM_ENDE.md). |
| **Datenweg** | Liste, Verlauf, Fristen nur auf dem iPhone. Foto zum Auslesen → eigener Proxy → KI, nichts gespeichert. Preisabruf: das iPhone öffnet nur die gespeicherten Produktseiten selbst (wie Safari), höchstens etwa stündlich. | Kernfunktion (Inhaber 14.12.), kein eigener Server, nichts geht an uns. | Abruf über einen eigenen Server (zuverlässiger bei Shops, die Apps blocken, aber Daten verlassen das Gerät und kostet laufend); Preisdienst eines Anbieters (Vertrag + Geld → Niels). |
| **Aufbau-Variante** | quiet · counter · rows · planThenMain · comparison · checklist · corners · stepper · panel | Eigene Kombination laut `docs/VARIANTEN.md`, keine andere App hat sie. | – |

---

## 1. Willkommen

![Willkommen](screenshots/Preiswacht-1-willkommen.jpg)

- **Ziel:** In 5 Sekunden verstehen: „Jeder Preis wird bewacht – im Laden, im Netz, auch nach dem Kauf.“
- **Warum so:** Schwebendes Preisschild mit Glocke (Platz 1 Claude + blind 8,7). idealo startet mit Suche/Katalog – wir haben keinen Katalog, darum zeigen wir sofort die drei Wege (Foto, Link, Hand).
- **Annahmen:** Wer die App lädt, hat schon ein Produkt im Kopf.
- **Alternativen:** `entwuerfe/bilder/willkommen-V2.png` „Drei Schritte“ (Schrittzeilen ohne Bild – besser für ältere Nutzer), `willkommen-V3.png` „Gleich fragen“ („Worauf warten Sie?“ – besser, wenn die Einrichtung persönlicher wirken soll), idealo-Nachzeichnung `willkommen-M.png` (Anmelde-Seite, nie gebaut).
- **Vorbereitet:** Fragebogen-Ausführung über `Recipe.swift` (Kern-`LayoutVariants`) umstellbar.

## 2. Wache (Start)

![Wache](screenshots/Preiswacht-2-wache.jpg)

- **Ziel:** Auf einen Blick: Welcher Preis ist am Ziel oder am nächsten dran, und wie viel fehlt noch?
- **Warum so:** Große Trefferkarte oben („Wunschpreis erreicht“ bzw. „Am nächsten am Ziel“), darunter Zeilen mit rechtsbündiger **Zielspalte** („Noch 30 €“ / „Erreicht“). Blind Platz 1 (7,50), Astra Runde 3 ausdrücklich: „Treffer oben + Zielspalte, Verlauf auf der Wache streichen“. Abgrenzung zu idealo/Keepa: die besitzen den **Preisverlauf**, LimitBell besitzt den **Abstand zum eigenen Wunschpreis**. In ≥ 4 von 6 Aufbau-Punkten anders als idealo (Hauptelement, Anordnung, Diagrammart, Gruppierung).
- **Annahmen:** Die meisten Nutzer haben 3–10 Wachen; eine Hauptkarte + Liste reicht.
- **Alternativen:** Claude V2 „Abstand zuerst“ (`wache-V2.png`, Euro bis zum Ziel groß, nach Abstand sortiert – besser bei sehr vielen Wachen), Claude V3 „Pegel-Spalte“ (`wache-V3.png`, Produkte schweben auf einer Skala – besser als Blickfang, schwächer bei großer Schrift), Astra 1-a und 1-b (`astra-1-a.png`, `astra-1-b.png`), idealo-Nachzeichnung `wache-M.png` (Suchfeld + Deals, nie gebaut).
- **Vorbereitet:** Der Treppen-Verlauf in der Trefferkarte (bis 17.12. eingebaut) liegt weiter als `PriceStairs` im Code und kann mit einer Zeile zurück.

## 3. Preis hinzufügen

![Hinzufügen](screenshots/Preiswacht-3-hinzufuegen.jpg)

- **Ziel:** Einen Preis in unter 20 Sekunden auf Wache setzen – egal ob Preisschild im Laden, Bildschirmfoto oder Shop-Link.
- **Warum so:** Reiter Foto / Link / Hand, „Link erkannt“-Kasten (Apple-Knopf „Einfügen“, ohne Rückfrage-Fenster), Wunschpreis-Schnellwahl −5/−10/−15 % (aus 45 Videos: häufigster Wunsch), gefüllter Hauptknopf **„Wache anlegen“** (Astra Runde 3, Nr. 5), Prüfhinweis nach dem Foto („Bitte prüfen Sie Produkt, Laden und Preis“, Astra Nr. 4).
- **Annahmen:** KI liest Preisschilder gut, aber nicht fehlerfrei → immer prüfen lassen.
- **Alternativen:** Claude V2 „Link erkannt“ (`add-V2.png`, kopierter Link als große Vorschlag-Karte – besser für reine Online-Käufer), Claude V3 „Sucher hell“ (`add-V3.png`, Kamera zuerst – besser für Ladenpreise), Astra 2-a / 2-b (`astra-2-a.png`, `astra-2-b.png`), idealo-Nachzeichnung `add-M.png` (Katalogsuche, nie gebaut).
- **Vorbereitet:** Reihenfolge der Reiter (`AddWatchView.Way`) und Startreiter sind eine Zeile.

## 4. Detail einer Wache

![Detail](screenshots/Preiswacht-4-detail.jpg)

- **Ziel:** Ist der Preis gerade wirklich gut? Und stimmen die gemessenen Preise?
- **Warum so:** Großer Preis + Trend, **Preistreppe** (Stufen statt Linie, Zielband gelb) ab 2 Messungen, Kennzahlen Ø/Tief/Hoch gegen Schein-Rabatte, Zeitraum 1M/3M/Alles, darunter „Preisverlauf · N Messungen“ mit Quelle (Netz/Foto/Hand) und Löschen je Messpunkt (Wunsch aus Bewertungen: Fehler korrigieren). Blind 3-b vor 3-a, Astra 3-a; vereint wie von beiden empfohlen.
- **Abweichung von Astra:** Astra wollte keine zusätzliche Messpunkt-Liste unter der Treppe. Behalten, weil Löschen/Korrigieren in einem Diagramm für VoiceOver und große Schrift schlecht bedienbar ist (Messlatte D).
- **Alternativen:** Astra 3-a (`astra-3-a.png`, Treppe als Hauptelement), Astra 3-b (`astra-3-b.png`, Messpunkte als Hauptelement – besser bei Foto-Wachen mit wenigen Messungen), Claude V2 „Treppe zuerst“ (`detail-V2.png`, randlos oben), Claude V3 „Messungen“ (`detail-V3.png`), idealo-Nachzeichnung `detail-M.png` (Angebotsliste + Linie, nie gebaut).
- **Vorbereitet:** Diagrammart steckt in `PriceStairs` (Stufen); Linie wäre `.interpolationMethod(.linear)`.

## 5. Gekauft (Nachkauf-Wache)

![Gekauft](screenshots/Preiswacht-5-gekauft.jpg)

- **Ziel:** Nach dem Kauf merken, wenn der Preis fällt, solange man noch zurückgeben oder nachfragen kann.
- **Warum so:** Summe zuerst, Kassenbon-Zeilen mit Frist, Knopf „Erstattung anfragen“ (fertiger Text in der Zwischenablage + Shop öffnen). Astra und blind einig (4-b, 8,10). Ehrlich: Differenz neutral statt grün, „ob erstattet wird, entscheidet der Händler“. Das hat idealo nicht – Hauptgrund gegen Apple-Regel 4.3.
- **Alternativen:** Claude V2 „Frist-Zeitstrahl“ (`gekauft-V2.png`, besser wenn die Frist wichtiger ist als der Betrag), Claude V3 „Leise Liste“ (`gekauft-V3.png`, besser bei vielen Käufen), Astra 4-a (`astra-4-a.png`).
- **Vorbereitet:** Standard-Frist 14 Tage in `PriceRules.defaultDeadlineDays`.

## 6. Ich (Profil)

![Ich](screenshots/Preiswacht-6-ich.jpg)

- **Ziel:** Vertrauen: was bleibt auf dem Gerät, was geht wohin; Sprache, Mitteilungen, Aussehen, Abo.
- **Warum so:** Datenblatt zuerst (Astra + blind einig, 5-a), „Gespart“ zählt nur bestätigte Ersparnis. Sprache (Wie das iPhone + 8 Sprachen) sofort wirksam.
- **Alternativen:** Claude V1 „Gespart groß“ (`ich-V1.png`, besser zur Motivation, wenn schon Ersparnis da ist), Claude V3 „Kacheln leicht“ (`ich-V3.png`), Astra 5-b (`astra-5-b.png`).

## 7. Bezahlseite

![Bezahlseite](screenshots/Preiswacht-7-bezahlseite.jpg)

- **Ziel:** Ehrlich zeigen, was gratis bleibt und was Plus bringt.
- **Warum so:** Astra und blind einig (6-a, 8,10): Gratis-Umfang sichtbar (3 Wachen), Jahres- und Monatspreis gleich groß, „iOS bestimmt die Prüfzeiten“ statt „stündlich“, Wiederherstellen, Schließen sichtbar.
- **Alternativen:** Astra 6-b (`astra-6-b.png`); Kern-Bezahlseite in anderen Ausführungen über `Recipe.swift` (`LayoutVariants`).

## 8. Dunkles Aussehen

![Wache dunkel](screenshots/Preiswacht-8-wache-dunkel.jpg)

Alle Farben stehen zentral in `Sources/Views/Brand.swift` (Palette), hell und dunkel. Ein anderer Grundstil (z. B. Klarwasser oder Mintkante) ist dort an einer Stelle umstellbar.

---

## Prüfungen
- Prüflauf (Bau + Tests) grün: 49938066068 (17.12.) und 50254559889 (18.12., mit Astra Runde 3 + Beispieldaten für Fotos).
- Bildschirmfotos aus dem Simulator: Lauf 50254687180 grün, alle Bilder in `screenshots/` (dazu englische Fassung `Preiswacht-9-wache-en.jpg` und Bezahlseite in größter Schrift).
- TestFlight: Archiv baut (Lauf 50254228474); Hochladen wartet auf den App-Eintrag bei Apple (nur Niels).
- Texte: `scripts/check_strings.py` grün (8 Sprachen).
- Offen vor der Einreichung (nicht vor TestFlight): AGB der Shops zum Preisabruf, Markenprüfung LimitBell, Muttersprachler-Prüfung der Store-Texte (koordination/FUER_NIELS_AM_ENDE.md).
