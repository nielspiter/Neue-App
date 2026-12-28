# Menüwahl: Nachprüfung

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Stand `c52ab73cf652ee74d8a50bd1d2df065934f51746` (26.12.), Zweig `claude/menuewahl-leitbild`. Quelltext gelesen; Aussortieren, Bestellkarte, Bilanz, Tage und Kalorien mit dem echten Code unter Linux nachgerechnet. Kein iPhone, kein Mac.

| Stand | Beleg |
|---|---|
| Vor dem Umbau `b57a2f165` (29.11.) | 18 Tests im Quelltext |
| Letzter Stand mit grünen Tests laut Commit-Text `66ae353c4` (26.12.) | „44 Tests grün“, kein Lauf dazu bei GitHub gefunden |
| Heute `c52ab73cf`, sechs App-Commits später | 47 Tests im Quelltext, **kein Prüflauf** (alle Commits `[skip ci]`) |

Es gibt keine ältere Funktions-Aufgabenliste (`koordination/pruefung-apps/Menuewahl.md` fehlt), nur die Design-Aufgaben D1 bis D5; die gehören in die Design-Prüfung. Pfade ohne Ordner liegen unter `Apps/Menuewahl/Sources/` oder `Sources/Views/`, `menu.ts` unter `proxy/src/recipes/`.

**Urteil: noch nicht bestanden.** Die Grundregel hält: Kein fester Text nennt ein Gericht „sicher“ oder „ohne Nüsse“, und die Nachfrage steht über dem Teller, am Knopf und auf der Bestellkarte. Keine Hauptfunktion ist verloren. Es bleiben acht mittlere Mängel (N1 bis N8), dazu fehlen sechs Sprachen (B1).

## 1. Was besteht

| Prüfung | Ergebnis, Beleg |
|---|---|
| Nie „sicher“ in den festen Texten der App | bestanden; „bei allen Gerichten unklar“, Models:382-384. Freie Sätze der KI sind nur per Anweisung gebunden (`menu.ts`, „Never claim or imply …“), das Gerät prüft sie nicht |
| Warnung mit Namen der Allergie im Ergebnis, am Knopf und im Verlauf | bestanden, MenuResultView `header` und `orderBar`, GerichtZeile:122. Ausnahme „Alle Gerichte“: N2 |
| Bestellkarte fragt immer, auch aus dem Verlauf und ohne Satz der KI | bestanden, Models:677-697, drei Fälle in zwei Tests; Rest K1 |
| Erkannter Bestandteil gegen Einschränkung | bestanden: 93 von 93 Gerichten entfernt, wenn die KI die richtige Kennung meldet |
| Beispielbild zeigt nichts Gemiedenes | bestanden, 105 Gerichte ohne falsches Bild; Tests `testNoPictureOfSomethingAvoided`, `testNewPicturesHideWhatIsVisible` |
| Kalorien nur als Spanne | bestanden, 20.000 Zufallsfälle ohne Einzelzahl; „grobe Schätzung“ steht im Ergebnis und im Besuch |
| Preis und Währung | bestanden für EUR, CHF, USD, JPY, HUF, KWD und leer. Ohne Preis steht keiner da. Ob die KI die Währung richtig liest, ist offen |
| Mehrere Seiten | bis zu drei, alle gehen zusammen an die KI, Recipe:76-79; Rest K6 |
| Bilanz und Verlauf | bestanden: 4.000 Zufallsbestände mit Ändern, Umbenennen und Löschen, 0 Fehler bei Restaurants, guter Wahl, Durchschnitt und „Nr. 1 genommen“ |
| „Heute“ und „Gestern“ | bestanden, 20.000 Fälle in sieben Zeitzonen, 0 Fehler; Rest K5 |
| Bezahlseite: Preis von Apple, Tag der Abbuchung, Erinnerung zwei Tage vorher | bestanden, MenuPaywall `finePrint`, `reminderNote`, `buy` |
| Tests abgeschwächt? | nein. Keiner entfernt, eine Erwartung an das neue Beispiel angepasst („Pollo“ statt „Branzino“). Die vier Proxy-Tests zu `menu` sind grün |

**Verlorene Funktionen:** keine Hauptfunktion. Weggefallen sind die festen Bestell-Tipps auf der Hauptseite und die Begrüßungszeile, dass das Foto an einen KI-Dienst geht (die Zustimmung vor dem ersten Foto sagt es weiter). Kalorien, Sicherheit der Schätzung und Begründung liegen eine Seite tiefer.

## 2. Eigene Liste: 105 Gerichte

Vor der Rechnung geschrieben, Namen in 11 Sprachen: Schalenfrüchte 30, Erdnüsse 10, Gluten 11, Soja 4, Fisch 6, Meeresfrüchte 7, Ei 7, Sesam 5, Sellerie 4, Senf 3, Lupine 1, Sulfite 2, Milch 3, dazu 12 Fallen für Vegetarier (Gelatine, Fischsauce, Schmalz, Brühe). Darunter Pesto, Satay, Tempura, Worcestersauce, Marzipan, Muhammara, Pad Thai, Misosuppe, Vitello tonnato.

| Fall | Ergebnis |
|---|---|
| KI meldet die richtige Kennung | 93 von 93 entfernt; für 12 gibt es keine Kennung (N7) |
| KI vergisst die Kennung | 0 von 105 entfernt, auch nicht die 17, bei denen das Wort im Namen steht („Vitello alle mandorle“, „Rindfleisch mit Erdnusssoße“) |
| KI schreibt den Stoff selbst unter „oft drin“ | 0 von 105 entfernt, das Gericht bleibt „Passt super“ |
| Gericht steht nicht unter den drei Vorschlägen, KI stuft es als „good“ ein | 105 von 105 stehen unter „Passt gut“ (N2) |

Das prüft das Gerät, nicht die KI. Wie oft die KI eine Kennung vergisst, ist nicht messbar, solange der Dienst pausiert. Die letzte Messung (28.11., Freigabesatz) hatte einen Sperrfehler; danach wurde nachgebessert, eine neue Messung liegt nicht vor.

## 3. Mängel

### N1, mittel: Die zweite Prüfung auf dem iPhone sieht nur, was die KI schon gemeldet hat
- **Ablauf:** Erdnussallergie, Karte mit „Chicken Satay“. Vergisst die KI die Kennung, steht das Gericht groß auf dem Teller: „Passt super, aber erst fragen: Erdnüsse bei allen Gerichten unklar“. Unklar ist es hier aber nicht, Satay enthält üblicherweise Erdnuss. Dasselbe, wenn die KI „Erdnuss“ unter „Steht nicht auf der Karte, ist aber oft drin“ schreibt.
- **Ursache:** Models:104 vergleicht nur `contains`. Name, gedruckter Name und `watchOut` werden für Allergien nicht angesehen, für „Mag ich nicht“ schon. Der Kommentar Models:71-74 („Die KI kann sich irren, diese Regel nicht“) stimmt so nicht.
- **Häufigkeit:** nur bei einem Fehler der KI; dann beim Bestellen mit möglichem Schaden. Gemildert, weil die Nachfrage immer dasteht.
- **Lösung:** feste Wortliste je Allergen auf dem Gerät (offene Wörter und klassische Gerichte, Liste oben als Anfang), geprüft an Name, gedrucktem Namen und `watchOut`. Treffer wandert zu „Lieber nicht“ mit Grund „enthält üblicherweise …“. Kein Treffer ändert nichts am Satz „unklar“.
- **Test:** die Liste mit leerem `contains`: kein Gericht mit Treffer bleibt Vorschlag. Gegenprobe: „Muskatnuss“, „Kokosnuss“ und „Butternut“ lösen bei Schalenfrüchten nichts aus.

### N2, mittel: „Alle Gerichte“ empfiehlt ohne deutliche Warnung
- **Ablauf:** „Alle 40 Gerichte ansehen“. Oben „Deine Top 3“, darunter „Passt gut“ mit vielen Namen. Die eingestellte Allergie wird nirgends genannt; nur ganz unten steht grau „Bei Allergien bitte immer beim Personal nachfragen“. „Oft drin: …“ fehlt bei den drei Vorschlägen auch unter „Mehr dazu“. Ein Pesto-Gericht kann bei Nussallergie unter „Passt gut“ stehen.
- **Ursache:** AllDishesView bekommt die Allergien nicht (GerichtZeile:162 ff.); `Vorschlag` und `GerichtDetails` zeigen `watchOut` nicht. Models:95-98 prüft die Liste nur gegen „Mag ich nicht“ und schon entfernte Vorschläge. Gefragt wird die KI bei der Liste nach Ziel und Hunger; „Passt nicht“ nur, wenn es „obviously“ widerspricht (`menu.ts:95`).
- **Häufigkeit:** jedes Mal, wenn jemand mit Allergie die ganze Karte ansieht. Das Leitbild verlangt die Allergie über allen Gerichten.
- **Lösung:** dieselbe Warnzeile wie im Verlauf oben auf die Seite, `watchOut` bei den Vorschlägen, Wortliste aus N1 auch auf die Liste.
- **Test:** Allergie Nüsse, „Trofie al pesto“ als „good“ gemeldet: steht unter „Passt nicht zu deinen Angaben“. Warntext der Seite nennt jede eingestellte Allergie.

