# Namensvorschläge Claude für die VPN-App (Arbeitsname „Heimtunnel“, Projekt `vpn`)

Stand 14.12.2026 · Regeln: `koordination/SOLL.md` auf `cznay1`, Nachträge 19:40 (Name und Logo mit Astra) und 19:50 (internationaler Name,
Reihenfolge Name → Markenidee → Logo → Stil). Diese Liste ist die **Claude-Seite**; Astra schlägt unabhängig vor, danach blinde gemeinsame Bewertung
(Auftrag: `docs/qualitaet/gegenlesen/eingabe/name-vpn-auftrag.md` auf `cznay1`).

**„Heimtunnel“ fällt nach 19:50 Nr. 1 durch:** deutsches Wort; „Heim“ ist in FR/ES/IT/PT/PL nicht verständlich und schwer zu sprechen („h“ stumm in FR/ES/IT/PT,
„ei“ wird „e-i“ gelesen). Der Name bleibt Arbeitsname bis zur Einigung.

## Was geprüft werden konnte und was nicht (ehrlich)

| Prüfung | Weg | Ergebnis |
|---|---|---|
| App Store DE/US | `curl https://itunes.apple.com/search?term=…&country=de` | **gesperrt** (Proxy 403, Host nicht erlaubt). Ersatz: Websuche „"<Name>" app“, Treffer auf apps.apple.com ausgewertet. **Keine vollständige Store-Suche** (kein Länderfilter). |
| Domains .app/.com/.de | `getent hosts` (dig/nslookup nicht installiert) | **nicht prüfbar**: in dieser Umgebung löst kein Name auf (auch google.com nicht). Kein Ergebnis je Domain. |
| Marken EU/USA | DPMA, EUIPO/TMview, USPTO | **nicht erreichbar**. Ersatz: Websuche „"<Name>" trademark“ (Justia, Markinton, UK-IPO-Journal). **Vor Veröffentlichung prüfen**: DPMA, EUIPO, USPTO, WIPO, Klassen 9/38/42. |
| Sprachen DE EN FR ES IT PT NL PL | eigene Kenntnis, je Sprache inkl. Umgangssprache | je Name unten; **keine Muttersprachler-Prüfung** – vor Festlegung je Sprache einmal gegenlesen lassen. |

Abgrenzung (C): Marktführer NordVPN, Proton VPN, Surfshark, ExpressVPN, WireGuard, TunnelBear, Tunnello; unsere Apps (Apps/ und STILREGISTER), besonders
**Kilovia** (Namensvorschlag der Fahrtenbuch-App, ebenfalls „-via“), Hausakte, Hausrunde, Paketlotse, Schaltpult, Lichtung, Lichtprobe.

## Bewertung (je 1–5: A merkbar · B sagt den Nutzen · C unterscheidbar · D als Beschriftung ≤ 12 Zeichen)

