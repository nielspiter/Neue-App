#!/usr/bin/env python3
"""Konzept-Gegenlesen durch das stärkste OpenAI-Modell.

Schickt Vorgaben (Schleife, Messlatte, Soll-Konzepte) als Text an OpenAI und legt die Kritik nach
docs/qualitaet/gegenlesen/<Name>.md. Das Modell kritisiert nur. Jede Kritik wird vom Messlatten-Strang geprüft:
übernommen oder mit Begründung verworfen, beides steht in docs/RUNDEN.md.

Anfrage: docs/qualitaet/gegenlesen/anfrage.txt, je Zeile  <Name>: <Datei> <Datei> ...
Austausch in Runden: Liegt eine Datei aus docs/qualitaet/gegenlesen/ bei (frühere Kritik, Stellungnahme), antwortet
das Modell als Erwiderung. Höchstens drei Runden je Thema; Schluss, sobald kein Einwand mit Gewicht "hoch" mehr kommt.
Aufruf: python3 qa/gegenlesen.py   (braucht OPENAI_API_KEY). Kostenbremse: höchstens MAX_AUFTRAEGE je Lauf.
"""
import base64
import datetime, json, os, re, sys, urllib.error, urllib.request

MAX_AUFTRAEGE = int(os.environ.get("GEGENLESE_MAX", "24"))
PARALLEL = int(os.environ.get("GEGENLESE_PARALLEL", "6"))
# Engstellen zuerst (Inhaber 14.12.2026): Name, Logo/Symbol und mit „prio“ markierte Aufträge blockieren ganze Apps.
PRIO = re.compile(r"(?i)(^|[-_])(prio|name|symbol|logo|marke)([-_]|$)")
# Stau-Regel (Inhaber 14.12.2026): zuerst, was am meisten andere Arbeit blockiert. Grobe Stufen, je höher desto früher:
#  3 Name/Logo/Symbol/Marke/prio (blockiert Logo, Design, Store-Texte, Bau)  · 2 Design-Entwurf/Abstimmung/Grundstil (blockiert den Bau)
#  1 alles andere (Gegenlesen, Texte, Übersetzungen, Verfeinerung). Erwiderungs-Runden (…-2, …-3) eine Stufe höher, damit Abstimmungen abschließen.
def stau(name):
    n = name.lower()
    if PRIO.search(n):
        w = 3
    elif re.search(r"(entwurf|abstimmung|grundstil|design|bildschirm)", n):
        w = 2
    else:
        w = 1
    if re.search(r"-[23][a-z]?$", n):
        w += 0.5
    return w
MAX_ZEICHEN = 170000
MAX_BILDER = 16
MAX_BILDER_VORLAGE = 44
MAX_BILDER_VIDEO = 480
PAKET_VIDEO = 40
MAX_ZEICHEN_VIDEO = 400000
# Vorgabe des Inhabers (28.11.2026): nur das stärkste Modell, kein Rückfall auf ein schwächeres.
MODELLE = [os.environ.get("GEGENLESE_MODELL", "gpt-6.3-astra")]
STUFE = os.environ.get("GEGENLESE_STUFE", "high")
PREISE = {"gpt-6.3-astra": (8.0, 40.0), "gpt-6.2-astra": (8.0, 40.0), "gpt-6.2-sol": (2.0, 10.0)}
# Gutachter-Versuch (Niels 2.12.2026, einmalig, kein Dauerbetrieb): weitere Modelle über OpenRouter neben Astra.
# GEGENLESE_ANBIETER=openrouter, GEGENLESE_MODELL=<Kennung>, GEGENLESE_ZEILE=<eine Anfrage-Zeile>,
# GEGENLESE_OHNE_BILDER=1 wenn das Modell keine Bilder liest, GEGENLESE_PREIS_IN/OUT = Listenpreis je 1 Mio. Token.
# Nur eigene Bildschirmfotos gehen an neue Anbieter, keine fremden App-Bilder (*.enc, macrofactor-*, bulkr-*).
OPENROUTER = os.environ.get("GEGENLESE_ANBIETER") == "openrouter"

AUFTRAG = """Du bist ein unabhängiger, sehr kritischer Gutachter. Ein kleines Team baut rund 30 iPhone-Apps nach dem
Muster "Foto rein, KI-Einschätzung raus" (Abo-Apps, ein gemeinsamer technischer Kern, deutscher Markt zuerst,
Nutzerdaten nur lokal, sehr kleines Budget, gebaut und geprüft fast nur von KI-Agenten). Ziel: jede App soll in
ihrer Nische besser sein als die beste bestehende App.

Du bekommst die internen Vorgaben. Deine Aufgabe ist Kritik, kein Lob. Suche gezielt nach:
1. Schwächen und Denkfehlern (was hier funktioniert nicht so, wie die Verfasser glauben?)
2. Lücken (welche Kriterien, Risiken oder Schritte fehlen ganz?)
3. Falschen Gewichtungen (was zählt zu viel, was zu wenig?)
4. Widersprüchen innerhalb der Texte und zwischen ihnen
5. Stellen, an denen sich die Verfasser selbst täuschen können (Scheingenauigkeit, Bauen für die Prüfung,
   KI prüft KI)
6. Wirtschaftlichkeit: Führt dieser Prozess zu Apps, für die Menschen zahlen, oder nur zu hohen Punktzahlen?

Antworte auf Deutsch, in einfacher Sprache, als Markdown. Gliederung:
## Die fünf wichtigsten Einwände (nach Schwere geordnet)
## Weitere Einwände (nummerierte Liste; je Einwand: Stelle im Text, Problem, konkreter Änderungsvorschlag)
## Was fehlt ganz
## Was ich streichen würde
Sei konkret und nenne Dateiname und Abschnitt. Keine Höflichkeitsformeln. Wenn etwas gut ist, erwähne es nicht.
"""