### N3, mittel: Allergen-Kürzel der Karte werden nicht ausgewertet
- **Ablauf:** Auf österreichischen und vielen deutschen Karten steht „Schnitzel (A, C, G)“ oder „1, 3, 7“ mit einer Erklärung am Rand. Genau das ist die beste Auskunft. Die Anweisung an die KI erwähnt Kürzel und Erklärung mit keinem Wort, es gibt kein Feld dafür, und die App zeigt keine.
- **Gefahr:** Dieselben Zeichen bedeuten je nach Land anderes. In Österreich ist H Schalenfrüchte und L Sellerie; die Reihenfolge der EU-Liste ergibt 8 für Schalenfrüchte und 9 für Sellerie. In Deutschland stehen Zahlen oft für Zusatzstoffe. Raten ist gefährlicher als Schweigen.
- **Dazu:** Fotos gehen mit 1280 Punkten an die KI, nicht mit 2048 wie vom Kern für kleine Schrift vorgesehen (Recipe:70-82 ohne `sendsFineDetail`; ImagePrep:15-16).
- **Lösung:** Kürzel nur nach der Erklärung auf dem Foto deuten; ohne Erklärung „Kürzel nicht erklärt, bitte fragen“. Neues Feld je Gericht: Kürzel wie gedruckt und Bedeutung laut Erklärung. Ein Treffer entfernt das Gericht; ein fehlendes Kürzel heißt nie „ohne“. `sendsFineDetail: true`, `detail: "high"`.
- **Test:** Proxy-Test auf Regel und Feld. Gerätetest: Kürzel H mit Erklärung „Schalenfrüchte“ entfernt bei Nüssen; H ohne Erklärung entfernt nichts und zeigt den Hinweis. Zwölf Karten mit A bis R, 1 bis 14 und Zusatzstoffen für die spätere KI-Messung.

### N4, mittel: Bau ohne KI-Adresse zeigt die Trattoria als eigenes Ergebnis
- **Ablauf:** Fehlt die Adresse, erscheint zu jedem eigenen Foto „Trattoria da Lucia“ mit Grünkohlsalat und Preis. „Beispiel-Ergebnis (Demo)“ steht nur ganz unten. Der Besuch wird dauerhaft unter Restaurants gespeichert, dort ohne Kennzeichen, zählt für Bilanz und Abzeichen und verbraucht eine von drei Gratis-Karten.
- **Ursache:** MenuewahlApp:11 gibt das Beispiel immer mit, der Kern liefert es (AnalysisClient `analyzeDetailed`), ScanFlow:678 zählt, `saveVisit` fragt nicht nach `isDemo` (MenuResultView:339).
- **Häufigkeit:** nur bei falschem Bau, dann bei jedem Foto. Bei Allergie ist ein fremdes Ergebnis gefährlich.
- **Lösung:** Beispiel nur für Bildschirmfotos (`shotScan`) mitgeben, sonst „Zurzeit nicht möglich, es wurde nichts verschickt“. Beispiele nie speichern oder zählen. Vor dem Hochladen die Adresse prüfen.
- **Test:** ohne Adresse und ohne `shotScan`: Fehler statt Ergebnis, kein Besuch, drei Gratis-Karten übrig.

### N5, mittel: Die Notiz vor dem Foto wird gesendet, aber nicht beachtet
- **Ablauf:** Unter der Kamera steht „Optional: z. B. ‚Nur Vorspeisen‘ oder ‚Ich teile mit jemandem‘“ (`scan.describe`). Der Text geht an unseren Vermittler, aber `userText` in `menu.ts:103` gibt ihn nicht an die KI weiter. Nachgerechnet mit „Nur Vorspeisen, ich vertrage keine Kiwi“: kommt in der Anfrage nicht vor. Viele andere Rezepte haben die Zeile, dieses nicht.
- **Häufigkeit:** immer, wenn jemand das Feld nutzt. Leeres Versprechen; wer dort eine Allergie nennt, wird übergangen.
- **Lösung:** Zeile für `ctx.description` ergänzen, darin genannte Unverträglichkeiten wie Allergien behandeln.
- **Test:** Proxy-Test: die Notiz steht im Anfragetext.

### N6, mittel: Die Zustimmung verschweigt die Allergien
- **Ablauf:** Vor dem ersten Foto heißt es „Gesendet wird dein Foto“. Dass Allergien mitgehen, also Gesundheitsdaten, steht dort nicht, auch nicht unter „Mehr dazu“ („zum Beispiel deine Angaben zum Foto“). Tatsächlich gehen Einschränkungen und Allergien bei jeder Auswertung mit (Models:574-584). `consentNote` ist dafür da, aber leer (Recipe:70-82).
- **Datenschutzseite:** nennt Allergien, aber nicht „Mag ich nicht“, Hunger, Notiz, Land und die Namen früher bewerteter Gerichte. Das Datenblatt in `APP.md` nennt alles.
- **Lösung:** `consentNote`: „Mitgeschickt werden auch dein Ziel, deine Allergien und was du nicht magst.“ Wer schon zugestimmt hat, wird einmal neu gefragt. Datenschutzseite ans Datenblatt angleichen.
- **Test:** `consentNote` ist gesetzt und nennt Allergien in jeder Sprache; jeder Schlüssel aus `context` steht im Datenblatt.

### N7, mittel: Gelatine, Fischsauce, Schmalz und Brühe fehlen bei „vegetarisch“ und „vegan“
- **Ablauf:** Vegetarisch, italienische Karte: „Panna cotta“ kann mit „Passt gut“ empfohlen werden. Gelatine ist weder als Kennung vorhanden (`menu.ts`, `CONTENTS`) noch in der Anweisung erwähnt. Dasselbe gilt für Fischsauce (Som Tam, Kimchi), Schmalz (Frijoles refritos) und Fleischbrühe (Zwiebelsuppe). Als Beispiel steht dort nur Sardelle im Caesar-Dressing.
- **Weil keine Allergie:** Vegetarier sehen keine Warnzeile „bitte fragen“, nur das reine Lob (MenuResultView `header`, `praise`). Der Satz zum Bestellen fragt ebenfalls nicht nach.
- **Häufigkeit:** im Alltag häufig möglich. Ob die KI es von selbst merkt, ist nicht messbar.
- **Lösung:** Kennung `animal_derived` (Gelatine, Schmalz, Brühe, Fischsauce, tierisches Lab) mit Beispielen; bei vegetarisch und vegan verboten. Wortliste aus N1 mitnutzen. Hinweis „Brühe, Gelatine und Schmalz stehen oft nicht auf der Karte“.
- **Test:** die 12 Gerichte der Liste mit der neuen Kennung und nur mit Namen: keines bleibt Vorschlag.

### N8, mittel: Datenschutz-Angaben für Apple unvollständig
- `Resources/PrivacyInfo.xcprivacy` nennt nur Fotos und CA92.1. Es fehlen **C617.1** (der Kern liest Dateidaten, ResultCache:40-41 und 62-65), die **Geräte-Kennung** (`X-Device-Id` geht bei jeder Auswertung mit), **Gesundheit** (Allergien) und **eigene Texte** (Notiz, „Mag ich nicht“).
- **Folge:** falsche Aussage im Store, Ablehnung beim Hochladen möglich.
- **Lösung:** ergänzen, für C617.1 dient GainPlate auf hebc7k als Muster; Angaben im Store gleich ausfüllen. **Test:** Datei im Bau lesen und die Einträge prüfen.

## 4. Kleine Punkte

- **K1:** Die Karte glaubt, dass der Satz der KI jede Allergie nennt (Models:694-695). Nachgerechnet: Nüsse, Sesam und Sellerie eingestellt, der Satz nennt nur Nüsse, die App meldet nichts als fehlend. Die Übersetzung darunter zeigt es dem, der sie liest. Lösung: KI meldet die genannten Allergien zurück, der Rest kommt dazu. Besser: feste Sätze für die zwölf Allergien in den häufigen Sprachen, dann ist auch ohne Satz der KI nichts unübersetzt.
- **K2:** Sortiert das iPhone alle Vorschläge aus („Hier passt nichts“), ist trotzdem eine Gratis-Karte verbraucht, weil vor dem Aussortieren gezählt wird (RootView:46). „Stimmt nicht? Karte neu fotografieren“ kostet ebenfalls eine und lässt den ersten Besuch als doppelten Eintrag stehen.
- **K3:** „Satz zum Bestellen zeigen“ gilt sofort als gewählt und zählt in der Bilanz. Zurücknehmen geht nur durch Löschen des Besuchs. Ein Gericht außerhalb der drei Vorschläge lässt sich nicht eintragen.
- **K4:** Wird dasselbe Gericht einmal gemocht und einmal nicht, gehen beide Angaben an die KI. Der Satz „merkt sich das auf deinem iPhone“ (`taste.footer`) verschweigt, dass die Namen mitgeschickt werden.
- **K5:** Bleibt die App über Mitternacht offen, wird nicht neu gezeichnet; „Heute“ kann stehen bleiben (nur am Quelltext).
- **K6:** Im Verlauf liegt nur das Foto der ersten Seite (MenuResultView `saveVisit`).
- **K7:** Allergien außerhalb der zwölf (Kiwi, Mais, Knoblauch) passen nur unter „Mag ich nicht“; dann fragt der Satz nicht nach. Auch findet das Gerät „Nüsse“ nicht in „Walnusssoße“ und „Ei“ nicht in „Rührei“.
- **K8:** Die neue Anweisung (`short_name`, `main_dislikes`, strenges „Mag ich nicht“, weniger als drei Vorschläge) steht nicht auf hebc7k (`870de4ef4`), von wo der Dienst veröffentlicht wird. Vor der Test-App dort eintragen, zusammen mit N3, N5 und N7.

## 5. Bauaufgabe B1: Sprachen

Nur Deutsch und Englisch, Vorgabe acht. **Es fehlen Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch und Polnisch** in `Resources`, `InfoPlist.strings`, `project.yml` und als Beispielkarte. Wer nur Französisch eingestellt hat, sieht deutsche Texte, während die KI auf Französisch antwortet (AppLanguage `current`). Allergien und „bitte fragen“ in jeder Sprache gegenlesen lassen.

