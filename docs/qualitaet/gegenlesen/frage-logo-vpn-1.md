# Gegenlesen: frage-logo-vpn-1

Stand: 2026-12-14 21:05 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/logo-vpn-auftrag.md docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-entwuerfe.png docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-start-A.png docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-start-B.png docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-start-C.png docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-start-D.png docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-start-E.png docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-start-F.png docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-start-G.png docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-start-H.png docs/qualitaet/gegenlesen/eingabe/logo-vpn/logo-vpn-start-I.png · geschätzte Kosten: 0.26 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Eigene App-Symbole

**Entwurfsprinzip:** Nicht „Sicherheit“ illustrieren, sondern den entscheidenden Produktunterschied: Die Verbindung führt zum eigenen Zuhause. Eine grüne Leuchte ist das wiederkehrende Markenelement.

Alle sechs SVGs haben eine vollflächige, ungerundete Grundfläche. Die Strichstärken sind für das App-Symbol optisch dimensioniert, nicht mechanisch aus den 2-pt-Rahmen der Bedienoberfläche übernommen.

### J – Homevia · Die Hausleitung

**Idee:** Eine als Negativraum ausgesparte Leitung führt von außen in das Haus und endet an einer grünen Anschlussleuchte.

**Hell**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#DDE0E3"/>
  <path d="M158 420 L512 132 L866 420
           V866 H158 Z"
        fill="#16181A"/>
  <path d="M128 705 H298
           C424 705 412 534 538 534
           H614"
        fill="none" stroke="#DDE0E3"
        stroke-width="106"/>
  <circle cx="614" cy="534" r="140" fill="#DDE0E3"/>
  <circle cx="614" cy="534" r="84" fill="#1E9E4A"/>
</svg>
```

**Dunkel**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#17191B"/>
  <path d="M158 420 L512 132 L866 420
           V866 H158 Z"
        fill="#E9ECEE"/>
  <path d="M128 705 H298
           C424 705 412 534 538 534
           H614"
        fill="none" stroke="#17191B"
        stroke-width="106"/>
  <circle cx="614" cy="534" r="140" fill="#17191B"/>
  <circle cx="614" cy="534" r="84" fill="#1E9E4A"/>
</svg>
```

### K – Lumidom · Das Tunnellicht

**Idee:** Ein massiver Tunnelbogen trägt eine einzelne, von oben herabhängende grüne Leuchte. Licht und Tunnel verschmelzen zum Zeichen.

**Hell**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#DDE0E3"/>
  <path d="M156 856 V488
           A356 356 0 0 1 868 488
           V856 H724 V488
           A212 212 0 0 0 300 488
           V856 Z"
        fill="#16181A"/>
  <path d="M512 232 V470"
        stroke="#16181A" stroke-width="112"/>
  <circle cx="512" cy="628" r="118" fill="#1E9E4A"/>
</svg>
```

**Dunkel**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#17191B"/>
  <path d="M156 856 V488
           A356 356 0 0 1 868 488
           V856 H724 V488
           A212 212 0 0 0 300 488
           V856 Z"
        fill="#E9ECEE"/>
  <path d="M512 232 V470"
        stroke="#E9ECEE" stroke-width="112"/>
  <circle cx="512" cy="628" r="118" fill="#1E9E4A"/>
</svg>
```

### L – Domovia · Der Rückweg

**Idee:** Eine durchgehende Leitung kehrt in einem großen Bogen vom grünen Standortpunkt zum eigenen Haus zurück.

**Hell**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#DDE0E3"/>
  <path d="M390 370 H634
           A192 192 0 0 1 634 754
           H474"
        fill="none" stroke="#16181A"
        stroke-width="120"/>
  <path d="M140 286 L310 144 L480 286
           V498 H140 Z"
        fill="#16181A"/>
  <circle cx="310" cy="754" r="108" fill="#1E9E4A"/>
</svg>
```

**Dunkel**

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#17191B"/>
  <path d="M390 370 H634
           A192 192 0 0 1 634 754
           H474"
        fill="none" stroke="#E9ECEE"
        stroke-width="120"/>
  <path d="M140 286 L310 144 L480 286
           V498 H140 Z"
        fill="#E9ECEE"/>
  <circle cx="310" cy="754" r="108" fill="#1E9E4A"/>
</svg>
```

### Empfehlung aus Teil 1

| Rang | Entwurf | Stärke | Schwäche |
|---:|---|---|---|
| 1 | **J – Homevia** | Haus, Verbindung und Endpunkt in einer einzigen Silhouette | Kann als Smart-Home-Anschluss verstanden werden |
| 2 | L – Domovia | Ungewöhnliche, erzählerische Wegführung | Etwas komplexer; entfernt an ein Fragezeichen erinnernd |
| 3 | K – Lumidom | Sehr reduzierte, markenfähige Geometrie | Verwechslungsgefahr mit Kopfhörer- oder Beleuchtungs-App |

