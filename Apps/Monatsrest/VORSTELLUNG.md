# Quedo – Haushaltsbuch ohne Bank (Vorstellung, 18.12.2026)

**In einem Satz:** Kassenbon fotografieren oder Betrag tippen – Quedo zeigt jeden Tag, wie viel vom Monat noch bleibt und wie viel davon pro Tag. Ohne Bankzugang, ohne Konto, alles auf dem iPhone.

## Was die App kann
- **Monat (Start):** große Zahl „Monatsrest“ und „pro Tag noch“, Tagesstreifen des Monats, was als Nächstes abgebucht wird, letzte Buchungen. Antippen zeigt die Rechnung.
- **＋ in der Mitte:** Bon fotografieren (KI liest Summe, Geschäft, Datum, Posten – man prüft und bucht) · Ausgabe tippen (3 Tipps) · Einnahme tippen.
- **Buchungen:** Tagesjournal mit Suche und Tagessummen, Bearbeiten und Löschen mit „Rückgängig“.
- **Töpfe:** Budget je Kategorie als feiner Balken mit Heute-Strich und „pro Tag noch“.
- **Fix:** Fixkosten und Verträge mit Termin, Kündigungsfrist, Jahressumme; „als bezahlt buchen“ zählt nicht doppelt.
- **Profil:** Monatsbeginn (z. B. Gehaltstag), Geld im Monat, Währung, 8 Sprachen, 5 Grundstile, CSV-Export, **App-Sperre (Face ID)**, **Beträge verbergen**.
- **Gratis:** Eingabe von Hand ohne Grenze, 3 Töpfe, 10 Bon-Fotos im Monat. **Premium** (Vorschlag 3,99 €/Monat, 29,99 €/Jahr, 7 Tage gratis): bis 150 Bon-Fotos, beliebig viele Töpfe.

## Wichtigste Entscheidungen (alle mit Alternativen in `BEGRUENDUNG.md`)
1. **Keine Bankanbindung** – die häufigste Klage beim Marktführer Finanzguru sind abbrechende Bankverbindungen; Bargeld kommt dort zu kurz. Unser eigener Nutzen: Kassenbon-Foto.
2. **Name Quedo** (statt Arbeitsname Monatsrest) – international, „was bleibt“.
3. **Grundstil Tagspur** (Weiß, Violett, Manrope/DM Sans) – einstimmig Platz 1 bei Claude und Astra; vier weitere Stile im Profil umschaltbar.
4. **Bildschirme:** 6 von 7 Astra-Entwürfe, Töpfe als Claude-Entwurf (Abstimmung in 2 Runden).
5. **Ehrliche Bezahlseite:** faire Grenze 150 Bons statt „unbegrenzt“.

## Stand
- Gebaut in 8 Sprachen, Tests grün in der CI, Bildschirmfotos in `docs/screenshots/Monatsrest-*.jpg`.
- **TestFlight: hochgeladen am 18.12.2026** (Lauf 50296263418, Build 259, bei Apple verarbeitet, „bereit zum Testen“). Zum Ausprobieren in App Store Connect → Quedo → TestFlight eine interne Gruppe (z. B. „Niels“) anlegen bzw. sich hinzufügen; dann erscheint Quedo in der TestFlight-App auf dem iPhone.
- Offen bei Niels: Preise bestätigen, Markenprüfung Quedo, Anbieter-Angaben in Datenschutz-/Hilfeseite, Einreichen.

Links: Begründung je Bildschirm `Apps/Monatsrest/BEGRUENDUNG.md` · Entscheidungsweg `koordination/entscheidungen/haushaltsbuch.md` (cznay1) · Store-Texte `Apps/Monatsrest/STORE.md`.
