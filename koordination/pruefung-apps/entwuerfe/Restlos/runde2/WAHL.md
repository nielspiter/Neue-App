# Restlos · zweite Entwurfswahl (30.12., blind, frischer Prüfer)
Blindbuchstaben: W = heutige App (Stand 9013316f0), X = D „Ein Blick“, Y = F „Marktplakat“, Z = E „Zeitleiste“. Der Prüfer kannte die Zuordnung nicht.

# Restlos – Blindwahl 3 (Maßstab Cal AI = 10)

| | Klarheit | Ästhetik | Handwerk | Eigenständigkeit | Durchgängigkeit | Summe /50 | SwiftUI | Risiko |
|---|---|---|---|---|---|---|---|---|
| W | 6,5 | 7,5 | 6,0 | 7,5 | 7,5 | **35,0** | mittel | Serifenschrift lizenzieren; volles Illustrationsset; Kacheln ohne Foto-Einstieg |
| X | 8,0 | 7,0 | 8,5 | 5,5 | 8,0 | **37,0** | leicht | wirkt austauschbar (Standard-Liste) |
| Y | 8,0 | 7,5 | 7,5 | 8,5 | 8,0 | **39,5** | mittel | lebt von großen, hochwertigen Illustrationen; grelle Flächen |
| Z | 8,5 | 7,5 | 8,5 | 7,5 | 9,0 | **41,0** | mittel | Ziehen zwischen Tagen (Drag) aufwendig; Monatskalender |

**Sieger: Z.** Die Zeitleiste „Was wann weg muss“ setzt den Kern der App direkt in Gestalt um: Start, Ergebnis nach dem Foto und Rezept erzählen dieselbe Ordnung nach Tagen, und das Rezept hängt genau an der Gruppe, die es rettet. Handwerk und Durchgängigkeit sind die saubersten im Feld (nichts angeschnitten, ruhige Abstände, Dunkelmodus voll lesbar, Kalender mit Legende). Y hat das stärkere Markengefühl, aber die Überschrift „2 Sachen müssen heute weg.“ klingt nach Gewissheit, und die Farbcodes Orange/Gelb/Lila werden nirgends erklärt.

## Schwächen je Richtung (die 3 wichtigsten)
- **W:** 1) Startseite ohne Foto-Knopf, obwohl die App mit einem Foto anfängt (nur „Daraus etwas kochen“). 2) Abgeschnitten: Karte „GEMERKT … 15 Min“ hinter der unteren Leiste (W-1, W-5), „3-Tage-Serie“ (W-4). 3) Doppelt/verwirrend: „4 gerettet“, „4 Sachen“, 2+2, dazu „2 Tage in Folge“ neben „3-Tage-Serie 2 von 3“; Überschrift bricht unschön um („2 / Sachen“).
- **X:** 1) „morgen/übermorgen“ ohne „ca.“ in Liste und Ergebnis (X-1, X-2, X-5) wirkt wie eine Garantie; „Tage geschätzt“ steht nur im roten Kasten. 2) Kaum eigenes Markengefühl: Systemschrift, Standard-Listen, nur die rote Karte sticht heraus. 3) Symbol für „Gerettet“ (Teller mit Besteck) ist mehrdeutig, sieht nach „Essen/Rezepte“ aus.
- **Y:** 1) Absolute Sprache: „müssen heute weg.“, „morgen“ ohne „ca.“; der Hinweis „geschätzt“ ist klein. 2) Karotte als Symbol für „Gerettet“ ist unklar; Lila für „Hat Zeit“ hat keine Bedeutung. 3) Handwerk: Namensschilder in Y-2 stoßen fast an den Rand (Cherrytomaten, Reis), Kamera-Knopf drückt gegen die Überschrift; im Dunkelmodus blenden die grellen Orange- und Gelbflächen.
- **Z:** 1) Unstimmige Zuordnung: das „Zucchini-Omelett“ hängt bei „Morgen“, nutzt aber Zucchini (erst Do 31.) und keinen Feta. 2) Genaue Tage („Heute Di 29.“, „Do 31.“) wirken wie feste Termine; „geschätzt“ steht nur in der Fußnote. 3) Das Symbol für „Gerettet“ (Kalender mit Haken) sieht nach Plan/Termin aus; die Wochenleiste oben wiederholt die Zeitleiste.

## Bau-Hinweise für Z
1. Zeitleiste als `LazyVStack` mit einem Abschnitt je Tag; linke Spalte fest ~88 pt, Linie und Punkte als `overlay`; ab den größten Schriftgrößen (Dynamic Type, AX-Größen) den Tag über die Karte setzen statt daneben.
2. Schätzung in jede Tageszeile schreiben („Morgen · geschätzt“, „ca. Do 31.“), nicht nur in die Fußnote; ein Datum nie ohne Schätz-Hinweis zeigen.
3. Ein Rezept nur dort anhängen, wo es mindestens 2 Sachen dieser Gruppe verbraucht, sonst an der frühesten betroffenen Gruppe; den Text „verbraucht …“ aus den Daten erzeugen, nie von Hand schreiben.
4. „Halten und ziehen“ ergänzen: Tippen öffnet ein Menü (Heute/Morgen/+2 Tage/Später), mit gleichen Aktionen für VoiceOver; Ziehen nur als Abkürzung.
5. Eindeutiges Symbol für „Gerettet“ (eigenes Zeichen, kein Kalender); Monatskalender als `LazyVGrid` mit 7 Spalten und Kreisen ≥ 44 pt, die Zahl immer im Kreis (nicht nur Farbe); Wochenleiste oben antippbar machen (springt zum Tag) oder weglassen.

Ergebnis: E „Zeitleiste“ (41) vor F (39,5), D (37) und der heutigen App (35). Umsetzung ab Lauf 20 mit den Bau-Hinweisen oben.
