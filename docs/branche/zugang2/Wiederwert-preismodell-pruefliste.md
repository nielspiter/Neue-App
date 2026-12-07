Stand 7.12.2026, Paket WW-0087, Konto 1 Dauerlauf Wiederwert

# Wiederwert: Preismodell gegen die Gratis-Konkurrenz und Prüfliste für den Informatiker

**Grundlagen, nicht wiederholt:** Wettbewerbsliste, Abläufe und ältere Preise stehen in
`docs/branche/zugang2/Wiederwert-gesamtvergleich.md` (Abschnitt 1.3 Preise, 3.4 Preis im Vergleich, 7.1 Kleinanzeigen-KI),
clasify in `Wiederwert-clasify-komplett.md` (2.4, Business-Preise) und `Wiederwert-clasify-recht.md` (PRO-Pflicht),
SellRaze in `Wiederwert-sellraze-inventar.md` (K2–K4) und `youtube-calai-sellraze-2026-12-06.md` (Bezahlseiten Cal AI),
Crosslister in `docs/branche/04-verkaufen-preise.md` (Zeilen Vendoo, List Perfectly, Crosslist). Regeln zur Bezahlseite:
`docs/MESSLATTE.md` A1, A3, A4, Nr. 23, Fehlerliste. Diese Datei ergänzt nur, was neu ist oder für die Entscheidung fehlt.

**Wie verlässlich die neuen Zahlen sind:** Heute ließ sich **keine** Anbieterseite direkt öffnen (vendoo.co, crosslist.com,
listperfectly.com und apps.apple.com sind im Netz dieser Arbeitsumgebung gesperrt). Neue Zahlen stammen aus der Websuche
(Suchauszug, Seite selbst nicht geöffnet) und sind mit **[Suchauszug 7.12.2026]** markiert. Zahlen aus den Grundlagen
tragen deren Kürzel ([Q…], [S…], [V…]) und deren Datum. Alles andere ist als **Annahme** markiert.

---

## Teil 1: Preismodell

### 1.1 Was Wiederwert heute verlangt (Code-Stand e4wcma)

| Punkt | Wert | Beleg |
| --- | --- | --- |
| Gratis | 3 Teile, ohne Ablauf | `Apps/Wiederwert/Sources/Recipe.swift:47` (`freeScans: 3`) |
| Monat / Jahr | 4,99 € / 39,99 € | `Recipe.swift:54–55` (Beispielpreise; echte Preise kommen aus App Store Connect) |
| Testzeit | 7 Tage | `Recipe.swift:51` (laut Gesamtvergleich 1.3 nur beim Jahresabo) |
| Faire Grenze | 25 Teile am Tag, 150 im Monat, in der Testzeit 10 am Tag | `Sources/FairCap.swift:19–23` |
| Börsen-Fenster | höchstens 10 Weitergaben je Börse und Tag | `Sources/BoerseSafety.swift` (`dailyLimit = 10`, als Annahme markiert) |

### 1.2 Gratis-Konkurrenz (ändert sich laufend)

| Gegner | Was gratis ist | Grenze für den Nutzer | Beleg, Datum |
| --- | --- | --- | --- |
| **Kleinanzeigen-App** | KI-Inserat aus einem Foto: Titel, Beschreibung, Kategorie, seit 11/2026 auch Preisermittlung | nur Kleinanzeigen; Verbreitung offen | Gesamtvergleich 7.1 [K5] (mobiflip 17.11.2026); mobiflip „Kleinanzeigen KI startet mit automatischer Anzeigenerstellung und Preisermittlung“ [W1, Suchauszug 7.12.2026] |
| **eBay „Kamera zuerst“** (Magical Listing) | Foto → Artikel erkannt, Angaben ausgefüllt, Nutzer prüft und stellt ein; für Privatverkäufer u. a. in Deutschland | nur eBay | Start 11.11.2026, sechs Länder inkl. Deutschland [W2, Suchauszug 7.12.2026]; privates Verkaufen auf eBay.de gebührenfrei [W3, Suchauszug 7.12.2026] |
| **Vinted** | Verkaufen ohne Verkäufergebühr | **keine eigene Foto-KI fürs Inserat gefunden** (nur fremde Apps wie VintSnap, PreLoved AI, Listed AI) | Gesamtvergleich [S1]; giga.de „Vinted-Gebühren“ [W4, Suchauszug 7.12.2026]; Suche nach Vinted-KI ohne offiziellen Treffer [W5, 7.12.2026] |
| **clasify App** (Android, iPhone als TestFlight) | „Beide Varianten sind kostenlos“; Kleinanzeigen, Flinkanzeigen live, Vinted/willhaben „Experimental“, eBay „bald“ | Kleinanzeigen-Verbindung vermutlich nur mit gewerblichem PRO-Konto (offen) | `Wiederwert-clasify-komplett.md` 1, 2.4; `Wiederwert-clasify-recht.md` A1 |

**Lesart:** Wer nur bei **einer** Börse verkauft, bekommt das KI-Inserat dort inzwischen gratis und „gut genug“.
Für das reine „Foto → Text“ wird niemand zahlen. Ein Abo ist nur für das zu rechtfertigen, was keine Börse für eine
andere Börse tut (Abschnitt 1.4).

