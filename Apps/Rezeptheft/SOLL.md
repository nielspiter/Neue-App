# Soll-Konzept: Rezeptheft (Rezepte & Wochenplan)

Stand: 14.12.2026 · Messlatte-Fassung: 3.2 (cznay1) · Code-Stand: noch kein Code · Punktzahl: keine (noch nicht gebaut) ·
Vermerk: Vorsprung ungeprüft

App-Art: **V** nach Vorbild (Leitbild **ReciMe**, `LEITBILD.md`), Kernleistung ohne Server-KI (Art-N-Anteil: Texterkennung und
Rezept-Lesen auf dem Gerät). Projekt-id `rezepte`, Rang 18 der Rangliste ohne Kapital.
Quellen: `LEITBILD.md` (Abruf 14.12.2026), Branchenreport Zeile `rezept`, `koordination/SOLL.md` Nachträge 14.12. (cznay1).

## Spitzenplan (30.12.2026)

**Hauptsache:** Eigene Rezepte sammeln, die Woche planen und mit einer zusammengezählten Liste einkaufen.
**Gefühl:** ruhig und übersichtlich. **Signaturmoment (vorhanden, bleibt):** Beim Kochen wird jede verbrauchte Zutat blass, am Ende
liegt das Gericht auf dem Teller.

| Seite | Zweck | Hauptaktion | Weiter |
|---|---|---|---|
| Start | was heute dran ist | Jetzt kochen | Kochmodus |
| Kochbücher | alle Rezepte | Rezept öffnen | Planen, kochen |
| Plan | die Woche | Gericht einplanen | Einkauf |
| Einkauf | was noch fehlt | abhaken | Im Laden |
| + Rezept | Link, Text, Foto, selbst | holen, prüfen, sichern | Rezeptseite |

### Verstöße und Abhilfe
- ✓ Region Saudi-Arabien: Plan, Wochenkopf, Einplanen und Abbuchungstag zeigten islamische Daten. Jetzt gregorianisch.
- ✓ R1 (A): Eigenen Einkaufseintrag löschen war endgültig. Jetzt „Rückgängig“, die Zeile bleibt, bis man weitermacht.
- ✓ K6: „Foto entfernen“ löschte das eigene Foto mit einem Tipp. Jetzt mit Rückfrage (es liegt nur hier).
- ✓ Daten: Bearbeiten, Einplanen und Einkaufseintrag meldeten einen Fehlschlag beim Sichern nicht oder behielten halbe Änderungen.
  Jetzt Meldung, Eingabe bleibt stehen.
- Offen: Haken, Notiz, Kochbuch-Zuordnung und „Habe ich immer“ sichern weiter ohne Meldung.
- Offen: Aus dem Plan entfernen und ein Rezept von der Liste nehmen gehen ohne „Rückgängig“ (schnell wieder angelegt).
- Nicht am Gerät geprüft: F9, D3, D18, T3.

### Mögliche Probleme
| Problem | Vorbeugung | So prüft man es |
|---|---|---|
| Webseite ohne lesbares Rezept, kein Netz | Gelesenes trotzdem prüfen, Text einfügen | Flugmodus, fremde Seite |
| Falsch gelesene Menge | Prüfseite, unsichere Zeilen markiert | Tests mit echten Zeilen |
| Recht: fremde Texte und Bilder | bleiben nur auf dem iPhone, Quelle steht dabei | Datenschutz-Angabe |
| Apple 4.3 | zusammengezählte Liste, eigene Zeichnungen | Vergleich mit Leitbild |
| Gerätewechsel | Sicherung als Datei (Rezepte und Kochbücher, nicht Plan und Liste) | sichern, löschen, einlesen |

### Am Gerät prüfen
Eintrag löschen und zurückholen. Foto entfernen aus Rezeptseite und Abschluss-Seite. Region Saudi-Arabien: Plan und Bezahlseite.

### Nur Niels
Sollen Plan und Einkaufsliste mit in die Sicherung?

