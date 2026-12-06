# Gegenlesen: leitfaden-premium-1

Stand: 2026-11-30 16:19 UTC · Modell: gpt-6.2-astra (Denkstufe high) · Dateien: docs/design/PREMIUM_LEITFADEN.md docs/qualitaet/gegenlesen/eingabe/macrofactor-bilder.enc docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-3-start.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-3d-mahlzeiten.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-3k-rezepte.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-4-ergebnis.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-5-fortschritt.jpg docs/qualitaet/gegenlesen/eingabe/gainplate/gainplate-6-profil.jpg · geschätzte Kosten: 0.34 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## A. Die zehn stärksten Signale in den ersten 30 Sekunden

Die Teamgröße erkennt man nicht zuverlässig. Was Nutzer erkennen, ist **Produktreife**: Verstehe ich die App, reagiert sie auf mich, und kann ich dem Ergebnis trauen?

| Rang | Signal | Beispiel |
|---:|---|---|
| 1 | **Der erste Bildschirm beantwortet sofort eine echte Frage.** | Apple Wetter zeigt Ort, Temperatur und Wetterlage, bevor man ein Diagramm lesen muss. |
| 2 | **Die erste Handlung reagiert sofort**, auch wenn das Ergebnis länger braucht. | In Apple Karten bewegt sich die Karte mit dem Finger; neue Kartendetails dürfen nachladen. |
| 3 | **Der Kernvorgang gelingt ohne Anleitung.** | In Notizen führt „Neue Notiz“ direkt in ein beschreibbares Blatt. |
| 4 | **Das Ergebnis ist eindeutig.** Ich weiß, was sich durch meinen Tipp geändert hat. | In Apple Fotos erscheint das eben aufgenommene Bild in der Mediathek; kein Erklärungstext nötig. |
| 5 | **Die Blickführung stimmt.** Wichtiges ist groß, Zusammengehöriges steht zusammen. | DB Navigator gruppiert Abfahrtszeit, Verbindung und Gleis, statt alle Angaben gleich zu behandeln. |
| 6 | **Navigation verhält sich vorhersehbar.** Zurück führt an die richtige Stelle. | In Mail kommt man aus einer Nachricht wieder in die zuvor betrachtete Nachrichtenliste. |
| 7 | **Wörter und Zahlen sind präzise.** Keine interne Fachsprache, keine Zahl ohne Bezug. | Apple Health unterscheidet bei Messwerten zwischen Wert, Zeitpunkt und Datenquelle. |
| 8 | **Der erste Start verlangt nicht mehr Vertrauen als nötig.** | Die Kamera-App lässt einen fotografieren, ohne erst ein Profil anzulegen. |
| 9 | **Auch eine Ausnahme hat einen brauchbaren Ausgang.** | In Google Maps kann eine zuvor geladene Offlinekarte bei fehlender Verbindung weiterhelfen. |
| 10 | **Ein eigenes Gestaltungsmotiv vermittelt Information.** | Die Aktivitätsringe in Apple Fitness sind zugleich Erkennungszeichen und lesbarer Tagesstand. |

## B. Kritik am Entwurf

**Richtig:** Wiederkehrende Bausteine, ehrliche Schätzungen, verständliche Fehler und ein durchgängiger Hauptweg sind die richtige Investition. Von MacroFactor würde ich vor allem `-07` übernehmen: Die Erklärung zum Gewichtstrend steht genau dort, wo beim Lesen der Kurve die Frage entsteht. Nicht übernehmen würde ich die leere Gleichung mit „k. A.“ in `-02` oder die zerbrochenen Tastenbeschriftungen in `-26`.

