# Astra-Runde Store-Texte und Übersetzungen (15.12.2026)

Quellen (auf `cznay1`): `docs/qualitaet/gegenlesen/frage-store-vpn-1.md`, `docs/qualitaet/gegenlesen/frage-uebersetzung-vpn-1.md`.
Astra kannte WireGuard und den Code nicht. Ergebnis: `texte/store_texte.py` → `STORE.md`, `texte/texte_a…f.py` → `Resources/*.lproj` (178 Schlüssel geändert), `PRUEFNOTIZ.md`, `marke/name.md`.

## Store-Texte (frage-store-vpn-1)

| Astra-Punkt | übernommen / verworfen | Grund |
|---|---|---|
| 1 Neue Untertitel, Werbetexte, Beschreibungen (8 Sprachen) | übernommen, ergänzt | WireGuard-Punkt, „IPsec, IKEv2 oder WireGuard“, „Router oder Server“, Markenhinweis eingebaut |
| 1 Namen EN „VPN to Your Router“, FR „VPN vers ton routeur“, ES „VPN a tu red de casa“ | übernommen | genauer; alle ≤ 30 Zeichen (FR genau 30) |
| 1 „Ehrlich gesagt“ → Voraussetzungen / Datenschutz | übernommen | Überschrift weckte Misstrauen |
| 1 „1 Tipp“ streichen | übernommen | im Deutschen mehrdeutig |
| 1 „Einrichtung in fünf Schritten“ | verworfen | gilt nicht für WireGuard (QR-Code); jetzt „Schritt für Schritt“ |
| 1 Sprachenliste am Ende | übernommen (gestrichen) | nicht verkaufsstark, war nicht in allen Sprachen |
| 1 Notbremse → „Kill Switch“ (EN) | verworfen | nicht auf dem Gerät nachgewiesen; stattdessen Astras Ersatz „Disconnect protection“ usw. in App und Store |
| 1 Notbremse DE | DE-Name bleibt | natürliches Deutsch, Astra behielt ihn selbst; Beschreibung jetzt „hilft zu verhindern“ |
| 1 Tagebuch → Connection history / Historial / Cronologia / Histórico | übernommen, App + Store | „Diary/Diario“ klingt nach persönlichem Tagebuch; FR Journal, NL Logboek, PL Dziennik, DE Tagebuch bleiben |
| 1 „Mehrere Zuhause“ → „Mehrere Heimnetze“ (DE) | verworfen | App heißt durchgehend „Zuhause“; Store jetzt „Mehr als ein Zuhause“ |
| 1 Mehrere Zuhause in FR/ES/IT/PT | Kompromiss | App-Wort bleibt, Store ergänzt „(réseaux domestiques)“ usw. |
| 1 NL „thuis“ → „thuisnetwerk“ | übernommen, App + Store | „een thuis“ als Objekt unnatürlich |
| 1 PL „Autoochrona“ → „Automatyczna ochrona“, NL „Auto-beveiliging“ → „Automatische beveiliging“ | übernommen, App + Store | Kunstwort / „Auto“ = Fahrzeug |
| 2 Zeichenzählung | übernommen | Skript prüft weiterhin per assert, neu: kein WireGuard/FRITZ in Name, Untertitel, Stichwörtern |
| 3.1 „geht nichts am Tunnel vorbei“, „Drucker bleiben erreichbar“ | übernommen (entschärft) | absolute Sicherheitsgarantie |
| 3.1 „Datenblatt sagt: keine Daten erhoben“ | übernommen (gestrichen) | Zirkelschluss |
| 3.1 „auch wenn die App geschlossen ist“ (Store) | übernommen (gestrichen) | erst nach Gerätetest bewerben; in der App-Hilfe bleibt der Satz |
| 3.1 MyFRITZ!/DynDNS als Erreichbarkeitsweg | übernommen (gestrichen) | zu optimistisch |
| 3.2 Schreibweise IPsec | übernommen, App + Store | Standard-Schreibweise |
| 3.2 Markenabsatz mit [INHABER] | teilweise | „AVM GmbH“ bleibt (Auftrag), Prüfung als Punkt in PRUEFNOTIZ.md |
| 3.3–3.7 Apple 5.4, Aufklärungsbildschirm, Datenfluss, Review Notes | übernommen als Entwurf | `PRUEFNOTIZ.md` (englische Notiz + Prüfliste); nichts gebaut, nichts eingereicht |
| 3.8 kein Preis, Plus als Einmalkauf, Automatik immer als Plus kennzeichnen | übernommen | Werbetexte nennen „Mit Plus“ |
| 4 Stichwörter je Land | übernommen | WireGuard, FRITZ!Box, VPN, Homevia, NAS, Café, „sicher“ raus |
| 5 Name | nur notiert | `marke/name.md`; Name bleibt Homevia |