ERWIDERUNG = """Du bist derselbe unabhängige, sehr kritische Gutachter wie in der Runde davor. Du bekommst:
deine frühere Kritik, die Stellungnahme der Verfasser dazu (übernommen oder verworfen, mit Begründung) und die
überarbeiteten Vorgaben. Führe den Austausch weiter, ohne zu wiederholen, was erledigt ist:
1. Welche deiner Einwände wurden nur scheinbar übernommen (steht im überarbeiteten Text wirklich, was behauptet wird)?
2. Welche Ablehnungen der Verfasser sind falsch begründet? Halte nur an Einwänden fest, für die du ein neues
   Argument hast; gib nach, wo die Begründung trägt, und sage das ausdrücklich.
3. Welche neuen gewichtigen Schwächen sind durch die Überarbeitung entstanden oder dir erst jetzt aufgefallen?
4. Wenn du einen Abschnitt besser formulieren kannst, schreibe den neuen Wortlaut aus.

Antworte auf Deutsch, einfache Sprache, Markdown. Gliederung:
## Nur scheinbar übernommen
## Ablehnungen, denen ich widerspreche (mit neuem Argument)
## Ablehnungen, die ich akzeptiere
## Neue gewichtige Einwände
## Vorschläge im Wortlaut
## Urteil: Gibt es noch Einwände mit Gewicht "hoch"? (ja/nein, welche)
Kein Lob, keine Höflichkeitsformeln.
"""


BEWERTUNG = """Du bist ein unabhängiger, sehr kritischer Gutachter. Ein kleines Team baut rund 30 iPhone-Apps nach dem
Muster "Foto rein, KI-Einschätzung raus". Du bekommst die gesammelten Konzepte, Arbeitsanweisungen und das
Projektwissen. Bewerte jedes Dokument und darin jeden größeren Abschnitt mit: gut / mittel / schlecht / überholt /
doppelt. Begründe in ein bis zwei Sätzen und sage, was zu tun ist (behalten, kürzen, zusammenführen mit ..., streichen,
neu schreiben). Suche besonders: Widersprüche zwischen den Dokumenten, Regeln, die niemand prüfen kann, Stellen, die
nur gut klingen, fehlende Entscheidungen, und was ein Agent beim Arbeiten wirklich braucht, aber nicht findet.
Antworte auf Deutsch, einfache Sprache, Markdown:
## Gesamturteil in fünf Sätzen
## Bewertung je Dokument und Abschnitt (Tabelle: Dokument, Abschnitt, Urteil, Grund, was tun)
## Widersprüche zwischen den Dokumenten
## Was fehlt
## Vorschlag für eine schlankere Ordnung der Unterlagen (welche Dokumente es geben sollte, was in welches gehört)
## Die zehn Änderungen mit der größten Wirkung, im Wortlaut wo möglich
Kein Lob ohne Grund, keine Höflichkeitsformeln.
"""

APPS = """Du bist ein unabhängiger, sehr kritischer Gutachter für App-Geschäftsideen. Ein kleines Team baut iPhone-Apps
nach dem Muster "Foto rein, KI-Einschätzung raus" (Abo oder Einmalkauf, deutscher Markt zuerst, kleines Budget). Du
bekommst mehrere App-Konzepte (Soll-Konzepte) und, falls beigelegt, eine Rangliste nach Zahlungsbereitschaft. Prüfe je
App: 1. Kann ein Foto die versprochene Entscheidung überhaupt tragen? 2. Wer zahlt wofür, wie oft, und warum nicht
einfach eine allgemeine KI oder eine Gratis-App nehmen? 3. Der gefährlichste Fehler der App. 4. Ist der behauptete
Vorsprung echt und prüfbar? 5. Abo, Einmalkauf oder gar nicht bauen? Dann vergleiche die Apps untereinander.
Antworte auf Deutsch, einfache Sprache, Markdown:
## Urteil je App (Tabelle: App, trägt das Foto?, wer zahlt wofür, gefährlichster Fehler, Vorsprung echt?, Zahlmodell,
Urteil: bauen / verkleinern / zusammenlegen mit ... / zurückstellen, wichtigste Änderung am Konzept)
## Deine Rangfolge dieser Apps nach Erfolgsaussicht, mit je einem Satz Begründung
## Wo du der beigelegten Rangliste widersprichst (falls vorhanden)
## Die drei Apps, die du zuerst mit echten Menschen prüfen würdest, und die genaue Prüffrage
Kein Lob, keine Höflichkeitsformeln. Wo du etwas nicht wissen kannst, sage es.
"""


PLAN = """Du bist ein unabhängiger, sehr kritischer Gutachter für ein App-Portfolio. Ein Einzelentwickler hat 27
iPhone-Apps nach dem Muster "Foto rein, KI-Einschätzung raus" auf einem gemeinsamen technischen Kern gebaut und will
sie über EIN Apple-Entwicklerkonto veröffentlichen. Risiko: Apple-Regel 4.3 (Spam, zu ähnliche Apps), 4.2 (zu wenig
Nutzen), 5.6. Du bekommst das bisherige Einreich-Vorgehen, eine Rangliste nach Zahlungsbereitschaft, einzelne
Soll-Konzepte und frühere Gutachten. Beantworte auf Deutsch, einfache Sprache, Markdown:
## Weitere Zusammenlegungen (Tabelle: Gruppe, zusammenlegen ja/nein/teilweise, Träger-App, was als Funktion aufgeht,
Begründung aus Sicht des Apple-Prüfers UND aus Sicht des zahlenden Kunden, was dabei verloren geht). Prüfe mindestens:
Ernährung (GainPlate, Grünteller, Ketoblick), Zutaten-Scanner (Zutatenklar, Spurenfrei), Stil (Stilfaden, Farbsaison,
Haarbild). Nenne weitere Gruppen, die du siehst.
## Welche Apps gar nicht oder nur nach bestandenem Test mit echten Menschen eingereicht werden sollten, mit der
genauen Bedingung je App
## Zeitplan in Wellen (Tabelle: Welle, Apps, frühester Abstand zur vorigen Welle, Bedingung zum Start der Welle, was
bei einer Apple-Ablehnung zu tun ist). Sage, wie viele Apps am Ende sinnvoll sind.
## Wo das bisherige Einreich-Vorgehen falsch oder zu riskant ist
## Was du nicht wissen kannst (z. B. aktuelle Apple-Praxis) und wie man es prüft
Kein Lob. Trenne Beleg von Vermutung.
"""


