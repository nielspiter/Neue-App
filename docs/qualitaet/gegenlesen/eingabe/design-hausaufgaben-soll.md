## Marke und Gestaltung (SOLL.md cznay1, Nachträge 19:40/19:50; Stand 2026-12-14 Konto 2)

1. **Internationaler Name:** „Rotstift“ ist deutsch → fällt durch, bleibt nur Arbeitsname (Ordner, Bundle-ID bis zur Umbenennung).
   Claude-Vorschläge in `marke/namen-claude.md` (Platz 1 **Margino**, 2 Corrigo, 3 Okeo); Astra schlägt unabhängig vor
   (Auftrag `docs/qualitaet/gegenlesen/eingabe/name-hausaufgaben-auftrag.md` auf cznay1). Danach blinde gemeinsame Bewertung, bis zu 3 Runden, Ergebnis ohne Rückfrage.
   Annahme bis dahin: Margino. Marken-/Domainprüfung (DPMA, EUIPO, USPTO, .app/.com) = Hürde vor Veröffentlichung.
2. **Mehrsprachig von Anfang an:** DE, EN, FR, ES, IT, PT, NL, PL; Profil → Sprache (sofort wirksam); App-Store-Texte und Bildschirmfotos je Sprache.
   Untertitel je Sprache übersetzt, Name gleich.
3. **Reihenfolge:** Name → Markenidee („die zweite Meinung am Heftrand“) → Symbol (`marke/symbole/`) → Grundstile aus derselben Bildwelt
   (Heftrand, Korrekturzeichen, Tinte rot/blau, Papierlinien) → Bildschirm-Varianten. Zusatzkriterium jeder Stufe: passt zu Name und Markenidee.

## Kein KI-Look (SOLL.md cznay1, Nachtrag 18:15 B)

- Verboten (höchstens eins, begründet): runde Karten mit weichem Schatten, 2×2-Kacheln mit Zahl + grauem Untertitel, Symbol im farbigen Kreis vor jeder Zeile,
  „Guten Morgen“-Kopf, Fortschrittsring als Hauptelement, Verläufe/Glas, Emoji, Funkel-/KI-Symbole, nur Systemschrift, überall Titel + grauer Untertitel,
  gleiche Abstände überall, zentrierte Leer-Zustände mit Symbol + Satz + Knopf, Creme mit Grün/Rost, alle Seiten nach einer Schablone.
- Pflicht für diese App: Heftseite als Raster (Randlinie links, Aufgaben in Zeilen wie im Heft) mit bewusster Ungleichheit – das Ergebnis der Arbeit
  (Punkte/Note als Lehrer-Stempel) groß, Nebensachen klein; drei Schriftstufen (Serifen-Überschrift, Lesetext, Randnotiz in Handschrift-Anmutung);
  eigene Korrekturzeichen statt Standard-Symbolen (Haken, halber Haken, Kreuz, Wellenlinie); Lernstand als „Fehler-Strichliste“ am Rand statt Ring/Balken;
  echte Beispielaufgaben (Bruchrechnen 5. Klasse, Diktat 3. Klasse); Tonfall eines ruhigen Nachhilfelehrers; Bewegung nur beim Setzen der Korrekturzeichen.
- Prüfung: Claude-Unter-Agent ohne Vorwissen und Astra blind „KI-Standard oder Agentur?“ und „ähnelt einer anderen App?“ – nur „Agentur“/„nein“ besteht.
- Abstand zum Marktführer (Gauth, Start = Kamera mit Löser-Ergebnis): Platz 1 je Bildschirm ≥ 4 von 6 sichtbaren und ≥ 3 von 6 Aufbau-Punkten anders.


# Rotstift (Korrekturhilfe)

**Zweck:** Hausaufgabe, Test oder Klassenarbeit fotografieren und in einer Minute sehen, was richtig ist, mit Punkten,
Notenvorschlag, kindgerechten Erklärungen und passenden Übungsaufgaben.

**Zielgruppe:** Eltern von Schulkindern, Lehrkräfte und Nachhilfe in Deutschland und Österreich. Die Nutzer sind
Erwachsene; die Inhalte sind Arbeiten von Kindern.

