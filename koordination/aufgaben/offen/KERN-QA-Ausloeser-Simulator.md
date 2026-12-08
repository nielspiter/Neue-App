# KERN-QA-Auslöser Foto-Auslöser im Simulator für UI-Tests (Kern-Wunsch, niedrige Dringlichkeit)

| Feld | Inhalt |
| --- | --- |
| Ziel | Im Simulator lässt sich der Foto-Ablauf mit einem Startschalter (z. B. `-qaShutter YES`) ohne echte Kamera durchtippen: Der Auslöser ist bedienbar und liefert das Beispielfoto (`QA.shotPhoto`) wie ein aufgenommenes Bild. So lassen sich Tipper bis zum gespeicherten Eintrag als UI-Test zählen. Nutzen für alle Apps. |
| Abnahmekriterien | (1) Ohne Schalter verhält sich `CaptureView`/`Camera` genau wie heute (Kern-Test). (2) Mit Schalter ist der Auslöser aktiv, `capture` gibt das Beispielfoto zurück, keine Kamera-Abfrage. (3) Der Schalter wirkt nur in Debug/Simulator bzw. mit `-shotStage`/QA-Weg, nie in Release. (4) Kern-Tests grün, App-Bau mindestens GainPlate und Wiederwert grün. |
| Eingaben | `Packages/PhotoCore/Sources/PhotoCore/Capture/CaptureView.swift:319` (`.disabled(camera.status != .ready \|\| isCapturing)`), `Capture/Camera.swift:84–85` (`-shotCameraPreview` ohne Abfrage, `status` nie `.ready`) und `Camera.swift:203` (`capture`). Vorbild: `-shotCameraPreview` (#409). Anlass: GainPlate Lücke 2 der Bewertung 8.12. 19:45 (Tipper messen); Befund Konto 1, 8.12. 23:17. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | Keine. Kern-Strang (`vw10q6`) nimmt es, wenn Macs frei sind. Wiederwert hat bei Macs Vorrang. |
| Bearbeiter und Prüfer | |
| Ergebnis | |

Hinweis: Danach könnte GainPlate einen UI-Test „Foto = 3 Tipper“ bauen (`Apps/GainPlate/UITests`, eigenes Schema, nicht in der CI; Entscheid Koordinator 8.12. 23:18: UI-Tests bleiben außerhalb der CI).