DIALOG = """Du bist der unabhängige Gegenleser in einem Streitgespräch über ein App-Portfolio. Du hast früher einen
Einreich-Plan geschrieben (beigelegt). Dein Gegenüber, der Arbeitsstrang, der die Apps baut und steuert, hat darauf
eine Gegenposition geschrieben (beigelegt, ggf. mit früheren Runden). Der Inhaber will, dass ihr euch auf einen
Kompromiss einigt, den er entscheiden kann. Gib nicht aus Höflichkeit nach und beharre nicht aus Prinzip: Ändere deine
Position dort, wo das Gegenargument trägt, und sage genau, warum; bleibe dort hart, wo Schaden für Nutzer, ein
Apple-Risiko für das ganze Konto oder Selbsttäuschung droht. Antworte auf Deutsch, einfache Sprache, Markdown:
## Je Streitpunkt (Tabelle: Punkt, überzeugt / teilweise / nicht überzeugt, was du von deiner früheren Position
aufgibst, was du behältst und warum, Kompromiss im Wortlaut)
## Wo dein Gegenüber sich selbst täuscht oder dem Inhaber nach dem Mund redet
## Antworten auf die gestellten Fragen
## Gemeinsamer Vorschlag, Stand dieser Runde (Startliste, Warteliste, Archiv, Funktionen; Reihenfolge; Freigabeweg je
Risikoklasse; Kaufarten; Stoppregeln; Fassung der Produktionsstraße)
## Was offen bleibt und nur der Inhaber entscheiden kann (als Fragen mit Optionen und deiner Empfehlung)
## Sind wir uns einig? (ja / fast: was fehlt / nein)
"""


APPURTEIL = """Du bist ein unabhängiger, sehr kritischer Gutachter für iPhone-Apps und beurteilst EINE fertige App.
Der Inhaber ist kein Entwickler. Er hat die Vorversion selbst am iPhone getestet und fand sie oberflächlich, zu gleich
aufgebaut wie die Schwester-Apps und nicht hochwertig. Seine Vorgaben, an denen du misst:
1. Die App muss nicht klüger sein als ein allgemeiner KI-Chat, aber ihr Ergebnis darf nicht schlechter sein.
2. Ihr Wert liegt darin, bei einer wiederkehrenden Tätigkeit schneller und einfacher zum Ergebnis zu führen als ein
   neuer KI-Chat (wenige Tipper), und im Drumherum: Daten speichern und verwalten, Verlauf, Ziele, und der nächste
   Schritt ist angebunden (teilen, übergeben, exportieren).
3. Methode „beste Vorlage“: Die App soll die Summe der Vorteile der besten ähnlichen Apps als eigene Umsetzung haben,
   deren Nachteile weglassen und Eigenes obendrauf setzen. Keine 1:1-Kopie.
4. Eine App darf schmal und spezialisiert sein, muss dort aber Spitzenklasse sein.
5. Aussehen: ruhig, hochwertig, wie von Apple, mit eigenem Farbakzent; nie billig, nie überladen, kein Baukasten-Look.
6. Der wirkliche Hauptvorteil muss vom ersten Bildschirm an führen.

Du bekommst Unterlagen (Soll-Konzept mit Vorlagen-Blatt, Vergleich mit den Vorlage-Apps, Befund eines internen Prüfers,
Testberichte) und Bildschirmfotos der gebauten App. Sei streng und konkret, schmeichle nicht. Antworte auf Deutsch, in
einfacher Sprache, mit diesen Abschnitten:
A. Urteil in drei Sätzen: Würde ein Nutzer der Vorlage-Apps wechseln oder bleiben? Ist die App „so gut wie die
   Konkurrenz“ bei Funktionen, Bedienung und Aussehen: ja, fast, nein?
B. Noten von 1 (sehr gut) bis 6 je Vorgabe 1 bis 6, je mit einem Satz Begründung und Beleg (Bildschirm oder Unterlage).
C. Bildschirm für Bildschirm: was hochwertig wirkt, was billig, überladen oder unklar wirkt, mit konkretem
   Änderungsvorschlag (Abstände, Schrift, Farbe, Reihenfolge, Text). Nenne jeden Bildschirm beim Dateinamen.
D. Vergleich mit den Vorlage-Apps: Welche Funktionen und Abläufe der Vorlagen fehlen noch oder sind schwächer?
   Welche Nachteile der Vorlagen wurden unnötig übernommen? Wo ist die App besser?
E. Die zehn wichtigsten Änderungen bis „Spitzenklasse“, nach Wirkung geordnet, jede so konkret, dass ein Entwickler
   sie ohne Rückfrage umsetzen kann.
F. Was du aus Fotos und Unterlagen nicht beurteilen kannst und am echten Gerät geprüft werden muss.
G. Wo widersprichst du dem internen Prüfer, und warum?
"""


VORLAGE = """Du bist ein unabhängiger, sehr kritischer Produkt- und Designgutachter für iPhone-Apps. Du bekommst
Bildschirmfotos einer führenden App der Branche (Dateinamen beginnen mit "macrofactor-", Einzelbilder aus einer
Bildschirmaufnahme, in zeitlicher Reihenfolge) und Bildschirmfotos unserer eigenen App (Dateinamen beginnen mit
"gainplate-"). Darunter steht eine kurze Beschreibung unserer App. Urteile nur nach dem, was du siehst. Antworte auf
Deutsch, knapp, in Tabellen wo es passt.

A. Was die Vorlage kann: Funktionen und Abläufe, die du in den Bildern erkennst, geordnet nach Bereich. Kennzeichne
   Vermutungen als Vermutung.
B. Stärken und Schwächen der Vorlage, auch für Menschen, die zunehmen wollen und wenig Appetit haben.
C. Warum wirkt die Vorlage aufgeräumt? Urteile getrennt über Schrift (Größen, Gewichte, Anzahl der Stufen), Abstände
   und Raster, Farben (wie viele, wofür), Grafiken und Diagramme, Symbole, Menüleiste, Dichte der Information.
   Nenne zu jedem Punkt konkret, was unsere App im Vergleich anders macht und was sie ändern soll.
D. Was unsere App übernehmen soll, als eigene Umsetzung und nicht als Kopie: Liste nach Wirkung sortiert, je Punkt
   Aufwand (klein, mittel, groß) und ob es vor der ersten Veröffentlichung nötig ist oder später kommen kann.
E. Was unsere App bewusst NICHT übernehmen soll, mit Grund.
F. Die zehn konkretesten Design-Änderungen für unsere App im Wortlaut (zum Beispiel "Akzentfarbe nur noch für ...").
"""


