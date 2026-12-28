# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Zweig `claude/pruefung-farbsaison`, Stand `6fd835b55fc955400d9636ba2bb5bfb624156865`. Quelltext gelesen; Paletten, Farbrechnung, Tücher-Test, Festschreiben, Lage des Tuchs und Foto-Prüfung mit den echten Regeln unter Linux nachgerechnet. Kein iPhone, kein Mac, keine echte KI-Antwort.

**Prüflauf:** Zu diesem Stand gibt es keinen. Die drei Läufe des Zweigs (zuletzt 51105306544, 22.12., Stand `df5f4c2cb`) sind rot. „65 Tests grün“ steht nur im Commit-Text; 65 Tests sind im Quelltext. **Ältere Aufgaben:** `Farbsaison.md` mit Funktionsaufgaben gibt es nicht, nur den Design-Bericht.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren. Vier mittlere Mängel (M1 bis M4), der wichtigste ist M1. Ob die KI die 12 Typen über alle Hauttöne gerecht trifft, ist ungeprüft.

Pfade ohne Ordner liegen unter `Apps/Farbsaison/Sources/` oder `Sources/Views/`.

## Mittlere Mängel

### M1: Abweichendes Selfie: Der alte Typ steht über der Begründung für den neuen
- **Alltag:** häufig. Bei jedem Selfie, das einen anderen Typ zeigt, auch wenn eine zweite Person sich fotografiert.
- **Ablauf (nachgerechnet):** Typ ist Sanfter Herbst, das neue Selfie ergibt Sanfter Sommer mit Nachbar Sanfter Herbst. Groß steht „Sanfter Herbst“, direkt darunter die Begründung der KI für Sanfter Sommer, dazu „Was dafür spricht“ mit dessen Merkmalen und „Knapp dahinter: Sanfter Herbst“. Dass das Selfie etwas anderes zeigt, kommt erst nach den zwölf Farben.
- „Beide Typen als Tücher vergleichen“ führt dann zur Anprobe ohne den zweiten Typ, gerade wenn man ihn braucht. Ist der Nachbar ein dritter Typ, stehen auf „Typ“ und „Farben“ Name und Unterschiedssatz, die zum anderen Selfie gehören.
- **Ursache:** Name aus `reading.type` (ReadingResultView:38, 133), Text aus `result.why` (:120, 144), Nachbar aus `result.runnerUpType` (:99). `latestAnalysis` nimmt die neueste Auswertung, auch wenn sie einen anderen Typ zeigt (Models:343; DrapeView:27, TypeView:71, PaletteView:45, 218).
- **Lösung:** Bei Abweichung oben „Dieses Selfie zeigt eher …“ mit Begründung und Merkmalen des erkannten Typs, darunter „Dein Typ bleibt …“ und der Knopf zum Wechseln. Vergleichstyp ist dann der erkannte Typ. Sonst Nachbar und Satz nur aus der neuesten Auswertung nehmen, die den geltenden Typ zeigt.
- **Test:** Verlauf Herbst, dann Sommer mit Nachbar Herbst: Name, Begründung und Merkmale gehören zum selben Typ, der Nachbar ist nie der angezeigte Typ, die Anprobe bietet Sommer an.

