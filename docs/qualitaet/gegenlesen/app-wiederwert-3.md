# Urteil Wiederwert, Runde 3 (Claude statt Astra)

Stand 29.11.2026, 18:00 UTC. Geurteilt hat Claude Fable 5.2 nach demselben Muster wie Astra (Abschnitte A bis G in `qa/gegenlesen.py`).
Anlass: Entscheidung des Inhabers vom 29.11. 17:49 UTC, „Mach weiter ohne Astra“ (OpenAI-Guthaben leer). Kosten: keine.

**Vorbehalt (vom Prüfer-Strang, zu Recht):** Ein Urteil desselben Modells, das die App mitgebaut hat, ist kein zweites unabhängiges Paar Augen.
Die zwei wichtigsten Funde der letzten Runden kamen von Astra. Vor einer Freigabe braucht Wiederwert deshalb wieder ein Urteil eines anderen
Modells. Das kostet Geld und ist Sache des Inhabers. Dieses Urteil dient nur dazu, die Schleife nicht stehen zu lassen.

Grundlage: Stand im Sammelzweig `c493024f` (App aus e4wcma `3b1e7829`, in TestFlight seit 29.11. 14:27 UTC), `Apps/Wiederwert/SOLL.md`,
`APP.md`, `STORE.md`, `docs/qualitaet/Wiederwert/eichung-2026-11-29.md`, `hauptablauf.md`, Gegenprüfung Runde 5 (81,8), Astra-Urteil 2,
neun Bildschirmfotos aus `docs/screenshots/` und der Code von `ItemResultView.swift` und `ListingCheckCard.swift`.

## A. Urteil in drei Sätzen

Ein Nutzer von Vendly oder Flippr würde heute noch nicht wechseln, weil die App ihm den Preis nicht mehr abnimmt und der letzte Schritt in Vinted
unbewiesen ist; ein Gelegenheits-Verkäufer, der bisher ChatGPT fragt, hätte dagegen einen echten Grund. Funktionen: fast. Bedienung: fast.
Aussehen: fast, mit dem Ergebnis-Bildschirm als schwächster Stelle. Der Umbau auf „grobe Orientierung“ ist ehrlich und richtig, aber er hat den
Wunschablauf des Inhabers („Foto, Preis erscheint, Knopf“) auf dem wichtigsten Bildschirm nach unten gedrückt.

## B. Noten je Vorgabe

1. Ergebnis nicht schlechter als ein KI-Chat: **3–4.** Erkennen und Inserat sind solide (Freigabelauf 27 von 28 mit dem Testmodell). Beim Preis
   ist die App jetzt ehrlicher als ein Chat, aber nicht besser: 6 von 20 neuen Teilen in der Spanne. Ein Chat mit Websuche kann verkaufte
   Artikel selbst nachschlagen. Der Link zu verkauften Artikeln gleicht das nur zum Teil aus.
2. Schneller und einfacher, Drumherum: **2.** Stapel, Fahrplan, Einnahmen mit Ziel, „geschätzt → erzielt“, Angebot prüfen. 4 Tipper plus 1 im
   Teilen-Menü, aber nur am Code gezählt.
3. Beste Vorlage: **3.** Abdeckung 84 % laut Prüfer. Es fehlen weiter: viele Teile aus einem Foto, echte Vergleichsverkäufe in der App,
   direkte Übergabe.
4. Schmal, aber Spitzenklasse: **3–4.** Spitzenklasse hieße: das Inserat ist nach dem Foto fertig und landet belegt in Vinted. Der Beleg fehlt.
5. Aussehen: **3.** Start, Einnahmen, Angebot prüfen und Bezahlseite wirken ruhig und hochwertig. Der Ergebnis-Bildschirm ist textlastig,
   vier Karten übereinander mit kleinem grauen Text, und die zwei festen Knöpfe unten verdecken Inhalt.
6. Hauptvorteil führt vom ersten Bildschirm: **2.** „Ein Foto. Fertiges Inserat.“ mit echtem Beispiel trifft es.

## C. Bildschirm für Bildschirm

- `Wiederwert-1-begruessung.jpg`: gut. Überschrift, Beispiel und drei Zeilen stimmen mit dem überein, was die App wirklich tut. Schwach: der
  Datenschutz-Absatz unten hat fünf Zeilen in kleiner grauer Schrift und liest sich wie Kleingedrucktes. Vorschlag: ein Satz („Kein Konto.
  Dein Foto wird nur zur Auswertung übertragen und nicht gespeichert.“) und ein Link „Genauer“.