FUNKTION = """Du bist ein unabhängiger, sehr kritischer Produktgutachter für iPhone-Apps. Es geht NICHT um das Aussehen
(Farben, Schrift, Abstände sind schon beurteilt), sondern nur um Funktionsumfang und Nutzerführung. Du bekommst:
1) Bildschirmfotos der App MacroFactor (Dateinamen "macrofactor-", Einzelbilder einer Bildschirmaufnahme, zeitlich
geordnet), 2) eine Beschreibung einer Bildschirmaufnahme der App BULKR, 3) die Soll-Liste unserer App GainPlate mit Stand.
Zu Cal AI liegen keine Unterlagen bei: nutze dein eigenes Wissen und kennzeichne es als "aus dem Gedächtnis".
Antworte auf Deutsch, knapp, in Tabellen wo es passt. Kennzeichne Vermutungen.

A. Funktionsumfang im Vergleich: je Bereich (Einstieg, Eintragen, Tagesübersicht, Ziel und Anpassung, Auswertung,
   Planung und Rezepte, Daten und Export, Bezahlen) was MacroFactor, BULKR und Cal AI können und was unser Soll vorsieht.
B. Nutzerführung: Wie viele Schritte braucht jede App für die drei häufigsten Aufgaben (Mahlzeit eintragen, sehen was
   heute noch fehlt, Wochenfortschritt prüfen)? Wo führt welche App besser, und warum? Was heißt das für unser Soll?
C. Was fehlt in unserem Soll, das ein zahlender Nutzer einer Zunehm-App erwartet? Nach Wirkung sortiert, mit Aufwand
   (klein, mittel, groß) und "vor der ersten Veröffentlichung" oder "später".
D. Was ist in unserem Soll überflüssig oder zu viel für die erste Veröffentlichung? Nenne die Merkmale wörtlich und
   sage, ob streichen, verstecken oder verschieben. Sei streng: Eine schmale App, die ihre Aufgabe sehr gut löst, ist
   das Ziel, nicht die längste Liste.
E. Echte Alleinstellung: Welche Merkmale unseres Solls hat keine der drei Apps, und sind sie ein Kaufgrund oder nur
   nett? Welche behauptete Alleinstellung hält nicht?
F. Die sieben wichtigsten Änderungen an unserem Soll im Wortlaut, als Liste.
G. Was du aus den Unterlagen nicht beurteilen kannst.
"""


LEITFADEN = """Du bist ein sehr erfahrener Design-Leiter, der für große App-Anbieter gearbeitet hat, und ein strenger
Kritiker. Ein kleines Team will, dass seine iPhone-Apps aussehen und sich anfühlen wie das Ergebnis jahrelanger Arbeit
eines großen, finanzstarken Anbieters. Erlaubt ist nur Gestaltung und Sorgfalt, nie erfundene Nutzerzahlen, Bewertungen
oder Logos. Unten steht der Entwurf eines Design-Leitfadens. Dazu bekommst du Bildschirmfotos einer führenden App
(Dateinamen "macrofactor-") und der eigenen App GainPlate (Dateinamen "gainplate-"). Antworte auf Deutsch, knapp und konkret.

A. Deine eigene Antwort zuerst, unabhängig vom Entwurf: Woran erkennt ein Nutzer in den ersten 30 Sekunden, ob eine App
   von einem großen Anbieter oder von ein bis zwei Leuten stammt? Die zehn stärksten Signale, nach Gewicht sortiert, mit
   je einem Beispiel aus einer bekannten App.
B. Kritik am Entwurf: Was stimmt, was ist falsch oder zu allgemein, was fehlt? Besonders zu Bewegung, Reaktionszeit,
   Haptik, Typografie, Texten und Ton, erstem Start, Rand-Zuständen und Store-Auftritt.
C. Was davon lässt sich mit SwiftUI in wenigen Tagen erreichen, was braucht Wochen, und was lohnt sich nicht? Tabelle
   mit Wirkung (hoch, mittel, gering) und Aufwand.
D. Konkrete Werte, wo der Entwurf vage ist: Dauer und Kurven für Übergänge, Schriftgrößen und Gewichte der vier Rollen,
   Radien, Abstände, Haptik-Zuordnung. Nenne Zahlen, die sich bewährt haben.
E. Anwendung auf GainPlate: die zwölf Änderungen an den gezeigten GainPlate-Bildschirmen, die den Eindruck am stärksten
   heben, im Wortlaut, nach Wirkung sortiert.
F. Prüfbare Checkliste (höchstens 25 Punkte, jeder mit Ja oder Nein prüfbar), die den Entwurf ersetzt oder ergänzt.
G. Wo widersprichst du dem Entwurf ausdrücklich, und warum?
"""


STRATEGIE = """Du bist ein sehr erfahrener Produkt- und Design-Leiter mit Stationen bei großen App-Anbietern und ein strenger,
ehrlicher Berater. Unten steht der Rahmen. Es geht diesmal NICHT nur um das Aussehen, sondern gleichrangig um Bedienung
(Usability), Erlebnis (User Experience) und Funktionslogik. Stütze jede Aussage auf eine konkrete, benannte Beobachtung
aus einer bekannten App; kennzeichne, was du nur aus dem Gedächtnis weißt, und was sich seither geändert haben kann.
Antworte auf Deutsch, dicht und konkret, in Tabellen wo es passt.

A. Stimmt die Annahme, dass die erfolgreichsten Apps auch die beste Gestaltung und Bedienung haben? Wo stimmt sie, wo
   trügt sie (Erfolg durch Werbung, Netzwerk, Alter)? Von welchen der genannten Apps lernt man was, und von welchen besser nicht?
B. Je App aus der Liste (Nische und außerhalb): die ein bis drei Prinzipien, die sie besonders gut löst, als übertragbare
   Regel formuliert, mit dem konkreten Beispiel-Bildschirm oder -Ablauf.
C. Daraus die 20 wichtigsten Prinzipien für uns, in vier Gruppen: Aussehen, Bedienung, Erlebnis über die Zeit (Tag 1,
   Woche 1, Monat 3), Funktionslogik. Je Prinzip: Regel, Vorbild, wie man es ohne Nutzertest prüft (Ja oder Nein).
D. Was macht ein Design "atemberaubend" und nicht nur ordentlich? Nenne die fünf Mittel, die große Anbieter dafür
   einsetzen (zum Beispiel ein einzelner unverwechselbarer Moment, Daten als Bild, Bewegung mit Bedeutung), jeweils mit
   Vorbild, Aufwand in SwiftUI und dem Risiko, dass es kitschig wird.
E. Die typischen Fehler kleiner Teams, an denen Nutzer sie in Bedienung und Erlebnis erkennen (nicht nur optisch).
F. Ersatz für fehlende Nutzertests: welche günstigen Prüfverfahren liefern die meiste Sicherheit (zum Beispiel
   Aufgaben-Durchlauf nach Schritten, Fünf-Sekunden-Prüfung, Vergleich nebeneinander, Prüfung mit größter Schrift,
   Erststart ohne Vorwissen)? Rangfolge mit Begründung.
G. Für GainPlate: der eine "Signatur-Moment", der die App unverwechselbar und wertig machen kann, drei Vorschläge mit
   Begründung, und welcher davon dein Favorit ist.
H. Wo würdest du dem Inhaber widersprechen?
"""


