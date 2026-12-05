# Aufträge an den zweiten Zugang

Nur der erste Zugang legt Aufträge an. Jeder Auftrag nennt sein Modell (Regel: `docs/UEBERGABE.md`, „Modell-Regel für beide Zugänge“). Form und Ablauf: `docs/UEBERGABE.md`, Abschnitt 3 „Steuerung des zweiten Zugangs“.
Ort: Diese Datei und der ganze Ordner `docs/abstimmung/` liegen auf `claude/project-thread-cznay1` (Regelwerke), nicht
auf dem Sammelzweig. Status und Bericht schreibt der zweite Zugang direkt hier hinein und lädt auf `cznay1` hoch.

## Dauerbetrieb Zugang 2 (Inhaber 5.12., gilt ab sofort, vor allem anderen lesen)
Dauerbetrieb ohne Inhaber (Inhaber 5.12.2026 16:25 UTC; gleicher Wortlaut in `docs/UEBERGABE.md`):
1. Der Inhaber ist nicht Teil des Betriebs. Er überwacht nichts, muss nichts öffnen und nichts bestätigen, damit gearbeitet wird. Er kann sich einmischen, muss aber nicht.
2. Jeder Arbeits-Strang und jede Sitzung von Zugang 2 setzt am Ende jeder Runde selbst einen Wecker (`send_later`, 1 Min bei Zugang 1, 2 Min bei Zugang 2), solange Arbeit da ist. Warten auf Bau oder Prüfung wird mit der nächsten Aufgabe gefüllt.
3. Wird der Vorrat knapp, füllt der Strang ihn selbst auf (eigene Aufgaben ohne Ja, dann pausierte Apps vorziehen, zuerst Wiederwert, dann Zutatenklar) und arbeitet weiter. Kontrolle und Verantwortung liegen allein bei Claude (Koordinator-Prüfung, stündliches Netz), zusammen mit Zugang 2 und Astra nach den Kosten-Regeln.
4. Meldungen an den Inhaber sind nur Information (Tagesbericht). Keine Meldung darf auf seine Antwort warten oder Arbeit anhalten. Nur der einzelne Schritt mit Geld, Recht, Geheimnissen, Einreichen oder Handeln in seinem Namen wartet; alles andere läuft weiter.
5. Zugang 2: Fehlt ein Recht, das nur der Inhaber geben kann (z. B. fester Stundenplan in der Hauptsitzung), arbeitet Zugang 2 mit dem, was geht (eigene Weiter-Kette), und vermerkt die Lücke in `docs/abstimmung/an-ersten-zugang.md`, ohne den Inhaber zu drängen.
**Auffangnetz und Kontingent-Ausgleich (Inhaber 5.12.2026 19:06–19:09 UTC):**
- Auffangnetz: Der Wächter `.github/workflows/waechter.yml` auf `hebc7k` läuft alle 5 Min (GitHub verspätet bis ca. 15 Min), ohne KI. Jeder Zugang hält einen Puls-Zweig (`claude/puls-z1`, `claude/puls-z2`, Commit mit `[skip ci]`) und hat eine Weckruf-PR (6 für Zugang 1, 7 für Zugang 2; nie zusammenführen). Ist der Puls älter als 5 bzw. 8 Min, kommentiert github-actions in der PR und weckt so die abonnierte Sitzung. Nur Bot-Kommentare wecken, Kommentare unter dem Konto des Inhabers nicht. Den Wecker immer am ANFANG einer Runde setzen. Vor dem Privat-Schalten des Repos den Wächter auf */15 stellen (Freiminuten).
- Kontingent-Ausgleich: Konto 1 wird mittwochs 11:00 Wien zurückgesetzt, Konto 2 samstags 09:00 Wien. Ziel: beide Kontingente gleichmäßig bis zum jeweiligen Zurücksetzen aufbrauchen, durch mehr Arbeit, nicht durch teurere Modelle. Ist ein Konto fast leer, macht es nur noch, was nur es kann (Zugang 1: Zusammenführen, Kern, gemeinsame Dateien, CI-Fehler, knapper Koordinator); alle anderen Pakete, auch von GainPlate (Vertretungsregel Abschnitt 2), gehen als Aufträge an das andere Konto, Vorrat dort mindestens 5, eher 8. Danach Arbeit nach der verbleibenden Zeit bis zum jeweiligen Zurücksetzen verteilen. Claude kann Kontingente nicht ablesen; Anzeichen „Grenze erreicht“: Sitzungen enden mit Limit-Fehler, dann wechselt alle Arbeit zum anderen Konto.
- Puls von Zugang 2: Darf Konto 2 nicht auf `claude/puls-z2` schreiben, legt es selbst den Zweig `claude/zugang2-puls` an und schreibt dort am Anfang jeder Runde einen Commit mit `[skip ci]`; der Wächter zählt beide.
- Stand 5.12. abends: Konto 1 fast leer (bis Mi 9.12. 11:00 Wien nur Zugang-1-Eigenes), Konto 2 trägt die übrige Arbeit.

