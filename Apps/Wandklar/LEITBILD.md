# Wandklar: Leitbild und Soll (Leitbild-Verfahren, Schritte 1–4)

Stand 13.12.2026 · Verfahren: `docs/LEITBILD_VERFAHREN.md` (Zweig `claude/project-thread-cznay1`) · Alles in eigenen Worten.
Keine fremde App installiert. Nichts aus dem Leitbild (Bilder, Logos, Texte, Name) wird übernommen.

**Stand 25.12.2026, Meisterentwurf gebaut (gilt vor dem Soll in Abschnitt 3):** Weißer Grund ohne Karten; das Foto der Wand
steht randlos mit klarer Unterkante (seit 26.12., vorher blass auslaufend), der Kringel vom letzten Mal liegt gestrichelt dabei, der Zuwachs ist zart blau. Auf jeder Seite zuerst die
Dringlichkeit, dann der nächste Schritt, dann ein schwarzer Knopf. Fünf gleich ruhige Einträge in der Leiste, eigene Begrüßung und Bezahlseite.

## 1. Branchenführer

**Mold Finder AI („Mold Finder AI, Inspection“)**, iPhone und Android, wohl Einzelentwickler.

| Kennzahl | Wert | Quelle (abgerufen) |
| --- | --- | --- |
| Bewertungen US-Store | 4,8 Sterne bei 114 (frühere Stände 78, 91, 105, 108: wächst langsam) | apps.apple.com/us/app/mold-finder-ai-inspection/id6689505239 (Suchausschnitt 13.12.2026; Seite 28.11.2026) |
| Bewertungen DE-Store | keine nennenswerten; deutsche Schimmel-Foto-Apps haben höchstens 1 Bewertung | `docs/branche/funktionen/Wandklar.md` (28.11.2026), Websuche 13.12.2026 |
| Google Play | etwa 4,1 Sterne | play.google.com/store/apps/details?id=me.andycao.app.moldinspection (13.12.2026) |
| Preise | Woche 4,99 $ / Jahr 59,99 $ (US); in Euro 5,99 € / 69,99 € (28.11.) | wie oben |
| Gratis | 2 Prüfungen am Tag, eine mehr gegen Werbevideo (ab Fassung 2.3.0) | Vergleichsseite und Versionshinweise, 13.12.2026 |

**Warum diese App:** Unter rund einem Dutzend Schimmel-Erkennern ist sie die einzige mit nennenswert Bewertungen
(Abstand zum Nächsten etwa Faktor 6 bis 10). Für Wandrisse und allgemeine Haus-Schäden per Foto gibt es keinen Anführer
(Crack Detector, StructuraScan, Home Inspection AI, Fix It mit 0 bis 18 Bewertungen; Websuche 13.12.2026). Neben-Vorlagen
für das Lüften: „Soll ich lüften?“ und „Luftfeuchtigkeit - Taupunkt“ (beide deutsch, siehe Marktbericht).

**Grenze dieser Recherche:** Die App-Store-Seiten waren am 13.12. aus der Arbeitsumgebung nicht erreichbar, die Angaben
stammen aus Suchausschnitten und dem Marktbericht vom 28.11. (dort Store-Fotos gesehen). Bezahlseite und genaue
Menü-Wörter sind nicht selbst gesehen.

## 2. Wie das Leitbild aufgebaut ist

**Menü:** drei Bereiche, Prüfen (Start), Verlauf, Einstellungen (Store-Fotos, 28.11.). Dazu ein Hilfe-Chat
und ein Aktionsplan, über den Start erreichbar (Versionshinweise; erschlossen).

**Startseite:** ein einziger Satz (Foto der verdächtigen Stelle machen oder wählen) und zwei große Knöpfe:
Aus Fotos wählen, Foto aufnehmen; dazu Einfügen aus der Zwischenablage.

**Kernablauf Prüfen** (etwa 2 bis 3 Tipper bis zum Ergebnis):
1. Knopf, Auslöser (und Foto übernehmen).
2. Warten mit Bewegung („wird geprüft“). Vorab prüft die App, ob überhaupt Schimmel zu sehen ist; sonst Absage.
3. Ergebnis: oben das Foto, darunter Titel, Datum, Sicherheit in Prozent; vier farbige, aufklappbare Blöcke:
   Erkennung (Art, Farbe, Oberfläche), Gesundheit und Sicherheit, Wachstum und Ausbreitung, Beseitigung.
   Hinweis: nur zur Information.