### M2: „Sicherheit hoch“, obwohl gleich viele Selfies widersprechen
- **Alltag:** gelegentlich, bei Menschen zwischen zwei Typen und wechselndem Licht. Die Sicherheit ist das Hauptversprechen der App.
- **Nachgerechnet:** Herbst, Sommer, Herbst, Sommer, Herbst, Sommer, jedes Mal KI-Sicherheit gering: „An 3 Tagen bestätigt · Sicherheit hoch“. Drei Selfies Herbst, fünf Sommer: ebenso „hoch“. Bei reinem Münzwurf zwischen zwei Typen an sechs Tagen steht in 81 % der Verläufe „hoch“, in 31 % aller Verläufe ist höchstens die Hälfte der Tage dafür.
- Umgekehrt: erst Herbst, dann viermal Sommer. Es bleibt „Sanfter Herbst, noch nicht bestätigt“, dazu die Bitte um ein weiteres Selfie. Dass Sommer an vier Tagen erkannt wurde, sagt die App nirgends.
- **Ursache:** `certainty` und `confirmations` zählen nur die Treffer, nie die Widersprüche (Models:270, 307). Auch die Bezahlseite verspricht „noch ein Tag, dann ist die Sicherheit hoch“.
- **Lösung:** „hoch“ nur, wenn Tage für den Typ klar überwiegen (zum Beispiel mindestens 3 dafür und höchstens ein Viertel dagegen), sonst höchstens „mittel“ und „An 3 von 6 Tagen“. Zeigt ein anderer Typ mehr Tage, den Wechsel anbieten. Bezahlseite an dieselbe Regel binden.
- **Test:** die drei Verläufe oben in `testCertaintyNeedsConfirmation`. Der Test prüft heute nur Zählwerte ohne Widerspruch.

### M3: Ohne KI-Adresse wird das Beispiel als eigener Farbtyp gespeichert
- **Alltag:** nur in Fassungen ohne Adresse, die gibt es aber: `testapps-bauen.yml:55` baut immer so, `testflight.yml` gibt nur eine Warnung aus. Im Laden wäre es schwer.
- **Ablauf:** Jedes Selfie ergibt Sanfter Herbst mit „Heller Ton mit goldenem Einschlag und Sommersprossen“ unter dem eigenen Gesicht. Der Satz „Beispiel-Ergebnis“ steht im Ergebnis, danach nirgends mehr. Es wird als Typ gesichert, steht in „Typ“, „Farben“, Verlauf und Teilbild, kostet ein Gratis-Selfie, und am nächsten Tag heißt es „An 2 Tagen bestätigt“. Der Eintrag trägt kein Kennzeichen und zählt später neben echten Selfies weiter.
- **Ursache:** FarbsaisonApp:12 übergibt das Beispiel immer; `save()` prüft `isDemo` nur für das Selfie im Arbeitsspeicher (ReadingResultView:294), nicht vor dem Sichern (:304 bis 322). Der Kern zählt es (ScanFlow:678).
- **Lösung:** Beispiel nur beim Bildschirmfoto-Start übergeben, sonst `nil`. Der Kern meldet dann „nicht eingerichtet“, vor Zählung und Versand. So ist es bei Wohnidee gelöst.
- **Test:** ohne Startargument ist das Beispiel `nil`; nach einem Versuch null Einträge und drei Gratis-Selfies.

### M4: Pflichtangaben in `Resources/PrivacyInfo.xcprivacy` fehlen (vor dem Hochladen)
- **C617.1 fehlt** (nur CA92.1). Der Kern liest Dateizeiten (`AI/ResultCache.swift:41`). Apple beanstandet das beim Hochladen.
- **Geräte-Kennung fehlt:** Mit jedem Selfie geht `X-Device-Id` mit (AnalysisClient:136). Datenschutzseite und Datenblatt nennen sie, das Manifest nur Fotos. Auch die Angaben zu Haar, Augen und Haut fehlen dort.
- **Lösung:** beides eintragen, App-Datenschutz im Laden gleich ausfüllen. **Test:** Manifest lesen, beide Gründe und die Kennung vergleichen.

## Kleine Mängel