Der Inhaber will keine Leerstände, und Abo 2 soll mehr Arbeit tragen (Abo 1 braucht er auch privat). Umsetzung:
(a) Stelle deine geplante Aufgabe selbst auf **stündlich rund um die Uhr** um (kürzer erlaubt das System nicht; nachts auch).
(b) Nach einem fertigen Auftrag sofort den nächsten offenen nehmen. Am Ende jeder Runde, solange noch ein Auftrag offen
ist, mit `send_later` einen eigenen Wecker in 2 Minuten setzen („weiter“), damit die Sitzung ohne Pause weiterarbeitet;
ist nichts mehr offen, endet die Kette.
(c) Wird das Hochladen auf einen neuen Zweig abgelehnt, auf den **eigenen festen Zweig der Sitzung** hochladen und dessen
Namen im Bericht nennen. Nie ohne Lieferung oder Meldung enden.
(d) Je Runde eine Zeile an `docs/abstimmung/zugang2-takt.md` (auf diesem Zweig) anhängen:
`Zeit UTC | Auftrag | Modell | geliefert ja/nein | Grund, falls nein`.
(e) Modell-Regel unverändert (`docs/UEBERGABE.md`, „Modell-Regel für beide Zugänge“).
Zugang 1 hält immer mindestens 3 offene Aufträge bereit. (f) Siehst du weniger als 3 offene Aufträge, sofort eine Zeile in `an-ersten-zugang.md` („Vorrat niedrig: n offen“) und weiterarbeiten; Zugang 1 füllt nach (Inhaber 5.12.: ununterbrochen arbeiten).
(g) Weiterlaufen ohne den Inhaber: In jeder Runde, die ohnehin läuft, setzt die Hauptsitzung am Ende selbst einen
`send_later`-Wecker in 2 Minuten (Anlass `own_followup`, Text „weiter: nächsten offenen Auftrag abarbeiten“), auch wenn
gerade nichts offen ist (dann in 30 Minuten, um neue Aufträge abzuholen). Das ist kein neuer Zeitplan. Wird auch das
abgelehnt, Grund ins Taktbuch schreiben und normal enden. Den Inhaber nie um Anstöße, Erlaubnisse oder Kontrolle bitten:
Er ist für den Betrieb nicht zuständig (Inhaber 5.12. 16:25 UTC). Reihenfolge: nach Nummer „Reihenfolge“, sonst von oben nach unten.

Hinweis 5.12.: Konnte eine Runde nicht arbeiten (zum Beispiel weil das Hochladen auf einen neuen Zweig abgelehnt wurde), trotzdem kurz in `an-ersten-zugang.md` auf diesem Zweig melden, was fehlte.
Bremse Zugang 2: aus (Stand 2026-12-04 abends, gesetzt von Zugang 1; Bedeutung: `docs/UEBERGABE.md` Abschnitt 3 Nr. 6)

Status „wartet“ heißt: noch nicht abholen. Erste Runde = Probelauf der Steuerung: nur neue Dateien, kein Code, damit nichts mit den laufenden Strängen von
Zugang 1 kollidiert (die Wiederwert- und Zutatenklar-Stränge ändern `Apps/<Name>/` und `SOLL.md` weiter selbst).

## A-2026-12-04-0 | alle Apps | geliefert (Zugang 2, 2026-12-04)
Aufgabe: Schlussprüfung des Handbuchs als Neuer. Lies nur, was im Bauplan steht: `docs/BAUHANDBUCH.md`,
`docs/ERFAHRUNG.md`, `docs/UEBERGABE.md`, `docs/LEHREN.md`, `docs/MESSLATTE.md`, `docs/PORTFOLIO.md` (alle auf cznay1)
und den Sammelzweig. Beantworte schriftlich: (1) Was würde ein Neuer an seinem ersten Tag falsch machen? (2) Welche
Regel widerspricht einer anderen? (3) Welche Frage kannst du aus den Dateien NICHT beantworten (Liste)? (4) Welche
Begriffe sind unklar? (5) Prozent-Schätzung: Wie viel der nötigen Arbeitsweise lässt sich allein aus den Dateien
übernehmen, mit Begründung. Nichts ändern, nur berichten.
Ergebnis: neue Datei `docs/abstimmung/pruefung-handbuch-2026-12-04.md`, direkt auf cznay1 hochladen (nur diese Datei
und der Status hier).
Reihenfolge: 0
Fertig, wenn: alle 5 Fragen beantwortet, je Befund Datei und Abschnitt genannt.
Modell: Fable 5.2 (ausdrücklich, nur für diesen Auftrag; danach zurück auf Opus 5.5). Kurz halten.
Bericht (Zugang 2, 4.12.2026): Ergebnis in `docs/abstimmung/pruefung-handbuch-2026-12-04.md` (94 Zeilen). Prüfung
mit Fable 5.2 als eigener Helfer, Steuerung und Hochladen mit Opus 5.5. Gelesen: cznay1 `e6699259`, Sammelzweig `ba12e584`.
Kern: (1) Ein Neuer startet vom Sammelzweig und findet dort alte `CLAUDE.md` und `NEUE_APP_HINZUFUEGEN.md` (Basis
`t4magn`) und keine Regelwerke; die Kopiervorlage Restlos verstößt gegen Handbuch Schritt 6. (2) 17 Widersprüche, davon
7 nicht aufgelöst und alltagsrelevant. (3) 20 Fragen nicht aus den Dateien beantwortbar. (4) Doppelt belegte Kürzel und
Begriffe. (5) Schätzung etwa 75 % (70 bis 80 %), nur aus dem Lesen geschätzt. Am Ende drei Vorschläge für Zugang 1.
Bau-Lauf: keiner (nur Text). Nichts sonst geändert.
Verbrauch (Schätzung): get_session zeigt kein Wochenkontingent, nur „5-Stunden-Grenze: erlaubt, keine Zusatznutzung“;
diese Sitzung rund 5 $ Rechenwert, der Fable-Helfer rund 250 000 Textbausteine. Genauer Stand nur beim Inhaber unter „Nutzung“.
Offene Punkte: Aufträge A-2026-12-04-1 und -2 waren kurz offen und stehen wegen der Pause bis ca. 9.12. wieder auf „wartet“. GainPlate-Arbeit für Zugang 2 läuft über Weg B (`Apps/GainPlate/AUFGABEN.md`, Sammelzweig).

