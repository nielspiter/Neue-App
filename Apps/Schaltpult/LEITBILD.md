# Leitbild: TV-Fernbedienung (Arbeitsname „Schaltpult“)

Stand 14.12.2026 · Verfahren: `docs/LEITBILD_VERFAHREN.md` (Zweig `claude/project-thread-cznay1`), aus dem Branchenreport
(`koordination/projektordner/branchenreport/rangliste-ohne-kapital.json`, Schlüssel `tv`, bisher „aussortiert (4.3)“). Alles in eigenen Worten;
keine Bilder, Logos, Texte oder Namen des Leitbilds werden übernommen.

**Einschränkung der Recherche:** apps.apple.com und itunes.apple.com sind aus der Arbeitsumgebung gesperrt (Abruf 14.12.2026: DNS/403).
Gelesen wurden die Rohdaten des Branchenreports (Stand 4.12.2026) und Suchauszüge von App-Store-Seiten der Kategorie (Websuche 14.12.2026).
Was nicht belegt ist, steht als „vermutet“. Videos: Auftrag in `docs/leitbild/videos/auftraege.md` (Ordner `Schaltpult`).

## 1. Branchenführer

| App | Zahlen | Quelle, Abruf |
| --- | --- | --- |
| **Smart Fernbedienung Universal** (App-ID 1539090879) | US-Führer laut Rangliste; DE 5.600 Bewertungen, Schnitt 4,05 (Stand 12.11.2026) | `rohdaten/de-bewertungen-2026-12-04.json`, `rangliste-ohne-kapital.json` (`us_fuehrer`) |
| TV Remote - Universal Control | US Dienstprogramme Rang 3, 24.405 Bewertungen in der Länder-Zelle | `zellen.json` (`tv`) |
| UniRemote: Universal TV Remote | US Dienstprogramme Rang 19, 9.007 Bewertungen | `zellen.json` |
| Universal Fernbedienung: iMote | DE 1.797 Bewertungen, 4,51 | `de-bewertungen` |
| Universal Fernbedienung・(6443877058) | DE 4.313 Bewertungen, 4,59 | `de-bewertungen` |

Markt: US 134,4 Mio. $ (Rangliste, Schlüssel `tv`), DE 2.697 Bewertungen in den 3 meistbewerteten deutschsprachigen Apps, Schnitt 4,42.
Rangliste Gewinn: Plan-Platz 18, Bau 25 Agententage, keine KI-Kosten, laufend 0 €.

**Entscheidung:** Leitbild ist **Smart Fernbedienung Universal** (US-Führer der Rangliste, in DE mit den meisten Bewertungen der Kategorie);
Abgleich: **TV Remote - Universal Control** (meistbewertete US-App in Dienstprogramme).

**leitbild_info:** Anmeldung mit Apple-ID: nein (vermutet; keine Konten in der Kategorie üblich). iCloud/Konto-Abgleich: nein (vermutet). Webversion: nein.
→ Kein zweiter Schritt „Webversion + Apple-ID + iCloud“ nötig; nur Abgleich der eigenen Geräteliste über iCloud-Schlüsselbund wäre Kür.

## 2. Was die Kategorie macht (Suchauszüge mehrerer Anbieter, 14.12.2026)

- **Verbindung:** nur über WLAN (iPhone hat kein Infrarot). Ablauf überall gleich: Fernseher an und im selben WLAN → App öffnen → Fernseher aus der
  gefundenen Liste wählen → am Fernseher „Zulassen“ (Samsung, LG) bzw. PIN eingeben (Android/Google TV, Sony). Angaben „alle Marken“ sind Werbung.
- **Marken:** Samsung (ab 2016, Tizen), LG (webOS, teils Netcast 2012/13), Roku (TV und Sticks), Fire TV, Android/Google TV, Sony, Philips, TCL, Vizio, Hisense.
- **Tasten:** Steuerkreuz mit OK, Zurück, Home, Lautstärke, Programm, Stumm, Zifferblock, Eingang (Quelle), Ein/Aus; **Touchpad** zum Wischen;
  **Tastatur** zum Suchen in Apps (laut Hinweisen nicht in allen Apps); **App-Starter** (Netflix, YouTube usw. mit einem Tipp); Senderliste/Favoriten.
- **Zusatz:** Bildschirm spiegeln / Fotos und Videos auf den Fernseher senden („Cast“), oft als Haupt-Bezahlgrund.
- **Bezahlseite:** sofort nach Start oder nach wenigen Tasten; Wochenabo 6,99 $ ist verbreitet, dazu Jahr (ca. 13,99–39,99 $) und „Lebenslang“ (ca. 29,99–39,99 $).
  Viele Apps sperren schon die Grundtasten hinter der Bezahlseite (3-Tage-Probe).
- **Bewertungen (Tenor aus Auszügen):** gelobt: „ersetzt die verlorene Fernbedienung“, schnelle Tastatur. Beklagt: „findet den Fernseher nicht“,
  „verliert die Verbindung“, „Abo-Falle/Wochenabo“, „Werbung zwischen jeder Taste“, Verzögerung bei Lautstärke. (vermutet aus Auszügen, Videos folgen)

## 3. Menüführung des Leitbilds (vermutet aus Kategorie-Auszügen, durch Videos zu prüfen)

| Bereich | Inhalt |
| --- | --- |
| Start = Fernbedienung | oben gewählter Fernseher + Verbindungs-Punkt, darunter Ein/Aus, Steuerkreuz, Lautstärke/Programm-Wippen, Zeile Home/Zurück/Stumm |
| Reiter (unten, 4–5) | Fernbedienung · Touchpad · Apps/Kanäle · Spiegeln/Cast · Einstellungen |
| Gerät verbinden | Liste gefundener Fernseher, „Nicht gefunden?“-Hilfe, Marke manuell wählen |
| Bezahlseite | Vollbild, Wochenabo vorausgewählt, kleine Schließen-Taste |

Tipps je Kernaufgabe (vermutet): Lautstärke ändern = 1 Tipp (nach Start); App starten = 2 Tipps; Text suchen = 3 Tipps + Tippen; Ersteinrichtung = 3–5 Tipps + „Zulassen“ am TV.

## 4. Lücken des Leitbilds (unsere Chance)

1. Verbindungsfehler ohne Erklärung („nicht gefunden“) – häufigste Klage.
2. Abo-Fallen und Werbung – Kategorie gilt bei Apple als voll mit Kopien (4.3).
3. Keine echte Hilfe bei der Ersteinrichtung (welche Einstellung am Fernseher an sein muss).
4. Keine vereinfachte Ansicht für ältere Menschen oder Gäste, keine Sperre gegen versehentliches Verstellen.
