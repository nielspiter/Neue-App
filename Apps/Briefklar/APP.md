# Briefklar (Arbeitsname)

**Zweck:** Brief vom Amt, von der Versicherung oder vom Vermieter fotografieren und sofort verstehen: was drinsteht
(in einfachen Worten, auf Wunsch in der eigenen Sprache), bis wann man reagieren muss, was Schritt für Schritt zu
tun ist, und ein fertiger Antwortentwurf.

**Zielgruppe:** Menschen in Deutschland und Österreich (Schweiz vorbereitet), die Behördenpost stresst. Besonders
Menschen, die noch Deutsch lernen, ältere Menschen und alle, die Fristen im Blick behalten wollen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.briefklar` |
| Proxy-ID | `letter` (`proxy/src/recipes/letter.ts`) |
| Abos | `briefklar.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `briefklar.premium.monthly` (5,99 €) (kein Wochenabo, Messlatte A4) |
| Gratis | 3 Briefe |
| Aufbau | Leiste mit Zeichen und Wort, in der Mitte „Foto“ als dunkle Pille; Begrüßung mit Foto des Beispielbriefs, zwei eigene Fragen in Form der Briefliste (`FirstQuestions`), direkt zur Kamera; eigene Bezahlseite (`BriefPaywall`); offene Seiten ohne Kästen, nur 1-Punkt-Linien; ein dunkler Hauptknopf je Seite, im Brief gleich unter der Ansage, auf der Bezahlseite bei größter Schrift fest unten mit dem Betrag darüber |
| Farben | Weiß, Tinte `#14171C`, Nebentext `#5A616B`, Fläche `#F3F4F6`; dunkel `#0E1013`, `#F4F5F7`, `#A6ADB8`, `#1D2026`. Markergelb `#FFE94A` heißt nur „bis wann“, immer als Strich, nie für Knöpfe, Reiter oder Abzeichen. Voll markiert ist auf Start und in „Briefe“ nur die nächste Frist, spätere sind schmal unterstrichen. Auf Nebenseiten: Sprach- und Länderwahl zeigen groß den Namen, die gewählte Zeile trägt den Haken und die Beispielfrist, ohne Gelb; im Kalender sind nur Ankunft und Ende kräftig, beide stehen direkt darüber, die Rechnung klappt unter „So gerechnet“ auf; „geschätzt“ steht immer direkt am markierten Datum (`MarkedDate`), wenn es nicht sicher ist; Hilfe zeigt „sofort“, „vor der Frist“, „bis zur Frist“ links ohne Gelb, die leere Liste eine Beispielzeile (`Views/SampleViews.swift`) |
| Schrift | Overpass Regular und Bold (freie Lizenz OFL, liegt in `Resources/Fonts`); Wortlaut aus Briefen in Helvetica, damit man sieht, wer spricht |
| Markenzeichen | Ein Strich mit dem Textmarker: Er beginnt auf dem Fristsatz im Foto, läuft um die Kurve und kommt als „Bis 24. Dezember“ wieder an (`Views/Marker.swift`) |
| Sprachen | de en fr es it pt nl pl, im Profil umstellbar (`briefklar.language`) |

## Eigener Nutzen
- Bis zu vier Seiten pro Brief.
- Ergebnis: Absender und Betreff, **Frist groß**, darüber die markierte Stelle im Brief; alles Weitere auf Unterseiten. Die Stelle sucht die
  Texterkennung auf dem iPhone; findet sie sie nicht sicher, steht nur der Wortlaut mit Hinweis da. Eine Frist, die mit der
  Zustellung beginnt, zählt immer ab dem Briefdatum: „Handle bis … Dann bist du rechtzeitig, egal wie der Brief kam.“ Erklärung in einfachen Worten, das Wichtigste nummeriert, Beträge und Nummern zum Antippen
  und Kopieren (Aktenzeichen, Steuernummer, IBAN), schwierige Wörter erklärt.
- Erklärsprache wählbar: wie die App, einfaches Deutsch, Englisch, Türkisch, Arabisch, Ukrainisch, Russisch, Polnisch
  (im Profil zusätzlich Rumänisch, Persisch, Spanisch). Die Antwort an den Absender bleibt in der Sprache des Briefs.
