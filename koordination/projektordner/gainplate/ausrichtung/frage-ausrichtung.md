# Gutachten-Auftrag: Grundausrichtung einer Foto-Kalorien-App (Stand 3.12.2026)

Du bist ein unabhängiger, sehr kritischer Gutachter für Verbraucher-Apps (Gesundheit/Fitness, Abo-Modell). Kein Lob,
keine Höflichkeit. Wo du etwas nicht wissen kannst, sage es. Antworte auf Deutsch, in einfacher Sprache, Markdown.

## Ausgangslage

Ein Einzelunternehmer (kein Entwickler, kein Marketingbudget, Apps werden fast nur von KI-Agenten gebaut) baut eine
iPhone-App mit Arbeitsnamen „GainPlate“. Markt zuerst Deutschland, Österreich, Schweiz, später weitere Länder.
Geplant: Test mit Bekannten über Weihnachten, Store-Start Anfang Januar 2027.

**Was die App heute ist (rund 52.000 Zeilen Swift, sehr großer Funktionsumfang):**
- Positionierung: nur für Erwachsene, die **zunehmen oder Muskeln aufbauen** wollen. Ziel = Kalorienüberschuss.
- Essen per Foto schätzen (KI-Modell über einen eigenen Vermittler, Ergebnis als „ca.“-Zahl mit Hinweis, korrigierbar,
  Rückfrage bei Öl/Soße), dazu Strichcode, Suche (Open Food Facts), Text, eigene Gerichte, Rezepte aus Link,
  Bibliothek, Favoriten, „Oft gegessen“.
- Tagebuch (auch Zeitleiste), Tages- und Wochenansicht, Wochenbudget, Nährwerte inkl. Mikronährstoffe aus Datenbanken.
- Ziele nach MacroFactor-Vorbild: geschätzter Verbrauch aus Waage + Essen, Wochen-Abgleich mit Vorschlag,
  Programm geführt/kooperativ/manuell, Ziele je Wochentag, Eiweiß in g/kg, Phasen Aufbau / Halten / kurz Definieren
  (leichtes Defizit), Trainingstag-Zuschlag, Kalorien-Untergrenze.
