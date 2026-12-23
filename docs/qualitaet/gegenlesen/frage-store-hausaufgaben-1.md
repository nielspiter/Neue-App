# Gegenlesen: frage-store-hausaufgaben-1

Stand: 2026-12-23 15:14 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/store-hausaufgaben-auftrag.md docs/qualitaet/gegenlesen/eingabe/store-hausaufgaben.md · geschätzte Kosten: 0.53 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

## 1. Fehler, unnatürliche Wendungen und Schulbegriffe

**Gesamturteil: Der Entwurf ist inhaltlich diszipliniert, aber sprachlich noch nicht veröffentlichungsreif.** Man erkennt in mehreren Sprachen die Übersetzung einer deutschen Ausgangsfassung. Besonders problematisch sind die wörtlichen Übersetzungen von „Haken“, „Schlüssel“ und „Prüfung“. Die portugiesische Fassung braucht die stärkste Überarbeitung.

**Kennzeichnung der Verlässlichkeit:**

- **[S] Sicher:** aus dem Auftrag oder dem vorliegenden Text unmittelbar feststellbar, einschließlich der Zeichenlängen.
- **[G] Gedächtniswissen:** Sprachgebrauch, Schulsysteme und Apple-Regeln, ohne aktuelle externe Quellenprüfung.
- **[E] Einschätzung:** redaktionelle Empfehlung, erwartete Suchintention oder Conversion-Wirkung, nicht durch Messdaten belegt.

**[S]** Die Sprachcodes allein legen die Zielländer nicht eindeutig fest. Ich bearbeite folgende Märkte: **Deutschland, USA, Frankreich, Spanien, Italien, Portugal, Niederlande und Polen.** Besonders bei Englisch und Portugiesisch ist diese Festlegung entscheidend. Die Fassungen sind nicht automatisch für Großbritannien und Brasilien optimiert.

### Sprachliche Einzelprüfung [G/E]