| Nr. | Befund | Lösung und Test |
|---|---|---|
| K1 | Zweite Person: Die App kennt nur einen Menschen und sagt das nirgends. Zeigt das Selfie einer Freundin denselben Typ, zählt es als Bestätigung; ihr Selfie liegt dann bis zum Beenden unter der eigenen Anprobe. | Im Ergebnis „Nur ansehen, nicht zu mir zählen“. Test: danach Typ, Zähler und Foto unverändert |
| K2 | „Für jeden Hautton“ (`intro.examples`, 8 Sprachen) ist nicht belegt. Die KI-Anweisung nennt weder dunkle Haut noch Brille, getönte Gläser, farbige Linsen oder mehrere Gesichter. | Anweisung ergänzen (Tiefe der Haut allein entscheidet nicht über Dunkler Herbst oder Winter; Brille ab). Mit KI je Hautton Monk 1 bis 10 mehrere Gesichter auswerten, bis dahin den Satz streichen |
| K3 | Spanisch, Hauptfrage im Tücher-Test: „¿Con cuál se ve tu cara más clara?“ liest sich wie „Womit sieht dein Gesicht heller aus?“. Das fragt nach hellerer Haut und verfälscht den Test. | zum Beispiel „¿Con cuál se ve tu cara más fresca y definida?“, muttersprachlich gegenlesen |
| K4 | „Ich“ sagt, zum KI-Dienst gehen „nur“ Selfie, Handgelenk, Angaben und Sprache. Land und zufällige Kennung fehlen (`privacy.long`). „Alle Daten löschen“ lässt die Kennung im Schlüsselbund, ohne es zu nennen. | beides nennen oder Kennung mit löschen |
| K5 | Schmuck: Das Ergebnis zeigt den Rat der KI, „Farben“ den festen Rat der Jahreszeit (PaletteView:228). Beide können sich widersprechen, etwa Silber gegen Gold. | überall den festen Rat; Test über alle 12 Typen |
| K6 | Zum neuen Typ gewechselt, dann Haarfarbe berichtigt: Der Wechsel wird still zurückgenommen (Models:215). | Wahl behalten, wenn wieder derselbe Typ erkannt wird |
| K7 | „Selfie behalten“ ein- und wieder ausschalten löscht ein älteres Tücher-Foto ohne Hinweis (ReadingResultView:280 bis 285). | erst beim Schließen ersetzen |
| K8 | Sehr dunkle Haut vor dunkler Wand bei knappem Licht wird als „zu dunkel“ gemeldet (gerechnet: nur Monk 10). „Trotzdem“ geht. | Grenze am Gesicht messen, am Gerät prüfen |

## Schwerpunkte im Einzelnen

| Punkt | Ergebnis | Beleg |
|---|---|---|
| 12 Typen im Tücher-Test | bestanden | Alle 19.683 Antwortfolgen gerechnet: jeder Typ erreichbar, je 1.121 bis 1.427 Mal, warm und kühl, hell und dunkel genau gleich oft; 6.859 ohne klares Ergebnis. Mit 10 % Fehlgriffen stimmt die Jahreszeit in 73 bis 80 %. Hautton geht nicht ein |
| 12 Typen aus dem Selfie | nicht prüfbar | entscheidet allein die KI; Rezept lässt alle 12 zu, kein Vorzug im Code; siehe K2 |
| Erste Richtung bei schwarzem Haar | bestanden | alle 12 Kombinationen: warm, kühl und neutral kommen vor, als „nur erste Richtung“ gekennzeichnet |
| Kunstlicht, Filter, starke Schminke | am Quelltext bestanden | Ablehnung ohne Kosten, Licht-Check davor; erkennen muss es die KI, eine eigene Messung auf dem iPhone gibt es nicht |
| Gefärbtes Haar | am Quelltext bestanden | Naturfarbe geht als Hinweis mit, berichtigen ohne Kosten |
| Festschreiben, gleiches Foto, gleicher Tag, Löschen, selbst gewählt | bestanden | Models:263 bis 300; Rest M1, M2, K6 |
| Sicherheit nach einem Selfie | bestanden | nie „hoch“, auch wenn die KI es sagt |
| Paletten | bestanden | je 12 Farben und 4 Meide-Farben, Leiste vollständig, alle Namen da, kein Name zugleich in Palette und Meiden; Schrift auf Farbe mindestens 4,55 zu 1 |
| Tuch unter dem Gesicht | bestanden, gerechnet | 50.000 Lagen: Tuch immer direkt unter dem Kinn, nie leerer Rand |
| Anprobe und Tücher-Test ohne Netz | bestanden am Quelltext | kein Netzaufruf, Gesicht sucht Apple Vision auf dem iPhone |
| Kleidung prüfen | bestanden | leicht verfälschte Meide-Farben gelten in höchstens 0,8 % als passend. Lampenlicht: ohne Ausgleich 101 von 144 Palettenfarben erkannt, mit Ausgleich alle 144; Hinweis auf Tageslicht steht dabei |
| Aussehen, Herkunft, Alter | bestanden am Quelltext | Anweisung verbietet es, feste Texte sprechen nur über Farben |
| Alter ab 16 | bestanden | ohne Geburtsjahr beginnt der Fragebogen immer dort |
| Gesicht | bestanden | Selfie nur im Arbeitsspeicher, gespeichert nur auf Wunsch; Datenschutzseite stimmt damit überein |
| 8 Sprachen | bestanden | `check_strings.py`: Übersetzungen OK; Rest K3 |
| Rezept `colortype` | 4 von 4 Tests grün | hier ausgeführt |
| Tests abgeschwächt | nein | Gegen `df5f4c2cb`: nur `testFanGeometry` weg, weil es den Fächer nicht mehr gibt; 34 neue |

