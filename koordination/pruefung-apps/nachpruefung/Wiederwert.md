# Wiederwert (Etikami) – Nachprüfung
Lauf 1, 22.12.

**Stand:** `claude/project-thread-e4wcma` 4ccde28ef. Mac-Lauf 50927794960 grün (1111 Tests, 1 übersprungen, 0 Fehler), Prüf-Commit b27e88d6a; Quelltext danach **nicht** geändert.
Es gibt keine Aufgabenliste, darum eigene Nummern (K = Kernwunsch, W = Weg). Pfade ab `Apps/Wiederwert/`. Formulare in Chromium ausgeführt (`nachpruefung/schwer.js`), nicht auf den echten Seiten und nicht im iPhone-Browser. Designaufgaben D1–D6 nicht geprüft.

**Antwort auf den Kernwunsch:** Die App stellt heute bei keiner Börse selbst online. Sie füllt in einem Fenster das Formular aus, abschicken muss der Nutzer. Das Fenster gibt es nur in TestFlight, und bei Kleinanzeigen bleibt der Titel leer.

| ID | Ergebnis | Beleg |
|---|---|---|
| K1 Einfache Formulare ausfüllen | bestanden | qa/boersen-formulare.js selbst ausgeführt: 7 von 7; nichts abgeschickt, Suchfeld und Anmeldeseite unberührt |
| K2 Kleinanzeigen mit den echten Daten der App | **durchgefallen** | `setsTitleItself` (Sources/BoerseAssistant.swift:71, :111) lässt den Titel weg, `payload` macht daraus "" (MarketWindow.swift:62). Ausgeführt: „description,price,photos“, `ad-title` leer. `wanted` (:210) verlangt ihn nicht, also auch keine Meldung. Text sagt „trägt Etikami Titel … ein“. Alle Tests nutzen von Hand gebaute Daten mit Titel |
| K3 Formular erscheint spät oder in Schritten | **durchgefallen** | Nur 8 Versuche nach dem letzten Seitenladen (:278-285). Nach 5 s ok; nach 10 s ohne neue Seite bleibt alles leer; Schritt 2 bleibt leer. Der Knopf füllt danach. Text verspricht „Sobald das Formular offen ist, trägt Etikami alles ein“ (`ww.window.login`) |
| K4 Schwierige Formulare | **durchgefallen** (2 von 9 ok) | iframe: nichts · Shadow DOM: nichts · Textfeld ohne verknüpfte Beschriftung (Quill-Art): Beschreibung fehlt · `contenteditable=plaintext-only`: fehlt · Titel mit Hinweis „…Käufer suchen“: als Suchfeld übersprungen (:98) · Beschriftung nur als Text davor: nur Fotos · Preis mit „0,00“ vorbelegt: bleibt 0,00. Ok: ProseMirror-Art mit Beschriftung, Startpreis/Sofort-Kaufen |
| K5 Englische Seite | bestanden | Title, Description, Price, Fotos richtig; Subtitle und Shipping price unberührt. Bei „Item name“/„Tell buyers …“ fehlen Titel und Beschreibung (gemeldet) |
| K6 Stand nach dem Einstellen im Fenster | **durchgefallen** | `MarketWindowView` hält nichts fest (Views/Video12OfferViews.swift:372-374); das Inserat bleibt „bereit zum Veröffentlichen“, „Ist bei … online“ erscheint nur bei `.handedOver` (:284) |
| K7 Anmelden und neue Fenster | **durchgefallen** | kein `uiDelegate` im Quelltext: Links in neuem Fenster und Anmelde-Fenster („Weiter mit Google/Apple“) öffnen nicht, Rückfragen der Seite gelten als „nein“ |
| K8 Echte Seiten, eBay direkt, App Store | offen (Inhaber) | Fenster nur TestFlight (:15); eBay-Weg aus (`connectingAvailable = false`, BoerseSafety.swift; Schlüssel fehlen); keine echte Seite je belegt |
| W1 Foto → Angaben → Inserate im Stapel | bestanden (gelesen, Tests; nicht ausgeführt) | Video12OfferViews.swift:87-98, Video12.swift `create`/`cells` |
| W2 Preis und „Dir bleiben“ | **durchgefallen** | Rechnung stimmt (Gebühr 0 bei allen drei, 30 − 0 = 30). Eingabe „1.299“ wird 1,30 € (Selling.swift:490-494) |
| W3 Übergabe an die Börsen-App | bestanden | Stand nur bei geöffneter App, „online“ nur durch Tipp (:523-542, :300-309) |
| W4 Verkauft → Einnahmen | **durchgefallen** | Auswahl nur Vinted, Kleinanzeigen, eBay (Views/SellPlanView.swift `soldOnPicker`), Vorschlag sonst Vinted (SoldElsewhere.swift:27): willhaben-Verkauf zählt als Vinted. „Noch online auf“ kennt willhaben, Ricardo, tutti, Flinkanzeigen nicht (Doppelverkauf). „1.299“ → 1,30 € Erlös (:713). Summen und Durchschnitt selbst richtig |

