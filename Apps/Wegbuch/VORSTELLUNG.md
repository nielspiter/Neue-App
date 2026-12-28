# Kilovia – Vorstellung

Stand 17.12.2026 · Fahrtenbuch fürs iPhone · App-Ordner `Apps/Wegbuch`
Alle Entscheidungen mit Begründung und Alternativen: **[BEGRUENDUNG.md](BEGRUENDUNG.md)**

![Eingang](entwuerfe/bilder/final/3-eingang.jpg) ![Fahrten](entwuerfe/bilder/final/4-fahrten.jpg) ![Bericht](entwuerfe/bilder/final/5-bericht.jpg)

## Was Kilovia macht (in 5 Sätzen)
1. Kilovia ist ein Fahrtenbuch auf dem iPhone, für Selbständige und Angestellte mit Firmen- oder Dienstwagen.
2. Jede Fahrt landet im **Eingang**, wird von selbst als geschäftlich, Arbeitsweg oder privat vorgeschlagen und ist mit einem Wisch eingeordnet, bevor die 7-Tage-Frist abläuft.
3. Fehlt eine Angabe fürs Finanzamt (z. B. der Geschäftspartner), zeigt die App das gelb an und lässt die Fahrt erst danach bestätigen.
4. Jede spätere Änderung bleibt sichtbar, auch in der App selbst, und wer ab und zu den Tachostand einträgt, sieht, ob Kilometer fehlen.
5. Am Monatsende teilen Sie mit drei Tipps ein PDF fürs Finanzamt oder eine Tabelle für die Steuerberatung – die Fahrten liegen auf dem iPhone, ohne Konto; für Adressen und Routen gehen nur Start und Ziel an Apples Kartendienst.

## Die 3 stärksten Punkte gegenüber Driversnote (Marktführer)
1. **Deutlich günstiger:** 44,99 € im Jahr statt 150 € (Driversnote im deutschen Store), und gespeicherte Fahrten bleiben auch ohne Abo lesbar und exportierbar.
2. **Kein Konto, Daten bleiben auf dem iPhone:** Driversnote verlangt ein Konto und speichert in seiner Cloud. Bei Kilovia gehen nur für Adressen Start und Ziel an Apples Kartendienst.
3. **Ehrlicher und schneller fürs Finanzamt:** Änderungen und Lücken sieht man in der App, nicht erst im PDF; eine Fahrt braucht einen Wisch statt 2–3 Tipps, der Monatsbericht 3 Tipps statt 6–8.

## Was in der ersten Testversion drin ist
Der letzte Prüflauf war grün (16.12.2026: App gebaut, 62 Prüfungen bestanden). Enthalten sind:
- Einstieg mit drei Fragen und erstem Fahrzeug (Kennzeichen, Tachostand, freiwillig Zuhause und Büro)
- Eingang mit Frist, Vorschlägen und „vollständige bestätigen“; Einordnen mit Pflichtangaben
- Fahrten als Kette mit Tachoständen, Lücken, Unterschieden zum Tacho und Änderungsverlauf; Fahrt aufteilen, zusammenführen, Rückfahrt anlegen, Fahrzeug wechseln
- Fahrt von Hand mit Routen-Kilometern (Apple Karten), Fahrt starten/beenden, Kilometerstand von Hand oder per Tacho-Foto (wird auf dem iPhone gelesen)
- Automatische Fahrterkennung im Abo (ab Werk aus)
- Bericht als PDF und Tabelle, je Monat, Jahr oder freier Zeitraum
- Erinnerungen: offene Frist, Tachostand am Monatsende, Monatsbericht
- Siri-Kurzbefehle, Datensicherung als Datei, 8 Sprachen mit Umschalter, Dunkelmodus, ehrliche Bezahlseite

## Was noch nicht drin ist
- Vergleich Fahrtenbuch gegen 1-%-Regel
- Regeln für Österreich, CarPlay
- Zurückspielen einer Sicherungsdatei
- Das Design hat die Blindprüfung nicht bestanden; es gilt nach der Regel „3 Runden, dann Platz 1“ (Einzelheiten in [BEGRUENDUNG.md](BEGRUENDUNG.md)). Astras Prüfung fehlt noch (kein Guthaben).
- Die Testversion ist **noch nicht hochgeladen**: Dafür fehlt der Eintrag in App Store Connect (siehe unten).

## Was Sie tun müssen
Ausführlich mit Empfehlung: [FUER_NIELS_AM_ENDE.md](https://github.com/nielspiter/Neue-App/blob/claude/project-thread-cznay1/koordination/FUER_NIELS_AM_ENDE.md)
(Zweig `claude/project-thread-cznay1`, Datei `koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt „fahrtenbuch“).

1. **App in App Store Connect anlegen** (ca. 3 Minuten): Name „Kilovia – Fahrtenbuch“, Bundle-ID `com.nielspiter.wegbuch`, SKU `wegbuch`. Erst dann kann die Testversion hochgeladen werden; das macht danach der Chat selbst.
2. **Zwei Abos anlegen:** Jahr 44,99 € (`wegbuch.premium.yearly`), Monat 5,99 € (`wegbuch.premium.monthly`), je 7 Tage gratis. Das ist ein Vorschlag, die Preise entscheiden Sie.
3. **Steuerberater:** Die Annahmen zum Finanzamt (Frist 7 Tage, Pflichtangaben, Tachostände) einmal prüfen lassen, ca. 1 Stunde. Bis dahin steht nirgends „vom Finanzamt anerkannt“.
4. **Marke:** „Kilovia“ im Markenregister (Deutschland, EU, USA) und als Internet-Adresse prüfen lassen, vor der Einreichung.
5. **Impressum:** Name, Anschrift und E-Mail des Anbieters auf der Datenschutz- und Hilfeseite eintragen.
6. Danach, nach dem Test und Ihrem Ja: Einreichen zur App-Store-Prüfung.