**J ist mein Favorit.** Die Leitung ist Bestandteil des Hauses, kein nachträglich aufgesetztes technisches Piktogramm. Das passt besonders gut zur Produktidee und ließe sich in der gesamten Bildwelt fortführen.

---

## 2. Gemeinsame Bewertung A–L

**Methodische Einschränkung:** Eine tatsächlich blinde Bewertung ist nicht möglich, weil die Vergleichsbilder bereits Bestandteil derselben Anfrage sind und ich meine eigenen Entwürfe kenne. Ich bewerte deshalb nach einem einheitlichen Raster, ohne Urheberbonus. Teil 1 bleibt unverändert.

| Wissensstand | Grundlage |
|---|---|
| **Sicher** | Sichtbare Eigenschaften von A–I in den gelieferten Größen und Startbildschirmen; Geometrie und Farbwerte von J–L |
| **Aus dem Gedächtnis** | Erscheinungsbild der genannten VPN-Wettbewerber; keine aktuelle Markenrecherche |
| **Einschätzung** | Sämtliche Designnoten, Markenwirkung und erwartete Wiedererkennbarkeit. J–L konnte ich nicht tatsächlich rendern und auf einem iPhone prüfen. |

**Bewertungsmaßstab:** 1 = schwach, 3 = brauchbar, 5 = ausgezeichnet. Alle Kriterien gleich gewichtet. Bei B zählt die jeweils stärkste plausible Namenskombination.

- **A:** Erkennbarkeit bei 60 px
- **B:** Name und Markenidee
- **C:** Eigenständigkeit
- **D:** Qualität hell/dunkel
- **E:** Gestalterische Professionalität

| Rang | Symbol | A | B | C | D | E | Σ /25 | Urteil |
|---:|---|---:|---:|---:|---:|---:|---:|---|
| **1** | **G – Router unter Dach** | 5 | 5 | 4 | 5 | 4 | **23** | Beste unmittelbare Produktgeschichte. Sehr überzeugend im Startbildschirm. |
| **2** | **J – Hausleitung** | 4 | 5 | 5 | 5 | 4 | **23** | Stärkste individuelle Zeichenidee. Kleinformat noch praktisch zu bestätigen. |
| **3** | **L – Rückweg** | 4 | 5 | 4 | 5 | 4 | **22** | Eigenständige Verbindung von Weg und Zuhause. Etwas erklärungsbedürftiger. |
| 4 | H – D mit Leuchte | 5 | 3 | 3 | 5 | 5 | **21** | Sehr sauber konstruiert. Ohne Namen allerdings nahezu beliebiges Firmenzeichen. |
| 5 | K – Tunnellicht | 4 | 4 | 4 | 5 | 3 | **20** | Merkfähig, aber die Lampen- beziehungsweise Kopfhörerlesart konkurriert mit dem Tunnel. |
| 6 | E – Haus mit Punkt | 5 | 4 | 2 | 5 | 3 | **19** | Tadellos lesbar, aber austauschbares Smart-Home-Piktogramm. |
| 7 | B – H mit Leuchte | 4 | 4 | 3 | 4 | 3 | **18** | Passendes Monogramm für Homevia. Der mittlere Verbinder wirkt mechanisch kleinteilig. |
| 7 | D – Winkelverbindung | 4 | 3 | 4 | 4 | 3 | **18** | Eigenständig und technisch, aber eher Netzplan oder Schaltbild als Zuhause. |
| 7 | F – Dach mit Leitung | 5 | 3 | 2 | 5 | 3 | **18** | Stark reduziert; leider dominiert der Aufwärtspfeil. Zu nah an der VPN-Pfeilwelt. |
| 10 | A – Haus im Kreis | 5 | 3 | 2 | 4 | 3 | **17** | Markant, aber generisch. Grüne Hausfläche widerspricht dem Prinzip „Farbe nur als Leuchte“. |
| 11 | C – Haus mit roter Strecke | 4 | 3 | 4 | 3 | 2 | **16** | Interessante Geschichte, visuell aber Warnung, Unterbrechung oder beschädigte Verbindung. |
| 12 | I – Statusliste | 3 | 2 | 2 | 4 | 2 | **13** | Ein verkleinertes Bedienfeld, kein überzeugendes Markenzeichen. |

**Gleichstand G/J:** G gewinnt aufgrund der nachweisbar guten Darstellung in den vorliegenden Kleinformaten und der unmittelbar verständlichen Router-Assoziation. J hat aus meiner Sicht das größere Potenzial für eine eigenständige Marke, ist aber noch nicht vergleichbar praktisch geprüft.

### Gesamtplätze 1–3: jeweils zwei konkrete Verbesserungen

#### Platz 1 – G: Router unter Dach