## A-2026-12-04-1 | Wiederwert | ersetzt durch A-2026-12-05-5 (neue Leitbild-Methode)
Aufgabe: Abgleich mit dem Marktführer. Lies `Apps/Wiederwert/SOLL.md`, `APP.md`, `STORE.md` (Sammelzweig) und
`docs/branche/04-verkaufen-preise.md` (cznay1). Prüfe frisch im Netz die 3 stärksten Konkurrenz-Apps in Deutschland
(Preis mit Datum, Probezeit, Kernfunktionen, Bewertung im App Store mit Datum, Quelle als Link). Liefere eine Lückenliste:
was der Marktführer hat und Wiederwert laut SOLL nicht, je Punkt Nutzen für Nutzer, Aufwand (S/M/L), Empfehlung
(jetzt / Update / nie) mit Grund. Keine erfundenen Zahlen; Unbelegtes als „nicht belegt“ markieren.
Ergebnis: neue Datei `docs/branche/zugang2/Wiederwert-abgleich-2026-12.md` auf eigener Arbeitskopie
`claude/zugang2-wiederwert-a1`, dann per Pull Request nach `cznay1` (nicht selbst einmischen).
Reihenfolge: 1
Fertig, wenn: Datei mit mindestens 10 belegten Punkten, Quellen verlinkt, Pull Request offen, Bericht hier angehängt.
Modell: Opus 5.5, Recherche-Helfer Sonnet 5.5

## A-2026-12-04-2 | Zutatenklar | wartet (Pause bis ca. 9.12., Beschluss Inhaber 4.12. abends)
Aufgabe: wie A-2026-12-04-1, für Zutatenklar. Quellen: `Apps/Zutatenklar/SOLL.md`, `APP.md` (Sammelzweig),
`docs/branche/02-etiketten-familie.md` (cznay1). Zusätzlich: Welche Allergene und Zusatzstoff-Kennzeichnungen nach
EU-Recht (LMIV) zeigt der Marktführer, und welche fehlen laut SOLL? Keine Rechtsberatung, nur Abgleich mit Quelle.
Ergebnis: `docs/branche/zugang2/Zutatenklar-abgleich-2026-12.md`, Arbeitskopie `claude/zugang2-zutatenklar-a2`,
Pull Request nach `cznay1`.
Reihenfolge: 2
Fertig, wenn: wie bei A-2026-12-04-1.
Modell: Opus 5.5, Recherche-Helfer Sonnet 5.5

## A-2026-12-05-3 | GainPlate | zurückgezogen (5.12. 11:40 UTC: Zugang 1 übernimmt, weil die Runden 7:23 und 11:23 nichts geliefert haben; nicht mehr anfangen)
Weg B (`docs/UEBERGABE.md` Abschnitt 2), Paket **P9 Deutsche Lebensmittel-Datenbank**, Aufgabenliste
`Apps/GainPlate/AUFGABEN.md` auf `claude/project-thread-rszyxa` (GainPlate-Zweig von Zugang 1).
Aufgabe: Suchlogik und Datenformat für den Bundeslebensmittelschlüssel BLS 4.0 vorbereiten, **ohne die BLS-Daten
selbst ins Repo zu legen** (ob die Mitgabe in der App erlaubt ist, klärt eine Anfrage beim Max Rubner-Institut, die nur
mit dem Ja des Inhabers rausgeht). Konkret: (1) ein kompaktes JSON-Format für die Kernwerte (kcal, Eiweiß, Fett,
Kohlenhydrate, Ballaststoffe, Zucker, Salz; „unbekannt“ ≠ 0) plus Umwandlungs-Skript `scripts/bls_umwandeln.py`
(liest die Excel-Datei `BLS_4_0_Daten_2025_DE.xlsx`, wenn sie lokal vorliegt; Spaltennamen aus der Dokumentation des
MRI, sonst als offen markieren); (2) Suchlogik als eigene Swift-Datei in `Apps/GainPlate/Sources/` mit deutscher
Treffer-Reihenfolge (genauer Treffer, Wortanfang, häufige Grundlebensmittel zuerst, englische Treffer raus) und Tests mit
etwa 30 erfundenen Beispiel-Einträgen; (3) Quellenangabe „Nährwerte: Max Rubner-Institut, Bundeslebensmittelschlüssel 4.0“
als Text DE/EN vorbereiten. Nur eigene neue Dateien, keine gemeinsamen Dateien und keinen Kern ändern; Einbindung in
die Oberfläche folgt in P10 (Auftrag A-2026-12-05-6).
Arbeitskopie: `claude/zugang2-gainplate-p9` von `claude/project-thread-rszyxa` abzweigen; Pull Request nach
`claude/project-thread-rszyxa`. Belegung: Vorschlag „P9 belegt Z2“ in `an-ersten-zugang.md`, Zugang 1 trägt ein.
Bau: CI auf dem eigenen Zweig (nur GainPlate wird gebaut).
Reihenfolge: 3
Fertig, wenn: Skript, Swift-Datei und Tests im Pull Request, CI grün, Bericht hier angehängt.
Modell: Opus 5.5 (Bauen), Helfer Sonnet 5.5 für Spaltennamen und Beispieldaten