## 6. Nicht prüfbar

- KI-Auswertung: Dienst pausiert. Betrifft Lesen der Karte, Übersetzung, Allergiesatz, Währung und Kürzel. Gilt als „KI ungeprüft“.
- Bau und Tests zu diesem Stand: kein Lauf. Vor der Freigabe ist einer nötig.
- **Wartet auf Fotos:** Warnzeile über Teller und Knopf mit langer Allergieliste und größter Schrift; Bestellkarte mit langem Satz; „Alle Gerichte“; Vorlesen in der Sprache der Karte.

**Reihenfolge für den Bau:** N1, N2 und N7 zusammen (eine Wortliste), dann N3 und N5 (Anweisung, danach K8), N4, N6 mit N8, B1, zuletzt K1 bis K7.

# 28.12., Funktion nach Lauf 1

Stand `08c351a89c1ac7560dfe44047cd81c61516c58f2`, verglichen mit `c52ab73cf`. Unabhängig geprüft: Code gelesen, Models und Wortliste unter Linux übersetzt und nachgerechnet, Proxy-Tests selbst ausgeführt. Der Bericht des Bauers galt als Behauptung.

**Urteil: nicht bestanden. 0 schwer, 2 mittel (M1, M2), 6 klein.** N1 bis N8 sind für eingestellte Allergien, vegetarisch und vegan behoben. Beide mittleren Punkte sind Lücken desselben Themas: Die App lobt ohne jeden Hinweis.

## 1. Eigene Messung der Wortliste

Listen vor dem Öffnen der Wortliste geschrieben: 100 Gerichte, dazu 12 mit Milch, damit alle 14 Allergene vorkommen (Milch und Weichtiere laufen in der App unter „Ohne Laktose“ und „Kein Fisch, keine Meeresfrüchte“). Gemessen wurde der schlechteste Fall: Die KI meldet nichts und nennt das Gericht passend.

| Liste | Erkannt |
|---|---|
| 112 Gerichte gesamt | 101 (90 %) |
| davon Zutat im Namen genannt | 51 von 52 |
| davon klassisches Rezept, Zutat nicht genannt | 50 von 56 |
| davon Zweifelsfälle (Sachertorte, Vermicelles, Printen-Eis, Dom Rodrigo) | 0 von 4 |
| nur die 100 der Vorgabe | 90 von 100 |
| vegetarisch, vegan, Schwein | 34 von 42 |
| 52 harmlose Gerichte, Fehlalarme | 6 |
| Kürzel A bis R mit Legende, gegen jede Allergie | 0 Fehler |
| 108 Legendenwörter in acht Sprachen | 102 |

- **Nicht erkannt:** Bún thịt nướng (Erdnuss), Ribollita, Panzanella (Gluten), Zupa rakowa (Krebs), Frankfurter Grüne Soße, Uitsmijter (Ei), Aligot (Milch); bei Ernährung Fabada, Stamppot met spek, Pierogi ze skwarkami, Cassoulet, Eton Mess, Stegt flæsk, Cochinillo. Rucola mit Parmesan ist eine bewusste Entscheidung des Bauers.
- **Fehlalarme:** Pommes noisette, Nussbraten vom Kalb, Maisbrot, Buttersalat, „Senfreie Rouladen“ (Schreibweise mit einem f), Krabbeltier-Kindereis. Der Bauer meldet 0 von 116; mehrere meiner Namen sind absichtlich heikel.

**Was sieht man bei einem unbekannten Gericht?** (nachgerechnet mit „Zyxwv Spezial“)

| Angabe | Anzeige | Ergebnis |
|---|---|---|
| Feste Allergie | „Passt super, aber erst fragen: Nüsse bei allen Gerichten unklar“, noch einmal über dem Knopf, dazu Frage in der Sprache der Karte | richtig |
| Eigene Allergie (Kiwi) | dieselbe Warnung, Frage auf der Bestellkarte | richtig |
| Vegetarisch, vegan | Lob, darunter „Brühe, Gelatine, Schmalz … Bitte fragen“, dazu Frage auf der Karte | richtig |
| **Kein Schwein** | nur „Passt super“, kein Hinweis, keine Frage | **M2** |
| **Allergie nur in der Notiz** | nur „Passt super“, die Frage der KI wird verworfen | **M1** |

Schwangerschaft und halal bietet die App nicht an.

## 2. Alte Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Gerät prüft selbst | bestanden | Messung oben; Vorschlag und „Alle Gerichte“ urteilen bei allen Namen gleich |
| N2 Warnung in „Alle Gerichte“ | bestanden | GerichtZeile `AllDishesView`, Unpassendes unter „Lieber nicht“, auch im Verlauf |
| N3 Kürzel | bestanden, Rest K-c | ohne Legende „nicht erklärt, bitte fragen“, nie geraten; „ACG“ und „A1“ stimmen |
| N4 Beispiel als eigenes Ergebnis | bestanden | ohne Dienst „Zurzeit nicht möglich“ (RootView, `ScanService.canScan`) |
| N5 Notiz erreicht die KI | bestanden im Versand, Rest M1 | ein einziger Weg (`ScanFlow.analysisContext`) für erstes Foto, Wiederholung und Neuauswertung; `menu.ts` schreibt sie in die Anfrage |
| N6 Zustimmung | bestanden | nennt in acht Sprachen Allergien, Notiz, Hunger, bewertete Gerichte; wer früher zustimmte, wird einmal neu gefragt; Datenschutzseite stimmt |
| N7 Gelatine, Brühe, Schmalz | bestanden | `animal_derived` in Anweisung und Wortliste, Hinweis und Frage |
| N8 Angaben für Apple | bestanden | Gesundheit, eigene Texte, Gerätekennung, C617.1 vorhanden |
| K1 Satz nennt nur einen Teil | bestanden | nur Fisch genannt: Nüsse werden nachgefragt; feste Sätze in acht Sprachen |
| K2 Zählen und doppelter Besuch | bestanden, Rest K-a | siehe 4 |
| K3 bis K6 | bestanden | K5 nur gelesen |
| K7 andere Allergien | bestanden | Kiwi geht mit, Warnung und Frage erscheinen |
| K8 Anweisung auf hebc7k | **offen** | Fassung 2 muss vor der Test-App dorthin |
| B1 acht Sprachen | bestanden | je 290 Texte, keiner fehlt, Platzhalter gleich, acht Beispielkarten lesbar. Allergiewörter gelesen und stimmig, kein Muttersprachler |

## 3. Mittlere Mängel

### M1, mittel: Allergie in der Notiz führt zu Lob ohne Warnung
- **Ablauf:** Im Profil ist keine Allergie eingestellt. Vor dem Foto schreibt man „Meine Tochter hat eine Nussallergie“. Die neue Anweisung verlangt von der KI, das wie eine Allergie zu behandeln und die Frage ans Personal zu schreiben (`menu.ts`, `userText`). Die App wirft diese Frage weg, weil im Profil keine Allergie steht (Models 844 bis 849), zeigt oben nur „Passt super“ und prüft am Gerät nichts.
- **Häufigkeit:** gelegentlich, vor allem beim Bestellen für Kind oder Gast. Nur die allgemeine graue Zeile am Seitenende sagt „Bei Allergien bitte immer nachfragen“.
- **Lösung:** Nennt `allergy_question_names` etwas oder ist die Frage nicht leer, gilt „fragen“ auch ohne Eintrag im Profil: Warnzeile oben und am Knopf, Frage auf der Karte, genannte Kennungen in die Prüfung am Gerät.
- **Test:** Profil leer, Frage und Kennung `tree_nuts` von der KI: Frage steht auf der Karte, Warnzeile erscheint, „Pesto“ fliegt aus den Vorschlägen.

### M2, mittel: „Kein Schwein“ ohne jeden Hinweis
- **Ablauf:** „Kein Schwein“ gewählt, Gericht unbekannt: nur „Passt super“, keine Nachfrage auf der Bestellkarte. `mustAsk` und `diet` kennen Schwein nicht (GerichtZeile `Nachfragehinweise`, MenuResultView `header`). Die Wortliste übersieht bei Schwein Cassoulet, Fabada, Cochinillo asado, Pepperoni Pizza, Grünkohl mit Pinkel und Gyoza. Dann hängt alles an der KI.
- **Häufigkeit:** im Alltag häufig möglich. Speck, Schmalz und Gelatine stehen oft nicht auf der Karte. Gleiche Lücke wie früher N7 bei vegetarisch.
- **Lösung:** Hinweis „Speck, Schmalz und Gelatine stehen oft nicht auf der Karte. Bitte fragen.“ und feste Frage in acht Sprachen wie bei vegetarisch; die Gerichte oben ergänzen.
- **Test:** Schwein und unbekanntes Gericht: Hinweis und Frage vorhanden; die sechs Gerichte werden aussortiert.

## 4. Kleine Punkte