## In-App-Übersetzungen (frage-uebersetzung-vpn-1)

| Astra-Punkt | übernommen / verworfen | Grund |
|---|---|---|
| fehlende Verben („then tap …“), Tab-Einbindung PL „w zakładce“ | übernommen | Grammatik |
| „Weg nach Hause“, „klopft an“, „Zuhause antwortet“ | übernommen (nicht DE „antwortet“) | wörtliche Metaphern; DE ist natürlich |
| absolute Aussagen: vertrautes WLAN „kein Tunnel nötig“, „alles über deine Leitung“, „Unbedenklich“, „Internet frei erreichbar“, „Strecke geschützt“, „Kein Tunnel = ungeschützt“ | übernommen inkl. DE | sachlich falsch bzw. zu absolut |
| „nur mit deinem eigenen Router“ / „kein Server“ | übernommen inkl. DE | eigener IKEv2-/WireGuard-Server ist möglich |
| MyFRITZ! in Fehlermeldungen, „Meist ist der Gruppenname falsch“, Shared Secret | übernommen inkl. DE | gilt nicht für IKEv2/WireGuard |
| „Es wurde nichts abgebucht“ | übernommen (gestrichen) | nicht belegbar |
| Apple-ID → Apple Account, „alle Geräte“ → „kompatible Geräte“, Kauf ausstehend | übernommen inkl. DE | Apple-Begriff, genauer |
| „Kein Konto“ → „Kein Homevia-Konto“ | übernommen | Router-/Apple-Konto gibt es |
| „Schon hier gewesen?“ / „Zum ersten Mal hier“ | übernommen inkl. DE | WLAN-Name beweist keinen Ort; Tagebuch löschbar |
| „du warst geschützt“ → „Tunnel aktiv“ | übernommen inkl. DE | ehrlicher, keine männliche Form |
| männliche Anrede PL/PT („Odmówiłeś“, „questionado“) | übernommen | neutral formuliert |
| PL Possessiva groß (Twój …) | übernommen (alle PL-Texte) | Ty-Anrede wie im Store |
| NL „vpn“ → „VPN“, „Wifi-naam“ → „Wifinaam“, „De kenmerk“ → „Het kenmerk“ | übernommen | Einheitlichkeit, Grammatik |
| ES/IT/PT Zustände eines Zuhauses feminin (conectada, connessa …) | übernommen | Bezug „casa“ |
| ES/FR Ein/Aus-Paare, „Couper/Cortar/Chiudi“ → Desconectar … | übernommen | natürliche Gegensatzpaare |
| „von Hand / by hand / a mano / à mão“ | übernommen (EN/ES/PT/FR/IT) | DE „von Hand“ bleibt |
| Remote-ID-Feld kürzer, „leer = Adresse“ | übernommen inkl. DE | zu lang / Formel |
| „Adresse deines Zuhauses“ als Feldtitel → „Adresse deines Routers oder Servers“ | übernommen inkl. DE | klang nach Postanschrift |
| „Bestätige mit Code oder Face ID“, „Nach „Fertig““ | übernommen inkl. DE | Knopf heißt „Fertig – VPN anlegen“, Touch ID |
| `start.sub.since` NL/PL | übernommen | Platzhalter ist eine Dauer, nicht ein Zeitpunkt |
| `check.how.name` „nur Apps mit VPN“ | umformuliert | Homevia bekommt den Namen, weil es ein VPN eingerichtet hat (stimmt für den Code), ohne „nur“ |
| `check.enc.unknown` neu formulieren | verworfen (DE/FR/ES/IT/PL), nur EN/PT/NL geglättet | Ursache ist im Code genau diese (WLAN-Info erst mit VPN-Konfiguration) |
| `setup.error.addressInvalid` (IPv6 braucht keinen Punkt) | verworfen | Prüfung im Code verlangt einen Punkt; Text passt dazu |
| `profile.trusted.current` kürzen auf „„%@“ hinzufügen“ | verworfen | ohne eigene Abschnittsüberschrift ginge „aktuelles WLAN“ verloren |
| DE-Stilfragen („Meine Zuhause“, „Plus gibt dazu“, „Befund“, „in Worten beantwortet“, „Ganze Prüfung“) | verworfen | kein echter Fehler (Auftrag: DE nur bei Fehlern) |
| `check.enc.ok`, `check.enc.open`, `kind.wireguard`, `route.unprotected` | entfällt | Astra bewertete ältere Fassungen; aktuelle Texte haben die Mängel nicht |
| unbenutzte Schlüssel (`pay.fact.*`, `start.sentence.*`, `setup.kind.*`, `diary.counter*`, `diary.protected` …) | nicht bearbeitet | kommen in der App nicht mehr vor |