### 1.3 Bezahl-Anbieter

| Anbieter | Preis | Testzeit / Gratis | Beleg, Datum |
| --- | --- | --- | --- |
| **SellRaze** (größte App dieser Art: US 4,81 bei 45.524 Bewertungen, DE 4,70 bei 244) | DE-Store: Premium **9,99 €**, Premium Annual **69,99 €** (daneben 22,99 € „Discounted“ und ein durchgestrichener 49,99 €); FR-Store: Plus 22,99 €, Elite 34,99 €; US bis 191,99 $ (Pro Annual) | Einstellen nur mit Abo; Test 3 Tage laut DE-Bewertung, 7 Tage laut Verzeichnissen | Größe: Gesamtvergleich 2 [Q1]; Preise: App-Store-Seite id6455042085 DE/FR [W6, Suchauszug 7.12.2026], Adapty-Paywall-Bibliothek [W7], App Pricing Lab [W8]; Test: Sellraze-Inventar K2, Software Advice/GetApp [W9, Suchauszug]. **Ob 9,99 € Monat oder Woche ist, zeigt der Auszug nicht.** |
| **Vendoo** | Angaben widersprechen sich: ab 8,99 $, 12,49 $ (jährlich gezahlt) oder 14,99 $/Monat; oben 59,99 $ bzw. 149,99 $/Monat (4.000 Artikel); Jahresabo = 2 Monate gratis, „Unlimited“ nur jährlich | Gratisstufe genannt | getpulsesignal, blog.vendoo.co, Capterra, nifty.ai, Tekpon [W10, Suchauszug 7.12.2026]; älter: Gesamtvergleich [S2][V2] |
| **Crosslist** | Bronze 29,99 $, Silver 34,99 $, Gold 39,99 $, Diamond 44,99 $/Monat; KI-Zusatz 4,99 $/Monat; Jahr = 2 Monate gratis; **automatisches Entfernen nach Verkauf seit Ende Juni 2026 nur in Gold und Diamond** | 3 Tage oder 20 Inserate [S3] | techyorker (Stand Apr.–Okt. 2026), pricingsaas, docs.crosslist.com [W11, Suchauszug 7.12.2026] |
| **List Perfectly** | Simple 29, Business 49, Pro 69 $/Monat (dazu Pro Plus) | – | Preise: Gesamtvergleich [V6 02:02] (Video); Stufen-Namen: help.listperfectly.com [W12, Suchauszug 7.12.2026, ohne Preise]. **Heute nicht neu belegt.** |
| **Kleidio** | Pro 14,99 €/Monat; Stufen 50 Teile + 1 Börse, 150 + 2 Börsen, unbegrenzt | 7 Tage | Gesamtvergleich [R3][Q12] **[unsicher]**; heute ohne Treffer |
| **clasify Business** | Starter 39,90 €, Plus 59,90 €, Pro 119,90 €, Premium 199,90 € netto/Monat (jährlich 31,90–159,90 €/Monat); **dazu** Kleinanzeigen-PRO-Paket an Kleinanzeigen | – | `Wiederwert-clasify-komplett.md` 1; Shopify ab 69,90 $ bzw. „Business Pro 139 $“ [W13, Suchauszug 7.12.2026] |
| **Kleinanzeigen-Enhanced** (gleiche Firma wie clasify) | ab 4,99 €/Monat; private Jahreslizenzen in der Black-Week-Aktion 11/2025 für 9,99 € und 14,99 € | – | `Wiederwert-clasify-recht.md` [A3]; mydealz 17.–21.11.2025 [W14, Suchauszug 7.12.2026] |
| iPhone-Kopier-Apps (DACH) | Listed AI 6,99 €/Monat, 59,99 €/Jahr (dazu Wochenabo 4,99 €); Vendly Pro 9,99 €, Paket 10 Inserate 4,99 € einmalig; FlipFast Pro 7,99 € | siehe Quelle | Gesamtvergleich 1.3 [Q2–Q4] |

### 1.4 Wofür ein Abo bei Wiederwert gerechtfertigt ist

Nur für **Arbeit über mehrere Börsen hinweg**, die keine Börse selbst anbietet. Reihenfolge nach Gewicht:

1. **Einmal erfassen, auf mehrere Börsen weitergeben** (Kleinanzeigen, eBay, später Vinted, Flinkanzeigen), je Börse
   passender Text, Kategorie, Preis und Preisart. Das ist der Kern, den SellRaze, Vendoo, Crosslist und Kleidio
   verkaufen (1.3). Die Börsen selbst machen das nie für eine andere Börse.
2. **Verkauft → überall entfernen.** Crosslist verlangt dafür die zwei teuersten Stufen (39,99/44,99 $) [W11];
   bei Flyp ist es laut Bewertungen unzuverlässig (Gesamtvergleich 2 [S6]). **Bei Wiederwert noch nicht gebaut**
   (WW-0085, WW-0086 offen). Darf erst auf die Bezahlseite, wenn es auf dem Gerät belegt ist.