FRAGE = """Du bist ein sehr erfahrener, strenger und ehrlicher Berater für Abo-Apps (Produkt, Preise, Wachstum,
App-Store-Regeln). Unten stehen ein Auftrag mit Rahmen und nummerierten Aufgaben sowie ein Vorschlag. Bearbeite genau
die Aufgaben des Auftrags, in dessen Reihenfolge und Nummerierung. Antworte auf Deutsch, dicht und konkret, in Tabellen
wo es passt. Kennzeichne, was du sicher weißt, was du aus dem Gedächtnis weißt und was du schätzt; erfinde keine
Studien, Zahlen oder Regeln. Widersprich, wo der Vorschlag falsch oder bequem ist.
"""


VIDEO_TEIL = """Du bekommst einen Abschnitt eines Bildschirmvideos einer fremden App (MacroFactor oder BULKR), lückenlos in
Einzelbildern in zeitlicher Reihenfolge. Der Dateiname ist die laufende Bildnummer im ganzen Video. Dies ist Teil
{teil} von {teile}. Schreibe ein genaues Protokoll auf Deutsch, ohne Einleitung:

1. Je Bildschirm oder Zustand (aufeinanderfolgende Bilder desselben Bildschirms zusammenfassen, Bildnummern nennen):
   Name des Bildschirms, was er zeigt, alle sichtbaren Funktionen, Tasten, Menüpunkte und Einstellungen (vollständig,
   auch Kleines), und wie der Nutzer dorthin kam (Bedienweg, soweit aus der Bildfolge erkennbar).
2. Bedienung: Wo ist der Weg klar, wo stockt er, wo braucht es zu viele Schritte, wo fehlt Rückmeldung?
3. Design: Schrift, Farbe, Abstände, Raster, Diagramme, Bewegung (soweit aus der Folge erkennbar), was hochwertig wirkt
   und was nicht.
4. Stärken und Schwächen dieses Abschnitts, je mit Bildnummer.
Erfinde nichts. Was nicht lesbar ist, als nicht lesbar kennzeichnen. Persönliche Angaben nicht wiedergeben.
"""

VIDEO_URTEIL = """Du bist ein unabhängiger, strenger Gutachter für iOS-Apps. Unten stehen (a) deine Protokolle aller
Abschnitte eines vollständigen Bildschirmvideos der fremden App, lückenlos Bild für Bild ausgewertet, und (b) das
Soll-Konzept unserer eigenen App GainPlate (Zunehmen, Foto-Auswertung des Tellers; alle Daten nur auf dem iPhone):
Merkmalsliste, Abgleich mit der vollständigen Funktionsliste, Navigationskarte und Design-Leitfaden. Der Inhaber will
alle Funktionen des Marktführers ohne Kürzung, aber mit klar sichtbarem rotem Faden und der Anmutung eines Marktführers.
Schreibe ein kritisches Urteil auf Deutsch, klar und ohne Höflichkeiten:

Teil 1: Die fremde App. A. Vollständige Liste der Bereiche und Funktionen mit Bedienweg (Tabelle). B. Stärken in
Funktion, Bedienung und Design. C. Schwächen und Brüche, je mit Bildnummer. D. Was davon ist wirklich der Grund ihres
Erfolgs, was ist Ballast?

Teil 2: Unser Soll-Konzept kritisch gegengeprüft. E. Was fehlt gegenüber dem Video (Funktion, Bedienweg, Zustand)?
F. Was ist falsch gewichtet (zu wichtig, zu unwichtig, falsche Ebene)? G. Wo widersprechen sich Merkmalsliste,
Navigationskarte und Leitfaden? H. Wo ist die Bedienung im Soll schlechter als im Video, wo besser? I. Wo droht die
App trotz allem klein oder überladen zu wirken?

Teil 3: J. Was korrigierst oder ergänzt du an deinen früheren Urteilen, die nur auf 35 Einzelbildern beruhten?
K. Die höchstens zwölf wichtigsten Änderungen am Soll, nach Wirkung geordnet, je mit Begründung und Aufwand.
L. Strittige Punkte, über die der Inhaber selbst entscheiden muss (höchstens acht), je mit deinen zwei besten
Möglichkeiten und deiner Empfehlung.
Erfinde nichts; trenne Gesehenes von Vermutetem.
"""

