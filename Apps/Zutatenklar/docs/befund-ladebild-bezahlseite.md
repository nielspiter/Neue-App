# Befund Ladebild und Bezahlseite (ZK-0007, SOLL P10 und P11)

Stand: 6.12.2026, Code von `claude/zugang2-zutatenklar-nah` (Kern und Rezept unverändert geprüft). Nur Befund, es wurde
nichts am Code, an Preisen oder am Bezahlmodell geändert.

## 1. Fotos

| Foto | Ergebnis |
| --- | --- |
| Bezahlseite (normal und kleinste Schrift), Profil (normal, kleinste und große Schrift), Plan-Seite nach dem Fragebogen | Aufgenommen im privaten Foto-Lauf **Nr. 191** (Zweig `claude/zugang2-zk-0007-lauf`, Wegwerf, wird nie zusammengeführt; Lauf https://github.com/nielspiter/Neue-App/actions/runs/47627000129, Download „screenshots-Zutatenklar-1“, 1 Tag gültig). Namen beginnen mit `privat-`, stehen **nicht** in `screenshots.txt`; verschlüsselt liegen sie nur auf dem Wegwerf-Zweig (`qa/privat/Zutatenklar.enc`). Lauf grün, keine Warnung zu leeren Fotos. |
| Ladebild | **Kein Foto möglich ohne Kern-Änderung.** Mit `-shotScan YES` wartet der Kern nur 0,3 Sekunden (`AnalysisClient.swift:112-115`) und zeigt dann sofort das Ergebnis; es gibt kein Startargument, das das Ladebild anhält. Ohne `-shotScan` und ohne Dienst-Adresse bricht die Auswertung mit Fehler ab. Das Ladebild ist hier also nur aus dem Code belegt. |

Hinweis: Ich konnte die Fotos selbst nicht ansehen (Download vom Artefakt-Speicher ist in meiner Umgebung gesperrt, den
Schlüssel für die verschlüsselte Datei habe ich nicht). Die Aussagen unten zur Bezahlseite stützen sich daher auf den Code.
Wer die Fotos öffnet, prüft bitte besonders: Steht „Kündigen“ sichtbar? Steht „7 Tage gratis“? Ist der zweite Vorteil
(„Ohne Abo frei …“) als Vorteil gezeigt? Die Beispielpreise im Foto (19,99 € Jahr, 2,99 € Monat) kommen aus dem Rezept,
nicht von Apple.

## 2. Tabelle Soll gegen Ist

| Punkt | Soll | Ist (Beleg) | Urteil |
| --- | --- | --- | --- |
| Testzeit 7 Tage | 7 Tage gratis beim Jahresabo (SOLL P11, `APP.md:15`) | Rezept: `trialDays: 7` (`Sources/Recipe.swift:57`). Die echte Zahl auf der Bezahlseite kommt aber von Apple, so wie in App Store Connect eingestellt (`Access/Purchases.swift:141-154`); `trialDays` aus dem Rezept zeigen nur die Beispielpreise im Foto (`PaywallView.swift:116,794-795`). Das Monatsabo hat in den Beispielen keinen Test (`PaywallView.swift:800`). **Gegenläufig:** `docs/EINRICHTUNG.md:68` sagt „Jahresabo: Einführungsangebot kostenlos **3 Tage**“. | **Abweichung/Risiko:** Im Code 7, in der Einrichtungsanleitung 3. Was in App Store Connect steht, ist von hier nicht prüfbar. Frage 1. |
| Gratis-Zahl 10 | 10 Gratis-Prüfungen, überall dieselbe Zahl | `static let freeScans = 10` (`Recipe.swift:45`), derselbe Wert in `AppConfig` (`:51`), Bezahlseite `paywall.sub` (`:73`, Text `Localizable.strings:307` DE/EN), Plan-Seite `plan.price.*` (`PlanView.swift:45,69-73`, Strings Zeilen 51-55), Kern-Satz „Ohne Abo bleiben dir %d Auswertungen gratis“ (`PaywallView.swift:289-291`). Eine Quelle, kein Zahlendreher. | **stimmt** |
| Vorteile nur echte Abo-Vorteile | Nur, was es mit Abo gibt und ohne nicht | Zwei Zeilen (`Recipe.swift:75-76`): (1) „Unbegrenzt Zutatenlisten prüfen“ (`paywall.b.scans`), echter Abo-Vorteil. (2) „Ohne Abo frei: Lexikon, Hersteller-Fragen, Regal“ (`paywall.b.free`, Werte „✓ / ✓“): das ist **kein** Abo-Vorteil, es steht in der Vorteile-Liste (`PaywallView.swift:259-275`, Zeitleisten-Aufbau). Wiederholt außerdem, was `paywall.sub` schon sagt. Keine erfundenen Vorteile (keine Werbefreiheit, keine Sonderfunktionen). | **teilweise:** ehrlich im Inhalt, aber falscher Platz. Frage 2. |
| Kündigen sichtbar | Auf der Bezahlseite und im Profil | Bezahlseite: Zeile „Kündigen geht jederzeit direkt bei Apple, auch während der Gratis-Tage“ (`PaywallView.swift:293`, immer da) plus Kleingedrucktes mit „Jederzeit kündbar“ (`paywall.fine.trialDate`/`plain`, `PaywallView.swift:626-636`). Profil: Knopf „Abo verwalten oder kündigen“ mit Erklärung (`Profile/CoreSettingsView.swift:96-106`, öffnet Apples Abo-Seite `:42`), auch ohne Abo sichtbar. Plan-Seite: „jederzeit kündbar“ (`plan.price.both/yearly`). | **stimmt im Code.** Ob der Profil-Knopf ohne Scrollen im Foto zu sehen ist, am Foto `privat-zk7-profil*` prüfen (er steht unter dem Abo-Abschnitt, Reihenfolge `CoreSettingsView.swift:30-33`). |
| Ladeschritte ehrlich (vier Schritte) | Kein Fortschritt, der nicht stimmt | Vier Texte (`Recipe.swift:85`, `scan.step.1-4`). Der Kern zeigt sie **nach Zeit**, nicht nach echtem Fortschritt: jede Sekunde ein Schritt (`Capture/DiscoveryView.swift:66-72`); Zutatenklar nutzt die Abhaklisten-Variante (`Recipe.swift:36`, Darstellung `DiscoveryView.swift:191-225`), Schritt 4 dreht sich dann weiter, bis das Ergebnis da ist. Der Beleg-Test (`ScanFlow.swift:573-601`) hängt nichts davon ab. | **Abweichung (mild):** Die Schritte sind ein Zeitablauf, kein Messwert (gleich in allen Apps, Kern). Frage 3. |
| `scan.step.4` „Mit deinem Profil abgleichen“ geschieht auf dem Gerät | Stimmt, und das Profil geht nicht an den Dienst | **Ja, stimmt.** (a) Die Zusatzangaben an den Dienst sind leer: `context: { [:] }` (`Recipe.swift:93`, Kommentar `:92`); es kommen nur Land und Sprache vom Kern (`AnalysisClient.swift:121,138`; Proxy nimmt `region`, `proxy/src/index.ts:279`). (b) Der Prompt liest nur und sortiert; Urteil rechnet die App selbst, Profil „bleibt bewusst auf dem iPhone“ (`proxy/src/recipes/halal.ts:5-8` und userText). (c) Das Urteil entsteht lokal in `Rules.status(check, profile:)` (`Rules.swift:286-293`, aufgerufen z. B. `HomeView.swift:167`, `ResultViews.swift:445`). (d) Auch die Nachfrage zu einer Zutat schickt nur Zutat, Etikett-Auszug und Produktname, **kein** Profil (`Models.swift:302-311`; `halal-frage.ts` „You do NOT know which diet the user follows“). Einschränkung: Texte, die die Nutzerin selbst eintippt (Berichtigung, Beschreibung, Frage), gehen mit (`ScanFlow.swift:616-622`). | **stimmt**, mit einer Feinheit: Der Schritt läuft **nach** der Antwort des Dienstes auf dem Gerät, wird aber als vierter Schritt „während des Wartens“ gezeigt (siehe Zeile davor). |
| Plan-Seite zeigt Preis früh | A2 | `plan.price.line` + aufklappbar `plan.price.both` mit echten Preisen von Apple, sonst Satz ohne Zahl (`PlanView.swift:66-74`) | stimmt |

Englische Fassungen: Alle oben genannten Schlüssel haben DE und EN (`Resources/de.lproj` und `en.lproj`, jeweils gleiche
Zeilen: `scan.step.*` 80-83, `plan.price.*` 50-55, `paywall.*` 306-309); Kern-Texte der Bezahlseite (`paywall.calm.*`,
`settings.cancel*`) in `Packages/PhotoCore/.../Resources/{de,en}.lproj`. Sinn gleich, kein Befund.

## 3. Fragen an Niels

1. **Testzeit:** In der App steht 7 Tage gratis zum Jahresabo, in der Einrichtungsanleitung für App Store Connect steht
   3 Tage. Welche Zahl soll gelten? Und: Hast du bei Apple für Zutatenklar schon 7 Tage eingetragen? (Die Bezahlseite zeigt
   immer das, was bei Apple steht, nicht das, was in unserer Datei steht.)
2. **Zweiter Vorteil:** Auf der Bezahlseite steht als zweiter „Vorteil“: „Ohne Abo frei: Lexikon, Hersteller-Fragen, Regal“.
   Das ist kein Vorteil des Abos, sondern ein Hinweis, was gratis bleibt. Soll die Zeile weg (der Satz darüber sagt es schon),
   oder soll sie als Hinweis bleiben, nur nicht in der Vorteile-Liste?
3. **Ladeanzeige:** Die vier Schritte („Zutatenliste lesen“ bis „Mit deinem Profil abgleichen“) laufen nach der Uhr,
   jede Sekunde einer, nicht nach echtem Fortschritt. Das ist in allen Apps so. Ist dir das recht, oder sollen wir dem
   Kern-Team vorschlagen, nur zwei ehrliche Schritte zu zeigen („Foto wird gelesen“, „Mit deinem Profil abgleichen“)?
4. **Ladebild-Foto:** Ein Foto vom Ladebild ist nur möglich, wenn der Kern ein Haltezeichen für Fotos bekommt. Soll das
   beantragt werden, oder reicht dir die Prüfung am echten iPhone (TestFlight)?
5. **Profil-Foto:** Falls der Knopf „Abo verwalten oder kündigen“ im Profil erst nach dem Scrollen zu sehen ist: Reicht das,
   oder soll er weiter nach oben?

Preise (19,99 € Jahr, 2,99 € Monat), kein Wochenabo, 10 Gratis-Prüfungen: unverändert, keine Frage dazu in diesem Paket.
