# Soll-Konzept (Bauvorgabe vorab): Spurenfrei

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/02-etiketten-familie.md`, Abschnitt „Spurenfrei“, dazu die gruppenübergreifenden
Lehren dort. Gruppe der Messlatte: B2 (Etiketten, Vorsicht und Familie). Steckbrief: `docs/WELLE2.md`, Zeile 21
(Ordner `Spurenfrei`, Proxy-ID `allergy`).

**Wichtig:** Dieses Papier ist die Vorgabe für den Bau. Der App-Strang übernimmt es als `Apps/Spurenfrei/SOLL.md`
und trägt dort den Stand ein. Belegt ist nur Fig (Store-Seite und eine Bewertungs-Sammlung geöffnet). Yuka, Soosee
und die neuen KI-Allergie-Scanner sind nur als Suchtreffer oder aus Vorwissen bekannt.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Spurenfrei.md` (12 Apps, 15 Funktionen). Das Soll deckt 9 von 9
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** In Deutschland führen Barcode-Scanner (Gluten Free Scanner 1.813 Bewertungen,
  geschrieben 1,1; Ampelo; ALLiCANEAT als Nachschlage-Liste). Die Zutatenliste fotografieren ist nicht mehr neu:
  SafeBite (deutsch, seit 6/2026, „131 Namen für Milch“), AllergySnap, Alergio. Eine App urteilt wörtlich „Sicher“.
- **Ins Soll aufnehmen:** falsche Packungsseite erkennen und zur Zutatenliste führen (Vorbild SafeBite);
  Unverträglichkeiten als fertige Gruppen; Familienfreigabe; Fehlversuch zählt nie (Vorbild AllergySnap);
  im Store-Text erklären, warum Foto statt Barcode.
- **Vorsprung laut Soll:** nie „sicher“ (V4, F1), mehrere Profile (P2), gelesener Text sichtbar (P3), Karte zum
  Vorzeigen frei (V2, F5), Abgleich auf dem Gerät (P6).
- **Weglassen:** Barcode-Datenbank, Werbung, Urteil aus dem Foto eines Gerichts, Angst-Themen.

## 1. Für wen und wofür (ein Satz)

Für Menschen mit Lebensmittelallergien oder Unverträglichkeiten (und Eltern betroffener Kinder), die eine echte
Zutatenliste oder Speisekarte fotografieren und sofort sehen wollen, wo ihre Stoffe stehen, auch auf Reisen und bei
Produkten, die keine Datenbank kennt.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Fig: Food Scanner (4,7 bei rund 17.000 Bewertungen, US; gratis mit Grenzen, Fig+ etwa 5,99 bis 7,49 $/Monat) | Sehr viele Ernährungsformen, Familienprofile, zeigt auch, was geht; Team antwortet schnell; von Betroffenen geliebt | Hängt an Barcodes und US-Produkten; „kein Allergen-Hinweis“ wurde als „passt“ gewertet (Erdnussbutter bei Erdnuss-Allergie, Nutzerbericht); Kokos fälschlich als Baumnuss markiert; Spuren-Problem |
| Soosee (vorläufig, wird nachrecherchiert; nur Vorwissen) | Liest die Zutatenliste mit der Kamera und markiert eigene Stoffe: gleiche Grundidee wie wir | Stand, Bewertung und Preis heute nicht geprüft |
| Yuka (vorläufig, wird nachrecherchiert; nur Vorwissen) | Sehr bekannt, werbefrei | Bewertet „gesund“, nicht „für mich verträglich“; kein echter Allergie-Scanner |

