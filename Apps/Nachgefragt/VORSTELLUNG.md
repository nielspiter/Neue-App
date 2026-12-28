# Klarilo – Vorstellung (Ordner Nachgefragt, Projekt „kichat“)

Stand 18.12.2026 · Testversion: fertig gebaut, Upload wartet auf den App-Eintrag bei Apple (siehe unten) · Begründung je Bildschirm mit Alternativen: `BEGRUENDUNG.md` ·
Entscheidungsweg: `koordination/entscheidungen/kichat.md` (Zweig `claude/project-thread-cznay1`).

## Was die App kann
- **Frage sprechen, Foto zeigen oder schreiben** – ein großer runder Knopf „Sprechen“, ohne Konto, ohne Anmeldung.
- **Antwort als Zettel:** kurze Überschrift in eigenen Worten, höchstens fünf Sätze, nummerierte Schritte; wird automatisch vorgelesen
  (abschaltbar, Tempo einstellbar). Knöpfe „Nochmal einfacher“ und „Ausführlicher“.
- **Betrugs-Check:** verdächtige SMS, Mail oder Anruf zeigen → „Vorsicht“, „Unklar“ oder „Kein klares Zeichen gefunden“, bei Verdacht mit bis zu drei Gründen und was jetzt zu tun ist.
- **Vertrauensperson:** eine Antwort mit einem Tipp an Tochter oder Sohn schicken („Frag lieber nochmal nach“).
- **Meine Zettel:** alle früheren Antworten auf dem iPhone, mit Suche (auch per Sprechen) und Filter „Nur Prüfungen“; „Alles löschen“.
- **Ehrliche Grenzen:** „kann sich irren“ ist sichtbar; bei Gesundheit, Geld und Recht nennt die App, wen man fragen kann, statt selbst Rat zu geben.
- **Große Schrift ab Werk**, Sie-Form, keine Fachwörter, Knöpfe immer mit Wort.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit Sprachwahl im Profil; die Antwort kommt in der gewählten Sprache.
- **Datenschutz:** Die Stimme wird auf dem iPhone in Text umgewandelt. Nur der Text der Frage und gezeigte Fotos gehen über unseren Vermittler
  (speichert nichts) an den KI-Dienst. Zettel und Einstellungen bleiben auf dem iPhone.

## Wichtigste Entscheidungen (alle umkehrbar, Alternativen in `BEGRUENDUNG.md`)
| Thema | Entscheidung | Grund in einem Satz |
|---|---|---|
| Vorbild | ChatGPT nur als Maßstab, eigene Nische „Menschen ab 60“ | „Noch ein Chat“ würde Apple ablehnen (Regel 4.3); Ältere sind bei ChatGPT überfordert |
| Markenzeichen | Betrugs-Check und Antwort-Zettel | gibt es so bei keinem großen Anbieter, und genau davor haben Ältere und Angehörige Angst |
| Name | Klarilo | in allen 8 Sprachen sprechbar, klingt nach „klar“, bei der Suche nichts Gleichnamiges gefunden |
| Aussehen | „Smaragd leicht“: Weiß, feine Flächen, ein grüner Akzent nur auf Knöpfen | Ihr Projektstandard Design vom 14.12.; Blindtest Platz 1 von 3 |
| Preis | 3 Fragen täglich gratis, dann 4,99 €/Monat oder 39,99 €/Jahr | deutlich günstiger als ChatGPT Plus, ehrlich, kein Wochenabo |

## Testversion
Stand 18.12. 11:15: Prüflauf 50254179771 grün (Bau + Tests), TestFlight-Lauf 50254475336 hat das Archiv gebaut; der Upload scheiterte mit
„Error Downloading App Information“ – der App-Eintrag fehlt noch. Bildschirmfotos: `docs/screenshots/Nachgefragt-*.jpg`.
Upload über GitHub → Actions → „TestFlight“ mit App „Nachgefragt“ (Zweig `claude/kichat-leitbild`). Für eine ganz neue App muss die App einmal in
App Store Connect angelegt sein (Bundle-ID `com.nielspiter.nachgefragt`, Name „Klarilo“) – sonst bricht der Upload mit „Error Downloading App Information“ ab.
Das steht in `koordination/FUER_NIELS_AM_ENDE.md`.

## Was noch bei Ihnen liegt (`koordination/FUER_NIELS_AM_ENDE.md`)
App in App Store Connect anlegen (falls der Upload daran scheitert), Markenprüfung „Klarilo“, Abo-Preise bestätigen, Verantwortlicher und E-Mail
für Datenschutz- und Hilfeseite, Muttersprachler-Prüfung der Store-Texte, Einreichen bei Apple.
