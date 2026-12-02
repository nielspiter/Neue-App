# Gegenlesen: frage-bezahlmodell-1

Stand: 2026-12-02 22:16 UTC · Modell: moonshotai/kimi-k3.1-pro (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/strategie-bezahlmodell-auftrag.md docs/qualitaet/gegenlesen/eingabe/strategie-bezahlmodell-vorschlag.md · geschätzte Kosten: 0.11 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

Hinweis: Dieses Modell liest keine Bilder; es bekam nur den Textteil.

**Kennzeichnung:** **[S]** sicher aus dem Auftrag oder rechnerisch nachvollziehbar · **[E]** aus dem Gedächtnis, aktuelle Dokumentation/Rechtslage nicht live geprüft · **[Sch]** Schätzung oder selbst gesetzte Entscheidungsschwelle, keine Benchmark. Die genannten RevenueCat-, Cal-AI- und Duolingo-Zahlen kann ich hier nicht verifizieren.

## 1. Zahlen und Annahmen prüfen

| Punkt | Urteil |
|---|---|
| „Harte Schranke verdient fünf- bis achtmal so viel“ | **[S]** 3,09/0,38 = **8,13**, 10,7/2,1 = **5,10**. Die Spanne beschreibt also nur die beiden Quotienten. **[E/Sch]** Das ist kein kausaler Modellvergleich: Produktart, Zielgruppe, Preis, Traffic und Ausführung unterscheiden sich. Daraus folgt nicht, dass GainPlate mit einer harten Schranke fünf- bis achtmal mehr verdient. |
| 30–60 Zahler je 1.000 Downloads heute | **[Sch]** 3–6 % sind eine Arbeitsannahme, keine eigene Messung. Für eine enge Zunehm-Nische ohne Werbebudget weder belegt noch besonders konservativ. |
| 21–45 Zahler bei Gratis-Stufe | **[Sch]** Der obere Wert liegt praktisch an der genannten Besten-marke. Ihn als gleich wahrscheinliche Obergrenze zu verwenden ist optimistisch. |
| Rund 18 € je Zahler | **[S]** Rechnerisch stimmt es: 60 % × 22,10 € + 40 % × 3 × 4,28 € ≈ **18,40 €**. **[Sch]** Jahresanteil, Drei-Monats-Verweildauer und Erstjahresmix sind unbelegt. Erstattungen, spätere Kündigungen, bezahlte KI-Nutzung und Steuerberatung/Support fehlen. |
| Nettoerlöse 22,10 €/4,28 € | **[S]** Rechnerisch korrekt bei 19 % deutscher Umsatzsteuer und 15 % Apple-Provision: Preis ÷ 1,19 × 0,85. Die 15-%-Berechtigung muss tatsächlich bestehen. |
| 28 % gegenüber 27 % = „also gleich“ | Zu bequem. Zwei nahe Prozentwerte belegen weder statistische Gleichheit noch gleiche Langzeitqualität. Zudem sagt Jahresabo-Bindung nichts über die deutlich kürzer lebenden Monatsabos. |
| KI-Kosten | **[S]** Die Tabellenrechnung stimmt bei 0,0057 € je Foto. Die rund 100 € Jahreskosten der Gratis-Stufe stimmen nur, wenn **dauerhaft 70 aktive Gratisnutzer** mit fünf Fotos pro Woche vorhanden sind. **[Sch]** Aktive Nutzer, Verteilung der Fotos und Nutzung zahlender Kunden sind unbekannt. Vermittler, Netzwerk, Fehlerwiederholungen und Arbeitszeit kosten ebenfalls etwas. |
| „Anderthalb- bis zweimal so viele Downloads“ | **[S]** Bei paarweisem Vergleich eurer Szenarien: 520/290 = **1,79**, 1.070/730 = **1,47**. Also rund **1,5–1,8×**, aber nur innerhalb eurer Annahmen. Über alle Endpunkte läge der Faktor zwischen 0,71 und 3,69. |
| Kostenrisiko „alles gratis“ | Richtig erkannt. **[S]** Schon rund 390 dauerhaft aktive Nutzer mit drei Fotos täglich erzeugen nach eurer Rechnung etwa 200 € KI-Kosten monatlich – ohne jede andere Ausgabe. |

**Die zentral fehlende Zahl:** Wie viele **zusätzliche, gleichwertige Downloads** erzeugt die Gratis-Stufe tatsächlich über Teilen, Creator und Mundpropaganda? Ohne diesen Multiplikator ist die Entscheidung nicht getroffen. Zweitwichtig: Aktivierung und W4-/W12-Bindung der Gratisnutzer; Downloads ohne anhaltende Nutzung erzeugen weder Empfehlungen noch Umsatz.

## 2. Grenze gratis und Premium

| Bereich | Einordnung |
|---|---|
| **Wahrscheinlich stärkster Kaufauslöser** | Der **automatische Wochen-Abgleich**: Gewichtsentwicklung + Ernährung → verständliche Anpassung von Ziel und Plan. Er erledigt wiederkehrende Denkarbeit und verspricht das eigentliche Ergebnis, nicht nur mehr Einträge. Der Wochenplan mit Einkaufsliste ist der zweite plausible Auslöser. |
| **Gehört unbedingt gratis** | Manuelles vollständiges Tagebuch, Suche/Strichcode, Tagesziele, Gewichtskurve, einfacher Wochenrückblick, Berichtigungen, Export/Sicherung sowie sämtliche Schutz- und Hilfefunktionen. Der Gratisnutzer muss einen **vollständigen kleinen Nutzen** erreichen können. |
| **Fotos gratis** | Fünf pro Woche sind ein ungünstiger Zwischenwert: zu wenig für ein regelmäßiges Zunehm-Tagebuch, aber dauerhafte KI-Kosten. Drei pro Woche sind als strenger Startwert kontrollierbarer. |
| **Premium** | Höheres Fotokontingent, automatische Ziel- und Plananpassung, Einkaufsliste, vertiefte Auswertungen und Komfortfunktionen. Rezepte aus Speisekarten und Fortschrittsfotos sind zunächst Nebensache, keine tragende Bezahlbegründung. |

**Drei wahrscheinlichste Fehler:**

1. **Gratis erzeugt keine Gewohnheit:** Drei bis fünf Einzelfotos pro Woche zeigen Bequemlichkeit, liefern aber keinen verlässlichen Ernährungstag. Nutzer bleiben beim manuellen Protokoll oder brechen ab.
2. **Das eigentliche Ergebnis wirkt künstlich abgeschnitten:** Wenn Gratis nur Daten sammelt und jede sinnvolle Rückmeldung Premium ist, entsteht keine begeisterte Weiterempfehlung. Ein einfacher, sicherer Wochenrückblick muss gratis bleiben; die Automatisierung darf kosten.
3. **Zu viele Premium-Bausteine statt eines klaren Versprechens:** Nährstoff-Entdecker, Maße, Widgets, Rezepte und Speisekarten verwässern das Angebot und vergrößern Wartungsaufwand. Verkauft zunächst: **„Jede Woche wissen, was du konkret ändern solltest.“**

## 3. Die drei Ideen des Inhabers

| Idee | Nutzen | Risiken | Urteil |
|---|---|---|---|
| **(a) Ein bis zwei Monate alles gratis** | Schnelles Lernen, mehr Nutzungsmaterial, mögliche erste Empfehlungen; ein langer Zeitraum passt grundsätzlich zu langsamer Gewichtsveränderung. | Unbegrenzte KI-Kosten, Gratis-Gewöhnung, verschobene Umsatzmessung, harter Übergang nach 30–60 Tagen. Kein Beleg, dass danach genügend Nutzer zahlen. | **Nicht für alle und nicht unbegrenzt.** Nur als datums- und kontingentbegrenzte Startaktion mit klarer Ansage und festem Kostenstopp. |
| **(b) Erst unbegrenzt gratis, später „funktioniert nicht mehr“** | Kurzfristig maximale Verbreitung und Nutzungsdaten. | Geplante Verschlechterung wirkt wie Ködern und Sperren: schlechte Bewertungen, Beschwerden, Vertrauensverlust und hohe vorherige KI-Kosten. Eine App-Store-Ablehnung ist nicht automatisch sicher, aber versteckte Einschränkungen und irreführende Darstellung schaffen vermeidbare Prüfungs- und Verbraucherrisiken. | **Ablehnen.** Falls ein Modell später geändert werden muss: früh ankündigen, Bestandsnutzer fair überführen, keine nachträglich erfundene technische Begründung. |
| **(c) Dauerhaft hochwertiger Gratis-Kern** | Geringe Kosten der lokalen Funktionen, echte Produktprobe, beste Grundlage für Mundpropaganda und langfristige Auffindbarkeit. | Niedrigere Zahlungsquote, dauerhafte Fotokosten, Gratis-Anker; dezent sichtbare Premium-Hinweise können vulnerable Nutzer trotzdem drücken. | **Ja, aber kontrolliert testen.** Vollständiger kleiner Gratisnutzen, enges Fotokontingent, keine Sperre des bestehenden Tagebuchs und keine künstliche Verknappung. |

## 4. Verbreitung ohne Budget

| Maßnahme | Realistische Bewertung |
|---|---|
| **Teilbares Ergebnisbild** | **Sinnvoll und sofort machbar.** Lokale Erzeugung, Teilen über iOS, keine Konten nötig. Es muss visuell ohne App-Erklärung verständlich sein. Aber: Ein Tellerbild ist noch kein virales Format; die Zahl „geteilte Bilder“ allein beweist keine Installationen. Gesundheits- und Körperdaten nie vorauswählen. |
| **Einladungscode** | Der Vorschlag ist **kein Einladungssystem**, sondern nur ein allgemeines Aktionsangebot. Ohne Server oder Konto könnt ihr weder Einladenden noch eindeutig eingeladene Personen zuverlässig verknüpfen. Als einfacher Kampagnencode nutzbar; Belohnung und Empfehlungsschleife vorerst streichen. |
| **Creator-Codes** | Technisch zur groben Zuordnung von Einlösungen brauchbar. Einlösungen sind weder Aufrufe noch zwingend Installationen. **Unbezahlte Creator mit Gratis-Premium abzuspeisen ist Wunschdenken**, sobald relevante Reichweite verlangt wird. Mit wenigen passenden Mikro-Creatorn beginnen; eindeutige Kampagnenlinks plus Codes verwenden. Cal-AI-Werte sind nicht übertragbar. |
| **Gründer-Phase** | Machbar, wenn zeitlich und mengenmäßig gedeckelt. Sechs Wochen **plus dauerhafter Gründerpreis** ist doppelt großzügig und verankert einen dauerhaft niedrigen Preis. Eine verlängerte Testphase reicht; ein echter dauerhafter Rabatt nur bei bewusster Marge-Entscheidung. |

**Es fehlen vor allem:** starke App-Store-Seite mit Screenshots/Video und passenden Suchbegriffen; eigene wiederholbare Kurzvideos aus dem echten Produkt; ein guter erster Nutzen innerhalb weniger Minuten; Teilen erst nach einem erreichten Ergebnis; freiwillige, unbelohnte Bewertungsanfrage zum passenden Zeitpunkt; direkte Zusammenarbeit mit wenigen geeigneten Ernährungs-/Fitness-Stimmen; Messung über App-Store-Kampagnenlinks. Ohne eigene regelmäßige Inhalte bleibt „TikTok“ ein Kanalwunsch, kein Vertriebsplan.

## 5. Apple-Regeln und EU-Recht

| Thema | Prüfung |
|---|---|
| **Angebotscodes** | **[E]** Die genannten Eckwerte – bis zu einer Million Einmalcode-Einlösungen je App und Quartal, eigene Codes mit bis zu 25.000 Einlösungen, konfigurierbare Berechtigung für neue/bestehende/frühere Abonnenten, maximale Gültigkeit von sechs Monaten – entsprechen meinem Verständnis. **Für 2026 in App Store Connect und der aktuellen Apple-Dokumentation prüfen**, insbesondere Codearten, Testangebote, Kombinierbarkeit und Berichte. Codes lösen weder Einladungszuordnung noch Betrugsabwehr. |
| **Richtlinie 3.1.1** | **[E]** Die Kernaussage stimmt: Digitale Premiumfunktionen dürfen nicht über eigene Schlüssel oder externe Freischaltmechanismen am In-App-Kauf vorbei geöffnet werden. Apples eigene Angebotscodes sind dafür der vorgesehene Weg. Ein externer Einladungszähler dürfte nicht als eigener Freischaltschlüssel dienen. Ausnahmen und EU-spezifische Regelungen nicht eigenmächtig interpretieren. |
| **Richtlinie 3.2.2** | **[E]** Keine erzwungene Bewertung, Rezension oder vergleichbare Aktion als Zugangsvoraussetzung. Freiwilliges Teilen ist etwas anderes. „Poste ein Video und erhalte Premium“ sollte nicht ohne ausdrückliche aktuelle Prüfung als sicher behandelt werden. |
| **Creator-Werbung** | **[E]** Kostenloses Premium, Codes, Vergütung oder sonstige Gegenleistungen können eine Kennzeichnungspflicht auslösen; maßgeblich sind konkrete Vereinbarung, Land und Darstellung. Vertraglich eine klare, sofort erkennbare Kennzeichnung wie **„Werbung“** verlangen, nicht auf ein unauffälliges „#collab“ vertrauen. Reichweiten- oder Umsatzversprechen nicht erfinden. |
| **Preise** | **[E]** Für Verbraucher müssen Gesamtpreis inklusive Umsatzsteuer, Abo-Zeitraum, automatische Verlängerung, Testbedingungen, Zeitpunkt der ersten Abbuchung und Kündigungsweg klar sein. Beim Jahresabo **30,99 € pro Jahr** prominent nennen; „2,58 €/Monat“ nur als rechnerischer Monatswert daneben. Testende und danach geltender Preis dürfen nicht versteckt werden. |
| **Rechtlich prüfen lassen** | Creator-Verträge und Werbekennzeichnung in den Zielländern; Preis-/Gründeraktionen und irreführende Knappheit; Verbraucherinformationen und Widerruf/Kündigung; Datenschutz bei Gewichts-, Gesundheits- und Fotoauswertung; Aussagen zu gesundem Zunehmen und mögliche Einstufung als Medizinprodukt, falls künftig Diagnose- oder Behandlungsversprechen hinzukommen. Dies ist keine Rechtsberatung. |

## 6. Schutz gefährdeter Nutzer

Schädlich wären insbesondere:

- **Kaufdruck nach Gewichtsverlust, ausgelassenen Mahlzeiten oder wenig Appetit**, etwa „Du verlierst dein Ziel – kaufe jetzt Premium“.
- **Sperren von Verlauf, manuellem Tagebuch, Export, Pausieren oder Hilfsangeboten**, weil das Fotokontingent verbraucht oder der Test beendet ist.
- Countdowns, Streak-Verlust, Scham, drohende Datenverluste, Körpervergleiche und „Nur heute“-Angebote.
- Ein kostenpflichtiger „Sicherheits-“ oder „Schonmodus“; Sicherheit darf nie Premium sein.
- Aufforderungen zum Teilen von Gewicht, Körperbildern oder Kalorienwerten als Standard.

Besser: jederzeit erreichbarer ruhiger Modus mit weniger Ziel- und Kaufinformationen, neutrale Hinweise ohne Diagnose, keine Kaufseite unmittelbar nach belastenden Eingaben und klare Empfehlung professioneller Hilfe bei Warnsignalen. Gewichtsverlauf und Schutzinformationen bleiben dauerhaft frei zugänglich.

## 7. Empfehlung

### Modell und Startwerte

| Element | Startwert |
|---|---|
| Grundmodell | **Kontrollierter Freemium-Test**, das bisherige Modell bleibt als Vergleichsgruppe/Vorperiode erhalten. Nicht aufgrund fremder Benchmarks vollständig umstellen. |
| Gratis | Vollständiges manuelles Tagebuch, Suche/Strichcode, Ziele, Gewichtskurve, einfacher Wochenrückblick, Export/Sicherung, Schutz/Hilfe, Teilen sowie **3 Foto-Schätzungen pro Woche**, volle Qualität, keine Übertragung nicht genutzter Fotos. |
| Premium | Mehr Fotos, automatischer Wochen-Abgleich mit Zielanpassung, Wochenplan/Einkaufsliste und vertiefte Auswertungen. |
| Test | **14 Tage**, ausdrücklich gestartet; danach kostenpflichtige Verlängerung nur nach klarer Information. Abbuchungstag und Preis vor Start, neutrale lokale Erinnerung zwei Tage vorher. Nach Ende läuft der Gratis-Kern weiter. |
| Preise | Zunächst **5,99 € monatlich / 30,99 € jährlich** behalten, damit nicht Preis und Modell gleichzeitig geändert werden. |
| Startaktion | Statt Gründer-Dauerrabatt: **[Sch] 300 Aktionscodes mit 30 Tagen Premium statt 14**, zeitlich begrenzt, höchstens 1 Foto täglich während der Aktion. Kostenstopp für gratis verursachte KI bei **100 €/Monat**, Gesamtausgaben weiter unter 200 €. Kein späteres „App funktioniert nicht mehr“. |

### Drei Kennzahlen und Abbruchregeln

Die Prozentwerte sind **[Sch] interne Start-Schwellen**, keine Branchenstudien. Jeweils ausgereifte Kohorten verwenden.

| Kennzahl | Nach 30 Tagen | Nach 90 Tagen |
|---|---|---|
| **1. W4-Bindung aktivierter Gratisnutzer**: Aktivierung = mindestens ein sinnvoll protokollierter Tag; Bindung = in Woche 4 an mindestens zwei Tagen aktiv | Unter **10 %**: Gratis-Kern liefert zu wenig Wert. Ab **20 %**: vertretbarer Start. | Bleibt sie unter 10 % oder fällt deutlich, Kontingent/Erlebnis ändern; nicht einfach mehr Gratis-Fotos verteilen. |
| **2. Netto-Deckungsbeitrag je Download** nach Apple/Umsatzsteuer, abzüglich KI und Erstattungen | Nur Frühindikator; wegen 14-/30-Tage-Tests und Jahreszahlungen nicht allein entscheiden. | Liegt er zwei Kohorten lang unter **70 % des bisherigen Modells**, zurückstellen oder enger fassen. |
| **3. Download-Multiplikator durch Gratis-Verbreitung**: organische Downloads gegenüber Vergleichszeitraum/-gruppe, soweit über Kampagnenlinks/Codes und Store-Daten eingrenzbar | Kanäle und Ausgangswert prüfen; kein Erfolg allein an Shares festmachen. | Er muss den schwächeren Deckungsbeitrag ausgleichen. Bei euren Beispielrechnungen ungefähr **1,5–1,8×**; maßgeblich ist stets `neuer DB je Download × Multiplikator ≥ alter DB je Download`. |

**Umstellungsregel:** Nach 90 Tagen nur beibehalten, wenn Bindung ausreichend ist und die kombinierte Rechnung aus Deckungsbeitrag und Download-Multiplikator mindestens das alte Modell erreicht. Bei Überschreitung des Kostenstopps sofort keine neuen Gratis-Aktionen mehr ausgeben. Änderungen ankündigen und Bestandsnutzern eine faire Übergangsfrist geben; niemals gespeicherte Daten oder manuelle Basisfunktionen s