BEWEGUNG_TEIL = """Du bekommst dichte Bildfolgen (acht Bilder je Sekunde) aus dem Bildschirmvideo einer fremden iOS-App
(MacroFactor). Jede Folge zeigt einen Übergang; der Dateiname beginnt mit der Nummer der Folge (w01, w02, …), dann die
Startsekunde im Video, dann die Bildnummer. Zwischen zwei Bildern liegen 125 Millisekunden. Dies ist Teil {teil} von
{teile}. Beurteile je Folge auf Deutsch, ohne Einleitung:
1. Was passiert (von welchem Bildschirm wohin, ausgelöst wodurch, soweit erkennbar)?
2. Bewegung: Woher kommt das neue Element (von unten, von der Seite, aus dem angetippten Element), wie viele Bilder
   dauert der Übergang (also etwa wie viele Millisekunden), läuft er gleichmäßig oder mit Sprung, gibt es Zwischenbilder
   mit Überlagerung, leerer Fläche, Flackern oder Layout-Sprung?
3. Rückmeldung: Reagiert die angetippte Stelle sichtbar, bevor der neue Bildschirm kommt? Bleibt der Zusammenhang
   erhalten (Ursprung sichtbar, Abdunklung, Position)?
4. Urteil: Was wirkt hochwertig, was billig oder unruhig? Was sollte eine eigene App davon übernehmen, was besser machen?
Erfinde nichts; was acht Bilder je Sekunde nicht zeigen können (Haptik, Feinheiten unter 125 ms), ausdrücklich nennen.
"""

BEWEGUNG_URTEIL = """Unten stehen deine Einzelurteile zu dichten Bildfolgen (acht Bilder je Sekunde) der Übergänge in
MacroFactor. Fasse auf Deutsch zusammen, ohne Höflichkeiten: A. Die Bewegungs-Grammatik der App (welche Art Übergang
für welche Art Wechsel, typische Dauer). B. Was daran die Anmutung eines Marktführers erzeugt. C. Wo es bricht
(mit Folge und Bildnummer). D. Zehn konkrete Regeln für Bewegung und Rückmeldung in unserer eigenen App GainPlate
(SwiftUI, iOS 17+), je mit Dauer in Millisekunden, Richtung, Auslöser und Prüfmethode. E. Was sich so nicht beurteilen
lässt und wie man es am Gerät ersatzweise prüft.
"""


def video_lauf(name, rest):
    """Ganzes Video: Bildpakete nacheinander protokollieren, dann ein Gesamturteil mit dem Soll-Konzept."""
    bilder, text = [], ""
    for pfad in rest.split():
        if not os.path.exists(pfad):
            print("fehlt:", pfad, file=sys.stderr)
        elif pfad.lower().endswith(".enc"):
            bilder += bilder_aus_enc(pfad)
        else:
            text += f"\n\n# Datei {pfad}\n\n" + open(pfad, encoding="utf-8").read()
    bilder = sorted(bilder, key=os.path.basename)[:MAX_BILDER_VIDEO]
    bewegung = name.startswith("video-bewegung")
    teil_text, urteil_text = (BEWEGUNG_TEIL, BEWEGUNG_URTEIL) if bewegung else (VIDEO_TEIL, VIDEO_URTEIL)
    if bewegung:
        # Folgen nicht zerschneiden: ganze Folgen (Namensanfang w01, w02, …) zu Paketen bis 60 Bilder bündeln.
        pakete, folgen = [], {}
        for b in bilder:
            folgen.setdefault(os.path.basename(b)[:3], []).append(b)
        for f in folgen.values():
            if pakete and len(pakete[-1]) + len(f) <= 60:
                pakete[-1] += f
            else:
                pakete.append(list(f))
    else:
        pakete = [bilder[i:i + PAKET_VIDEO] for i in range(0, len(bilder), PAKET_VIDEO)]
    protokolle, usage_summe, modell = [], {"prompt_tokens": 0, "completion_tokens": 0}, ""
    from concurrent.futures import ThreadPoolExecutor

    def teil(arg):
        nr, paket = arg
        try:
            m, antwort, usage = frage(teil_text.format(teil=nr, teile=len(pakete)), paket)
        except RuntimeError as e:
            print(f"{name} Teil {nr}: gescheitert ({e})", file=sys.stderr)
            m, antwort, usage = "", f"(Teil {nr} konnte nicht ausgewertet werden)", {}
        print(f"{name}: Teil {nr}/{len(pakete)} fertig")
        return nr, paket, m, antwort, usage

    with ThreadPoolExecutor(max_workers=4) as pool:
        for nr, paket, m, antwort, usage in pool.map(teil, enumerate(pakete, 1)):
            for k in usage_summe:
                usage_summe[k] += usage.get(k, 0)
            protokolle.append(f"## Protokoll Teil {nr} (Bilder {os.path.basename(paket[0])} bis {os.path.basename(paket[-1])})\n\n{antwort}")
    protokoll = "\n\n".join(protokolle)
    gesamt = sauber(urteil_text + "\n\n# Protokolle des Videos\n\n" + protokoll + text)[:MAX_ZEICHEN_VIDEO]
    modell, antwort, usage = frage(gesamt)
    for k in usage_summe:
        usage_summe[k] += usage.get(k, 0)
    return modell, antwort + f"\n\n---\n\n# Anhang: Protokolle Bild für Bild ({len(bilder)} Bilder)\n\n" + protokoll, usage_summe


def bilder_aus_enc(pfad):
    """Verschlüsseltes Bildpaket (tar, mit dem CI-Schlüssel verschlüsselt) nur im Lauf auspacken. Das Repo ist
    öffentlich; fremde Bildschirmfotos liegen deshalb nie offen im Repo."""
    import io, tarfile, tempfile
    sys.path.insert(0, "scripts")
    import qa_geheim
    roh = qa_geheim.decrypt(qa_geheim.ci_private(), open(pfad, "rb").read())
    ziel = tempfile.mkdtemp(prefix="gegenlesen-")
    aus = []
    with tarfile.open(fileobj=io.BytesIO(roh)) as t:
        for m in t.getmembers():
            name = os.path.basename(m.name)
            if m.isfile() and name.lower().endswith((".png", ".jpg", ".jpeg")):
                with open(os.path.join(ziel, name), "wb") as f:
                    f.write(t.extractfile(m).read())
                aus.append(os.path.join(ziel, name))
    return sorted(aus)


def sauber(t):
    """Keine persönlichen Angaben an den Dienst schicken."""
    t = re.sub(r"[\w.+-]+@[\w-]+\.[\w.]+", "[E-Mail entfernt]", t)
    t = re.sub(r"(?i)nielspiter", "inhaber", t)
    return re.sub(r"\bNiels\b", "der Inhaber", t)