Dazu viele neue KI-Allergie-Scanner (Am I Allergic?, AllerScan, Allergio und andere), alle ungeprüft. Eine
Allergiker-Seite (SnackSafely) hat laut Überschrift 2023 vor Fig gewarnt, wenn Spuren wichtig sind; der Artikel
wurde nicht gelesen und muss nachgelesen werden.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Profil mit den 14 Allergenen, die in der EU gekennzeichnet werden müssen, plus eigene Stoffe | Profil zeigt alle 14 zum Antippen und ein Feld für Eigenes; die Liste liegt fest in der App | offen (noch nicht bewertet) |
| P2 | Mehrere Profile (ich, Kind, Partner), vor der Prüfung wählbar | Zwei Profile anlegen; dasselbe Foto ergibt je Profil das passende Ergebnis | offen (noch nicht bewertet) |
| P3 | Gelesenen Text der Zutatenliste zeigen, Treffer darin farbig hervorheben; Text berichtigen und neu prüfen | Ergebnis zeigt den gelesenen Text mit markierten Wörtern; nach Korrektur ändert sich das Ergebnis | offen (noch nicht bewertet) |
| P4 | „Kann Spuren enthalten“ als eigene Stufe, getrennt von „enthält“; im Profil einstellbar („Spuren sind für mich wichtig“) | Testfoto mit Spuren-Hinweis: eigene Zeile, je nach Einstellung andere Gesamtstufe | offen (noch nicht bewertet) |
| P5 | Unvollständige Liste ergibt nie ein gutes Ergebnis: abgeschnitten, unscharf oder fehlend heißt „Ich konnte nicht alles lesen, bitte neu fotografieren“ | Testfotos abgeschnitten, unscharf, Vorderseite ohne Zutaten: kein Grün | offen (noch nicht bewertet) |
| P6 | Den Abgleich macht das Gerät: Die KI liest den Text, die App sucht darin nach den Stoffen des Profils und ihren Decknamen | Gleicher gelesener Text ergibt immer dasselbe Ergebnis; ein Test prüft den Abgleich ohne Netz | offen (noch nicht bewertet) |
| P7 | Verlauf und Merkliste „passt für mich“, je Profil | Geprüftes Produkt speichern und wiederfinden; Hinweis „Rezeptur kann sich ändern, Etikett bleibt maßgeblich“ | offen (noch nicht bewertet) |
| P8 | Bei jedem Treffer oder unklaren Ergebnis: „Fehler melden“ und der Satz „Bei schwerer Allergie immer das Etikett selbst lesen; im Zweifel Arztpraxis oder Hersteller fragen“ | Beides steht auf dem Ergebnis-Bildschirm | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Foto der echten Zutatenliste statt Barcode: geht bei jedem Produkt und in jedem Land (vorläufig, weil Soosee das laut Vorwissen auch kann) | Testfotos deutscher Eigenmarken und ausländischer Packungen werden gelesen | offen (noch nicht bewertet) |
| V2 | Fremdsprachen: Zutatenliste und Speisekarte übersetzen und prüfen; dazu Karte zum Vorzeigen im Restaurant („Ich habe eine Allergie gegen …“) in der Landessprache | Karte entsteht aus dem Profil, aus geprüften Text-Bausteinen auf dem Gerät, groß lesbar, ohne Netz, ohne Abo | offen (noch nicht bewertet) |
| V3 | Decknamen erkennen und erklären (Molke und Kasein gehören zu Milch) aus einer geprüften Tabelle mit Stand | Testfoto mit Deckname: Treffer mit Erklärung „gehört zu …“; Unsicheres („oft aus Soja“) als unklar, nicht als Treffer | offen (noch nicht bewertet) |
| V4 | Ehrliche Sprache als Markenzeichen: nie „sicher“, immer sagen, wie vollständig gelesen wurde | Ergebnis nennt „ganze Liste gelesen“ oder „nur teilweise“; siehe F1 | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Das Wort „sicher“ und jedes Grün ohne vollständig gelesene Liste | Textsuche DE und EN; gutes Ergebnis lautet „Keines deiner Allergene in dieser Liste gefunden“ | offen (noch nicht bewertet) |
| F2 | „Kein Hinweis“ als „passt“ werten (der Fig-Fehler) | Testfoto Erdnussbutter ohne Allergen-Kasten bei Erdnuss-Profil: Treffer über die Zutat | offen (noch nicht bewertet) |
| F3 | Beim Foto vom fertigen Gericht ein gutes Ergebnis zeigen | Gericht-Foto ergibt höchstens „sichtbar oder typisch enthalten: …, bitte nachfragen“, nie Grün | offen (noch nicht bewertet) |
| F4 | Falsche Gruppen (Kokos ist nicht automatisch Baumnuss) | Gruppen im Profil einzeln wählbar; Testfoto Kokos bei Baumnuss-Profil ohne Kokos: kein Treffer, höchstens Hinweis | offen (noch nicht bewertet) |
| F5 | Schutz-Hinweise oder die Restaurant-Karte hinter die Bezahlschranke legen | Karte und Warn-Sätze ohne Abo erreichbar | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔:** Die erste Prüfung läuft vollständig vor jeder Bezahlseite.
- **A2:** Der Preis steht spätestens am Ende des Fragebogens.
- **A4 ⛔:** Die App richtet kein Wochenabo ein.
- **A7:** Statt einer Zahl: Stufe plus Sicherheitsstufe. Hier heißt das „ganze Liste gelesen / teilweise / nicht lesbar“.
- **A8:** Jeder Treffer mit Grund („Molke gehört zu Milch“).
- **A9:** Gleiches Foto, gleiches Ergebnis: gelesenen Text speichern, Abgleich auf dem Gerät (P6).
- **A10:** Siehe P5; abgelehnte Fotos zählen nicht als Gratis-Auswertung.
- **A11:** Siehe P3; außerdem Profil ändern und sofort neu abgleichen, ohne neues Foto.
- **A12 ⛔:** „Nichts gefunden“ ist nie „sicher“. Für diese App der wichtigste Sperrpunkt.
- **A13:** Liste der 14 Allergene und Tabelle der Decknamen mit Quelle und Stand; „gelesen“ und „von der KI
  vermutet“ getrennt.