- **K-a, Ersetzen des Besuchs (gelesen, kein Test):** Der alte Besuch wird erst gelöscht, wenn das neue Ergebnis brauchbar ist, und nur ohne Wahl. Misslingt das neue Foto, bleibt er. Doppeltes Löschen habe ich gesucht und nicht gefunden. Rest: Hat man das Restaurant umbenannt und die KI liest wieder einen Namen, geht der eigene Name verloren, obwohl der Kommentar „der Name bleibt“ sagt (MenuResultView 352 bis 356). War schon ein Gericht gewählt, bleiben zwei Besuche. Lösung: eigenen Namen merken und übernehmen; Test mit vier Fällen (umbenannt, gewählt, unbrauchbar, zweimal neu).
- **K-b, „free range“ löscht die Zutat davor:** „Walnuts & free-range chicken salad“ und „Smoked salmon, free range scrambled eggs“ werden nicht erkannt, weil „free“ das Wort davor streicht (Allergenpruefung `ohneVerneintes`). Auf englischen Karten häufig, die Warnung „erst fragen“ bleibt. Lösung: „free range“ vorher herausnehmen.
- **K-c, Wörter fehlen:** „Amendoins“ (Erdnüsse, portugiesische Mehrzahl; die App benutzt das Wort selbst), „Moluscos“, „Lácteos“, „Dairy“, „Hühnerei“. In einer Legende gilt das Kürzel dann als erklärt, es warnt also auch die Kürzelzeile nicht. Die allgemeine Warnung bleibt. Test: jedes Allergiewort der App in jeder Sprache muss die Wortliste treffen.
- **K-d:** „Veggie Pad Thai“ bei Fischallergie: „veggie“ schaltet die Suche nach Fisch ab, Fischsauce ist trotzdem üblich. Bei Allergien sollte „vegetarisch“ im Namen nichts abschalten.
- **K-e:** Fehlalarme aus Abschnitt 1 (Pommes noisette, Nussbraten, Maisbrot, Buttersalat) auf die Ausnahmeliste.
- **K-f:** Übersehene Gerichte aus Abschnitt 1 ergänzen.

## 5. Tests und neue Fehler

- **Geänderter alter Test:** einer (`testRestrictionsRemoveClashingDishesOnDevice`). Das Beispielgericht wurde getauscht, weil Hackfleischsoße jetzt richtig erkannt wird; eine Prüfung kam dazu. Keine Abschwächung.
- **Eigene Rechnung:** 20.000 Tagesfälle, 4.000 Bilanzfälle mit „Etwas anderes gegessen“ und Zurücknehmen, 20.000 Kalorienfälle: 0 Fehler.
- **Proxy:** Tests zu `menu` 9 von 9.
- **Verlorene Funktionen:** keine.

## 6. Nicht prüfbar

- **Laufstand offen:** Beim Nachsehen war 52215050005 noch nicht fertig (App-Bau wartet; „Übersetzungen und Proxy“ rot; laut `check_strings` fehlen Übersetzungen bei Restitu, nicht bei Menüwahl). 52215066742 (Fotos) wartet. Nicht abgewartet.
- **KI ungeprüft:** ob sie Kürzel, Legende, Beschreibung und genannte Allergien richtig liefert. Die Wortliste sieht nur, was die KI abliest.
- **Wartet auf Fotos:** lange Warnzeilen, Bestellkarte mit drei Fragen, größte Schrift, acht Sprachen.
- **Wartet auf den Inhaber:** Name und Anschrift auf der Datenschutzseite.

**Reihenfolge für den Bau:** M1 und M2 zusammen, dann K-b und K-c, danach K-a mit Test, zuletzt K-d bis K-f. K8 vor der Test-App.

# 28.12., Funktion nach Lauf 2

Stand `2bfdcfdb943517add6fe92882969efb5c936cfae`, verglichen mit `08c351a89`. Eigene Notizen vor dem Öffnen von Bericht und Code geschrieben, dann unter Linux gegen den echten Code gerechnet.

**Urteil: nicht bestanden, 1 mittel, 5 klein.** M2 und die sechs kleinen Funde sind behoben. M1 ist in der App richtig gelöst, hängt aber ganz am Vermittlungsdienst: Kommt die Notiz von dort nicht zurück, schweigt die App.

## 1. M1, Notiz: eigene Messung (62 Notizen, acht Sprachen)

| Gruppe | Nur Gerät, KI meldet nichts | KI sagt fälschlich „harmlos“ |
|---|---|---|
| Allergie, auch andere Personen und Tippfehler (35) | 35 fragen | 34 fragen |
| Schwangerschaft (5) | 5 fragen | 5 fragen |
| Vegan, vegetarisch, Schwein, halal (4) | 4 fragen | 4 fragen |
| Harmlos oder verneint (18) | 6 fragen unnötig | 0 fragen |

- **Richtige Zutat:** 32 von 33 Allergie-Notizen mit bekannter Zutat werden genau erkannt. Ausnahme „Kind reagiert auf Ei“: bleibt „erst fragen“, nur bei falscher Entwarnung der KI still (K-1).
- **Verneinung stimmt:** „Keine Allergien“ bleibt ruhig, „Keine Allergien außer Sellerie“ und „Keine Allergie gegen Milch, aber gegen Nüsse“ nennen genau das Richtige.
- **Harmlos ohne Meldung der KI:** „Heute Lust auf Fisch“, „höchstens 15 Euro“, „We delen met zijn tweeën“ und drei weitere zeigen „erst fragen“. Mit richtiger Meldung ist das weg, also kein Dauerzustand.
- Frage auf der Bestellkarte, Verlauf und „Ins Profil übernehmen“ (nur auf Knopfdruck) sind stimmig.

### M1-Rest, mittel: Die App liest die eigene Notiz erst nach dem Umweg über den Dienst
- **Am Kern nachgelesen:** Die Aussage des Bauers stimmt. Der Text liegt als private Angabe im Ablauf (`ScanFlow.swift` 284), geht nur in die Anfrage (657, 658) und steht nicht in `ScanResult`. In `ScanFailure` (204) steht er schon, die App bekommt ihn also nur beim Scheitern. Auf hebc7k ist es genauso.
- **Folge:** Technisch nötig ist der Umweg nicht. Auf hebc7k steht heute eine Anweisung ohne Notiz und ohne `note_check`. Damit zeigt „Meine Tochter hat eine Nussallergie“ bei leerem Profil nur „Passt super“ (nachgerechnet). Mit Fassung 2 rettet nur die Rückfrage der KI. Die App kann nicht merken, dass die Notiz verloren ging.
- **Auch mit Fassung 3:** Der Dienst kürzt auf 300 Zeichen (`index.ts`, `MAX_CONTEXT_VALUE`), das Eingabefeld hat keine Grenze. Eine Allergie am Ende einer langen Notiz fehlt dann bei der KI und in der Rückgabe. Selten.
- **Lösung:** Der Kern gibt den Text im Ergebnis mit, wie schon beim Scheitern: ein Feld `userDescription` in `ScanResult` und eine Zeile beim Erzeugen. Andere Apps merken nichts davon. Menüwahl liest es sofort, die Rückgabe des Dienstes bleibt als zweite Quelle. Das gehört in den Kern-Strang, nicht in den App-Zweig.
- **Bis dahin Bedingung:** Fassung 3 muss veröffentlicht sein, bevor eine Test-App hinausgeht.
- **Test:** Antwort ohne `user_note` und ohne `note_check`, Notiz mit Nussallergie: Warnung, Frage, Pesto fliegt raus. Notiz mit 350 Zeichen und Allergie am Ende ebenso.

## 2. M2, eine Regel: bestanden

- Alle 15 Einschränkungen, bekannt und unbekannt, Karte italienisch, türkisch und deutsch: **0 Fehler**. Gefunden fliegt raus, sonst „erst fragen“ und eine Frage auf der Karte. „Passt“ steht nie allein. Feste Frage zu Schwein in acht Sprachen vorhanden.

**Ist die App noch nützlich?** Vier gewöhnliche Karten mit 48 Gerichten, KI meldet nichts:

| Angabe | Aussortiert | Bleibt mit „erst fragen“ |
|---|---|---|
| keine | 0 | 0, normales Lob bei allen 48 |
| vegetarisch | 20 | 28 |
| vegan | 28 | 20 |
| Gluten | 17 | 31 |
| Laktose | 12 | 36 |
| Ei | 9 | 39 |
| Fisch und Meeresfrüchte | 8 | 40 |
| Nüsse | 0 | 48 |
| Schwein | 2 | 46 |

Ja, noch nützlich: Ohne Einschränkung ändert sich nichts, mit Einschränkung sortiert die App weiter und schreibt die Frage. Der Preis: Mit Einschränkung steht „erst fragen“ an **jedem** übrigen Gericht. Bei Allergien ist das richtig, bei Ernährung manchmal zu viel (K-2).

## 3. Kleine Funde der letzten Runde

| Fund | Ergebnis | Beleg |
|---|---|---|
| K-a Neues Foto | bestanden, mit Test | nachgerechnet: eigener Name, Wahl, Bewertung und Zeit bleiben, auch beim zweiten neuen Foto. Der Test prüft `Visit.ersetzt`; Löschen und Speichern in der Ansicht nur gelesen, in Ordnung |
| K-b „free range“ | bestanden | Walnüsse und Lachs werden erkannt |
| K-c Wörter | bestanden | alle 108 Legendenwörter richtig |
| K-d „Veggie“ | bestanden | zählt bei Allergien nicht mehr |
| K-e Fehlalarme | bestanden | vier genannte weg; von 52 bleiben 2 gesuchte |
| K-f Gerichte | bestanden | 110 von 112 und 41 von 42. Kein Maß für neue Gerichte, der Bauer kannte die Fehlliste |

## 4. Kleine Punkte neu

- **K-1:** „reagiert auf“ und Ähnliches gilt nicht als Verdacht. Als Allergiewort aufnehmen.
- **K-2:** „Vegane Gemüsebowl“ bei vegan zeigt „vegan bei allen Gerichten unklar“, obwohl es auf der Karte steht. Bei vegan und vegetarisch das eigene Wort der Karte anerkennen, etwa „laut Karte vegan“. Nie bei Allergien.
- **K-3:** Bei Schwein und Ernährung stehen drei Warnungen übereinander (oben, unter dem Teller, über dem Knopf). Eine kann weg. Auf den Fotos ansehen.
- **K-4:** Eine nicht verstandene Notiz steht unübersetzt auf der Bestellkarte, etwa deutsch auf einer italienischen. Die Frage der KI hilft, wenn sie da ist. Die App sollte dem Gast sagen, dass der Text nicht übersetzt ist.
- **K-5:** „Erbsensuppe“ wird bei „Kein Schwein“ nicht aussortiert, es bleibt „erst fragen“. Ergänzen.