| Thema | Was ich ändern würde |
|---|---|
| Bewegung | Nicht die Anzahl der Übergänge begrenzen, sondern ihren Zweck benennen: **Woher kommt das Objekt? Was hat sich geändert?** Navigation und interaktives Zurück dem System überlassen. Keine flächendeckende Animation bei jeder Datenänderung. |
| Reaktionszeit | „Im nächsten Bild“ ist kein brauchbares Abnahmekriterium. Druckreaktion, erste bedienbare Ansicht und fertige Fotoauswertung **getrennt** auf einem echten, älteren unterstützten iPhone messen. |
| Haptik | Bedeutung statt Stärke festlegen. Ein erfolgreicher Eintrag ist ein Ereignis; das Antippen von „Speichern“ noch nicht. Keine zweite Haptik auf native Regler oder Picker legen. |
| Typografie | Vier Rollen sind ein guter Anfang, vier starre Größen nicht. Dynamic Type, Kontrast und der Wechsel von Spalten zu Zeilen sind wichtiger als ein überall identischer Schriftgrad. |
| Texte und Ton | „Du“ allein macht keinen Tonfall. Für GainPlate: **sachlich, nicht wertend**. „Ins Tagebuch eingetragen“ statt „Ziel geschafft“. Bei jeder Schätzung unterscheiden: Was sehe ich? Welcher Wert wird gespeichert? Was ist unsicher? |
| Erster Start | Nicht mit dem Fragebogen anfangen, sondern mit dem ersten Nutzen. Ein Foto schätzen oder eine Mahlzeit manuell eintragen lassen; Ziel und Trainingstage erst für den persönlichen Plan erfragen. |
| Randzustände | Es fehlen Zwischenfälle: Kamera verweigert, Auswertung abgebrochen, Doppeltipp, App im Hintergrund, genau eine Wiegung. Dafür braucht es definiertes Verhalten, nicht nur Belegbilder. |
| Store | Die ersten drei Bilder sollten einen **echten Vorgang** zeigen: „Mahlzeit fotografieren“ → „Portion anpassen“ → „Gewichtstrend verstehen“. Lesbar in Vorschaugröße, aktuelle deutsche Oberfläche, keine Genauigkeitsversprechen. Ein Video ist optional. |

Aus den Standbildern lassen sich Layout und Wortwahl beurteilen, **nicht** tatsächliche Latenz, Haptik oder Animationsqualität.

## C. Wirkung und Aufwand mit SwiftUI

Richtwerte für eine erfahrene Person bei vorhandener, funktionierender Datenlogik. Die Schätzungen gelten je Paket, nicht für die ganze App.

| Paket | Wirkung | Aufwand |
|---|---|---|
| „Heute“ und Ergebnis neu hierarchisieren; Texte und Haupttasten ersetzen | hoch | 1–2 Tage |
| Gemeinsame Textstile, Farben, Abstände, Listenzeile und Taste auf den Kernseiten | hoch | 2–3 Tage |
| Native Druckzustände, gezielte Haptik, reduzierte Bewegung | mittel | ½–1 Tag |
| Drei Store-Bilder aus dem fertigen Hauptablauf | mittel | 1–2 Tage |
| Fotoablauf inklusive Entwurf, Abbruch, Wiederaufnahme und Schutz vor Doppeleinträgen | hoch | 1–3 Wochen |
| Ersten Start umbauen und mit neuen Nutzern testen | hoch | 1–2 Wochen |
| Alle Kernseiten für VoiceOver, größte Schrift, Dunkelmodus und kleine Geräte abnehmen | hoch | 1–2 Wochen |
| Eigene Übergänge für jede Karte, animierte Zähler, individuelles Icon-Set | gering | mehrere Tage bis Wochen; **streichen** |
| Widget und Kurzbefehle allein für den Eindruck eines großen Anbieters | gering | zurückstellen, bis ein wiederkehrender Anwendungsfall belegt ist |

## D. Konkrete Startwerte

Keine Naturgesetze, sondern sinnvolle Defaults für GainPlate:

| Baustein | Vorgabe |
|---|---|
| Reaktion | Druckzustand sofort lokal, Ziel **≤ 100 ms beim 95. Perzentil**. Nicht auf Netz oder Analyse warten. Dauert die Analyse länger als etwa **400 ms**, Foto stehen lassen und „Foto wird ausgewertet …“ zeigen. Keine künstliche Mindestwartezeit. |
| Bewegung | Druck lösen: **120 ms, ease-out**. Auswahl oder Wertwechsel: **180 ms, ease-in-out**. Eigener räumlicher Übergang, falls nötig: **280 ms**, SwiftUI `.spring(duration: 0.28, bounce: 0)`. Push und Sheet nativ. Bei „Bewegung reduzieren“: kein Zoom, höchstens **120 ms** Überblendung. |
| Schrift | SF, bei Standardschriftgröße: **Titel 34 pt bold**, **Kennzahl 32 pt semibold**, **Inhalt 17 pt regular**, **Zusatz 13 pt regular**. Abschnittstitel und Tasten als betonten Inhalt mit 17 pt semibold. Alle Rollen skalieren; tabellarische Ziffern für wechselnde oder ausgerichtete Werte. |
| Formen | Karten **16 pt**, Haupttasten **12 pt**, kleine Kennzeichnungen **8 pt**, kontinuierliche Ecken. Haupttaste **50 pt** Mindesthöhe, alle Tippziele mindestens **44 × 44 pt**. Keine Schatten auf gewöhnlichen Listenkarten. |
| Abstände | Außen und Kartenpolster **16 pt**; Zahl zu Einheit **4 pt**; eng verwandte Inhalte **8 pt**; Listenzeilen vertikal **12 pt** Polster; Abschnitte **24 pt** auseinander. Bei großer Schrift wächst die Zeile, nicht die Zahl der Auslassungspunkte. |
| Haptik | Eigene diskrete Auswahl: `.selection` nur beim **Wertwechsel**. Bestätigter Tagebucheintrag: einmal `.success`. Blockierender Fehler: optional einmal `.error`, immer mit Text. Keine Haptik für Tabwechsel, Laden oder das Erreichen eines Körpergewichts. |

