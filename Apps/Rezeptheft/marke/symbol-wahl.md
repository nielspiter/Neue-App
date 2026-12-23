# CookTab – App-Symbol: Wahl (17.12.2026)

Astra fällt aus; laut Inhaber entscheidet Claude allein mit Blindprüfung (DESIGN_STANDARD §4).
Quelle: `marke/symbol.svg` (eingebaut als `Resources/Assets.xcassets/AppIcon.appiconset/icon.png`, 1024×1024, RGB ohne Alpha,
vollflächiger Hintergrund #F6F7F9, keine Rundung). `tools/icon.py` wird nicht mehr benutzt.

## Gewählt: Symbol 3 „C mit Reiter“, minimal verbessert
Schwarzes C (#111111) auf kühlem Hellgrau #F6F7F9, Safran-Reiter #F59614 in der Öffnung.
Änderungen gegenüber `claude/symbol-3.svg`: Öffnung des C etwas weiter (58° statt 48°), Reiter kürzer und aus der Mitte
herausgenommen (beginnt in der Öffnung statt im Zentrum), Zeichen leicht nach rechts zur optischen Mitte gerückt.
Grund: Das Original las sich als „G“ bzw. Ein/Aus-Zeichen (Blindprüfung 1).

## Eigene Prüfung (gerendert 1024/180/120/60/29 px, hell und dunkel)
| | Symbol 1 Rezeptkasten | Symbol 2 Topf | Symbol 3 C mit Reiter |
| --- | --- | --- | --- |
| 60 px erkennbar | nein, Reiter verschwimmen | ja | ja, auch 29 px |
| Standard (hell, ein Akzent) | Safran vollflächig, unruhig | Tönung #FFF2DC wirkt cremefarben (verboten als Grund) | ja: Hellgrau, Schwarz, ein Akzent |
| Clipart/KI-Standard | eher ja (gestapelte Rechtecke) | ja (Icon-Bibliothek-Topf) | nein |
| Ähnlich zu Apps im Repo | nein | ja: Restlos hat einen Topf | nein (einziges helles Symbol im Repo) |

## Blindprüfung (unabhängige Claude-Instanz, nur Bilder, ohne Namen/Empfehlung)
Runde 1 (zufällig A = Symbol 1, B = Symbol 3, C = Symbol 2; Fragen §4 a–c + „bestes Symbol für Rezept-/Wochenplan-App“):
- A: a nein, b KI, c lose Ordner/Wallet, 60 px nein.
- B: a **ja**, b **eher menschlich**, c **ja: liest sich als „G“ / Ein/Aus-Zeichen**, 60 px am klarsten.
- C: a nein, b KI-/Standard, c generischer Koch-Topf, 60 px ja.
- Rangfolge des Prüfers: C (sagt „Kochen“) > B (am hochwertigsten, aber G-nah) > A.

Widerspruch und Entscheidung: Der Prüfer setzt den Topf auf Platz 1 wegen der Aussage „Kochen“, gibt ihm aber selbst
a = nein und b = KI; zudem ähnelt er dem Restlos-Symbol und steht auf Creme. Er besteht §4 damit nicht. B (Symbol 3) besteht a und b
und scheitert nur an c (G/Ein-Aus) – das ist mit einer kleinen Formänderung behebbar. Deshalb Symbol 3 minimal verbessert statt neu erfunden.

Runde 2 (X = verbesserte Fassung, Y = Original Symbol 3):
- X: a ja, b eher Studio, c G ca. 3/10, Ein/Aus 3–4/10, C eindeutig lesbar, 60 px klar.
- Y: a bedingt, b eher generisch, c G 7–8/10, Ein/Aus 6–7/10, C nur schwach lesbar.
- Empfehlung des Prüfers: **X** („das C bleibt eindeutig, die Pille liest sich als Tab – der Name steckt im Zeichen“).
  Feinschliff-Hinweise (Reiter etwas kürzer/näher, optisch zentrieren) sind in `symbol.svg` umgesetzt.

Restrisiko: Das Zeichen sagt „CookTab“, nicht „Kochen“; die Bedeutung kommt über Name, Untertitel und Screenshots.
Nutzerprobe („Wofür ist diese App?“) mit 5–10 Personen bleibt offen, ebenso eine getönte iOS-18-Fassung.

## Nachtrag 23.12.: Astra-Urteil (`docs/qualitaet/gegenlesen/frage-logo-rezepte-1.md`, cznay1, ca. 0,30 $)
- Astra kommt unabhängig auf dieselbe Idee: **schwarzes C mit Reiter** (Entwurf „Register-C“, eigene Wahl), aber auf vollflächigem Safran.
- Blindvergleich in 120/60/32 px auf hellem und dunklem Grund (`astra-vergleich.png`, links Astra, rechts eingebaut):
  Astras C liest sich klein als „b“/„tc“ (Reiter verschmilzt mit dem Bogen); das eingebaute C bleibt klar ein C mit Reiter.
- **Entscheidung (Konto 1, Annahme „Alles auf Auto“): eingebautes Symbol bleibt.** Astras Punkt „Safran als Fläche ist stärker
  wiedererkennbar als hellgrau“ wird als Gegenkandidat für einen späteren Store-Test (Produktseiten-Test) notiert, keine Änderung jetzt.