## 5. Tests, Bau, neue Fehler

- **Alte Tests:** keiner geändert oder abgeschwächt, nur neue dazu.
- **Neue Ansichten:** alle Swift-Dateien der App und Tests durch die Schreibprüfung, 0 Fehler. Nach `a < b, c > (…)` gesucht und die geänderten Ansichten auf Typfehler gelesen: nichts gefunden. Prüflogik unter Linux übersetzt. Einen echten Bau ersetzt das nicht.
- **Texte:** je 304 in acht Sprachen, keiner fehlt; Textprüfung ohne Fehler. **Proxy:** 11 von 11 (Menü und Antwortsprachen).
- **Verlorene Funktionen:** keine.

## 6. Offen

- **Laufstand:** 52218175432: „Übersetzungen und Proxy“ grün, App-Bau wartet. 52218175685 (Fotos) wartet. Nicht abgewartet.
- **KI ungeprüft:** wie gut sie `note_check` füllt. **K8 offen:** Fassung 3 auf hebc7k und veröffentlichen.

**Reihenfolge:** M1-Rest im Kern, dann K-1 und K-2, zuletzt K-3 bis K-5.

# 28.12., Funktion nach Lauf 3

Stand `8047a55994694196b1fb4fb01a6595400e02b030`, verglichen mit `2bfdcfdb9`. Zwanzig neue Notizen vor dem Öffnen von Bericht und Code geschrieben.

**Urteil: nicht bestanden, 1 mittel (neu), 4 klein. Der M1-Rest ist behoben: Mit dem alten Dienst steht bei keiner Allergie-Notiz „Passt“ allein.** Der mittlere Punkt ist beim Beheben von K-2 entstanden.

## 1. Kern-Commit `81a980115`: übernehmen, ja

- **Alle Wege:** Jedes Ergebnis entsteht an genau einer Stelle (`ScanFlow.swift`, `result(ScanResult(…))`), dort kommt die Notiz mit. Damit gilt es für erstes Foto, Wiederholung, Mediathek, Neuauswertung, Rückfrage und Zwischenspeicher. Auswertung im Hintergrund: `PendingScan` trägt sie, beim Öffnen wird sie wieder eingesetzt.
- **Bestehende Aufrufe bleiben gültig:** überall Vorgabe `nil`. Keine App erzeugt `ScanResult` selbst.
- **Nichts gespeichert oder protokolliert:** Das Feld liegt nur im Speicher, der Kern enthält keine Ausgaben ins Protokoll.
- **Einmischen in hebc7k (`870de4ef4`):** gerechnet, kein Konflikt.
- **Vorbehalt:** Die vier Kern-Tests sind nur gelesen und auf Schreibfehler geprüft. Einmischen, sobald „Kern-Tests“ in 52219898822 grün ist.
- **Bekannte Lücke:** `PendingScan.restored` (Auswertung, die eine App selbst gesichert hat, nur GainPlate) liefert `nil`. Kein Schaden, bei Bedarf später ergänzen.

## 2. M1-Rest: behoben

Antwort des Dienstes ohne `user_note` und ohne `note_check`, Profil leer:

| Gruppe | Fragt | Zutat richtig erkannt |
|---|---|---|
| Meine 35 Allergie-Notizen aus Lauf 2 | 35 | 33 von 33 |
| 14 neue Allergie-Notizen | 14 | 3 von 13 |
| Schwangerschaft (6), Ernährung (5) | 11 | 4 von 5 bei Ernährung |
| Harmlos oder verneint (22) | 9 unnötig | |

- **„Passt“ allein bei einer Allergie: 0 von 49.** Lange Notiz über 300 Zeichen ist per Test abgedeckt.
- **Die neuen Formulierungen sind schwerer:** „Gluten makes me sick“ oder „Il latte mi fa male“ führen zu „erst fragen“ und stehen im Wortlaut auf der Karte, sortieren aber nichts aus.
- **Rest L-1, klein:** Meldet die KI dazu fälschlich „harmlos“, schweigt die App bei 10 der 14 neuen Notizen („Peanuts could kill my son“, „Notfallset dabei, Erdnuss!“). Dafür müssen beide irren. Lösung: Steht eine Zutat der festen Liste in der Notiz und ist der Satz nicht sicher ein Wunsch, darf die KI nicht entwarnen. Dazu Wörter wie krank, sick, malade, male, mal, ziek, schwillt.
- **Verlauf:** Bei 82 von 82 Notizen ergibt der gespeicherte Besuch dasselbe wie das Ergebnis, obwohl der Wortlaut meist wegfällt.

## 3. Mittlerer Mangel

### L-2, mittel: „laut Karte vegan“, obwohl nur die Mayo vegan ist
- **Ablauf:** Vegan eingestellt. Die Karte nennt „Rindfleischburger mit veganer Mayo“. Die App zeigt „Passt super, laut Karte vegan“, ohne „erst fragen“ und ohne Frage auf der Bestellkarte. Nachgerechnet, ebenso bei „Salat mit Feta und veganem Dressing“, „Pommes mit veganer Aioli“, „Steak mit vegetarischer Beilage“ (vegetarisch), „Bacon Burger mit veganem Käse“ (kein Schwein) und „Bowl (kann vegan)“.
- **Ursache:** Das Wort zählt an jeder Stelle im Namen (`Allergenpruefung.ernaehrung`). Es schaltet zugleich die Wortliste ab, darum fällt nicht einmal „Rindfleisch“ auf.
- **Häufigkeit:** Vegane Soßen und Beilagen stehen heute oft auf Karten. Nur die KI hält das Gericht dann noch zurück. Bis Lauf 2 stand dort wenigstens „erst fragen“. Allergien sind nicht betroffen.
- **Lösung:** Nur zählen, wenn das Wort nicht hinter „mit, with, con, avec, com, met, z“ oder „und“ steht und der Name kein offenes Tierwort enthält; „kann“ und ein Fragezeichen gelten wie „auf Wunsch“. Sonst „erst fragen“. Dieselbe Regel für das Abschalten der Wortliste.
- **Test:** die sieben Namen oben plus „Vegan Burger“ und „Vegane Gemüsebowl“, die weiter „laut Karte vegan“ zeigen.

## 4. Gratis-Versuch, wenn nur die Notiz alles aussortiert

**L-3, klein, aber mit falscher Aussage.** Nachgerechnet mit „Ich habe Zöliakie, keine Milch“ und drei unpassenden Vorschlägen beim alten Dienst: Der Versuch zählt (`countsAsScan` bekommt nur die Antwort, nicht die Notiz, RootView). Auf der Seite steht zugleich „Diese Karte zählt nicht als Gratis-Auswertung“.
- **Häufigkeit:** selten, weil die KI mit Fassung 3 selbst aussortiert und die Kennungen meldet; dann zählt er nicht.
- **Lösung:** im Kern eine zweite, freiwillige Prüfung, die auch die Notiz bekommt, Vorgabe wie bisher. Bis dahin den Satz auf der Seite nur zeigen, wenn wirklich nicht gezählt wurde.
- **Test:** Antwort ohne Meldung, Notiz sortiert alles aus: Zähler bleibt stehen.

## 5. Die fünf kleinen aus Lauf 2

| Punkt | Ergebnis |
|---|---|
| K-1 „reagiert auf“ | bestanden, bleibt auch bei Entwarnung der KI eine Warnung |
| K-2 „laut Karte vegan“ | Ziel erreicht, dabei L-2 entstanden |
| K-3 drei Warnungen | bestanden (gelesen): Ernährung einmal, Allergie zweimal; Wirkung auf Fotos ansehen |
| K-4 unübersetzte Notiz | bestanden: „Notiz des Gastes im Wortlaut“ in der Sprache des Lokals, dem Gast wird es gesagt; Kiwi, Knoblauch und 23 weitere werden übersetzt |
| K-5 Erbsensuppe | bestanden |

**Tests:** Ein alter Test bekam andere Beispiele (Kiwi und Knoblauch gegen Quitte und Rhabarber), weil die App die ersten beiden jetzt erkennt; dafür gibt es einen strengeren neuen. Keine Abschwächung. Wortliste, Kürzel, Legenden und Zufallsrechnungen unverändert ohne Fehler. Schreibprüfung der geänderten Swift-Dateien und Suche nach `a < b, c > (…)`: nichts. **Verlorene Funktionen:** keine.

## 6. Zwischenspeicher: was zu ändern ist

**Wie es ist** (`ResultCache.swift`, `AnalysisClient.swift`): Der Kern legt jede Antwort des Dienstes unverändert auf dem iPhone ab, höchstens 80 Stück. Die Notiz selbst steht nur dann darin, wenn der Dienst sie zurückschickt.

