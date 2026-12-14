# Fundwert: Übersetzungen gegengelesen (zweites Modell, 14.12.2026)

Grundlage: Deutsch (maßgeblich) und Englisch. Geprüft wurden FR, ES, IT, PT (Portugal), NL und PL.
Zuerst alle 150 heiklen Texte (Datenschutz, Zustimmung, Hinweise, Bezahlseite, Wert, Gutachten, Echtheit, Nachbau,
Flohmarkt, Urteil, Sicherung, Löschen, Abo, gratis). Dazu etwa 120 weitere Texte mit Wörtern wie „Wert“, „Gutachten“, „gratis“,
„iPhone“ und 170 zufällig gewählte Texte, alle in allen sechs Sprachen. Außerdem alle Reiter-Namen auf Länge geprüft.
`scripts/check_strings.py` endet mit „Übersetzungen OK“. Platzhalter, Schlüssel und Reihenfolge sind unverändert.

Keine gefährlichen Überversprechen gefunden: Kein Text macht aus der Schätzung eine Garantie, ein Gutachten oder einen
Echtheitsnachweis. Alle Datenschutz-Texte sagen in allen Sprachen dasselbe wie das Deutsche, also was übertragen wird und was auf dem iPhone bleibt.

## Französisch: 9 Änderungen
- `expert.certified_appraiser`: „expert agréé“ (rechtlich festgelegter Begriff) ersetzt durch „expert assermenté“. Das entspricht genau dem deutschen „vereidigt“.
- `result.disclaimer`: „sans valeur d'expertise“ (missverständlich) wird zu „et ce n'est pas une expertise“.
- `verdict.bargain.d`: holprigen Satz geglättet. `verdict.check.default`: „au dessous“ wird zu „sur le dessous“.
- `era.century`: „Siècle %d“ wird zu „%de siècle“. `badge.collection_10`: „Petit cabinet de curiosités“ (Wunderkammer).
- `next.tab.inquiry`: kürzer „Enchères“. `guide.silver.s4.h`, `flea.tips.1`: ohne männliche Form bzw. idiomatischer.
- Offen: Abzeichen-Namen wie „Chasseur de bonnes affaires“ sind männlich, so wie im Deutschen („Schnäppchenjäger“).

## Spanisch: 57 Änderungen
- Wichtigster Fund: Die App nannte jede KI-Einschätzung „tasación“ bzw. „tasar“. Auf Spanisch heißt das „Gutachten“ oder „amtliche Bewertung“.
  Überall, wo das Deutsche „Einschätzung“ sagt, steht jetzt „valoración/valorar“ (z. B. `scan.button`, `paywall.headline`, `home.free.line`, `core.capture.private`).
  „tasación/tasador“ bleibt nur dort, wo das Deutsche „Gutachten/Gutachter“ sagt.
- `value.dealer.hint`: „Precios de venta“ (= Verkaufspreise) widersprach dem Satz selbst. Jetzt steht dort „Precios pedidos“ (Angebotspreise).
- `result.disclaimer`, `mw.result.disclaimer`: jetzt klar „no es un peritaje“.
- Ohne männliche Form: „tú mismo/a ti mismo“ wird zu „por tu cuenta“ (`sample.answer`, `guide.care.s3.b`, `mw.decision.diy`, `mw.q.skill.*`, `backup.ready.body`).
- `flea.bought.title`, `acq.enter.title`, `mw.detail.sold.title`: Zeitform wie in Spanien üblich („¿Cuánto has pagado?“).

## Italienisch: 7 Änderungen
- „da solo / te stesso“ (männlich) wird zu „per conto tuo / in autonomia / tu“ (`sample.answer`, `guide.care.s3.b`, `guide.selling.s4.b`, `mw.guide.intro`, `mw.q.skill.experienced`, `backup.ready.body`).
- `badge.collection_10`: „Piccolo armadio“ (kleiner Schrank) war falsch. Jetzt steht dort „Piccola camera delle meraviglie“.
- Offen: `mw.tab.bench` „I miei mobili“ hat 13 Zeichen, also eins mehr als ideal. Eine gute kürzere Form gibt es nicht.

