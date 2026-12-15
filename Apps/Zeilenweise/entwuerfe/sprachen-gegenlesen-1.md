# Sprachen gegenlesen, Runde 1 (Astra)

Quelle: Gegenlesung durch Astra (gpt-6.3-astra), `sprachen-zeilenweise-1.md`, Stand 2026-12-15.
Astras Urteil: „nicht freigabereif“. Acht Einwände mit Gewicht „hoch“, alle sachlich und nicht nur sprachlich.

Geändert wurden `Resources/<lang>.lproj/Localizable.strings` und `Resources/glossary.json`. `InfoPlist.strings` blieb unverändert.
Prüfungen: `scripts/check_strings.py` ist grün und meldet für Zeilenweise keine Datenschutz-Warnung. Alle `.strings`-Zeilen sind gültig, alle 8 Sprachen haben dieselben 167 Schlüssel, die Platzhalter stimmen überein, und `glossary.json` lässt sich laden (Format: indent 0, ensure_ascii=False).

## Übernommen (für alle Sprachen)

- **Unsichere Lesarten** (`q.welcome.l2`, `.detail`, `badge.word_decided.d`): Die Versprechen „nie geraten“, „alle Lesarten“ und „richtige Lesart gewählt“ sind gestrichen. Die Texte lauten jetzt: Unsichere Wörter werden markiert, vorgeschlagene Lesarten kann man mit dem Original vergleichen, und bei einem unsicheren Wort wurde *eine* Lesart gewählt. Das ist ein Fehler im deutschen Ausgangstext, deshalb wurde DE mitgeändert.
- **Datenschutz** (`q.welcome.foot`, `me.data.noConsent`): Der Begrüßungstext sagt jetzt ausdrücklich, dass *der Lesedienst* die Fotos nicht speichert. Der Hinweis zur fehlenden Zustimmung nennt die Übermittlung der Fotos an den Lesedienst. DE wurde mitgeändert.
- **Hufner** (Wörterbuch und `demo.baptism.term`): Eigentum wird nicht mehr behauptet. Der Hufner bewirtschaftete einen Hof mit voller Hufe, und Größe und Rechtsstellung waren je nach Gegend verschieden. FR heißt jetzt „un manse“, und Beispiel und Wörterbuch verwenden in allen Sprachen denselben Wortlaut.
- **Krankheiten**: Bei Auszehrung, Nervenfieber, Schlagfluss und Bräune bewahrt die Kurzfassung „heute“ die Unsicherheit („oft“ / „meist“). Bei Wassersucht nennt sie das Zeichen (Ödeme) statt einer Ursache. In ES und PT wurde „casi siempre“ / „quase sempre“ zu „por lo general“ / „na maioria dos casos“ abgeschwächt.
- **Klafter**: Das Wort ist jetzt als Längenmaß *und* als Raummaß für Holz erklärt, auch in der Kurzfassung. IT nennt nicht mehr „braccio“.
- **Scheffel**: „je nach Gegend verschieden“ steht in der Erklärung, und die Kurzfassung nennt „in Preußen“.
- **p. m.**: Je nach Zusammenhang ist es post mortem oder post meridiem (nachmittags). `also` wurde ergänzt.
- **Mehrzahl** (`me.pages.pack`, `folder.pages`, `reading.readings`, `word.readings`, `ruler.a11y`, in FR/ES/IT/PT außerdem `ruler.sure/unsure/illegible`): Die Zahl steht jetzt hinter einem Doppelpunkt („Seiten zu dieser Person: 1“), so wie es PL bisher schon machte. Damit gibt es kein „1 Seiten“ mehr. DE ist mitgeändert, weil dort derselbe Fehler stand.
- **Knopflänge** (`home.empty.scan`, `q.finish`): Der Text heißt jetzt „Seite fotografieren“ bzw. „eine Seite“ und hat in allen Sprachen höchstens 22 Zeichen. DE hatte 25 Zeichen und wurde mitgekürzt; der Knopf erscheint auch in der Mappe, wo es nicht die erste Seite sein muss.

## Je Sprache