- **A14:** Ein Hauptschritt („Nicht für Profil Kind: enthält Milch“, „Bedienung nach Sesam fragen“).
- **A15:** Verlauf und Merkliste je Profil. Erinnerungen sind hier kaum sinnvoll; keine künstlichen Serien.
- **A16:** Abgleich, Decknamen-Tabelle und Restaurant-Karte laufen auf dem Gerät.
- **A17:** Vor dem ersten Foto der ehrliche Satz: Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert,
  alles andere bleibt auf dem iPhone. Das Allergie-Profil sind Gesundheitsdaten: Es bleibt auf dem Gerät und wird
  nicht mitgeschickt (möglich, weil der Abgleich auf dem Gerät läuft).
- **A18:** Der Fragebogen ist das Profil: Allergene, Spuren ja/nein, weitere Profile.
- **A20 ⛔:** Eigene Ansichten nach `docs/VARIANTEN.md`; sichtbar anders als Bauchgefühl und Zutatenklar.
- **B2.1:** Siehe P3. **B2.2:** Stufen mit Grund; Gelb heißt „kommt darauf an, ob Spuren für dich wichtig sind“ oder
  „Herkunft unklar“. **B2.3:** Siehe P8. **B2.4:** Trifft nicht zu (Allergien sind dauerhaft).

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔** Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (fehlt im Kern, Stand 2026-11-28; als Wunsch
  in `APP.md` vermerken).
- **A3 ⛔, A4 ⛔** Aufbau der Bezahlseite (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen).
- **A6** „Abo verwalten“ und „so kündigst du“ im Profil.
- Kamera und Analyse-Ablauf mit bis zu vier Fotos (nützlich für lange Zutatenlisten), Gesundheits-Hinweis.

## 8. Die fünf wichtigsten Dinge für diese App (in dieser Reihenfolge)

1. Nie ein gutes Ergebnis ohne vollständig gelesene Liste; das Wort „sicher“ gibt es nicht (P5, F1, F2, A12).
2. Gelesenen Text zeigen, Treffer darin markieren, berichtigen (P3).
3. Abgleich und Decknamen auf dem Gerät aus geprüfter Tabelle: stabil, prüfbar, Profil bleibt privat (P6, V3).
4. Spuren als eigene Stufe und Gruppen einzeln wählbar (P4, F4).
5. Mehrere Profile und die Restaurant-Karte in der Landessprache, frei ohne Abo (P2, V2, F5).

## 9. Widersprüche zum Steckbrief

- **„Gericht fotografieren → enthält meine Allergene?“ kann ein Foto nicht beantworten.** Vorschlag: Hauptweg ist
  die Zutatenliste (und die Speisekarte). Das Gericht-Foto bleibt nur als Nebenweg mit festem Text „sichtbar oder
  typisch enthalten, bitte nachfragen“ und zeigt nie Grün. Im Store-Text nicht damit werben.
- **„Treffer markiert“ im Foto ist riskant.** Eine KI zeichnet Stellen im Bild nicht verlässlich ein; eine falsch
  gesetzte Markierung wäre hier gefährlich. Vorschlag: im **gelesenen Text** markieren (das verlangt auch B2.1) und
  das Foto daneben zum Vergleichen zeigen.
- **Im Steckbrief fehlen mehrere Profile.** Laut Marktbericht Pflicht (Fig hat Familienprofile).
- **„Foto statt Barcode“ ist nur ein vorläufiger Vorsprung:** Soosee und neue KI-Scanner tun das wohl auch. Der
  belastbare Vorsprung ist der ehrliche Umgang mit Unvollständigem, Deutsch/Europa und die Reise-Karte.

## 10. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | noch nicht bewertet | Bauvorgabe geschrieben, App noch nicht gebaut |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Soosee hat Etikett-Foto und Reisekarte schon: beides ist jetzt Pflicht, kein Vorsprung.
- Fester, immer gleicher Satz zu „Kann Spuren enthalten“.
