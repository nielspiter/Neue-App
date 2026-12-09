# GainPlate: Umbau nach Niels' Soll-Video vom 9.12.2026 (Vergleich GainPlate gegen Cal AI, 12 Min mit Ton)

Quelle: Drive „Mein Film 7-540p30.mov“, ausgewertet über den Workflow „Video-Auftrag (Knopf)“ (Bilder + Ton-Abschrift, verschlüsselt: qa/video/gp-soll-1209-bilder.enc auf hebc7k, Leser-Schlüssel).
Auftrag von Niels: umsetzen ohne Zwischenmeldungen, am Ende automatisch in TestFlight.

## Leitgedanke
Bedienung und Nutzen bleiben auf Cal-AI-Niveau. Aussehen muss aber auf JEDEM Bildschirm erkennbar anders werden („darf nicht nach Kopie oder Diebstahl aussehen“, auch Apple-Regel 4.3). Leicht und modern, aber eigenständig.

## Pakete
1. **Kopfzeile Heute**: GainPlate-Logo (vorläufige Wortmarke/Zeichen) rechts oben; Kopfzeile anders aufgebaut als bei Cal AI (dort Logo links).
2. **Kalender, der an Ort und Stelle aufklappt** (wie Apple-Kalender, ohne Uhrzeiten):
   - Wochenleiste antippen → klappt animiert nach unten zum Monat auf, nochmal → Jahr. Umschalter Woche | Monat | Jahr.
   - Kein Extra-Fenster: Tag wählen passiert direkt in der aufgeklappten Ansicht.
   - Jahresansicht muss lesbar sein (heute: „hässlich, man sieht nichts“): Tage mit Einträgen markieren.
3. **Startseite „Heute“ als Bilanz**, mehrere Untervarianten (Test-Schalter, Standard = A):
   - A „Alles auf einen Blick“: Soll-Kalorien, zugeführt (aufgeteilt auf Eiweiß, Kohlenhydrate, Fett), verbraucht (Schritte, weitere Aktivitäten mit Symbolen, verbrannte Kalorien), verbleibend/Delta farbig (zu viel, zu wenig, im Ziel).
   - B „Zwei Seiten“: Seite 1 Zugeführt (Kalorien + Makros), Seite 2 Verbraucht (Schritte, Aktivitäten, verbrannt).
   - C eigene, grafisch interessante Form (z. B. Waage/Bilanz-Leiste Zufuhr gegen Verbrauch mit Delta).
   - Wasser vorerst ausblenden (zu ähnlich wie Cal AI). Ballaststoffe, Zucker, Natrium testweise ausblenden (Schalter, nicht löschen).
   - Mahlzeiten-Liste („heute eingetragen“) bleibt auf der Startseite.
4. **Menüleiste**: Foto-Knopf in die Mitte (Cal AI hat ihn an Stelle 2). Keine „Gruppe“.
5. **Fortschritt neu und anders gezeichnet** (nicht wie Cal AI): BMI (Skala), Gewichtsverlauf und Fortschritt zum Ziel, Tageskalorien Soll gegen Ist, Energiebilanz zugeführt gegen verbraucht (Tag/Woche), Energieverbrauch. Andere Diagrammformen als bei Cal AI.
6. **Profil**: wesentliche Punkte behalten, Reihenfolge ändern, Namen leicht anders. Keine Instagram/TikTok-Links, keine Gruppe.
7. **Gesamtbild verfremden**: eigene Akzentfarbe, andere Kartenform/Ecken, Ringe teils durch Balken/Halbkreise ersetzen, eigene Abstände. Jeden Menüpunkt prüfen: „Erkennt man sofort Cal AI?“ → dann ändern.

## Abnahme
Tests und CI grün, gezielte Bildschirmfotos der geänderten Seiten (privat-, verschlüsselt), danach TestFlight (macht der Sammelzweig-Strang).

## Hinweise Zugang 1 (9.12., 19:29 UTC)
- Echt: Niels hat das Video im Chat von Zugang 1 selbst als „neue Sollanweisung zur Veränderung der App GainPlate“ bezeichnet. Der Plan oben stammt vom Sammelzweig-Strang; Zugang 1 hat ihn gegen alle Bilder des Videos geprüft (passt); die eigene Ton-Abschrift (vollständig, 12:17 Min) bestätigt den Plan.
- Vorrang: Dieser Umbau geht in GainPlate vor allem übrigen Vorrat. GP-0289/0290 (Suche) bleiben fertig liegen und fahren im ersten Umbau-Nachweis mit.
- Grenzen: keine Bilder, Logos, Texte, Farben oder Anordnungen von Cal AI übernehmen. Ziel ist „erkennbar anders“. Das vorläufige GainPlate-Zeichen ist ein Platzhalter; das endgültige Logo entscheidet Niels.
- Mac-Regel gilt: Nachweise nur auf Go von Zugang 1, nacheinander, 2–3 Pakete gebündelt.
- Ohne Bilder und ohne Schlüssel. Die verschlüsselten Video-Bilder werden für den Umbau nicht gebraucht.
- Ergänzungen aus der eigenen Abschrift (Niels wörtlich sinngemäß):
  - 08:14 „das Bezahlting, das können wir so ähnlich machen“: Die Bezahlseite muss nicht umgebaut werden (Grenzen der ehrlichen Bezahlseite bleiben).
  - 08:18 Auf der ersten Seite soll es „Mahlzeit eintragen“ geben (Knopf oder Eintrag direkt auf Heute, zusätzlich zum Foto-Knopf).
  - 06:52 Ziel bei Variante A: „alles auf einen Blick, dann brauchen wir nicht hin und her“; Delta farbig (zu viel / zu wenig).
  - 10:53 Fortschritt mindestens: BMI, Energieverbrauch, Tageskalorien, Gewichtsveränderung, Gewichtsfortschritt.

## Stand 9.12., 19:55 UTC: Niels wählt zuerst Varianten
- Niels will vor dem Testen je Bildschirm 10 Entwurfs-Varianten sehen und selbst wählen oder abstimmen lassen.
- Entwürfe (7 Bildschirme × 10, mit Rangliste): Artefakt „GainPlate – Varianten je Bildschirm“, https://claude.ai/artifact/9QMz3ZvEWC2VRDPuvcU4yN (privat bei Niels). Erzeugt mit dem Skript von Zugang 1; Platz 1 entspricht jeweils dem gebauten Stand GP-0291 bis GP-0297.
- Bis zur Wahl: kein Mac-Lauf für die beiden GP-Bündel (claude/gp-0289-suchwoerter mit GP-0289–0296, claude/gp-0297-gesamtbild). Beide liegen lokal im GP-Strang.
- Entscheidung Zugang 1 zu Paket 4: vier Reiter (Heute | Mahlzeiten | Foto | Fortschritt | Profil), keine Kern-Änderung.
