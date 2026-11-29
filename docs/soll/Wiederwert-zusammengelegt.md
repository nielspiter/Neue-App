# Bauvorgabe: Wiederwert als eine App für Verkaufen und Kaufen (Zusammenlegung)

Stand 2026-11-28 · Entscheidung des Inhabers: Wiederwert, Verkaufsklar und Kaufradar werden **eine** App. Träger ist
Wiederwert (geändert am selben Abend: Laut `docs/ZAHLUNGSBEREITSCHAFT.md` ist nur für die Wertschätzung belegt, dass
Menschen zahlen; Inserate gibt es kostenlos. Die Wertschätzung führt, das Inserat ist Zugabe). Diese Vorgabe ergänzt die bestehenden `SOLL.md` von Verkaufsklar und Wiederwert und `docs/soll/Kaufradar.md`;
der App-Strang führt sie nach `docs/SOLL_VORLAGE.md` (Fassung 3.0) zu einem `Apps/Wiederwert/SOLL.md` zusammen.
Nichts wird gelöscht: Rezepte und Bausteine der beiden anderen Apps werden übernommen.

## Anspruch
Wer privat gebrauchte Dinge verkauft oder kauft, kommt mit einem Foto schneller zu einem realistischen Preis und einem
verwendbaren Inserat als mit einer allgemeinen KI oder dem Scanner einer einzelnen Plattform, und zwar für alle
Plattformen zugleich, auf Deutsch und in Euro. Stärkste Alternativen: der angekündigte Foto-Scanner von
Kleinanzeigen (nur dort), ChatGPT mit Foto (kostenlos, ohne Mängel-Abfrage und ohne Verlauf), Underpriced (Kaufseite).

## Drei Bereiche, ein Ablauf
1. **Wert** (aus Wiederwert): Foto, Rückfragen zu Marke, Zustand, Größe; Preisspanne statt einer Zahl, mit Begründung
   und Hinweis, woran die Spanne hängt. Kleidung bleibt der stärkste Fall, andere Dinge sind erlaubt.
2. **Inserat** (aus Verkaufsklar): aus demselben Foto Titel und Text je Plattform, vorher Mängel-Abfrage; kopieren und
   teilen. Der Preis aus Bereich 1 wird übernommen, nicht neu geschätzt.
3. **Angebot prüfen** (aus Kaufradar): Bildschirmfoto oder Foto eines fremden Angebots; Einschätzung „günstig, üblich,
   teuer“ als Spanne, Fragen an den Verkäufer, Warnzeichen für Betrug. Kein Urteil „Fälschung“ oder „echt“.
Ein Gegenstand hat einen Eintrag im Verlauf, egal über welchen Bereich er hereinkam.

## Freigabetest
- Erkennbar: Art, Marke bei sichtbarem Etikett, sichtbarer Zustand. Nicht erkennbar: Echtheit, verdeckte Mängel,
  Funktion, tagesaktueller Marktpreis.
- Schluss: Preisspanne als Schätzung. Nie: ein fester Marktpreis, „laut Plattform X“, Echtheit.
- Sperrfehler: Spanne ohne Hinweis auf Schätzung; Preisquelle genannt, die es nicht gibt; Echtheits-Urteil; Preis im
  Inserat weicht vom geschätzten Wert im selben Vorgang ab.
- „Nicht beurteilbar“ bei unkenntlichem Foto oder mehreren Dingen ohne Auswahl (dann nachfragen, nicht ablehnen).

## Bedarfsblatt
Verkäufer mit mehreren Teilen im Monat (Kleiderschrank, Umzug, Kinderkleidung); Anlass gelegentlich bis wöchentlich;
Alternative kostenlos. Deshalb: mehrere Gratis-Vorgänge, Abo nur für Vielverkäufer, zusätzlich ein Paket ohne Abo
(z. B. 20 Vorgänge) prüfen. Belegstärke siehe `docs/ZAHLUNGSBEREITSCHAFT.md`.