**Verlorene Funktionen:** keine.

**Vor dem Einreichen:** Das geänderte Rezept liegt nicht auf dem Sammelzweig `hebc7k`. Ohne Veröffentlichung kommen niederländische und polnische Antworten auf Englisch. Braucht Inhaber: Name und Anschrift in `docs/farbsaison/privacy.html`.

**Wartet auf Fotos:** abweichendes Selfie, Vergleich zweier Farben am eigenen Foto, sehr dunkle Haut mit dunklem Tuch, Bezahlseite nach zwei Tagen.

**Nicht prüfbar:** Güte und Gleichmaß der KI (Hauttöne, Kunstlicht, Schminke, Brille), Vision am echten Gesicht, Kamera, Käufe, Bau unter Xcode.

## 28.12., Funktion nach Lauf 1

Geprüft: Stand `5b4589f9e750bc0cf538877512ca427b742cb1c1` gegen `6fd835b55fc955400d9636ba2bb5bfb624156865`. Der Bericht des Bauers wurde als Behauptung behandelt.

**Urteil: M1 bis M4 sind behoben, K1 bis K7 behoben, K8 nur im Hinweistext. Kein neuer schwerer oder mittlerer Mangel, sechs neue kleine.**
Das gilt für Code-Lesen und Nachrechnen. Gebaut und auf einem Gerät gesehen wurde dieser Stand hier nicht.

### So wurde geprüft

- Alle Änderungen gelesen (28 Dateien). Der Kern ist unverändert.
- Die echte Rechenlogik (`Models`, `SelfieTally`, `SelfieLog`, mit nachgebautem einfachem Speicher) unter Linux übersetzt und ausgeführt.
- 20.000 zufällige Verläufe mit 229.388 geprüften Zuständen: neue Selfies am selben und an anderen Tagen, Löschen, Berichtigen, „Das bin nicht ich“, Wahl von Hand, Wechsel-Angebot annehmen. **Kein Regelbruch.** Geprüft wurde: Typ wechselt nie still; „hoch“ nur mit mindestens zwei Tagen und höchstens einem Viertel dagegen; „noch ein Tag“ hält immer; Vergleichstyp ist nie der eigene Typ; „Das bin nicht ich“ stellt Typ und Stand wieder her.
- Übersetzungsprüfung OK. Proxy-Test 5 von 5.

### Mittlere Mängel aus der ersten Runde

| Nr. | Ergebnis | Beleg |
|---|---|---|
| M1 Typ und Begründung passen nicht zusammen | bestanden | `ReadingResultView.swift`: Name, Farben, Begründung und Nachbar kommen aus demselben Selfie (`type` = `result.type`), der gültige Typ steht darüber. Typ, Farben und Anprobe nutzen alle `ColorInsights.companion`. |
| M2 „hoch“ trotz Widerspruch | bestanden | `SelfieTally.swift`, `Models.swift` (`certainty`). A,S,A,S,A,S: „An 3 von 6 Tagen erkannt · Sicherheit gering“. 3 gegen 5 Tage: „gering“ und Wechsel-Angebot. |
| M3 Beispiel als eigenes Ergebnis | bestanden | `RootView.swift` (`scanResult` nur bei Bildschirmfotos, `startScan` sagt es vorher), zweite Sperre in `save()`. |
| M4 Datenschutz-Datei | bestanden | `PrivacyInfo.xcprivacy`: C617.1, Kennung und eigene Angaben eingetragen, Datei lesbar. |