1. **Dienst:** `user_note` aus `menu.ts` entfernen (Schema, Anweisungszeile, `finalize`) und den Test anpassen. Fassung 3 ist noch nicht veröffentlicht, die Nummer kann bleiben. Die App braucht das Feld vom Dienst nicht mehr; im eigenen Besuch bleibt es. **Vorher L-3 bedenken:** Danach hängt das Zählen allein an `note_check`.
2. **Es bleiben Gesundheitsangaben in der Antwort:** `note_check` (Allergie, Schwangerschaft) und die Frage ans Personal. Das Entfernen des Wortlauts reicht also nicht, die Seite muss die Antworten nennen.
3. **„Bis zu 14 Tage“ stimmt heute nicht (L-4, klein, Kern):** Nach 14 Tagen wird eine Antwort nicht mehr benutzt, aber **nicht gelöscht**. Sie bleibt liegen, bis 80 neuere da sind oder alles gelöscht wird. Vor dem Satz auf der Seite muss der Kern alte Dateien beim Speichern und beim Start entfernen. Test: Datei mit altem Datum ist danach weg.
4. **„Alle Daten löschen“ leert den Zwischenspeicher:** ja. `CoreSettingsView` ruft `core.resetOnboarding()`, dort steht `ResultCache.clear()`. Einen einzelnen Besuch zu löschen oder die Zustimmung zurückzunehmen, leert ihn nicht; das gehört in den Satz.
5. **Betrifft alle Apps:** ja, der Zwischenspeicher liegt im Kern. Keine der 28 Datenschutzseiten erwähnt ihn. Alle 28 Apps haben einen Löschweg des Kerns.
6. **Vorschlag für die Seiten:** „Damit dasselbe Foto dasselbe Ergebnis bringt, bleiben die Antworten bis zu 14 Tage auf deinem iPhone, auch was darin über deine Angaben steht. ‚Alle Daten löschen‘ entfernt sie sofort.“

## 7. Offen

- **Laufstand:** 52219898822: Texte und Proxy grün, Kern-Tests und App-Bau warten. 52219760127 (Fotos) wartet. Nicht abgewartet.
- Kern-Änderung, Ansichten und App sind noch nie auf einem Mac gebaut. Echte Antworten der KI und Muttersprachler fehlen.

**Reihenfolge:** L-2, dann im Kern L-4 und der Zusatz zu L-3, danach `user_note` entfernen und Seiten ergänzen, zuletzt L-1.

# 28.12., Funktion nach Lauf 4

Stand `b7666d18b` gegen `8047a5599`. Unter Linux mit eigenen Listen nachgerechnet, dazu gelesen. Kein Mac-Bau, keine echte Antwort der KI.

**Ergebnis: 0 schwer, 1 mittel (L-2-Rest), 3 klein. L-1, L-3 und L-4 behoben. Kern-Commits: dreimal JA, sobald die Kern-Tests grün sind.**

## 1. L-1 bis L-4

| Punkt | Ergebnis |
|---|---|
| L-1 KI entwarnt | **behoben**: 24 von 24 neuen Allergie-Notizen fragen, auch wenn die KI „harmlos“ meldet; alte Listen 0 still |
| L-2 „laut Karte vegan“ | **Beispiele behoben**, die Lücke besteht bei „vegan erhältlich“ weiter (siehe L-2-Rest) |
| L-3 Gratis-Versuch | **behoben**: sortiert nur die Notiz alles aus, zählt der Versuch nicht |
| L-4 alte Antworten | **behoben**: 14,1 Tage alt ist weg, 13,9 Tage alt bleibt |

**Gezählt mit eigenen, neuen Namen und Notizen**

| Liste | Ergebnis |
|---|---|
| 30 Namen, die nicht „laut Karte“ heißen dürfen | 2 zu Unrecht, 25 heraus, 3 „erst fragen“ |
| 22 Namen, die wirklich ganz vegan oder vegetarisch sind | 0 unnötige Nachfragen, 0 heraus |
| 32 Namen „vegan erhältlich“, „vegane Variante“ mit Komma oder Klammer | 0 zu Unrecht, 24 heraus, 8 „erst fragen“ |
| dieselben 32 ohne Satzzeichen | **27 zu Unrecht „laut Karte vegan“** |
| 16 Legendentexte, die „nur auf Bestellung“ oder „oder“ meinen | **12 zu Unrecht**, 4 „erst fragen“; „V = vegan“ bleibt richtig |
| 18 harmlose Wünsche | 17 fragen unnötig (bewusst schwere Liste: meist Lust auf Fisch, Käse, Garnelen) |

Die zweite Liste habe ich nach dem ersten Fund gezielt auf diese Lücke geschrieben; 27 von 32 ist also kein Alltagswert.

**Was der Nutzer am Ende noch bekommt (Nr. 27):** vier Karten mit je 12 Gerichten. Es bleiben bei vegan 20 von 48, vegetarisch 28, ohne Schwein 46, glutenfrei 31, laktosefrei 36, Nüsse 48. Das ist gleich viel wie nach Lauf 3. Fast alle tragen „erst fragen“, weil normale Karten selten „vegan“ schreiben. Auf einer Karte mit drei benannten veganen Gerichten stehen diese ruhig als „laut Karte vegan“, zwei weitere mit „erst fragen“. Ohne Einschränkung und ohne Notiz fragt nichts.

## 2. Mittlerer Mangel

### L-2-Rest, mittel: „laut Karte vegan“, obwohl das Gericht nur vegan bestellt werden kann
- **Ablauf:** Vegan eingestellt. Die Legende erklärt „V = vegan erhältlich“ oder „vegane Variante“, das Gericht trägt „V“. Die App zeigt „laut Karte vegan“ ohne Nachfrage. Wer normal bestellt, bekommt das Gericht mit Milch oder Ei. Ebenso bei Namen ohne Satzzeichen: „Pizza Funghi vegan erhältlich“, „Pancakes make it vegan +2“, „Crêpe complète version végane“.
- **Ursache:** Die Regel kennt eine Liste gefährlicher Wörter („auf Wunsch“, „option“, „kann“). „erhältlich, bestellbar, Variante, Version, zubereitbar, make it, ask for, verkrijgbaar, wersja“ fehlen. Das ist der Fall aus ABLAUF Nr. 23.
- **Häufigkeit:** Solche Legenden und Zusätze sind auf heutigen Karten üblich. Mit Klammer oder Komma im Namen passiert es nicht. Die KI kann das Gericht noch zurückhalten. Allergien sind nicht betroffen.
- **Lösung:** Umgekehrt bauen. Eine Legende zählt nur, wenn sie allein aus „vegan“ oder „vegetarisch“ und Wörtern der Liste `reineAngabe` besteht. Im Namen zählt das Wort nur ganz vorn oder ganz hinten im ersten Teil, und die fehlenden Wörter kommen zu `wahlweise`. Sonst „erst fragen“.
- **Test:** die Beispiele oben, dazu „V = vegan“, „Vegan Burger“ und „Linsencurry vegan“, die ruhig bleiben.

## 3. Kleine Mängel

- **K-1, Wünsche mit einem Lebensmittel:** „Heute Lust auf Fisch“ oder „Ich liebe Käse“ setzt „erst fragen“ an jedes Gericht, und auf der Bestellkarte steht der Wunsch als Frage ans Personal. Nicht gefährlich, aber lästig; die Beispiele der App („Nur Vorspeisen“) sind nicht betroffen. Lösung: feste Wunschwörter („Lust auf“, „ich liebe“, „craving“, „envie de“, „voglia di“) nur dann als harmlos werten, wenn sonst nichts Unbekanntes in der Notiz steht. Test: meine 17 Wünsche ruhig, meine 24 Allergie-Notizen fragen weiter.
- **K-2, Allergie erkannt, Zutat nicht:** Bei 12 von 24 neuen Notizen („Senf bringt mich um“, „Finger weg von Erdnüssen“) fragt die App, sortiert aber nichts aus, wenn die KI die Allergie nicht meldet. Lösung: „bringt mich um“, „Finger weg“, „Lebensgefahr“, „Durchfall“, „Notaufnahme“, „keine Luft“, „kribbeln“, „jeuk“, „comichão“ ergänzen. Test: diese 12.
- **K-3, vegan mögliche Gerichte fallen weg:** „Kürbisrisotto (vegan bestellbar)“ wird für Veganer aussortiert, obwohl die Karte es anbietet; 24 von 32 Namen. Bei „auf Wunsch vegan“ war das schon vorher so. Lösung: „erst fragen“ mit dem Satz „laut Karte vegan möglich“. Test: Gericht bleibt und fragt.

## 4. Die zwei umgedrehten Tests

**Richtig, nicht abgeschwächt.** „Heute gern Fisch“ und „Romantischer Jahrestag“ mit KI „harmlos“ mussten früher schweigen und müssen jetzt fragen. Das folgt aus der Regel „Die KI darf nur verschärfen“. Neu ist zugleich geprüft, dass „Nur Vorspeisen“ ruhig bleibt. Der Preis steht unter K-1.

## 5. Kern-Commits für alle 28 Apps

| Commit | Urteil | Grund |
|---|---|---|
| `a513771eb` Sicherung | **übernehmen JA** | nimmt nur den Ordner der Antworten aus der Geräte-Sicherung |
| `020271c3b` Löschen | **übernehmen JA** | nach `a513771eb`; Löschen nachgerechnet |
| `ebf03ef63` Zählen mit Notiz | **übernehmen JA** | nach `81a980115`; ab Werk aus, die Aufrufe der anderen Apps bleiben unverändert |

Bedingung für alle drei: **Kern-Tests einmal grün**, sie sind noch nie gelaufen. In der Reihenfolge `81a980115`, `a513771eb`, `020271c3b`, `ebf03ef63` gehen sie ohne Konflikt auf den Hauptstand `870de4ef4`.

