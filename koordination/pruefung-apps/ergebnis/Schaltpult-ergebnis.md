# Schaltpult (Zapuno) – Ergebnis
Zweig `claude/fernbedienung-leitbild`, Commit HEAD_S · Mac-Lauf CI 50925899393 **grün** (36 Tests) · Bilder: siehe unten

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| P1 Router als „Sony“ | umgesetzt | TV/Discovery.swift `confirm`; Test testRouterIstKeinFernseher, testNurWebOSWirdAlsLGErkannt | – |
| P2 4 s zum Zulassen, Trennung | umgesetzt | TV/TVSocket.swift, Clients.swift; Test testSpaetesZulassenUndNeuVerbindenNachRuhe (6 s Wartezeit, dann Trennung) | echtes Gerät |
| P3 neue Philips | umgesetzt (ehrliche Absage) | PhilipsClient, Guide.swift; Tests testNeuerPhilips…, testAlterPhilips… | Kopplung über Port 1926 nicht gebaut |
| P4 Einschalten | umgesetzt (Weg 2) | `TVBrand.canPowerOn`, err.power; Test testAusgeschalteterFernseher… | Wake-on-LAN braucht Apple-Antrag (Inhaber) |
| P5 LG-Antworten | umgesetzt | LGClient `ask`/`failure`; Tests testPfeilKommtNachSechsmalLauterAn, testAblehnungEinesBefehls… | ob LG ohne gültige Signatur Tasten erlaubt, nur am Gerät klärbar |
| P6 Beispiel zählt mit | umgesetzt | Store.swift `needsPurchase`; Test testBeispielVerbrauchtKeinenGratisPlatz | – |
| P7 Bezahlseite, „Gesendet“ | umgesetzt | Recipe.paywall nennt nur weitere Fernseher und mehr Typenschild-Prüfungen; Store-Texte 8 Sprachen; Tests testBezahlseite…, testGesendetNurWennAngenommen | – |
| P8 echte Geräte | offen | – | Inhaber: Samsung, LG, Google TV |
| D1 Lautstärkeschiene | umgesetzt | PultView.swift `VolumeRail`; echte Lautstärke bei LG, Sony, Philips, sonst Pfeile | – |
| D2 Pult aufräumen | umgesetzt | PultView.swift `header` | – |
| D3 Verlauf weg | umgesetzt | Recipe.swift backdrop .grouped | Kern-Bildschirme nutzen das iOS-Grau statt #F5F8FA |
| D4 Marken als Liste | teilweise | Recipe.swift `questions` | Zeilenhöhe und Pfeil gibt der Kern vor |
| D5 Geräte: eine Handlung | umgesetzt | DevicesView.swift | – |
| D6 leere Reiter | umgesetzt | `AppNav.tabs`, TafelView `Favourite`; Tests testAppsNur…, testLieblingssender… | – |
| Zusatz | umgesetzt | App-Listen von LG und Samsung; Verbindungs-Prüfung fragt den Fernseher wirklich | echtes Gerät |

Beispiel-Fernseher aus der Prüfung bleibt mit festen 12 ms (als Beispiel gekennzeichnet).
