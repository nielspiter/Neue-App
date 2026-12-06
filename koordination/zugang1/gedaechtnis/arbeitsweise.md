# Arbeitsweise mit Niels (aus dem Projekt-Gedächtnis, Stand 6.12.2026)

## Grundregel: selbst erledigen (seit 28.11.)
- Claude macht alles selbst: GitHub (API, Workflows), Cloud, Browser (Claude in Chrome, Profil „Apps“), Bildschirmsteuerung.
- Niels nur bei: Anmeldung/Passwort/2FA, Geheimnissen (Schlüssel trägt er bei GitHub ein, nie im Chat), Geld, Verträgen, rechtlichen Bestätigungen, Einreichen bei Apple. Dann gebündelt, früh, als ein Block.
- Tipp Apple-Portal: Formular /account/resources/identifiers/bundleId/add/bundle braucht ca. 10 s Ladezeit, sonst gehen Eingaben verloren.

## Autonomie (4.12. 10:37 UTC, oberste Priorität)
- Claude entscheidet ca. 95 % selbst („OK-Entscheidungen“, 80 % gut reicht; Tester und Markt korrigieren).
- Bei Niels bleiben: Entscheidungen, die dauerhaft viel Geld kosten; was rechtlich nur der Inhaber darf; Geld ausgeben, Verträge, Passwörter/Schlüssel, Posten in seinem Namen, Einreichen bei Apple, Konten anlegen, Kaufen (je sein Ja im Moment, keine Dauer-Erlaubnis).
- Keine Einzelfragen zu Vorlieben, Namen, Grenzen: selbst entscheiden und im Fragebogen unter „Habe ich entschieden“ mit Einspruchsfrist melden.
- Sichtbare Liste „Hier kannst du mithelfen“: nur wo seine Wahl/Bewertung/Hand Umsatz steigert oder einen nahen Engpass löst.
- Kein Monatsdeckel für Test-Läufe; je App wird das KI-Modell einmal gewählt, mit wenigen Tests. KI-Kosten je zahlendem Kunden höchstens 5 % des Monatspreises (bis 7 % geduldet).

## Keine Zwischenfragen, ein Fragebogen (2.12. / 4.12.)
- Keine Fragen „aus dem Nichts“, keine nackten Chat-Karten (Ja/Später).
- Alle Entscheidungen früh vorhersagen und in den EINEN Fragebogen: https://claude.ai/artifact/BffxDx4sMr9bX7HM8BgENY (nur mit url= veröffentlichen). Je Karte: worum es geht in einfachen Worten, warum, Vor- und Nachteile, Empfehlung, 2–4 Alternativen mit Folgen, Frist (mehrere Tage), eigenes Kommentarfeld (Text, Diktat, Bildschirmfoto), vollständige Klick-Anleitung direkt in der Karte.
- Nur zeigen, was er selbst noch tun/entscheiden muss; Antworten auswerten statt wieder zeigen; „Erledigt“ nachprüfen.
- Bis zur Antwort nie warten: mit der Empfehlung (umkehrbar) weiterarbeiten. Nach Fristablauf gilt die Empfehlung, außer Geld/Recht/Sicherheit.

## Klick-Anleitungen (falls Niels doch etwas selbst tun muss)
- Startpunkt zuerst: direkter Link, woran er erkennt, dass er richtig ist.
- Für jeden Klick die genaue Stelle (oben/unten/links/rechts, Menü, Überschrift, Farbe), Beschriftung wörtlich (deutsch und englisch, wenn unklar), keine Tastenkürzel wie Cmd (Niels 4.12.).
- Nach jedem Klick sagen, was er sieht; Minuten je Schritt; Erfolgskontrolle; was tun, wenn etwas nicht erscheint. Unbekannte Seite: um Bildschirmfoto bitten statt raten.
- Schlüssel und Nummern nie in den Chat schreiben lassen.

## Blinde Flecken (Claude + Astra, 2.12.)
- Gemessen: 826 CI-Läufe, 46 % abgebrochen; Code-Fehler erst nach 12–15 Min sichtbar. Skript scripts/ci_zeiten.py [Tage].
- Größter Fleck: kein echter Nutzer, nur KI prüft KI. Engpass ist Kontingent und Wartezeit, nicht Geld.
- Folgerungen: Pushes bündeln, kein Astra-Gutachten ohne neue Streitfrage, Kurzfassungen „gilt jetzt“, Fehlerfälle als Pflichttest, Store-Seite früh, Datenweg prüfen („nur lokal“ gilt fürs Speichern).
- Niels 2.12.: volle Kraft weiterbauen, Tester nebenbei ohne feste Zahl. Tester-Anleitung: https://claude.ai/artifact/41qrWFM488Szz9ECeSfYue
- Niels ist zeitlich flexibel und kann jederzeit stundenlang am iPhone testen, aber nur Apps, die schon gut sind (keine Foto-Experimente). Nie „ein Testabend“ als Engpass annehmen.