## E. GainPlate: die zwölf wirksamsten Änderungen

| Rang | Bildschirm | Konkrete Änderung und Wortlaut |
|---:|---|---|
| 1 | **Heute** | Die Haupttaste bucht derzeit einen vorgeschlagenen Shake als gegessen. **Erfassen vor Empfehlen.** Oben: **„Noch etwa 1.590 kcal bis zum Tagesziel“**, darunter **„Mahlzeit fotografieren“** und als Textaktion **„Manuell eintragen“**. Den Shake darunter als **„Idee für heute“** mit **„Portion prüfen“** anbieten. |
| 2 | **Foto-Ergebnis** | Nicht zwei große Spannen und danach eine dritte Zahlenzeile. Primär: **„Für dein Tagebuch“ · „ca. 750 kcal“**. Darunter **„ca. 72 g Eiweiß“**. Sekundär: **„Geschätzte Spanne: 580–920 kcal · 49–87 g Eiweiß“**. So ist *vor* dem Speichern klar, was im Tagebuch landet. |
| 3 | **Alle Hauptseiten** | Der leuchtende Foto-Knopf sieht selbst auf „Profil“ wie der aktive Reiter aus. Vier echte Ziele: **„Heute · Tagebuch · Fortschritt · Profil“**. **„Mahlzeit fotografieren“** ist eine Aktion in Heute und Tagebuch, kein fünfter Ort. |
| 4 | **Ergebnis → Heute/Tagebuch** | Taste **„Ins Tagebuch eintragen“**. Nach bestätigtem Speichern den tatsächlichen Eintrag zeigen: **„Gegrillte Hähnchenschenkel · ca. 750 kcal“**, dazu **„Rückgängig“**. Tagesstand gleichzeitig aktualisieren. Das belegt den Erfolg besser als Konfetti oder Vibration. |
| 5 | **Heute gegessen** | Die rechte Spalte priorisiert die Spanne; „gezählt 720“ ist klein und ohne Einheit. Zeile: **„Hähnchen mit Reis und Brokkoli“**, darunter **„13:00 · Foto-Schätzung“**, rechts **„ca. 720 kcal“**. **„Geschätzt: 550–870 kcal“** ins Detail. Bei Packungswerten **„260 kcal · Packungsangabe“** statt pauschal alles „Schätzung“ zu nennen. |
| 6 | **Fortschritt** | **„+1,5 kg“** nie ohne Bezugsgröße zeigen. Über die Kurve **„Gewicht · letzte 4 Wochen“**, darunter **„Punkte: Wiegungen · Linie: Trend“**. Die 67,5 kg nur dann **„Letzte Wiegung“** nennen, wenn es der letzte Messwert ist; andernfalls **„Gewichtstrend“**. Den Drei-Wochen-Vergleich ausdrücklich getrennt halten. |
| 7 | **Foto-Ergebnis** | **„Mittel sicher“** durch die konkrete Einschränkung ersetzen: **„Fett in Haut und Marinade lässt sich auf dem Foto schwer schätzen.“** Für die Portion genügt zunächst **„½ · 1 · 1½ · 2 Portionen“** plus **„Andere Menge“**; Regler erst dort zeigen. |
| 8 | **Heute** | Zweites „Heute“, „Dein Tag“, Serie und Gratiszähler aus dem Tagesstand entfernen. Kontext in einer Zeile: **„Aufbau · Woche 5 · Trainingstag“**. Unter der Hauptzahl: **„Geschätzter Rest: 1.320–1.860 kcal“**. **„Noch 3 Fotos gratis“** vor der Fotoauswertung zeigen, nicht als Dauerwerbung. |
| 9 | **Alle Hauptseiten** | Einheitliche, vollflächige Haupttaste statt Orange-Gelb-Verlauf und Leuchten; etwa dunkles Orange **`#AD3800`** mit Weiß. Orange aus gewöhnlichen Eiweißwerten entfernen. **„24 g Eiweiß“** ist Information, keine Aufforderung. |
| 10 | **Rezepte** | Zwei angeschnittene Filterreihen und den erklärenden Absatz ersetzen durch **„Mahlzeit: Alle“** und **„Filter“**. Musterzeile: **„Haferbrei mit Banane und Erdnussbutter“** / **„850 kcal · 32 g Eiweiß · 5 Min.“**. Zutaten und Allergene vollständig im Detail; für gesetzte Ausschlüsse bereits beim Filtern berücksichtigen. |
| 11 | **Profil · Trainingstage** | **„Mo · Di · Mi · Do · Fr · Sa · So“** statt „M D M D F S S“. Auswahl zusätzlich durch Haken kennzeichnen; VoiceOver etwa **„Montag, Trainingstag, ausgewählt“**. Das löst ein echtes Verständnisproblem, nicht nur ein Farbproblem. |
| 12 | **Profil · Ziele** | **„Mehr an Trainingstagen“** durch **„Trainingszuschlag“** ersetzen. Ergebnis direkt neben der Einstellung: **„Ruhetag: 2.960 kcal“** / **„Trainingstag: 3.210 kcal“**. Damit entfällt der erklärende Absatz unter der Karte. |