- `Wiederwert-3-start.jpg`: gut, klar gegliedert. „Dein Stapel für Vinted, Kleinanzeigen und eBay“ ist eine verschenkte Zeile, die nichts sagt.
  Vorschlag: dort den nächsten Schritt nennen („1 Teil wartet auf deine Bestätigung“). „Wert im Stapel (Inseratspreise) ca. 95 €“ ist in Ordnung,
  solange „ca.“ bleibt, wenn ein Preis aus der Orientierung stammt (Nr. 37, laut Code erfüllt).
- `Wiederwert-4-ergebnis.jpg`: **schwächster Bildschirm.** Reihenfolge von oben: Kopf, „Größe fehlt“, „Grobe Einschätzung: lohnt sich das
  Einstellen?“, dann erst die Orientierung, und der Knopf „Verkaufte Artikel ansehen“ ist vom festen Knopf unten halb verdeckt. Die
  Ein-Tipp-Knöpfe „Orientierung nehmen: x €“ und „Dein Preis“ sind ohne Wischen gar nicht zu sehen. Damit ist der schnelle Weg mit 4 Tippern
  auf diesem Bildschirm nicht auffindbar. Dazu drei Mängel im Text:
  1. „Im Test an neuen Teilen lag nur etwa jedes zweite bis jedes zehnte Teil in dieser Spanne“ ist unverständlich. Gemessen sind 6 von 20.
     Vorschlag: „Im Test lag etwa jedes dritte Teil in dieser Spanne.“
  2. Die Karte „Eher einzeln einstellen. Nach grober Orientierung lohnt es die paar Minuten“ ist weiter ein Urteil mit Daumen-Zeichen über einer
     Zahl, die die App im selben Bildschirm als unzuverlässig bezeichnet. Das widerspricht sich für den Leser, auch wenn es „grob“ heißt.
     Vorschlag: unter die Orientierung als eine graue Zeile ziehen oder nur zeigen, wenn ein eigener Preis oder eigener Verkauf vorliegt.
  3. „Größe fehlt“ steht über dem Preis. Es ist eine Nebenfrage und gehört in die Angaben-Karte.
- `Wiederwert-4-ergebnis-inserat.jpg`: Die Karte sagt „Tippe jede Angabe an, die stimmt. Erst dann lässt sich das Inserat kopieren.“ Der große
  Knopf „An Vinted übergeben“ übergibt aber sofort und setzt dabei alle Angaben auf bestätigt (`handOver()` in `ItemResultView.swift`). Das
  sind zwei Regeln auf einem Bildschirm. Entweder der Satz stimmt, dann sind es 4 Tipper mehr, oder der Knopf stimmt, dann ist der Satz falsch
  und der Nutzer bestätigt Angaben, die er nicht gelesen hat. Das ist der wichtigste Fund dieser Runde, weil „ins Inserat kommt nur, was du
  bestätigt hast“ das zentrale Versprechen im Store-Text ist. Außerdem: „Material: Kein Etikett gelesen, Material wird nicht genannt“ ist
  keine Angabe zum Abhaken, sondern ein Hinweis und sollte keinen Kreis haben. „Dir bleiben 30 €“ mit Rechnung ist gut.
- `Wiederwert-4-ergebnis-ohne-preis.jpg`: in Ordnung, ruhig.
- `Wiederwert-3-stapel-ohne-preis.jpg`: in Ordnung. Bei „Online“ fehlt der eingestellte Preis in der Zeile.
- `Wiederwert-4-angebot-vergleich.jpg`: bester neuer Bildschirm. Klar, ehrlich, eine Aussage. „Bei Weiterverkauf, vor Kosten −7 €“ ist für
  Käufer, die nur tragen wollen, überflüssig. Vorschlag: nur zeigen, wenn im Profil „Weiterverkaufen“ gewählt ist.
- `Wiederwert-5-einnahmen.jpg`: hochwertig. „geschätzt 22–40 € → erzielt 28 €“ ist genau das Eigene, das die Vorlagen nicht haben.
- `Wiederwert-7-bezahlseite.jpg`: ruhig und ehrlich. „Mach deinen Schrank zu Geld“ ist ein Erlös-Versprechen, das der Store-Text bewusst
  vermeidet. Vorschlag: „Dein ganzer Schrank, ein Stapel“ oder ähnlich ohne Geld-Versprechen.