- Zunehm-Eigenheiten: Auffüll-Vorschläge („Dir fehlen noch 600 kcal, so geht's am leichtesten“), Weg „wenig Appetit“
  mit persönlichen Appetit-Zeiten, kaloriendichte Ideen, Wochen-Essensplan mit 64 Gerichten und Einkaufsliste,
  Bericht fürs Arztgespräch (PDF), Schutz bei Untergewicht/Essstörungs-Hinweisen.
- Gewicht, Körpermaße, Körperfett, Fortschrittsfotos, Gewohnheiten, Serien, Widgets, Uhr, Siri-Kurzbefehle, Export,
  Sicherung, Apple Health.
- **Alle Nutzerdaten nur auf dem iPhone, kein Konto, kein Server-Speicher.**
- Bezahlmodell: Tagebuch, Hand-Eintrag, Suche, Strichcode, Gewicht, Verlauf **für immer kostenlos**. Foto-/Text-Schätzung
  nur im 14-Tage-Test und mit Premium (5,99 €/Monat, 30,99 €/Jahr), faire Tagesgrenze 5 (Test) / 8 (Abo) Fotos.
  Fotokosten etwa 0,5–0,8 Cent je Bild.
- Bisheriger Maßstab: „alle Funktionen von MacroFactor + beste Ideen von Cal AI, Bulkr u. a. + Alleinstellung“.
- Problem nebenbei: Der Name „Gainplate“ ist im App Store schon an eine fremde App derselben Nische vergeben,
  ein neuer Name ist ohnehin nötig.

## Die Zweifel des Inhabers (sinngemäß)

1. Cal AI lässt beim Start **Abnehmen oder Zunehmen** wählen. Damit kann Cal AI alles, was die Zunehm-App kann. Eine App
   nur fürs Zunehmen „versperrt eine Richtung“ und ist womöglich nur eine eingeschränkte Fassung von Cal AI.
2. Kraftsportler wissen ohnehin, dass sie einen Überschuss von etwa 300–500 kcal brauchen; das ist Grundwissen und
   braucht keine KI. Die App dient im Kern dem Erfassen der Nahrung. Gespräche mit zwei Fitness-Influencern: einer hält
   eine Zunehm-App für unnötig, der andere hat sich MacroFactor geholt.
3. Mehr Fitness-Fokus (z. B. Trainingsvideos) wäre sehr viel Arbeit und würde den Fokus „Kalorien-App“ verwässern.
4. Ein allgemeiner Kalorienzähler hat einen viel größeren Markt (Abnehmen + Zunehmen), aber riesige Konkurrenz mit viel
   Marketing und Influencern. Vielleicht über den Preis oder über einzelne Länder?
5. Design: Das ruhige, Apple-hafte Design von Cal AI gilt ihm als Maßstab; zugleich wirkt das eigene Design Cal AI
   schon zu ähnlich (z. B. Wochenansicht mit Tagesbalken). Er will einen Mittelweg aus 3–5 Apps, damit nichts kopiert wirkt.

## Marktfakten (öffentliche Quellen, teils Schätzungen Dritter, bitte selbst gewichten)

- Cal AI: laut eigener Angabe > 15 Mio. Downloads und > 30 Mio. $ Jahresumsatz in unter zwei Jahren (TechCrunch,
  2.3.2026); seit Dez. 2025/März 2026 im Besitz von MyFitnessPal, bleibt eigenständige App. Wachstum fast nur über
  TikTok/Instagram-Influencer, Werbeausgaben laut Fallstudie über 1 Mio. $/Monat. US-Preis ca. 29,99 $/Jahr, Foto nur
  bezahlt, kurzer Test. Store 4,8 Sterne, aber geschriebene Bewertungen Okt. 2026 nur 2,94 (Hauptklagen: Genauigkeit
  bei gemischten Gerichten, Bezahlschranke nach dem Fragebogen, Abo-/Kündigungsärger). Apple nahm Cal AI im April 2026
  kurz aus dem Store (irreführende Bezahlseite). Bericht über ein Datenleck mit > 3 Mio. Datensätzen (März 2026).
- MyFitnessPal: größte Datenbank, Redesign April 2026 mit Nutzer-Ärger, Strichcode hinter Bezahlschranke, Werbung.
- Yazio (Erfurt): Marktführer im deutschsprachigen Raum, rund 450.000 Bewertungen im DE-Store, Jahres-Zugänge ca.
  24–84 €, Ende 2025 rund 1,2 Mio. aktive Nutzer in DE, Umsatzspitze im Januar. Positionierung Abnehmen.
- Weitere im DE-Store: Fddb, Lifesum, Foodvisor, MacroFactor (teuer, ca. 12 $/Monat, für ernsthafte Sportler,
  adaptiver Algorithmus, inzwischen auch Foto-KI), Cronometer, Lose It.
- Laut App-Store-Beschreibungen (DE, 3.12.2026) werben **Yazio und Fddb ausdrücklich auch mit „Zunehmen/Muskelaufbau“**,
  MacroFactor mit „lose, maintain, gain“. Cal AI, Lifesum, Foodvisor nennen nur Abnehmen bzw. „Traumkörper“.
  Alle sechs geprüften Apps (Cal AI, Yazio, Lifesum, Fddb, MacroFactor, Foodvisor) melden laut Apples Datenschutz-Angaben
  Daten zum Tracking bzw. mit dem Nutzer verknüpfte Daten; Yazio und Foodvisor zeigen Werbung im Gratis-Teil.
  DE-Preise: Cal AI u. a. 34,99 €/Jahr, Yazio Pro ca. 24–84 €/Jahr, Lifesum bis 99,99 €/Jahr, Fddb 19,99–39,99 €/Jahr,
  MacroFactor 71,99 $/Jahr (US), Foodvisor ca. 48 €/Jahr.
- Reine Zunehm-Apps: viele kleine, junge Apps (Bulkr aus Deutschland, Vulk, The Weight Gain App, Bulk AI, Gainplate);
  belastbare Umsatzzahlen für die Nische fehlen. Zunehmer nutzen heute oft Abnehm-Apps.
- App Store: Eigene Produktseiten (Custom Product Pages) können inzwischen Suchbegriffen zugeordnet werden, d. h. eine
  App kann für „zunehmen“ und „abnehmen“ unterschiedlich auftreten (bitte prüfen, ob das stimmt).

## Die Wege, die wir sehen

- **A – Zunehm-App bleiben, aber schärfen** (Aufbau-Spezialist; ohne oder mit Trainingsinhalten).
- **A+ – Zunehmen + Fitness** (Trainingspläne/-videos dazu).
- **B – Allgemeiner Kalorienzähler** (Abnehmen, Halten, Zunehmen) auf Cal-AI-Niveau oder besser, evtl. Mischung aus
  Cal AI (schnell, einfach) und MacroFactor (adaptiv, gründlich), mit Wunsch-Funktionen der Cal-AI-Nutzer.
- **C – Mittelweg**: eine App für alle Ziele, aber mit klar eigener Haltung (z. B. „privat, ehrlich, ohne Konto,
  Tagebuch gratis“) und Aufbau/Zunehmen als besonders starkem Modus; getrennte Store-Auftritte je Ziel.
- (D – zwei getrennte Apps, Zunehmen und Abnehmen: wir vermuten Ärger mit Apple-Regel 4.3.)

## Deine Aufgaben

1. **Was an den Zweifeln stimmt und was nicht.** Gehe jeden der fünf Punkte einzeln durch.
2. **Echter Mehrwert**: Was könnte diese App gegenüber Cal AI, MyFitnessPal, Yazio und MacroFactor so bieten, dass ein
   Mensch wechselt UND zahlt? Trenne „echt und prüfbar“ von „klingt gut“. Ist „nur lokal, kein Konto“ in DACH ein
   Kaufgrund oder nur ein Nebenargument?
3. **Marktpotenzial je Weg** (A, A+, B, C, D): grobe Größenordnung zahlender Nutzer und Umsatz in DACH im ersten Jahr
   ohne Werbebudget, und mit kleinem Budget; wie man ohne Influencer-Millionen Nutzer bekommt (Suche im Store,
   Länder, Preis, Nischen-Einstieg). Sage offen, wo du nur schätzt.
4. **Aufwand je Weg**, ausgehend von der beschriebenen App (was bleibt, was kommt dazu, was muss neu geprüft werden,
   besonders Schutz bei Essstörungen/Untergewicht beim Abnehmen, Texte, Store, Name). Grob in Arbeitstagen eines
   KI-Bauteams und als Risiko für den Start Anfang Januar.
5. **Deine Empfehlung** mit Begründung und den drei Bedingungen, unter denen du sie umwerfen würdest. Was sollte am
   Soll-Konzept konkret geändert werden (streichen, umbenennen, neu ordnen, neu)?
6. **Design ohne Kopie**: Welche 3–5 Apps würdest du für einen eigenständigen Mittelweg nehmen und was jeweils? Welche
   Muster sind Branchenstandard (dürfen ähnlich sein) und welche wirken als Kopie von Cal AI (zu vermeiden)?
7. **Was der Inhaber noch selbst prüfen sollte** (z. B. welche Konkurrenz-App er filmen sollte, welche Frage er
   Menschen stellen sollte), höchstens fünf Punkte.

Gliederung der Antwort:
## Kurzurteil in fünf Sätzen
## 1. Die Zweifel: stimmt / stimmt nicht
## 2. Echter Mehrwert
## 3. Marktpotenzial je Weg (Tabelle)
## 4. Aufwand je Weg (Tabelle)
## 5. Empfehlung und Änderungen am Soll
## 6. Design-Mittelweg
## 7. Was der Inhaber prüfen sollte