- **Löscht er wirklich nach 14 Tagen?** Ja, beim Start der App und bei jeder Auswertung. Bleibt die App ungeöffnet, liegen die Antworten länger; die Seite sagt das.
- **Geht etwas verloren?** Nein. Abgelaufene Antworten wurden schon bisher nicht mehr benutzt. Keine App greift selbst auf den Ordner zu; Verlauf und Besuche liegen getrennt.
- **Bleibt nach der Rücknahme etwas zurück?** Im Zwischenspeicher nichts. Auch eine Antwort, die erst danach eintrifft, wird nicht abgelegt. Gespeicherte Besuche bleiben, das ist gewollt. GainPlate und Entdeckerfuchs nutzen denselben Weg.
- **Stimmt der Satz auf der Datenschutzseite?** Ja, in allen acht Sprachen gleich. Eine Feinheit ohne Mangel: Kehrt die App nach 14 Tagen nur aus dem Hintergrund zurück, löscht sie erst beim nächsten Foto. Sauber wäre, auch beim Zurückkehren zu löschen.
- **Neuer Versuch nach Rücknahme und neuer Zustimmung:** vertretbar. Wer zurücknimmt, will die Antworten weg haben, und das Foto wird wirklich neu ausgewertet. Es trifft nur Nutzer ohne Abo mit demselben Foto. Ein Satz am Knopf wäre freundlich, ist aber keine Bedingung.
- Die anderen 27 Datenschutzseiten nennen den Zwischenspeicher noch nicht. Der Satz gehört beim Übernehmen dort hinein.

## 6. Dienst ohne `user_note`

**Kein Fehler in älteren Fassungen.** Das Feld ist in der App freiwillig. Die Fassung aus Lauf 2 liest eine Antwort ohne das Feld, nachgerechnet, und fragt weiter, wenn `note_check` die Allergie meldet. Dort fehlt dann nur das eigene Lesen der Notiz am Gerät. Ab Lauf 3 kommt die Notiz aus dem Kern. Veröffentlicht ist bisher keine Fassung.

## 7. Tests und offen

- Proxy 11 von 11 (Menü und Sprachen), Übersetzungen in Ordnung, Schreibprüfung der geänderten Swift-Dateien ohne Fehler. Schweinefleisch, Verlauf und Rechnungen wie nach Lauf 3. **Verlorene Funktionen:** keine.
- Läufe nur angesehen: 52258647057 Texte und Proxy grün, Kern-Tests und App-Bau warten. 52258662898 Fotos warten.
- Echte Antworten der KI und Muttersprachler fehlen weiter.

**Reihenfolge:** L-2-Rest, dann Kern-Tests abwarten und Kern übernehmen, danach K-3, K-2, K-1.

# 28.12., Funktion nach Lauf 5

Stand `5684c0323` gegen `b7666d18b`. Unter Linux mit eigenen, vorher geschriebenen Listen nachgerechnet, dazu gelesen. Ansichten nur gelesen, kein Mac-Bau, keine echte Antwort der KI.

**Urteil: am Quelltext nicht bestanden. 0 schwer, 1 mittel (N-1), 4 klein.** L-2-Rest ist bei den üblichen Legenden behoben, K-2 und K-3 sind deutlich besser. K-1 lässt neue Allergie-Notizen still durch.

## 1. Erste Messung mit neuen Listen in acht Sprachen

| Liste | Ergebnis |
|---|---|
| 37 Namen, die nicht „laut Karte“ heißen dürfen | **3 zu Unrecht** |
| 18 Legenden, die nicht „laut Karte“ heißen dürfen | **1 zu Unrecht** („veganizable“) |
| 19 wirklich vegane oder vegetarische Namen | 1 fragt unnötig, 1 fällt weg |
| 16 Legenden, die wirklich vegan meinen | 3 fragen unnötig |
| 23 Namen, die vegan nur anbieten (Teil der 37) | 8 „vegan möglich“, 8 „erst fragen“, 4 weg, 3 zu Unrecht „laut Karte“ |
| 50 Notizen mit Allergie oder Unverträglichkeit (Ironie, Tippfehler, gemischte Sprachen) | **0 still**, 35 fragen nur, 15 sortieren aus |
| 26 harmlose Wünsche | 8 fragen unnötig |
| 12 Notizen „keine Allergien“, „vertrage ich gut“ | 9 still, 2 fragen, 1 sortiert falsch aus |

Danach habe ich gezielt nach Lücken in K-1 gesucht (54 Notizen): **12 bleiben still.** Das ist kein Alltagswert, zeigt aber das Muster von N-1. Meine Listen aus Lauf 4: „laut Karte“ zu Unrecht 0 von 30 (vorher 2), Namen „vegan erhältlich“ ohne Satzzeichen 1 von 32 (vorher 27), Legenden 0 (vorher 12).

## 2. Mittlerer Mangel

### N-1, mittel: Notiz mit Unverträglichkeit geht still durch
- **Ablauf:** „Ich möchte laktosearm essen“, „Quiero deslactosado“, „Ich möchte käselos essen“, „Vorrei senzaglutine“, „Ich möchte Milchersatz“: Die App hält das für Lust auf Milch, Käse oder Gluten. Sie fragt nicht und sortiert nichts aus. Ebenso „Ich liebe Fisch 🤢“ und „Ich mag Käse 🚫“. In Lauf 4 fragte sie bei allen fünf Sätzen und beim nachgerechneten Fisch-Beispiel noch.
- **Älter, dieselbe Folge:** „Ik wil notenvrij eten“, „visvrij“ und „Mam ochotę na bezmleczne“ waren schon in Lauf 4 still. Nachgerechnet: Mit „notenvrij“ steht beim Walnusskuchen „Passt super“, ohne jede Frage.
- **Ursache:** Ein Wort gilt als Lebensmittel, sobald eines darin steckt (`istZutat`, benutzt in `istNurWunsch`). Was sonst im Wort steht, zählt nicht. Bei „notenvrij“ wird „frei“ erkannt, die Zutat aber nicht, und die Notiz gilt trotzdem als harmlos.
- **Häufigkeit:** „notenvrij“, „laktosearm“, „bezmleczne“ und „deslactosado“ sind übliche Wörter. Meldet die KI die Unverträglichkeit, wird gefragt. Es müssen also beide irren, aber genau dafür liest das iPhone die Notiz selbst.
- **Lösung:** Als Wunsch zählt nur ein Wort, das ganz aus einer festen Liste stammt (Fisch, Käse, Garnelen …), nicht ein Wort, in dem es steckt. Jedes „-frei, -vrij, -los, -arm, -ersatz, bez-, des-, senza-“ und jedes Bildzeichen führt zu „erst fragen“. Ein Wort mit „frei“ ohne erkannte Zutat ist nie harmlos.
- **Test:** die Beispiele oben müssen fragen, „Heute Lust auf Fisch“ und „Ik hou van kaas“ bleiben still.

## 3. Kleine Mängel

- **N-2, „laut Karte vegan“ bei seltenen Angebotswörtern:** „veganizable“ und „veganisierbar“ (auch in Klammern und als Legende), „Burger végan sur commande“, „Gnocchi vegani a scelta“, „Żurek do wyboru wegański“, „Pizza se hace vegana“ (diese nur ohne Satzzeichen). Klein, weil selten; in der Legende zählt sonst nur der reine Wortlaut. Lösung: nur die echten Formen von „vegan“ zulassen, nicht jeden Wortanfang; „commande, scelta, wyboru, hace, fa“ ergänzen. Test: diese Beispiele.
- **N-3, Bestellkarte bei Allergie und veganer Fassung:** Erst steht „Enthält dieses Gericht Nüsse?“, danach die Bitte um die vegane Fassung. Veganer Ersatz ist oft aus Cashew, Mandel oder Soja. Das Personal kann die Allergiefrage für das normale Gericht beantworten. Lösung: zuerst die vegane Fassung nennen, dann fragen „Enthält diese Fassung …?“. Test: vegan und Nussallergie, Reihenfolge und Wortlaut in acht Sprachen.
- **N-4, wirklich Veganes verliert:** Die übliche englische Legende „suitable for vegans“ sowie „für Veganer geeignet“ und „vegane Speisen“ führen jetzt zu „erst fragen“; in Lauf 4 zählten sie. „Veganes Gulasch mit Semmelknödeln“ fällt ganz weg, das war schon vorher so. Lösung: „suitable, for, geeignet, für, Speisen“ in die reinen Angaben. Test: diese drei Legenden.
- **N-5, zu Unrecht ausgesiebt:** „Kein Problem mit Milch“, „Fischallergie habe ich nicht“, „Käse bringt mich nicht um“, „Nüsse vertrage ich gut“ und „Quiero queso que no pica“ (nicht scharf) sortieren die Zutat aus. Die drei davon, die ich mit Lauf 4 verglichen habe (Milch, Fischallergie, „no pica“), taten das schon dort. Ungefährlich, kostet aber Auswahl. Lösung: Verneinung hinter der Zutat lesen, „pica“ streichen. Test: diese fünf.

## 4. Die Fragen im Einzelnen

- **K-1, heikle Sätze:** „Fisch bitte nicht, sonst Notaufnahme“, „Ich liebe Fisch, aber er liebt mich nicht“, „Love cheese, cheese hates me“ und „Ich mag kien Fisch“ fragen alle. Still wird es nur nach dem Muster von N-1. Meldet die KI „ja“ oder „unsicher“, wird immer gefragt.
- **K-2:** „Keine Allergien“ in acht Sprachen und „Ich habe keine Nussallergie“ bleiben still. „Meine Freundin hat eine Nussallergie, ich nicht“ sortiert Nüsse aus. Das ist gewollt, die Notiz gilt auch für andere am Tisch. Falsche Treffer: N-5.
- **K-3:** Pizza mit Milch-Kürzel und „V = vegan erhältlich“ bleibt für Veganer mit „laut Karte vegan möglich, bestell es so“. Bei Milchallergie fliegt sie heraus, auch wenn jemand zusätzlich vegan isst. „Vegetarisch möglich“ reicht für Veganer nicht.
- **Bestellkarte:** Die Bitte um die vegane Fassung steht in der Sprache des Lokals und endet mit „Geht das?“. Allergie, Kiwi und unklare Notiz stehen weiter als eigene Frage dabei. Auf dem Schirm geht „erst fragen“ vor. Offen ist nur N-3.

