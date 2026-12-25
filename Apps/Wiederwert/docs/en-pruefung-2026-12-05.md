# Prüfung der englischen Texte (Auftrag A-2026-12-05-17)

- App: Wiederwert
- Datum: 5.12.2026
- Geprüft von: Zugang 2, Modell Sonnet 5.5
- Quelle: Zweig claude/zugang2-en-wiederwert-zutatenklar @ 6847b757 (der Auftrag nannte claude/project-thread-hebc7k; die Arbeitskopie stand auf dem erstgenannten Zweig)
- Geprüfte Schlüssel: 608 (606 in Localizable.strings, 2 in InfoPlist.strings); DE und EN haben dieselben Schlüssel, keine .xcstrings/.stringsdict
- Maßstab: amerikanisches Englisch, knapp, freundlich. Durchgehend britisch → amerikanisch: recognised → recognized, analysed → analyzed, jumper → sweater, wardrobe → closet, zip → zipper, tick off → check off, parcel → package, postage → shipping (Verkäufer in den USA kennen „postage“ nur als Briefmarke).

| Schlüssel | DE | EN heute | Vorschlag EN | Grund |
| --- | --- | --- | --- | --- |
| result.open.hint, result.open.hint.photoOnly | Der Tipp sichert das Foto in Fotos und öffnet %@. Dort den kopierten Text einfügen. | This saves the photo to Photos and opens %@. Paste the copied text there. | Tapping this saves the photo to Photos and opens %@. Paste the copied text there. (photoOnly: Tapping this saves the photo to Photos and opens %@.) | Bedeutung unklar: „This“ hat kein Bezugswort (DE „Der Tipp“ meint das Antippen des Knopfs) |
| q.welcome.ex1 | Lindholm Strick Aran-Pullover Zopfmuster grün | Lindholm Strick Aran jumper cable knit green | Lindholm Aran sweater, cable knit, green | Fehler: „Strick“ unübersetzt, „jumper“ britisch; steht als Beispiel-Inserat auf der Startseite |
| tab.stack, stack.title, stack.hero.caption, home.hero.count, stack.empty.title, stack.empty.body, result.next, result.close.title, result.close.keep, result.undo.hint, result.undo.done, result.handedOver.done | Stapel | Pile (aber „stack“ in paywall.free, cap.stillWorks, season.hint.*, core.consent.fine, stack.plan.purpose) | durchgehend „Stack“ (Tab: Stack; „Save to stack and next item“) | Fehler: zwei Wörter für dasselbe; „Stack“ kommt häufiger vor und passt zum Tab-Symbol |
| result.none.free, paywall.b.scans, result.close.body, result.undo.counted, core.failure.notCounted | zählt nicht als Analyse; Teile erfassen; Bewertung zählt; Auswertung | scan; Items added; check; evaluation; (Auswertung) | einheitlich „analysis“: This photo does not count as an analysis. / Items analyzed / This analysis already counts. / The analysis still counts. | holprig: scan, check, evaluation, valuation, analysis wechseln für denselben Vorgang (Kappe „%d analyses left today“ nutzt analysis) |
| result.none.title, result.none.body | Das konnten wir nicht bewerten; Auf dem Foto ist nichts zu erkennen, das sich gebraucht verkaufen lässt. | We could not value this; Nothing on the photo can be sold second-hand. | We could not estimate a value for this; Nothing in this photo looks sellable as a used item. | holprig, Bedeutung („kann nicht verkauft werden“ statt „nicht erkennbar“) |
| shipping.unset | Nicht angeben | Don’t say | Leave out | Bedeutung weicht ab: Auswahl für das Inserat, „Don’t say“ klingt wie ein Befehl |
| result.source.table, result.source.model, result.reliable.body | (Stand 29.11.2026, …) | (as of 29 Nov 2026, …) | (as of Nov 29, 2026, …) | Fehler: Datumsformat (US) |
| result.source.table | … Die Abschläge für Kleinanzeigen und eBay sind geschätzt und nicht nachgeprüft. … nur über „Verkäufe ansehen“. | The lower values for Kleinanzeigen and eBay are estimates and not checked. … only shown under “View sold items”. | The reductions for Kleinanzeigen and eBay are estimates and have not been verified. … only under “See sold items”. | holprig; Knopfname weicht ab (Knopf heißt result.soldProof „See sold items“); gilt auch für result.source.model |
| price.step.sold | Verkäufe ansehen | View sold items | See sold items | Ton: Knopfname vereinheitlichen mit result.soldProof |
| q.welcome.title | Ein Foto. Fertiges Inserat. | One photo. A ready listing. | One photo. One finished listing. | holprig („ready“ ohne Zusatz) |
| q.welcome.b3 | Kein Konto. Das Foto wird zur Auswertung übertragen, von uns nicht gespeichert und nicht zum Training verwendet; … Mit dem Foto gehen nur Sprache, Land und deine Antworten zu Marktplätzen und Ziel mit. | No account. The photo is sent for the analysis, not stored by us and not used for training; … Only language, country and your answers on marketplaces and goal go along with the photo. | No account. The photo is sent for the analysis; we do not store it and, under the AI service’s terms, it is not used for training. The AI service may keep requests briefly. Only your language, country and your answers about marketplaces and goal are sent with it. | Bedeutung/Beleg: absolute Trainings-Zusage; core.consent.details.text sagt vorsichtiger „nach den Bedingungen des Dienstes“. DE ebenso anpassen oder bewusst lassen (Inhaber entscheidet) |
| plan.s2.action, plan.s4.action, stack.online | Ist eingestellt; Ist verschickt; Ist online | It is posted; It is shipped; It is online | Mark as posted; Mark as shipped; Mark as online | Ton: als Knopf ein Satz, besser eine Handlung |
| plan.drop.message, plan.drop.message.noTitle | Hallo! Ich habe den Preis … gesenkt. Falls du noch Interesse hast, melde dich gern. | Hi! I have lowered the price … If you are still interested, just let me know. | Hi! I’ve lowered the price … If you’re still interested, just let me know. | Ton: Nachricht an Käufer, klingt mit Kontraktion natürlicher |
| verdict.worthIt, verdict.donate, verdict.line.donate | Eher einzeln einstellen; Lohnt vermutlich kaum; Lohnt sich vermutlich kaum: eher spenden | Probably list it on its own; Probably hardly worth it; Probably hardly worth listing: rather donate | Probably worth listing on its own; Probably not worth it; Probably not worth listing: consider donating | holprig |
| q.goal.quick | Schnell weg | Gone quickly | Sell fast | Ton/Bedeutung (Ziel, nicht Zustand) |
| check.body.short, check.unsure | … alle sicheren Angaben … Unsicher: … | … confirms all sure details … Unsure: … | … confirms all details we are confident about … Uncertain: … | holprig („sure details“) |
| check.body | Tipp an, was stimmt. … | Tap what is right. … | Tap what is correct. … | holprig |
| check.noMaterial | Keine Materialangabe lesbar, Material wird nicht genannt | No material info readable, material is left out | No material readable on the label, so it is left out | holprig |
| result.haggle | … rund 10 %% darunter. | roughly 10 %% below | roughly 10%% below | Fehler: US ohne Leerzeichen vor % (%% bleibt) |
| bargain.example | … rund 15 % weniger | about 15 % less | about 15% less | Fehler: wie oben (auch bargain.example.calc: 15 %% → 15%%) |
| confidence.reason.nobrand, reason.nobrand | Keine Marke erkannt | No brand recognised | No brand recognized | Fehler (US-Schreibung) |
| result.noProof | … (Erfahrungswerte, …). Die KI erkennt … | (experience values, …). The AI recognises … | (rule-of-thumb values, …). The AI recognizes … | Fehler/holprig |
| cap.reached.day, cap.reached.month, cap.reached.trial | Heute sind %d Teile ausgewertet. … | %d items analysed today. … | You have analyzed %d items today. … (Month: this month; Trial: in the trial week) | Fehler (US-Schreibung), Satz vollständig |
| cap.title | Faire Grenze erreicht | Fair limit reached | Fair-use limit reached | holprig |
| next.more.title, earn.more.body, badge.closet_10 | … im Schrank?; Schrank-Check | wardrobe | closet (Closet check) | US-Wort |
| next.ship | Paket verschicken | Ship the parcel | Ship the package | US-Wort |
| fakes.check.3 | Metallteile und Reißverschluss: Prägung scharf, Hersteller eingeprägt | Hardware and zip: sharp engraving, maker stamped | Hardware and zipper: crisp engraving, maker’s stamp | US-Wort, holprig |
| stack.plan.purpose | … Versand abhaken. | … tick off shipping. | … check off shipping. | US-Wort |
| sold.hint, result.keep, parcel.unset.hint, ship.note.pickup, ship.note.platform, ship.note.included, ship.note.buyer, proceeds.calc, result.noProof | … ohne Porto; Porto … | without postage; postage … | without shipping; shipping … (ship.note.pickup: Pickup: no shipping cost. proceeds.calc: … − shipping: %3$@ …) | Ton: „postage“ ist Briefmarkenporto |
| parcel.parcel, parcel.unset, parcel.title | Paket bis 5 kg; Nicht gewählt; Paketgröße | Parcel up to 5 kg; Not chosen; Parcel size | Package up to 5 kg; Not selected; Package size | US-Wort. Päckchen S/M bleiben (Produktnamen) |
| parcel.unset.hint | Wähle die Größe, dann steht das Porto in der Rechnung. | Choose a size to see postage in the sum. | Choose a size to include shipping in the calculation. | holprig |
| profile.evening | Abend-Runde um 19 Uhr | Evening round at 7 pm | Evening session at 7 pm | holprig (auch evening.push.title: Your evening session) |
| stale.title, profile.stale | Ladenhüter; An Ladenhüter erinnern | Slow seller; Remind me of slow sellers | Slow mover; Remind me about slow movers | holprig |
| season.spring.title | Zeit für den Übergang | Time for in-between weather | Time for transitional pieces | holprig |
| accuracy.delta.middle, accuracy.one.middle | Im Schnitt etwa in der Mitte der Spanne. | On average about the middle of the range. | On average, close to the middle of the range. (one: Close to the middle of the range.) | holprig |
| repeat.applied, repeat.applied.noParcel | Übernommen von „%1$@“ … | Taken over from … | Carried over from … | holprig |
| bargain.save | Unter „Zuletzt geprüft“ merken | Keep under “Recently checked” | Save to “Recently checked” | holprig |
| result.labelHint.body | Steht auf dem Etikett? Kurz eintippen, … Kostet keine Auswertung. | On the label? Type it in and … Does not use up a check. | Is it on the label? Type it in and the listing and the sold-items search will fit better. This does not use up an analysis. | holprig; „check“ → analysis |
| result.tips | So holst du mehr heraus | How to get more out of it | How to get more for it | holprig |
| plan.broken.title, plan.delete.confirm | Bewertung nicht lesbar; Dieses Teil wirklich löschen? | Valuation unreadable; Really delete this item? | Valuation can’t be read; Delete this item? | Ton |
| result.brandUnsure, confidence.reason.brandunsure | Marke nicht sicher erkannt | Brand not identified with certainty | Brand uncertain | zu lang für das Siegel/Label im Ergebnis |
| months.none | Kein Verkauf | No sale | No sales | holprig |
| stack.hint | … Danach gleich das nächste, die Angaben prüfst du später in Ruhe. | … Go straight to the next one, you can check the details later. | One item per photo. Go straight to the next one; you can check the details later. | holprig (Komma) |
| condition.fair, condition.poor | Deutliche Gebrauchsspuren; Stark getragen | Clearly worn; Heavily worn | Visibly worn; Heavily worn | Ton („Clearly“ unklar) |
| paywall.sub | … ohne Testzeit und ohne Ablaufdatum. | … with no trial period and no expiry. | … with no trial period and no expiration date. | Fehler (US) |

Ohne Befund: 520 Schlüssel