**Zählung:** bestanden 4 · durchgefallen 7 · offen 1

## Neue Aufgaben
**Wiederwert-N1 Kleinanzeigen-Fenster ohne Titel (schwerster Befund)** · Änderung: Fenster-Daten aus `BoerseItemFacts.title` nehmen, auch wenn `setsTitleItself`; `wanted` verlangt den Titel immer. Text der Übergabe bei Kleinanzeigen: nur „Beschreibung ist kopiert“. · Abnahme: Test baut die Daten mit `Video12Offer.steps` + `MarketWindow.payload` für alle 7 Börsen → Titel nie leer; `ad-title` gefüllt.

**Wiederwert-N2 Nach dem Fenster geht der Weg nicht weiter** · Änderung: Beim Schließen nach mindestens einem ausgefüllten Feld fragen „Hast du es bei … abgeschickt?“ → Ja: online, Noch nicht: übergeben (mit Werten wie `handOver`). Dabei die vorhandenen Regeln `BoerseSafety` (Zustimmung, Doppelte, Tagesgrenze) anwenden; das Fenster umgeht sie heute. · Abnahme: Test beider Antworten → `.listed` bzw. `.handedOver`; zweites Öffnen warnt.

**Wiederwert-N3 Späte und mehrstufige Formulare** · Änderung: `MutationObserver` im Fenster (gebündelt, 500 ms) statt 8 Versuche; schon gefüllte Schritte merken; `filledAll` bei neuem Laden zurücksetzen (bleibt heute an, nach „Neu laden“ füllt nichts mehr von selbst). · Abnahme: `schwer.js` „10 s“ und „Mehrstufig“ voll gefüllt ohne Tipp, zusätzlich als WebKit-Test.

**Wiederwert-N4 Schwierige Felder** · Änderung: Skript auch in Unterrahmen (`WKUserScript`, nicht nur Hauptrahmen, nur bekannte Börsen-Adressen), offene Shadow-Bereiche durchsuchen, `[contenteditable]` außer `false`, sonst Beschriftung aus dem Text direkt davor; Suchfeld nur an Name/Rolle/Typ erkennen, nicht am Hinweistext; Preis „0“/„0,00“ gilt als leer. · Abnahme: alle 11 Fälle aus `schwer.js` grün, K1 weiter 7 von 7.

**Wiederwert-N5 Neue Fenster und Rückfragen** · Änderung: `WKUIDelegate`: `target=_blank` im selben Fenster laden, Anmelde-Fenster als eigenes Blatt, `alert`/`confirm` anzeigen. Google sperrt Anmeldungen in App-Fenstern oft: dann Hinweis auf E-Mail-Anmeldung. · Abnahme: WebKit-Test: Link `_blank` lädt, `confirm` liefert die Antwort des Nutzers.

**Wiederwert-N6 Verkauf und Betrag** · Änderung: Auswahl „Verkauft auf“ und „Noch online auf“ aus `Boerse.all` bzw. den Börsen mit Inserat, Vorschlag = einzige Börse mit Stand online; ein gemeinsamer Betrags-Leser: „1.299“, „1.299,00“, „1299“ = 1299 (Sprache beachten), Zweideutiges ablehnen. · Abnahme: Test: nur willhaben online → Einnahmen „willhaben“; „1.299“ → 1299 € bei Preis und Verkauf.
