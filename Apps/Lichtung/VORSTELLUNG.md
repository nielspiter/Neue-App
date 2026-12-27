# FotoSaldo – Vorstellung

Stand 25.12.2026 · Fotos aufräumen auf dem iPhone, ehrlich und mit Begründung · App-Ordner `Apps/Lichtung` (interner Name)
Alle Entscheidungen mit Begründung und Alternativen: **[BEGRUENDUNG.md](BEGRUENDUNG.md)** · Entscheidungsweg mit Datum:
`koordination/entscheidungen/speicher.md` (Zweig `claude/project-thread-cznay1`).

Die Bilder zeigen noch die Gestaltung vom 18.12.2026; neue kommen vom nächsten Bau.

![Start](../../docs/screenshots/Lichtung-02-start.jpg) ![Abgelaufen](../../docs/screenshots/Lichtung-06-abgelaufen.jpg) ![Serie](../../docs/screenshots/Lichtung-04-serie.jpg)

## Was FotoSaldo macht (in 5 Sätzen)
1. FotoSaldo räumt die Fotos auf dem iPhone auf, für alle, deren Speicher voll ist oder die ihre Mediathek leid sind.
2. Es findet **abgelaufene Screenshots** (Bordkarte nach dem Flug, Konzertkarte nach dem Konzert, Abholcode nach der Frist) und sagt, warum sie weg können.
3. Bei Serien ähnlicher Fotos schlägt es das **beste Bild** vor und zeigt den Grund (am schärfsten, Augen offen); dazu Duplikate und große Videos.
4. Im **Durchgang** geht man einen Monat Foto für Foto durch: links weg, rechts behalten; gelöscht wird erst am Ende, gesammelt.
5. Danach steht da, **wie viele Bilder gelöscht sind** und wie viel Platz höchstens frei wird, sobald „Zuletzt gelöscht“ leer ist, samt dem Weg zum Zurückholen (bis zu 30 Tage). Fotos werden nicht hochgeladen, kein Konto.

## Die 3 stärksten Punkte gegenüber Cleanup (Marktführer)
1. **Grund statt Angst:** Jeder Vorschlag sagt, warum („Flug am 3.11., vorbei“, „am schärfsten“). Cleanup zeigt Prozent-Ringe und Warnungen.
2. **Abgelaufenes erkennen:** Bordkarten, Tickets, Paket- und Einmal-Codes mit vergangenem Datum findet keine der drei größten Apps.
3. **Fair bezahlt:** Durchsicht, Gründe und Größen immer gratis, 150 gelöschte Bilder im Monat gratis, dann 19,99 € im Jahr oder 2,99 € im Monat (Vorschlag).
   Kein Wochenabo, kein Bezahlblatt beim Start (bei Cleanup beklagen 30 % der Bewertungen die Probezeit-Falle).

## Was in der ersten Testversion drin ist
Stand der Technik am 18.12.2026: App gebaut, **35 Prüfungen bestanden** (CI-Lauf 50350338063); Archiv für TestFlight erstellt. Design-Blindprüfung Runde 2: 7/10 („leicht und hochwertig: ja“). Enthalten sind:
- Einstieg mit drei Beispielen und einer Frage, Erklärung zum Fotozugriff (voll oder nur ausgewählte Fotos)
- Start: große Zahl, darunter das **Strichband** (ein Strich je Bild: blau kann weg, schwarz bleibt, kurz und grau ist offen) und die eigenen Bilder, jeder Bereich so groß wie sein Speicherplatz
- Abgelaufen (Texterkennung auf dem iPhone in 8 Sprachen), Serien mit bestem Bild und Grund, Duplikate, große Videos (nichts vorausgewählt)
- Durchgang je Monat mit Vormerken und Rückgängig
- Löschen nur über die iOS-Rückfrage, danach „106 Bilder gelöscht“: Ihre Striche fallen aus dem Band, die besten Bilder bleiben zu sehen
- Ich: Gelöschtes je Monat, Gratis-Zähler, Sprache (8 + „Wie das iPhone“), Monats-Erinnerung, Abo verwalten; ehrliche Bezahlseite
- 8 Sprachen, Dunkelmodus, Beispieldaten für Bildschirmfotos

## Was noch nicht drin ist
- Videos verkleinern statt löschen (für Fassung 2 vorgemerkt)
- Einmalkauf statt Abo (der gemeinsame Kern kann das noch nicht)
- Astras Blindprüfung von Design und Symbol fehlt (kein Guthaben); entschieden hat Claude allein (Regel des Inhabers 17.12.)
- Die Testversion ist **noch nicht in TestFlight**, solange der App-Eintrag in App Store Connect fehlt (siehe unten).

## Was Sie tun müssen
Ausführlich mit Empfehlung: `koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt „speicher“ (Zweig `claude/project-thread-cznay1`).
Kurz: App-Eintrag „FotoSaldo“ in App Store Connect anlegen (ca. 3 Minuten, Bundle-ID `com.nielspiter.lichtung`), zwei Abos anlegen,
Markenprüfung, Anbieter-Angaben auf der Datenschutzseite. Einreichen bei Apple nur mit Ihrem Ja.