3. **Überblick:** ein Bestand mit Stand je Börse, Einnahmen, „Dir bleiben“ nach Gebühr und Porto, Ladenhüter-Erinnerung.
4. **Preis-Hilfe mit sichtbarer Quelle** (drei Preisknöpfe; Gesamtvergleich 4 Nr. 4). Die Börsen haben einen
   Preisvorschlag, aber nur für sich selbst.
5. **Ohne Konto bei uns, ohne Passwort bei uns, nichts auf unserem Server.** clasify und alle Crosslister brauchen ein
   Konto beim Anbieter (Gesamtvergleich 3.1). Das ist ein Grund für Vertrauen, kein Grund für einen höheren Preis.

**Nicht** abo-würdig, weil gratis bei der Börse: KI-Titel und -Text für eine einzelne Börse, Kategorie-Vorschlag.
Daraus folgt die Gratis-Stufe: Das, was die Börse gratis kann, muss bei Wiederwert für Gelegenheitsverkäufer auch dauerhaft
gratis erreichbar sein, sonst nimmt der Nutzer einfach die Börsen-App.

### 1.5 Wer der „Marktführer“ ist (für die 10-%-Regel)

Die Regel „rund 10 % unter Marktführer“ hängt davon ab, wen man meint. Drei Lesarten:

| Lesart | Marktführer | Preis | 10 % darunter |
| --- | --- | --- | --- |
| a) größte App, die genau das tut (Foto → mehrere Börsen) | SellRaze | 9,99 € / 69,99 € (DE-Store, Suchauszug) | 8,99 € / 62,99 € |
| b) bekanntester Crosslister | Vendoo | ab etwa 12,49–14,99 $ (widersprüchlich) | nicht sauber ableitbar |
| c) führende deutschsprachige iPhone-Inserat-App | Listed AI | 6,99 € / 59,99 € [Q4] | 6,29 € / 53,99 € |

Vorschlag: **Lesart a (SellRaze)**, weil SellRaze dieselbe Aufgabe löst und im deutschen Store mit Euro-Preisen steht.
Vor der Entscheidung muss jemand die SellRaze-Seite im deutschen App Store **selbst öffnen** und nachsehen, ob 9,99 € ein
Monats- oder Wochenpreis ist (eine Minute am iPhone; hier nicht möglich).

### 1.6 Drei Varianten

Für alle gilt: 7 Tage Test, nur Monat und Jahr, kein Wochenabo, eine Stufe, Bezahlseite nach den Regeln A1, A3, A4
(Preis, Zeitraum, Testende und Abbuchungsdatum vor dem Knopf, Schließen sofort sichtbar, kein zweites Angebot nach „Nein“).
Bestand, Export (CSV) und Löschen bleiben immer gratis (MESSLATTE A17 „Daten nie eingesperrt“).

**Variante A: „Wie heute“**
- 4,99 €/Monat, 39,99 €/Jahr. Gratis: 3 Teile einmalig.
- Begründung: günstigster Bezahl-Anbieter mit Bestand (Gesamtvergleich 3.4). Wenig Hürde.
- Gegen die Regel: rund 50 % unter SellRaze statt 10 %.
- Risiko: Ein Preis weit unter allen wirkt billig; der Ertrag deckt Rechtstexte-Abo (Fahrplan: 10–30 €/Monat, Schätzung)
  erst ab einigen zahlenden Nutzern. 3 Teile einmalig sind zu wenig gegen die Gratis-Börsen: Danach bleibt nur die Börsen-App.

**Variante B: „10 % unter SellRaze, Gratis-Stufe jeden Monat neu“ (Empfehlung)**
- **8,99 €/Monat, 62,99 €/Jahr** (Jahr ≈ 5,25 € im Monat). 7 Tage Test beim Monatsabo **und** beim Jahresabo.
- **Gratis jeden Monat 5 Teile** mit KI-Inserat und Weitergabe an **eine** Börse; Bestand, Export, Löschen unbegrenzt.
- **Abo:** bis 150 Teile im Monat (faire Grenze wie heute), alle Börsen, Preisknöpfe; „verkauft → überall entfernen“
  erst nennen, wenn es gebaut und belegt ist.
- Begründung: hält die Regel des Inhabers ein. Die monatliche Gratis-Stufe hält Gelegenheitsverkäufer in der App
  (Vorbild: Hero 5 Scans im Monat, Vendly 3 im Monat, Gesamtvergleich 1.3). Bezahlt wird erst die mehrfache Weitergabe,
  also genau das, was keine Börse gratis kann.
- Risiko: 8,99 € ist fast doppelt so viel wie heute und mehr als Listed AI. Wer nur 10 bis 40 Teile pro Ausmist-Runde
  hat (Bedarfsblatt im SOLL, Annahme), zahlt einen Monat und kündigt. Das ist ehrlich und in Ordnung, senkt aber den
  Jahresertrag.

**Variante C: „Mitte, 10 % unter Listed AI“**
- **5,99 €/Monat, 49,99 €/Jahr** (Listed AI 6,99 / 59,99 € [Q4]: −14 % / −17 %). 7 Tage Test.
- Gratis jeden Monat 3 Teile mit Weitergabe an eine Börse; Bestand, Export, Löschen unbegrenzt.
- Begründung: nah am deutschen Mitbewerber, kleiner Sprung vom heutigen Preis.
- Risiko: Listed AI kann nur kopieren, nicht weitergeben; der Vergleich unterschätzt den Wert. Weicht vom Wortlaut
  „Marktführer“ ab, wenn man SellRaze meint.

