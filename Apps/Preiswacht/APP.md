# Preiswacht (Projekt-id preisalarme)

Preisalarm für jeden Preis: Foto vom Preisschild oder Bildschirmfoto, Shop-Link oder Hand-Eingabe → Wunschpreis → Mitteilung.
Nachkauf-Wache: nach dem Kauf weiter beobachten, Geld zurück bei Preissenkung innerhalb der Frist.
Leitbild: idealo (Preiswecker), Keepa (Preisverlauf). Zweig: claude/preisalarme-leitbild. Konto 2.
Daten: Liste lokal (SwiftData); Foto zur Auswertung über Proxy (Rezept proxy/src/recipes/preiswacht.ts); Preisabruf direkt vom iPhone beim Shop.
Neue Fassung (Test), oberste Wache: der Verlauf als Treppenlinie (`Preislinie`) mit echter Zeitachse und zarter Fläche bis auf das gelbe Band. Unten ist der
Wunschpreis, 1 € überall gleich hoch; alle Preise sind zu sehen. Beschriftet sind nur der erste Preis und der letzte mit „noch 1,90 €“. Das Band ist schmal;
direkt darunter stehen die beiden Tage (der letzte mittig unter dem Endpunkt) und rechts „Ihr Preis 75 €“. Beginnt gleich neben der ersten Stufe eine höhere,
steht der erste Betrag unten beim Tag. Die Linie endet an dem Tag, bis zu dem der Preis bestätigt ist. Beim Treffer steht der Preis im Titel, der Knopf zum Shop kommt vor dem Bild.
Zurück zu den Balken: `Preisbild.hier`, für Fotos `-shotPreisbild balken`.
