# Leitbild Grünteller

**Leitidee:** Ein weißer Teller mit sechs Plätzen. Was du isst, liegt als dein eigenes Foto darauf; was noch fehlt, ist ein leerer
Platz, kein Fehler. Derselbe Teller trägt jede Seite: Einstieg, Kamera, Ergebnis, Woche, Verlauf, Einkauf, Richtwerte, Bezahlseite.

**Reihenfolge der Felder** (überall gleich, oben beginnend im Uhrzeigersinn): Protein, B12, Jod, Calcium, Omega-3, Eisen.

**Sprache des Tellers**
- Feld voll = „gut“, kleineres Stück = „etwas“, graue Mulde = „noch Platz“. Überall diese drei Wörter.
  In der neuen Gestaltung gilt für alle sechs Stücke: gefüllt bis zur Kante = „gut“, halbe Höhe = „etwas“, leer = „noch Platz“. Solange etwas
  fehlt, zeigt eine graue gestrichelte Linie, bis wohin ein volles Stück reicht. Namen und Stufen stehen immer waagerecht, nie gebogen.
- Nur die Füllhöhe zeigt die Menge. Foto oder Grün ist keine zweite Aussage: Grün füllt, wo es kein Foto gibt. Woher die Angabe kommt
  (aus dem Foto erkannt, angenommen, ohne Foto eingetragen, abgehakt), steht im Blatt des Nährstoffs. Keine Legende, keine Haken im Feld.
- Leere Seiten zeigen einen blassen Teller mit Beispielfotos und dem Wort „Beispiel“.
- Fragebogen: Der Teller bleibt oben, das gefragte Feld ist umrandet, die Antwort füllt es (Richtwert als Zahl, Ergänzung als Fläche).
- Am Wochenteller steht an jedem Feld der Stand. Ein Tipp nennt zuerst, was das Feld füllt: Mahlzeit und
  Beitrag oder die abgehakte Ergänzung.
- Schwarzes Pluszeichen = der eine Platz, der als Nächstes zu füllen ist. Schwarzer Rand = um dieses Feld geht es gerade (Fragebogen,
  Nährstoffblatt); im Verlauf mit Namen das Feld, das vier Wochen leer blieb. Nie ein Füllstand.
- Am Ergebnis zeigt jedes Feld die Stelle im Foto, an der die stärkste Quelle liegt. Kennt die Auswertung die Lage nicht, bleibt das ganze Foto.
- Einkauf und Nährstoffblätter: kleine Fotos nur, wo genau dieses Lebensmittel zu sehen ist (`FoodPhoto`), sonst nur Text.

**Farbe** (`Sources/Style.swift`): Porzellan und Tinte. Seite Weiß `#FFFFFF`, dunkel `#0E0F13`; Schrift und Hauptknopf Tinte `#14161B`,
dunkel umgekehrt. Grün `#BFE08F` (Feld) und `#74B72B` (Haken, Schalter) ist die einzige Buntfarbe. Alles andere Bunte kommt aus den Fotos.

**Unterseiten mit Eingaben** (Angaben, Erinnerungen, Einstellungen, Ohne Foto): zarter Grund `Gruen.ground`, Zeilen `Gruen.row`. Der Teller oben
antwortet auf die Eingabe: grün, was eine Ergänzung deckt; beim Eintragen füllt er sich mit. Der Weg im Verlauf ist eine Aussage zur besten
Woche und deren Teller mit Fotos, keine Schrittliste. Seiten, die man schließt, haben denselben Kopf (`ClosingHeader`): große Überschrift
links, runder Knopf rechts, 20 Punkt Rand. Das gilt auch für die Zustimmung (`PlateConsent`, Wortlaut des Kerns).

**Zutaten ohne Foto:** Jedes Feld zeigt die eine Zutat, die den Nährstoff liefert, als Bild bis an den Rand. Gibt es kein Bild davon (Drink,
Tofu, Öl), steht ihr Name auf neutraler Füllung. Nie ein anderes Essen als das eingetragene.

**Schrift:** Systemschrift. Eine große Überschrift je Seite, die einen Satz über den Teller sagt.

**Verbote**
- Keine Ampelfarben, kein Rot, kein Gelb, keine Prozentzahlen auf dem Teller, nie „Mangel“.
- Grün nie als Schrift, Knopf oder Schmuck: nur Felder ohne Foto, Haken und Schalter.
- Keine Farbe je Nährstoff, keine Verläufe, keine Karten mit Schatten. Schatten hat nur der Teller.
- Keine Zahl für Jod, B12, Calcium oder Omega-3 aus einem Foto; Protein und Eisen nur als Spanne.
- Beispielteller immer als Beispiel kennzeichnen, nie als Teller des Nutzers ausgeben.
- Ein Hauptknopf je Seite. Kein zweiter schwebender Kamera-Knopf.