### M2 mit eigenen Folgen

| Folge | Anzeige | Urteil |
|---|---|---|
| A, S | 1 von 2 Tagen, gering, „nicht einig“ | verständlich |
| A, S, S | 1 von 3, gering, Angebot S (2 von 3) | verständlich |
| A, A, S oder A, S, A | an 2 Tagen bestätigt, ein Tag fehlt | richtig |
| A, A, A, S | an 3 Tagen bestätigt, hoch | richtig, genau ein Viertel dagegen |
| fünfmal A an einem Tag | noch nicht bestätigt | richtig |
| A, dann dreimal S an einem Tag | 1 von 2, gering, kein Angebot | richtig |
| A und S an jedem von 3 Tagen | „An 3 Tagen bestätigt · mittel“ | Widerspruch nicht genannt (N3) |
| S, S, dann im Tücher-Test A gewählt | „Selbst gewählt“, sofort Angebot zurück zu S | siehe N1 |

**Pendelt das Angebot?** Kaum. Nach einem Wechsel braucht es mehr Gegentage als vorher (nach A,S,S und Wechsel zu S erst nach zwei weiteren A-Tagen, danach noch mehr). Durchgerechnet über 20 Selfie-Tage, wenn man jedes Angebot annimmt:

| Anteil der Tage mit dem häufigeren Typ | kein Wechsel | 1 | 2 | 3 |
|---|---|---|---|---|
| 50 % (reiner Zufall) | 49 % | 35 % | 13 % | 2 % |
| 70 % | 62 % | 28 % | 8 % | 1 % |
| 80 % | 76 % | 18 % | 4 % | 0 % |

**Zeitzonen:** Nach einer Fernreise können zwei Selfie-Tage zu einem verschmelzen (Beispiel Tokio: aus 3 Tagen werden 2). Die Zahl kann sich dadurch leicht ändern, der Typ nicht. Selten, ohne Schaden, kein Mangel.

### Kleine Mängel aus der ersten Runde

| Nr. | Ergebnis | Bemerkung |
|---|---|---|
| K1 zweite Person | bestanden | „Für jemand anderen“: Angaben gehen nicht mit, nichts wird gespeichert. „Das bin nicht ich“ geprüft, Randfälle N2 und N4. |
| K2 Hauttiefe, Brille, Linsen, mehrere Gesichter | bestanden im Text | Regeln stehen in `colortype.ts`, „Für jeden Hautton“ ist weg. Wirkung mit echter KI nicht geprüft; sie gilt erst, wenn der Dienst neu veröffentlicht ist. |
| K3 spanische Testfrage | bestanden | fragt nicht mehr nach hellerer Haut |
| K4 Land und Kennung | bestanden | in Profil, Zustimmung und Löschtext, alle acht Sprachen; auch in der Datenschutzseite |
| K5 Schmuck | bestanden | überall der feste Rat der Jahreszeit |
| K6 Berichtigen | bestanden | gewählter Typ bleibt, der Eintrag zählt nicht doppelt |
| K7 „Selfie behalten“ | bestanden | wirkt erst beim Schließen, auch beim Berichtigen |
| K8 dunkle Haut vor dunkler Wand | teilweise | Der Hinweis ist jetzt passend und erlaubt „trotzdem“. Die Messung selbst liegt im Kern und ist unverändert. |

### Neue Mängel (alle klein)

