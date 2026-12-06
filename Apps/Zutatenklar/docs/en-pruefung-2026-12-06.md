# Prüfung der englischen Texte, Zutatenklar (DA-0016)

- App: Zutatenklar
- Datum: 6.12.2026
- Geprüft von: Zugang 2, Modell Sonnet 5.5
- Quelle: Zweig claude/zugang2-zutatenklar-nah
- Geprüft: 321 Schlüssel in `en.lproj/Localizable.strings`, 2 in `InfoPlist.strings` (ohne Befund), dazu die EN-Felder `en`, `why_en`, `ask_en` der 97 Einträge in `Resources/Lexicon.json` (DemoLabel.json hat keine EN-Texte).
- Maßstab: amerikanisches Englisch, knapp, freundlich. Gesundheits- und Auslegungsaussagen im Englischen nirgends stärker als im Deutschen (Stichprobe aller Aussagen zu Herkunft, halal, koscher, vegan, Alkohol, Datenschutz geprüft: alle gleich stark oder vorsichtiger; kein Heilsversprechen).
- Formatplatzhalter (%d, %@) unverändert. `scripts/check_strings.py` Ausgang 0.

## Direkt behoben (eindeutige Fehler)

| Schlüssel | EN vorher | EN neu | Grund |
| --- | --- | --- | --- |
| q.strict.sub | …in your profile at anytime. | …in your profile at any time. | Rechtschreibung („anytime“ ist hier falsch; „cancel anytime“ in den Preistexten bleibt, dort üblich) |
| Lexikon `ask_en` der 15 Einträge E470a, E470b, E471, E472a, E472b, E472c, E472e, E473, E475, E477, E481, E482, E491, E492, E570 | Is the Salts of fatty acids (E470a) in your product made from plant or animal fats, … | Is the ingredient “Salts of fatty acids” (E470a) in your product made from plant or animal fats, … | Grammatikfehler: „Is the“ + großgeschriebener Name, bei Mehrzahlnamen („Mono- and diglycerides“, „Fatty acids“) zusätzlich falsche Zahl. Die Frage wird dem Hersteller geschickt, muss also fehlerfrei sein. Neue Form passt für Ein- und Mehrzahl |

Gleiche Korrektur im Erzeuger `tools/make_lexicon.py` (Zeile der Funktion `fat`) und `tools/make_strings.py` (q.strict.sub), damit ein neuer Lauf den Fehler nicht zurückbringt. Hinweis: `make_lexicon.py` erzeugt heute 96 statt 97 Einträge und weicht damit von der eingecheckten `Lexicon.json` ab; deshalb wurde die JSON direkt geändert, nicht neu erzeugt.

## Vorschläge nur zum Stil (nicht geändert)

| Schlüssel | EN heute | Vorschlag | Grund |
| --- | --- | --- | --- |
| Lexikon `why_en`, `en` (u. a. E120, E160a, E101, E100, E162, E172, E160c, E1520, E627, E631, E621, aroma, E640) | colour, flavour(s), Flavouring | color, flavor(s), Flavoring | Britische Schreibung; die App-Texte nutzen US-Schreibung (topic.insect.sub „red color“, strict.strict.sub „flavorings“) |
| Lexikon `en`/`why_en` E441, E406, E640, rennet | Gelatine, “plant alternative to gelatine” | Gelatin | Gleiche App schreibt in q.welcome.l1 und diet.vegetarian.sub „Gelatin“; im Lexikon-Namen und in der Suche „gelatine“ wie „gelatin“ weiter über `keys` auffindbar |
| Lexikon `why_en` (Fettsäure-Gruppe, 15 Einträge) | The pack usually does not say which. | The package usually does not say which. | „pack“ ist britisch/Kurzform; Rest der App sagt „package“ (scan.tip.2, ask.where) |
| Lexikon `why_en` E1442 | From maize, potato or wheat starch. | From corn, potato or wheat starch. | US: corn |
| Lexikon `why_en` E300, E330 | Acidity regulator | Acidulant / Acidity regulator | Beides verständlich; „Acidity regulator“ ist der EU-Name, kann bleiben |
| Lexikon `ask_en` mit „halal or kosher certified“ (E441, rennet, beef, poultry, meat) | halal or kosher certified | halal- or kosher-certified | Bindestrich in Bündelung |
| Lexikon `ask_en` E920 | …or by fermentation? | …or made by microbes? | Deutsch sagt „mikrobiell“, `why_en` sagt „microbes“; so einheitlich |
| Lexikon `ask_en` soysauce | Is alcohol added to the soy sauce … | (ok) | Nur Hinweis: DE „Wird der Sojasauce … zugesetzt?“ ist grammatisch falsch (müsste „der Sojasauce“ → „zur Sojasauce“/„Wird … Alkohol zugesetzt“); DE war nicht Teil des Auftrags |
| Lexikon `ask_de` (Fettsäure-Gruppe) | – | – | Nur Hinweis: DE „Stammt Salze von Speisefettsäuren …“ hat denselben Fehler (Zahl/Fall). DE war nicht Teil des Auftrags |
| q.welcome.b1 | Every ingredient with a reason: nothing questionable, unclear or does not fit | Every ingredient with a reason: fine, unclear or not a fit | Holprig; DE ist an dieser Stelle selbst holprig |
| q.welcome.b2 | For anything unclear, a ready question for the manufacturer | A ready-made question for the manufacturer, for anything unclear | „ready-made“ wie in followup.needs.maker |
| diet.kosher.sub | Spots ingredients that do not fit; only a seal confirms kosher | (ok) | Bedeutung stimmt mit DE überein, keine Änderung |
| result.next.fits | No questionable ingredient found. Keep it for later? | (ok) | In Ordnung; Aussage nicht stärker als DE |
| q.welcome.l3.detail | Ready to send, you send them yourself | Ready to send; you send them yourself | Satzzeichen |

## Befund ohne Änderungsbedarf

- Keine deutschen Reste in EN-Texten (Lexikon enthält bewusst „milchig“, „hechsher“ als Fachwort mit Erklärung).
- Alle Datenschutz- und Gesundheitsaussagen (privacy.photo, scan.tip.3, plan.profile.local, result.disclaimer, followup.footer, lex.source, shelf.export.foot) stehen im EN gleich vorsichtig wie im DE: „We do not store it and it is not used for training. The AI service may keep requests briefly.“ entspricht dem DE.
- Religiöse Aussagen bleiben Auslegungsaussagen („interpretations differ“, „does not give religious rulings“), nirgends als Urteil.
- InfoPlist: „Zutatenklar takes a photo of the ingredient list to check every ingredient against your profile.“ ist natürlich und stimmt mit DE überein.
