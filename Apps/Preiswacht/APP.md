# Preiswacht (Projekt-id preisalarme)

Preisalarm für jeden Preis: Foto vom Preisschild oder Bildschirmfoto, Shop-Link oder Hand-Eingabe → Wunschpreis → Mitteilung.
Nachkauf-Wache: nach dem Kauf weiter beobachten, Geld zurück bei Preissenkung innerhalb der Frist.
Leitbild: idealo (Preiswecker), Keepa (Preisverlauf). Zweig: claude/preisalarme-leitbild. Konto 2.
Daten: Liste lokal (SwiftData); Foto zur Auswertung über Proxy (Rezept proxy/src/recipes/preiswacht.ts); Preisabruf direkt vom iPhone beim Shop.
Neue Fassung (Test), oberste Wache: der Verlauf als Treppenlinie (`Preislinie`) mit echter Zeitachse und zarter Fläche bis auf das gelbe Band. Unten ist der
Wunschpreis, 1 € überall gleich hoch; alle Preise sind zu sehen. Beschriftet sind der erste Preis, der höchste an seiner Spitze (nur wenn
er weder der erste noch der letzte ist) und der letzte mit „noch 1,90 €“. Der erste Tag steht neben dem ersten Preis, „heute“ im flachen gelben Band genau unter dem Endpunkt.
Kommt gleich nach dem Anfang eine höhere Stufe, steht der erste Preis mit Tag in der Fläche unter dem Anfang der Linie (ohne Platz dort: oben, mit feinem Strich); auf dem iPhone SE steht ein dritter weiterer Preis statt der Schlusszeile, wenn er ganz passt und das Bild nicht kleiner wird. Die Linie endet an dem Tag, bis zu dem der Preis bestätigt ist. Beim Treffer steht der Preis im Titel, der Knopf zum Shop kommt gleich unter dem Bild, bei sehr großer Schrift davor.
Die anderen Wachen: Name, heutiger Preis, was noch fehlt und eine kleine Treppe aus den echten Preisen über der gelben Linie (`Naehe`, gemeinsamer Maßstab); den
Wunschpreis nennen die Seite der Wache und VoiceOver.
Zurück zu den Balken: `Preisbild.hier`, für Fotos `-shotPreisbild balken`.
