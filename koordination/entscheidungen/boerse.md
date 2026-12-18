# Entscheidungen Börse (App „Belego“)

Format nach koordination/ENTSCHEIDUNGSWEG.md: Datum Wien · Frage · Alternativen · gewählt + Begründung · Annahme · umgesetzt in. Neueste oben.
Ausführlich je Bildschirm mit Bildern: `Apps/Boerse/BEGRUENDUNG.md` (Zweig claude/boerse-leitbild).

- 2026-12-18 16:30 Wien · Reiter-Beschriftung „Ausschüttungen“ bricht in der Menüleiste um · A „Erträge“ · B „Dividenden“ (falsch bei ETF-Ausschüttungen) · C Schrift kleiner · **A** nur für den Reiter (ES/FR/IT/PT „Dividendos/Dividendes/Dividendi“, kürzer), Bildschirmtitel bleibt · Annahme ja · claude/boerse-leitbild 21986c0e (Prüflauf grün; kommt mit dem nächsten TestFlight-Build, kein eigener Mac-Lauf wegen Warteschlange)
- 2026-12-18 14:40 Wien · TestFlight · ungefragt hochgeladen (ENTSCHEIDUNGSWEG Nr. 4), nachdem der App-Eintrag „Belego: Depot aus Belegen“ angelegt war · Build 248, Lauf 50267276843 erfolgreich · Annahme nein · claude/boerse-leitbild 309f2e2b
- 2026-12-18 10:30 Wien · Welche Belegarten muss der Leser in Fassung 1 können? · A nur klassische DE-Bankabrechnungen · B zusätzlich Neobroker-Sparpläne, Österreich (KESt, Spesen), Schweiz (Verrechnungssteuer, 1'234.50) · **B**: Zielgruppe DACH, Neobroker-Sparpläne sind der häufigste Beleg von Einsteigern; vorab in einem Python-Nachbau des Lesers an 6 Musterbelegen geprüft, alle Felder richtig · Annahme ja · claude/boerse-leitbild 8c0b5937
- 2026-12-18 09:40 Wien · Zwei nächstbeste Grundstile vorbereiten? · A nur Bilder (entwuerfe/bilder/stile.jpg) · B zusätzlich umschaltbar im Code · **B** gewählt (ENTSCHEIDUNGSWEG Nr. 10): „Weißraum“ und „Grafit“ liegen in Sources/Stil.swift, Schalter `stil.variante`, Bildschirmfotos 9-alt-* · Annahme ja · claude/boerse-leitbild 749f4127
- 2026-12-18 09:30 Wien · TestFlight jetzt hochladen? · A Upload versuchen · B warten · **A** sobald der App-Eintrag existiert; Prüfung „Apple einrichten“ (Lauf 50253365479): App-ID com.nielspiter.depotlupe angelegt, **App-Eintrag fehlt** → Upload scheitert wie Lauf 49411460114. Bleibt als Punkt in FUER_NIELS_AM_ENDE.md (ca. 3 Min. für Niels), alles andere wird fertig gestellt · Annahme nein (Tatsache) · –
- 2026-12-15 03:00 Wien · Platz 1 Depot/Position/Ausschüttungen · Alternativen je Bildschirm astra-y / claude-v4 / astra-x / claude-v5 / claude-v2 (entwuerfe/runde2/s1.jpg, s4.jpg, s6.jpg) · **astra-y** je Bildschirm (Claude blind Platz 1 bzw. Rangsumme, Astra Runde 3 Platz 1) · Annahme ja (Vorab-Freigabe 18:15) · c3d99b5a
- 2026-12-15 02:30 Wien · Platz 1 Erfassen/Wissen/Auswertung/Ich · Erfassen claude-v2/v3/v4, Wissen astra-x/claude-v2/v4, Auswertung claude-v3/v4, Ich claude-v2/v4 (entwuerfe/runde2/s2,s3,s5,s7.jpg) · **Erfassen claude-v2 + Element v4, Wissen astra-x, Auswertung claude-v4 „Von je 100 €“, Ich claude-v4** (beide Bewerter einig) · Annahme ja · cda8645c, 38e19dba
- 2026-12-14 23:30 Wien · Grundstil · A Weißraum (Tannengrün) · B Gletscher (Beere auf Hellgrau) · C **Lagune** (Weiß, Petrol, Sora/Figtree) · D Grafit (Schwarz/Kobalt) · Astra „Lichtmaß“ (Himbeere) · **C Lagune**: blind Platz 1 bei Claude-Unter-Agent und Astra; Weißraum-Grün zu nah an getquin · Annahme ja · a8b3dcf6 (Bild entwuerfe/bilder/stile.jpg)
- 2026-12-14 23:00 Wien · App-Name · 12 Kandidaten (u. a. Notavo, Listelo, Folivo, Kapira, Foluma) · **Belego** (blind Platz 1 bei beiden; Ersatz Notavo) · Annahme ja, Markenprüfung offen (HUERDEN) · marke/
- 2026-12-14 20:05 Wien · Bezahlmodell · A Jahresabo 19,99 € + Monat 2,99 €, 7 Tage gratis · B Einmalkauf · C Wochenabo · **A** (Messlatte: kein Wochenabo; Gratis-Teil nutzbar: Handeingabe, Wörterbuch, 10 Positionen, 3 Dokumente) · Annahme ja (Geld = Niels) · APP.md
- 2026-12-14 20:05 Wien · Datenweg · A alles auf dem Gerät (Apple Vision) · B KI über Proxy · **A**: Bankdokumente verlassen das iPhone nicht; kein Konto, keine Bank-Anbindung · Annahme ja · Sources/DokumentLeser.swift
- 2026-12-14 20:05 Wien · Laufende Kurse · A ohne (Werte aus Dokumenten) · B Kursdienst mit Lizenz · **A** (kein Geld/Vertrag nötig, Stand-Datum sichtbar) · Annahme ja, Hürde · SOLL.md

## Frühere Einträge (Kurzform)

- 14.12.2026 19:00 Inhaber: App wird gebaut wie alle anderen (Auftrag „die letzten 23 Apps“).
- 14.12.2026 19:00 Steuerung: Keine Anlageberatung (Recht); Kursdaten-Lizenz kann Geld kosten → Frage.
- 14.12.2026 20:05 Chat Börse (Konto 2), Annahme: Arbeitsname „Depotlupe“; Nische Depot-Begleiter für Einsteiger/Ältere (DACH): eigene Abrechnungen/Depotauszüge per Foto/PDF erfassen, Kosten-Röntgen, Freibetrag-Uhr, Ausschüttungs-Kalender, Klumpen-Blick. Grund: Apple 4.3 (keine weitere Chart-App), keine Beratung nötig.
- 14.12.2026 20:05 Annahme: Fassung 1 ohne laufende Kursdaten (keine Lizenz, kein Geld); Werte aus Dokumenten oder von Hand, Stand-Datum sichtbar. Laufende Kurse später nach Klärung (Hürde).
- 14.12.2026 20:05 Annahme: Texterkennung auf dem Gerät (Apple Vision); KI über Proxy nur mit Zustimmung und nach Schwärzen (Datenblatt).
- 14.12.2026 20:05 Annahme: Branchenführer TradingView; Marktführer-Nachzeichnung in den Entwürfen nach getquin (näher am Kernablauf Depot).
- 14.12.2026 ca. 23:00 Wien Chat Börse (Teil 3), Annahme nach Verfahren SOLL 19:40/19:50: App-Name **Belego** (blinde Wahl aus 12 Namen; Claude-Unter-Agent 3,90 und Astra 4,40 beide Platz 1). Ersatz Notavo, dann Listelo. Interne Kennungen bleiben (Bundle-ID com.nielspiter.depotlupe). Markenregister = Hürde.
- 14.12.2026 ca. 23:00 Wien: Auftrag 23:05 – Grundstil „Sparbuch“ (Leinengrau/Papier/Stempel) verworfen (zu schwer, beige-nah); alle Entwürfe neu, leicht und modern; alte in Apps/Boerse/entwuerfe/alt/.
