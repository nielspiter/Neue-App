# Avinota (Ordner Startbahn = Arbeitsname, Projekt-id `flugtracker`)

**Zweck:** Eigene Flüge verfolgen (Zeiten, Gate, Zubringer, Erinnerungen), Reise-Logbuch, und bei Verspätung sofort sehen, ob
Entschädigung nach EU 261 zusteht, mit fertigem Schreiben. **Bauvorgabe:** `SOLL.md` · Leitbild `LEITBILD.md` (Flighty).

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.avinota` (App-ID bei Apple angelegt 18.12.2026) |
| Proxy | keiner (keine Foto-KI) |
| Abos | `avinota.plus.yearly` 19,99 €, `avinota.plus.monthly` 2,99 € (Vorschlag, 7 Tage gratis) |
| Flugdaten | Fassung 1 Beispieldaten + Hand; Schnittstelle = Hürde (Kosten) |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL |
| Begründung je Bildschirm | `BEGRUENDUNG.md` · Vorstellung `VORSTELLUNG.md` |

## Vorausfüllen und Live-Aktivität (28.12.2026)
- Schon einmal eingetragene Flugnummer: Start, Ziel und Uhrzeiten vom letzten Mal stehen da (`FlightDraft(number:day:known:)`), mit Hinweis zum Vergleichen.
- Live-Aktivität (`LiveCountdown`, Ziel `StartbahnWidget`): Zähler bis Boarding und Abflug, immer mit „Eingetragene Zeit, keine Live-Daten“. Beginnt, wenn die App in den acht Stunden vor dem Abflug offen ist (iOS-Grenze; steht auch in der App unter „Auf diesem iPhone“ und in der Datenschutzerklärung). Ab dem Abflug zeichnet iOS neu (`staleDate`): kein Zähler mehr, nur „Die eingetragene Abflugzeit ist vorbei“ (am Gerät offen). Keine App-Gruppe; neue App-ID `com.nielspiter.avinota.widget`.
- Kalender-Vorschläge sind nicht gebaut: Die Datenschutz-Seite sagt zu, dass Avinota den Kalender nicht liest.