## D. Vergleich mit den Vorlage-Apps

Fehlt oder schwächer: echte Vergleichsverkäufe im Ergebnis (Vendly und Flippr zeigen sie in der App, Wiederwert schickt zu eBay hinaus und der
Nutzer muss zurückfinden), viele Teile aus einem Foto, direkte Einstellung auf einer Plattform. Unnötig übernommen: nichts Wesentliches. Besser:
keine Preis-Scheingenauigkeit, Herkunft je Angabe, eigene Verkäufe als Richtwert, „Dir bleiben“ mit Gebühren-Rechnung, alles nur auf dem iPhone,
nicht an eine Plattform gebunden.

## E. Die zehn wichtigsten Änderungen

1. **Eine Regel für das Bestätigen.** Vorschlag: Der Knopf heißt, solange nicht alles abgehakt ist, „Angaben stimmen, an Vinted übergeben“ und
   zeigt direkt darüber die drei bis vier Angaben in einer Zeile (Art, Marke, Zustand). Der Satz „Erst dann lässt sich das Inserat kopieren“
   wird zu „Mit dem Knopf unten bestätigst du alle auf einmal“. Dazu ein Test, der prüft, dass unbestätigte unsichere Angaben
   (`ResultState.unclear`) nie durch den Sammel-Knopf ins Inserat kommen.
2. **Preis nach oben.** Reihenfolge im Ergebnis: Kopf, Orientierung mit den Knöpfen „Orientierung nehmen: 30 €“ und „Verkaufte Artikel ansehen“
   nebeneinander sichtbar ohne Wischen, dann Angaben, dann Inserat. „Größe fehlt“ in die Angaben-Karte.
3. **Satz zur Trefferquote** in klares Deutsch: „etwa jedes dritte Teil“. Höchstens zwei Zeilen.
4. **„Lohnt sich das Einstellen?“** als eine Zeile unter die Orientierung oder nur mit eigenem Preis. Kein Daumen.
5. **Rückweg von eBay.** Nach „Verkaufte Artikel ansehen“ beim Zurückkommen das Preisfeld mit Tastatur öffnen und die zuletzt gesehene Suche
   anzeigen. Wenn möglich die Seite in der App öffnen (eingebetteter Browser), damit der Nutzer die App nicht verlässt. Das spart am gründlichen
   Weg zwei bis drei Tipper.
6. **Übergabe am iPhone belegen** (Inhaber, TestFlight): kommt das Foto in Vinted an, kommt der Text an? Je nach Ergebnis den Store-Text und den
   Knopf anpassen. Bis dahin bleibt das die größte offene Stelle.
7. **Feste Knöpfe unten** dürfen keinen Inhalt verdecken: im Ergebnis nur ein fester Knopf, „Ablegen und nächstes Teil“ ans Ende der Seite
   oder als kleines Zeichen oben rechts.
8. **„Material nicht genannt“** ohne Kreis, als grauer Hinweis.
9. **Überschrift der Bezahlseite** ohne Geld-Versprechen, Begrüßung mit kurzem Datenschutz-Satz und Link.
10. **Start:** die Zeile unter „Dein Stapel“ nennt den nächsten Schritt. In „Online“ steht der Preis in der Zeile.

## F. Nur am echten Gerät zu beurteilen

Übergabe an Vinted, Kleinanzeigen und eBay aus dem Teilen-Menü (Foto und Text). Tipper und Sekunden des schnellen und des gründlichen Wegs.
Lesbarkeit bei größter Schrift auf kleinem Display. Ob die Suche nach verkauften Artikeln bei eBay sinnvolle Treffer liefert, wenn Marke oder
Größe fehlen. Wartezeit der Auswertung im Mobilfunk.

## G. Wo ich dem Prüfer widerspreche

1. Der Prüfer wertet Nr. 37 als behoben. Für die Anzeige stimmt das. Der Sammel-Knopf, der alle Angaben ohne Lesen bestätigt, ist aber
   derselbe Mangel an anderer Stelle: Ein offener Zustand wird durch einen Tipper zu „bestätigt“. Ich würde A12 dafür nur „teilweise“ geben,
   bis Punkt 1 gebaut ist.
2. 81,8 Punkte halte ich für leicht zu hoch, solange der schnelle Weg auf dem Ergebnis-Bildschirm ohne Wischen nicht sichtbar ist. Die
   Tipper-Zahl stimmt nur für jemanden, der den Knopf schon kennt.