| Was | Wert |
|---|---|
| Name | Rotstift (Arbeitsname) |
| Bundle-ID | `com.nielspiter.rotstift` |
| Proxy-ID | `correction` (`proxy/src/recipes/correction.ts`) |
| Abos | `rotstift.premium.yearly` (Vorschlag 29,99 €, 7 Tage gratis), `rotstift.premium.monthly` (5,99 €) (kein Wochenabo, Messlatte A4) |
| Gratis | 3 Korrekturen (unlesbare Fotos zählen nicht) |
| Aufbau | Menü klassisch, Fragebogen mit Abschnitten, Antworten als Zeilen, linksbündig, direkt zur Kamera, Bezahlseite „Vergleich“, Analyse als Liste zum Abhaken, Hochformat-Rahmen, Fahrplan als nummerierte Karten |
| Aussehen | Rotstift-Rot `#C62F3A`, Tinten-Blau `#2D4E9E`, Schrift mit Serifen, Karten mit Rand |

## Eigener Nutzen
- Bis zu vier Seiten pro Arbeit.
- Aufgabe für Aufgabe: Randzeichen wie mit dem Rotstift (Haken, halber Haken, Kreuz), Punkte, Antwort und richtige Lösung.
- Zwei Ansichten: **„Für mich“** (Notenvorschlag als Stempel, Punkte, Fehlerart, Rat für Erwachsene) und
  **„Fürs Kind“** (keine Note, Sterne, ermutigende Erklärung je Aufgabe).
- Note wird auf dem Gerät berechnet: Deutschland 1 bis 6 mit Tendenz, Österreich 1 bis 5, Oberstufe 0 bis 15 Punkte.
  Bestehensgrenze einstellbar (40 bis 60 %), ganzer Schlüssel einsehbar.
- Nachbereitung je Arbeit als Fahrplan: gemeinsam ansehen → Fehler verstehen → drei Übungsaufgaben → nach einer Woche wiederholen.
- Mappe nach Fächern, Lernstand mit Verlauf, Fächer-Schnitt, typischen Fehlerarten und Abzeichen.
- Lernprofile für mehrere Kinder oder Klassen als Tier-Symbole, **ohne Namen**.

## Schutz von Kindern und Daten
- Die App fragt nie nach Namen. Tipp in der Kamera: Namen vorher abdecken. Die KI ist angewiesen, sichtbare Namen nicht zu übernehmen.
- Alles bleibt auf dem iPhone (SwiftData). Fotos werden nur zur Auswertung gesendet und nirgends gespeichert.
- Hinweis überall: Vorschlag der KI, es gilt die Bewertung der Lehrkraft.
- App-Store-Einstufung: 4+; Kategorie Bildung. Nicht für die Kinder-Kategorie gedacht (Nutzer sind Erwachsene).

## Offene Punkte
- Name „Rotstift“ vor dem Start auf Markenrechte und App-Store-Verfügbarkeit prüfen.
- Notenschlüssel unterscheiden sich je Bundesland und Schule; der eingebaute ist ein üblicher Vorschlag.
- Qualität mit echten Fotos von Handschrift prüfen (besonders Grundschule) und den Prompt danach schärfen.
- Später möglich: Schweiz (Noten 6 bis 1), Lehrplan-Themen je Klassenstufe, Klassensatz-Modus für Lehrkräfte.

## 2c. Bedienwege aus 15 Videos (docs/leitbild/videos/Rotstift/ auf cznay1, ausgewertet 14.12., Konto 2)

Brauchbar mit echter App-Oberfläche: Videos 4, 6, 7, 9, 14 (Gauth iPhone/Android 2025/2026), 11–12 (Photomath); 1–3, 5, 8, 10, 13, 15 zeigen nur Store, Web oder Folien.
- **Menüleiste wechselt je Fassung:** 2 Reiter (Home, Profile; V4, V6, V7) → 4 Reiter (Home, Tutor, Library, Profile; V7) bzw. (Home, AI Course, Ask Gauth, Profile; V14 Fassung 2.5.0)
  → 5 Reiter mit Auslöser in der Mitte (Home, Test Prep, Auslöser, Explore, Profile; V9 Android). Das Leitbild ist hier unruhig.
