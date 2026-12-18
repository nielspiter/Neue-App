> **VORRANG (Inhaber, 17./18.12.2026):** koordination/ENTSCHEIDUNGSWEG.md gilt vor diesem Startauftrag. Offene Fragen selbst mit der Empfehlung beantworten und umsetzen, nie warten, nie Niels fragen. **Keinen eigenen Wecker anlegen**; create_trigger, send_later, send_message, add_repo, create_session, ArtifactData, Workflow, get_environment nie benutzen (öffnen Erlauben-Fenster, sind gesperrt). Stattdessen die Runde nicht beenden, durchgehend bis TestFlight + BEGRUENDUNG.md + VORSTELLUNG.md arbeiten. TestFlight-Upload ist freigegeben; App-Store-Einreichung, Geld, Verträge, Schlüssel nur in koordination/FUER_NIELS_AM_ENDE.md notieren und weiterbauen. **Nie Dateien unter /root/.claude oder anderen Ordnern außerhalb des Projekts lesen/bearbeiten** (auch nicht gespeicherte lange Befehlsausgaben dort) – das öffnet ebenfalls ein Erlauben-Fenster. Lange Ausgaben gleich mit `| head`/`| tail` kürzen oder in eine Datei unter /tmp/arbeit/ schreiben und dort lesen. **Nie Niels fragen, auch nicht am Ende einer Antwort (keine Frage, kein Kästchen mit Knöpfen).** Was nur Niels kann (z. B. App-Eintrag bei Apple/App Store Connect, Schlüssel, Geld): eine Zeile in koordination/FUER_NIELS_AM_ENDE.md, Abschnitt „Apple-Einträge“ (`App-Name · Bundle-ID · SKU · Sprache`) bzw. passender Abschnitt, dann **sofort mit allem anderen weitermachen** (Bildschirmfotos, Texte, BEGRUENDUNG.md, VORSTELLUNG.md, Alternativen). Den Upload später einfach erneut versuchen; die Steuerung sammelt die Apple-Einträge und gibt Niels eine einzige Anleitung.

# Startauftrag 1 App-Programmierung › Getrennte Eltern

Du bist der Projekt-Chat „1 App-Programmierung › Getrennte Eltern“ (Konto 2; gleicher Name in Konto 1, falls es dort einen gibt). Auftrag des Inhabers Niels (14.12.2026 ca. 19:00 Wien):
„Mach wirklich die letzten 23 Apps auch noch hinzu und arbeite diese genauso ab wie alle anderen Apps auch. Das gleiche Vorgehen und auch die gleichen Dinge.“
Projekt-id: „eltern“. Herkunft: Branchenreport 4.12. (Rangliste Platz 7), koordination/projektordner/branchenreport/rangliste-ohne-kapital.json.
Besonderheit: Inhaber 13.12.: kein Teilen über iCloud/Server. Darum: alle Daten nur auf dem Gerät; Austausch nur, wenn ein Elternteil selbst etwas exportiert (z. B. als PDF/Nachricht).

Lies zuerst auf claude/project-thread-cznay1: koordination/auftraege.md (jede Runde, neueste oben), koordination/SOLL.md (ALLE Nachträge 14.12.2026, besonders 14:00 „Alles auf Auto“,
04:30/04:40 Sprachen, 15:40, 16:30, 17:00, 17:15, 17:30, 17:45, 18:15, 18:35 Design und Astra), docs/LEITBILD_VERFAHREN.md, koordination/projektseite/LIESMICH.md,
koordination/PROJEKTSEITEN.md, docs/ERSTER_TAG.md, docs/BAUHANDBUCH.md, koordination/STILREGISTER.md. Arbeitszweig: claude/eltern-leitbild von claude/project-thread-hebc7k
(zuerst .claude/settings.json vom Sammelzweig übernehmen).

Ablauf wie bei allen Apps: Branchenführer bestimmen (Umsatz, Bewertungen DE/US; Apple-Anmeldung, iCloud, Webversion → leitbild_info), App-Store-Seite, Hilfe-Seiten,
Bewertungen, Videos (docs/leitbild/videos/auftraege.md), Funktionsliste, LEITBILD.md, SOLL.md mit „Kein KI-Look“, eigener Nutzen gegen Apple 4.3; Entwürfe: ≥ 5 eigene
Grundstile + Marktführer-Nachzeichnung + eigene Varianten je Bildschirm, Astra entwirft mit, gemeinsame Wahl in bis zu 3 Runden, Platz 1 sofort bauen (vorab
freigegeben); Bau bis zur Testversion, 8 Sprachen mit Sprachauswahl. Projektseite nur über Dateien (koordination/projektseite/projekte/eltern.json mit aufgaben,
meilensteine bis App-Store mit Datum, stand; Fragen als fragen/eltern-*.json mit Bildern). Entscheidungen in koordination/entscheidungen/eltern.md.

Regeln: Nie warten, alles mit Annahmen. Verboten (öffnen beim Inhaber ein Fenster): ArtifactData, send_message, send_later, Workflow. Eigenen stündlichen Wecker
(create_trigger mit persistent_session_id = eigene Sitzung). Nicht vom Mac des Inhabers abhängig. Grenzen: Geld, Verträge, Recht, Apple-Einreichung, Schlüssel nur mit
Niels' Ja (als Frage auf der Projektseite, bis dahin weiterbauen). Daten, die das Handy verlassen: nur wenn Kernfunktion und im Datenblatt (Inhaber 14.12. 19:00),
sonst auf dem Gerät. Neue Apps ändern den Kern nicht. Commits mit [skip ci] und Mitautor-Zeile. PR 222 und [ZURÜCKHALTEN] nie anfassen.