- Antwortentwurf (Widerspruch, Ratenzahlung, Unterlagen nachreichen …) zum Kopieren und Teilen, mit Platzhaltern.
- Fahrplan je Brief zum Abhaken; Erinnerung 3 Tage vorher, am Vortag und am Tag selbst um 9 Uhr, für jede Frist des Briefs; am Tag eines Termins vor 11 Uhr schon um 7.
  Termine zeigen die Uhrzeit aus dem Brief, auch im Kalender. Gefragt wird erst beim
  Tippen auf „erinnern“; die Seite zeigt den wirklich geplanten nächsten Zeitpunkt.
- Start in Klartext: „Am Freitag um 10:30 Uhr zum Termin gehen.“, darunter die weiteren Briefe nach Frist.
- Der Hauptknopf im Brief passt zur Sache: erinnern, Zahlungsdaten ansehen, Kalender, Antwort schreiben oder fertig (`NextMove`).
  Zahlen kann die App nicht; bei Betrugszeichen lenkt kein Knopf zum Zahlen, die Frist bleibt aber überall genannt.
- Hilfe-Bereich: „Was tun, wenn …“ (Frist verpasst, kann nicht zahlen, nicht einverstanden, verstehe es nicht,
  Betrugsverdacht) und Beratungsstellen je Land (Verbraucherzentrale, Schuldnerberatung, Mieterbund, VdK,
  Beratungshilfe, Arbeiterkammer …).
- Echte Briefe sind sofort gespeichert; Rückfragen und Antwort-Entwürfe bleiben beim Brief. PDFs lassen sich öffnen (4 Seiten).
- Notizen und Originalseiten je Brief, Suche, Abzeichen.