- **Start = Kamera:** Sucher mit „+“-Fadenkreuz, Galerie-Symbol, oben ein „Gift“-Werbeknopf; **Fächer-Karussell über dem Auslöser** (Study, General, Math, History, Biology,
  Physics, Economics, Chemistry, Literature); Auslöser ändert Farbe/Symbol je Fach (V14).
- **Foto → Lösung:** Auslöser → Zuschnitt-Rahmen (Ecken ziehen) → roter Haken-Knopf → Warteanzeige („Brainpower in action“) → Lösung. 2–5 Tipps. Mehrseitig nur
  im Modus „Study“ (bis 10 Seiten, „1/10“, V9), sonst EINE Aufgabe je Foto.
- **Ergebnis:** Zuschnittfoto oben, Modellwahl (Gauth AI / Pro / GPT), „Answer“ fett, nummerierte Schritte, „Helpful/Unhelpful“, „Still feeling stuck? → Send to an expert PLUS“,
  ständige Chatzeile „Ask Gauth…“; Teilen + Lesezeichen oben rechts. Modus „Study“: Study Guide, Flashcards, Quiz, Knöpfe „More detailed/More concise“.
- **Verlauf:** „Q&A History“ im Profil, Library-Reiter, Lesezeichen je Lösung.
- **Bezahlseite:** im Profil als Karte „Gauth PLUS 3-Day Free Trial – US$0 Upgrade“, Vergleich Free/PLUS (Unlimited Top Models, Elevated Accuracy, 24/7 Tutor Help);
  Gratis-Grenze nirgends als Zahl (V3, V4, V7). Keine Fremdwerbung gesehen. Kein Fragebogen beim Start (V4, V7, V9, V14).

## 2d. Funktionsliste Gauth gegen Rotstift (haben / besser / bewusst nicht)

| Gauth-Funktion | Rotstift |
|---|---|
| Start direkt in der Kamera | haben |
| Fächer-Karussell über dem Auslöser | **besser:** Fach wird erkannt, nur bei Unsicherheit gefragt (kein Tipp nötig) |
| Zuschnitt auf eine Aufgabe | bewusst nicht: ganze Seite, Aufgaben werden einzeln erkannt |
| Mehrere Seiten (nur Study, 10) | haben: bis 4 Seiten je Arbeit in jedem Modus |
| Lösung mit Schritten | bewusst nicht als Standard: **Wertung je Aufgabe** (Haken/halb/Kreuz), Lösung nur auf Tippen |
| Modellwahl (AI / Pro / GPT) | bewusst nicht (verwirrt Eltern) |
| Chat „Ask Gauth…“ | haben: „Frag nach“ je Aufgabe |
| Experte/Live Tutor gegen Aufpreis | bewusst nicht (kein Personal, keine Videochats mit Kindern) |
| Study Guide, Flashcards, Quiz | **besser:** 3 Übungsaufgaben genau zu den eigenen Fehlern, Übungsblatt zum Ausdrucken |
| Verlauf/Library, Lesezeichen | **besser:** Mappe nach Fächern + Lernstand mit typischen Fehlern |
| Note / Punkte | nur Rotstift: Notenvorschlag nach Landesschlüssel (DE/AT/Oberstufe) |
| Ansicht fürs Kind | nur Rotstift: „Fürs Kind“ ohne Note, ermutigend |
| Konto/Anmeldung, Web | bewusst nicht zum Start (alles auf dem iPhone); 2. Schritt: iCloud-Abgleich, „Mit Apple anmelden“ |
| Gratis-Grenze unklar, Probezeit-Abbuchung | **besser:** „3 Korrekturen gratis“ sichtbar, Erinnerung vor Ende der Probezeit |
| „Gift“-Werbeknopf in der Kamera | bewusst nicht |

Astra soll diese Liste gegenlesen (fehlt etwas?) – mit dem Entwurfsauftrag.

## 3. Was Rotstift davon nimmt und was nicht
