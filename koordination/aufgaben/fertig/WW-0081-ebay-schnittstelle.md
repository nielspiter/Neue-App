# WW-0081 Wiederwert: eBay-Weitergabe über die offizielle Schnittstelle (Weg 2, VORRANG)

| Feld | Inhalt |
| --- | --- |
| Ziel | Niels (Video 7.12.): eBay per Schnittstelle statt Kopieren. eBay-Anmeldung des Nutzers (OAuth, Systemfenster) mit Zeichen nur auf dem Gerät (Schlüsselbund); Code-Tausch über den Vermittler (`proxy/`) ohne Speichern; Inserat über die Sell-Schnittstellen (Inventory Item, Offer, Publish) mit Fotos, Kategorie, Zustand, Preis, Versand aus der Einrichtung; Rückmeldung „eingestellt/verkauft“ abfragen und am Teil zeigen. Prüfen, ob das Konto Rahmenbedingungen (Versand/Rückgabe) nutzen kann; sonst Trading API mit Angaben im Angebot (Teil C.2/D.2 in `docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md`). Klären, ob eBay private Konten über den offiziellen Weg zulässt (Fahrplan 7.12.). Anzeige „verbunden bis …“ und Knopf „trennen“. Kopier-Knöpfe bleiben Rückfall. |
| Abnahmekriterien | App: nur `Apps/Wiederwert`, alles hinter `NewSurface.isOn`, Bewegung über `WWMotion`, Texte DE + EN, Tests mit Attrappe der eBay-Antworten (fester Zeitpunkt/Zeitzone), keine Zeichen außerhalb des Schlüsselbunds, nichts auf dem Server gespeichert; Datenblatt/Datenschutzseite um eBay ergänzt; X-Prüfung (Datenschutz, Sicherheit). Vermittler-Teil: eigener Rezept-/Routen-Teil mit Tests (`proxy`-Tests grün), **Einmischen in hebc7k erst mit dem gebündelten Einmischen nach Mi 9.12.** Ohne eBay-Schlüssel: Sandbox-/Attrappen-Modus, App zeigt ehrlich „eBay noch nicht verfügbar“. Wegwerf-Lauf `claude/zugang2-ww-0081-lauf` grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ e7639be3; Wunsch Wiederwert-Strang 7.12. 17:00 UTC; Schlüssel (eBay App-ID/Cert-ID/RuName) trägt nur Niels bei GitHub ein (Fragebogen-Karte e-ebay). |
| Klasse und Modell | L (Opus), Endprüfung X mit Fable |
| Abhängigkeiten | nach WW-0079 (Vorrang-Reihenfolge); Echtbetrieb erst mit Niels' eBay-Schlüssel – Bau mit Attrappen geht sofort |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~00:05 UTC; App-Teil, Vermittler-Route bleibt offen, da außerhalb des eigenen Rezepts); Prüfung und Übernahme Wiederwert-Strang; Vermittler-Einmischen Zugang 1 |
| Ergebnis | PR 341 (https://github.com/nielspiter/Neue-App/pull/341), App-Teil, Zweig claude/konto1-ww-0081, Opus. Lauf 47968620192 grün, 610 Tests, 0 Fehler; WW0081EbayConnectTests (8). Vermittler-Teil als WW-0098/0099 (PR 323) vom Koordinator. Offen: eBay-Schlüssel (Niels), Sandbox, X-Prüfung. |

Angelegt von Zugang 1 am 07.12.2026 17:01 UTC. Eigener Zweig `claude/zugang2-ww-0081`, PR nach `claude/project-thread-e4wcma`.

**Nachtrag 7.12. ~23:35 UTC (Konto 1 Dauerlauf Wiederwert):** Vorarbeit ohne Oberfläche und ohne Vermittler als WW-0093 abgespalten (Anfragen bauen, Zustands-Tabelle, Ablauf mit Attrappe). WW-0081 nutzt sie.

## Vormerker vor dem Einschalten der eBay-Verbindung (10.12.2026, WW-0250, Koordination 08:24)

Diese Texte stimmen nur, solange die eBay-Verbindung aus ist, und müssen beim Einschalten angepasst oder an einen Schalter
gebunden werden:
- `howto.honest` („Wiederwert stellt nichts selbst bei einer Börse ein …“)
- `flow.step.handOver.explain` („Du stellst die Anzeige selbst ein …“)
- `profile.independent` und `profile.boerse.manual.note`, gegenlesen
Außerdem: `BoerseSafety.connectingAvailable` ist der Schalter für die Seite „Verbinden mit Börsen“ (WW-0249). Er gilt für das
Fenster in der App (WW-0083), nicht für eBay.
