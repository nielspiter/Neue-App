# Zapuno: Store-Paket (Entwurf, Stand 14.12.2026)

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.
Name „Zapuno“ entschieden von Claude + Astra (koordination/entscheidungen/fernbedienung.md, cznay1); Marken- und Domainprüfung = Hürde vor dem Einreichen.

Regeln für diesen Text:
- Keine Herstellernamen in Name, Untertitel und Stichwörtern (Richtlinie 2.3.7, Hürde H3). In der Beschreibung nur beschreibend
  („für Fernseher von Samsung, LG …“) mit dem Satz zur Unabhängigkeit; keine Logos auf den Bildern.
- Nur versprechen, was gebaut ist: WLAN-Steuerung für Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips, Google TV / Android TV.
  Kein Infrarot, kein Spiegeln/Cast, keine Sprachsuche. Google TV erst nennen, wenn am echten Gerät getestet (Inhaber-Test).
- Datenschutz wie im Datenblatt (SOLL 10): Tasten gehen nur im eigenen WLAN an den Fernseher. Das Typenschild-Foto wird auf Wunsch
  zur Auswertung übertragen (Vermittler, speichert nichts). Nie pauschal „alles bleibt auf dem iPhone“.
- Keine festen Euro-Beträge, solange die Produkte nicht in App Store Connect angelegt sind (Kauf-IDs in Recipe.swift).
- Längen: Name und Untertitel ≤ 30, Werbetext ≤ 170, Stichwörter ≤ 100 (nachgezählt mit Python am 14.12.2026).

## Botschaften gegen die Ärgernisse im Markt (ohne Konkurrenten zu nennen)

| Ärgernis im Markt (Leitbild, Bewertungen, Videos) | Unsere Aussage | Darf stehen, weil |
| --- | --- | --- |
| Wochenabo, Bezahlseite vor der ersten Taste | „Grundtasten für einen Fernseher gratis. Kein Wochenabo – einmal kaufen genügt.“ | `TVStore.freeDevices = 1`, Einmalkauf zuerst im Rezept |
| Vollbild-Werbung | „Keine Werbung.“ | keine Werbe-Bausteine im Code |
| „Findet meinen Fernseher nicht“ | „Vorher wissen, ob es geht: Typenschild fotografieren, Zapuno sagt geht / geht nicht und was am Fernseher an sein muss.“ | LabelScanView + Guide |
| Rätselhafte Fehler | „Verbindungs-Prüfung in vier Klartext-Zeilen mit dem nächsten Schritt.“ | CheckView, ConnectionCheck |
| Kleine Tasten | „Große Tafel mit Haltesperre für Eltern, Großeltern und Kinder.“ | TafelView |

## Deutsch

**Name (24):** Zapuno: TV Fernbedienung

**Untertitel (29):** Ehrlich, ohne Abo, übers WLAN

**Werbetext (157):** Fernseher übers WLAN steuern – ohne Wochenabo und ohne Werbung. Vorher per Typenschild-Foto prüfen, ob Ihr Gerät mitmacht. Große Tafel für die ganze Familie.

**Stichwörter (97):** fernbedienung,smart tv,fernseher,universal,lautstärke,steuerkreuz,wlan,tastatur,sender,großtasten

**Beschreibung:**
Zapuno ist die Fernbedienung auf dem iPhone, die ehrlich sagt, was geht.

VORHER WISSEN, OB ES GEHT
Fotografieren Sie das Typenschild hinten am Fernseher. Zapuno erkennt Marke, Modell und Jahr und sagt klar: geht, wahrscheinlich, noch nicht oder geht nicht – und welche Einstellung am Fernseher eingeschaltet sein muss. Das Foto wird dafür übertragen und nicht gespeichert. Die ersten 3 Prüfungen sind gratis.

DAS PULT
Steuerkreuz, hohes Lautstärke-Rad für den Daumen, Sender, Zahlen, Farbtasten für Videotext und Mediatheken, Wiedergabe. Festhalten wiederholt die Taste.

DIE GROSSE TAFEL
Wenige, große Tasten mit Haltesperre gegen versehentliches Umschalten – für Eltern, Großeltern und Kinder. Drei Lieblingssender auf einen Tipp.

VERBINDUNGS-PRÜFUNG IN KLARTEXT
Gleiches WLAN? Fernseher erreichbar? Zugriff erlaubt? Antwortzeit? Vier Zeilen, bei Rot steht der nächste Schritt dabei.