| Sprache | Problem im Entwurf | Korrektur und Begründung | Schwere |
|---|---|---|---|
| **de** | „Haken, Fehler und Erklärung je Aufgabe“ | Verständlich, aber Aufzählung aus einer Funktionsbeschreibung. „Die KI markiert Fehler und erklärt jede Aufgabe“ liest sich natürlicher. | Mittel |
| | „sichtbarem Schlüssel“ | Außerhalb des Produktkontexts zu unbestimmt. **Notenschlüssel** ist der etablierte Begriff. | Hoch |
| | „Prüfen statt vorrechnen“ | Inhaltlich richtig, aber wiederholt fast nur den Namen. „Erklärt, statt vorzurechnen“ vermittelt zusätzlichen Nutzen. | Mittel |
| **en** | „Snap a photo, see the check“ | Unidiomatisch. *Check* bezeichnet hier nicht natürlich das Ergebnis einer Hausaufgabenkorrektur. | Hoch |
| | „ticks“ | Britischer Sprachgebrauch. In den USA eher *check marks*. Die Aufzählung kann ganz entfallen. | Mittel |
| | „an explanation per task“ | Technisch übersetzt. Im Schulkontext natürlicher: *explains each problem*. | Mittel |
| | „a visible key“ | Besonders problematisch: *answer key* bedeutet Lösungsschlüssel. Gemeint ist eine **grading scale**. | Hoch |
| **fr** | „Corrige, sans faire à sa place“ | Verständlich, aber unnötiges Komma und unklarer Bezug von *sa*. „Aide sans faire les exercices“ ist eigenständiger. | Mittel |
| | „coches, erreurs et explication par exercice“ | *Coches* ist nicht grundsätzlich falsch, wirkt hier aber wie eine übersetzte Oberfläche. Besser: *signale les erreurs et explique chaque exercice*. | Mittel |
| | „une note proposée avec son barème“ | Grundsätzlich gut. **Note** und **barème** sind passende französische Schulbegriffe. Die Sichtbarkeit des Barèmes sollte deutlicher werden. | Niedrig |
| **es** | „Revisar deberes“ | Als Suchphrase möglich, als Produktname natürlicher mit Artikel: *Revisa los deberes*. | Niedrig |
| | „verás la revisión“ | Verständlich, aber holprig und wenig aussagekräftig. Besser unmittelbar erklären, was angezeigt wird. | Mittel |
| | „una nota sugerida con su escala“ | *Escala* allein bleibt abstrakt. Für Spanien sind **nota orientativa** und **baremo** präziser. | Hoch |
| | „mates“ | In Spanien gebräuchlich, aber umgangssprachlich. Im Stichwortfeld vertretbar, sofern Mathematik tatsächlich unterstützt wird. | Niedrig |
| **it** | „segni“ | Zu allgemein; kann Zeichen, Markierungen oder Spuren bedeuten. *Segnala gli errori* ist natürlicher. | Mittel |
| | „un voto proposto con la sua scala“ | Erkennbar übersetzt. Besser: **voto indicativo** mit **griglia di valutazione**. | Hoch |
| | „Corregge i compiti, non li fa“ | Bereits verständlich und grundsätzlich gut. *Li controlla, non li svolge* klingt etwas schulischer und vermeidet die Wiederholung von *compiti*. | Niedrig |
| **pt** | „Corrigir trabalhos“ | Für Portugal zu allgemein. Kann auch schriftliche Arbeiten oder Projekte meinen. **Trabalhos de casa** beziehungsweise **TPC** sind die richtigen Begriffe. | Hoch |
| | „certos, erros“ | Unnatürliche Aufzählung. *Certos* steht hier ohne passendes Substantiv. | Hoch |
| | „nota sugerida com a escala visível“ | Verständlich, aber übersetzt. Für Portugal liegt **grelha de classificação** näher am Schulkontext. | Hoch |
| | „Tire uma foto“ | Nicht falsch. *Tire uma fotografia* wirkt für die gewählte europäisch-portugiesische Fassung etwas stimmiger. | Niedrig |
| **nl** | „zie de controle“ | Unidiomatisch. *Controle* bezeichnet eher die Überprüfung als deren Ergebnis. | Hoch |
| | „zichtbare sleutel“ | Wörtliche Fehlübersetzung. Ein niederländischer Elternteil erwartet hier keine *sleutel*, sondern beispielsweise eine **cijfertabel** oder *normering*. | Hoch |
| | „Nakijken, niet voorzeggen“ | Inhaltlich passend. *Helpt zonder voor te zeggen* klingt etwas natürlicher und erweitert den Nutzen. | Niedrig |
| **pl** | „zobacz sprawdzenie“ | Deutlich übersetzt. Ein polnischer Text würde eher beschreiben, was die App nach dem Foto macht. | Hoch |
| | „znaczki“ | Klingt nach kleinen Symbolen, Abzeichen oder Aufklebern. Für Korrekturmarkierungen ungeeignet. | Hoch |
| | „proponowana ocena z widoczną skalą“ | *Skala ocen* kann lediglich das Notensystem meinen. **Progi ocen** bezeichnet die für den Notenschlüssel relevanten Schwellen genauer. | Hoch |
| | „Sprawdzanie zadań“ | Korrekt, aber zu allgemein. *Prace domowe* macht den Anwendungsfall unmittelbar erkennbar. | Mittel |

### Die Notenbegriffe müssen zur tatsächlichen Produktfunktion passen

**[G]** Eine Notenskala, ein Bewertungsschema und ein Notenschlüssel sind nicht dasselbe. Genau diese Unterscheidung geht im Entwurf mehrfach verloren.

| Markt | Notenvorschlag | Empfohlener Begriff für den sichtbaren Schlüssel |
|---|---|---|
| Deutschland | Notenvorschlag | Notenschlüssel |
| USA | suggested grade | grading scale |
| Frankreich | note proposée | barème |
| Spanien | nota orientativa | baremo |
| Italien | voto indicativo | griglia di valutazione |
| Portugal | nota sugerida | grelha de classificação |
| Niederlande | voorgesteld cijfer | cijfertabel |
| Polen | proponowana ocena | progi ocen |