## 1. Anspruch

Wer Rezepte aus Instagram, TikTok, Webseiten, Kochbüchern und Notizen sammelt, hat sie in einer App an einem Ort,
plant damit die Woche und bekommt eine Einkaufsliste, in der gleiche Zutaten **zusammengezählt** sind, ohne Konto und
ohne dass Rezepte das iPhone verlassen. Besser als das Leitbild ist es, wenn (a) „3× 1 Zitrone“ als „3 Zitronen“ erscheint,
(b) Speichern über das Teilen-Menü höchstens 3 Tipps braucht und (c) nichts an einen Server geht.
Stärkste Alternative: ReciMe (gratis 5 Importe/Woche), daneben Notizen-App + Bildschirmfotos (kostenlos, aber kein Plan, keine Liste).

## 2. Bedarfsblatt: Wer zahlt wofür

| Feld | Inhalt |
| --- | --- |
| Wer zahlt | Menschen, die regelmäßig zu Hause kochen und Rezepte aus Social Media sammeln (Leitbild: 10 Mio. Nutzer laut Store-Text) |
| Der Moment | Beim Scrollen ein Rezept sehen und es nicht verlieren wollen; sonntags die Woche planen; im Supermarkt die Liste |
| Wie oft | Speichern mehrmals pro Woche, Planen 1× pro Woche, Liste 1–3× pro Woche |
| Heutige Alternative | ReciMe Plus 39,99 €/Jahr bzw. 5,99 €/Monat (IE), SevenCooks Plus 49,99 €/Jahr, mise 49,99 $/Jahr |
| Modell | Abo Jahr + Monat (kein Wochenabo, Messlatte Nr. 23), 7 Tage Test freiwillig, nicht erzwungen |
| Belegstärke | mittel (Umsatz Leitbild > 1 Mio. $/Monat laut Fremdschätzung, DE-Markt „gut versorgt“) |
| Zurückstellen, wenn | in der Testphase weniger als 2 % der aktiven Nutzer ein Abo abschließen oder Apple 4.3 meldet (zu ähnlich) |

**Preis (Preis-Regel, Handbuch Teil E):** Marktführer ReciMe 39,99 €/Jahr, 5,99 €/Monat (IE-Store, 14.12.2026; DE-Store hier gesperrt).
Bis 10 % darunter: **35,99 €/Jahr, 5,49 €/Monat**, 7 Tage Test. Umfeld: SevenCooks Plus 49,99 €/Jahr bzw. 4,99 €/Monat, mise 49,99 $/Jahr.
**Gratis:** 5 Importe pro Woche (wie Leitbild; nur gelungene zählen), von Hand schreiben, Kochbücher, Wochenplan,
Einkaufsliste, Kochmodus, Portionen umrechnen – unbegrenzt. **Plus:** unbegrenzte Importe, Import aus Foto/Kochbuch-Seite
und Bildschirmfoto, Widget, eigene Gänge-Reihenfolge. Keine KI-Kosten je Nutzer (alles auf dem Gerät) → keine Tagesgrenze nötig.

## 3. Freigabetest

- **Erkennbar:** Rezept-Daten einer Webseite (schema.org „Recipe“), Text aus Foto/Bildschirmfoto (Apple-Texterkennung auf dem Gerät),
  eingefügter Text. Zutatenzeilen werden in Menge, Einheit, Zutat zerlegt.
- **Schluss:** Die App darf Mengen umrechnen und gleiche Zutaten mit gleicher (oder umrechenbarer) Einheit zusammenzählen.
  Nie: Mengen erfinden, Zutaten raten, Nährwerte ohne Quelle zeigen.
- **Sperrfehler:** (1) eine Zutat geht beim Import verloren, ohne dass die App es zeigt; (2) zusammengezählte Menge falsch;
  (3) ein Rezept verlässt das Gerät ohne Datenblatt-Eintrag; (4) Bezahlseite vor dem ersten gespeicherten Rezept.
