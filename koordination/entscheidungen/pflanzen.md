# Entscheidungen Pflanzen bestimmen
- 19.12.2026 09:20 Entscheidung (Zugang 2): iCloud-Abgleich (P11) zurückgestellt. Empfehlung: gemeinsame Linie „Nutzerdaten nur lokal“ beibehalten, bis Niels die iCloud-Linie freigibt (docs/icloud-ipad-mac.md, GainPlate D315). Alternative: SwiftData + CloudKit mit eigenem Container (braucht Apple-Freigabe). Notiert in FUER_NIELS_AM_ENDE.md.

Format (ENTSCHEIDUNGSWEG.md 3): Zeit Wien · Frage · Alternativen · gewählt + Begründung · Annahme · umgesetzt in. Neueste oben.

## 18.12.2026 · Konto 1 (besitzer) · Durcharbeiten bis TestFlight
- 2026-12-18 10:40 · **Grundstil** · A Lichtblatt (Hellgrau, weiße Karten, weicher Schatten; `Apps/Blattkunde/entwuerfe/leicht/tafeln/lichtblatt.png`), B Haarlinie (reines Weiß, nur Linien; `…/haarlinie.png`), C Kühlbogen (weiß, graue Flächen; `…/kuehlbogen.png`) · **gewählt A Lichtblatt**: Blindprüfung durch Claude-Unteragent ohne Stilnamen 7,5 / 6,5 / 6 von 10; A „am nächsten an Cal AI“, B „zu wenig gegliedert für ältere Nutzer“, C „wirkt wie iOS-Standardliste“. Der frühere Favorit des Entwerfers (B) unterlag. Umgesetzte Verbesserungen aus der Prüfung: Nebentext dunkler (#585E6B, Kontrast > 5:1), Fließtext 15 pt, unten Platz über dem Hauptknopf · Annahme: ja (Niels kann jederzeit B oder C wählen) · umgesetzt `claude/pflanzen-leitbild` 9e3f6f2d; B und C als Schalter im Code (`HerbStyle`, Startargument `-grundstil haarlinie|kuehlbogen`).
- 2026-12-18 10:20 · **Startbildschirm** · A Entwurf „Entdecken“: vier Foto-Plätze (Blatt, Blüte, Stamm, ganze Pflanze) + „Foto aufnehmen“ + Heute + Lichtmesser; B bisheriger Start (großer Knopf, letzter Beleg, Wochenstreifen); C PictureThis-Nachzeichnung (Fotokarten, Banner; `entwuerfe/alt/`) · **gewählt A**: zeigt vor dem ersten Foto, dass mehrere Fotos sicherer machen (eigener Nutzen „ehrliche Sicherheit“), nur Aufgaben von heute statt Wochenraster (ruhiger), Lichtmesser direkt erreichbar · Annahme: ja · umgesetzt 75566db4; B lebt im Garten-Reiter weiter (Wochenstreifen).
- 2026-12-18 10:10 · **App-Ordner umbenennen (Blattkunde → Sepalio)?** · A Ordner bleibt „Blattkunde“, Name nur sichtbar (CFBundleDisplayName); B umbenennen · **gewählt A**: Bundle-ID `com.nielspiter.pflanzen` ist namensunabhängig, Kunden sehen nur „Sepalio“; Umbenennen ohne Mac birgt Bau-Risiko ohne Nutzen (so auch Wegbuch/Kilovia, Paketlotse/Pakuno) · Annahme: ja · umgesetzt: keine Änderung.
- 2026-12-18 10:05 · **Video-Auswertung (Aufgabe 6)** · keine Gemini-Auswertung für PictureThis vorhanden, Video-Bremse 250 $ (14.12. 23:10) · gewählt: Lücke mit vorhandener Websuche (LEITBILD.md) geschlossen, keine bezahlten Videos · Annahme: ja.


- 14.12.2026 19:00 Inhaber: App wird gebaut wie alle anderen (Auftrag „die letzten 23 Apps“).
- 14.12.2026 19:00 Steuerung: Foto geht zur Auswertung an die KI (wie bei den anderen Foto-Apps, Datenblatt).
- 14.12.2026 21:30 Annahme (Konto 1): Branchenführer = PictureThis (DE- und US-Führer laut Rangliste). Arbeitsname „Blattkunde“, Ordner Apps/Blattkunde, Zweig claude/pflanzen-leitbild.
- 14.12.2026 21:30 Annahme: Eigener Nutzen = ehrliche Sicherheit („unsicher → noch ein Foto“), Gift-Ampel Kind/Hund/Katze ganz oben, Garten nur auf dem Gerät/iCloud, keine Bezahlseite vor dem ersten Ergebnis.
- 14.12.2026 21:15 Konto 2 übernimmt (auftraege.md 18:05); Ordner bleibt Apps/Blattkunde (Name später mit Astra).
- 14.12.2026 21:15 Annahme: Platz 1 je Bildschirm = Empfehlung aus Entwürfe v1 (Mittel aus 2 Bewertern), Grundstil Herbarbeleg; vorab freigegeben (SOLL.md 18:15 A), wird nach der Astra-Abstimmung gebaut.
- 14.12.2026 21:15 Annahme: Menüleiste Start · Doktor · [Bestimmen] · Garten · Profil; Herbar als Reiter im Garten; Pilze nie bestimmen; Gift-Zeile und Grundpflege immer gratis.
- 14.12.2026 21:15 Annahme: Preis 3,99 €/Monat, 24,99 €/Jahr, 3 Bestimmungen je Tag gratis, kein Wochenabo (Entscheidung Inhaber vor Veröffentlichung, Hürde).

## 14.12.2026 ~23:10 Wien · Teil 2 (Konto 2) · Bau der Testversion
- Annahme: vorläufiger Name „Specimo“ (Claude-Platz 1, auftraege.md 22:00), Ordner bleibt „Blattkunde“ bis zur Namenswahl (nur einmal umbenennen).
- Annahme: Bundle-ID `com.nielspiter.pflanzen`, Abos `pflanzen.premium.yearly/monthly` (namensunabhängig, damit die Namenswahl nichts bei Apple ändert).
- Annahme: Aufbau-Variante dock | segments | tiles | links | straightToScan | calm | checklist | corners | stepper | outlined | block, solid | grouped | serif, heavy (Abstand ≥ 7 zu jeder App).
- Annahme: App-Texte in Sie-Form (wie Entwurf Platz 1 „Ihr Foto“).
- Annahme: zwei KI-Rezepte `pflanzen` (Bestimmen) und `pflanzen-doktor`; ein gemeinsames Demo-Ergebnis für beide (Kern-Wunsch in APP.md).
- Annahme: Haushalt (Kinder/Hund/Katze) wird nie übertragen; die KI liefert immer alle drei Gift-Einstufungen, die App hebt hervor.
- 2026-12-14 23:30 Wien · Teil 3 · Name **Sepalio** (blinde gemeinsame Bewertung Claude + Astra: Sepalio 4,15 / Folivo 4,10 / Botanomi 4,05; Astra-Rang Botanomi 1, Sepalio 2–3), ohne Rückfrage übernommen (SOLL 19:40). Ersatz Botanomi, Folivo. Apps/Blattkunde/marke/abstimmung-name.md.
- 2026-12-14 23:30 Wien · Teil 3 · Akzent **Veilchen-Violett #6A4BE0** (Tönung #F0ECFD) statt Petrol-Türkis: Fangbuch hatte Petrol 22 s früher reserviert (Doppelung verboten). Symbol umgefärbt.