**[S/G] Einschränkung:** Die genaue Darstellung des Schlüssels ist im Auftrag nicht beschrieben. Falls Margino ausschließlich eine Zuordnung von erreichten Punkten zu Noten zeigt, wären insbesondere in Italien und Portugal Begriffe für eine Punkte-Noten-Umrechnung noch präziser als die allgemeineren Bewertungsraster. Die Store-Texte dürfen kein ausführliches Bewertungsraster versprechen, wenn die App lediglich Notengrenzen anzeigt.

**[G] Zusätzliche landesspezifische Vorsicht:** Eine numerische Note ist nicht in jeder Schulstufe und jedem Land die übliche Bewertungsform. Das betrifft beispielsweise die italienische Grundschule sowie Teile des portugiesischen und polnischen Primarschulbereichs. Der Begriff *Notenvorschlag* bleibt deshalb richtig; eine angeblich schulkonforme oder verbindliche Bewertung wäre falsch.

---

## 2. Irreführende oder App-Store-riskante Aussagen

### 2.1 Übergreifende Prüfung

| Aussage oder Regel | Risiko | Bewertung und erforderliche Änderung |
|---|---|---|
| „Keine Konkurrenz-Namen (2.3.7)“ | Niedrig | **[G]** Als interne Regel richtig. Apple 2.3.7 ist aber umfassender: zutreffende Metadaten, keine manipulative Verwendung fremder Marken, populärer App-Namen oder irrelevanter Begriffe, keine unbelegbaren Produktversprechen im Untertitel. Keine offensichtlichen Konkurrenznamen im Entwurf. |
| „Keine Euro-Beträge, solange der Preis nicht feststeht“ | Mittel | **[G]** Zu schwach formuliert. Auch nach Preisfestlegung gehören Preisangaben insbesondere nicht in App-Namen oder Untertitel. Für diese vier Metadatenfelder würde ich dauerhaft auf konkrete Preise verzichten. |
| „Kein Konto“ in allen acht Sprachen | **Hoch** | **[S]** Im Produktauftrag nicht bestätigt. Lokale Speicherung beweist keine Kontofreiheit. Bis zur Bestätigung streichen. Wenn tatsächlich keine Registrierung erforderlich ist, wäre „Keine Registrierung nötig“ eine gute spätere Variante. |
| „Notenvorschlag mit sichtbarem Schlüssel“ | Niedrig bis mittel | **[S/G]** Grundsätzlich richtig und ein Differenzierungsmerkmal. Entscheidend ist, dass der Schlüssel in der App tatsächlich sichtbar ist und zur vorgeschlagenen Note gehört. |
| „Erklärung je Aufgabe“ | Mittel | **[S]** Laut Auftrag Bestandteil der Funktion. Vor Veröffentlichung trotzdem prüfen, ob dies für alle unterstützten Aufgabentypen gilt. Bei nicht erkennbaren Aufgaben darf kein künstlicher Eindruck vollständiger Auswertung entstehen. |
| „Prüft statt vorzurechnen“ | Mittel | **[S]** Richtige Positionierung. Sie muss aber auch bei leeren Aufgaben, teilweise ausgefüllten Blättern und KI-Erklärungen eingehalten werden. Sonst widerspricht das Produkt seinem eigenen Untertitel. |
| Keine Erwähnung der KI im Werbetext | Mittel | **[E]** Nicht automatisch ein Verstoß gegen 2.3.7. Bei Fotos von Kinderarbeiten halte ich die Auslassung aber für eine unnötige Vertrauenslücke. Die korrigierten Fassungen nennen die KI. |
| „Alles bleibt auf dem iPhone“ | **Hoch** | **[S]** Wäre falsch. Im Entwurf erfreulicherweise nicht enthalten. Lokale dauerhafte Speicherung und externe Verarbeitung sind unterschiedliche Sachverhalte. |
| „Gespeichert wird nur auf dem Gerät“ | **Hoch, falls ungeprüft** | **[S]** Laut Auftrag vorgesehen. Vor einer öffentlichen Aussage müssen auch etwaige Aufbewahrungsfristen, Protokollierung und andere Speicherungen des KI-Dienstes geklärt sein. |
| „Fortschritt“, „Nachhilfe“, „Tutor“ als Stichwörter | Mittel | **[S/E]** Fortschrittsverfolgung und individuelle Nachhilfe sind im Auftrag nicht beschrieben. Die Begriffe erzeugen möglicherweise falsche Erwartungen. Streichen oder funktional belegen. |
| Name „Margino“ | Offen | **[S]** Namensverfügbarkeit und Markenlage sind durch den Entwurf nicht nachgewiesen. Die Einhaltung der 30 Zeichen ist keine Namensfreigabe. |