### 1.7 Rechenbeispiel

Alle Werte **Annahme**, außer wo eine Quelle steht.

| Posten | Variante A | Variante B | Variante C |
| --- | --- | --- | --- |
| Preis Monat | 4,99 € | 8,99 € | 5,99 € |
| ohne 19 % Umsatzsteuer | 4,19 € | 7,55 € | 5,03 € |
| minus 15 % Apple-Anteil (Kleinunternehmer-Programm; **Annahme**, Vorwissen, heute nicht geprüft) | **3,56 €** | **6,42 €** | **4,28 €** |
| Preis Jahr | 39,99 € | 62,99 € | 49,99 € |
| beim Entwickler (gleiche Rechnung) | 28,57 € | 44,99 € | 35,71 € |

**Beispiel-Nutzerin (Annahme):** Ausmisten, 20 Teile, je 3 Börsen.
- KI-Kosten: 20 × 0,5–2 Cent = **0,10–0,40 €** (Schätzung aus dem Fahrplan, Zeile „KI-Auswertung“). Vernachlässigbar.
- Zeit: Ziel laut Gesamtvergleich 5, Stufe 1, Nr. 1.1 „unter 2 Min. statt 5–15 je Börse“. **Noch nicht gemessen.** Wenn es stimmt:
  60 Weitergaben × (5 − 2) Min. = mindestens **3 Stunden gespart** für einen Monat Abo. Diese Zahl darf erst nach dem
  Gerätetest (W-12) auf die Bezahlseite.
- Gratis-Stufe B: Sie könnte 5 Teile im Monat gratis bei einer Börse einstellen; für 20 Teile auf 3 Börsen braucht sie
  das Abo. Bei nur einer Börse reicht ihr die Börsen-App, das ist gewollt.
- Rechtstexte-Abo 10–30 €/Monat (Fahrplan, Schätzung): gedeckt ab etwa 2–5 Monatsabos (B) bzw. 3–9 (A).

### 1.8 Testphase und ehrliche Bezahlseite

- **7 Tage bei Monat und Jahr.** Heute nur beim Jahr. Begründung: Die Fehlerliste der Messlatte nennt
  „Jahresabbuchung nach vergessener Testphase“ ausdrücklich. Wer den Test beim Monatsabo vergisst, verliert 8,99 €,
  nicht 62,99 €.
- **Vorauswahl:** Vorschlag **Monat vorausgewählt** oder keine Vorauswahl (heute: Jahr vorausgewählt laut SOLL A4).
  Entscheidung beim Inhaber; das Jahr bleibt sichtbar mit Ersparnis in Euro, ohne „nur heute“.
- **Erinnerung vor Testende:** Hinweis in der App 2 Tage vorher, mit dem Weg zum Kündigen (wie Cal AI, siehe
  `youtube-calai-sellraze-2026-12-06.md` G3, aber auf einer Seite). Mitteilungen nur mit Erlaubnis.
- **Nicht tun:** Countdown, „Angebot läuft ab“, zweites Angebot nach „Nein“, Rabatt-Pop-up beim Schließen,
  durchgestrichene Fantasiepreise (SellRaze zeigt einen durchgestrichenen Preis [W6]), Zahlen zu Nutzern oder Ersparnis
  ohne Messung (MESSLATTE Nr. 39 Grenze).
- **Profil:** Monatszähler „noch X von 150“, „Abo verwalten und kündigen“ für alle sichtbar (Gesamtvergleich 4 Nr. 5).

### 1.9 Empfehlung

**Variante B:** 8,99 € im Monat oder 62,99 € im Jahr, 7 Tage Test bei beiden, jeden Monat 5 Teile gratis bei einer Börse.
Bezahlt wird nur das Einstellen auf mehrere Börsen. Zwei Bedingungen: (1) Der SellRaze-Preis im deutschen App Store ist
von Hand bestätigt (Monat, nicht Woche). (2) Die Bezahlseite verspricht nur, was auf dem Gerät belegt ist; „verkauft →
überall entfernen“ und die Zeitersparnis kommen erst nach dem Gerätetest dazu. Ist (1) falsch (9,99 € ist ein Wochenpreis),
gilt Variante C.

Offen beim Inhaber (MESSLATTE Nr. 23): ein Einmal-Paket (z. B. 10 Teile) für seltene Verkäufer, wie Vendly
(4,99 € für 10 Inserate [Q3]). Das ist mit Variante B kaum nötig, weil die Gratis-Stufe jeden Monat neu beginnt.

### 1.10 Karte an Niels

> Die Börsen machen das Inserat für sich selbst inzwischen gratis. Bezahlen sollen Leute bei uns nur dafür, dasselbe
> Teil mit einem Foto auf mehrere Börsen zu bringen. Mein Vorschlag: 8,99 € im Monat oder 62,99 € im Jahr (etwa 10 %
> unter SellRaze), 7 Tage gratis testen, und jeden Monat 5 Teile gratis bei einer Börse.
> **Ja oder Nein:** Ist SellRaze der Marktführer, an dem wir uns messen?
> **Ja oder Nein:** Soll der Gratis-Test auch beim Monatsabo gelten und das Monatsabo vorausgewählt sein?
> **Ja oder Nein:** Schaust du einmal im App Store nach, ob SellRaze 9,99 € im Monat oder in der Woche kostet?

