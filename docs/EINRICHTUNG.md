# Einrichtung: was nur du erledigen kannst

Diese Schritte brauchst du **einmal** für alle Apps. Danach baue ich neue Versionen und Apps selbst,
und du testest nur noch per TestFlight auf deinem iPhone.

Bis alles eingerichtet ist, laufen die Apps im **Demo-Modus**: Sie zeigen Beispiel-Ergebnisse,
damit du Aufbau und Bedienung schon prüfen kannst.

Geschätzte Zeit: 45 bis 60 Minuten, plus Wartezeit bei Apple (meist 1 bis 2 Tage).
Laufende Kosten: Apple 99 € im Jahr, KI etwa 0,1 bis 1 Cent pro Foto, Cloudflare und GitHub gratis.

---

## Schritt 1: Apple (Entwicklerkonto und App Store Connect)

### 1a. Entwicklerkonto (falls noch nicht erledigt)
1. https://developer.apple.com/programs/enroll/ öffnen, mit deiner Apple-ID anmelden.
2. Als **Einzelperson** anmelden, 99 € zahlen. Apple prüft das, meist 1 bis 2 Tage.

### 1b. Team-ID notieren
1. https://developer.apple.com/account → **Mitgliedschaft (Membership details)**.
2. Die **Team-ID** (10 Zeichen, z. B. `AB12CD34EF`) notieren.

### 1c. App-IDs anlegen (pro App einmal)

> **Erledigt am 28.11.2026** für alle 10 Apps (`com.nielspiter.<name>`). Neue App-IDs legt künftig der Lauf
> „Apple einrichten“ (`.github/workflows/apple-setup.yml`) automatisch an, sobald `ASC_KEY_P8` eingetragen ist.

1. https://developer.apple.com/account/resources/identifiers/list → **+**.
2. **App IDs** → **App** → Weiter.
3. Beschreibung: `GainPlate`, Bundle ID **Explicit**: `com.nielspiter.gainplate` → Weiter → Registrieren.
4. Dasselbe für `Restlos` mit `com.nielspiter.restlos` und für `Wiederwert` mit `com.nielspiter.wiederwert`.
5. Für jede weitere App genauso. Name und Kennung stehen jeweils in `Apps/<Name>/APP.md`.

### 1d. Apps in App Store Connect anlegen

> **Erledigt am 28.11.2026** für alle 10 Apps (Sprache Deutsch, SKU = Ordnername in Kleinbuchstaben).
> Die kurzen Namen waren im App Store schon vergeben, außer „GainPlate“. Store-Namen (bis 30 Zeichen, später änderbar):
> GainPlate · Restlos: Rezepte aus Resten · Wiederwert: Kleidung verkaufen · Formwerk: Körper-Check ·
> Rotstift: Hausaufgaben prüfen · Briefklar: Behördenbriefe · Kartenwert: Sammelkarten · Pfotencheck: Tier-Check ·
> Handfest: Handwerker-Kosten · Verkaufsklar: Inserat-Helfer. Auf dem iPhone heißt jede App weiter nur „Restlos“ usw.

1. https://appstoreconnect.apple.com/apps → **+** → **Neue App**.
2. Plattform iOS, Name `GainPlate` (der Name muss im App Store frei sein; sonst z. B. „GainPlate: Zunehmen“),
   Sprache Deutsch, Bundle-ID `com.nielspiter.gainplate` auswählen, SKU `gainplate`.
3. Dasselbe für Restlos (`com.nielspiter.restlos`, SKU `restlos`) und Wiederwert (`com.nielspiter.wiederwert`, SKU `wiederwert`).

### 1e. Verträge (für Abos nötig)
1. App Store Connect → **Business** (früher „Verträge, Steuern und Bankdaten“).
2. Den Vertrag **Kostenpflichtige Apps (Paid Apps)** annehmen, Bankkonto und Steuerangaben eintragen.
3. Optional, aber empfohlen: **App Store Small Business Program** beantragen (15 % statt 30 % Gebühr):
   https://developer.apple.com/app-store/small-business-program/

### 1f. Abos anlegen (pro App)
In der App → **Monetarisierung → Abonnements** → Abo-Gruppe anlegen, z. B. „Premium“. Darin zwei Abos (Jahr und Monat, kein Wochenabo, Messlatte Nr. 23):

| Produkt-ID | Laufzeit | Startpreis (Vorschlag) |
|---|---|---|
| `gainplate.premium.yearly` | 1 Jahr | 39,99 € |
| `gainplate.premium.monthly` | 1 Monat | 9,99 € |

Für Restlos genauso mit `restlos.premium.yearly` und `restlos.premium.monthly`.
Für Wiederwert genauso mit `wiederwert.premium.yearly` und `wiederwert.premium.monthly` (kein Wochenabo)
Für jede weitere App stehen die Kennungen in `Apps/<Name>/APP.md`.
Preise: Die Vorschläge oben sind vom 28.11. und überholt. Es gilt die Preis-Regel im Handbuch Teil E (bis zu 10 % unter
dem Marktführer; Stand 4.12.: Kalorienzähler 31,99/8,99 €, Wiederwert 39,99/7,99 €).