1. **Mehr Luft zwischen Dach und Gerät.** Das Gehäuse in der 180-px-Fassung etwa 5–6 px nach unten versetzen. Der gegenwärtig enge Abstand lässt beide Elemente im Kleinformat beinahe zusammenlaufen.
2. **Leuchten rhythmisch ausrichten.** Gleiche sichtbare Zwischenräume zwischen den drei Punkten herstellen, nicht bloß ihre Mittelpunkte verteilen. Die grüne Leuchte als bewussten Abschluss der Reihe erhalten.

**Nicht ändern:** Die beiden grauen Leuchten sind keine überflüssige Dekoration. Gerade sie machen aus dem Rechteck einen Router.

#### Platz 2 – J: Hausleitung

1. **Unteren Haussteg kräftigen.** Den Leitungseintritt von `y=705` auf ungefähr `y=685` anheben. Dadurch wird der untere Steg optisch robuster.
2. **Leuchte leicht vergrößern.** Radius von 84 auf etwa 90 Einheiten erhöhen, Aussparung bei 140 belassen. Bei 29 px gewinnt der grüne Endpunkt dadurch Präsenz.

#### Platz 3 – L: Rückweg

1. **Leitung kräftigen.** Strichbreite von 120 auf ungefähr 136 Einheiten erhöhen. Momentan könnte die Hausfläche gegenüber dem Bogen zu schwer wirken.
2. **Punkt stärker an die Leitung anbinden.** Waagerechtes Leitungsende von `x=474` auf `x=458` verschieben. Der verbleibende Abstand beträgt dann 40 statt 56 Einheiten.

*Die Maßänderungen sind konkrete Gestaltungsvorschläge, keine empirisch ermittelten Idealwerte.*

### Was ich ausdrücklich verwerfen würde

| Entwurf | Grund |
|---|---|
| **A** | Eine vollständige grüne Hausfläche verwässert das visuelle System der Statuslampen. |
| **C** | Eine dauerhaft rote, unterbrochene Verbindung ist für eine Schutz-App die falsche Botschaft. |
| **F** | Der vermeintliche Heimweg wird zu leicht als Upload oder Richtungspfeil gelesen. |
| **I** | Zeigt die Oberfläche statt der Marke. Als Illustration innerhalb der App wesentlich geeigneter. |

**Grundsätzlicher Einwand:** Die grüne Leuchte darf auf dem statischen App-Symbol nicht als verlässliche Live-Anzeige des VPN-Zustands kommuniziert werden. Sie ist hier ein Markenelement. Den tatsächlichen Schutzstatus muss die App eindeutig separat vermitteln.

---

## 3. Welches Symbol passt zu welchem Namen?

| Name | Beste Wahl | Zweite Wahl | Begründung |
|---|---|---|---|
| **Homevia** | **G – Router unter Dach** | J – Hausleitung | Der Name liefert das „über Zuhause“, das Symbol zeigt das konkrete technische Ziel. |
| **Lumidom** | **K – Tunnellicht** | E – Haus mit Punkt | Die Leuchte trägt die Namensidee. K ist individueller, E leichter verständlich. |
| **Domovia** | **L – Rückweg** | H – D mit Leuchte | Die Wegführung übersetzt den Namen unmittelbar. H wäre die abstraktere, seriösere Markenvariante. |

### Meine Empfehlung: **Homevia + G**

| Gesichtspunkt | Einschätzung |
|---|---|
| Verständlichkeit | „Home“ vermittelt das wichtigste Produktmerkmal unmittelbar. |
| Differenzierung | Der Router unter dem Dach unterscheidet sich deutlich von der üblichen VPN-Symbolik. |
| Produktwahrheit | Zeigt den eigenen Heimrouter statt eines anonymen VPN-Servernetzes. |
| Markenwelt | Das Gerät mit Statuslampen lässt sich konsequent in App, Website und Onboarding fortsetzen. |
| Geschäftsmodell | Die Geräteästhetik passt zu einem eigenständigen Werkzeug mit Einmalkauf besser als eine inszenierte Sicherheitswelt. |

**Homevia + J** ist die ernsthafte Alternative, falls die langfristige Eigenständigkeit der Marke höher gewichtet wird als die spontane Produkterklärung.

Lumidom wäre mir zu nah an Beleuchtung und Smart Home. Domovia klingt eigenständiger, erklärt sich im deutschsprachigen Markt aber vermutlich weniger schnell. Das sind sprachliche Einschätzungen, keine Ergebnisse aus Nutzertests. Marken-, Domain- und App-Store-Verfügbarkeit sind nicht geprüft.

**Mein Schlussurteil:** G ist nicht das spektakulärste Zeichen, aber für dieses konkrete Produkt das überzeugendste. Die App verkauft keine abstrakte Sicherheit, sondern die Verbindung zum eigenen Router. Genau diesen Unterschied würde ich sichtbar machen.