### 1.11 Risiken (gesamt)

- Preise der Konkurrenz heute nur aus Suchauszügen; SellRaze-Zeitraum unklar (größte Unsicherheit).
- Kleinanzeigen und eBay bauen ihre KI weiter aus; eBay plant laut Bericht auch Weitergabe an Facebook Marketplace
  ([W2], Titel valueaddedresource). Wenn eine Börse selbst an andere Börsen weitergibt, fällt der Abo-Grund 1 weg.
- clasify ist gratis und kann später Vinted und eBay; ob Privatleute ohne PRO zu Kleinanzeigen kommen, ist offen.
- Das Börsen-Fenster läuft auf eigene Verantwortung des Nutzers; sperrt eine Börse die Weitergabe, verliert das Abo
  seinen Kern. Abos dürfen dann nicht stillschweigend weiterlaufen: ehrlicher Hinweis in der App.
- Apple-Regel 5.2.2 (Dienste Dritter): siehe `Wiederwert-clasify-recht.md`. Nicht Teil dieses Pakets.

---

## Teil 2: Prüfliste für den befreundeten Informatiker (1–2 Stunden)

**Worum es geht:** Wiederwert öffnet die Seite einer Börse (zuerst Kleinanzeigen) in einem Fenster der App. Der Nutzer
meldet sich dort selbst an, die App füllt das Inserat aus, der Nutzer tippt selbst auf „Veröffentlichen“. eBay kommt
später über die offizielle Schnittstelle (WW-0081: Anmeldung im Systemfenster, Zugangszeichen nur im Schlüsselbund).
Versprochen ist: Sitzung nur auf dem Gerät, keine Passwörter bei uns, nichts auf unserem Server.

**Was du brauchst:** iPhone mit der TestFlight-Fassung (Einladung über Niels), Mac mit Charles, Proxyman oder mitmproxy,
optional Lesezugriff auf das GitHub-Repo (`Apps/Wiederwert`, `proxy/`). Ein **eigenes Test-Konto** bei Kleinanzeigen oder
Niels sitzt dabei: In Niels' Konto handelt nur Niels. Nichts dauerhaft veröffentlichen; Test-Inserate sofort löschen.

**Bekannt aus dem Code (Stand 7.12.):** Schutzregeln in `Apps/Wiederwert/Sources/BoerseSafety.swift` (Zustimmung je Börse
mit Datum, Ausschalter je Börse, Notschalter für alle, 10 Weitergaben je Börse und Kalendertag, kein Teil doppelt, alles
in UserDefaults). Faire KI-Grenze in `Sources/FairCap.swift` (25/Tag, 150/Monat). Vermittler `proxy/` (Cloudflare Worker,
`wrangler.toml`: Ratenbegrenzung 30 je Minute und Gerät, Schalter `DISABLED_APPS`). Das Fenster selbst kommt mit WW-0083;
was dort steht, ist zu prüfen, nicht vorauszusetzen.

Ergebnis je Punkt: ✔ passt · ✘ Befund (mit Bildschirmfoto oder Mitschnitt) · ? nicht prüfbar.

### A. Vorbereitung (15 Min.)

- [ ] **A1 Mitschnitt einrichten.**
  *Wie prüfen:* iPhone und Mac im selben WLAN; WLAN-Proxy auf den Mac; Stamm-Zertifikat von Charles/Proxyman
  installieren und unter Einstellungen › Allgemein › Info › Zertifikatsvertrauen einschalten; SSL-Mitschnitt für alle
  Hosts an.
  *Erwartet:* Verschlüsselte Anfragen der App erscheinen lesbar. Falls der eigene Vermittler wegen Zertifikatsbindung
  nicht lesbar ist, das notieren (dann zählt nur Host und Größe).
- [ ] **A2 Ausgangszustand.**
  *Wie prüfen:* App löschen, neu aus TestFlight installieren, Mitschnitt leeren, dann starten.
  *Erwartet:* Erster Start ohne Anmeldung bei uns, kein Konto-Bildschirm.

### B. Netzwerkverkehr nur zur Börse und zum eigenen Vermittler (25 Min.)

- [ ] **B1 Ganzer Ablauf im Mitschnitt.**
  *Wie prüfen:* Foto aufnehmen → KI-Inserat → Börsen-Fenster öffnen → anmelden → „Ausfüllen“ → **nicht** veröffentlichen
  → Fenster schließen. Danach die Host-Liste exportieren.
  *Erwartet:* Nur (1) unser Vermittler (Cloudflare-Worker-Adresse aus `ProxyBaseURL` der Info.plist), (2) Hosts der Börse
  und die Fremd-Hosts, die die Börsen-Seite selbst lädt (z. B. Werbung, Statistik der Börse), (3) Apple (App Store,
  TestFlight). **Keine** Analyse-, Werbe- oder Absturz-Dienste der App selbst.