## 5. Nutzen, Tests, Offenes

- **Nutzen (Nr. 27):** unverändert gut: von 48 Gerichten bleiben vegan 20, vegetarisch 28, ohne Schwein 46, glutenfrei 31, laktosefrei 36, Nüsse 48. Dazu kommen Gerichte, die die Karte vegan anbietet. Bei Wünschen fragt die App seltener (meine Liste aus Lauf 4: 9 statt 17 von 18).
- **Verlorene Funktionen:** keine, bis auf die Legenden in N-4. Keine alte Testzeile entfernt oder abgeschwächt.
- **Typfehler-Muster** `a < b, c > (…)`: nichts gefunden. Schreibprüfung der geänderten Dateien ohne Fehler, Übersetzungen OK, Proxy 12 von 12 (Menü und Sprachen).
- **Läufe nur angesehen:** 52263970737 Texte und Proxy grün, App-Bau wartet, Kern-Tests übersprungen (kein Kern geändert). 52263969046 Fotos warten.

**Reihenfolge:** N-1, dann N-2 und N-3, danach N-4 und N-5.

# 28.12., Funktion nach Lauf 6

Stand `027d961c1` gegen `5684c0323`. Unter Linux mit eigenen Listen nachgerechnet, die vor dem Lesen des Berichts geschrieben waren, dazu gelesen. Ansichten nur gelesen, kein Mac-Bau, keine echte Antwort der KI.

**Urteil: am Quelltext bestanden. 0 schwer, 0 mittel, 3 klein.** N-1, N-3 und N-5 sind behoben, N-4 bis auf zwei Wendungen. N-2 ist klein geworden, aber nicht null.

## 1. Erste Messung, acht Sprachen

| Liste | Ergebnis |
|---|---|
| 72 Notizen mit Allergie, Unverträglichkeit oder Ähnlichem (Zusammensetzungen, Bildzeichen, Tippfehler, gemischte Sprachen) | **0 still**, 27 sortieren aus, 45 fragen |
| 10 zweideutige Notizen („Milch kein Problem, aber Ei schon“) | **0 still**, 8 sortieren aus, 2 fragen |
| 60 weitere, gezielt gegen die Regel | **1 still** („Ich möchte Käse . . .“, kein echter Befund) |
| 25 reine Wünsche | 9 fragen unnötig |
| 15 Notizen „keine Allergien“, „vertrage ich“ | 7 still, 7 fragen, 1 sortiert aus („Milch vertrage ich“) |
| 50 Namen, bei denen nur ein Teil vegan ist | **6 zu Unrecht „laut Karte vegan“**, 41 fragen, 3 weg |
| 30 wirklich vegane Namen | 27 richtig, 1 fragt, 2 fallen weg |
| 15 Legenden, die nicht „vegan“ heißen | **0 zu Unrecht** |
| 13 Legenden, die es heißen | 11 richtig, 2 fragen („vegan friendly“, „vegane Küche“) |

Meine Listen aus Lauf 4 und 5 enthalten keine falsche Beruhigung mehr. Die zwölf stillen Notizen aus Lauf 5 fragen jetzt oder sortieren aus.

## 2. N-1: Die Grundregel hält

Still bleibt eine Notiz mit Lebensmittel nur, wenn jedes Wort ganz in der Liste einer Sprache steht und das Wunschwort davor steht. Verneinungen und Ersatzwörter stehen dort nicht. Ein unbekanntes Wort fragt also immer, auch wenn es niemand vorhergesehen hat. Das ist die Umkehrung aus ABLAUF Nr. 23 und hängt nicht mehr an einer Liste gefährlicher Wörter. **Rest:** nur was man aus dem Wortlaut nicht lesen kann, etwa reine Ironie ohne weiteres Wort. Die Liste darf wachsen, aber nur um Lebensmittel und Wunschwörter.

## 3. N-2: nur ein Teil ist vegan

**Klein.** Zu Unrecht „laut Karte vegan“ heißen: „Veganer Boden Pizza Salami“, „Veganer Aufstrich Brotkorb“, „Veganes Pesto Gnocchi“, „Vegan crust margherita“, „Vegan pesto gnocchi“, „Ciasto krem wegański“.

- **Häufigkeit:** 6 von 50 bei einer gezielt schweren Liste, ohne Komma oder Bindewort. Übliche Schreibweisen wie „Burger mit veganer Mayo“, „Pommes vegane Mayo“, „Pizza Margherita veganer Teig“ fragen richtig.
- **Was es abfängt:** Meldet die KI Milch, Ei oder Fleisch, fliegt das Gericht heraus. Steht „Mozzarella“ oder „Parmesan“ in der gedruckten Beschreibung, wird gefragt. Beides nachgerechnet. Falsch wird es nur, wenn der Name so gebaut ist, die Beschreibung schweigt und die KI nichts meldet.
- **Allergien:** nicht betroffen. „Vegan mozzarella panini“, „Veganes Rührei“ und „Tarte maison pâte végane“ fliegen bei Milch-, Ei- und Glutenproblemen heraus. „Kein Schwein“ ist dagegen wie vegan betroffen.
- **Kann die Wortliste es verlässlich?** Nein. Jede neue Liste fand Lücken, beim Bauer zuletzt 2 von 24, bei mir 6 von 50.
- **Kleinste Grundregel:** Zusätzlich zur jetzigen Prüfung bleibt „laut Karte vegan“ nur dann ohne Nachfrage, wenn
  1. „vegan“ für sich steht, in Klammern, nach einem Komma oder als Legende, **oder**
  2. neben „vegan“ bis zum ersten Bindewort nur **ein** weiteres Wort steht („Veganer Bohneneintopf“, „Paella vegana“).

  Sonst heißt es „auf der Karte steht vegan, kurz nachfragen“. Mit den Listen überschlagen: 0 von 50 falsch. Der Preis: 5 von 30 echten Namen fragen zusätzlich („Vegane Pizza Margherita“, „Vegan banana bread“).
- **Test:** die sechs Namen fragen, „Vegan Burger“ und „Linsencurry (vegan)“ bleiben ruhig.

## 4. N-3 bis N-5

- **N-3 bestanden.** Erst die vegane Fassung, dann „Enthält diese Fassung …?“, auch bei Kiwi, Schwangerschaft und unklarer Notiz, und in derselben Reihenfolge beim Vorlesen. Meldet die KI eine weitere Allergie, steht sie mit im Satz. Bei einem japanischen Lokal steht die Bitte in der eigenen Sprache, der Satz der KI danach.
- **N-4 bestanden** bis auf „vegan friendly“ und „vegane Küche“. „Für Vegetarier und Veganer“ zählt nur als vegetarisch, das ist richtig.
- **N-5 bestanden.** „Kein Problem mit Milch“, „Fischallergie habe ich nicht“ und „queso que no pica“ sortieren nichts mehr aus und fragen weiter.

## 5. Weitere kleine Mängel

- **O-1, vegane Gerichte fallen weg:** „Veganes Gulasch mit Semmelknödeln“ und „Mousse au chocolat végane“ werden für Veganer aussortiert, obwohl die Karte sie vegan nennt. 2 von 30. Lösung: Heißt das ganze Gericht vegan, dürfen Wörter, die nur üblicherweise Ei oder Milch enthalten, nachfragen, aber nicht aussortieren. Offen genanntes Fleisch oder Käse sortiert weiter aus. Test: beide bleiben mit „erst fragen“, „Vegane Bowl mit Hähnchen“ fliegt heraus.
- **O-2, freundliche Bildzeichen und häufige Wünsche fragen:** „Nur Vorspeisen 🙂“, „Ich liebe Käse 😍“, „Lust auf Fisch 🐟“, „Lust auf Käsespätzle“, „I love cheesecake“, „I want shrimp“. Vorher war „Nur Vorspeisen 🙂“ ruhig. Lösung: eine kurze feste Liste eindeutig freundlicher Zeichen (🙂 😊 😍 😋 ❤️) erlauben, die Speisenliste um Käsekuchen, Käsespätzle, Fischsuppe, cheesecake und „i want“ ergänzen. Kein Tierzeichen und nichts Trauriges aufnehmen. Test: diese ruhig, „Fisch 🤢“ und „🐟❌“ fragen.

## 6. Nutzen, Tests, Offenes

- **Nutzen (Nr. 27):** unverändert, von 48 Gerichten bleiben vegan 20, vegetarisch 28, ohne Schwein 46, glutenfrei 31, laktosefrei 36, Nüsse 48. Angebote wie „vegan auf Anfrage“ erkennt die App besser: 15 statt 8 von 23 aus meiner Liste zu Lauf 5.
- **Tests:** keine alte Zeile entfernt oder geändert, nur neue. **Verlorene Funktionen:** keine.
- **Typfehler-Muster:** `a < b, c > (…)` nicht gefunden. `@MainActor`: Die neuen Tests rufen nur Teile auf, die daran nicht gebunden sind (gelesen). Schreibprüfung und Übersetzungen OK. Der neue Kern der Prüfung übersetzt unter Linux, die Ansicht der Bestellkarte ist nur gelesen.
- **Läufe nur angesehen:** 52270174371 Texte und Proxy grün, App-Bau wartet. 52270175752 Fotos warten.
- Offen bleiben der erste Mac-Bau, der Blick auf die Bestellkarte im Bild und echte Antworten der KI.

**Reihenfolge:** Mac-Bau abwarten. Danach die Grundregel aus Abschnitt 3, dann O-1 und O-2.