### 2.2 Risikoprüfung je Sprache

| Sprache | Konkretes Risiko im bisherigen Text | Entscheidung |
|---|---|---|
| **de** | „sichtbarem Schlüssel“ ist unklar; „Kein Konto“ unbelegt; *nachhilfe* verspricht möglicherweise mehr als Korrektur. | Notenschlüssel ausschreiben; Kontobehauptung und Nachhilfe entfernen. |
| **en** | *Visible key* kann als Lösungsschlüssel verstanden werden und damit der Positionierung widersprechen. *Tutor* und *progress* sind nicht belegt. | *Grading scale* verwenden; beide Stichwörter entfernen. |
| **fr** | *Soutien* kann Nachhilfe bedeuten; *progrès* kann Fortschrittsmessung suggerieren. | Durch konkrete Funktionen ersetzen. *Note proposée* beibehalten. |
| **es** | *Escala* erklärt die Bewertungsgrundlage unzureichend. *Progreso* ist funktional nicht belegt. | *Nota orientativa* und *baremo*; *progreso* entfernen. |
| **it** | *Ripetizioni* bezeichnet typischerweise Nachhilfe. *Scala* kann lediglich das Notensystem meinen. | Nachhilfe entfernen; Bewertungsgrundlage präzisieren. |
| **pt** | *Trabalhos* verspricht möglicherweise die Prüfung umfangreicherer Arbeiten. *Escala* ist nicht eindeutig. | Auf *trabalhos de casa/TPC* begrenzen; Bewertung präzisieren. |
| **nl** | *Sleutel* kann als Lösungsschlüssel missverstanden werden. *Bijles* und *voortgang* versprechen zusätzliche Funktionen. | *Cijfertabel* verwenden; beide Stichwörter entfernen. |
| **pl** | *Skala* kann das allgemeine Notensystem statt der konkreten Bewertung meinen. *Korepetycje* bedeutet Nachhilfe. | *Progi ocen* verwenden; Nachhilfe entfernen. |

### 2.3 Besonders wichtig wegen der Fotos von Kinderarbeiten

**[G]** Nach meinem Kenntnisstand verlangen Apples Datenschutzregeln, insbesondere 5.1.1 und 5.1.2, bei der Weitergabe personenbezogener Daten an Dritte einschließlich externer KI-Dienste entsprechende Transparenz und ausdrückliche Zustimmung vor der Weitergabe. Den aktuellen Wortlaut habe ich nicht live überprüft.

**Die bloße Erwähnung von KI im Werbetext erfüllt diese Anforderungen nicht.** Umgekehrt muss der 170-Zeichen-Werbetext auch nicht die vollständige Datenschutzerklärung ersetzen.

Für die spätere ausführliche Beschreibung wäre folgende Formulierung sachlich sauber, sofern die zugrunde liegende Speicherpraxis bestätigt ist:

> Zur Auswertung wird das Foto an einen KI-Dienst übermittelt. Die Aufnahmen und Ergebnisse werden dauerhaft nur auf deinem Gerät gespeichert.

**[E]** Keine Behauptungen wie „100 % privat“, „vollständig offline“, „garantiert richtige Korrektur“, „wie vom Lehrer bewertet“ oder „verbessert die Schulnoten“. Der Entwurf vermeidet diese Versprechen bereits. Das ist richtig.

---

## 3. Bessere Stichwörter ohne Konkurrenznamen

### 3.1 Urteil zum bisherigen Ansatz

**[G]** Nach den mir bekannten Apple-Empfehlungen sollten Stichwörter durch Kommas ohne zusätzliche Leerzeichen getrennt werden. Bereits im Namen oder Untertitel vorkommende Begriffe müssen normalerweise nicht im Stichwortfeld wiederholt werden. Relevante Wortkombinationen können aus einzelnen Begriffen gebildet werden.

