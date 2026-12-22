# Wiederwert (Etikami) – Ergebnis Lauf 2
Zweig `claude/project-thread-e4wcma`, Commit @HEAD@ · Bau und Tests: Lauf @CI@ · Bilder: Lauf @FOTO@ auf `claude/pruef-wiederwert-b` (Vorrunde 51014047350), neue Oberfläche nur verschlüsselt (qa/privat), entpackt in scratchpad/design4/Wiederwert · Kern unverändert

**Kernwunsch:** Im Fenster der Börse stehen Titel, Beschreibung, Preis und Fotos ohne Abtippen im Formular (Bild w72a, Beispiel-Formular). Kategorie und Ähnliches wählt der Nutzer, abschicken und anmelden auch. **An den echten Seiten der Börsen ist das noch nicht geprüft** (Anmeldung nötig); das Fenster gibt es weiter nur in Testfassungen.

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| N1 Titel bei Kleinanzeigen | umgesetzt | MarketWindow.swift `payload(title:)`, `wanted` verlangt immer den Titel; MarketWindowRealDataTests: echte Daten aus `Video12Offer.steps` für alle 7 Börsen | echte Seite |
| N2 Weg nach dem Fenster | umgesetzt | Beim Schließen „Hast du es bei … abgeschickt?“ → online bzw. übergeben; `BoerseSafety.check` gilt auch hier; Tests beider Antworten | – |
| N3 späte und mehrstufige Formulare | umgesetzt | Beobachter statt 8 Versuche; `qa/schwere-formulare.js` „10 s“ und „mehrstufig“ gefüllt | – |
| N4 schwierige Felder | umgesetzt | Unterrahmen gleicher Herkunft und bekannter Börsen, Shadow DOM, plaintext-only, Text davor, Suchfeld nur nach Name/Rolle, „0,00“ = leer; `node qa/schwere-formulare.js` 18 von 18, `qa/boersen-formulare.js` 7 von 7 | geschlossene Shadow-Bereiche kann keine App füllen |
| N5 neue Fenster, Rückfragen | umgesetzt | `MarketWebHolder` als WKUIDelegate; WebKit-Tests mit echten Klicks; Hinweis bei Google-Anmeldung | Google sperrt die Anmeldung in App-Fenstern oft: E-Mail nehmen |
| N6 Verkauf und Betrag | umgesetzt | Amount.swift als einziger Betrags-Leser, SoldElsewhere.swift für alle Börsen; AmountAndSaleTests | Zwei alte Tests hielten das alte Verhalten fest (7.999 = 8,00; willhaben fällt weg) und wurden angepasst |

Design der neuen Oberfläche (eigene Prüfung der verschlüsselten Bilder): Veröffentlichen mit großem Foto und einem Hauptknopf (w71); Entwurf zeigt das einzelne Foto über die ganze Breite statt klein (w01); Stapel ohne Erklärzeile, kürzere Sätze und Knöpfe (w06); Börsen-Zeilen im Profil kurz (w17a); Liste und Fenster-Leiste bei größter Schrift lesbar (w70b, w72b); „0 Tag(en)“ → „Seit heute im Verkauf“ (w16c).
Rest Design: Der Kopf im Stapel ist weiter hoch, das erste Teil beginnt knapp über der Leiste; „Angebot prüfen und einstellen“ ist Wortlaut des Inhabers und blieb. Häkchen im Fahrplan sind ab großer Schrift angeschnitten: steckt im Kern (Roadmap.swift:71), nicht geändert.
Offen beim Inhaber: K8 echte Seiten mit eigenem Konto in TestFlight ausprobieren, eBay direkt, Fenster im App Store.