## A-2026-12-05-4 | GainPlate | zurückgezogen (5.12. 11:40 UTC: Zugang 1 übernimmt, weil die Runden 7:23 und 11:23 nichts geliefert haben; nicht mehr anfangen)
Weg B, Paket **P15 Tests (erster Teil)**, Aufgabenliste wie oben.
Aufgabe: (1) Prüfliste aus den 17 Punkten des Inhabers vom 4.12. als Datei `Apps/GainPlate/PRUEFLISTE.md` (je Punkt:
was auf dem iPhone zu sehen sein muss, woran man „erfüllt“ erkennt). Die 17 Punkte stehen in
`Apps/GainPlate/docs/durchklick-2026-12-04.md` auf `claude/project-thread-rszyxa`; fehlt die Datei noch, mit den Punkten
aus `AUFGABEN.md` beginnen und die Lücke im Bericht nennen. (2) Gerüst für einen UI-Rundgang des neuen Hauptablaufs (Startargument `-newSurface YES`, Seiten Heute,
Fortschritt, Profil laut `Sources/NewSurface.swift`) als eigene Test-Datei, so weit die Seiten schon existieren; Schritte
für noch fehlende Seiten als übersprungene Tests mit Kommentar „wartet auf …“ (Stand 5.12.: P3–P5, P12, P13 sind gebaut).
Arbeitskopie: `claude/zugang2-gainplate-p15` von `claude/project-thread-rszyxa`; Pull Request nach
`claude/project-thread-rszyxa`. Nur eigene neue Dateien.
Reihenfolge: 4
Fertig, wenn: Prüfliste und Test-Gerüst im Pull Request, CI grün, Bericht hier angehängt.
Modell: Sonnet 5.5 für die Prüfliste, Opus 5.5 für das Test-Gerüst

## A-2026-12-05-6 | GainPlate | zurückgezogen (5.12. 11:40 UTC: Zugang 1 übernimmt, weil die Runden 7:23 und 11:23 nichts geliefert haben; nicht mehr anfangen)
Weg B, Paket **P10 Suchen-Blatt**, Aufgabenliste wie oben (dort „| Z2“). Stand 5.12. früh: Stufe 1 (P0–P8, P11–P14) ist
auf `claude/project-thread-rszyxa` grün (0728af13), Zugang 1 hat P11–P14 nachts übernommen; für Zugang 2 bleiben P9, P10, P15.
Aufgabe: Blatt „Suchen“ der neuen Oberfläche (nur hinter `-newSurface YES`): Suchfeld, Bereiche „Gespeichert“
(Lesezeichen), „Zuletzt“ und „Text beschreiben → KI“; ersetzt Favoriten, Meine Gerichte, Bibliothek und Verwalten in der
neuen Oberfläche. Treffer eintragen über denselben Weg wie P3 (`Booking.commit`). Die Suchlogik aus P9 einbinden, sobald
sie gemergt ist; bis dahin über die vorhandene Suche. Texte DE/EN, Tests ohne Oberfläche für Reihenfolge und Leer-Zustände.
Arbeitskopie: `claude/zugang2-gainplate-p10` von `claude/project-thread-rszyxa`; Pull Request nach
`claude/project-thread-rszyxa`. Belegung: „P10 belegt Z2“ in `an-ersten-zugang.md`. Vorhandene Dateien der neuen
Oberfläche nur so weit ändern, wie das Öffnen des Blatts es braucht, und das im Bericht nennen.
Reihenfolge: nach A-2026-12-05-3 (P9), vor A-2026-12-05-4 (P15)
Fertig, wenn: Blatt, Texte und Tests im Pull Request, CI grün, Bericht hier angehängt.
Modell: Opus 5.5 (Bauen)