**[E]** Alle acht bisherigen Stichwortlisten verschenken Platz durch Wiederholungen oder bedienen teilweise die falsche Suchabsicht.

Margino ist laut Auftrag vor allem:

1. eine Hausaufgabenkontrolle für Eltern,
2. eine Korrektur anhand eines Fotos,
3. eine Fehlererklärung,
4. eine unverbindliche Bewertung mit nachvollziehbarem Schlüssel,
5. eine Möglichkeit zum anschließenden Üben.

**Margino ist laut Auftrag kein Nachhilfevermittler, kein Hausaufgabenlöser und kein Lernfortschritts-Dashboard.** Solche Suchanfragen mögen attraktiv erscheinen, aber kaufbereite Nutzer mit falscher Erwartung sind kein guter Wachstumskanal für eine Abo-App.

### 3.2 Änderungen je Sprache [E]

| Sprache | Entfernen beziehungsweise ersetzen | Neu priorisieren |
|---|---|---|
| **de** | `hausaufgaben` bereits im Namen; `nachhilfe` unbelegt | `foto`, `notenschlüssel`, `test`, `arbeitsblatt` |
| **en** | `homework` bereits im Namen; `tutor`, `progress` unbelegt; `check` weitgehend redundant | `photo`, `worksheet`, `schoolwork`, `quiz`, `review` |
| **fr** | `devoirs` bereits im Namen; `soutien`, `progrès` zu unspezifisch | `photo`, `barème`, `contrôle`, `évaluation`, `révision` |
| **es** | `deberes` bereits im Namen; `progreso` unbelegt | `foto`, `baremo`, `examen`, `tareas`, `explicaciones` |
| **it** | `compiti` bereits im Namen; `ripetizioni` unbelegt | `foto`, `verifica`, `ripasso`, `valutazione` |
| **pt** | `trabalhos de casa` steht jetzt im Namen; `TPC` im Untertitel | `foto`, `teste`, `ficha`, `avaliação`, `revisão` |
| **nl** | `huiswerk`, `nakijken` bereits im Namen; `bijles`, `voortgang` unbelegt | `foto`, `cijfertabel`, `toets`, `proefwerk`, `werkblad` |
| **pl** | `zadanie domowe` weitgehend redundant; `korepetycje` unbelegt | `zdjęcie`, `sprawdzian`, `ćwiczenia`, `wyjaśnienia` |

### 3.3 Empfohlene vollständige Stichwortfelder

**[S]** Längen einschließlich Kommas, ohne umschließende Anführungszeichen. Zusätzlich gebe ich die UTF-8-Bytezahl an.

**[G]** Hintergrund: Ich kenne von Apple sowohl die Kommunikation mit einer Grenze von 100 Zeichen als auch technische Dokumentation mit einer 100-Byte-Grenze. Ohne aktuelle Live-Prüfung würde ich den strengeren Wert einhalten. Alle folgenden Felder erfüllen beide Grenzen.

| Sprache | Stichwörter | Zeichen | UTF-8-Bytes |
|---|---|---:|---:|
| **de** | `eltern,foto,korrektur,fehler,note,notenschlüssel,klassenarbeit,test,übungen,schule,arbeitsblatt` | 95 | 97 |
| **en** | `parents,photo,worksheet,schoolwork,mistakes,grade,practice,quiz,test,review,explanations` | 88 | 88 |
| **fr** | `parents,photo,erreurs,note,barème,contrôle,évaluation,école,révision,explications` | 81 | 86 |
| **es** | `padres,foto,errores,nota,baremo,examen,colegio,repaso,ejercicios,explicaciones,tareas` | 85 | 85 |
| **it** | `genitori,foto,errori,voto,verifica,scuola,ripasso,esercizi,spiegazioni,valutazione` | 82 | 82 |
| **pt** | `pais,foto,erros,nota,teste,escola,revisão,exercícios,explicações,avaliação,ficha` | 80 | 86 |
| **nl** | `ouders,foto,fouten,cijfer,cijfertabel,toets,school,oefenen,werkblad,opgaven,proefwerk` | 85 | 85 |
| **pl** | `rodzice,zdjęcie,błędy,ocena,sprawdzian,szkoła,ćwiczenia,zadania,wyjaśnienia,test` | 80 | 86 |

