# Namensvorschläge Claude für die Fahrtenbuch-App (Arbeitsname „Wegbuch“)

Stand 14.12.2026 · Regeln: `koordination/SOLL.md` auf `cznay1`, Nachträge 19:40 (Name und Logo im Team Claude + Astra) und 19:50
(internationaler Name, Reihenfolge Name → Markenidee → Logo → Design). Diese Liste ist die **Claude-Seite**; die gemeinsame, blinde
Bewertung mit Astra folgt. „Wegbuch“ fällt nach 19:50 Nr. 1 durch (deutsches Wort, „Weg“ in anderen Sprachen nicht sprechbar/verständlich).

## Was geprüft werden konnte und was nicht (ehrlich)

| Prüfung | Weg | Ergebnis |
|---|---|---|
| App Store (Apple-Suche) | `curl itunes.apple.com/search…` (DE und US) | **gesperrt** (Proxy 403, Host nicht erlaubt). Ersatz: Websuche nach „<Name> app iPhone“, Treffer auf apps.apple.com ausgewertet. Das ist **keine vollständige Store-Suche** (kein Länderfilter, keine Ähnlichkeitssuche). |
| Domains .app/.com/.de | DNS-Abfrage (Python `gethostbyname`, `getent`) | **nicht prüfbar**: In dieser Umgebung löst gar kein Name auf (auch google.com nicht); DNS-über-HTTPS (dns.google, cloudflare-dns.com) gesperrt. Kein Ergebnis je Domain. |
| Marken EU/USA | TMview (tmdn.org), USPTO-Suche (tmsearch.uspto.gov) | **gesperrt** (Host nicht erlaubt). Ersatz: Websuche „<Name> trademark“ (findet nur, was Justia/UK-IPO/Aggregatoren öffentlich zeigen). **Hürde vor Veröffentlichung**: DPMA, EUIPO, USPTO, WIPO je Klasse 9/42 prüfen. |
| Sprachen DE EN FR ES IT PT NL PL | eigene Kenntnis, je Sprache einzeln inkl. Umgangssprache | Ergebnis je Name unten. **Keine Muttersprachler-Prüfung**; vor Festlegung je Sprache einmal gegenlesen lassen. |

## Bewertung

A merkbar · B sagt den Nutzen · C unterscheidbar (Marktführer Driversnote, MileIQ, TripLog, Vimcar, Everlance, Hurdlr, Stride, alles mit Mile…/Trip…, und unsere Apps laut STILREGISTER/PORTFOLIO, z. B. Paketlotse, Vorfahrt, Hausrunde, Wortfang, Fundwert) · D als Beschriftung unter dem Symbol (Länge, Lesbarkeit). Je 1–5.

| # | Name | Idee | Sprachen (DE · EN · FR · ES · IT · PT · NL · PL) | App Store (Websuche) | Marke (Websuche) | Domains | A | B | C | D | Σ |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | **Kilovia** | „Kilo(meter)“ + „via“ (Weg, lateinisch, in ES/IT/PT lebendig) | überall gleich sprechbar „ki-lo-VI-a“; keine schlechte Bedeutung gefunden. Hinweis: „Kilo“ ist überall auch Gewichts- und Drogen-Slang („ein Kilo“) – nur schwach, im Zusammenhang mit „via“ nicht naheliegend. GB/USA rechnen in Meilen (siehe Schwächen). | kein Treffer „Kilovia“; nah nur „Kilo“ (Fitness-Software), Kilo Health | kein Treffer KILOVIA (Justia-Suche); „KILO“ in anderen Klassen | nicht prüfbar | 4 | 4 | 4 | 4 | **16** |
| 2 | **Etapo** | Etappe: DE Etappe, FR étape, ES/PT/PL etapa/etap, IT tappa, NL etappe; „Etapo“ ist Esperanto | überall „e-TA-po“; keine schlechte Bedeutung gefunden | kein Treffer „Etapo“; **nah: ETAP** (britische Kfz-Versicherungs-App, gleiche Branche!), etapAPP (Elektrotechnik), Etapath (Fahrdienst ZA) | kein Treffer ETAPO; ETAP als Marke vorhanden | nicht prüfbar | 4 | 3 | 3 | 5 | **15** |
| 3 | **Balizo** | FR balise, ES/PT baliza = Leit-/Wegmarke, Bake | sprechbar „ba-LI-zo“; ES/PT/FR verstehen „Wegmarke“, andere: Kunstwort; keine schlechte Bedeutung gefunden | kein Treffer; nah: Balzo (ital. App-Studio), baliza.io (Agentur) | kein Treffer BALIZO | nicht prüfbar | 3 | 2 | 4 | 5 | **14** |
| 4 | Tarmo | Asphalt (engl. tarmac); finnischer Vorname „Tatkraft“ | sprechbar; PL „tarmosić“ (zausen, rütteln) klingt an – schwach | kein „Tarmo“; nah TaMo (Tankanzeige), Tarso | nicht gefunden; finnische Firmen mit „Tarmo“ wahrscheinlich | nicht prüfbar | 4 | 2 | 3 | 5 | 14 |
| 5 | Vianto | „via“ + Endung | ES „viento“ (Wind) klingt an – harmlos | kein Treffer; nah Viant (Werbetechnik), **Vianova (Mobilitätsdaten)** | nicht gefunden | nicht prüfbar | 3 | 2 | 3 | 5 | 13 |
| 6 | Kilomo | „Kilometer“ + Endung | sprechbar; Kisuaheli „kilimo“ = Landwirtschaft (keine Zielsprache) | nah: Kilimo (Bewässerungs-Plattform), Kiimo (Kurier-App) | nicht gefunden | nicht prüfbar | 3 | 3 | 2 | 5 | 13 |
| 7 | Hito | ES „hito“ = Meilenstein | JP „Mensch“; sonst harmlos; EN „HEE-to“ vs. „HIT-o“ uneindeutig | Hito Bito, HitoMatch, HITO Tracer | nicht geprüft | nicht prüfbar | 4 | 2 | 2 | 5 | 13 |
| 8 | Etapa | wie Etapo, echtes Wort ES/PT/PL | gut | **belegt**: mehrere Apps der brasilianischen Bildungsgruppe ETAPA | nicht geprüft | nicht prüfbar | 4 | 3 | 1 | 5 | 13 |
| 9 | Stelo | Stele = Meilenstein | FR „stèle“ wird oft als Grabstele gelesen | **belegt**: „Stelo by Dexcom“ (Glukose-Sensor, große Marke) | Dexcom-Marke | nicht prüfbar | 4 | 3 | 1 | 5 | 13 |
| 10 | Odova | Odometer (Tacho) | erinnert an „Moldova“ | kein Treffer; nah Odava Inc. (Marken für Inventar-Software), Odola | nicht gefunden | nicht prüfbar | 2 | 2 | 3 | 5 | 12 |
| 11 | Catena | IT/lat. „Kette“ (Prüfsummen-Kette) | gut | Catena: Bible & Commentaries (4,6 Tsd. Bewertungen) | **Catena-X** (Datennetz der Autoindustrie, DE) – Verwechslung in derselben Branche | nicht prüfbar | 4 | 3 | 1 | 4 | 12 |
| 12 | Signo | „Zeichen“ (ES/PT/IT) | PT/ES auch „Sternzeichen“ | **belegt**: Signo (Gebärdensprache), signoSign | nicht geprüft | nicht prüfbar | 4 | 2 | 1 | 5 | 12 |
| 13 | Probo | lat./ES/PT „redlich“ | PL „próba“ (Versuch) – harmlos | **belegt**: Probo (Wett-/Meinungshandel, Indien, 5 Mio. Nutzer) – schlechte Nähe für eine Steuer-App | nicht geprüft | nicht prüfbar | 4 | 2 | 1 | 5 | 12 |
| 14 | Itinera | lat. „Wege“ | gut | **belegt**: „Itinera – Trip Planning“ (2026) | nicht geprüft | nicht prüfbar | 3 | 3 | 1 | 4 | 11 |
| 15 | Ruvia | Kunstwort | PT „ruiva“ (Rothaarige) klingt an | **belegt**: „Ruvia: Muse“ (Schmuck-App, 2026) | nicht geprüft | nicht prüfbar | 3 | 1 | 1 | 5 | 10 |