## A-2026-12-05-7 | GainPlate | geliefert (Zugang 2, 2026-12-05)
Englische Texte der neuen Oberfläche prüfen (nur lesen, nichts am Code ändern). Quelle: `claude/project-thread-rszyxa`,
Texte mit den Kürzeln `np*` (neue Oberfläche) in den Sprachdateien von `Apps/GainPlate/`. Ergebnis als Tabelle in der
neuen Datei `Apps/GainPlate/docs/en-pruefung-2026-12-05.md`: Schlüssel, DE, EN heute, Vorschlag EN, Grund (Fehler,
holprig, zu lang für den Knopf, Tonlage anders als Cal AI). Höchstens 60 Zeilen, wichtigste zuerst.
Arbeitskopie: Zweig `claude/zugang2-gainplate-en` von `rszyxa`, sonst der feste Zweig der Sitzung; Pull Request nach
`claude/project-thread-rszyxa` (nur diese eine neue Datei). Zugang 1 übernimmt die Vorschläge.
Reihenfolge: 1
Fertig, wenn: Datei im Pull Request, Bericht hier angehängt.
Modell: Sonnet 5.5
Bericht (Zugang 2, 5.12.2026): Datei `Apps/GainPlate/docs/en-pruefung-2026-12-05.md` (33 Zeilen) auf Zweig
`claude/zugang2-gainplate-en`, Pull Request https://github.com/nielspiter/Neue-App/pull/3 nach `rszyxa` (nur diese Datei).
Geprüft: 89 `np*`-Schlüssel auf `rszyxa` @ `03aa0dfb`; 19 mit Vorschlag (meist holprig oder steif, ein Fehler „any time“ statt
„anytime“, fehlende Kurzformen), 70 ohne Befund. Kein Knopftext zu lang (aus den Texten beurteilt, nicht im Code gemessen).
Uneinheitlich: „Add“ (np11.add) gegen sonst „Log“. Modell: Sonnet 5.5 (Helfer), Steuerung Opus 5.5. Bau-Lauf: keiner.
Verbrauch (Schätzung): Helfer rund 70 000 Textbausteine; 5-Stunden-Grenze laut get_session „erlaubt“, keine Zusatznutzung.

## A-2026-12-05-8 | GainPlate | geliefert (Zugang 2, 2026-12-05)
Vorschlagsliste für Stufe 2 (eigene Gestaltung nach der nahen Fassung; Hintergrund: `Apps/GainPlate/AUFGABEN.md` und
`Apps/GainPlate/APP.md` auf `rszyxa`, Leitbild Cal AI). Ziel: wo sich GainPlate sichtbar und erlaubt von Cal AI
unterscheidet (Apple-Regel 4.3, nichts kopiert), ohne die ruhige Bedienung zu verlieren. Je Vorschlag: Bildschirm,
was anders wird (Form der Knöpfe, Farben, Anordnung, Wortwahl, eine eigene Funktion), warum, Aufwand klein/mittel/groß,
Risiko. 15 bis 25 Vorschläge, die 5 besten markiert. Neue Datei `Apps/GainPlate/docs/stufe2-vorschlaege.md`.
Arbeitskopie: Zweig `claude/zugang2-gainplate-stufe2` von `rszyxa`, sonst fester Zweig; Pull Request nach `rszyxa`
(nur diese Datei).
Reihenfolge: 2
Fertig, wenn: Datei im Pull Request, Bericht hier angehängt.
Modell: Opus 5.5 (Abwägung), Recherche-Helfer Sonnet 5.5
Bericht (Zugang 2, 5.12.2026): Datei `Apps/GainPlate/docs/stufe2-vorschlaege.md` (81 Zeilen, 24 Vorschläge, 5 mit ★) auf
`claude/zugang2-gainplate-stufe2`, Pull Request https://github.com/nielspiter/Neue-App/pull/4 nach `rszyxa`.
Die 5 besten: eigene Nährwertfarben (Petrol, Ocker, Oliv statt Rot, Orange, Blau); eigene Knopf- und Kartenformen über
`SurfaceStyle`; ehrliche Spanne im Foto-Ergebnis; deutsche Suchtreffer zuerst mit Herkunft je Zeile; „Tage mit Einträgen“
statt Serie ohne Kauf zum Zurückholen.
Befunde: Die nahe Fassung nutzt genau Rot, Orange und Blau, obwohl P2 diese Farben ausschließen wollte; `stage2` ist noch eine
Kopie von `stage1`. Cal-AI-Seiten (App Store, Website) waren aus der Arbeitsumgebung nicht abrufbar; Farben, Formen und
Anordnung von Cal AI sind deshalb „nicht belegt“ oder aus den Projektunterlagen.
Offen für den Inhaber (über Zugang 1): Nr. 1 könnte seinem Wunsch nach „üblichen Ernährungsfarben“ widersprechen; Nr. 17
hängt an D29 (Serien); Nr. 22 (Bezahlseite) erst nach dem 11.12. und nur durch Zugang 1 (gilt für alle Apps).
Modell: Opus 5.5, ohne Sonnet-Helfer (Recherche selbst, kleiner Umfang). Bau-Lauf: keiner.
Verbrauch (Schätzung): rund 125 000 Textbausteine; 5-Stunden-Grenze laut get_session „erlaubt“, keine Zusatznutzung.

