# Leitbild aus Videos: Astrologie

Grundlage: 29 Video-Auswertungen in diesem Ordner (video-NN-*.md). Zusammengefasst 2026-12-14 19:13 UTC mit gemini-3.5-flash. Maschinell; vor Übernahme ins Soll gegen die Einzel-Auswertungen prüfen.

# Leitbild-Beschreibung: Astrologie-Apps

**Ablage:** `docs/leitbild/videos/Astrologie/`  
**Projekt-Chat-Kontext:** Chat „1 App-Programmierung › Astrologie“ (Konto 1, Zweig `claude/astrologie-leitbild`)  
**Datenstand:** 14.12.2026

---

## Kurzurteil

Die Auswertung der Videos zeigt drei dominierende App-Konzepte: das textfokussierte Co–Star mit provokant-reduzierter Tonalität, das psychologisch-tiefgründige The Pattern ohne klassischen Astrologie-Jargon sowie das funktionsstarke, aber aggressiv monetarisierte Nebula. Während Co–Star und The Pattern auf soziale Vernetzung und intuitive Beziehungsanalysen („Bonds“) setzen, integriert Nebula zusätzlich Lifestyle-Elemente wie Handlinienlesen, Biorhythmen und Live-Beraterchats. Für die eigene App-Entwicklung gilt es, die psychologische Übersetzung von The Pattern mit einer stabilen, werbefreien Benutzeroberfläche und transparenten Preismodellen zu kombinieren.

---

## Menüleiste

Die Menüführungen der Apps haben sich im Laufe der Jahre stark verändert. Nachfolgend sind die aktuellsten Fassungen (neuere Videos überschreiben ältere) der drei Haupt-Apps dargestellt.

| Position | Name original | Name deutsch (Übersetzung) | Inhalt / Funktion | Quelle (Video-Nr. & Zeitmarke) |
| :--- | :--- | :--- | :--- | :--- |
| **Co–Star (Oben)** | `CHART` | Horoskop | Eigenes Geburtshoroskop & Profileinstellungen | Video 1 (00:08) |
| **Co–Star (Oben)** | `Co – Star` | Co-Star Hauptseite | Hauptseite / Daily Updates Feed | Video 1 (00:08) |
| **Co–Star (Oben)** | `FRIENDS` | Freunde | Freundesliste und soziale Interaktionen | Video 1 (00:08) |
| **The Pattern (Unten)** | `Home` | Startseite | Profil, Daily Vibe, Timing-Einflüsse | Video 13 (00:44) |
| **The Pattern (Unten)** | `Bonds` | Bindungen | Kompatibilitätsprüfungen (Freundschaft/Romantisch) | Video 13 (00:44) |
| **The Pattern (Unten)** | `Chart` | Horoskop | Natal Chart (Radix-Grafik) & „Your Signs“-Liste | Video 13 (00:44) |
| **The Pattern (Unten)** | `Friends` | Freunde | Suchfunktion, Freundesanfragen, Profile erstellen | Video 13 (00:44) |
| **The Pattern (Unten)** | `Connect` | Verbinden (Dating) | Integrierter Dating-Bereich mit eigenen Sub-Tabs | Video 13 (00:44) |
| **Nebula (Unten)** | `Psychics` | Berater | Marktplatz für Live-Hellseher und Astrologen | Video 10 (02:15) |
| **Nebula (Unten)** | `Chatroom` | Chatraum | Übersicht aktiver/vergangener Beratungs-Chats | Video 10 (02:25) |
| **Nebula (Unten)** | `Today` | Heute | Haupt-Dashboard, Biorhythmus, Tageshoroskop | Video 10 (02:27) |

### Chronologische Evolution & Widersprüche bei den Menüleisten:
*   **Co–Star:** Ältere iOS-Versionen (2017, Video 4, 00:51) besaßen eine obere Kopfzeile mit `Settings`, `Co-Star` und `Add` sowie eine simple Zwei-Reiter-Navigation (`Chart`, `Updates`). Die neuere Fassung (2021, Video 1, 00:08) setzt auf die Drei-Reiter-Navigation (`CHART`, `Co–Star`, `FRIENDS`) am oberen Bildschirmrand. Im Android-Profilbereich (Video 1, 03:34; Video 7, 39:30) existiert eine sekundäre Menüleiste mit `UPDATES`, `CHART` und `SETTINGS` (bzw. `Saved` statt `Settings` bei iOS, Video 2, 00:33).
*   **The Pattern:** In älteren Versionen (2021, Video 16, 00:47) bestand die untere Menüleiste aus `Home`, `Profile`, `Bonds`, `Friends` und `Chat`. In der neueren Fassung (2023, Video 13, 00:44) wurden `Profile` und `Chat` entfernt und durch `Chart` (echte Radix-Grafik) und den Dating-Kanal `Connect` ersetzt.
*   **Nebula:** Im Jahr 2021 (Video 21/22, 00:39) besaß Nebula 5 Reiter: `Horoscope`, `Compatibility`, `Astrologers`, `NebulaTalk` und `Guides`. Bis 2025 (Video 11, 02:54) wurde dies in `Today`, `Readings`, `Relationships`, `Psychics` und ein Profil-Buch-Icon umgewandelt. Die neueste Fassung (2026, Video 10, 02:15) reduziert die Komplexität radikal auf nur noch 3 Hauptreiter am unteren Rand: `Psychics`, `Chatroom` und `Today`.