- [ ] **B2 Was an den Vermittler geht.**
  *Wie prüfen:* Anfragen an den Vermittler öffnen, Inhalt ansehen.
  *Erwartet:* Foto(s) und die im Datenblatt genannten Angaben (z. B. Sprache, Preis-Ziel aus dem Fragebogen). **Keine**
  Cookies der Börse, keine Börsen-Zugangsdaten, kein Name, keine E-Mail, kein Gerätename.
- [ ] **B3 Börsen-Daten gehen nicht an uns.**
  *Wie prüfen:* Im Mitschnitt nach dem Börsen-Benutzernamen, dem Passwort (Klartext) und dem Namen des Sitzungs-Cookies der
  Börse suchen (Suchfunktion über alle Anfragen).
  *Erwartet:* Treffer **nur** in Anfragen an Hosts der Börse.
- [ ] **B4 Fremde Seiten außerhalb der Börse.**
  *Wie prüfen:* Im Börsen-Fenster einen Link antippen, der die Börse verlässt (z. B. Hilfe, Werbung).
  *Erwartet:* Er öffnet sich in Safari oder wird blockiert, nicht im App-Fenster mit Ausfüll-Funktion.
- [ ] **B5 Keine unverschlüsselten Verbindungen.**
  *Wie prüfen:* Mitschnitt nach `http://` filtern; im Repo `Info.plist`/`project.yml` nach `NSAllowsArbitraryLoads`
  suchen.
  *Erwartet:* Nichts gefunden.

### C. Keine Passwörter bei uns (20 Min., mit Code-Zugriff)

- [ ] **C1 Eingabefelder werden nicht mitgelesen.**
  *Wie prüfen:* Im Code alle `evaluateJavaScript`, `WKUserScript`, `WKScriptMessageHandler` und `addScriptMessageHandler`
  suchen und lesen.
  *Erwartet:* Skripte **schreiben** nur Inserat-Felder (Titel, Text, Preis, Kategorie, Fotos). Kein Lesen von
  `input[type=password]`, kein Lesen von Anmeldefeldern, kein `document.cookie`, keine Nachricht von der Seite an die App,
  die Formularinhalte enthält.
- [ ] **C2 Skripte nur auf der Börsen-Seite.**
  *Wie prüfen:* Code: Wird vor dem Einspielen eines Skripts der Host geprüft? Im Fenster eine fremde Adresse öffnen
  (falls möglich) und „Ausfüllen“ versuchen.
  *Erwartet:* Ausfüllen nur auf der erwarteten Börsen-Adresse (exakter Host), sonst nichts.
- [ ] **C3 Kein Passwort im Schlüsselbund.**
  *Wie prüfen:* Code nach `SecItemAdd`, `SecItemUpdate`, `kSecClassInternetPassword` und `kSecClassGenericPassword`
  durchsuchen.
  *Erwartet:* Höchstens das eBay-Zugangszeichen aus der offiziellen Anmeldung (WW-0081), mit
  `…ThisDeviceOnly`-Schutzklasse. **Nie** ein Börsen-Passwort. Dass iOS das Passwort selbst im iCloud-Schlüsselbund
  vorschlägt, ist Apple-Funktion und in Ordnung.
- [ ] **C4 Keine Sitzungsdaten in Protokollen.**
  *Wie prüfen:* iPhone am Mac, Konsole-App, Filter auf den App-Prozess, ganzen Ablauf durchspielen; im Code nach `print`,
  `Logger`, `os_log` mit Cookies, Adressen mit Zeichen oder Formularwerten suchen.
  *Erwartet:* Keine Cookies, Passwörter, Zeichen oder vollständige Börsen-Adressen mit Sitzungskennung im Protokoll.
- [ ] **C5 Zwischenablage.**
  *Wie prüfen:* Nach der Anmeldung die Zwischenablage einfügen (z. B. in Notizen).
  *Erwartet:* Kein Passwort, kein Cookie; höchstens Inserat-Text, wenn der Nutzer „Kopieren“ getippt hat.

### D. Sitzung nur auf dem Gerät (15 Min.)

- [ ] **D1 Welcher Datenspeicher.**
  *Wie prüfen:* Code: Wie wird `WKWebsiteDataStore` angelegt (`.default()`, `.nonPersistent()` oder eigener Speicher mit
  Kennung)?
  *Erwartet:* Ein Speicher nur dieser App. Bleibt die Anmeldung bis zum Löschen erhalten, ist das gewollt; dann muss D3 und
  F1 klappen. Notieren, welcher Speicher es ist.
- [ ] **D2 Cookies verlassen den Speicher nicht.**
  *Wie prüfen:* Code nach `httpCookieStore`, `getAllCookies`, `HTTPCookieStorage` suchen.
  *Erwartet:* Cookies werden höchstens gelöscht, nie ausgelesen und weitergegeben oder in eigene Dateien geschrieben.
- [ ] **D3 Keine Sitzung bei uns oder in einer Cloud.**
  *Wie prüfen:* Anmeldung im Fenster, App beenden, auf einem **zweiten** Gerät mit demselben Apple-Konto die App öffnen.
  *Erwartet:* Auf dem zweiten Gerät ist man bei der Börse **nicht** angemeldet. (Ob Cookies im iCloud-Backup landen, nur
  notieren; kein Fehler, aber ein Satz für die Datenschutzseite.)