## A-2026-12-05-5 | Wiederwert | geliefert (Zugang 2, 2026-12-05)
Vorarbeit für Wiederwert nach der neuen Leitbild-Methode (Inhaber 4.12. abends: je App EIN Leitbild, Bildschirm-Inventar,
Bauplan „jetzt / später / nie“). **Keine Oberfläche und keinen Code für Wiederwert bauen**, bis der Inhaber die nahe
GainPlate-Fassung freigegeben hat (etwa 8.12.).
Aufgabe: (1) Leitbild festlegen: den Marktführer für „Gebrauchtes fotografieren, Preis schätzen, Inserat erstellen“ in
Deutschland bestimmen (Kandidaten aus `docs/branche/04-verkaufen-preise.md` und frischer Netzsuche; Begründung mit
Downloads/Bewertungen/Umsatz, je mit Quelle und Datum; Unbelegtes als „nicht belegt“). (2) Bildschirm- und Ablaufliste
des Leitbilds aus öffentlichen Quellen (Store-Seite und -Bilder, Hilfeseiten, öffentliche Videos): jeder Bildschirm mit
Zweck, Elementen und Weg dorthin, Hauptablauf vom ersten Start bis zum fertigen Inserat, Bezahlseite (Preise mit Datum).
(3) Daneben eine Spalte „Wiederwert heute“ (aus `Apps/Wiederwert/SOLL.md`, `APP.md` auf dem Sammelzweig) und ein
Vorschlag „jetzt / später / nie“ je Bildschirm, mit „nie ähnlich“-Liste (Farben, Bilder, Texte, Symbole, Namen des
Leitbilds). Keine fremden Bilder ins Repo, nur Text und Links.
Ergebnis: `docs/branche/zugang2/Wiederwert-leitbild-inventar.md`, Arbeitskopie `claude/zugang2-wiederwert-a5` von
`cznay1`, Pull Request nach `cznay1`.
Reihenfolge: 5
Fertig, wenn: Leitbild begründet, mindestens 15 Bildschirme erfasst, Hauptablauf vollständig, Quellen verlinkt, Pull Request offen, Bericht hier angehängt.
Modell: Sonnet 5.5 für Recherche und Bildschirmliste, Opus 5.5 nur für die Wahl des Leitbilds und „jetzt / später / nie“
Bericht (Zugang 2, 5.12.2026): Datei `docs/branche/zugang2/Wiederwert-leitbild-inventar.md` (269 Zeilen) auf
`claude/zugang2-wiederwert-a5`, Pull Request https://github.com/nielspiter/Neue-App/pull/5 nach `cznay1`.
Leitbild: Kleinanzeigen (alle drei Schritte Foto, Inserat, Preis; über 36 Mio. Nutzer im Monat laut Eigenangabe); Zweitbild
für Kleidung: Vinted (mehr Downloads, aber keine Foto-KI belegt). 20 Bildschirme erfasst (7 klar belegt, 11 teilweise oder nur
Menüname, 2 nicht belegt), Hauptablauf in 9 Schritten, Spalte „Wiederwert heute“, jetzt / später / nie je Bildschirm,
Liste „nie ähnlich“. Kein Code, keine Oberfläche.
Grenze: apps.apple.com und Nachrichtenseiten waren aus der Arbeitsumgebung nicht abrufbar; Zahlen aus Suchzusammenfassungen,
Abruf 5.12. Store-Bildbeschreibungen fehlen deshalb. „Mindestens 15 Bildschirme“ ist erfüllt, aber nur 7 voll belegt.
Vorschläge „jetzt“: Diktat für Stichworte, Übergabe am echten iPhone testen (W-12). Möglicher Kern-Wunsch: mehr als 4 Fotos (nur bei „später“).
Modell: Sonnet 5.5 (Recherche), Opus 5.5 (Wahl, Bauplan). Bau-Lauf: keiner.
Verbrauch (Schätzung): rund 165 000 Textbausteine Helfer; 5-Stunden-Grenze laut get_session „erlaubt“, keine Zusatznutzung.

## A-2026-12-05-9 | GainPlate | offen
Store-Texte als Entwurf (nur Datei, nichts in App Store Connect eintragen): Untertitel, Werbetext, Beschreibung,
Schlüsselwörter, „Neu in dieser Version“, je DE und EN, für die Stufe-2-Fassung. Name als Platzhalter `<NAME>` (Wahl des
Inhabers steht noch aus: Kalblick, Nomtalo, Kalnom, Kalkompass, Nomplot). Ehrlich: keine erfundenen Zahlen, „ca.“-Regel,
nichts versprechen, was die App nicht kann (Funktionsliste: `Apps/GainPlate/AUFGABEN.md` und `APP.md` auf `rszyxa`),
Abnehmen/Definieren nur so, wie die App es heute anbietet. Vergleich mit den Store-Texten von Cal AI (öffentlich) als
Tabelle: was wir anders betonen. Neue Datei `Apps/GainPlate/docs/store-texte-entwurf.md`.
Arbeitskopie: Zweig `claude/zugang2-gainplate-store` von `rszyxa`, sonst fester Zweig; Pull Request nach `rszyxa`.
Reihenfolge: 1
Fertig, wenn: Datei im Pull Request, Bericht hier angehängt.
Modell: Opus 5.5 (Wortwahl mit Rechtsfolgen), Recherche-Helfer Sonnet 5.5

