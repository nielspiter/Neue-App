# Prüfung der englischen Texte der neuen Teile (Paket DA-0020)

- App: Wiederwert
- Datum: 6.12.2026
- Geprüft von: Zugang 2, Modell Sonnet 5.5
- Quelle: Zweig claude/project-thread-e4wcma (nahe Fassung seit db10a7d4)
- Geprüft: 38 Schlüssel, die WW-1 bis WW-8 neu eingeführt oder geändert haben, jeweils mit der deutschen Fassung und der Stelle im Code, an der sie angezeigt werden:
  - afterShare.* (6, Erfolgsmoment, WW-7)
  - form.photo*.* (5, Formular, Foto-Beschriftungen, WW-3)
  - pick.* (6, Auswahlzeilen Marke, Größe, Zustand, WW-4)
  - price.kind.* (7) und listing.f.price.fixed/negotiable/giveaway (3), Preisart, WW-5
  - preview.* (5, Vorschau, WW-6)
  - stack.row.* (5, Stapel-Zeilen, WW-8)
  - scan.describe (1, Diktat-Hinweis, WW-9)
- Maßstab: knappes, natürliches App-Englisch. Formatzeichen (%@) unverändert. Nur EN geändert.
- Plattformbegriffe: In den neuen Texten kommen nur die Namen Vinted, Kleinanzeigen und eBay vor (preview.hint, afterShare.body über %@). Eigene Fachwörter der Plattformen (eBay „Buy It Now“ / „Auction“, Vinted-Wortlaut) stehen in keinem neuen Text. „or best offer“ ist eBays eigener Ausdruck und passt. „Fixed price“ ist bei eBay und Kleinanzeigen üblich.

## Direkt behoben (eindeutiger Fehler)

| Schlüssel | alt | neu | Grund |
| --- | --- | --- | --- |
| pick.unconfirm | Not confirmed yet | Don’t confirm yet | Steht als Wahl im Menü (Handlung, deutsch „Noch nicht bestätigen“). „Not confirmed yet“ liest sich wie ein Zustand, nicht wie eine Wahl. |
| stack.row.priceOpen | Price open | Price not set | Deutsch „Preis offen“ heißt „noch kein Preis“. „Price open“ lässt sich auf Englisch als „offen für Angebote“ lesen und kollidiert mit „Negotiable“. |

## Stil-Vorschläge (nicht geändert)

| Schlüssel | EN heute | Vorschlag | Grund |
| --- | --- | --- | --- |
| form.photo.enlarge | Shows the photo large. | Opens the photo full size. | Vorlesehinweis; „shows … large“ ist wörtlich aus dem Deutschen |
| pick.choose | please choose | Choose | Platzhalter rechts in der Zeile; kürzer, ohne „please“ |
| listing.f.giveaway | Free to a good home | Free to give away | „Good home“ klingt nach Tieren; „Zu verschenken“ ist neutral |
| listing.f.price.fixed | Price: %@ fixed | Price: %@ firm | „firm“ ist als Gegenstück zu „or best offer“ üblicher (Alternative: so lassen) |
| price.kind.giveaway | Free | Giveaway | Zeigt in der Auswahl „Fixed price / Negotiable / Free“; „Free“ kann als „kostenlose Lieferung“ missverstanden werden. Die zugehörigen Zeilen (price.kind.giveaway.choose „Give away for free“, .set) sind eindeutig |
| preview.title | This is how your listing looks | How your listing will look | knapper, passt zur Überschrift |
| preview.hint | …Exactly this content is shared for %@. | …Exactly this is what gets shared for %@. | natürlicher |
| stack.row.menuHint | Press and hold to edit… | Touch and hold to edit… | Apples englischer Begriff für diese Geste ist „touch and hold“ |
| afterShare.title | Handed over, not online yet | Shared, not online yet | „Handed over“ ist die Wortwahl der App (result.handedOver.*); passt, aber „Shared“ steht auf dem Knopf (result.handover). Nur prüfen, ob beides einheitlich sein soll |

Ohne Beanstandung: afterShare.title.online, afterShare.body (verweist richtig auf „Yes, it is online“ = online.yes), afterShare.body.online, afterShare.noNext, afterShare.back, form.photos.title, form.photo.item/label/flaw, pick.brand.none, pick.size.none, pick.confirm, pick.change, price.kind.title/fixed/negotiable/note/giveaway.choose/giveaway.set, listing.f.price.negotiable, preview.photo/noPrice/back, stack.row.noPrice/edit/sold, scan.describe.

## Befunde

- Die Gegenprobe über alle Schlüssel gegen DE (Sinn gleich, keine stärkeren Aussagen) ergab keine Abweichung.
- Beim Vergleich mit dem Stand vor den WW-Paketen fielen die früheren Änderungen aus DA-0006 (z. B. „pile“ zu „stack“) auf. Sie sind in den neuen Texten durchgehend eingehalten („stack“, „shipping“, „analysis“).
- Die zwei Stil-Schreibungen „recognised“ und „analysed“ sind in den neuen Texten nicht mehr vorhanden.