TASTATUR UND APPS
Text über die iPhone-Tastatur eingeben. Bei Roku startet Zapuno Ihre installierten Apps direkt.

FÜR WELCHE FERNSEHER
Smart-TVs im eigenen WLAN: Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips und Google TV / Android TV. Ältere Fernseher ohne WLAN-Steuerung erkennt das Typenschild-Foto und sagt es ehrlich. Zapuno ist eine unabhängige App und gehört zu keinem dieser Hersteller.

PREIS
Grundtasten für einen Fernseher gratis und ohne Werbung. „Zapuno Voll“ (alle Fernseher, Tafel, Tastatur, App-Starter, Typenschild-Prüfung unbegrenzt) als Einmalkauf oder Jahresabo. Kein Wochenabo, kein Konto.

DATENSCHUTZ
Tastenbefehle gehen nur in Ihrem WLAN direkt an den Fernseher, nie ins Internet. Geräteliste und Kopplungs-Schlüssel bleiben auf dem iPhone. Nur das Typenschild-Foto wird auf Wunsch zur Auswertung übertragen.

## Englisch

**Name (21):** Zapuno: TV Remote App

**Untertitel (28):** Honest, no weekly fee, Wi-Fi

**Werbetext (151):** Control your TV over Wi-Fi – no weekly subscription, no ads. Snap the label first to check that your TV works. A big-button board for the whole family.

**Stichwörter (94):** remote,smart tv,tv control,universal,volume,d-pad,wifi,keyboard,channel,big buttons,television

**Beschreibung:** wie Deutsch, sinngemäß übersetzt (Abschnitte: Know before you buy · The deck · The big board · Connection check in plain words ·
Keyboard and apps · Which TVs · Price · Privacy), Unabhängigkeits-Satz: „Zapuno is an independent app and not affiliated with any of these manufacturers.“

## Weitere Sprachen (Name · Untertitel · Werbetext; Beschreibung nach Deutsch übersetzen und durch ein zweites Modell gegenlesen)

| Sprache | Name | Untertitel | Werbetext |
| --- | --- | --- | --- |
| FR | Zapuno : Télécommande TV | Honnête, sans abonnement | Pilotez votre téléviseur en Wi-Fi, sans abonnement hebdo ni pub. Photographiez l'étiquette pour savoir s'il est compatible. |
| ES | Zapuno: Mando a distancia TV | Honesto, sin suscripción | Controle su televisor por wifi, sin suscripción semanal ni anuncios. Fotografíe la etiqueta para saber si es compatible. |
| IT | Zapuno: Telecomando TV | Onesto, senza abbonamento | Comandi il televisore via Wi-Fi, senza abbonamento settimanale né pubblicità. Fotografi l'etichetta per sapere se funziona. |
| PT | Zapuno: Comando TV | Honesto, sem assinatura | Controle o televisor por Wi-Fi, sem assinatura semanal nem anúncios. Fotografe a etiqueta para saber se é compatível. |
| NL | Zapuno: Tv-afstandsbediening | Eerlijk, zonder abonnement | Bedien uw tv via wifi, zonder weekabonnement en zonder reclame. Fotografeer het typeplaatje om te weten of het werkt. |
| PL | Zapuno: Pilot do TV | Uczciwie, bez abonamentu | Steruj telewizorem przez Wi-Fi, bez tygodniowego abonamentu i reklam. Zrób zdjęcie tabliczki, by sprawdzić, czy zadziała. |

## Bildschirmfotos (Reihenfolge)
1. Pult mit Steuerkreuz und Lautstärke-Rad – „Ihr Fernseher. Ihr Daumen. Kein Wochenabo.“
2. Typenschild-Ergebnis mit Stempel „Geht“ – „Vorher wissen, ob es geht.“
3. Große Tafel – „Große Tasten für die ganze Familie.“
4. Verbindungs-Prüfung – „Fehler in Klartext, mit dem nächsten Schritt.“
5. Geräte/Gleisplan – „Alle Fernseher im Haus.“

## Offene Punkte
- Marken-/Domainprüfung „Zapuno“ (EUIPO, DPMA, ÖPA, USPTO, App Store) – Hürde.
- Produkte `schaltpult.voll.lifetime` / `schaltpult.voll.yearly` in App Store Connect anlegen (asc-abos.yml); Kennungen bleiben intern.
- Google TV erst nach Test am echten Gerät in Beschreibung und Bildern nennen.
- Beschreibungen FR/ES/IT/PT/NL/PL ausformulieren und gegenlesen lassen.