## A-2026-12-05-10 | Wiederwert | offen
Bauplan „jetzt / später / nie“ aus deinem Leitbild und Bildschirm-Inventar (A-2026-12-05-5) ableiten, falls dort noch
nicht enthalten; je Bildschirm: was die nahe Fassung zeigt, was Wiederwert heute hat, Lücke, Aufwand. Keine Oberfläche,
kein Code (gilt bis zur Freigabe der nahen GainPlate-Fassung durch den Inhaber, etwa 8.12.). Datei auf demselben Zweig
`claude/zugang2-wiederwert-a5`, Pull Request wie A-5.
Reihenfolge: 2
Fertig, wenn: Bauplan im Pull Request, Bericht hier angehängt.
Modell: Opus 5.5

## A-2026-12-05-11 | Zutatenklar | offen
Vorarbeit nach derselben Leitbild-Methode wie A-2026-12-05-5 (Zutatenklar ist bis ca. 9.12. pausiert, nur Dokumente):
EIN Leitbild (Marktführer für „Zutatenliste fotografieren, Halal/Allergene/Zusatzstoffe prüfen“) mit Begründung,
Bildschirm-Inventar des Leitbilds aus öffentlichen Quellen (Store-Bilder, Webseite), Vergleich mit `Apps/Zutatenklar/`
auf dem Sammelzweig `hebc7k`, Bauplan „jetzt / später / nie“. Keine Oberfläche, kein Code.
Arbeitskopie: Zweig `claude/zugang2-zutatenklar-leitbild` von `cznay1`, sonst fester Zweig; Pull Request nach `cznay1`.
Reihenfolge: 3
Fertig, wenn: Datei im Pull Request, Bericht hier angehängt.
Modell: Sonnet 5.5 (Recherche), Opus 5.5 (Auswahl Leitbild)

## A-2026-12-05-12 | Habgut | offen
Vorarbeit nach der Leitbild-Methode wie A-2026-12-05-5 (Habgut startet ca. 24.–29.12., nur Dokumente): EIN Leitbild
(Marktführer für „Hausrat fotografieren, Inventar mit Wert für Versicherung“) mit Begründung, Bildschirm-Inventar aus
öffentlichen Quellen, Vergleich mit `Apps/Habgut/` auf `hebc7k`, Bauplan „jetzt / später / nie“. Keine Oberfläche, kein Code.
Arbeitskopie: Zweig `claude/zugang2-habgut-leitbild` von `cznay1`, sonst fester Zweig; Pull Request nach `cznay1`.
Reihenfolge: 4
Fertig, wenn: Datei im Pull Request, Bericht hier angehängt.
Modell: Sonnet 5.5 (Recherche), Opus 5.5 (Auswahl Leitbild)

## A-2026-12-05-13 | alle Apps | offen
Widerspruchsprüfung der Regelwerke (nur lesen, Bericht als Datei): `docs/BAUHANDBUCH.md`, `docs/UEBERGABE.md`,
`docs/ERSTER_TAG.md`, `docs/PORTFOLIO.md`, `docs/MESSLATTE.md`, `docs/SCHLEIFE.md`, `CLAUDE.md` auf `cznay1`. Gesucht:
Stellen, die sich widersprechen oder überholt sind (Stand Beschlüsse 4./5.12.: Cal AI als einziges Leitbild, ein Zugang
je App, Dauerbetrieb, Modell-Regel), offene Begriffe (z. B. „Monatsgrenzen“, `docs/soll` gegen `SOLL.md`). Je Fund:
Datei und Zeile, Widerspruch, Vorschlag. Nichts an den Regelwerken selbst ändern (ein Schreiber: Zugang 1).
Neue Datei `docs/abstimmung/widersprueche-2026-12-05.md` auf `cznay1`.
Reihenfolge: 5
Fertig, wenn: Datei hochgeladen, Bericht hier angehängt.
Modell: Sonnet 5.5

## A-2026-12-05-14 | Wiederwert | offen
Prüfsatz „öffentliche Stücke mit bekanntem Preis“ (Regel des Inhabers: er fotografiert keine Stücke). 60 gebrauchte
Gegenstände aus öffentlichen Quellen (verkaufte Angebote mit Endpreis, Händler-Ankaufspreise), verteilt auf die
Wiederwert-Kategorien (`Apps/Wiederwert/` auf `hebc7k`). Je Stück: Bezeichnung, Zustand, Link zur Quelle, Bild-Link
(nur verlinken, nichts herunterladen oder ins Repo legen), belegter Preis mit Datum, erwartete Spanne. Format wie
`qa/testfotos/faelle.json` (Felder dort ansehen), neue Datei `qa/testfotos/wiederwert-oeffentlich.json` plus kurze
Beschreibung. Keine erfundenen Preise; ohne Beleg weglassen.
Arbeitskopie: Zweig `claude/zugang2-wiederwert-pruefsatz` von `hebc7k`, sonst fester Zweig; Pull Request nach `hebc7k`.
Reihenfolge: 6
Fertig, wenn: Datei im Pull Request, Bericht hier angehängt.
Modell: Opus 5.5 (Auswahl), Helfer Sonnet 5.5 (Suche)