### E. Kein Server-Speicher (10 Min., mit Code-Zugriff)

- [ ] **E1 Vermittler speichert nichts.**
  *Wie prüfen:* `proxy/wrangler.toml` auf Speicher-Anbindungen (`kv_namespaces`, `d1_databases`, `r2_buckets`,
  `durable_objects`) prüfen; `proxy/src` nach `console.log` mit Anfrage-Inhalt, `put(`, `fetch` an fremde Ziele durchsuchen.
  *Erwartet:* Keine Speicher-Anbindung (heute nur `ratelimits`); Fotos und Texte werden nur an den KI-Anbieter
  (`PROVIDER`) weitergereicht; kein Protokoll mit Fotos oder Texten.
- [ ] **E2 Börsen-Verkehr läuft nicht über den Vermittler.**
  *Wie prüfen:* Im Mitschnitt aus B1 prüfen, dass Anfragen an die Börse direkt vom iPhone kommen.
  *Erwartet:* Kein Börsen-Inhalt in Anfragen an den Vermittler.

### F. Schutzregeln: Tagesgrenze, Notschalter, nur der Nutzer veröffentlicht (20 Min.)

- [ ] **F1 Veröffentlichen nur per Tipp des Nutzers.**
  *Wie prüfen:* „Ausfüllen“ tippen, **nicht** veröffentlichen, Fenster schließen; auf einem zweiten Gerät in „Meine
  Anzeigen“ der Börse schauen. Im Code nach `.click()`, `.submit()`, `requestSubmit` und Tastendruck-Nachahmung suchen.
  *Erwartet:* Keine neue Anzeige online. Im Code kein automatisches Absenden.
- [ ] **F2 Zustimmung vor der ersten Nutzung.**
  *Wie prüfen:* Frische Installation, Börsen-Fenster öffnen.
  *Erwartet:* Erst der Hinweis „auf eigene Verantwortung“ mit Zustimmung; ohne Zustimmung kein Ausfüllen.
- [ ] **F3 Tagesgrenze.**
  *Wie prüfen:* 10 Teile an einem Tag bei derselben Börse ausfüllen (ohne zu veröffentlichen), dann ein elftes. Danach
  die Uhrzeit des iPhones einen Tag vorstellen und wieder zurück.
  *Erwartet:* Das elfte wird mit Hinweis gesperrt. Ob das Vorstellen der Uhr die Grenze umgeht, nur notieren (bekannte
  Schwäche einer reinen Gerätezählung).
- [ ] **F4 Kein Teil doppelt.**
  *Wie prüfen:* Dasselbe Teil zweimal bei derselben Börse ausfüllen.
  *Erwartet:* Beim zweiten Mal Hinweis „schon weitergegeben“.
- [ ] **F5 Ausschalter je Börse und Notschalter.**
  *Wie prüfen:* Profil › „Verbinden mit Börsen“: erst eine Börse aus, dann „alle aus“; jeweils Ausfüllen versuchen.
  *Erwartet:* Ausfüllen gesperrt, mit klarem Satz. Nach „alle aus“ auch kein Skript mehr im Fenster.
- [ ] **F6 Abschalten aus der Ferne.**
  *Wie prüfen:* Fragen bzw. im Code nachsehen: Kann der Betreiber das Ausfüllen für alle abschalten, ohne neue App-Fassung
  (z. B. über den Vermittler)?
  *Erwartet:* Heute gibt es nur `DISABLED_APPS` im Vermittler, das die **KI** abschaltet, nicht das Fenster. Fehlt ein
  Fern-Schalter fürs Ausfüllen, als Befund notieren (wichtig, falls eine Börse widerspricht).

### G. Datenblatt und Datenschutz-Angaben (10 Min.)

- [ ] **G1 App-Datenschutz im Store passt zum Mitschnitt.**
  *Wie prüfen:* Angaben in App Store Connect bzw. auf der Store-Seite neben B1/B2 legen.
  *Erwartet:* Was an den Vermittler geht (Fotos, Angaben), steht drin; „kein Tracking“ stimmt (keine Werbe-Kennung,
  keine Analyse-Dienste der App).
- [ ] **G2 Datenschutzseite und Zustimmung.**
  *Wie prüfen:* `privacy.html` und den Zustimmungs-Bildschirm vor dem ersten Foto lesen.
  *Erwartet:* KI-Anbieter genannt; Satz nach MESSLATTE A17 (nicht gespeichert, nicht zum Training, Anbieter kann kurz
  vorhalten); Hinweis, dass die Börse im Fenster eigene Cookies setzt und IP und Gerätedaten sieht
  (`wiederwert-datenschutz-belege.md`, Vorschlag 1); keine Aussage „alles bleibt auf dem iPhone“, wenn Fotos übertragen
  werden.

### H. „Alle Daten löschen“ löscht auch die Börsen-Sitzung (10 Min.)

