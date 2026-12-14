# Auftrag Runde 2: Name und App-Symbol „Preiswacht“ (Arbeitsname) – Erwiderung von Claude auf Astra Runde 1

Deine Runde 1: Platz 1 PricePing (4,5), Platz 2 Prezilo (4), Lowtag 3,5, Dropwatch 3,5.

Prüfung durch Claude (Websuche 14.12.2026):
- **PricePing**: existiert bereits als Preisbeobachtungs-App „PricePing: Price Tracker“ (Shopify App Store, gestartet Juli 2026, auch auf alternativeto.net neben Keepa/Honey gelistet) → gleiche Kategorie, scheidet aus.
- **Prezilo**: keine Treffer (frei), aber Nähe zu Prezi (Präsentation) bleibt; Nutzen nicht selbsterklärend.
- **Lowtag**: keine gleichnamige Marke/App; nächste: LOTAG (US-Marke Kl. 9, Ladegeräte), LOGTAG (Temperatur-Logger). Deine Kritik („low“ = billig, „Low-Tag“ im Deutschen) nehmen wir ernst.
- **Dropwatch**: keine App; Linux-Werkzeug „dropwatch“; App „Drop“ (iPad) und „dips – price drop alert“ ähnlich.

Unsere Gegenposition: Das Preisschild ist das Bildzeichen; der Name soll das Ziel „Wunschpreis erreicht“ tragen, nicht billig klingen. Wir halten „Lowtag“ vorläufig, sind aber offen.

Aufgaben:
1. Bewerte Lowtag, Prezilo, Dropwatch erneut mit diesen Prüfergebnissen (1–5) und nenne, ob du Lowtag mittragen kannst.
2. Schlage höchstens 5 NEUE Namen vor, die den Nutzen „Bescheid, wenn mein Wunschpreis erreicht ist“ tragen, nicht nach Schnäppchen klingen, ≤ 10 Zeichen, in DE/EN/FR/ES/IT/PT/NL/PL gut sprechbar; nenne je Name bekannte Konflikte. Vermeide Price+Ping/Alert/Watch/Drop/Tag-Kombinationen (stark belegt).
3. App-Symbol: Bewerte unsere 3 Entwürfe (SVG unten, 1024×1024) je 1–5 (60-px-Erkennbarkeit, Nutzen, Eigenständigkeit/kein KI-Look, Abstand zu idealo/Keepa/Honey). Claude + blinder Prüfer: Platz 1 „A Kerbe“ (19/25), C 16, B 15.
   Zeichne zusätzlich 2 eigene SVG-Symbole (viewBox 0 0 1024 1024, flach, kein Verlauf) für deinen Platz-1-Namen.
4. Gemeinsames Ergebnis: Nenne Name Platz 1 und Symbol Platz 1, die du mittragen würdest.

## Entwurf a-kerbe
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><rect width="1024" height="1024" fill="#007C89"/>
<!-- Preisschild-Anhänger, gelbe Kerbe = Wunschpreis -->
<path d="M332 214h360l0 0v470l-180 150-180-150z" fill="#FFFFFF"/>
<circle cx="512" cy="330" r="44" fill="#007C89"/>
<rect x="332" y="560" width="360" height="56" fill="#FFCC00"/>
<rect x="276" y="560" width="56" height="56" fill="#FFCC00"/><rect x="692" y="560" width="56" height="56" fill="#FFCC00"/>
</svg>
```

## Entwurf b-treppe
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><rect width="1024" height="1024" fill="#0D1B1E"/>
<!-- Preistreppe: Preis fällt Stufe für Stufe bis auf die gelbe Wunschpreis-Linie -->
<rect x="190" y="690" width="644" height="44" fill="#FFCC00"/>
<path d="M190 290H380V450H570V610H760V690" fill="none" stroke="#4DD0D8" stroke-width="64" stroke-linejoin="miter"/>
<circle cx="760" cy="690" r="64" fill="#FFFFFF"/>
</svg>
```

## Entwurf c-schild-pfeil
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><rect width="1024" height="1024" fill="#FFCC00"/>
<!-- Schräges Preisschild, dessen Spitze nach unten zeigt: "low tag" -->
<g transform="rotate(45 512 512)">
<path d="M352 232h320v400L512 792 352 632z" fill="#0D1B1E"/>
<circle cx="512" cy="340" r="46" fill="#FFCC00"/>
</g>
<path d="M240 830h544" stroke="#0D1B1E" stroke-width="40"/>
</svg>
```