| # | Name | Idee | Sprachen (DE · EN · FR · ES · IT · PT · NL · PL) | App Store (Websuche) | Marke (Websuche) | Domains .app/.com | A | B | C | D | Σ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | **Homevia** | „home“ + lat. „via“ = *über Zuhause* – genau das, was die App tut: Ihr Verkehr läuft über Ihr Zuhause | DE „hohm-WI-a“, „Home“ bekannt, harmlos · EN „home via“, klar · FR „om-VI-a“, „home“ als Lehnwort bekannt, harmlos · ES „jom-BI-a“, harmlos · IT „om-VI-a“, harmlos · PT „rom-VI-a“, harmlos · NL „hoom-VIE-a“, harmlos · PL „hom-WI-a“, harmlos | kein Treffer „Homevia“; nah: Homeview, Homey (Smart-Home) | US-Anmeldung **HOMEVIA** (Nr. 98339385, Kl. 26 Stickerei, anhängig) – andere Klasse; ähnlich HOMVIA (Küche), HOMEVIO (Handel) | nicht prüfbar | 4 | 5 | 3 | 5 | **17** |
| 2 | **Lumidom** | lat. „lumen“ (Licht) + „domus/dom“ (Haus) = *das Licht von Zuhause* – die grüne Kontrollleuchte | DE „lu-mi-DOM“ · EN „LOO-mi-dom“ · FR „lü-mi-DOM“ · ES/IT/PT „lu-mi-DOM“, „lumi“ = Licht anklingend · NL „luu-mi-DOM“ · PL „dom“ = Haus, positiv; überall harmlos | kein Treffer; nah: Lumin Home, LuHome, Lumir (Licht-Apps) | kein Treffer; nah **LUMIDOMA** (US, Kl. 20 Möbel), LUMADOME (Lichtbau) | nicht prüfbar | 4 | 3 | 4 | 5 | **16** |
| 3 | **Domovia** | lat./PL „dom“ (Haus) + „via“ = *Heimweg* | DE „do-mo-WI-a“ · EN „doh-MOH-vee-a“ · FR/ES/IT/PT gut, „domo“ = Haus-Anklang (Domotik) · NL gut · PL liest „Domowia“ ≈ „domowa“ (häuslich) – positiv; slaw. „Domowoi“ (Hausgeist) klingt an, harmlos | kein Treffer; nah: „Domov“ (Haus-Inventar-App, CZ/SK) | kein Treffer; nah **DOMVIA** (US, Netzwerk-Software, anhängig 2026!), DOMOVITA (UK, Software/Immobilien) | nicht prüfbar | 4 | 4 | 2 | 5 | **15** (Gleichstand mit Tunelo, siehe unten) |
| 4 | Tunelo | Esperanto „Tunnel“; ES/PT „túnel“, PL „tunel“ | überall „tu-NE-lo“, sofort verstanden; harmlos | **Tunelo** (kleines macOS-Werkzeug für SSH-Tunnel, Einmalkauf) – gleiche Technik-Nische; nah **Tunnello VPN**, TunnelBear | kein Treffer TUNELO | nicht prüfbar | 4 | 4 | 2 | 5 | 15 |
| 5 | Nidolink | IT/ES/PT „nido“ (Nest) + „link“ | gut sprechbar; **Nido = Milchpulver-Marke von Nestlé** (weltweit bekannt) | kein Treffer | NIDO (Nestlé) in anderer Klasse, aber bekannt | nicht prüfbar | 3 | 3 | 3 | 4 | 13 |
| 6 | Retorno | ES/PT/IT „Rückkehr“ | sprechbar; gewöhnliches Wort, schwer als Marke zu schützen; EN versteht „return“ | kein VPN-Treffer; Wort sehr häufig | als Gattungswort kaum schützbar | nicht prüfbar | 3 | 3 | 2 | 5 | 13 |
| 7 | Vialum | „via“ + „lumen“ (Licht auf dem Weg) | sprechbar; erinnert an Arzneinamen | kein Treffer | nah VIYALUM (US, Arznei), VIALO (UK, Software) | nicht prüfbar | 3 | 2 | 3 | 5 | 13 |
| 8 | Domolux | „domus“ + „lux“ (Haus + Licht) | sprechbar; klingt nach Lampenhersteller | kein Treffer | nah DOMILUX, DOMILUXIS (Leuchten, Kl. 11) | nicht prüfbar | 3 | 2 | 2 | 5 | 12 |
| 9 | Domilo | „dom“ + Endung | sprechbar, harmlos | kein Treffer | **DOMILO** (UK, Domilo Ltd, Apps Kl. 9, 2026) – belegt | nicht prüfbar | 3 | 2 | 1 | 5 | 11 |
| 10 | Casalink | „casa“ + „link“ | PL „kasa“ (Kasse) klingt an | **belegt**: „Casalink“ (Hausverwaltungs-App, App Store) | – | nicht prüfbar | 3 | 3 | 1 | 4 | 11 |
| 11 | Rentro | FR „rentrer“ (heimkehren) | nur FR versteht es | **belegt**: „Rentro“ (Vermieter-App, App Store) | – | nicht prüfbar | 3 | 2 | 1 | 5 | 11 |

### Vor der Prüfung verworfen
| Name | Grund |
|---|---|
| Homelink | HomeLink ist Marke von Gentex (Garagentor-Funk im Auto) |
| Homeline | Marke von Square D (Sicherungen), Gattungswort |
| Lampo | IT „lampo“ = Blitz – falsches Bild (Unwetter) |
| Indomo | zu nah an „Indomie“ (Nudel-Marke) |
| Lumio / Lumos | stark belegt (Apps, Harry-Potter-Zauberspruch) |
| alles mit …VPN, Nord…, Shield…, Guard…, Safe… | Gattung bzw. zu nah an NordVPN/WireGuard/Surfshark; Schild-Klischee |

## Rangfolge Claude (Platz 1–3)

1. **Homevia (17)** – der einzige Name, der in allen acht Sprachen ohne Erklärung sagt, was passiert: der Verkehr läuft *über Zuhause*. „Home“ und „via“ kennt
   jeder; 7 Zeichen, unter dem Symbol vollständig lesbar. Schwächen: „-via“ teilt die Endung mit dem Fahrtenbuch-Vorschlag „Kilovia“ (falls dieser gewählt
   wird: zwei Apps derselben Familie mit gleicher Endung – für Kunden unsichtbar, da keine gemeinsame Marke, aber festhalten); US-Anmeldung HOMEVIA in
   Klasse 26 (Stickerei) – andere Branche, vor Veröffentlichung prüfen.
