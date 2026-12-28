# Astrologie (Aspekta): Nachbesserung 2 (k1 bis k6) nach der Nachprüfung vom 28.12.

**Stand:** Zweig `claude/astrologie-leitbild`, Commit `fe68bfe3b4ce28f888292a82881b46f1d7d6f339` (vorher `69f0278f4ca4ce0fdaa586819e4cff96ace74b23`).
**Prüfzweig:** `claude/pruef-astrologie2`, Commit `76ec8988cf4362ced0896a3e45c884d4f069f8b2`, gebaut aus `51be9e9d2f34974b92c224590c41eba3561b2b8c`. Danach kam nur eine Quellenangabe in `APP.md` dazu.
**Läufe:** Bau und Tests [52208997919](https://github.com/nielspiter/Neue-App/actions/runs/52208997919), voller Fotosatz [52209011608](https://github.com/nielspiter/Neue-App/actions/runs/52209011608).
Im Testlauf sind Übersetzungen und Proxy ohne Fehler durch, der App-Bau wartet auf einen Mac. **Ob die App baut und die Tests durchlaufen, ist offen.**
**Abgebrochen:** 52205550402 und 52205565074. Der App-Bau hatte in beiden noch keinen Mac. Der normale Abbruch blieb zweimal ohne Wirkung, deshalb der harte Abbruch von GitHub.

## Was geprüft ist und was nicht
- Unter Linux ausgeführt, ohne Fehler: Nummern und Wähladressen, Sommer 1945, Krisen-Sätze, Texte in 8 Sprachen. Eigenes Prüfprogramm, nicht die XCTest-Tests selbst.
- Oberfläche: nur Schreibweise geprüft. Die neuen Tests sind noch nirgends gelaufen; dass sie ohne die Änderung scheitern, ist nicht nachgewiesen.
- Kern, Proxy, gemeinsame Skripte und Himmelsrechnung unverändert. `check_strings.py`: Übersetzungen in Ordnung.

## Punkte
| Punkt | Änderung | Test (`NachbesserungTests`) |
| --- | --- | --- |
| k1 Krisen-Nummer | Der Hinweis zeigt das Krisentelefon des im iPhone eingestellten Landes zum Antippen, mit Name, Land und Zeiten, auch ohne Netz. Darunter immer findahelpline.com; ohne belegte Nummer nur das Verzeichnis (`CrisisLine.swift`). | `testTheCrisisLine…`, `testTheNoteGrows…` |
| k2 Neues iPhone | Sicherung oder direkte Übertragung, in 8 Sprachen und auf der Hilfeseite. | `testBothWays…` |
| k3 Sommer 1945 | Zeile unter dem Ort vom 24. Mai bis 24. September 1945, mit Beispiel und Tageswechsel (23:30 wird 0:30 am nächsten Tag). Hilfeseite ebenso. | `testSummer1945…`, `testClockChanges…` |
| k4, k5 Wortliste | Sätze des Prüfers ergänzt; „keinen Sinn mehr“ nur noch mit „Leben“ oder „alles“. „Ich kann nicht mehr“ zählt nur am Ende des Textes. | `testSentencesFromTheReview` |
| k6 Gesicherter Eintrag | Leise Zeile auch dort. | `testASavedEntry…` |
| Zeile bleibt sichtbar | Beim Eintragen steht sie fest über dem Knopf, auch über Tastatur und Foto. Antippen schließt die Tastatur und rollt zum Hinweis. Bei den sehr großen Bedienungshilfen-Schriften rollt sie mit und ist erreichbar. | `testTheHelpLineFits…` (Höhe bei Breite 375, 8 Sprachen) |
| Geräte-Kennung | `DeviceID` in der Datenschutz-Datei ergänzt. `C617.1` und die Meldung ohne KI-Adresse waren schon drin. | `testPrivacyFile…` |

Neue Fotos: `03-tag-eintragen-tastatur`, `03-tag-eintragen-hilfe`, `05-tagebuch-eintrag-unten`. Sie entstehen auf dem üblichen großen Simulator; ein Foto auf kleinem iPhone gibt es nicht. Ob der Simulator die Tastatur einblendet, zeigt erst das Foto.

## Nummern: Quellen
**Keine Quelle selbst gelesen, alle nur Suchauszug (28.12.2026).** Die Seiten der Träger sind in dieser Arbeitsumgebung gesperrt.
| Land | Nummer | Quelle im Suchergebnis |
| --- | --- | --- |
| Deutschland | 116 123 | gesund.bund.de, hamburg.de |
| Österreich | 142 | telefonseelsorge.at |
| Schweiz | 143 | bag.admin.ch |
| Großbritannien, Irland | 116 123 | samaritans.org |
| USA | 988 | samhsa.gov, usa.gov |
| Kanada | 988 | canada.ca, 988.ca |
| Frankreich | 3114 | sante.gouv.fr |
| Spanien | 024 | sanidad.gob.es |
| Italien | 02 2327 2327, 9 bis 24 Uhr | telefonoamico.it |
| Portugal | 1411 | portugal.gov.pt |
| Niederlande | 0800 0113 | rijksoverheid.nl, 113.nl |
| Belgien (niederländisch und übrige) | 1813 | findahelpline.com, opgroeien.be |
| Belgien (App auf Französisch) | 0800 32 123 | findahelpline.com; schwächer belegt, keine Seite des Trägers im Ergebnis |
| Polen | 800 70 2222 | gov.pl |
| Brasilien | 188 | cvv.org.br, senado.leg.br |
| Australien | 13 11 14 | lifeline.org.au, healthdirect.gov.au |
| Neuseeland | 1737 | 1737.org.nz, mentalhealth.org.nz |

Weggelassen wurde keine Nummer aus der Vorlage in „Nachgefragt“. Andere Länder zeigen nur das Verzeichnis. Einmal testweise anrufen konnte ich nicht.

## Wortliste in Zahlen (eigene neue Sätze)
| Probe | vorher | nachher |
| --- | --- | --- |
| Erste Probe, 42 ernste Sätze, vor der Nachbesserung daran | 3 | 14 |
| Zweite, frische Probe, 38 ernste Sätze, vor der Nachbesserung daran | 2 | **6** |
| Falsch bei 32 Alltagssätzen (erste Probe) | 2 | 0 |
| Falsch bei 27 Alltagssätzen (zweite Probe) | 0 | 1 („If I died laughing …“) |

Aussagekräftig ist die zweite Probe: **Auf neue Formulierungen trifft die Liste weiter selten.** Danach habe ich Muster aus beiden Proben ergänzt; dieselben Sätze erkennt sie jetzt zu 41 von 42 und 34 von 38, das sagt aber nichts über neue Sätze. Verlässlich ist nur die immer sichtbare Zeile. „I cut myself“ löst auch beim Rasieren aus; das nehme ich in Kauf.

## Entscheidungen
- Land nach der iPhone-Einstellung, nicht nach dem Standort. Deshalb steht das Land neben der Nummer.
- „Kostenlos“ steht nicht mehr im Hinweis, weil Anrufe in Italien und Australien etwas kosten können.
- Sommer 1945 wird erklärt, nicht automatisch umgerechnet.

## Offen
- **Vor Veröffentlichung jede Nummer auf der Seite des Trägers nachsehen**, Belgien zuerst. Dasselbe gilt für „Nachgefragt“, von dort stammt die Liste.
- Läufe auswerten, neue Fotos ansehen.
- Neue Texte und Krisen-Wörter hat niemand mit dieser Muttersprache gegengelesen.
- `privacy.html` und `support.html` sind noch nicht veröffentlicht. Inhaber: Name, Anschrift und E-Mail dort.

# Nachtrag: roter Lauf 52208997919, Preis im deutschen Satz

**Stand:** App-Zweig `3d1d872bc8e97e997a45ab0f1e28baf70d02fba0`. **Prüfzweig:** `claude/pruef-astrologie3`, Commit `49c8227d01fd1a3b19aa7c575dae923bc433d956`.
**Prüflauf:** [52281537211](https://github.com/nielspiter/Neue-App/actions/runs/52281537211), bei Übergabe gerade gestartet, Ergebnis offen. Kein neuer Fotosatz; 52209011608 läuft weiter und zeigt noch den Stand davor.

Laut Hauptstrang waren in 52208997919 119 von 120 Tests grün. Die App hat also gebaut; rot war nur `testPlansSayWhatIsChargedAndWhen`.

**Ursache: ein echter Fehler der App, nicht nur des Tests.** Bei deutschen Texten und einer fremden Region im iPhone (hier USA) nimmt iOS Komma und Punkt der Region. Unter Linux nachgestellt: Deutsch mit Region USA ergibt „34.99 €“. Betroffen waren der Monatspreis unter dem Jahrespreis, dazu Gradzahlen, Stimmungswerte und Prozent. Die Beispielpreise im Test liefen über denselben Weg. Der Hauptpreis kam fertig geschrieben von Apple und konnte ebenso vom deutschen Satz abweichen, wenn App-Sprache und iPhone nicht zusammenpassen.

**Änderung**
- Zahlen und Preise folgen der Sprache der Texte (`AspektaLanguage.numbers`). Das Land zählt nur, wenn man die Sprache dort spricht, etwa Deutsch in der Schweiz. Englische Texte in Deutschland zeigen jetzt „€34.99“ statt „34,99 €“.
- Betrag und Währung sind immer die von Apple. Passt Apples Schreibweise zu den Texten, bleibt sie unverändert, sonst wird derselbe Betrag neu geschrieben. Preise ohne Nachkommastellen bleiben ohne.
- Datum und Uhrzeit waren schon in der Sprache der Texte und sind unverändert; Region und 12- oder 24-Stunden-Uhr bleiben die des iPhones.

**Tests**
- Der rote Test hat dieselben Erwartungen, dazu eine zusätzliche Prüfung (Komma, kein Punkt).
- Neu: `testNumbersFollowTheLanguageOfTheTexts` und `testApplesPriceKeepsAmountAndCurrency`, mit fest vorgegebener Sprache und Region. Beide liefen unter Linux ohne Fehler, auf dem Mac noch nicht.
- Alle übrigen Tests mit Texten, Datum oder verbotenen Wörtern durchgesehen: Wo ein fester Satz erwartet wird, ist die Sprache vorgegeben. Die ohne Vorgabe vergleichen nur Schlüssel, Zahlen oder Eingaben, die nicht von der Sprache abhängen. Keine weitere Stelle geändert.

**Offen:** Mit echten Preisen von Apple ist nichts geprüft, das geht erst mit einem Testkauf. Im Kern (`OnboardingFlow`, `PaywallView`) stehen Preise ebenfalls in der Schreibweise des iPhones; Aspekta hat für die erste Frage und die Bezahlseite eigene Seiten, andere Apps können betroffen sein. Kern nicht geändert, nur gemeldet.