---

## Startseite (von oben nach unten)

### 1. Co–Star (Fassung 2021, Video 1, 00:08)
*   **Wetter- & Tagesbegrüßung:** Personalisierte Begrüßung mit lokalem Wetterbericht (z. B. *„Good afternoon, @user. It's 60° and mostly sunny in your area. Today at a glance:“*).
*   **Tagessatz:** Fett hervorgehobener, provokanter Spruch des Tages (z. B. *„Don't be a victim.“*).
*   **Tagesenergie-Zusammenfassung:** Auflistung von Stärken und Schwierigkeiten (z. B. *„Power in routine... trouble with thinking...“*).
*   **Tages-Horoskopabschnitt:** Fließtext zur aktuellen mehrtägigen Konstellation.
*   **Tun / Lassen (Do / Don't):** Gegenüberstellung von je 3 konkreten Dingen (z. B. *Do: Nesting, Shoegaze / Don't: Deflection, Over-sleeping*).
*   **Interaktions-Tipp mit Freunden:** Konkreter Aktionstipp bezüglich eines Kontakts inklusive astrologischer Elemente-Warnungen (z. B. *„Go on an adventure with Brian. Learn from Air / Mars. Avoid Earth / Venuses“*).
*   **Community-Abschnitt:** Interaktive Tagesfrage (z. B. *„How does a Sagittarius escape?“*) mit Eingabemöglichkeit für eine Notiz.

### 2. The Pattern (Fassung 2023/2025, Video 13, 00:44)
*   **Header:** Benutzerprofil-Übersicht (Nutzername, Profilbild) mit Aufforderung *„Tell us about yourself!“*.
*   **Tagesimpuls (Daily Vibe):** Tippbares Story-Element mit kurzem Reflexionstext für das aktuelle Datum.
*   **Welt-Update:** Globale astrologische Phase (z. B. *„Creative Intelligence“*) mit Button *„Go Deeper“*.
*   **Your Pattern (Muster):** Kacheln zu Persönlichkeitsaspekten (unterteilt in *Instincts*, *Growth*).
*   **Timing:** Chronologische Liste der persönlichen Transite und Phasen (z. B. *„Opening Up“*) mit Restlaufzeit-Anzeige.

### 3. Nebula (Fassung 2026, Video 10, 02:27)
*   **Top-Leiste:** Belohnungs-Schaltfläche (`Rewards`), Münzen-Guthaben / Kontostand, Einstellungs-Zahnrad.
*   **Profil-Karussell:** Schnellauswahl für angelegte Profile mit Namen, den „Big 3“-Symbolen (Sonne, Mond, Aszendent) und einem Direktlink zum Geburtshoroskop (`Birth Chart`).
*   **Zeit-Filter:** Horizontale Table-Bar (`Yesterday`, `Today`, `Tomorrow`, `Week`, `Month`, `Year`).
*   **Focus & Mood:** Vier Prozentkreis-Diagramme für die Lebensbereiche *Career* (Karriere), *Love* (Liebe), *Health* (Gesundheit) und *Family* (Familie).
*   **Tages-Horoskop:** Datumsschriftzug mit astrologischem Fließtext zum aktuellen Mondtransit.
*   **Feedback-Zeile:** Smiley-Bewertungsleiste (*„Did you like your horoscope?“*).
*   **Feed anpassen:** Werbebanner *„Customize your feed“*.
*   **Themen-Kacheln:** Horoskop-Auszüge für die Lebensbereiche.
*   **Tagesempfehlungen (Tip for the day):** Zentraler Tagessatz (*„Balance ambition with compassion.“*) mit darunterstehenden, konkreten Listen:
    *   *„Yes for today“ (Tun – 3 Punkte):* z. B. *„Set long-term goals“*, *„Review your budget“*, *„Engage in meaningful conversations“*.
    *   *„No for today“ (Lassen – 3 Punkte):* z. B. *„Rush decisions“*, *„Overlook emotional needs“*, *„Neglect self-care“*.
*   **Tarot-Modul:** Vorschau auf die Tageskarte (`Tarot Insight`).
*   **Biorhythmus:** Wellendiagramm für die physische, emotionale und intellektuelle Kurve.
*   **Mondkalender:** Aktueller Stand (z. B. *„In Capricorn, Illumination 89%“*).
*   **Key Astrology Event:** Wichtiges Tagesereignis (z. B. *„Mercury trine Lilith“*).
*   **Persönliche Lifestyle-Tipps:** Kacheln für *Flowers*, *Shoes*, *Fashion*, *Hair*, *Home*.
*   **Beziehungs-Bereich & Berater-Empfehlung:** Direktverknüpfung zu Partner-Bonds und Psychics.

---

## Kernabläufe

### 1. Geburtshoroskop abrufen (Nebula, Video 26, 00:05)
1. Der Nutzer tippt auf der Startseite auf den prominenten Button `Birth Chart`.
2. Eine Ladeanimation mit kreisenden Planeten überbrückt die Rechenzeit.
3. Das Horoskop öffnet sich mit einer kreisförmigen Radix-Grafik (Zodiac Wheel) im oberen Bereich.
4. Über eine Schaltfläche `Table` kann der Nutzer von der Grafik in eine tabellarische Datenliste aller Planeten umschalten (Spalten: *Name, Sign, House, Degree*).
5. Unter der Grafik navigiert der Nutzer durch drei Reiter: `Planets`, `Houses` und `Traits`.
6. Unter `Planets` sind die „Big 3“ (Sonne, Mond, Aszendent) als große Karten platziert, gefolgt von den Kategorien *Personal*, *Generational* und *Social Planets*.
7. Ein Klick auf einen Himmelskörper öffnet das „Story-Format“ (Tippen durch Folien mit Segment-Fortschrittsbalken am oberen Rand).
8. **Zahl der Tipps:** Bei Auswahl der Sonne erhält der Nutzer **5 Text-Tipps** (Slides), beim Saturn **2 Slides**.

### 2. Beziehungsanalyse „Bonds“ (The Pattern, Video 16, 01:54)
1. Der Nutzer öffnet den Reiter `Bonds` in der unteren Menüleiste.
2. Am oberen Rand wählt er zwischen `Friendship` (Freundschaft) und `Romantic` (Romantisch).
3. Der Anwender wählt das eigene Profil (`You`) und das Profil der Zielperson (Freund, Partner oder Prominente) aus.
4. Durch Tippen auf den Button `Run the Bond` wird die Berechnung gestartet.
5. Das Ergebnis zeigt ein farbiges Kreisdiagramm mit einem prominenten Status-Banner (z. B. `EPIC` bei Freundschaft, `POWERFUL` bei Romantik).
6. Der Nutzer scrollt nach unten, um detaillierte Textkarten zu den Interaktionsaspekten zu lesen.
7. **Zahl der Tipps:** Es werden insgesamt **8 konkrete Bond-Tipps** (je 4 für Freundschaft und Romantik, z. B. *„Rarest Connection“*, *„Ideal Relationship Alignment“*) in Kartenform ausgegeben.

### 3. Live-Berater kontaktieren (Nebula, Video 11, 05:50)
1. Der Nutzer tippt auf den Reiter `Psychics` in der unteren Menüleiste.
2. Über Filter-Kategorien (z. B. *„Most Accurate“*, *„Best in Love Readings“*) scrollt er durch die Berater-Liste.
3. **Zahl der Tipps:** Die Listen zeigen **mehr als 10 Beraterprofile** mit Fotos, Bewertungen, Sprachen und Erfahrungen an.
4. Der Nutzer tippt auf ein Beraterprofil, um Detail-Reviews einzusehen.
5. Am unteren Bildschirmrand wählt er die Kontaktart, z. B. `CHAT` für einen Minutenpreis in Münzen (Credits).
6. Ein Verbindungsbildschirm mit Sanduhr-Animation erscheint. Der Hinweis *„Psychic is on the way. Waiting time isn't charged“* klärt über die Kostenfreiheit des Wartens auf.
7. Der Chatraum öffnet sich; der Nutzer kann vordefinierte Einstiegsfragen (Pills) antippen oder Freitext eingeben. Im Chatverlauf erhält er **ca. 5 konkrete Ratschläge/Tipps** (Video 29, 03:11).

### 4. Abo-Kündigung auf iOS (Nebula, Video 31, 00:05)
1. Der Nutzer öffnet die App und tippt auf das Einstellungs-Zahnrad.
2. Er wählt `How to Cancel Subscription` und danach `How to Cancel Mobile Subscription`.
3. **Zahl der Tipps:** Die App zeigt eine 4-seitige, interaktiv bebilderte Anleitung (**4 visuelle Tipps/Schritte**) zur Systemkündigung.
4. Der Nutzer verlässt die App und öffnet die iOS-Systemeinstellungen.
5. Er tippt auf seinen Apple-ID-Namen und wählt `Subscriptions`.
6. Er sucht den Eintrag `Nebula Horoscope & Astrology`.
7. Der Nutzer tippt auf `Cancel Free Trial` / `Cancel Subscription` und bestätigt das System-Pop-up.
8. Nach Abschluss zeigt das System das Ablaufdatum an und bietet die Option zur Reaktivierung an.

### 5. Kündigung eines Web-Abonnements (Nebula, Video 32, 00:06)
1. Der Nutzer tippt in den App-Einstellungen auf `Manage Subscription` -> `How to Manage Web Subscription`.
2. Er loggt sich im mobilen Browser auf `asknebula.com` ein.
3. Unter `Plans` tippt er auf den aktiven Tarif und wählt `Cancel plan`.
4. Der Nutzer muss zwei Feedback-Seiten mit Umfragen beantworten (Hürde 1).
5. Auf der Rückhalteseite „Wait! One last thing“ lehnt er den angebotenen Gratismonat ab, indem er ganz unten auf den winzigen, grauen Textlink `I don't need free month...` tippen muss (Hürde 2).
6. Auf der Bestätigungsseite tippt er erneut auf den kleinen grauen Link `Cancel and lose all my Premium` (Hürde 3).
7. Der Bestätigungsbildschirm mit traurigem Emoji erscheint: Der Plan ist gekündigt, die Premium-Funktionen bleiben bis zum Periodenende aktiv.
8. **Zahl der Tipps:** Der Prozess erfordert **11 Schritte** und konfrontiert den Nutzer mit **4 Rückhalte- bzw. Ablenkungstipps** (Dark Patterns).

### 6. Fragen-Terminal bedienen (Co-Star Machine, Video 20, 00:01)
1. Der Nutzer wählt an einem physischen Terminal über einen Drehknopf eine Kategorie (z. B. `LOVE`).
2. Er scrollt durch eine Fragenliste und wählt eine Frage aus (z. B. *„WILL I EVER FIND LOVE?“*).
3. Er gibt seinen Geburtstag (Tag und Jahr) über ein Bildschirmraster ein.
4. Er stellt seine exakte Geburtszeit über Scroll-Räder ein.
5. Er tippt seinen Geburtsort über ein Suchfeld mit Autovervollständigung ein.
6. Der Nutzer positioniert sich vor der integrierten Kamera für ein Schwarz-Weiß-Porträtfoto.
7. **Zahl der Tipps:** Das Terminal druckt einen Beleg im Kassenzettel-Look aus, der das pixelierte Foto, die Frage, Geburtsdaten und **3 konkrete Lebenshilfe-Tipps** im Fließtext enthält.

---

## Weitere Bildschirme

### 1. Geburtshoroskop-Ansicht
Es existiert ein technischer Widerspruch zwischen den Videos bezüglich der grafischen Darstellung auf Mobilgeräten:
*   **Widerspruch (Zodiac Wheel):** Video 3 (2019, 03:20) zeigt für Co–Star ein grafisches Planetenrad mit Verbindungslinien in der App. Video 1 (2021, 06:52) stellt jedoch klar, dass Co–Star in der App *kein* Grafik-Rad anzeigt (nur als Liste/Tabelle), sondern dieses Rad ausschließlich auf ihrer Website anbietet. Co–Star-Gründerin Banu Guler bestätigt in Video 7 (38:09, 40:27), dass das klassische kreisförmige Radix-Rad auf kleinen Smartphone-Displays extrem schwer lesbar ist, weshalb in der mobilen App bewusst eine übersichtliche Tabellenform gewählt wurde.
*   **Tabellarische Darstellung (Co–Star, Video 1, 7):** Planeten und Tierkreiszeichen werden in einer zweispaltigen Tabelle mit Häusernummerierung (1–12) dargestellt (z. B. *„Sun in Sagittarius – Haus 1“*). Die „Big 3“ (Sonne, Mond, Aszendent) stehen mit Symbolglyphen und Klarnamen prominent über der Tabelle (Video 7, 39:45). In den Einstellungen ist das Häusersystem zwischen *Porphyry* (Standard), *Placidus* und *Whole Sign* umschaltbar (Video 1, 03:51; Video 7, 42:35).
*   **Grafische Darstellung (Nebula & The Pattern, Video 13, 26):** Nebula bietet eine detaillierte Radix-Grafik, die per Toggle-Schalter (`Table`) in eine Tabelle überführt werden kann. Darunter liegen die Unterreiter `Planets` (Aufteilung in *Big 3, Personal, Generational, Social*), `Houses` (*Influential, Relationship, Other*) und `Traits` (Spezifische Zeicheneigenschaften, Glückszahlen, Symbole des Zeichens wie Farben, Kristalle, Wochentage sowie 6 Affirmations-Karten; Video 26, 01:08). The Pattern bietet im Reiter `Chart` ebenfalls ein zweigeteiltes System aus visuellem Radix (`Natal Chart`) und reiner Textliste (`Your Signs`; Video 13, 04:03).

### 2. Freunde / Kompatibilität
*   **Co–Star (Video 1, 2):** Die Freundesliste zeigt Kontakte mit Namen, Usernamen und ihrer Dreiheit (Sonne, Aszendent, Mond). Im Kompatibilitätsreiter eines Freundes (Video 2, 01:08) gibt es ein Feedback-Element (*„Was this useful?“* mit Smileys) und 7 Hauptkategorien mit Symbolen/Emojis (u. a. *Intellect & Communication, Moods & Emotions, Sex & Aggression*). Der Reiter `Updates` zeigt die Dynamik zwischen den beiden Personen für einen bestimmten Tag an (Abschnitte *Harmony, In Flux, Challenges* mit 5 Detail-Unterpunkten; Video 2, 02:24).
*   **The Pattern (Video 16):** Beziehungs-Bonds unterteilen sich in *Friendship* und *Romantic*. Die App berechnet ein farbiges Kreisdiagramm mit Beziehungsstufen wie `EPIC`, `POWERFUL`, `GO LIFE CHANGING` oder `FRUSTRATION`. Im Listenformat können zeitliche Zyklen und Timings der Freunde eingesehen werden.
*   **Nebula (Video 27):** Zeigt eine prozentuale Kompatibilität des „gegenseitigen Verzauberns“ (z. B. 71%), aufgeteilt in vier Balken: *Love*, *Sex*, *Family* und *Friendship*. Am Ende steht ein kurzes Fazit (1 Tipp).

### 3. Frage stellen / KI / Psychics
*   **Co–Star (Video 1, 18:13):** Es gibt keinen KI-Chat. Die App bietet eine gemeinschaftliche Notizfunktion. Auf der Startseite tippt der Nutzer unter einer Tagesfrage (z. B. *„How does a Sagittarius escape?“*) auf `WRITE A NOTE`, gibt Freitext ein und sendet diesen ab. Die Antwort erscheint öffentlich im Feed unter der Kategorie des eigenen Zeichens. Zudem existiert ein Button `ASK A QUESTION` im Profilbereich (Video 1, 19:16).
*   **The Pattern:** Keine interaktive Frage- oder KI-Funktion in den Videos dokumentiert.
*   **Nebula (Video 11, 29):** Kein vollautomatischer KI-Chatbot, sondern ein kommerzieller Marktplatz für Live-Berater (Psychics). Die Profile zeigen Fotos, Ratings, Beratungsanzahl und Minutenpreise (in Credits). Das Chatfenster schlägt dem Nutzer zur Einstiegserleichterung drei vorgefertigte Fragen (z. B. *„Will I get married? If yes - when?“*) vor.

### 4. Dating-Bereich (The Pattern „Connect“, Video 13, 04:39)
The Pattern integriert eine vollwertige Dating-Funktion. Sie besitzt vier Unterreiter (`Profile`, `Discover`, `Pending`, `Connections`). 
*   **Profil-Inhalte:** Dating-Profile enthalten Fotos, einen Freitext (*About me*), Beruf, Lieblings-Muster aus der Astrologie, Körpergröße, Bildungsgrad, Interessen, Frage-Prompts sowie Angaben zu Lifestyle-Gewohnheiten (Trinken, Rauchen, Drogen, Kinderwunsch, Religion, Pronomen).
*   **Dating-Filter (Video 13, 05:58):** Nutzer können die Funktion ein-/ausschalten, Benachrichtigungen konfigurieren, den Entfernungsradius (z. B. 160 km) und die Altersspanne (z. B. 18–39) festlegen sowie das gesuchte Geschlecht (*Men, Women, Nonbinary*) filtern.

---

## Einstieg und Bezahlseite

### 1. Registrierung & Onboarding
*   **Co–Star:** Abfrage von Name, Benutzername, Geburtsdatum, Geburtszeit und Geburtsort (Video 1, 03:48). Die manuelle Überschreibung der Zeitzone ist in den Einstellungen möglich.
*   **The Pattern:** Erfassung von Geburtsdatum, Geburtsort und exakter Geburtszeit (Video 17, 03:15). In den Einstellungen wird das Geschlecht abgefragt (Optionen via Radio-Buttons: *Male, Female, Non-binary*; Video 16, 01:17).
*   **Nebula (App-Onboarding, Video 21/22):** 10-schrittiger Einstiegspfad. Abfrage von Geburtszeit (mit Ausweichknopf *„I don't know“*), Geburtsort, Geschlecht (*Male/Female*), Name, Beziehungsstatus (6 Emojis), tägliche Erinnerungszeit, Zusatzabfrage zu gefühltem Alternativ-Sternzeichen und Handlese-Vorbereitung (Kamerazugriff zum Scan der linken Hand). Keine Telefonnummernabfrage.
*   **Nebula (Web-Onboarding, Video 24):** Extrem langer, psychologisch fokussierter Onboarding-Pfad mit **45 Schritten** (u. a. Beziehungsziele, Erziehung, astrologischer Kenntnisstand, detaillierte Verhaltensfragen mit Emojis). Während der Analyse-Ladebalken werden interaktive Pop-up-Fragen (z. B. *„Genießt du Zeit alleine?“*) eingeblendet, um den Absprung zu verhindern. Am Ende erfolgt die E-Mail-Eingabe (Schritt 43).

### 2. Paywalls, Tarife und Preise

#### Co–Star (Video 2, 04:21)
*   **Monetarisierung:** Die Kern-App ist komplett kostenlos. 
*   **Einzelfreischaltung:** Möchte man das Horoskop einer Person einsehen, die die App nicht nutzt, erscheint eine Paywall für das manuelle Hinzufügen.
*   **Preis:** **3,00 USD** (wörtlich auf dem Button: *„ADD MANUALLY FOR $3 EACH“*) pro manuell angelegtem Profil.

#### The Pattern (Video 13, 03:05 / 05:30)
*   **Go Deeper Premium-Abonnement** (schaltet tiefe Analysen und unbegrenzte Profile frei):
    *   *Vierteljährlich:* **31,99 USD** (entspricht 10,66 USD/Monat).
    *   *Jährlich:* **78,99 USD** (entspricht 6,58 USD/Monat).
*   **Dating-Premium „Connect+“:**
    *   *Vierteljährlich:* **46,99 USD** (entspricht 15,66 USD/Monat).
*   **Super Connects (Dating-Boost-Käufe):**
    *   *3 Stück:* **14,99 USD** (5,00 USD/Stück).
    *   *10 Stück:* **24,99 USD** (2,50 USD/Stück).
    *   *20 Stück:* **33,99 USD** (1,70 USD/Stück).
*   **Gratis-Grenze:** Basis-Muster und grundlegende Kompatibilitäten sind frei. Es gibt ein tägliches Limit von maximal **6 kostenlosen Bonds pro Tag** (Anzeige der verbleibenden Versuche oben rechts im Screen; Video 13, 03:29).

#### Nebula (iOS-App, Video 10, 02:43; Video 21/22, 00:36; Video 31, 00:36)
*   **Wochenabonnement (Hot Deal):** **3 Tage kostenlose Testzeit**, danach **7,99 USD pro Woche** (Video 10) bzw. **9,99 USD pro Woche** (Video 31).
*   **3-Monats-Abonnement:** **39,99 USD** alle 3 Monate.
*   **Jahresabonnement:** **49,99 USD per year**. Sonderangebot (*„Lucky day for Capricorn“*): 3 Tage Testphase, danach **39,99 USD pro Jahr** (Video 21/22, 00:59).
*   **Lifetime-Option:** Einmalig **49,99 USD** (beworben als *„just $0.96 per week“*).
*   **Münz-Kredite für Live-Chats:** Chats werden pro Minute abgerechnet (z. B. **40 bis 46 Credits/Minute**). Gelegentlich werden 2 oder 3 Freiminuten als Promo angeboten (Video 11, 29).
*   **Gratis-Grenze:** Äußerst restriktiv. Fast alle Detailinhalte, Guides oder Zweitprüfungen erfordern ein Premium-Abo oder das erzwungene Anschauen eines 30-sekündigen Werbevideos für einen Einmal-Abruf (`Read once`).

#### Nebula (Web-Funnel, Video 24, 02:35 / 03:14)
*   **7-Tage-Testversion:** Flexibles „Pay what you want“-Preismodell. Der Nutzer kann zwischen **1,00 USD**, **5,00 USD**, **9,00 USD** oder **13,67 USD** für die erste Woche wählen.
*   **Folgekosten (Abo-Falle):** Nach Ablauf der 7 Tage verlängert sich das Abo automatisch um **39,00 USD pro Monat** (im Kleingedruckten versteckt).
*   **Downsell bei Abbruch:** Versucht der Nutzer den Checkout zu schließen, erscheint ein 70%-Rabatt-Pop-up, das die monatlichen Folgekosten auf **19,00 USD pro Monat** reduziert (Testwoche bleibt bei 1,00 USD).

---

## Stärken und Beschwerden laut Videos

### 1. Co–Star
*   **Stärken:** Die Testerinnen loben die direkte, humorvolle und moderne Tonalität der Texte, die sich erfrischend von klassischen Standard-Horoskopen abhebt (Video 1, 02:57). Die minimalistische Drei-Reiter-Navigation ist sehr übersichtlich (Video 1, 00:08). Die Wahl des Häusersystems ist ein starkes Profi-Feature (Video 1, 03:51). Das physische Event-Terminal (Video 20) erzeugt über die haptische Interaktion und das personalisierte Kassenzettel-Souvenir einen extrem hohen Gamification- und Sharing-Faktor.
*   **Beschwerden:** Das Fehlen eines visuellen Horoskoprades in der mobilen App wird von Nutzern kritisiert (Video 1, 06:52). Die teilweise sehr düstere und zynische Tonalität bei Push-Benachrichtigungen (*„Start a cult“*, *„Manic episode“*) führte zu starker Nutzerskepsis und Kritik (Video 7, 63:25). Zudem besteht Verwechslungsgefahr im App Store mit der gleichnamigen Gewerbeimmobilien-App „CoStar“ (Video 19).

### 2. The Pattern
*   **Stärken:** Die Übersetzung astrologischer Daten in alltagsnahe, psychologische Muster wird als extrem präzise (*„uncanny“*, *„creepy“*) und hilfreich für die Selbstreflexion wahrgenommen (Video 12, 00:58; Video 17, 34:10). Die Beziehungsanalyse (`Bonds`) dient Paaren als hervorragendes Werkzeug zur konfliktfreien Kommunikation (Video 17, 30:08). Zusätzliche Audio-Dateien bieten einen hohen Mehrwert (Video 12, 00:32).
*   **Beschwerden:** Die Texte werden stellenweise als zu allgemein oder vage empfunden und lassen konkrete Alltagstipps vermissen (Video 12, 02:03). Die App lädt verhältnismäßig langsam und reagiert träge (Video 13, 01:59). Größtes Problem sind massive Datenschutz-Bedenken: Nach einem viralen Video des Schauspielers Channing Tatum kam der Verdacht auf, die App würde die Mikrofone der Nutzer abhören (Video 16, 00:26).

### 3. Nebula
*   **Stärken:** Das dunkle Oberflächendesign mit harmonischen Farbverläufen und feinen Grafiken wird als visuell sehr ansprechend bewertet (Video 22, 01:18). Das Onboarding ist spielerisch und bindend (Video 21, 00:34). Die funktionale Vielfalt (Aktivitäten-Kalender auf Mondbasis, Biorhythmus, Tarot und Handlinien-Scan) bietet täglich neue Nutzungsanreize (Video 11, 28).
*   **Beschwerden (Kritikschwerpunkt):** Nebula steht stark unter „Abzock-Verdacht“. Nutzer berichten von versteckten Abonnements nach der 1-Dollar-Testphase, unerwarteten Abbuchungen trotz Kündigung und einem blockierten Onboarding, das 5-Sterne-Bewertungen erpresst (Video 24). Der Kündigungsprozess ist absichtlich kompliziert gestaltet (Dark Patterns, Video 32). Bei Verbindungsverlust stürzt die App ab oder fängt sich in endlosen Ladeschleifen (Video 22, 01:13).
*   *Hinweis zu Namensverwechslungen:* Unter dem Namen Nebula existiert im App Store neben der Astrologie-App auch eine Video-Streaming-Plattform (`nebula.tv`, Video 15). Dort klagen Nutzer über App-Abstürze beim TV-Casting, fehlerhaften Offline-Modus und träges Scrollen, was das Image der Marke im Store zusätzlich belastet.

---

## Empfehlungen für unsere App

1.  **Visuelle Horoskop-Wahlfreiheit schaffen:** Biete sowohl eine minimalistische, hochgradig lesbare Tabelle für mobile Displays (Co–Star-Muster, Video 7) als auch eine klassische kreisförmige Radix-Grafik (The Pattern/Nebula-Muster, Video 13, 26) über einen einfachen Toggle-Schalter an.
2.  **Psychologische Übersetzung statt Fachjargon:** Übersetze abstrakte Aspekte wie Planetenstellungen und Häuser direkt in alltagsrelevante Verhaltensmuster (The Pattern-Muster, Video 17). Vermeide unverständliche esoterische Begriffe auf den Einstiegsseiten.
3.  **Tippbare Info-Stories statt Textwüsten:** Bereite die tiefen Horoskop-Analysen der Planeten im modernen Story-Format (tippbare Fullscreen-Karten mit Segment-Balken oben, Nebula-Muster, Video 26) vor, um die Lese-Interaktion hochzuhalten.
4.  **Transparentes und faires Freemium-Modell:** Verzichte auf den aggressiven Paywall-Overkill von Nebula (Video 22). Biete ein faires Gratis-Tageslimit für Kompatibilitätsanalysen an (z. B. 3 bis 6 „Bonds“ pro Tag) und mache dieses Limit über einen Token-Zähler im UI transparent sichtbar (The Pattern-Muster, Video 13, 16).
5.  **Das „Kassenzettel-Muster“ für Social Sharing:** Nutze das Design des Co–Star-Terminals (Video 20) und biete einen exportierbaren, ästhetischen „Kassenzettel-Beleg“ (B/W, pixeliertes Foto, Frage, Geburtsdaten und 3 kurze Tipps) als Share-Card für Social-Media-Storys an.
6.  **Barrierefreies Onboarding:** Integriere beim Onboarding-Prozess unbedingt die Option „Ich weiß es nicht“ bei der Geburtsuhrzeit (Nebula-Muster, Video 27), da viele Nutzer diese Information nicht sofort parat haben.
7.  **Sorgenfreier Datenschutz als USP:** Da Datenschutz bei Astrologie-Apps ein massiver Kritikpunkt ist (The Pattern Abhör-Gerüchte, Video 16), sollte unsere App proaktiv mit einem transparenten Datenschutzversprechen werben und keinerlei unnötige Berechtigungen (wie Mikrofon) einfordern.
8.  **Stabilisiertes Offline-Handling:** Implementiere eine robuste App-Architektur. Bei Verbindungsabbruch (z. B. Flugmodus) darf die App nicht abstürzen oder unendlich laden (Nebula-Fehler, Video 22); bereits berechnete Daten müssen lokal gecacht werden.
9.  **Ehrliche Ein-Klick-Kündigung:** Biete einen leicht auffindbaren, transparenten Kündigungs-Button direkt im In-App-Profilbereich an. Das verhindert negative Wellen auf Bewertungsplattformen und schützt das Image der App.

---

## Lücken

Keines der untersuchten Videos liefert Informationen zu folgenden Aspekten, die für die App-Entwicklung geklärt werden müssen:

*   **Technische Backend-Berechnung:** Welches Ephemeriden-System oder welche API (z. B. NASA-Daten-Schnittstellen) konkret im Hintergrund für die exakte Berechnung der Planeten- und Häuserstände genutzt wird.
*   **Daten-Löschung (DSGVO/GDPR):** Wie Nutzer ihre sensiblen Geburtsdaten und Profile vollständig und datenschutzkonform vom Server löschen können.
*   **Registrierung per Telefonnummer:** Ob und bei welcher App eine Registrierung zwingend per Mobilfunknummer oder SMS-Verifizierung erfolgt (in den Onboardings wird stets nur E-Mail oder Social-Login gezeigt).
*   **Passwort-Vergaberichtlinien:** Wie die Sicherheitsarchitektur bei der Onboarding-Kontoerstellung in den Apps gestaltet ist.
*   **Backend-Logik automatisierter Textgenerierung:** Wie die vermeintlichen „KI-Texte“ (Co–Star, Video 3) generiert werden – ob über statische Textbaustein-Datenbanken (Text-Templates) oder dynamische LLM-Schnittstellen.
