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
