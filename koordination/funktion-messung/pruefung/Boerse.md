# Boerse – Gegenprüfung (f3b7f0b7f → e93b478cf)
**Bestanden** · schwer 0 / mittel 0 / klein 1
Geprüft nur am Quelltext (auch die Tests nur gelesen); nichts übersetzt oder ausgeführt. „Nicht bestanden“ = mindestens ein schwerer oder mittlerer Mangel.

- FM1, FM3: bestanden. Unbekannter Kaufpreis geht nirgends in Gewinn, Steuer oder Depotblatt ein; alte Daten, Gratis-Grenze, Dubletten am selben Tag, Fremdwährung in Ordnung.
- FM2: braucht Inhaber, offen.

## Klein
1. **Älterer Auszug kann ein Verkaufsergebnis still entfernen.** Sources/Depotauszug.swift:185 meldet `.neu`, sobald das Papier heute ganz verkauft ist, auch wenn der Bestand am Auszugstag abweicht; `.neu` ist vorausgewählt (Views/AuszugBlatt.swift:62). Ablauf: Kauf 80 (Februar), Verkauf 80 (Dezember), Auszug vom 30.11. mit 85 Stück einlesen → keine Warnung; nach Übernahme gilt der Kaufpreis als unbekannt (Rechner.swift:277-279) und der Verkauf fällt aus Gewinn und Freibetrag (:249-253). Bei gleicher Stückzahl passiert nichts.

## Die 19 Fondszuordnungen (Sources/Vorschlag.swift, `fonds`)
Keine falsche gefunden.
- **17 per Websuche belegt** (ISIN zu Fonds und Index): LU1681043599, LU0908500753, IE00B4L5Y983, IE00B0M62Q58, IE00BJ0KDQ92, LU0274208692, IE00B6R52259, IE00B5BMR087, IE00B53SZB19, DE0005933931, IE00BKM4GZ66, DE0002635307, IE00B44Z5B48, IE00BK5BQT80, IE00B3RBWM25, IE00B3XXRP09, IE00BFMXXD54.
- **2 nicht belegt**, nur aus Vorwissen stimmig: IE00B8GKDB10 (:80, Vanguard FTSE All-World High Dividend Yield), IE00B3YLTY66 (:96, SPDR MSCI ACWI).
- Ungenau, ohne Wirkung: IE00BKM4GZ66 (:87) folgt laut iShares dem Index „MSCI EM IMI“; IE00B3YLTY66 nach Vorwissen „MSCI ACWI IMI“. Die Tabelle nennt beide ohne „IMI“.
- Land/Branche: Welt und breit bei World/ACWI/All-World, USA und breit beim S&P 500, breit ohne Land bei Schwellenländern und STOXX 600; Nasdaq 100 und DAX bleiben offen. Passt zum Index, ist aber unsere Einordnung, keine Anbieterangabe.
- justetf.com war gesperrt (Netz-Proxy), daher Suchergebnisse statt Seitenabruf. Die Tests prüfen nur die Prüfziffern, nicht die Zuordnung.