### 3.4 Warum Mathematik und Diktat vorläufig fehlen

**[S]** Der Produktauftrag bestätigt keine konkreten Schulfächer. Im Entwurf tauchen Mathematik und Diktat ausschließlich als Stichwörter auf. Das ist noch kein Nachweis der Produktunterstützung.

**[E]** Falls beide Aufgabentypen nachweislich zuverlässig funktionieren, würde ich die entsprechenden Begriffe ausdrücklich wieder aufnehmen. Sie könnten wertvoller sein als allgemeine Begriffe wie „Schule“.

| Sprache | Mathematik | Diktat beziehungsweise Rechtschreibung |
|---|---|---|
| de | `mathe` | `diktat` |
| en | `math` | `spelling` |
| fr | `maths` | `dictée` |
| es | `matemáticas` | `dictado` |
| it | `matematica` | `dettato` |
| pt | `matemática` | `ditado` |
| nl | `rekenen` | `dictee` |
| pl | `matematyka` | `dyktando` |

Bei bestätigter Unterstützung würde ich diese Begriffe gegen schwächere allgemeine Stichwörter austauschen und anschließend die Längen erneut prüfen.

**Keine erfundene ASO-Gewissheit:** Die vorgeschlagenen Stichwörter sind eine redaktionell begründete Ausgangsfassung. Mir liegen weder Apple-Ads-Suchpopularitäten noch Rankingdaten, Wettbewerbsdichten oder Conversion-Raten für Margino vor. Ich behaupte deshalb nicht, dass diese Liste das höchste Suchvolumen erzielt.

---

## 4. Korrigierte Fassung als Tabelle

**Redaktionelle Entscheidungen [E]:**

- Die Namen bleiben nah am bestehenden Entwurf.
- Der Untertitel grenzt Margino vom automatischen Lösen ab.
- Der Werbetext erklärt die Funktion aus Elternsicht und nennt die KI.
- Der Notenvorschlag bleibt ausdrücklich unverbindlich; die Bewertungsgrundlage wird genannt.
- „Kein Konto“ entfällt bis zur Bestätigung.
- Die Häkchen müssen nicht in jeder Sprache aufgezählt werden. Sie sind visuell verständlicher als in einer übersetzten Funktionsliste.
- Keine Konkurrenznamen, Preisangaben oder erfundenen Erfolgsversprechen.

**[S]** Die Zahlen in Klammern sind Zeichenlängen einschließlich Leerzeichen und Satzzeichen. Sie gehören nicht zum einzureichenden Text. Die Stichwortfelder entsprechen Abschnitt 3.3.

