# Homevia – Vorstellung (Ordner Heimtunnel, Projekt `vpn`)

Stand 18.12.2026 · Bau und 62 Tests grün · **TestFlight wartet auf den App-Eintrag bei Apple** (nur Sie können ihn anlegen, siehe unten) ·
Begründung je Bildschirm mit Alternativen: `BEGRUENDUNG.md` · Entscheidungsweg: `koordination/entscheidungen/vpn.md` (Zweig `claude/project-thread-cznay1`).

## Was die App kann
- **Sicher nach Hause tunneln:** Mit einem Tipp verbindet sich das iPhone mit Ihrer eigenen FRITZ!Box oder Ihrem eigenen Router. Unterwegs im Café,
  Hotel oder Zug läuft der Internetverkehr dann verschlüsselt über Ihren Anschluss zu Hause – ohne fremde Server, ohne Abo eines VPN-Anbieters.
- **Auto-Schutz:** In jedem WLAN, das nicht auf Ihrer Liste steht, baut iOS den Tunnel selbst auf – auch wenn Homevia geschlossen ist. Vertraute WLANs
  (z. B. zu Hause) bleiben frei; Mobilfunk auf Wunsch mit.
- **WLAN-Prüfung:** Ein ehrliches Zeugnis für das aktuelle WLAN: Kennwort und Verschlüsselung, Anmeldeseite, Erreichbarkeit von zu Hause – bei jeder
  Aussage steht, woher sie stammt („von iOS“, „gemessen“, „nicht prüfbar“).
- **Einfach einrichten:** Schritt-für-Schritt-Anleitung mit Abbild des FRITZ!Box-Menüs; WireGuard per QR-Code oder Datei; eigener Server über IKEv2.
- **Pause** (15 Min. bis 24 Std.) mit Mitteilung, **Notbremse** bei Tunnelabbruch, **mehrere Zuhause** (z. B. Ferienwohnung, Eltern).
- **Tagebuch:** wann, wo und wie lange der Tunnel lief – nur auf diesem iPhone gespeichert, teilen oder löschen.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit Sprachwahl; Dunkelmodus; große Schrift.
- **Datenschutz:** kein Konto, keine Server, kein KI-Dienst. Zugangsdaten liegen im Schlüsselbund des iPhones.

## Wichtigste Entscheidungen (alle umkehrbar, Alternativen in `BEGRUENDUNG.md`)
| Thema | Entscheidung | Grund in einem Satz |
|---|---|---|
| Vorbild | NordVPN nur für Bedienwege; eigene Nische „Tunnel nach Hause“ | Kein Server-Vertrag, kein Geld nötig, und klar anders als die Abo-Anbieter (Apple 4.3) |
| Name | Homevia | Claude und Astra unabhängig Platz 1, in 8 Sprachen verständlich |
| Aussehen | Grundstil „Stillgrau“: Weiß, Grafit, ein Limetten-Punkt für „geschützt“ | Ihr Projektstandard Design, blind von zwei Prüfern auf Platz 1 |
| Start | Strecke iPhone → WLAN → Zuhause mit Herkunft jeder Aussage | eigenes Markenzeichen statt Weltkarte und rundem Knopf |
| Preis | Einmalkauf Plus 9,99 €, kein Abo; Verbinden von Hand und WLAN-Prüfung bleiben gratis | ohne Server-Kosten wäre ein Abo unehrlich |
| Technik | IPSec, IKEv2 und WireGuard | FRITZ!Box empfiehlt WireGuard ab FRITZ!OS 7.50, ältere Boxen brauchen IPSec |

## Was noch bei Ihnen liegt (`koordination/FUER_NIELS_AM_ENDE.md`)
1. **App-Eintrag in App Store Connect anlegen** (Neue App, Bundle-ID `com.nielspiter.heimtunnel`, Name „Homevia“). Ohne ihn lehnt Apple das Hochladen ab;
   danach startet der Chat TestFlight sofort.
2. **Apple-Regel 5.4:** VPN-Apps dürfen nur Entwickler veröffentlichen, die als Firma/Organisation angemeldet sind. Interne TestFlight-Tests auf Ihrem iPhone sind davon nach unserem Stand nicht betroffen;
   vor dem Einreichen klären (Apple fragen oder Konto auf Organisation umstellen).
3. Markenprüfung „Homevia“, Datenschutzseite im Netz (Entwurf `docs/homevia/privacy.html`, Name/Anschrift/E-Mail eintragen), Einreichen bei Apple.