| Sprache | Astra-Note | geänderte Texte (strings / glossary) | übernommen | verworfen |
|---|---|---|---:|---:|
| DE | keine eigene Note; Ausgangsfehler gemeldet | 13 / 12 | alle Ausgangsfehler | 2 |
| EN | keine Note (nur Befunde) | 14 / 12 | 3 von 3 Einzelbefunden | 0 |
| FR | keine Note | 17 / 13 | 3 von 3 (inkl. un manse, Küster) | 0 |
| ES | keine Note | 17 / 16 | 3 von 4 | 1 |
| IT | keine Note | 18 / 12 | 3 von 3 (inkl. Klafter) | 0 |
| PT | keine Note | 20 / 15 | 4 von 4 | 0 |
| NL | keine Note | 16 / 13 | 4 von 4 | 0 |
| PL | keine Note | 16 / 13 | 7 von 7 | 0 |

Astra hat keine Schulnoten je Sprache vergeben, sondern das Gesamturteil „nicht freigabereif“ (8 Einwände mit Gewicht „hoch“).

Sprachbezogene Übernahmen:
- **EN**: `me.appLanguage.hint` sagt jetzt „after you reopen the app“; `ruler.a11y` sagt „lines read with confidence“.
- **FR**: `action.save` heißt „Ajouter au dossier“, Küster „chargé de tenir les registres“, und es heißt „un manse“.
- **ES**: Kätner wohnt in einer „pequeña casa rural“ statt einer „choza“, und `me.pages.left` steht ohne Mehrzahlfehler.
- **IT**: `demo.baptism.role` vermeidet den Artikel vor „Hufner“; `me.price.honest` lautet „Può annullare l'abbonamento“; Klafter ist ohne „braccio“ erklärt.
- **PT**: `doc.delete.confirm` sagt eindeutig „as respetivas fotos“; `action.save` heißt „Guardar na pasta“ (vorher gleich wie `action.saved`); `word.zoom` heißt „afaste dois dedos“.
- **NL**: `doc.delete.confirm` sagt „bijbehorende foto's“; `paywall.headline` heißt „Onbeperkt verder lezen“; `me.offers` heißt „Aanbiedingen bekijken“ (21 Zeichen); Hufner heute „boer met volle hoeve“.
- **PL**: Wo Namen gemeint sind, steht jetzt „imiona, nazwiska“ (`folder.facts`, `paywall.b.people`, `reading.honest`, `doc.person.hint`, zusätzlich `folder.empty`, Wörterbuch NN); `action.read` heißt „Czytaj na głos“; `me.offers` heißt „Wszystkie oferty“; `me.pages.left` hat keinen Beugungsfehler mehr.

## Verworfen (mit Grund)

- **ES `paywall.b.pages`** („Lectura de páginas“): Der Text steht in der Bezahlseite als Zeile mit den Werten „3×“ / „∞“, ist also eine Mengenangabe. „Páginas leídas 3× / ∞“ ist richtig; Astra nennt diesen Fall selbst als Ausnahme.
- **DE/alle `scan.privacy` und `me.data.text`** (Vorschlag D): Die Texte grenzen den Lesedienst schon heute vom iPhone ab und sind inhaltlich gleichwertig. Astras Satz „Seiten und die zugehörigen Fotos bleiben auf diesem iPhone“ würde die Datenschutz-Warnung in `check_strings.py` (MESSLATTE A17) auslösen, und der genaue Wortlaut ist laut A17 eine Rechtsfrage für den Inhaber. Vorgemerkt: Ob die Texte den Zusatz „der KI-Dienst kann Anfragen kurz vorhalten“ (A17) brauchen, entscheidet der Inhaber.
- **Echte Mehrzahlformen (.stringsdict)**: Nicht eingeführt. Das ist eine Änderung an Struktur und Build und ohne Gerät nicht prüfbar. Die Mehrzahlfehler sind stattdessen durch die Schreibweise „Bezeichnung: Zahl“ behoben. `me.pages.left` in EN/FR/IT/NL/DE ist unverändert, weil es dort grammatisch stimmt.
- **Astras Vorschläge A, G und H** (Prüfauftrag, Bewertungsschema) betreffen den Prüfauftrag, nicht die App-Texte, und gehören in `docs/qualitaet/gegenlesen`.

## Offen

- Eine echte Darstellung auf einem 375-pt-Bildschirm mit großer Schrift ist nicht geprüft; dafür braucht es die laufende App.
- Die Wörterbuch-Fassungen (Hufner, Klafter, p. m., Krankheiten) sollte eine Fachperson der Familienforschung noch einmal ansehen.