## F. Abnahme: 18 Ja/Nein-Fragen

1. Finden vier von fünf neuen Testpersonen binnen fünf Sekunden auf „Heute“ den Einstieg zum Erfassen?
2. Können vier von fünf vor dem Speichern sagen, welcher kcal-Wert im Tagebuch landet?
3. Ist beim Erststart eine Erfassung ohne vollständigen persönlichen Plan möglich?
4. Erscheint die Kameraanfrage erst nach „Mahlzeit fotografieren“?
5. Bleibt bei verweigerter Kamera „Manuell eintragen“ erreichbar?
6. Liegt die sichtbare Druckreaktion auf dem ältesten unterstützten Testgerät bei p95 ≤ 100 ms?
7. Bleibt das Foto bei langsamer Auswertung sichtbar, ohne dass die Bedienelemente springen?
8. Erzeugt ein Doppeltipp auf „Ins Tagebuch eintragen“ genau einen Eintrag?
9. Bleiben Foto und Portion nach einem Netzfehler für einen neuen Versuch erhalten?
10. Ist ein bestätigter Eintrag nach Neustart genau einmal vorhanden?
11. Kann der letzte Eintrag unmittelbar rückgängig gemacht werden?
12. Zeigen null Wiegungen einen Einstieg und eine einzelne Wiegung einen Punkt statt eines vermeintlichen Trends?
13. Sind bei größter Bedienungshilfen-Schrift alle Hauptaktionen vollständig lesbar und erreichbar?
14. Lässt sich der komplette Fotoablauf mit VoiceOver bedienen, einschließlich Portion und Bestätigung?
15. Erreichen normale Texte in Hell und Dunkel mindestens 4,5:1 Kontrast und alle Tippziele 44 × 44 pt?
16. Entfallen bei „Bewegung reduzieren“ räumliche Sonderübergänge und Hochzählanimationen?
17. Zeigt die Bezahlseite vor Abschluss Gesamtpreis, Abrechnungszeitraum und gegebenenfalls Verlängerung?
18. Zeigen die ersten drei Store-Bilder genau den Ablauf und die Begriffe der ausgelieferten deutschen Version?

## G. Mein ausdrücklicher Widerspruch

- **Nicht „System zuerst“, sondern „Kernvorgang zuerst“.** Ein perfekt gerasterter Knopf, der einen noch nicht getrunkenen Shake verbucht, bleibt der falsche Knopf.
- **Nicht jede Ansicht braucht eine Hauptzahl oder Hauptaktion.** Im Profil will man einen Wert finden und ändern. Zusätzliche Dominanz wäre dort Lärm.
- **12 statt 14 pt ist selten das Problem.** Optische Korrekturen, native Komponenten und große Schrift sind gute Gründe für Abweichungen. Prüft Lesbarkeit und Gruppierung, nicht Regeltreue als Selbstzweck.
- **Kein Pflicht-Tellerkreis, kein Verbot von Ladekreisen, kein Pflicht-Vorbildschirm für Berechtigungen.** Ein rechteckiges Essensfoto erhält mehr Information; ein kleiner Spinner in einer Taste kann genügen; ein eindeutig beschrifteter Kameraaufruf erklärt die Systemanfrage oft schon.
- **„Wir werden nicht als kleines Team erkannt“ ist kein Abnahmekriterium.** Der bessere Test: **Kann eine neue Person eine Mahlzeit erfassen, die Schätzung verstehen und einen Fehler ohne Hilfe korrigieren?** Genau dort lohnt sich die Sorgfalt.