## Portugiesisch (Portugal): 38 Änderungen
- „feira da ladra“ überall ersetzt durch das neutrale „feira de velharias“. Der Reiter `tab.flea` heißt jetzt „Velharias“ (vorher 14 Zeichen).
- Gutachten und KI-Schätzung hießen beide „avaliação“. Für Gutachten steht jetzt „peritagem“ (`appraisal.enter.*`, `detail.appraised`, `inventory.appraised`, `export.source.appraisal`, `core.consent.local.detail`, `backup.ready.body`, CSV-Kopf).
- Grammatik: `sample.answer` „Não cole tu“ wird zu „Não coles“. Ohne männliche Form: „tu mesmo/sozinho/ti próprio/obrigado“ umformuliert (`inquiry.thanks`, `guide.care.s3.b`, `mw.decision.diy` …).
- `badge.collection_10`: „Pequeno armário“ (Schrank) wird zu „Pequeno gabinete de curiosidades“. `mw.tab.bench` kürzer „Meus móveis“, `next.tab.inquiry` „Leiloeira“.

## Niederländisch: 24 Änderungen
- `expert.certified_appraiser`: „erkend“ wird zu „beëdigd taxateur“ (= vereidigt). `mw.result.disclaimer`: Das Deutsche sagt nur „Sachverständiger“, deshalb steht dort jetzt einfach „taxateur“ ohne „erkend“.
- „keurmerk“ (Prüf-/Gütesiegel) wurde für jede Marke benutzt. Jetzt steht „merkteken“, „keurmerk“ nur noch bei Silber-Punzen. Künstler-„handtekening“ heißt jetzt „signatuur“.
- `guide.porcelain.s1.b`: „vaatwerk“ (Geschirr) als Keramikart war falsch und ist korrigiert. `guide.porcelain.s3.b`: „afdruk“ wird zu „decal“.
- `verdict.leave.d`: Befehlsform „ding“ statt „dingt“. `listing.hint`: „Kleinanzeigen“ wird zu „Marktplaats“. `flea.stat.advantage`: „waardevoordeel“.

## Polnisch: 36 Änderungen
- `flea.asking`, `flea.bar.asking`: „cena wywoławcza“ (Ausrufpreis bei Auktionen) wird zu „cena żądana“. `detail.flea.asking`, `flea.row.skipped`: „zapytane“ (= „befragt“) war falsch und ist korrigiert.
- Alle männlichen Vergangenheitsformen für „du“ sind neutral umformuliert, z. B. `flea.bought.title`/`acq.enter.title` „Ile kosztował zakup?“, alle Abzeichen-Texte („Pierwszy przedmiot oceniony.“), `refine.lead`, `sold.enter`, `detail.checklist.hint`, `result.checklist`, `mw.q.channels.title`, `mw.q.goal.decide`.
- „sam/samemu“ wird zu „samodzielnie“ (`sample.answer`, `guide.care.s3.b`, `guide.selling.s4.b`, `ladder.hint`, `mw.q.skill.*`, `mw.decision.diy`).
- `mw.result.disclaimer`: „uprawnionego“ gestrichen (stand nicht im Deutschen). `listing.hint`: „Kleinanzeigen“ wird zu „OLX“.
- Offen: Zahlen bei Mehrzahl werden als „Przedmioty: %d“ umgangen. Das ist korrekt, klingt aber etwas technisch. Richtig gelöst wäre es nur mit Mehrzahl-Regeln (stringsdict).

## Übergreifende Zweifel
- Abzeichen-Namen (Jäger, Reisender, Detektiv) sind in FR/ES/IT/PT/PL männlich, so wie im Deutschen. Ich habe sie bewusst so gelassen.
- `badge.treasure.d` nennt in allen Sprachen die Zahl 500 ohne Währung. Das Englische macht es genauso, offenbar mit Absicht.
- `expert.certified_appraiser` ist in allen Sprachen ein Fachbegriff für vereidigte Sachverständige. Bitte prüfen, ob die App diesen Ausdruck nur dann zeigt, wenn das wirklich gemeint ist.