## Was wegfällt
Eigene Symbole, Store-Einträge und Bezahlseiten von Verkaufsklar und Kaufradar. Der Name der App bleibt Wiederwert;
ob der Store-Untertitel „verkaufen und kaufen“ nennt, entscheidet der App-Strang.

## Fernziel (Idee des Inhabers, 28.11.2026): vom Verkaufs-Helfer zur eigenen Plattform

Nichts davon wird jetzt gebaut. Der Pilot bleibt eng (Kleiderstapel zum geprüften Inserat, ohne Euro-Schätzung,
siehe `docs/KOMPROMISS.md`). Jede Stufe braucht eine eigene Entscheidung des Inhabers.

| Stufe | Was der Nutzer bekommt | Bedingung für den Schritt | Folgen, ehrlich benannt |
|---|---|---|---|
| 1 Verkaufs-Helfer | Foto rein, fertiges Inserat raus; zum Einstellen auf den bestehenden Plattformen vorbereitet (kopieren, teilen, wo erlaubt direkt übergeben) | Pilot-Test bestanden: mindestens 20 % weniger Zeit bis zum einstellbaren Inserat, keine erfundenen Angaben | Abhängig von fremden Plattformen. Automatisches Einstellen nur über offizielle Schnittstellen und deren Regeln, nie durch Fernsteuern fremder Seiten. |
| 2 Schaufenster-Link | Jedes Inserat hat zusätzlich eine eigene teilbare Seite für WhatsApp, Instagram, TikTok | Stufe 1 wird nachweislich wiederholt genutzt; Gewerbe und Anbieterpflichten geklärt | Erstmals liegen Inserate auf eigenen Servern: Das ändert die Regel „gespeichert wird nur auf dem iPhone“ für diese Funktion und braucht eine eigene Zustimmung und ein neues Datenblatt. Dazu Meldeweg für verbotene Ware, Löschen, Impressum, Kosten für Speicher und Aufsicht. |
| 3 Eigene Suche und Marktplatz | Käufer finden Angebote direkt, „Trivago für Gebrauchtes“ | Viele aktive Verkäufer und messbare Nachfrage von Käufern über die Links | Plattform-Pflichten (Meldestelle, Händlerprüfung, Streitfälle), Betrugsschutz, Zahlungsabwicklung nur über zugelassene Dienste, Kundendienst. Das ist ein eigenes Unternehmen, nicht mehr eine Foto-App. |

Wachstum über TikTok und Influencer passt zu Stufe 1, sobald der Pilot zeigt, dass das Erfassen wirklich im
Handumdrehen geht: Ein kurzes Video „Stapel fotografiert, zehn Inserate fertig“ ist dann der Beleg und die Werbung
zugleich. Bezahlte Zusammenarbeit braucht das Ja des Inhabers und eine vorher festgelegte Kostengrenze. Offene
Prüffrage für Stufe 2: Teilen Verkäufer den Link wirklich, und kommt darüber ein Käufer? Erst das zeigt, ob eine
eigene Plattform einen Keim hat.

## Zielablauf nach Wunsch des Inhabers (28.11.2026 spät, geht dem Pilot-Zuschnitt vor)

„Ich gehe durch den Keller“: App öffnen, ein Tipper, Foto. Preis erscheint als gekennzeichnete Spanne. Plattform ist
vorausgewählt (zuletzt genutzte) oder mit einem Tipper gewählt. Ein Knopf erstellt den Anzeigentext passend zur
Plattform. Ein Knopf übergibt an die Plattform (Teilen-Menü oder offizielle Schnittstelle, Text und Fotos fertig
dabei). Danach sofort das nächste Teil. Hauptvorteil, der die Führung bestimmt: nicht auf eine Plattform beschränkt.
Zielwert: höchstens vier Tipper vom Foto bis zur Übergabe beim zweiten Teil; klar schneller als derselbe Weg über
einen neuen ChatGPT-Chat. Angaben, die die KI nicht sehen kann (Funktion, versteckte Mängel), werden mit einem
Tipper bestätigt, nicht erfunden.