**Weitere Abläufe:** Verlauf aller Prüfungen mit Datum (eine Stelle über die Zeit beobachten; ein Nebeneinander-Vergleich
ist nicht belegt), Aktionsplan mit Erinnerungen je Schritt (ab 2.2.0), PDF-Bericht für Vermieter oder Versicherung (nur Abo, 2 bis 3 Tipper).

**Tipps je Kernaufgabe (geschätzt):** Prüfen 2–3 · Verlauf öffnen 1–2 · PDF 2–3 (ohne Abo mit Bezahlseite dazwischen) · Erinnerung anlegen etwa 3.

**Bezahlseite:** Woche und Jahr; erscheint an der Tagesgrenze und beim PDF, wohl auch nach dem ersten Start (erschlossen).
Abo bringt: unbegrenzt prüfen, ausführlicher PDF-Bericht, keine Werbung, dunkle Ansicht.

**Was Nutzer loben:** treffende Erkennung, tägliche Gratis-Prüfungen.
**Was Nutzer ärgert:** Kündigen schwer zu finden; Abbuchung nach dem Löschen; echte Funde abgelehnt; Gratis-Prüfungen
plötzlich weg; Entwickler nicht erreichbar (vor allem Google Play, 13.12.2026).

## 3. Soll für Wandklar

**Gleich wie das Leitbild (Kernfunktionen und Menüführung):**
- Start mit einem Satz und zwei großen Knöpfen (Foto aufnehmen, Aus Fotos wählen); Notiz freiwillig.
- Prüfen in 2 Tippern bis zum Befund; Warten mit Bewegung (bei uns Scan-Strahl).
- Befund: Foto oben, Titel, Datum, Sicherheit; vier aufklappbare Blöcke (bei uns: Was ich sehe · Wie dringend ·
  Größe und Ausbreitung · Was jetzt tun).
- Bereich Verlauf mit allen Prüfungen und Datum; Bericht als PDF für den Vermieter; Plan mit Erinnerungen.
- Bereich Einstellungen (bei uns „Profil“).

**Anders und eigen (Aussehen, Wörter, Nutzen):**
- Eigener Name, eigene Texte, eigene Farben (Salbeigrün, Ocker), Serifenschrift sehr fett, kantige Knöpfe, Zeilen,
  linksbündig, Leiste mit Mittelknopf (Aufbau-Variante „Wandklar“ in `docs/VARIANTEN.md`).
- Menüleiste: Prüfen · Verlauf · (Kamera) · Lüften · Profil. „Lüften“ ist unser eigener Bereich (Neben-Vorlagen).
- Sicherheit statt Prozent als Stufe; **keine Schimmelart, kein „giftig“**; immer eine zweite mögliche Erklärung.
- Vorher/jetzt nebeneinander und Flächenkurve je Stelle; Ursachen-Check mit neun Fragen; Mängelanzeige für Mieter.
- Feste Grenze zum Fachbetrieb (ab 0,5 m², empfindliche Personen, Leck), entscheidet die App, nicht die KI.
- Fehlendes Foto gezielt erbitten („Bitte noch eins aus zwei Metern Abstand“); dieser Versuch zählt nicht.
- Pflicht-Hinweise: kein Gutachten, keine medizinische oder Rechtsberatung; Fotos nur zur Auswertung gesendet, nicht gespeichert.
- Ehrliche Bezahlseite: kein Wochenabo, keine Werbung, Abbuchungstag als Datum, Kündigen in einem Tipper erreichbar.

## 4. Entwurfsseite

Design-Artifact „Wandklar – Entwürfe je Bildschirm“: je Bildschirm (Startseite, Kernablauf, Menüleiste, Verlauf,
Befund und Fortschritt, Profil, Gesamtbild) Satz A (eigene Entwürfe) und Satz B (unabhängig von einem zweiten Modell),
je drei Entwürfe; Auswahlseite mit Platz 1–4 und je einem Satz Begründung. Gebaut wird erst nach der Wahl des Inhabers.

**Stand 14.12.2026:** Veröffentlicht (privat): https://claude.ai/artifact/8VE8YvKPJKwNScyCvBhSwM
Die Dateien liegen in `Apps/Wandklar/entwuerfe/project/` (`canvas.json`, eine Datei je Bildschirm, `Auswahl.dc.html` mit
Platz 1–4). Bausteine daneben: Satz A `setA.html`, Satz B `setB.html`, Auftrag `brief.md`, Rangliste `rank.json`,
Bauskripte `gen_a.py` und `build.py`. Weiter siehe `Apps/Wandklar/UEBERGABE.md`. Wandklar ruht laut Koordinator (Ersatzliste);
gebaut wird erst nach der Wahl des Inhabers.