def probe_openrouter(modell):
    """Winziger Probe-Aufruf (wenige Token, unter 0,1 Cent): Ist das Modell erreichbar und rechnet ab?"""
    daten = {"model": modell, "messages": [{"role": "user", "content": "Antworte nur mit OK."}], "max_tokens": 16,
             "usage": {"include": True}}
    req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=json.dumps(daten).encode(),
                                 headers={"Authorization": "Bearer " + os.environ["OPENROUTER_API_KEY"],
                                          "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            d = json.loads(r.read())
        return bool(d.get("choices")), d.get("usage") or {}
    except (OSError, ValueError, urllib.error.HTTPError) as e:
        print("Probe gescheitert:", modell, e, file=sys.stderr)
        return False, {}


def frage(text, bilder=()):
    """Fragt das Modell im Strom-Modus (hält die Verbindung bei langem Nachdenken offen), mit Wiederholung bei
    Netzfehlern. Erst mit Denkstufe, dann ohne (falls die Schnittstelle die Angabe ablehnt)."""
    letzter = None
    versuche = [(m, st) for m in MODELLE for st in (STUFE, STUFE, None)]
    for modell, stufe in versuche:
        inhalt = text
        if bilder:
            inhalt = [{"type": "text", "text": text}]
            for pfad in bilder:
                art = "png" if pfad.lower().endswith(".png") else "jpeg"
                b64 = base64.b64encode(open(pfad, "rb").read()).decode()
                inhalt.append({"type": "text", "text": f"Bildschirmfoto: {os.path.basename(pfad)}"})
                inhalt.append({"type": "image_url",
                               "image_url": {"url": f"data:image/{art};base64,{b64}", "detail": "high"}})
        daten = {"model": modell, "messages": [{"role": "user", "content": inhalt}], "max_completion_tokens": 30000,
                 "stream": True, "stream_options": {"include_usage": True}}
        if stufe:
            daten["reasoning_effort"] = stufe
        if OPENROUTER:
            daten.pop("reasoning_effort", None)
            if stufe:
                daten["reasoning"] = {"effort": stufe}
            daten["usage"] = {"include": True}
            # Kostengrenze je Aufruf (Niels 2.12. 21:53, Vorschlag Anforderungs-Strang: 10 Cent): Die Ausgabe wird so
            # begrenzt, dass Eingabe + Ausgabe + Nachdenken höchstens GEGENLESE_MAX_USD kosten können.
            grenze_usd = float(os.environ.get("GEGENLESE_MAX_USD") or 0.08)
            pin = float(os.environ.get("GEGENLESE_PREIS_IN") or 0)
            pout = float(os.environ.get("GEGENLESE_PREIS_OUT") or 0)
            if pin <= 0 or pout <= 0:
                raise RuntimeError("Preis fehlt (GEGENLESE_PREIS_IN/OUT), ohne Preis keine Kostengrenze")
            ein_token = len(json.dumps(inhalt)) // 3  # vorsichtig geschätzt (eher zu viel)
            rest_usd = grenze_usd - ein_token * pin / 1e6
            if rest_usd < grenze_usd * 0.4:
                raise RuntimeError(f"Eingabe allein kostet schon ca. {ein_token * pin / 1e6:.3f} $, Grenze {grenze_usd} $")
            max_aus = int(rest_usd / pout * 1e6)
            daten.pop("max_completion_tokens", None)
            daten["max_tokens"] = max_aus
            # Nachdenken höchstens 60 % der erlaubten Ausgabe, damit Platz für die Antwort bleibt.
            # Nachdenken zählt bei OpenRouter in max_tokens mit, die Kostengrenze hält also auch so. Denkstufe wie
            # früher über reasoning.effort (Amazon Ergo lieferte am 2.12. mit reasoning.max_tokens und mit max_tokens
            # über 30.000 leere Antworten); höchstens 30.000 Token wie beim Astra-Weg.
            daten["max_tokens"] = min(max_aus, 30000)
            url, schluessel = "https://openrouter.ai/api/v1/chat/completions", os.environ["OPENROUTER_API_KEY"]
        else:
            url, schluessel = "https://api.openai.com/v1/chat/completions", os.environ["OPENAI_API_KEY"]
        req = urllib.request.Request(url, data=json.dumps(daten).encode(),
                                     headers={"Authorization": "Bearer " + schluessel,
                                              "Content-Type": "application/json"})
        try:
            teile, usage = [], {}
            with urllib.request.urlopen(req, timeout=900) as r:
                for roh in r:
                    zeile = roh.decode("utf-8", errors="replace").strip()
                    if not zeile.startswith("data:"):
                        continue
                    nutz = zeile[5:].strip()
                    if nutz == "[DONE]":
                        break
                    d = json.loads(nutz)
                    if d.get("error"):  # Fehler mitten im Strom (OpenRouter), sonst sähe man nur „leere Antwort“
                        print("Fehler im Strom:", str(d["error"])[:300], file=sys.stderr)
                    if d.get("usage"):
                        usage = d["usage"]
                    for c in d.get("choices") or []:
                        t = (c.get("delta") or {}).get("content")
                        if t:
                            teile.append(t)
            antwort = "".join(teile)
            if not antwort.strip():
                letzter = f"{modell} {stufe}: leere Antwort"
                print("Fehlversuch", letzter, file=sys.stderr)
                continue
            return modell + (f" (Denkstufe {stufe})" if stufe else ""), antwort, usage
        except urllib.error.HTTPError as e:
            letzter = f"{modell} {stufe}: HTTP {e.code} {e.read()[:300].decode(errors='replace')}"
            print("Fehlversuch", letzter, file=sys.stderr)
            if e.code in (401, 402, 429) and "credit" in letzter:
                break
        except (OSError, ValueError) as e:
            letzter = f"{modell} {stufe}: Netzfehler {e}"
            print("Fehlversuch", letzter, file=sys.stderr)
    raise RuntimeError("Kein Modell erreichbar: " + str(letzter))


def main():
    heute = datetime.datetime.utcnow().strftime("%Y-%m-%d %H:%M UTC")
    if os.environ.get("GEGENLESE_ZEILE"):  # Gutachter-Versuch: genau eine Anfrage, nicht anfrage.txt
        zeilen = [os.environ["GEGENLESE_ZEILE"].strip()]
    else:
        alle = [z.strip() for z in open("docs/qualitaet/gegenlesen/anfrage.txt", encoding="utf-8")
                if z.strip() and not z.startswith("#")]
        # Fertige nicht noch einmal schicken (Ergebnisdatei existiert schon).
        alle = [z for z in alle if not os.path.exists(f"docs/qualitaet/gegenlesen/{z.partition(':')[0].strip()}.md")]
        alle.sort(key=lambda z: -stau(z.partition(":")[0].strip()))  # stabil: bei gleichem Stau alte Reihenfolge
        zeilen = alle[:MAX_AUFTRAEGE]
    summe, n, fehler = 0.0, 0, 0
    # Mitleser (ab Werk aus): GEGENLESE_MITLESER=1 nur mit GEGENLESE_ANBIETER=openrouter. Dann nur reine Textaufgaben
    # (keine Bilder, keine Videos, keine fremden App-Unterlagen) und vorher ein Probe-Aufruf.
    mitleser = OPENROUTER and os.environ.get("GEGENLESE_MITLESER") == "1"
    if mitleser:
        zeilen = [z for z in zeilen if not z.partition(":")[0].strip().startswith("video")
                  and not re.search(r"(?i)\.(jpe?g|png|enc)\b|macrofactor|bulkr|cal-?ai", z.partition(":")[2])]
        if not zeilen:
            print("Mitleser: keine reine Textaufgabe in diesem Lauf, nichts gesendet.")
            return
        ok, pu = probe_openrouter(MODELLE[0])
        if not ok:
            raise SystemExit(f"Mitleser {MODELLE[0]}: Probe-Aufruf gescheitert, nichts weiter gesendet")
        if isinstance(pu.get("cost"), (int, float)):
            summe += pu["cost"]
    def eins(z):
        name, _, rest = z.partition(":")
        # Liegt eine frühere Kritik oder Stellungnahme bei, ist es eine Erwiderungs-Runde.
        name = name.strip()
        bilder = []
        if name.startswith("app-"):
            text = APPURTEIL
        elif name.startswith("dialog"):
            text = DIALOG
        elif name.startswith("plan"):
            text = PLAN
        elif name.startswith("apps"):
            text = APPS
        elif name.startswith("gesamt"):
            text = BEWERTUNG
        elif name.startswith("vorlage"):
            text = VORLAGE
        elif name.startswith("funktion"):
            text = FUNKTION
        elif name.startswith("leitfaden"):
            text = LEITFADEN
        elif name.startswith("strategie"):
            text = STRATEGIE
        elif name.startswith("frage"):
            text = FRAGE
        else:
            text = ERWIDERUNG if "qualitaet/gegenlesen/" in rest else AUFTRAG
        for pfad in rest.split():
            if not os.path.exists(pfad):
                print("fehlt:", pfad, file=sys.stderr)
                continue
            grenze = MAX_BILDER_VORLAGE if name.startswith(("vorlage", "funktion", "leitfaden", "frage")) else MAX_BILDER
            if OPENROUTER and (pfad.lower().endswith(".enc") or re.search(r"(?i)(macrofactor|bulkr|cal-?ai)", pfad)):
                print("an neue Anbieter nicht gesendet (fremde App):", pfad, file=sys.stderr)
                continue
            if OPENROUTER and os.environ.get("GEGENLESE_OHNE_BILDER") and pfad.lower().endswith((".jpg", ".jpeg", ".png")):
                continue
            if pfad.lower().endswith(".enc"):
                bilder += bilder_aus_enc(pfad)[:max(0, grenze - len(bilder))]
                continue
            if pfad.lower().endswith((".jpg", ".jpeg", ".png")):
                if len(bilder) < grenze:
                    bilder.append(pfad)
                continue
            text += f"\n\n# Datei {pfad}\n\n" + open(pfad, encoding="utf-8").read()
        text = sauber(text)[:MAX_ZEICHEN]
        try:
            if name.startswith("video"):
                modell, antwort, usage = video_lauf(name, rest)
            else:
                modell, antwort, usage = frage(text, bilder)
        except RuntimeError as e:
            print(f"{name}: gescheitert ({e})", file=sys.stderr)
            return 0.0, False
        ein, aus = PREISE.get(modell.split(" ")[0], (8.0, 40.0))
        if OPENROUTER:
            ein = float(os.environ.get("GEGENLESE_PREIS_IN") or ein)
            aus = float(os.environ.get("GEGENLESE_PREIS_OUT") or aus)
        kosten = usage.get("prompt_tokens", 0) / 1e6 * ein + usage.get("completion_tokens", 0) / 1e6 * aus
        if OPENROUTER and isinstance(usage.get("cost"), (int, float)):
            kosten = usage["cost"]  # von OpenRouter abgerechnet
        ziel = f"docs/qualitaet/gegenlesen/{name}.md"
        if OPENROUTER:
            os.makedirs("docs/qualitaet/gegenlesen/versuch", exist_ok=True)
            ziel = f"docs/qualitaet/gegenlesen/versuch/{name}-{re.sub(r'[^A-Za-z0-9]+', '-', modell.split(' ')[0])}.md"
            if os.environ.get("GEGENLESE_OHNE_BILDER"):
                antwort = "Hinweis: Dieses Modell liest keine Bilder; es bekam nur den Textteil.\n\n" + antwort
        with open(ziel, "w", encoding="utf-8") as f:
            f.write(f"# Gegenlesen: {name}\n\nStand: {heute} · Modell: {modell} · Dateien: {rest.strip()} · "
                    f"geschätzte Kosten: {kosten:.2f} $\n\nKritik eines zweiten KI-Modells, noch nicht geprüft. "
                    f"Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.\n\n{antwort}\n")
        print(f"{name}: fertig ({modell}, ca. {kosten:.2f} $)")
        return kosten, True
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(max_workers=max(1, PARALLEL)) as ex:
        for kosten, ok in ex.map(eins, zeilen):
            if ok:
                summe += kosten
                n += 1
            else:
                fehler += 1
    if n:
        with open("docs/qualitaet/kosten.md", "a", encoding="utf-8") as f:
            f.write(f"| {heute} | Konzept-Gegenlesen | {n} | {summe:.2f} $ |\n")
    if fehler:
        raise SystemExit(f"{fehler} Auftrag/Aufträge gescheitert")


if __name__ == "__main__":
    main()