- **Zielwert:** 95 % der Zutatenzeilen aus 40 Test-Webseiten richtig zerlegt (Testdatei mit festen Beispielen, Werkzeug-Test).
  Was nicht zerlegt werden kann, bleibt als Text-Zeile stehen („nicht beurteilbar“ = Zeile unverändert übernehmen, markieren).

## 4. Die stärksten Konkurrenten und Alternativen

| App oder Weg | Größte Stärke | Größte Schwäche | Beleg |
| --- | --- | --- | --- |
| ReciMe | Import aus jedem Social-Media-Kanal in 3 Tipps, Liste nach Gängen | Liste fasst gleiche Zutaten nicht zusammen; 5 Importe/Woche gratis | LEITBILD.md §2–3 |
| SevenCooks / KptnCook | deutsche Rezepte, Wochenplan | eigene Rezepte statt Sammeln | LEITBILD.md §1 |
| mise | Planer, DE-Rangliste | teurer, weniger Import | LEITBILD.md §1 |
| Notizen + Bildschirmfotos | kostenlos, schon da | kein Plan, keine Liste, nichts durchsuchbar | – |

## 5. Pflicht (übernommen vom Leitbild, Menüführung unverändert)

Menüleiste wie beim Leitbild: **Start · Kochbücher · [+] · Plan · Einkauf**, Profil oben rechts auf der Startseite.

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| P1 | Teilen-Menü → Rezeptheft speichert Link aus Browser/Instagram/TikTok/YouTube (Teilen-Erweiterung; Link wird beim nächsten Öffnen gelesen) | Teilen eines Links legt ein Rezept an, ≤ 3 Tipps | gebaut 28.12.2026 (`ShareExtension`, `Shared`), nicht übersetzt, am Gerät ungeprüft | F1 |
| P2 | Plus-Knopf: Link einfügen, Text einfügen, Foto/Kochbuch-Seite, Bildschirmfoto, von Hand | 5 Wege im Plus-Blatt | offen | F2–F6 |
| P3 | Rezept lesen: schema.org-Recipe aus der Webseite; sonst Text der Seite; Zutaten zerlegen | Test mit festen HTML-Beispielen | offen | F1/F2 |
| P4 | Rezeptseite: Bild, Titel, Quelle, Portionen ±, metrisch/US, Zutaten, Schritte, Notiz | Portionen verdoppeln verdoppelt Mengen | offen | F10 |
| P5 | Kochmodus: Schritt für Schritt, große Schrift, Bildschirm bleibt an, Zutaten des Schritts | Bildschirm-Sperre aus im Kochmodus | offen | F12 |
| P6 | Kochbücher: eigene Ordner, Rezept in mehreren, „Alle Rezepte“, Suche | Rezept in 2 Kochbüchern sichtbar | offen | F7 |
| P7 | Wochenplan: Tag × Frühstück/Mittag/Abend/Snack, Rezept wählen oder von der Rezeptseite „Planen“ | Woche vor/zurück, Eintrag bleibt | offen | F8 |
| P8 | Einkaufsliste aus dem Plan, nach Gang oder nach Rezept, abhaken, eigene Einträge, mehrere Zeilen einfügen, folgt Planänderungen | Plan ändern ändert Liste | offen | F9 |
| P9 | Rezept teilen (als Text) | Teilen-Blatt mit Rezepttext | offen | F14 |
| P10 | Profil: Sprache (Wie das iPhone + DE, EN, FR, ES, IT, PT, NL, PL, sofort wirksam), Einheiten, Abo, Datenschutz | Sprache wechselt ohne Neustart | offen | SOLL.md 04:40 |
| P11 | Einstieg: eine Frage (Einheiten; Haushalt mit Vorgabe 2 im Profil, 28.12.2026), dann App; Bezahlseite erst nach dem 1. gespeicherten Rezept bzw. beim 6. Import der Woche | Kein Bezahlfenster vor dem ersten Rezept | offen | F17 (bewusst kürzer) |

## 6. Vorsprung (sichtbar besser)