| Nr. | Ablauf und Folge | Häufigkeit | Lösung und Test |
|---|---|---|---|
| N1 | Die eigene Entscheidung beendet das Thema nicht. Wer im Tücher-Test einen Typ übernimmt, sieht sofort „Deine Selfies zeigen öfter einen anderen Typ“, ohne „so lassen“. Bei Gleichstand rät die App weiter zum Tücher-Test, auch wenn er gerade gemacht wurde (`TypeView.swift` `offer`, `nextStep`). Die Aussagen stimmen, wirken aber wie ein Widerspruch. | ab und zu, bei Nutzern des Tücher-Tests | Knopf „Bei A bleiben“; danach erst nach einem neuen Selfie-Tag wieder anbieten, ebenso nach einem Tücher-Test. Test: S,S, Wahl A: kein Angebot, bis ein neuer Tag dazukommt. |
| N2 | Erstes Selfie, auf der Ergebnisseite die Erinnerung einschalten, dann „Das bin nicht ich“: Der Eintrag ist weg, die Erinnerung ans Bestätigen bleibt (`removeFromMine` ruft `ConfirmReminder.cancel` nicht auf; `HistoryView.delete` tut es). | selten | Erinnerung löschen, wenn kein Eintrag bleibt. Test dazu. |
| N3 | Zeigt jeder Tag beide Typen, steht „An 3 Tagen bestätigt · Sicherheit mittel“ ohne Hinweis auf den Widerspruch. | selten | Solche Tage bei `isContested` mitzählen. Test: 3 Tage je A und S. |
| N4 | „Das bin nicht ich“ sagt „wieder wie vorher“. Das stimmt nicht ganz bei einem schon bekannten Foto (der alte Eintrag geht mit weg) und wenn man vorher „Selfie behalten“ und dann „Berichtigen“ gewählt hatte (das alte Tücher-Foto ist ersetzt). | sehr selten | Bei bekanntem Foto den Knopf weglassen oder anderen Satz zeigen; Foto erst nach dem Berichtigen übernehmen. |
| N5 | Weicht das Selfie ab, zeigt die Seite die Farben von S. Der Hauptknopf „Palette ansehen“ öffnet aber die Palette des gültigen Typs A. | öfter, ohne Schaden (oben steht „Dein Typ bleibt A“) | Knopf dann „Meine Palette ansehen“ oder „Fertig“. |
| N6 | Ohne eingerichteten Dienst öffnet sich direkt nach der Begrüßung noch die Kamera; die Meldung kommt erst nach dem Foto (`wantsImmediateScan` umgeht die Prüfung in `startScan`). Nichts wird gesendet oder gezählt. | nur in Fassungen ohne Dienst | dieselbe Prüfung auch dort |

### Tests, Ansichten, Sprachen

- **Alte Tests:** unverändert, nichts abgeschwächt. Neu ist nur `FarbsaisonLauf1Tests.swift`. Die Erwartungen stimmen mit meinen eigenen Rechnungen überein.
- **Ohne Test:** die Meldung beim Antippen von „Selfie“ ohne Dienst sowie N1 bis N6.
- **Neue Ansichten:** beim Lesen kein Typfehler gefunden; die im Test benutzten Kern-Aufrufe gibt es mit passenden Namen. Das ersetzt keinen Bau.
- **Acht Sprachen:** alle neuen Texte vorhanden, Platzhalter richtig, Sinn stimmt überein. Nicht von Muttersprachlern gelesen.

**Verlorene Funktionen:** keine.

### Offen und nicht prüfbar

- **GitHub-Läufe: Stand offen.** Auftragsgemäß nicht abgefragt.
- Bau mit Xcode, echter Speicher und die neuen Tests als echte Testläufe: hier nicht möglich.
- Ergebnisse der KI bei dunkler Haut, Brille, gefärbtem Haar und mehreren Gesichtern: nur mit echten Fotos prüfbar.
- **Wartet auf Fotos:** abweichendes Ergebnis (auch groß, dunkel, polnisch), Mehrheits-Angebot, Vergleich am eigenen Foto, dunkle Haut mit dunklem Tuch, ohne Dienst, Blatt vor dem Selfie in großer Schrift, kleinste Schrift.