- [ ] **H1 Sitzung weg.**
  *Wie prüfen:* Im Fenster anmelden, Profil › „Alle Daten löschen“, Fenster wieder öffnen.
  *Erwartet:* Bei der Börse **abgemeldet**. Im Code: `removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), …)`
  wird aufgerufen. (Heute löscht `BoerseSafety.reset` nur Zustimmungen, Schalter und Zähler; ob WW-0083 den
  Fenster-Speicher löscht, ist offen.)
- [ ] **H2 Schlüsselbund weg.**
  *Wie prüfen:* Nach einer eBay-Anmeldung (sobald WW-0081 da ist) „Alle Daten löschen“, dann eBay-Stand ansehen. Zusätzlich:
  App löschen, neu installieren.
  *Erwartet:* eBay „nicht verbunden“. Achtung: iOS behält Schlüsselbund-Einträge auch nach dem Löschen der App. Die App
  muss sie beim Löschen der Daten und beim ersten Start nach Neuinstallation selbst entfernen.
- [ ] **H3 Zähler und Zustimmungen weg.**
  *Wie prüfen:* Nach dem Löschen wieder das Börsen-Fenster öffnen.
  *Erwartet:* Hinweis und Zustimmung erscheinen neu, Tagesgrenze steht wieder bei 10.

### Abschluss (5 Min.)

Bitte an Niels zurück: die abgehakte Liste, die Host-Liste aus B1 (Text oder Bildschirmfoto) und je Befund ein Satz
„was passiert ist“ und „was erwartet war“. Keine Passwörter, Cookies oder Zeichen in die Rückmeldung kopieren.

---

## Quellen

**Aus dem Repo (Arbeitsbaum cznay1 bzw. Code auf e4wcma, gelesen 7.12.2026):** `docs/branche/zugang2/Wiederwert-gesamtvergleich.md`
(mit dessen Quellen Q1–Q12, S1–S7, V2, V6, K5, R3), `Wiederwert-sellraze-inventar.md`, `Wiederwert-clasify-komplett.md`,
`Wiederwert-clasify-recht.md` (A1, A3), `youtube-calai-sellraze-2026-12-06.md`, `wiederwert-datenschutz-belege.md`,
`Wiederwert-fahrplan.html`, `docs/branche/04-verkaufen-preise.md`, `Apps/Wiederwert/SOLL.md`, `docs/MESSLATTE.md`,
`Apps/Wiederwert/Sources/Recipe.swift`, `FairCap.swift`, `BoerseSafety.swift`, `proxy/wrangler.toml`.

**Websuche am 7.12.2026 (nur Suchauszug, Seiten nicht geöffnet, weil im Netz der Arbeitsumgebung gesperrt):**
- W1 Kleinanzeigen-KI: https://www.mobiflip.de/?p=495467 ; https://onlinemarktplatz.de/268756/kleinanzeigen-ki/
- W2 eBay „Kamera zuerst“: https://www.digitalcommerce360.com/2026/11/11/ebay-visual-identification-magical-listing-tool/ ; https://www.valueaddedresource.net/ebay-magical-ai-listing-germany/
- W3 eBay.de privat gebührenfrei: https://www.techbook.de/shop-pay/shops-marktplaetze/ebay-angebot-ki-foto
- W4 Vinted ohne Verkäufergebühr: https://www.giga.de/artikel/vinted-gebuehren-fuer-kaeufer-verkaeufer/
- W5 Suche Vinted-KI (nur Fremd-Apps): https://apps.apple.com/app/id6761385561 (VintSnap) ; https://apps.apple.com/app/id6749449859 (PreLoved AI)
- W6 SellRaze App Store DE/FR: https://apps.apple.com/de/app/id6455042085 ; https://apps.apple.com/FR/app/id6455042085
- W7 https://adapty.io/paywall-library/sellraze/
- W8 https://apppricinglab.com/app/apple/6455042085
- W9 https://www.softwareadvice.com.au/software/641677/Sellraze ; https://www.getapp.co.uk/software/2243468/sellraze
- W10 Vendoo: https://getpulsesignal.com/pricing/vendoo ; https://blog.vendoo.co/primelister-pricing ; https://blog.vendoo.co/vendoo-pricing-explained-and-why-its-worth-the-investment ; https://www.capterra.com/p/10011474/Vendoo/ ; https://nifty.ai/post/vendoo-review ; https://tekpon.com/software/vendoo/pricing/
- W11 Crosslist: https://techyorker.com/products/crosslist/ ; https://pricingsaas.com/companies/crosslist ; https://docs.crosslist.com/service/subscription/ai-credits ; https://docs.crosslist.com/service/subscription/add-ons
- W12 List Perfectly Stufen: https://help.listperfectly.com/en/articles/11828301-list-perfectly-subscription-plans
- W13 clasify Shopify: https://apps.shopify.com/clasify?locale=de
- W14 Kleinanzeigen-Enhanced Jahreslizenzen: https://www.mydealz.de/deals/kleinanzeigen-enhanced-black-week-70-dauerhaft-auf-privaten-jahreslizenzen-17-21112025-2671887

**Nicht erreichbar am 7.12.2026:** vendoo.co, crosslist.com, listperfectly.com, apps.apple.com (Netz-Sperre der
Arbeitsumgebung); Kleidio (kein Suchtreffer).
