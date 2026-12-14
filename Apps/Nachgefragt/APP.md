# Nachgefragt (Arbeitsname, Projekt-id „kichat“)

**Zweck:** KI-Helfer für Menschen ab 60: Frage sprechen oder Foto zeigen, kurze große vorgelesene Antwort; Betrugs-Check für verdächtige Nachrichten.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.nachgefragt` (Vorschlag) |
| Proxy-ID | `askhelper` (`proxy/src/recipes/askhelper.ts`, folgt) |
| Abos | Vorschlag 4,99 €/Monat, 39,99 €/Jahr; gratis 3 Fragen am Tag |
| Daten | Frage (Text/Foto) an den KI-Anbieter über den Proxy; Verlauf nur auf dem Gerät |
| Zweig | `claude/kichat-leitbild` |

## App-Gerüst (erste Fassung, 14.12.2026)

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.nachgefragt` |
| Proxy-ID | `askhelper` (Text ohne Foto erlaubt, bis zu 4 Fotos) |
| Abos | `nachgefragt.premium.monthly` (4,99 €), `nachgefragt.premium.yearly` (39,99 €), kein Wochenabo |
| Gratis | 3 Fragen am Tag (eigener Zähler `DailyAllowance`), mit Abo faire Grenze 40 am Tag (Annahme, noch ohne Kostenmessung) |
| Aufbau | eigenes Menü unten mit drei Wörtern (Fragen · Betrugs-Check · Meine Zettel), Profil oben rechts, riesiger Sprechknopf |
| Aussehen | alle Farben, Schriften, Maße in `Sources/Style.swift` (`Look`); Grundstil wird nach der Abstimmung nur dort eingesetzt |
| Texte | 8 Sprachen, erzeugt mit `texte/texte.py` (dort ändern, dann ausführen) |

Daten: Frage als Text und gezeigte Fotos gehen über den Proxy an den KI-Dienst. Gesprochene Fragen werden auf dem iPhone
in Text umgewandelt (`requiresOnDeviceRecognition`); kann das iPhone die Sprache nicht ohne Internet, bittet die App ums Schreiben.
Zettel liegen als JSON in Application Support, Einstellungen und Vertrauensperson in den Einstellungen des iPhones.

Offene Punkte:
- Tagesgrenze im Abo (40) nach der ersten Kostenmessung des Rezepts prüfen (Bauhandbuch Schritt 4).
- „Nochmal einfacher“ und „Ausführlicher“ zählen je als Frage (jede kostet einen KI-Aufruf); steht unter den Knöpfen.
- Kern-Texte (Bezahlseite, Profil-Blöcke, Zustimmung des Kerns) gibt es nur auf Deutsch und Englisch und in der Du-Form.

## Wünsche an den Kern

1. `TabShell`: Reiter-Wörter auch bei den Bedienungshilfe-Schriftgrößen zeigen (heute nur Symbole); deshalb eigenes Menü.
2. Antwortsprache für die KI als Einstellung (`AppLanguage.current` liest nur `Locale.preferredLanguages`); die App setzt dafür
   `AppleLanguages` nur für sich selbst.
3. Gratis-Zähler je Tag im `AccessGate` (heute nur Gesamtzahl), dann kann die App ihren eigenen Zähler weglassen.
4. Kern-Texte in FR, ES, IT, PT, NL, PL und wahlweise in der Sie-Form.
5. Zustimmungs-Bildschirm (`AIConsentView`) öffentlich machen, damit Apps ohne `ScanFlowView` ihn nutzen können.