| Sprache | Name ≤ 30 | Untertitel ≤ 30 | Werbetext ≤ 170 | Stichwörter ≤ 100 |
|---|---|---|---|---|
| **de** | Margino – Hausaufgaben prüfen **(29)** | Erklärt, statt vorzurechnen **(27)** | Fotografiere die Hausaufgaben deines Kindes. Ein KI-Dienst markiert Fehler und erklärt jede Aufgabe. Dazu: Übungen und ein Notenvorschlag mit sichtbarem Notenschlüssel. **(168)** | `eltern,foto,korrektur,fehler,note,notenschlüssel,klassenarbeit,test,übungen,schule,arbeitsblatt` **(95)** |
| **en** | Margino – Homework Checker **(26)** | Feedback, not worked solutions **(30)** | Take a photo of your child’s completed work. An AI service flags mistakes and explains each problem. See the suggested grade, the grading scale, and practice exercises. **(168)** | `parents,photo,worksheet,schoolwork,mistakes,grade,practice,quiz,test,review,explanations` **(88)** |
| **fr** | Margino – Corriger les devoirs **(30)** | Aide sans faire les exercices **(29)** | Prenez les devoirs en photo. L’IA signale les erreurs et explique chaque exercice. La note proposée s’affiche avec son barème. Votre enfant peut aussi s’entraîner. **(163)** | `parents,photo,erreurs,note,barème,contrôle,évaluation,école,révision,explications` **(81)** |
| **es** | Margino – Revisa los deberes **(28)** | Corrige sin resolverlos **(23)** | Haz una foto de los deberes. La IA señala los errores y explica cada ejercicio. Verás la nota orientativa con su baremo y ejercicios de repaso para tu hijo. **(156)** | `padres,foto,errores,nota,baremo,examen,colegio,repaso,ejercicios,explicaciones,tareas` **(85)** |
| **it** | Margino – Correggi i compiti **(28)** | Li controlla, non li svolge **(27)** | Fotografa i compiti di tuo figlio. L’IA segnala gli errori e spiega ogni esercizio. Trovi anche un voto indicativo con la griglia di valutazione e altri esercizi. **(162)** | `genitori,foto,errori,voto,verifica,scuola,ripasso,esercizi,spiegazioni,valutazione` **(82)** |
| **pt** | Margino – Trabalhos de casa **(27)** | Corrige sem resolver os TPC **(27)** | Tire uma fotografia dos TPC do seu filho. A IA assinala os erros e explica cada exercício. Veja a nota sugerida, a grelha de classificação e exercícios de treino. **(162)** | `pais,foto,erros,nota,teste,escola,revisão,exercícios,explicações,avaliação,ficha` **(80)** |
| **nl** | Margino – Huiswerk nakijken **(27)** | Helpt zonder voor te zeggen **(27)** | Maak een foto van het huiswerk van je kind. AI markeert fouten en geeft uitleg per opgave. Je ziet het voorgestelde cijfer, de cijfertabel en extra oefeningen. **(159)** | `ouders,foto,fouten,cijfer,cijfertabel,toets,school,oefenen,werkblad,opgaven,proefwerk` **(85)** |
| **pl** | Margino – Prace domowe **(22)** | Sprawdza, nie rozwiązuje **(24)** | Zrób zdjęcie pracy domowej dziecka. AI zaznaczy błędy i wyjaśni każde zadanie. Zobaczysz też proponowaną ocenę, progi ocen i dodatkowe ćwiczenia. **(145)** | `rodzice,zdjęcie,błędy,ocena,sprawdzian,szkoła,ćwiczenia,zadania,wyjaśnienia,test` **(80)** |

### Abschließende Freigabebewertung

| Prüfkriterium | Ergebnis |
|---|---|
| Alle acht Namen innerhalb von 30 Zeichen | **Erfüllt** |
| Alle acht Untertitel innerhalb von 30 Zeichen | **Erfüllt** |
| Alle acht Werbetexte innerhalb von 170 Zeichen | **Erfüllt** |
| Alle acht Stichwortfelder innerhalb von 100 Zeichen und 100 UTF-8-Bytes | **Erfüllt** |
| Keine erkennbaren Konkurrenznamen | **Erfüllt** |
| Keine Preisangaben | **Erfüllt** |
| Keine unbelegte Kontofreiheit | **Erfüllt** |
| Keine behauptete ausschließlich lokale Verarbeitung | **Erfüllt** |
| Notenvorschlag und Bewertungsgrundlage genannt | **Erfüllt** |
| Übereinstimmung der Bewertungsbegriffe mit der tatsächlichen App-Oberfläche | **Noch zu bestätigen** |
| Zielländer und regionale Sprachvarianten verbindlich festgelegt | **Noch zu bestätigen** |
| Aktueller Apple-Regelstand und Namensverfügbarkeit | **Nicht live geprüft** |

**Mein Urteil:** Die korrigierte Fassung ist eine deutlich bessere redaktionelle Arbeitsgrundlage. Die ursprüngliche Fassung würde ich insbesondere auf Englisch, Portugiesisch, Niederländisch und Polnisch nicht veröffentlichen.

Die stärkste Positionierung von Margino ist nicht einfach „KI für Hausaufgaben“, sondern **die Kontrolle bereits geleisteter Arbeit durch Eltern, ohne dem Kind die Arbeit abzunehmen**. Der nachvollziehbare Notenvorschlag ist das zweite Differenzierungsmerkmal. Beides sollte sprachübergreifend erhalten bleiben. Eine Einreichungsfreigabe ergibt sich aus diesem Textgegenlesen ausdrücklich noch nicht.
