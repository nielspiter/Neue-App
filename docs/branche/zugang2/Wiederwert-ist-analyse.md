# Wiederwert: Ist-Analyse Inserat-Erstellung und Börsen-Übergabe (Stand e4wcma @ 59847093, PR 301/302 gemergt)
Pfade relativ zu Repo-Wurzel; Swift unter `Apps/Wiederwert/Sources/`. Alles Börsen-Bezogene nur mit `NewSurface.isOn` (App Store aus: NewSurface.swift:9; TestFlight ab Werk an: NewSurface.swift:17-22).

## 1. Was die KI pro Auswertung liefert
- Schema `proxy/src/recipes/resale.ts:443-480`: item{title, brand, category, size, color, material, audience}, condition{grade, flaws, summary},
  price (Spanne), markets (Preis/Verkaufsdauer je Vinted/KA/eBay, :474, :512), best_market, **listing{title ≤60, description 3-5 Sätze, hashtags}** (:476, :514),
  search_query, tips, evidence (Fundstellen), brand_confidence, known_model u. a.
- **Nur EIN Inserat-Text, keine Fassung je Börse** (:476). Börsen-Unterschiede macht die App nachträglich in `Selling.listing` (Selling.swift:305-345):
  Titellänge 80 nur eBay (:208), Hashtags nur Vinted (:212, :341-343), VB/Festpreis-Zeile nur Kleinanzeigen (PriceKind.swift:23),
  Kategoriezeile nur KA/Vinted, ungeprüft (PlatformCategory.swift:37-38). willhaben/Ricardo/tutti: neutraler KA-Text (BoerseAssistant.swift:237-245).
- Fotos: Prompt sagt „1 bis 4“ (resale.ts:482), App schickt höchstens 3 (Hauptfoto + Etikett + Mangel, Recipe.swift:122-125; ResultForm.swift:48)
  und wertet **sofort nach dem ersten Foto** aus (Recipe.swift:130) → im Normalfall 1 Foto.
- Bleibt leer/Handarbeit: **Preis** (KI-Schätzung geht nie ins Inserat, nur ein vom Nutzer gesetzter: Selling.swift:626-628, :400-404; sonst Lücke
  „Preis ergänzen“, Selling.swift:1411-1413). Marke/Größe/Material nur mit Fundstelle oder Bestätigung (Selling.swift:324-327); Größe sonst Lücke
  bei Vinted/eBay. **Farbe** wird nie übergeben (BoerseAssistant.swift:104-105). Kategorie nur KA/Vinted als Vorschlag, eBay/AT/CH selbst wählen.
  Zustandswörter: eBay, willhaben, Ricardo, tutti keine (Boerse.swift:189, :202, :216, :229); KA/Vinted unbelegt (:163, :181). Paketgröße nur wenn am Teil gewählt.

## 2. Mehrere Artikel
- **Kein Stapel-Erfassen, keine Stapel-Auswertung, keine Sammel-Übergabe.** Eine Kamera-Runde = ein Teil (RootView.swift:59-89).
- Ablauf heute „nacheinander“: Foto (1) → Ergebnis → Preis wählen (1-2) → „Im Stapel ablegen und nächstes Teil“ (1, ItemResultView.swift:163-166, :598-601)
  → nächstes Foto. Danach im Stapel jedes Teil einzeln öffnen, je Teil je Börse eigener Assistent (BoerseAssistantView.swift:34-42); „Nächstes offenes Teil“ (StackView.swift:1060).
- Im Stapel liegt je Teil nur **ein Foto als 640-px-Vorschaubild** (ItemResultView.swift:1473; ImagePrep.swift:20-21). Zusatzfotos gehen nach Verlassen
  der Ergebnisseite verloren (BoerseAssistantView.swift:84-86) → aus dem Stapel heraus nur 1 kleines Foto für die Börse.

## 3. Voreinstellungen je Börse (WW-0070, BoerseSetup.swift)
- Es gibt keine Einstellungen *je Börse*, nur einmal global: Börsenwahl, PLZ, Versand ja/nein, VB ja/nein (BoerseSetup.swift:7-15). Abfrage erst beim ersten „Teilen“ (ItemResultView.swift:979-982).
- Versand: fließt in den Text (Setup schreibt in `Selling.shippingKey`, BoerseSetup.swift:62; Text nimmt ihn, Selling.swift:1465) und als Auswahlzeile in den Assistenten (BoerseAssistant.swift:261).
- **VB: nicht im Text** (Text nimmt nur die Preisart am Teil, Selling.swift:1469). Nur Assistenten-Zeile „Preisart“ und **nur wenn ein eigener Preis gesetzt ist** (BoerseAssistant.swift:247-248); Wort nur bei KA belegt.
- **PLZ: nicht im Text**, nur als Kopierzeile „Ort“ bei KA, willhaben, tutti (Boerse.swift:152, :200, :227; BoerseAssistant.swift:136-137).
- Börsenwahl steuert nur, welche Zeilen die Karte zeigt. Kein Standardpreis-Verhalten, keine Standard-Paketgröße, keine Rückgabe/Zahlart je Börse.