### Vor der Prüfung verworfen (Sprachprüfung)
| Name | Grund |
|---|---|
| Odolo | IT/ES/PT „dolo“ = Arglist, Vorsatz (Rechtsbegriff) – für ein Buch fürs Finanzamt untragbar |
| Rodo | PL „RODO“ = die DSGVO (Datenschutz-Grundverordnung) – unfreiwillig komisch |
| Viatra | klingt nach Viagra; Viatris ist ein Pharmakonzern |
| Bollo | ES umgangssprachlich vulgär; IT „bollo“ = Kfz-Steuer (zu nah am Thema, missverständlich) |
| Tolo | PT „Dummkopf“ |
| Taco | ES (Spanien) „taco“ = Schimpfwort; sonst Essen |
| Wayla | EN „waylay“ = auflauern, überfallen |
| Borno | Bundesstaat Borno (Nigeria), bekannt aus Krisen-Nachrichten |
| Recta | Anklang an „Rektum“ in mehreren Sprachen |
| alles mit Mile…/Trip…/…Log/…Note | zu nah an MileIQ, TripLog, Driversnote |

## Platz 1–3 (Claude-Seite)

1. **Kilovia (16)** – sagt als einziger Kunstname zugleich „Kilometer“ und „Weg“, in allen acht Sprachen ohne Erklärung; kein gleichnamiger Store-
   oder Markentreffer gefunden; 7 Zeichen, unter dem Symbol vollständig lesbar. Schwäche: GB/USA rechnen in Meilen („Kilo…“ wirkt dort
   europäisch) – für DE/AT und Europa (Inhaber 14.12. 02:45: bei Europa bleiben) kein Hindernis, GB/IE kennen „km“ von Schildern im Ausland.
2. **Etapo (15)** – jede Fahrt ist eine Etappe; das Wort ist in allen Zielsprachen bekannt; kürzer und weicher. Abzug bei C: die britische
   Kfz-Versicherungs-App **ETAP** liegt in derselben Branche (Verwechslung möglich).
3. **Balizo (14)** – die Leitmarke am Straßenrand, passt genau zum Grundstil „Wegweiser“ (Leitpfosten sind dort schon Markenzeichen); frei in der
   Websuche. Abzug bei B: nur FR/ES/PT-Sprecher hören „Wegmarke“. Gleichstand mit Tarmo (14) zugunsten Balizo entschieden: besserer Bezug zum
   Grundstil, Tarmo hat den polnischen Anklang „tarmosić“ und finnische Namensvettern.

**Risiken für `koordination/HUERDEN.md`** (Eintrag durch den App-Chat/die Steuerung, hier nur unter `marke/` geschrieben): Markenrecherche DPMA/EUIPO/
USPTO für Kilovia, Etapo, Balizo (Klassen 9, 42) und App-Store-Namensprüfung in App Store Connect stehen aus; Domains ungeprüft.