| Nr. | Punkt | Woran ein Test es erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| V1 | **Einkaufsliste zählt zusammen:** gleiche Zutat + gleiche/umrechenbare Einheit → eine Zeile mit Summe und „aus 3 Rezepten“; Unsicheres als Unterzeile „prüfen“ | „1 Zitrone“ + „2 Zitronen“ = „3 Zitronen“; „200 g Mehl“ + „0,5 kg Mehl“ = „700 g Mehl“ | offen | Größte Klage (LEITBILD §3) |
| V2 | **Alles auf dem iPhone, ohne Konto:** kein Server, keine Anmeldung | Datenblatt leer, Netzwerk nur zum Laden der Webseite | offen | eigene Regel |
| V3 | **Vorrat abhaken merkt sich:** „Habe ich immer“ (Salz, Öl …) erscheint nie wieder auf der Liste | Zutat als Vorrat markieren → fehlt in der nächsten Liste | offen | Wunsch aus Bewertungen (abwählen, was man hat) |
| V4 | **Widget Einkaufsliste** (Plus) | Widget zeigt offene Einträge | später | Wunsch aus Bewertungen |

## 7. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand | Beleg |
| --- | --- | --- | --- | --- |
| X1 | Erzwungene Probezeit / Kreditkarte vor dem ersten Nutzen | Bezahlseite schließbar, erst nach erstem Rezept | offen | LEITBILD §2 Einstieg |
| X2 | Versehentlich abgeschlossenes Abo | Abbuchungstag und „was gratis bleibt“ sichtbar (Bezahlseite `.calm`) | offen | Bewertungen |
| X3 | Import verschluckt Zutaten still | Nicht zerlegte Zeilen bleiben sichtbar markiert | offen | „nicht immer richtig gelesen“ |
| X4 | Plan und Liste laufen auseinander | Liste wird aus dem Plan berechnet, eigene Einträge getrennt | offen | Plan to Eat 6/2026 |
| X5 | Leitbild-Namen/Bilder übernehmen (Apple 4.1) | Keine Wörter „ReciMe“, eigene Farben, eigene Symbole | offen | feste Regel |

**Weggelassen (bewusst):** KI-Import von Videos ohne Text und KI-Helfer im Chat (Daten verließen das Handy; Frage
`rezepte-ki-import`, bis zur Antwort nein), Nährwerte je Rezept (braucht eine Nährwert-Datenbank mit Quelle; zweiter Schritt,
nur mit belegter Tabelle), Rezepte übersetzen (zweiter Schritt, Apple-Übersetzung auf dem Gerät prüfen), Web-App
(siehe 2. Schritt).

**2. Schritt (Regel Projektseite „leitbild_info“):** Das Leitbild hat eine Webversion (Beta) und ein eigenes Konto mit Abgleich
über Geräte. Darum: Webversion + Anmeldung mit Apple-ID + Abgleich über die **eigene iCloud des Nutzers** (Daten beim Nutzer,
nicht bei uns), erst nach der ersten Veröffentlichung.

## 8. Datenblatt (auch in `APP.md`)

Gespeichert wird nur auf dem iPhone (SwiftData). Es verlässt **nichts** das Gerät an uns oder eine KI.
Einzige Netzwerk-Abrufe: Beim Import eines Links lädt das iPhone **diese eine Webseite** (wie Safari) und das Rezeptbild;
keine Weitergabe an Dritte. Texterkennung (Fotos, Bildschirmfotos) mit Apple Vision auf dem Gerät. Käufe über Apple (StoreKit).
Keine Tabellen mit Zahlen von außen (Einheiten-Umrechnung: feste SI-Faktoren und US-Küchenmaße, Quelle NIST Handbook 44 Anhang C).

## 9. Punktzahl

- Teil A (40): – · Teil B (20): – · Eigenes Soll (40): –
- Offene Sperrpunkte: alle (noch nicht gebaut) · Nicht geprüft: alles · Durchgefallen: –
- Selbstnote: keine.