Beim **Jahresabo**: **Einführungsangebot** → „Kostenlos“ → **7 Tage** (Kalorienzähler 14 Tage; Handbuch Teil E, Zeile „Testdauer“; früher hier 3 Tage).
Für jedes Abo einen Anzeigenamen und eine kurze Beschreibung eintragen (DE und EN).

### 1g. Schlüssel für den automatischen Upload
1. App Store Connect → **Benutzer und Zugriff → Integrationen → App Store Connect API**.
2. **Schlüssel generieren**, Name `GitHub`, Zugriff **Admin** (nötig, damit Zertifikate automatisch erstellt werden).
3. Die Datei `AuthKey_XXXXXXXXXX.p8` **herunterladen** (geht nur einmal!).
4. **Key-ID** und **Issuer-ID** (steht oben auf der Seite) notieren.

---

## Schritt 2: KI-Dienst und Proxy

> **Erledigt am 28.11.2026.** Der Vermittler läuft bei Cloudflare, und ein Probelauf hat für alle zehn Apps eine
> echte Auswertung geliefert. Der Probelauf wiederholt sich automatisch bei jeder Änderung am Vermittler
> (Lauf „Proxy veröffentlichen“). Die Apps nutzen die echte Auswertung, sobald sie über TestFlight gebaut werden
> (Schritt 1 und 3); in den automatischen Bildschirmfotos bleiben Beispiel-Daten.

### 2a. OpenAI (KI für die Foto-Auswertung)
1. https://platform.openai.com/signup → Konto anlegen.
2. **Billing** → 10 $ Guthaben aufladen (reicht für tausende Fotos), automatisches Aufladen aus lassen.
3. **API keys** → **Create new secret key** → Name `foto-apps` → Schlüssel kopieren (beginnt mit `sk-`).

### 2b. Cloudflare (kostenlos, vermittelt zwischen App und KI)
1. https://dash.cloudflare.com/sign-up → Konto anlegen.
2. Links **Workers & Pages** einmal öffnen (legt deine kostenlose workers.dev-Adresse an).
3. Rechts oben auf dein Profil → **My Profile → API Tokens → Create Token** → Vorlage **Edit Cloudflare Workers** → Weiter → Token erstellen → kopieren.
4. Die **Account ID** findest du auf der Startseite rechts (oder in der Adresszeile nach `dash.cloudflare.com/`).

---

## Schritt 3: Alles bei GitHub eintragen

1. https://github.com/nielspiter/Neue-App/settings/secrets/actions öffnen.
2. Für jede Zeile **New repository secret** → Name genau so schreiben → Wert einfügen → **Add secret**.

| Name | Wert |
|---|---|
| `APPLE_TEAM_ID` | Team-ID aus 1b |
| `ASC_KEY_ID` | Key-ID aus 1g |
| `ASC_ISSUER_ID` | Issuer-ID aus 1g |
| `ASC_KEY_P8` | gesamter Inhalt der .p8-Datei (mit Texteditor öffnen, alles kopieren, inklusive `-----BEGIN…` und `…END-----`) |
| `OPENAI_API_KEY` | Schlüssel aus 2a |
| `CLOUDFLARE_API_TOKEN` | Token aus 2b |
| `CLOUDFLARE_ACCOUNT_ID` | Account ID aus 2b |
| `APP_SHARED_SECRET` | ein beliebiges langes Passwort, das du dir ausdenkst (z. B. 30 zufällige Zeichen) |

Die Werte sind danach für niemanden mehr sichtbar, auch nicht im öffentlichen Repo.

---

## Schritt 4: Starten

1. https://github.com/nielspiter/Neue-App/actions/workflows/proxy.yml → **Run workflow** → grün abwarten (ca. 1 Minute).
2. https://github.com/nielspiter/Neue-App/actions/workflows/testflight.yml → **Run workflow** → App `GainPlate` → grün abwarten (ca. 10 Minuten).
3. Auf dem iPhone die App **TestFlight** aus dem App Store laden.
4. App Store Connect → deine App → **TestFlight** → **Interne Tests** → Gruppe anlegen → dich hinzufügen.
   Nach 5 bis 15 Minuten kommt eine E-Mail bzw. die App erscheint in TestFlight.

Im TestFlight-Build kannst du Käufe kostenlos testen (Apple-Testumgebung). Ohne fertige Abos gibt es auf der
Bezahlseite einen Knopf „Testzugang freischalten (nur TestFlight)“.

---

## Schritt 5: Datenschutzseiten veröffentlichen (für den App Store nötig)

1. In `docs/gainplate/privacy.html`, `docs/restlos/privacy.html` und `docs/wiederwert/privacy.html` die gelb markierten Stellen ersetzen
   (Name, Anschrift, E-Mail). Das kann ich für dich machen, wenn du mir die Angaben schickst.
2. https://github.com/nielspiter/Neue-App/settings/pages → Source **Deploy from a branch** →
   Branch `claude/project-thread-h8a36n` (später `main`), Ordner **/docs** → Save.
3. Nach ein paar Minuten sind die Seiten unter `https://nielspiter.github.io/Neue-App/gainplate/privacy.html` erreichbar.
