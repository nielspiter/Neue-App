# Regelwerk und Prüfprogramm für die E-Rechnungen (nur für die Prüfung, nicht Teil der App)

Unverändert übernommen, damit die Prüfung ohne Netz läuft und jeder Lauf dieselbe Fassung nutzt.

| Datei | Herkunft | Lizenz |
|---|---|---|
| `EN16931-CII-validation.xsl` | CEN-Regeln EN 16931 1.3.16, aus der KoSIT-Prüfkonfiguration v2026-08-31 (github.com/itplr-kosit/validator-configuration-xrechnung) | EUPL 1.2 |
| `XRechnung-CII-validation.xsl` | XRechnung 3.0.2, Schematron 2.6.0, aus derselben Konfiguration | Apache 2.0 |
| `xsd/` | UN/CEFACT Cross Industry Invoice D16B, aus derselben Konfiguration | UN/CEFACT, frei nutzbar |
| `saxon/Saxon-HE-12.5.jar` | Maven Central, net.sf.saxon:Saxon-HE:12.5 (Quelltext: github.com/Saxonica/Saxon-HE) | MPL 2.0 |
| `saxon/xmlresolver-5.2.2.jar` | Maven Central, org.xmlresolver:xmlresolver:5.2.2 | Apache 2.0 |

Prüfsummen (SHA-256): Saxon `98c3a91e6e5aaf9b3e2b37601e04b214a6e67098493cdd8232fcb705fddcb674`,
xmlresolver `efc92bd7ed32b3e57095e0b3e872051ccfbbdcc980831ef33e89e38161a85222`.

Neue Fassung: Konfiguration herunterladen, die drei Teile ersetzen, `qa/e-rechnung-pruefen.sh` laufen lassen.