## Neue Gestaltung zum Testen
„Start“ gibt es zusätzlich mit Kalender (`Sources/Views/KalenderStart.swift`, Logik `Sources/FristKalender.swift`). Groß steht das Dringendste (`Dringlichkeit`): heute, dann „sicherer Tag vorbei, heute klären“,
dann die nächsten drei Tage, dann eine bis zu 21 Tage verpasste Pflicht, dann die gewohnte Reihenfolge. Ist der sichere Tag vorbei, heißt die Überschrift „Heute klären“, darunter „Die Frist kann am 24. Dezember geendet haben.“ und, solange der Ankunftstag fehlt, warum er zählt (nie eine Zusage), dann Betrag, Absender und Knopf; Kalender und Liste sind dort kleiner. Der Kalender zeigt zwei ganze Wochen ab der laufenden, spätere Fristen stehen nur in der Liste. Liegt der nächste Tag später, stehen dort die Woche von heute und die Woche dieses Tages, getrennt durch eine Linie mit „Woche ab 25. Januar“. Der Monat steht direkt unter der Zahl seines ersten gezeigten Tages; „heute“, Betrag oder Uhrzeit dieses Tages rückt dann über die Zahl, beide Wochen bleiben gleich hoch; vergangene Tage sind blasser. „Gratis-Briefe übrig“ und „Keine Rechtsberatung“ stehen immer fest über der Leiste. Ein Brief, der beim Öffnen dort angeschnitten wäre, beginnt ganz darunter; „Weitere Briefe“ mit Pfeil zeigt, dass noch etwas kommt (`FoldStack`, `MoreLettersCue`). Der Knopf nach dem sicheren Tag fragt „Wann kam der Brief an?“ wie die Seite dahinter. Die Woche beginnt nach der
Region des iPhones. Voll gelb ist nur die nächste Frist, in derselben Woche mit heute verbunden; heute hat einen Ring, spätere Fristen sind unterstrichen, geschätzte gestrichelt, vergangene grau. Bei Warnzeichen steht „prüfen“ statt eines Betrags.
Ohne Brief mit Tag und bei sehr großer Schrift gilt der bisherige Aufbau. Umschalten: Profil, letzte Zeile, nur in Testversionen
(`LookVariant.swift`, voreingestellt „Bisher“, `-lookVariant bold`; Sonderzustand `-shotSample payover`, `-shotHome later|done`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

Ebenfalls neu nur mit diesem Schalter (`Sources/Views/ErsterBrief.swift`), auch bei größter Schrift: **Start ohne Brief** (ein Blatt im Kamerarahmen mit den drei Fragen
„Was steht drin? Bis wann? Was kannst du tun?“, antippbar) und **kein Brief erkannt** (eigenes Bild neben dem Beispielbrief, drei Handgriffe, neues Foto oder PDF).
Fotografiert wird das zweite mit `-shotScan YES -shotNoLetter YES`.

## Fristregeln (geprüft 28.12.2026)
- **Hauptdatum:** Beginnt die Frist mit Zustellung oder Bekanntgabe, rechnet die App ab dem Briefdatum selbst (`Plan.isSafe`). Vorher kann nichts zugestellt sein,
  das Ende liegt also nie zu spät, meist einige Tage zu früh. „Wann kam der Brief an?“ ist freiwillig, kein Tag ist vorausgewählt; die Angabe ergibt nur
  die zweite Zeile „Nach deiner Angabe läuft die Frist bis …“ und verschiebt weder Datum noch Mitteilungen.
- Hat ein Brief mehrere Fristen, steht auf Start, Liste, Brief und Hauptknopf immer die nächste kommende, der Tag selbst eingeschlossen (`LetterAnalysis.order`).
  Ist alles vorbei, geht eine verstrichene Pflicht (zum Beispiel eine Zahlung) einem verstrichenen Rechtsmittel vor. Verstrichenes bleibt unter „Weitere Fristen“ mit seinem Stand sichtbar.
- Ist der sichere Tag vorbei, heißt es nie „zu spät“: Der Brief bleibt 21 Tage vorn (oder bis zum angegebenen Ende), der Hauptknopf führt zum Ankunftstag.
- Die folgenden Zustellregeln entscheiden nur noch, ob die Seite nach der Post fragt, und erklären die zweite Zeile.
- DE, Post vom Amt: Bekanntgabe am 4. Tag nach Aufgabe (§ 41 Abs. 2 VwVfG, § 37 Abs. 2 SGB X, § 122 AO). Fällt dieser Tag auf ein
  Wochenende, verschiebt die App ihn nicht (bei Steuer wäre es erlaubt): Die Frist endet dann eher zu früh als zu spät.
- Förmliche Zustellung („Zustellung“ im Satz, Gericht, Bußgeldstelle): keine 4 Tage, es zählt der Tag auf dem Umschlag (§ 180 ZPO).
- Fristende Samstag, Sonntag, landesweiter Feiertag: nächster Werktag (§ 31 Abs. 3 VwVfG, § 193 BGB). Termine bleiben.
- AT: Sobald ein Fristsatz da ist, Vorschlag 1 Tag (mit Rückschein kann der Brief am nächsten Tag da sein; § 26 ZustG nennt sonst 3 Werktage), bei Behörden enden Fristen auch am Karfreitag und am 24.12. nicht (§ 33 AVG).
- CH: Vorschlag 1 Tag, nur der 1. August verschiebt; kantonale Feiertage kennt die App nicht (Ende eher zu früh).
- Brief lag bei der Post (`Deposit`): Die App fragt danach und nimmt den Abholtag nicht ungeprüft. AT: erster Tag der Abholfrist (§ 17 Abs. 3 ZustG).
  DE, nur förmliche Zustellung: Tag, an dem die Mitteilung kam (§ 181 ZPO). CH: Abholtag, höchstens der siebte Tag nach dem ersten Versuch
  (Art. 138 Abs. 3 ZPO). „Ich weiß den Tag nicht“: Es bleibt beim sicheren Datum.
- DE, Behörde, „nach Bekanntgabe“: Die Frage nach der Post kommt nur, wenn ein späterer Tag als der Vorschlag angetippt wird (gelber Umschlag).
- Ohne lesbares Briefdatum (oder mit einem Datum in der Zukunft) nennt die App keinen Tag und plant keine Erinnerung, bis ein Tag eingetragen ist. Zuerst fragt sie nach dem Datum auf dem Brief: Damit gilt wieder das sichere Datum. Nur wer es nicht lesen kann, gibt den Ankunftstag an;
  dieses Datum heißt dann überall „nach deiner Angabe“, auch in Mitteilung und Liste und auch nach „Datum stimmt“.
- „ab Rechnungsdatum“, „ab Datum dieses Schreibens“: zählt ab dem Briefdatum und bleibt geschätzt, bis der Nutzer das Datum bestätigt.
- Rechtsmittel heißen immer wie im Brief (`Remedy.swift`). Klage, Berufung, Revision: keine Vorlage, sondern wohin, bis wann, wer hilft.
- „Sie haben Widerspruch erhoben“ öffnet keinen Weg. Ist nicht eindeutig, welcher Weg gilt, fragt die App „Welcher Weg gilt?“ (`RemedyChoice`) und bietet bis zur Antwort keine Vorlage und keinen Entwurf an.
  Belehrungen auf Französisch, Italienisch, Englisch, Spanisch, Portugiesisch, Niederländisch und Polnisch erkennt sie als Gericht oder Amt; eine deutsche Vorlage gibt es dazu nie.
- Kündigung vom Arbeitgeber: fester Hinweis ohne gerechnetes Datum. DE § 4 KSchG (drei Wochen ab Zugang), AT § 105 ArbVG
  (je nach Betriebsrat ein bis zwei Wochen), CH Art. 336b OR (Einsprache bis Ende der Kündigungsfrist, Klage in 180 Tagen). Vor dem Start von einer rechtskundigen Person lesen lassen.
- Kündigung vom Vermieter: eigener fester Hinweis. DE § 574b BGB, AT § 33 MRG, CH Art. 273 OR. Beide Kündigungen erkennt die App in acht Sprachen
  auch ohne das Wort („Das Mietverhältnis endet“, „Räumen Sie die Wohnung“). Ankündigung, Kündigungsrecht, Drohung, Bestätigung, eigene Kündigung und Kautionsabrechnung zählen nicht (`Termination.swift`, Liste in `Tests/Kuendigungsliste.swift`). Auch dies vor dem Start rechtlich lesen lassen.
- Umschriebene Kündigungen („Dein letzter Arbeitstag ist …“) kennt keine Wortliste vollständig. Klingt der Text danach oder meldet die KI es (`termination`), fragt die App
  „Ist das eine Kündigung?“ mit dem Grund je Land („Dann zählen oft nur drei Wochen“). Eine Meldung der KI führt immer zur Frage, bei jedem Absender und Thema.
  Groß und in der Liste („Kündigung? Bitte prüfen“) steht sie nur mit passendem Wort oder Meldung der KI, bis sie beantwortet ist. Bei Arbeitgeber und Vermieter ohne jedes
  Anzeichen steht sie kleiner und nur im Brief; ist jeder Satz fest als harmlos erkannt (Lohnabrechnung, Mieterhöhung, Nebenkosten), bleibt ein Satz zum Antippen.
  Firma und „sonstige“ fragen nur mit einem Wort zu Arbeit oder Wohnung, mit dem Wort „Kündigung“ ohne anderen Vertrag oder mit Meldung der KI.
  Die Kündigung eines anderen Vertrags (Handy, Strom, Fitness) fragt nie, „Unser Mitarbeiter hat gekündigt“ nur mit Meldung der KI.
- Das iPhone liest den Zeitraum selbst im zitierten Satz. Weicht er von der KI ab, gilt das frühere Ende, und die Frist bleibt offen.

## Rechtliche Grenze
- Die App erklärt und hilft beim Ordnen. Sie gibt **keine Rechtsberatung**; das steht unter jeder Erklärung, im Profil
  und auf der Hilfe-Seite.
- Die KI empfiehlt bei ernsten Fällen (Gericht, Kündigung, Vollstreckung, hohe Beträge) ausdrücklich Beratung oder
  einen Anwalt; die App zeigt dann passende Stellen.
- Betrugsverdacht ab zwei unabhängigen Zeichen; Link oder QR-Code, Gutschein, Krypto, die Frage nach PIN, Passwort oder Kartendaten,
  Rückruf unter Druck, Drohung mit Verhaftung (außer vom Gericht), „sieht gefälscht aus“ und jede Vorladung genügen allein. Ruhig bleiben nur zwei feste Sätze:
  die bloße Vorladung und die Sperrung der Karte. Jedes weitere Wort darin warnt (`says(only:)`).
  Link oder QR-Code in einem Brief vom Amt: Die App sagt immer „Seite selbst öffnen, nicht über den Code“, nie „Link öffnen“. Bei einer Zahlung bleibt „35 € zahlen“ ohne den Weg
  über Link oder Code; E-Mail-Adressen und Namen wie „shop.de“ sind kein Link, erst mit aufrufen, öffnen, anmelden, eingeben oder „unter … zahlen“ im selben Satz (.top, .xyz immer). Dazu: Empfänger und Kontonummer auf der selbst geöffneten Seite prüfen. Ruhig bleiben nur Formular, Fragebogen, Hochladen und wenige feste Sätze
  (Terminbuchung, Führerscheinumtausch, Rentenversicherung; Zählerstand beim Versorger, Kundenportal bei der Versicherung);
  Anmelden, Ausweis, Daten bestätigen, „läuft ab“, Erstattung und eine falsche Seite warnen (`LinkTask`). Bei einer Zahlungsforderung genügt jedes Zeichen für „erst prüfen“.
  Eine falsch gelesene IBAN und ein Auslandskonto einer Firma sind nur Hinweise. Vorlesen und Mitteilung nennen jedes Warnzeichen zuerst.
  Verdacht verdrängt nie Frist, Gericht, Kündigung, Schritte oder Entwurf; „Stimmt, der Brief ist echt“ hebt ihn auf, „Rückgängig“ holt ihn zurück.
- Bei Verdacht steht, was der Brief verlangt, nur unter „Das behauptet der Brief“, nie als eigene Aussage der App.
- Schwarze Balken sind gewollt: nie „fehlt“, nie ein Betrugszeichen, kein Grund für oder gegen eine Frist. Liegt einer über Datum, Frist oder Betrag, fragt die App nach (`Covered`).
- Vorlagen enthalten unsicher gelesene Werte nur als Lücke. Ratenzahlung nur mit Hinweis und „ohne Anerkennung einer Rechtspflicht“;
  bei Inkasso und Mahnung steht „Forderung nachweisen lassen“ zuerst.
- Antwortentwürfe erfinden keine Begründungen; bei Widersprüchen nur allgemein („Begründung reiche ich nach“).

## Datenschutz
- Zustimmung vor dem ersten Foto: eigene Seite `ConsentPage`, Wortlaut unverändert aus dem Kern (`consent.*`), gleiche Bedingungen wie im Kern.
- Briefe, Seitenfotos, Fristen und Notizen liegen nur auf dem iPhone (SwiftData). Zur Auswertung werden die Fotos einmal
  über den Proxy an die KI geschickt und nirgends gespeichert. Datenschutzseite: `docs/briefklar/privacy.html`.

## Bildnachweise
- `demo-scan.jpg`, `welcome-letter.jpg`: Beispielbild, mit KI erzeugt (OpenAI), Dezember 2026. Erzeugt ist nur das leere Blatt mit Umschlag
  (`blatt-brief.png`, Zweig `claude/freie-fotos`); den erfundenen Text setzt `beispielbrief.py` auf. Auf dem Brief steht
  „Beispiel, kein echter Bescheid“. Er bleibt in jeder App-Sprache deutsch, weil die App Post aus DE, AT und CH erklärt.
- Wer Text oder Ausschnitt ändert, misst `WelcomeDrawing.lines` neu (Test `testWelcomeMarkerSitsOnTheSentence`).

## Offene Punkte (für Niels)
- Name „Briefklar“ ist ein Arbeitsname: vor dem Start im App Store und beim Markenamt prüfen.
- Datenschutz- und Hilfeseite: Name, Anschrift und Support-E-Mail eintragen (gelb markiert).
- App Store Connect: App anlegen und die zwei Abos mit den Kennungen oben (siehe `docs/EINRICHTUNG.md`).
- Links der Beratungsstellen vor dem Start einmal anklicken (Stand 11/2026; am 24.12.2026 aus der Bauumgebung nicht erreichbar, also noch nicht neu geprüft).
- Rechtlich: Vor dem Start kurz prüfen lassen, ob die Hinweise zur Rechtsberatung reichen (Rechtsdienstleistungsgesetz).

## Datenblatt (Messlatte 3.0, Regel 4)

Gespeichert wird nur auf dem iPhone. Zur Auswertung verlässt das Gerät nur, was hier steht. **Wann:** erst nach der
Zustimmung zur KI-Auswertung und nur, wenn der Nutzer „Auswerten“ tippt; bei Ablehnung nichts. **An wen:** unseren
Vermittler (Cloudflare Worker, speichert nichts) und von dort an den KI-Dienst (derzeit OpenAI). Antworten
werden nicht zum Wiederverwenden aufgehoben: Dasselbe Foto noch einmal auszuwerten ist eine neue Auswertung.

| Feld | Inhalt | Warum |
|---|---|---|
| Fotos | bis zu 4, auf dem iPhone verkleinert (längste Seite 1280 px) und neu als JPEG gespeichert, dadurch ohne Ortsangaben. Vor dem Senden: Geburtsdatum und Versicherungsnummern werden auf dem iPhone schwarz überdeckt, soweit die App ihre Bezeichnung in der Zeile findet (Texterkennung auf dem Gerät, Wortliste `AppRecipe.redactedWords`), Adressen erkennt sie nicht, sie bleiben sichtbar, bis der Nutzer selbst einen Balken darüber zieht; gesendet und gespeichert wird nur das geschwärzte Foto. Aktenzeichen, Kundennummer und IBAN bleiben lesbar, weil Antwortschreiben und Betrugs-Prüfung sie brauchen. Ein Balken reicht bis zum rechten Rand und kann dort auch das Briefdatum verdecken; er lässt sich wegtippen. Die Erkennung ist eine Hilfe, keine Garantie, du prüfst die Vorschau vor dem Senden. | die Auswertung |
| `app`, `locale`, `region` | App-Kennung, Sprache des iPhones oder der App und Land | Antwort in der richtigen Sprache und Rechtslage |
| `X-Device-Id` | zufällige Kennung im Schlüsselbund dieses iPhones, kein Name; bleibt auch nach „Alle Daten löschen“ | Schutz vor Missbrauch (Anfragen je Gerät begrenzen) |
| `description` | nur, wenn der Nutzer beim Fotografieren selbst etwas eintippt | Hinweis an die KI |
| `user_question` | nur, wenn der Nutzer im Ergebnis „Frag nach“ nutzt (höchstens 280 Zeichen, dieselben Fotos erneut) | Antwort auf die Rückfrage |
| `country` | Land für die Rechtslage (DE, AT, CH) | richtige Stellen und Regeln |
| `today` | heutiges Datum | Einordnung der Fristen |
| `explain_language` | immer, ausgeschrieben („Dutch“) | Erklärung in dieser Sprache |

Nicht gesendet: Name, Adresse, Absender-Angaben für Briefe und PDFs, frühere Ergebnisse, Fotos aus dem Verlauf,
Kaufdaten. Noch offen (gilt bis dahin höchstens als „teilweise“): Prüfung am gebauten Stand, dass vor der Zustimmung
und nach Ablehnung kein Aufruf erfolgt, dass die Fotos keine Ortsangaben tragen und dass der Vermittler keine Fotos
in Fehlerprotokolle schreibt.

Ohne eingerichtete Adresse des Vermittlers öffnet sich keine Kamera: „Zurzeit nicht möglich“, nichts wird gesendet oder gezählt.

## Familie
Gehört zur Familie mit Champion Rotstift. Kein großer Umbau mehr (Fall-Akte, Verlauf kommen als Familien-Baustein);
Briefklar wird nur noch über Soll, Vorlagen-Blatt, Rezept-Qualität und Fehlerbehebung gepflegt.