## 4. Übergabe-Wege heute (Tipper grob, ohne Tippen von Text)
**A Teilen-Blatt (Ergebnisseite):** „Inserat teilen“ (1) → ohne Preis erst Sprung zum Preis (ItemResultView.swift:971-976), Preis (1), erneut (1) → beim 1. Mal Einrichtung (~5)
→ Vorschau → „Teilen“ (1) → Ziel-App im Blatt (1-2). Inhalt: Fotos + **ein** Textblock Titel+Beschreibung; Zwischenablage ebenfalls Titel+Text zusammen
(ListingCheckCard.swift:398-401). Danach „<Börse> öffnen“ (1) sichert 1 Foto und öffnet die Einstellseite (ItemResultView.swift:866-883).
Bruchstellen: ob Vinted/KA-App über das Teilen-Blatt überhaupt ein Inserat mit Text+Fotos annehmen, ist unbelegt (Schnittstellen-Bericht cznay1, Z. 134 [U]);
der Gesamttext landet beim Einfügen im Titelfeld → Titel muss von Hand herausgeschnitten werden. Stapel-Weg identisch, aber nur 1 kleines Foto (StackView.swift:886-904).
**B Assistent (WW-0071/73/74):** Karte erscheint auf der Ergebnisseite **erst, wenn das Teil gespeichert ist** (ItemResultView.swift:286-291), also praktisch erst nach dem Teilen-Tipp oder aus dem Stapel.
Börse wählen (1) → „Titel kopieren und öffnen“ (1): legt Fotos in die Mediathek (Recht „nur hinzufügen“ fragen, 1) und öffnet `appLink` (BoerseAssistantView.swift:205-220).
Jedes weitere Feld: zurück wechseln (2) → „kopieren“ (1) → wechseln (2) → Feld antippen + Einfügen (2) ≈ 7 Tipper; Börse wird bewusst nicht neu geöffnet (:222-228).
Auswahlfelder (Kategorie, Zustand, Preisart, Versand, Paket, Farbe) nur ablesen und bei der Börse selbst wählen. Fotos in der Börse selbst auswählen (~N+2).
- Vinted: 5 Kopierfelder (Titel, Beschreibung, Marke, Größe, Preis) ≈ 33 + Fotos ~5 + Kategorie/Zustand/Farbe/Paket ~10 ≈ **45-50 Tipper/Teil**.
- Kleinanzeigen: Beschreibung, Preis, PLZ (Titel setzt KA-KI, BoerseAssistant.swift:67) ≈ 19 + Fotos ~5 + Auswahl ~8 ≈ **30-35**.
- eBay: Titel, Marke, Größe, Beschreibung, Preis ≈ 33 + Fotos + Kategorie/Artikelmerkmale/Versand ohne Wörter ≈ **50+**.
- willhaben/Ricardo/tutti: `appLink` = Startseite (Boerse.swift:205, :218, :231) → Formular erst per Hand suchen, keine Wörter.
Typische Brüche: Einstell-Links aller Börsen unbelegt (`unverified .appLink`, Boerse.swift:163/181/194) → Web statt App oder App-Startseite statt Formular;
Zwischenablage hält nur 1 Feld, iOS-Einfügen-Abfrage je Paste; App-Wechsel verliert ggf. Formularstand; Fotos aus dem Stapel nur 640 px;
ohne eigenen Preis keine Preiszeile (Lücke); alles nur mit neuer Oberfläche.

## 5. Größte Lücken (nach Wirkung) und grober Aufwand
1. **Kein echtes Hinüberschreiben in die Börse**: alles ist Kopieren+Einfügen Feld für Feld (~30-50 Tipper/Teil/Börse). Zielbild „nur OK“ geht nur mit
   offizieller Schnittstelle: einzig eBay (Sell/Trading API, OAuth, Server-Teil; Schnittstellen-Bericht Teil B). Aufwand **groß** (3-6 Wochen inkl. Proxy, Datenblatt, Apple-Prüfung).
   Vinted/KA/willhaben: keine API → bestenfalls bessere Vorausfüllung; Schritte bleiben.
2. **Kein Mehrfach-Ablauf** (Erfassen, Auswerten, Freigeben, Übergeben im Stapel; Matrix Teile × Börsen). Aufwand **mittel-groß** (2-3 Wochen, App-seitig; Kern-Kamera evtl. anfassen).
3. **Preis fehlt standardmäßig** (Schätzung nie übernommen) → jedes Inserat erst „Preis ergänzen“. Voreinstellung „Preis = Mitte der Spanne, VB“ je Börse fehlt. Aufwand **klein** (2-4 Tage).
4. **Keine Text-Fassung je Börse von der KI** (ein Text, App schneidet zu); kein Kategorie-/Merkmal-Mapping für eBay/AT/CH; Farbe nie. Schema + Prompt
   um `listings{vinted,kleinanzeigen,ebay}` und Pflichtmerkmale erweitern: **mittel** (1 Woche inkl. Proxy-Tests).
5. **Fotos**: Stapel speichert nur 1 Vorschaubild (640 px), Zusatzfotos verloren; Auswertung sieht meist nur 1 Foto. Originale speichern: **klein-mittel** (3-5 Tage).
6. **Voreinstellungen wirken kaum**: PLZ/VB nicht im Text, keine echten Einstellungen je Börse (Versandart, Paketgröße, Preisart, Abholung). **Klein** (2-3 Tage).
7. **Assistent zu spät/versteckt**: erst nach Speichern sichtbar; Teilen-Blatt bleibt Hauptknopf, Text dort als ein Block. **Klein** (1-2 Tage).
8. **Einstell-Links und Wörter ungeprüft** (alle Börsen `unverified`); AT/CH nur Startseite. Gerätetest W-12 + Nachpflegen: **klein**, braucht iPhone mit Börsen-Apps.
