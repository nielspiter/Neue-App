# Preiswacht (Projekt-id preisalarme)

Preisalarm für jeden Preis: Foto vom Preisschild oder Bildschirmfoto, Shop-Link oder Hand-Eingabe → Wunschpreis → Mitteilung.
Nachkauf-Wache: nach dem Kauf weiter beobachten, Geld zurück bei Preissenkung innerhalb der Frist.
Leitbild: idealo (Preiswecker), Keepa (Preisverlauf). Zweig: claude/preisalarme-leitbild. Konto 2.
Daten: Liste lokal (SwiftData); Foto zur Auswertung über Proxy (Rezept proxy/src/recipes/preiswacht.ts); Preisabruf direkt vom iPhone beim Shop.
Neue Fassung (Test), oberste Wache: der Verlauf als Treppenlinie (`Preislinie`) mit echter Zeitachse und zarter Fläche bis auf das gelbe Band. Unten ist der
Wunschpreis, 1 € überall gleich hoch; alle Preise sind zu sehen. Beschriftet sind der erste Preis am Anfang der Linie,
der höchste an seiner Spitze (nur wenn er weder der erste noch der letzte ist) und der letzte mit „noch 1,90 €“. Im gelben Band steht „Ihr Preis 75 €“, es ist nur so
hoch wie diese Zeile; darunter stehen nur die beiden Tage. Beginnt gleich neben der ersten Stufe eine höhere, steht der erste Betrag links vor der Linie. Die Linie endet an dem Tag, bis zu dem der Preis bestätigt ist. Beim Treffer liegt der Endpunkt mit hellem Rand auf dem Band, der Preis steht im Titel, der Knopf zum Shop kommt vor dem Bild.
Zurück zu den Balken: `Preisbild.hier`, für Fotos `-shotPreisbild balken`.