## 10. Aufbau-Variante (Vorschlag für `docs/VARIANTEN.md`)

| Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dock (Plus-Knopf in der Mitte wie im Leitbild) | segments | tiles | mittig | planThenMain | calm | rings | rounded | stepper | outlined | rounded, gradient | grouped | serif, heavy |

Abstand zu jeder vergebenen Zeile mindestens 8 von 15 Einstellungen (Rechnung 14.12.2026 über alle Zeilen beider Tabellen;
knappste u. a. Grünteller, Rasenrat). Eigene Ansichten: Start, Rezeptseite, Plan, Einkauf sind app-eigen (Kern nur für
Fragebogen, Bezahlseite, Profil-Abo, Kamera beim Kochbuch-Foto).
Farben (Vorschlag): Tomatenrot gedämpft `#C2553A` und Basilikum `#3F6B4A` auf warmem Papierweiß `#FBF7F0` – nicht die Farben des Leitbilds.

## 12. Kein KI-Look (SOLL.md Nachtrag 18:15 B, feste Anforderung)
- Grundstil „Bonschiene“ (Küchen-Bonschiene, Bondrucker): Bonrot #D2241A, Schwarz #111315, Edelstahlgrau #E4E7EA, weiße Bons mit Zackenkante, 0 px Ecken,
  eigene Schriften Golos Text + JetBrains Mono (Mengen, Etiketten), mind. 3 Schriftstufen; alle Werte zentral (`Palette`, `Typo`, `Bon`).
- Verbotene KI-Standardmuster vermieden; höchstens eines geduldet und begründet: grauer Zweittext in Einkauf (Herkunft) und Plan (Mahlzeit), weil er dort Inhalt trägt.
- Eigene Markenzeichen auf dem Start: Wochenschiene (7 Tages-Bons, heute rot, frei gestrichelt) und Einkaufsbon mit zusammengezählten Mengen.
- Prüfung: Bewerter 1 + unabhängiger Zweitprüfer (`entwuerfe/v2/bewertung.md`, `bewerter2.md`) und Astra (blind, `frage-design-rezepte-1`); Ergebnis in `entwuerfe/abstimmung.md`.

## 13. Marke und Gestaltung (SOLL.md Nachträge 19:40/19:50, feste Anforderung)
1. Internationaler Name: ein Name für alle Länder, leicht in DE, EN, FR, ES, IT, PT, NL, PL; keine unpassende Bedeutung; Marke EU/USA und App-Store-Name frei;
   ≤ 12 Zeichen. Untertitel im App Store je Sprache übersetzt. **Arbeitsname „Rezeptheft“ fällt durch (deutsch)** → neuer Name: Claude (`marke/namen-claude.md`)
   und Astra (`frage-name-rezepte-1`) unabhängig je ≥ 8, blinde gemeinsame Bewertung, bis 3 Runden, dann ohne Rückfrage übernehmen. Risiko → `koordination/HUERDEN.md`.
2. Mehrsprachig von Anfang an (8 Sprachen, Profil → Sprache, App-Store-Texte und Bildschirmfotos je Sprache).
3. Reihenfolge: Name → Markenidee (ein Satz) → Logo/App-Symbol (Claude + Astra je ≥ 3 SVG, 60-px-Probe, Startbildschirm-Probe) → Grundstile aus derselben
   Markenidee (Bonschiene wird geprüft und bei Bedarf angepasst) → Bildschirm-Varianten. Name, Logo und Design gehören sichtbar zusammen.
4. Ergebnis und alle verworfenen Vorschläge in `marke/`. Ordner- und Zielname im Code (`Apps/Rezeptheft`) bleiben bis zur Umbenennung vor der Veröffentlichung.

## 11. Verlauf der Runden

| Runde | Datum | Fassung | Punktzahl | Was besser wurde |
| --- | --- | --- | --- | --- |
| 0 | 14.12.2026 | Soll | – | Soll aus dem Leitbild |