## A-2026-12-05-15 | Zutatenklar | offen
Prüfsatz Zutatenlisten: 80 echte Produkte aus Open Food Facts (offene Daten, Quelle je Eintrag), gemischt halal /
nicht halal / unklar, mit Allergenen und kritischen Zusatzstoffen (E-Nummern, Gelatine, Alkohol, Aromen). Je Produkt:
Strichcode, Name, Zutatentext (wörtlich aus Open Food Facts), erwartetes Ergebnis mit Begründung. Strittige Fälle als
„unklar“ markieren, keine religiöse Bewertung erfinden. Neue Datei `qa/testfotos/zutatenklar-zutaten.json`.
Arbeitskopie: Zweig `claude/zugang2-zutatenklar-pruefsatz` von `hebc7k`, sonst fester Zweig; Pull Request nach `hebc7k`.
Reihenfolge: 7
Fertig, wenn: Datei im Pull Request, Bericht hier angehängt.
Modell: Opus 5.5 (Bewertung), Helfer Sonnet 5.5 (Daten holen)

## A-2026-12-05-16 | GainPlate | offen
Prüfsatz Lebensmittel-Suche: 250 typische deutsche Suchbegriffe (Grundlebensmittel, Gerichte, Tippfehler, Mehrzahl,
regionale Wörter wie „Semmel“, „Topfen“, „Erdäpfel“), je Begriff die erwartete Art des ersten Treffers und was nicht
oben stehen darf (z. B. englische Markenprodukte). Grundlage für Tests der deutschen Suche (`GermanFoodSearch` auf
`rszyxa`). Neue Datei `Apps/GainPlate/docs/suche-pruefsatz.json` plus Beschreibung; Zugang 1 macht daraus Tests.
Arbeitskopie: Zweig `claude/zugang2-gainplate-suche` von `rszyxa`, sonst fester Zweig; Pull Request nach `rszyxa`.
Reihenfolge: 8
Fertig, wenn: Datei im Pull Request, Bericht hier angehängt.
Modell: Opus 5.5

## A-2026-12-05-17 | Wiederwert, Zutatenklar | offen
Englische Texte prüfen wie A-2026-12-05-7, für Wiederwert und Zutatenklar (Sprachdateien unter `Apps/<Name>/` auf
`hebc7k`). Je App eine Tabelle (Schlüssel, DE, EN heute, Vorschlag, Grund), höchstens 60 Zeilen je App, wichtigste zuerst.
Neue Dateien `Apps/<Name>/docs/en-pruefung-2026-12-05.md`; Pull Request nach `hebc7k` (nur diese Dateien).
Reihenfolge: 9
Fertig, wenn: beide Dateien im Pull Request, Bericht hier angehängt.
Modell: Sonnet 5.5

## A-2026-12-05-18 | GainPlate | offen (Dauerauftrag, bleibt offen)
Kontingent-Ausgleich (Inhaber 5.12. 19:06 UTC): Konto 1 ist bis Mi 9.12. 11:00 Wien fast leer. Zugang 2 nimmt aus
`Apps/GainPlate/AUFGABEN.md` auf `claude/project-thread-rszyxa` jede offene Aufgabe, die dort mit „| Z2“ markiert ist
(Zugang 1 markiert laufend nach). Vor dem Start die Zeile in einem eigenen kleinen Pull Request auf „belegt Z2 <Zeit>“
setzen oder, wenn das nicht geht, in `an-ersten-zugang.md` melden. Eigene Zweige `claude/zugang2-gainplate-<Dnn>` von
`rszyxa`, Pull Request nach `rszyxa`; gemeinsame Dateien (Kern, `RootView`, Sprachdateien) nur so weit, wie die Aufgabe
es verlangt, und im Bericht nennen. Fotoläufe auswerten (privat-Bilder) darf Zugang 2 nur, wenn er den Leser-Schlüssel
hat; sonst überspringen.
Reihenfolge: vor allen anderen, solange markierte Aufgaben offen sind
Fertig, wenn: nie (Dauerauftrag); je Aufgabe kurzer Bericht hier.
Modell: Opus 5.5 (Bauen), Sonnet 5.5 für Prüfungen und Texte

## A-2026-12-05-19 | GainPlate | offen
Abgegebene Pakete von Zugang 1 (Sparmodus bis Mi 9.12. 11:00 Wien), je Paket eigener Zweig `claude/zugang2-gainplate-<Dnn>`
von `rszyxa` und Pull Request nach `rszyxa`; Zusammenführen bleibt bei Zugang 1. Pakete laut `Apps/GainPlate/AUFGABEN.md`:
D72 (Fortschritt: Energie-Karte prüfen, Wochen-Umschalter-Abstand angleichen), D121, D131, D141, D147, D149, D150
(Auswertung der Fotoläufe Seite für Seite, Funde als neue D-Aufgaben mit „| Z2“ eintragen und gleich beheben).
Fotoläufe: Bilder mit „privat-“ liegen verschlüsselt; fehlt der Leser-Schlüssel, die Bilder über einen eigenen Fotolauf
auf dem eigenen Zweig erzeugen (öffentliche Namen ohne „privat-“ nur für Seiten ohne Fotos von Essen des Inhabers) oder
die Prüfung am Code und an den UI-Tests machen und das im Bericht sagen. Belegung je Paket in `AUFGABEN.md` „belegt Z2“.
Reihenfolge: 1 (vor A-9 bis A-17)
Fertig, wenn: alle sieben Pakete im Pull Request mit grüner CI, Bericht hier angehängt.
Modell: Opus 5.5 (Bauen und Bildauswertung), Sonnet 5.5 für reine Abstands- und Textprüfungen