2. **Lumidom (16)** – passt am engsten zum Grundstil „Statuslampen“ (Leuchte + Haus), frei in der Websuche. Abzug bei B: sagt „Licht/Haus“, nicht „Tunnel“.
3. **Domovia (15)** – „Heimweg“, besonders gut in PL und den romanischen Sprachen. Gleichstand mit Tunelo zugunsten Domovia entschieden, weil Tunelo
   gleich zwei Nachbarn in genau dieser Technik-Nische hat (Tunelo-SSH-Werkzeug, Tunnello VPN). Abzug bei C: US-Anmeldung DOMVIA (Netzwerk-Software).

**Vorläufige Wahl (bis zur Astra-Abstimmung): Homevia.**

## Hürden (für koordination/HUERDEN.md, „vor Veröffentlichung prüfen“)
- Marke: DPMA/EUIPO/USPTO/WIPO für Homevia, Lumidom, Domovia in Kl. 9/38/42 (hier nicht erreichbar).
- App-Store-Name weltweit: in App Store Connect beim Anlegen reservieren (einzig verlässliche Prüfung).
- Domains homevia.app / homevia.com: über einen Registrar prüfen (DNS hier nicht verfügbar).
- Muttersprachler je Sprache: einmal gegenlesen.

Quellen der Websuche (14.12.2026): trademarks.justia.com/983/39/homevia-98339385.html · markinton.com/trademark/homvia-99098690 ·
markinton.com/trademark/domvia-99704460 · ipo.gov.uk Trade Mark Journal 2026/011 (DOMOVITA) und 2026/033 (DOMILO) · markinton.com/trademark/lumidoma-99653710 ·
apps.apple.com/cl/app/id6762596178 (Casalink) · apps.apple.com/us/app/rentro/id1435766129 · producthunt.com/products/tunnello-vpn ·
markinton.com/trademark/domilux-99686488 · markinton.com/trademark/viyalum-99527218 · apps.apple.com/ca/app/domov/id6470200281

## Ergebnis Abstimmung Runde 1 mit Astra (14.12.2026, docs/qualitaet/gegenlesen/frage-name-vpn-1.md, 0,36 $)
Astra: 8 eigene Namen (CasaPing, Pontevia, LanHop, HomeDot, Nidaro, Portuno, FaroVia, TunnelTap), gemeinsame Bewertung aller 19: **Platz 1 Homevia**, 2 CasaPing, 3 Tunelo.
Claude Platz 1 ebenfalls Homevia → **Einigung in Runde 1, übernommen** (SOLL 19:40: ohne Rückfrage). Offen vor Veröffentlichung: Markenprüfung EUIPO/USPTO/WIPO Kl. 9/38/42,
App-Store-Namen in 8 Märkten, Hörtest durch Muttersprachler (HUERDEN.md). Astra-Vorschlag Untertitel DE „Über deinen eigenen Router“ (Alternative zu STORE.md).
Astra-Einwand: Grüne Leuchte nie gleichzeitig für „WLAN verschlüsselt“, „Zuhause erreichbar“ und „Tunnel an“ – Farbe immer mit Text (beim Neuentwurf beachten).

## Astra frage-store-vpn-1, Abschnitt 5 (15.12.2026)
Astra (Name „Homevia“, 8 Sprachen): in keiner Sprache eine bekannte negative Bedeutung; Noten 3,5–4 von 5 (Aussprache international uneinheitlich,
„Home + via“ gut verständlich, könnte aber auch eine Immobilien-, Reise- oder Smart-Home-Marke sein). Wichtigster Einwand: nicht die Aussprache, sondern die
ungeprüfte Marken- und App-Store-Verfügbarkeit. Empfehlung: Homevia als bevorzugten Arbeitsnamen behalten, aber vor Wortmarke, teuren Grafiken oder Werbung
prüfen: App Store (Homevia, HomeVia, Home Via, ähnlich klingend), Google Play, EUIPO/TMview, DPMA, WIPO, USPTO, UKIPO (Klassen 9 und 42, ggf. 38),
Firmennamen, Domains, Hörtest (vorsprechen, aufschreiben lassen); Schreibvarianten Homvia, Homivia, Homevya, Homevea, Homeway mitsuchen.
**Name bleibt Homevia** (vorläufig, Hürden wie oben).
