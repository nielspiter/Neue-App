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
