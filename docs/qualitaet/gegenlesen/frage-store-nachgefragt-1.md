# Gegenlesen: frage-store-nachgefragt-1

Stand: 2026-12-15 01:45 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/store-nachgefragt-auftrag.md docs/qualitaet/gegenlesen/eingabe/store-nachgefragt.md · geschätzte Kosten: 0.76 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# Gegenlesen: Store-Texte Nachgefragt – 8 Sprachen

**Prüfstand: 15.12.2026; Grundlage sind ausschließlich die vorgelegten Texte.**

Kennzeichnung meiner Aussagen:

- **[Sicher]** Aus dem vorliegenden Text feststellbar oder rechnerisch überprüfbar.
- **[Gedächtnis]** Kenntnis der Apple-Richtlinien und Store-Praxis, ohne Live-Abgleich mit der aktuellen Fassung.
- **[Einschätzung]** Sprachliches Urteil, Produktbewertung oder ASO-Empfehlung. Keine gemessenen Suchvolumina oder Konversionsdaten.

## Übergreifende Prüfung

### 1. Muttersprachlichkeit, Zielgruppe und Wortwahl

**[Einschätzung] Das Hauptproblem ist nicht die Grammatik. Es ist die erkennbare Übersetzung desselben deutschen Ausgangstextes in sieben weitere Sprachen.** Besonders auffällig sind der „ruhige Helfer“, die „große Antwort“, der „große Zettel“ und die Konstruktion „Sagen Sie Ihre Frage“.

Eine Antwort ist kurz und verständlich. **Die Schrift ist groß.** Diese Unterscheidung fehlt fast durchgehend.

Außerdem würde ich Menschen ab 60 nicht über ihre vermeintliche Technikferne ansprechen. Ein konkretes Alltagsproblem verkauft die App besser als die Zuschreibung, keine Geduld für Technikbegriffe zu haben.

| Sprache | Empfohlene Lokalisierung | Anrede | Urteil zum Entwurf |
|---|---|---|---|
| Deutsch | Deutschland | Sie | Verständlich, stellenweise künstlich |
| Englisch | Großbritannien, en-GB | you | Deutlich übersetzt |
| Französisch | Frankreich | vous | Verständlich, teilweise unidiomatisch |
| Spanisch | Spanien | usted | Mehrere unnatürliche Formulierungen |
| Italienisch | Italien | Lei | Teilweise stark übersetzt |
| Portugiesisch | Portugal, pt-PT | Höfliche 3. Person | Sprachvarianten unnötig vermischt |
| Niederländisch | Niederlande | u | Verständlich, aber zu wörtlich |
| Polnisch | Polen | unpersönlich / Proszę | Anrede passt nicht zur App |

Die englische Fassung behandle ich als britisches Englisch, die portugiesische ausdrücklich als europäisches Portugiesisch. Für die USA und Brasilien wären eigene Lokalisierungen sinnvoll.

**Alle überlieferten Knopf- und Stempeltexte bleiben in meinen Neufassungen unverändert.** Wo diese selbst sprachlich problematisch sind, vermerke ich das. Die tatsächlichen App-Sprachdateien liegen mir nicht vor; einen unabhängigen Abgleich kann ich deshalb nicht bestätigen.

### 2. Zeichengrenzen und UTF-8-Bytes

**[Sicher]** Gezählt sind die sichtbaren Texte einschließlich Leerzeichen und Satzzeichen, ohne Markdown-Auszeichnung. Stichwörter sind als UTF-8 in der vorliegenden, vorkomponierten Schreibweise gezählt.

Die Spalte „Stichwörter“ im Entwurf enthält offenbar **Zeichenzahlen statt Bytezahlen**. Das ist ein methodischer Fehler, auch wenn hier zufällig alle bisherigen Listen die vorgegebene Grenze einhalten.

| Sprache | Untertitel alt → neu, max. 30 | Werbetext alt → neu, max. 170 | Keywords alt: Zeichen | Keywords alt: Bytes | Keywords neu: Bytes, max. 100 |
|---|---:|---:|---:|---:|---:|
| DE | 25 → 24 | 151 → 164 | 94 | 97 | 97 |
| EN | 22 → 21 | 137 → 146 | 93 | 93 | 93 |
| FR | 30 → 29 | 154 → 164 | 97 | **100** | 94 |
| ES | 30 → 28 | 147 → 160 | 97 | 97 | 95 |
| IT | 28 → 29 | 146 → 162 | 88 | 88 | 93 |
| PT | 30 → 27 | 145 → 159 | 93 | 93 | 92 |
| NL | 30 → 29 | 151 → 159 | 97 | 97 | 100 |
| PL | 26 → 29 | 136 → 151 | 91 | 97 | 99 |

**Ergebnis: Sämtliche alten und neuen Texte liegen innerhalb der vorgegebenen Grenzen.** Französisch hat im bisherigen Keyword-Feld allerdings kein einziges Byte Reserve.

### 3. Ehrlichkeit und Apple-Regeln

Hier liegt das größere Risiko. Gute Übersetzungen machen eine unzutreffende Datenschutzaussage nicht zulässig.

| Prüfpunkt | Befund | Erforderliche Änderung |
|---|---|---|
| Betrugs-Check | **[Einschätzung]** Grundsätzlich ehrlich angelegt. „Wohl harmlos“ kann trotzdem als Entwarnung verstanden werden. | Ausdrücklich erklären, dass auch diese Einschätzung keine Sicherheitsgarantie ist. |
| Gesundheit, Geld, Recht | **[Sicher]** Der Text behauptet kategorisch, dass die App keinen Rat erteilt. Gleichzeitig empfiehlt sie konkrete Schritte beim Betrugsverdacht. | Zwischen allgemeinen Sicherheitshinweisen und persönlicher medizinischer, finanzieller oder rechtlicher Beratung unterscheiden. |
| Datenschutz A17 | **[Sicher]** Der Entwurf enthält mehrere getrennte technische Tatsachenbehauptungen. Deren Richtigkeit ergibt sich nicht aus dem Text. | Backend, Protokollierung, KI-Anbieter, Spracherkennung und Aufbewahrung überprüfen. |
| Apple 2.3.7 | **[Gedächtnis]** Keine irreführenden Metadaten, keine fremden Marken zur Suchmanipulation. | Keine KI-Anbieternamen oder fremden App-Namen als Suchbegriffe. „iPhone“ als sachliche Gerätebezeichnung ist nicht dasselbe wie Marken-Spam. |
| Apple 4.3 | **[Gedächtnis]** Spam-/Redundanzrisiko bei austauschbaren Apps. | Den eigenständigen Ablauf aus Foto, verständlichem Zettel, Vorlesen, Vereinfachen, Betrugseinschätzung und Teilen herausstellen. |
| Apple 4.2 | **[Gedächtnis]** Mindestfunktionalität ist bei einfachen KI-Oberflächen zusätzlich relevant. | Eigenständiger Nutzen muss tatsächlich bedienbar sein, nicht nur im Store behauptet werden. |
| Apple 5.1.2(i) | **[Gedächtnis]** Weitergabe personenbezogener Daten an Dritte einschließlich externer KI erfordert klare Offenlegung und ausdrückliche Erlaubnis vor der Weitergabe. | Verständliche Einwilligung in der App vor der ersten entsprechenden Übertragung. Store-Beschreibung allein genügt nicht. |
| Abonnement | **[Gedächtnis]** Bedingungen des automatisch verlängernden Abos müssen korrekt dargestellt werden. | Preis, Laufzeit, Verlängerung, Leistungsumfang und erforderliche Links insbesondere auf der Kaufseite prüfen. |
| Produktname | **[Sicher]** Im Text steht Nachgefragt, als vorläufiger Store-Name ist Klarilo vorgesehen. | Vor Veröffentlichung auf einen einheitlichen Produktnamen festlegen. |

#### Datenschutz: A17 nicht ungeprüft freigeben

Die Vorgabe „Datenschutz nur mit dem A17-Satz“ respektiere ich. Eine separat freigegebene A17-Originalfassung wurde allerdings nicht geliefert.

In den folgenden Neufassungen bedeutet deshalb **[A17]**: den vollständigen bisherigen ersten Aufzählungspunkt unter „Gut zu wissen“ beziehungsweise dessen jeweilige Sprachfassung einsetzen, **sofern genau diese Fassung fachlich freigegeben ist**. Der Platzhalter selbst gehört selbstverständlich nicht in den Store.

Folgende Aussagen müssen vor Veröffentlichung einzeln stimmen:

| Behauptung | Was dafür geprüft werden muss |
|---|---|
| „Von uns nicht gespeichert“ | Auch keine Inhaltsprotokolle auf Servern, in Fehlerberichten, Monitoring-Systemen oder sonstigen Zwischenspeichern. |
| „Nicht zum Training verwendet“ | Tatsächliche Vertragsbedingungen und Konfiguration sämtlicher beteiligter KI-Dienste. |
| „Der KI-Dienst kann Anfragen kurz vorhalten“ | Tatsächliche Aufbewahrungsdauer und mögliche Ausnahmen; „kurz“ ist ausgesprochen unpräzise. |
| „Ihr iPhone selbst wandelt Sprache in Text um“ | Ausschließlich lokale Spracherkennung in allen acht Sprachen, auch bei Fehlern, älteren Geräten und fehlender Offline-Unterstützung. |
| „Ihre Zettel liegen auf Ihrem iPhone“ | Lokale Speicherung, etwaige Synchronisierung und Backups; keine darüber hinausgehende falsche Exklusivitätsbehauptung. |
| „Kein Konto nötig“ | Kein zusätzliches Benutzerkonto erforderlich. Das ist nicht gleichbedeutend mit anonym oder ohne technische Kennungen. |

**Wichtig:** Gerade der Betrugs-Check verarbeitet potenziell Namen, Telefonnummern, Bankdaten und Nachrichten Dritter. Hier ist die KI-Weitergabe keine nebensächliche Formalität, sondern ein zentraler Bestandteil des Produkts.

### 4. Stichwörter und lokale Suchbegriffe

**[Einschätzung]** Die bisherigen Listen bestehen zu stark aus übersetzten Allgemeinbegriffen wie „Helfer“, „einfach“ und „erklären“. Das verschenkt Platz für konkrete Suchanlässe.

Meine Prioritäten:

1. Konkrete Betrugsformen des jeweiligen Landes.
2. Verdächtige SMS, Nachrichten und Anrufe.
3. Vorlesen, große Schrift und Bedienung per Sprache.
4. Alltagshilfe, Fotos und Zielgruppe.

Die nachstehenden Listen enthalten keine exakten Wortdopplungen mit dem jeweils vorgeschlagenen Untertitel. Fremde Marken habe ich vermieden.

**Keine Behauptung über Suchvolumina:** Die Listen sind begründete Ausgangshypothesen für die Store-Suche. Welche Begriffe wirklich Installationen und zahlende Abonnenten bringen, lässt sich ohne Marktdaten nicht seriös bestimmen.

---

# Deutsch · Deutschland

| Feld | alt | neu | Grund |
|---|---|---|---|
| **1. Einstieg** | Nachgefragt ist der ruhige Helfer für alle, die eine Frage haben und keine Lust auf Technik-Wörter. Gedacht besonders für Menschen ab 60. | Was bedeutet dieses Zeichen auf der Waschmaschine? Wie lese ich den Fahrplan? Ist diese SMS wirklich von meiner Bank? Nachgefragt hilft Ihnen, Alltagsfragen in Ruhe zu klären. Die App ist besonders für Menschen ab 60 gemacht. | Konkrete Situationen statt unterstellter Technikabneigung. „Technik-Wörter“ wirkt kindlich. |
| **1. SO GEHT'S** | Auf „Sprechen“ tippen und die Frage sagen. […] Die Antwort kommt als großer Zettel. | **SO GEHT'S**<br>• Tippen Sie auf „Sprechen“ und stellen Sie Ihre Frage. Sie können die Frage auch schreiben oder ein Foto zeigen, etwa von einem Schild, einer Verpackung oder einem Gerät.<br>• Sie erhalten einen Zettel mit einer kurzen Antwort in großer Schrift. Wenn es um eine Anleitung geht, sind die Schritte nummeriert. Auf Wunsch wird Ihnen die Antwort vorgelesen.<br>• Soll die Erklärung einfacher oder genauer sein? Tippen Sie auf „Nochmal einfacher“ oder „Ausführlicher“. | Natürliches, durchgehendes Sie. Die bisherige Formulierung „wenn es passt oder nicht passt“ ist inhaltsleer. |
| **1. MEINE ZETTEL** | Alle Antworten bleiben als Zettel auf Ihrem iPhone. Mit einem Tipp schicken Sie einen Zettel an Ihre Vertrauensperson. | **MEINE ZETTEL**<br>Ihre Antworten werden als Zettel auf Ihrem iPhone gespeichert. So können Sie sie später noch einmal lesen oder mit einer Person teilen, der Sie vertrauen. | Erklärt den Nutzen. „Vertrauensperson“ klingt amtlich. Kein unbestätigtes Ein-Tipp-Versprechen. |
| **2. Untertitel** | Fragen, prüfen, verstehen (25) | **KI-Antworten zum Anhören** (24) | Konkreter Produktnutzen und erkennbare KI-Funktion statt austauschbarer Dreierformel. |
| **2. Werbetext** | Frage sprechen oder Foto zeigen und eine kurze, große Antwort bekommen […] (151) | Stellen Sie Ihre Frage oder zeigen Sie ein Foto. Sie erhalten eine kurze Antwort in großer Schrift. Verdächtige SMS? Der Betrugs-Check gibt eine erste Einschätzung. **(164)** | „Frage sprechen“ und „große Antwort“ sind unnatürlich. Der Check wird nicht als sichere Erkennung verkauft. |
| **3. BETRUGS-CHECK** | Eine SMS, Mail oder ein Anruf kommt Ihnen komisch vor? […] Die Einschätzung kann sich irren. | **BETRUGS-CHECK**<br>Kommt Ihnen eine SMS, eine E-Mail oder ein Anruf verdächtig vor? Zeigen Sie ein Foto oder Bildschirmfoto der Nachricht oder erzählen Sie, was am Telefon gesagt wurde.<br><br>Sie erhalten eine Einschätzung mit dem Stempel „Vorsicht“, „Unklar“ oder „Wohl harmlos“. Dazu erfahren Sie drei Gründe und was Sie als Nächstes tun können.<br><br>Die Einschätzung kann falsch sein. Auch „Wohl harmlos“ ist keine Garantie. Nutzen Sie im Zweifel eine Ihnen bekannte Telefonnummer, um bei Ihrer Bank oder der Polizei nachzufragen. | Nicht die verdächtige Rückrufnummer verwenden. Fehlende Sicherheitsgarantie ausdrücklich benennen. |
| **3. GUT ZU WISSEN** | Jeder Knopf mit Wort […] Bei Gesundheit, Geld und Recht gibt Nachgefragt keinen Rat […] Mit Abo mehr Fragen. | **GUT ZU WISSEN**<br>• [A17]<br>• Große Schrift und beschriftete Knöpfe. Sie können einstellen, wie schnell vorgelesen wird. Die App ist in acht Sprachen verfügbar.<br>• Nachgefragt ersetzt keine medizinische, finanzielle oder rechtliche Beratung. Die App kann Ihnen sagen, an wen Sie sich wenden können.<br>• Jeden Tag sind drei Fragen kostenlos. Mit einem Abo können Sie mehr Fragen stellen. Das Abo können Sie jederzeit kündigen. | Vollständige, verständliche Sätze. Keine unhaltbare absolute Aussage über das Verhalten der KI. |
| **4. Stichwörter** | `fragen,helfer,senioren,vorlesen,betrug,sms,große schrift,einfach,erklären,foto,sprechen,ältere` (97 B) | `enkeltrick,betrug,sms,phishing,schockanruf,senioren,vorlesen,foto,erklären,große schrift,fragen` **(97 B)** | Enkeltrick und Schockanruf sind konkrete deutsche Suchanlässe. „Ältere“ als alleinstehender Suchbegriff ist schwach. |

**Sprachurteil:** Der deutsche Entwurf ist eine brauchbare Grundlage. Der größte Gewinn entsteht durch konkrete Beispiele und den Verzicht auf vermeintlich seniorengerechte Kunstsprache.

---

# English · United Kingdom

| Feld | alt | neu | Grund |
|---|---|---|---|
| **1. Einstieg** | Nachgefragt is the calm helper for anyone with a question and no patience for tech words. | What does this symbol on the washing machine mean? How do I read this timetable? Is this text really from my bank? Nachgefragt helps you make sense of everyday questions. It's designed especially for people aged 60 and over. | „Calm helper“ und „tech words“ klingen übersetzt. „No patience“ kann abschätzig wirken. |
| **1. HOW IT WORKS** | Tap “Speak” and say your question. […] The answer comes as a large note. | **HOW IT WORKS**<br>• Tap “Speak” and ask your question. You can also type it or show a photo of a sign, a label, an appliance or a timetable.<br>• You get a short answer in large print, saved as a note. Instructions are broken down into numbered steps. You can listen to the answer, too.<br>• For a simpler explanation or more detail, tap “Explain more simply” or “In more detail”. | „Ask your question“ statt „say your question“. „Large print“ ist idiomatisch. |
| **1. MY NOTES** | One tap sends a note to your trusted person. | **MY NOTES**<br>Your answers are saved as notes on your iPhone. You can read them again later or share them with someone you trust. | „Your trusted person“ ist keine natürliche englische Wendung in diesem Zusammenhang. |
| **2. Untertitel** | Ask, check, understand (22) | **AI answers read aloud** (21) | Klarer, konkreter Nutzen. |
| **2. Werbetext** | Speak a question or show a photo and get a short, large answer […] (137) | Ask a question or show a photo. Get a short answer in large print. Unsure about a text message? See what might point to a scam. No account needed. **(146)** | „Short, large answer“ wirkt widersprüchlich. „Might point to“ begrenzt die Aussage. |
| **3. SCAM CHECK** | A text, email or call seems odd? […] You get a stamp […] The assessment can be wrong. | **SCAM CHECK**<br>Does a text message, email or phone call seem suspicious? Show a photo or screenshot of the message, or describe what the caller said.<br><br>You'll see one of three stamps: “Caution”, “Unclear” or “Probably harmless”. You'll also get three reasons for the assessment and suggestions for what to do next.<br><br>The assessment may be wrong. Even “Probably harmless” is no guarantee. If in doubt, contact your bank or the police using a number you know is genuine. | Natürlicher Fragesatz. Urteil als fehlbare Einschätzung, keine Betrugserkennungsgarantie. |
| **3. GOOD TO KNOW** | Every button labelled with a word […] For health, money and legal matters Nachgefragt gives no advice but tells you whom to ask. | **GOOD TO KNOW**<br>• [A17]<br>• Large print and clearly labelled buttons. You can adjust the reading speed. Available in eight languages.<br>• Nachgefragt is not a substitute for medical, financial or legal advice. It can help you find out who to contact.<br>• You can ask three questions free of charge every day. A subscription lets you ask more. You can cancel at any time. | Britische Schreibweise. „Whom to ask“ ist unnötig förmlich. |
| **4. Stichwörter** | `ask,helper,seniors,read aloud,scam,text message,large text,simple,explain,photo,speak,elderly` (93 B) | `scam,text,message,phishing,parcel,fraud,seniors,large,print,photo,explain,voice,questions,sms` **(93 B)** | Betrügerische Paketnachrichten und Phishing als Suchanlässe. „Elderly“ würde ich aus der Produktpositionierung entfernen. |

**Sprachurteil:** Die englische Fassung braucht eine echte redaktionelle Überarbeitung, keine bloße Korrektur. „Short, large answer“ ist der deutlichste Übersetzungsfehler.

---

# Français · France

| Feld | alt | neu | Grund |
|---|---|---|---|
| **1. Einstieg** | Nachgefragt est l’assistant calme pour toutes vos questions, sans jargon technique. | Que signifie ce symbole sur le lave-linge ? Comment lire cette fiche horaire ? Ce SMS vient-il vraiment de ma banque ? Nachgefragt vous aide à trouver des réponses simples aux questions du quotidien. L’application a été conçue notamment pour les personnes de 60 ans et plus. | „L’assistant calme“ klingt künstlich. „60 ans et plus“ schließt 60-Jährige korrekt ein. |
| **1. COMMENT ÇA MARCHE** | Touchez « Parler » et dites votre question. […] La réponse arrive sous forme de grande fiche. | **COMMENT ÇA MARCHE**<br>• Touchez « Parler » et posez votre question. Vous pouvez aussi l’écrire ou montrer une photo : un panneau, un emballage, un appareil, une fiche horaire…<br>• La réponse s’affiche sur une fiche, en gros caractères. Elle est courte et, lorsqu’il s’agit d’une marche à suivre, les étapes sont numérotées. Vous pouvez aussi écouter la réponse.<br>• Pour une explication plus simple ou plus détaillée, touchez « Plus simplement » ou « Plus en détail ». | Im Französischen stellt man eine Frage: „poser une question“. „Fiche“ als Produktbegriff funktioniert gut. |
| **1. MES FICHES** | D’un geste, vous l’envoyez à votre personne de confiance. | **MES FICHES**<br>Vos réponses sont enregistrées sous forme de fiches sur votre iPhone. Vous pouvez les relire plus tard ou les partager avec une personne en qui vous avez confiance. | „Personne de confiance“ hat in Frankreich auch eine formale Bedeutung im Gesundheitswesen. Hier besser allgemein formulieren. |
| **2. Untertitel** | Demander, vérifier, comprendre (30) | **Réponses de l’IA à voix haute** (29) | Aussagekräftiger als drei abstrakte Infinitive. |
| **2. Werbetext** | Dites votre question […] Avec vérification des messages suspects. (154) | Posez une question ou montrez une photo. La réponse est courte et en gros caractères. Un SMS vous paraît suspect ? L’appli vous aide à repérer les signes d’arnaque. **(164)** | „Repérer les signes“ statt scheinbar verbindlicher Überprüfung. |
| **3. Betrugs-Check** | VÉRIFIER UN MESSAGE […] Vous recevez un tampon […] L’évaluation peut se tromper. | **UN MESSAGE OU UN APPEL SUSPECT ?**<br>Montrez une photo ou une capture d’écran du SMS ou de l’e-mail, ou racontez ce que votre interlocuteur vous a dit au téléphone.<br><br>Un tampon indique « Prudence », « Incertain » ou « Sans doute inoffensif ». L’application vous explique cette appréciation en trois points et vous indique ce que vous pouvez faire ensuite.<br><br>Cette appréciation peut être erronée. Même la mention « Sans doute inoffensif » n’est pas une garantie. En cas de doute, contactez votre banque ou la police en utilisant un numéro que vous savez fiable. | „L’évaluation peut se tromper“ ist eine unnötige Personifizierung. Überschrift schließt Anrufe ein. |
| **3. BON À SAVOIR** | Chaque bouton avec un mot […] Pour la santé, l’argent et le droit […] Avec un abonnement, plus de questions, résiliable à tout moment. | **BON À SAVOIR**<br>• [A17]<br>• Le texte s’affiche en gros caractères et chaque bouton porte un libellé. Vous pouvez régler la vitesse de lecture. L’application est disponible en huit langues.<br>• Nachgefragt ne remplace pas les conseils d’un professionnel de la santé, de la finance ou du droit. L’application peut vous indiquer à qui vous adresser.<br>• Vous pouvez poser gratuitement trois questions par jour. Un abonnement vous permet d’en poser davantage. Vous pouvez le résilier à tout moment. | Grammatisch saubere Abo-Aussage. Natürlichere französische Funktionsbeschreibung. |
| **4. Stichwörter** | `question,assistant,seniors,lecture,arnaque,sms,gros caractères,simple,expliquer,photo,parler,aîné` (100 B) | `arnaque,sms,faux conseiller,colis,hameçonnage,seniors,photo,lecture,gros caractères,question` **(94 B)** | „Faux conseiller“ für falsche Bankmitarbeiter, „colis“ für Paketbetrug. „Aîné“ ist für Frankreich weniger überzeugend. |

**Sprachurteil:** Gut verständlich, aber die bisherige Fassung klingt an mehreren Stellen nicht französisch gedacht. Die Stempelbezeichnung „Incertain“ würde ich bei einer späteren gemeinsamen App- und Store-Überarbeitung ebenfalls prüfen.

---

# Español · España

| Feld | alt | neu | Grund |
|---|---|---|---|
| **1. Einstieg** | Nachgefragt es el ayudante tranquilo para cualquier pregunta, sin palabras técnicas. | ¿Qué significa este símbolo de la lavadora? ¿Cómo se lee este horario? ¿De verdad me ha enviado mi banco este SMS? Nachgefragt le ayuda a resolver dudas del día a día. La aplicación está pensada especialmente para personas de 60 años en adelante. | „Resolver dudas“ ist wesentlich natürlicher als der übersetzte „ruhige Helfer“. |
| **1. ASÍ FUNCIONA** | Toque «Hablar» y diga su pregunta. […] La respuesta llega como una nota grande. | **ASÍ FUNCIONA**<br>• Toque «Hablar» y haga su pregunta. También puede escribirla o mostrar una foto de un cartel, un envase, un aparato o un horario.<br>• La respuesta aparece en una nota, con letra grande y frases breves. Si hay instrucciones, los pasos aparecen numerados. También puede escuchar la respuesta.<br>• Si desea una explicación más sencilla o más detallada, toque «Más sencillo» o «Con más detalle». | „Hacer una pregunta“ statt „decir una pregunta“. Konsequent höfliche Anrede. |
| **1. MIS NOTAS** | Con un toque la envía a su persona de confianza. | **MIS NOTAS**<br>Las respuestas se guardan como notas en su iPhone. Puede volver a leerlas cuando quiera o compartirlas con alguien de su confianza. | „Alguien de su confianza“ ist natürlicher. |
| **2. Untertitel** | Preguntar, comprobar, entender (30) | **Respuestas de IA en voz alta** (28) | Verständlicher Funktionsnutzen, kein Prüfversprechen. |
| **2. Werbetext** | Diga su pregunta […] una respuesta corta y grande […] (147) | Haga una pregunta o muestre una foto. Recibirá una respuesta breve en letra grande. ¿Sospecha de un SMS? La app le ayuda a reconocer posibles señales de estafa. **(160)** | Große Schrift statt großer Antwort. „Posibles señales“ macht die Unsicherheit deutlich. |
| **3. Betrugs-Check** | ¿Un SMS, un correo o una llamada le parece raro? […] La valoración puede equivocarse. | **¿SOSPECHA DE UN MENSAJE O UNA LLAMADA?**<br>Muestre una foto o una captura de pantalla del SMS o del correo electrónico, o explique qué le han dicho por teléfono.<br><br>Verá uno de estos tres sellos: «Cuidado», «Dudoso» o «Probablemente inofensivo». La aplicación le explicará los tres motivos de la valoración y qué puede hacer a continuación.<br><br>La valoración puede ser incorrecta. Incluso «Probablemente inofensivo» no es una garantía. En caso de duda, póngase en contacto con su banco o con la policía a través de un número de confianza. | Vermeidet das schwierige grammatische Geschlecht der Aufzählung und die männliche Form „usted mismo“. |
| **3. Gut zu wissen** | BUENO SABER […] cada botón con palabra […] Con suscripción, más preguntas, cancelable en cualquier momento. | **INFORMACIÓN ÚTIL**<br>• [A17]<br>• Letra grande y botones con texto. Puede ajustar la velocidad de lectura. La aplicación está disponible en ocho idiomas.<br>• Nachgefragt no sustituye el asesoramiento médico, financiero ni jurídico. Puede indicarle a quién acudir.<br>• Puede hacer tres preguntas gratis al día. Con una suscripción podrá hacer más preguntas. Puede cancelarla en cualquier momento. | „BUENO SABER“ ist kein idiomatischer spanischer Abschnittstitel. |
| **4. Stichwörter** | `preguntas,ayudante,mayores,leer en voz alta,estafa,sms,letra grande,sencillo,explicar,foto,hablar` (97 B) | `estafa,sms,hijo en apuros,paquete,phishing,mayores,foto,letra grande,lectura,preguntas,explicar` **(95 B)** | „Hijo en apuros“ bezeichnet den für Spanien relevanten angeblichen Notfall eines Kindes. Online- und Paketbetrug ergänzen die allgemeine Suche. |

**Sprachurteil:** Der bisherige Text ist verständlich, aber „BUENO SABER“ und „Diga su pregunta“ sind deutliche Übersetzungsspuren. Vor Veröffentlichung ändern.

---

# Italiano · Italia

| Feld | alt | neu | Grund |
|---|---|---|---|
| **1. Einstieg** | Nachgefragt è l’aiutante tranquillo per ogni domanda, senza parole tecniche. | Che cosa significa questo simbolo sulla lavatrice? Come si legge questo orario? Questo SMS arriva davvero dalla mia banca? Nachgefragt la aiuta a trovare risposte semplici ai dubbi di ogni giorno. L’app è pensata in particolare per chi ha 60 anni o più. | „L’aiutante tranquillo“ klingt künstlich und wenig wertig. |
| **1. COME FUNZIONA** | Tocchi «Parlare» e dica la sua domanda. […] La risposta arriva come un grande foglietto. | **COME FUNZIONA**<br>• Tocchi «Parlare» e faccia la sua domanda. Può anche scriverla o mostrare una foto di un cartello, una confezione, un elettrodomestico o un orario.<br>• La risposta compare su un foglietto, con caratteri grandi e frasi brevi. Se ci sono istruzioni da seguire, i passaggi sono numerati. Può anche ascoltare la risposta.<br>• Per una spiegazione più semplice o più dettagliata, tocchi «Più semplice» o «Più in dettaglio». | „Fare una domanda“. Ein „großer kleiner Zettel“ ist auch auf Italienisch unglücklich. |
| **1. I MIEI FOGLIETTI** | Con un tocco lo invia alla sua persona di fiducia. | **I MIEI FOGLIETTI**<br>Le risposte vengono salvate sul suo iPhone sotto forma di foglietti. Può rileggerle in qualsiasi momento o condividerle con una persona di fiducia. | Fließender und natürlicher. Der App-Begriff „foglietti“ bleibt erhalten. |
| **2. Untertitel** | Chiedere, verificare, capire (28) | **Risposte dell’IA ad alta voce** (29) | Unmittelbar erkennbarer Nutzen. |
| **2. Werbetext** | Dica la sua domanda […] una risposta breve e grande […] (146) | Faccia una domanda o mostri una foto. Riceverà una risposta breve a caratteri grandi. Un SMS le sembra sospetto? L’app la aiuta a capire se può essere una truffa. **(162)** | Natürliches Italienisch mit höflicher Anrede und ohne Erkennungsgarantie. |
| **3. Betrugs-Check** | Un SMS, una email o una telefonata le sembra strana? […] Nel dubbio chiami lei stesso la banca o la polizia. | **UN MESSAGGIO O UNA TELEFONATA SOSPETTA?**<br>Mostri una foto o uno screenshot dell’SMS o dell’e-mail, oppure racconti che cosa le è stato detto al telefono.<br><br>Vedrà uno di questi tre timbri: «Attenzione», «Incerto» o «Probabilmente innocuo». L’app le spiegherà i tre motivi della valutazione e che cosa può fare adesso.<br><br>La valutazione può essere sbagliata. Anche «Probabilmente innocuo» non è una garanzia. In caso di dubbio, contatti la banca o la polizia utilizzando un numero di telefono affidabile. | „Lei stesso“ spricht unnötig nur Männer an. „Una email“ besser als „un’e-mail“. |
| **3. Gut zu wissen** | UTILE SAPERE […] ogni pulsante con una parola […] Su salute, soldi e diritto […] | **DA SAPERE**<br>• [A17]<br>• Caratteri grandi e pulsanti con indicazioni scritte. Può regolare la velocità di lettura. L’app è disponibile in otto lingue.<br>• Nachgefragt non sostituisce una consulenza medica, finanziaria o legale. Può indicarle a chi rivolgersi.<br>• Può fare tre domande gratis al giorno. Con un abbonamento può fare più domande e può disdirlo in qualsiasi momento. | „Soldi e diritto“ klingt nach wörtlicher Übertragung. Vollständige Abo-Aussage. |
| **4. Stichwörter** | `domande,aiuto,anziani,lettura,truffa,sms,caratteri grandi,semplice,spiegare,foto,parlare` (88 B) | `truffa,sms,finto nipote,pacco,phishing,anziani,foto,caratteri grandi,lettura,domande,spiegare` **(93 B)** | „Finto nipote“ ist die italienische Entsprechung zum Enkeltrick. „Pacco“ für Paketbetrug. |

**Sprachurteil:** Die Ausgangsfassung braucht eine gründliche sprachliche Überarbeitung. „Foglietti“ kann als bewusst gewähltes App-Konzept funktionieren, wirkt aber weniger neutral als beispielsweise „note“. Nicht allein im Store umbenennen.

---

# Português · Portugal

| Feld | alt | neu | Grund |
|---|---|---|---|
| **1. Einstieg** | O Nachgefragt é o ajudante calmo para qualquer pergunta, sem palavras técnicas. | O que significa este símbolo na máquina de lavar? Como se lê este horário? Será que esta mensagem é mesmo do meu banco? O Nachgefragt ajuda a esclarecer dúvidas do dia a dia. A aplicação foi pensada especialmente para pessoas a partir dos 60 anos. | Natürliches europäisches Portugiesisch. Keine künstliche Helferfigur. |
| **1. COMO FUNCIONA** | Toque em «Falar» e diga a sua pergunta. […] A resposta chega como uma nota grande. | **COMO FUNCIONA**<br>• Toque em «Falar» e faça a sua pergunta. Também pode escrevê-la ou mostrar uma fotografia de uma placa, de uma embalagem, de um aparelho ou de um horário.<br>• A resposta aparece numa nota, em letra grande e com frases curtas. Quando há instruções, os passos são numerados. Se preferir, pode ouvir a resposta.<br>• Para uma explicação mais simples ou mais pormenorizada, toque em «Mais simples» ou «Com mais detalhe». | „Faça a sua pergunta“ und „numa nota“ sind idiomatisch für Portugal. |
| **1. AS MINHAS NOTAS** | Com um toque envia-a à sua pessoa de confiança. | **AS MINHAS NOTAS**<br>As respostas ficam guardadas no seu iPhone sob a forma de notas. Pode voltar a lê-las mais tarde ou partilhá-las com alguém da sua confiança. | „Partilhar“ statt brasilianischer Varianten. „Alguém da sua confiança“ klingt natürlicher. |
| **2. Untertitel** | Perguntar, verificar, entender (30) | **Respostas da IA em voz alta** (27) | Direkter Funktionsnutzen. |
| **2. Werbetext** | Diga a sua pergunta […] uma resposta curta e grande […] (145) | Faça uma pergunta ou mostre uma foto. Recebe uma resposta curta em letra grande. Uma mensagem parece suspeita? A aplicação ajuda a identificar sinais de burla. **(159)** | Europäisches Portugiesisch; „sinais de burla“ statt verbindlicher Überprüfung. |
| **3. Betrugs-Check** | Um SMS, e-mail ou chamada parece estranho? […] Na dúvida, ligue você mesmo para o banco ou para a polícia. | **UMA MENSAGEM OU UMA CHAMADA SUSPEITA?**<br>Mostre uma fotografia ou uma captura de ecrã do SMS ou do e-mail, ou conte o que lhe disseram ao telefone.<br><br>Verá um dos três carimbos: «Cuidado», «Duvidoso» ou «Provavelmente inofensivo». A aplicação apresenta três razões para essa avaliação e indica o que pode fazer a seguir.<br><br>A avaliação pode estar errada. Mesmo «Provavelmente inofensivo» não é uma garantia. Em caso de dúvida, contacte o seu banco ou a polícia através de um número de telefone que saiba ser de confiança. | „Você mesmo“ ist in Portugal unnötig markiert und geschlechtsspezifisch. „Ecrã“ bleibt korrekt für Portugal. |
| **3. Gut zu wissen** | BOM SABER […] Com assinatura, mais perguntas, cancela quando quiser. | **É BOM SABER**<br>• [A17]<br>• Letra grande e botões com texto. Pode ajustar a velocidade da leitura. A aplicação está disponível em oito línguas.<br>• O Nachgefragt não substitui o aconselhamento médico, financeiro ou jurídico. Pode indicar-lhe a quem recorrer.<br>• Pode fazer três perguntas gratuitas por dia. Com uma subscrição, pode fazer mais perguntas. Pode cancelá-la a qualquer momento. | „Subscrição“ ist für eine App in Portugal die passendere Wahl. |
| **4. Stichwörter** | `perguntas,ajudante,idosos,leitura,burla,sms,letra grande,simples,explicar,foto,falar,seniores` (93 B) | `burla,sms,olá mãe,encomenda,phishing,seniores,foto,letra grande,leitura,perguntas,explicar` **(92 B)** | „Olá mãe“ für die bekannte Betrugsmasche mit angeblicher Nachricht eines Kindes. „Encomenda“ für Paketnachrichten. |

**Sprachurteil:** Die Vorgabe „você“ würde ich für Portugal ausdrücklich korrigieren. Höflichkeit entsteht hier durch die dritte Person, ohne das Pronomen ständig auszusprechen. In Brasilien wäre die Bewertung anders. Eine einzige portugiesische Lokalisierung für beide Märkte ist eine bequeme, aber schlechte Lösung.

---

# Nederlands · Nederland

| Feld | alt | neu | Grund |
|---|---|---|---|
| **1. Einstieg** | Nachgefragt is de rustige hulp voor elke vraag, zonder technische woorden. | Wat betekent dit symbool op de wasmachine? Hoe lees ik deze dienstregeling? Komt dit sms’je echt van mijn bank? Nachgefragt helpt u bij alledaagse vragen, met uitleg in gewone taal. De app is speciaal ontwikkeld voor mensen van 60 jaar en ouder. | „Uitleg in gewone taal“ ist natürlicher und positiver als „zonder technische woorden“. |
| **1. ZO WERKT HET** | Tik op ‘Spreken’ en zeg uw vraag. […] Het antwoord komt als groot briefje. | **ZO WERKT HET**<br>• Tik op ‘Spreken’ en stel uw vraag. U kunt uw vraag ook typen of een foto laten zien van een bord, een verpakking, een apparaat of een dienstregeling.<br>• U krijgt een briefje met een kort antwoord in grote letters. Bij een uitleg in stappen zijn de stappen genummerd. U kunt het antwoord ook laten voorlezen.<br>• Wilt u een eenvoudigere of uitgebreidere uitleg? Tik dan op ‘Nog eenvoudiger’ of ‘Uitgebreider’. | „Stel uw vraag“ ist die richtige Wendung. „Briefje“ als App-Begriff bleibt erhalten. |
| **1. MIJN BRIEFJES** | Met één tik stuurt u het naar uw vertrouwenspersoon. | **MIJN BRIEFJES**<br>Uw antwoorden worden als briefjes op uw iPhone bewaard. U kunt ze later teruglezen of delen met iemand die u vertrouwt. | „Vertrouwenspersoon“ hat auch die Bedeutung einer institutionellen Ansprechperson. |
| **2. Untertitel** | Vragen, controleren, begrijpen (30) | **AI-antwoorden laten voorlezen** (29) | Beschreibt eine konkrete, für die Zielgruppe wertvolle Funktion. |
| **2. Werbetext** | Spreek uw vraag in […] een kort, groot antwoord […] (151) | Stel uw vraag of laat een foto zien. U krijgt een kort antwoord in grote letters. Twijfelt u over een sms? De app helpt u signalen van oplichting te herkennen. **(159)** | „Kort, groot antwoord“ ist unnatürlich. „Signalen herkennen“ verspricht keine sichere Betrugserkennung. |
| **3. Betrugs-Check** | Lijkt een sms, mail of telefoontje vreemd? […] De inschatting kan fout zijn. | **EEN VERDACHT BERICHT OF TELEFOONTJE?**<br>Laat een foto of schermafbeelding van het sms’je of de e-mail zien. U kunt ook vertellen wat iemand aan de telefoon heeft gezegd.<br><br>U krijgt een van deze drie stempels: ‘Pas op’, ‘Onduidelijk’ of ‘Waarschijnlijk onschuldig’. De app geeft drie redenen voor deze inschatting en legt uit wat u nu kunt doen.<br><br>De inschatting kan onjuist zijn. Ook ‘Waarschijnlijk onschuldig’ is geen garantie. Neem bij twijfel contact op met uw bank of de politie via een telefoonnummer waarvan u weet dat het klopt. | Natürlich und verständlich. „Onschuldig“ bleibt als tatsächlicher Stempeltext erhalten. |
| **3. GOED OM TE WETEN** | Elke knop met een woord […] Bij gezondheid, geld en recht geeft Nachgefragt geen advies, maar zegt wie u kunt vragen. | **GOED OM TE WETEN**<br>• [A17]<br>• Grote letters en knoppen met tekst. U kunt de voorleessnelheid zelf instellen. De app is beschikbaar in acht talen.<br>• Nachgefragt vervangt geen medisch, financieel of juridisch advies. De app kan u vertellen bij wie u terechtkunt.<br>• U kunt elke dag drie gratis vragen stellen. Met een abonnement kunt u meer vragen stellen. U kunt het abonnement op elk moment opzeggen. | „Bij wie u terechtkunt“ ist idiomatisches Niederländisch. |
| **4. Stichwörter** | `vragen,hulp,senioren,voorlezen,oplichting,sms,grote letters,eenvoudig,uitleg,foto,spreken,ouderen` (97 B) | `oplichting,sms,hulpvraagfraude,bankhelpdeskfraude,phishing,senioren,foto,grote letters,uitleg,vragen` **(100 B)** | „Hulpvraagfraude“ für angebliche Hilferufe und „bankhelpdeskfraude“ für falsche Bankmitarbeiter sind landestypische Begriffe. |

**Sprachurteil:** Die niederländische Fassung ist grundsätzlich brauchbar, klingt aber noch zu deutsch. Die höfliche Anrede „u“ ist richtig.

---

# Polski · Polska

| Feld | alt | neu | Grund |
|---|---|---|---|
| **1. Einstieg** | Nachgefragt to spokojny pomocnik na każde pytanie, bez technicznych słów. Stworzony szczególnie dla osób po 60. | Co oznacza ten symbol na pralce? Jak odczytać rozkład jazdy? Czy ten SMS naprawdę pochodzi z banku? Nachgefragt pomaga znaleźć proste odpowiedzi na codzienne pytania. Aplikacja powstała z myślą o osobach w wieku 60 lat i starszych. | Natürliches Polnisch ohne Duzen. „Dla osób po 60.“ ist stilistisch unvollständig. |
| **1. JAK TO DZIAŁA** | Dotknij „Mów” i powiedz pytanie. […] Dotknij „Prościej” albo „Dokładniej”, kiedy chcesz. | **JAK TO DZIAŁA**<br>• Proszę nacisnąć przycisk „Mów” i zadać pytanie. Można je również wpisać lub pokazać zdjęcie znaku, opakowania, urządzenia albo rozkładu jazdy.<br>• Odpowiedź pojawia się na karteczce. Jest krótka i zapisana dużą czcionką. Jeśli zawiera instrukcję, kolejne kroki są ponumerowane. Odpowiedzi można też posłuchać.<br>• Aby uzyskać prostsze lub bardziej szczegółowe wyjaśnienie, wystarczy wybrać „Prościej” albo „Dokładniej”. | Alle Aufforderungen an die Nutzer sind höflich oder unpersönlich. „Zadać pytanie“ ist korrekt, „powiedzieć pytanie“ nicht idiomatisch. |
| **1. MOJE KARTECZKI** | Jednym dotknięciem wyślesz ją osobie zaufanej. | **MOJE KARTECZKI**<br>Odpowiedzi są zapisywane na iPhonie w formie karteczek. Można je później ponownie przeczytać lub udostępnić zaufanej osobie. | Kein „wyślesz“ und damit kein Duzen. Natürlichere Wortstellung. |
| **2. Untertitel** | Pytaj, sprawdzaj, rozumiej (26) | **Odpowiedzi AI czytane na głos** (29) | Die bisherige Formulierung duzt und klingt besonders bei „rozumiej“ künstlich. |
| **2. Werbetext** | Powiedz pytanie lub pokaż zdjęcie […] krótką, dużą odpowiedź […] (136) | Wystarczy zadać pytanie lub pokazać zdjęcie. Odpowiedź jest krótka i zapisana dużą czcionką. Podejrzany SMS? Aplikacja pomaga rozpoznać próbę oszustwa. **(151)** | Unpersönlich, gut verständlich und ohne falsche Höflichkeitsform. |
| **3. Betrugs-Check** | SPRAWDŹ WIADOMOŚĆ […] Pokaż zdjęcie […] Otrzymasz pieczątkę […] zadzwoń sam do banku. | **PODEJRZANA WIADOMOŚĆ LUB ROZMOWA TELEFONICZNA?**<br>Można pokazać zdjęcie lub zrzut ekranu z wiadomością SMS albo e-mailem. Można też opowiedzieć, co mówiła osoba dzwoniąca.<br><br>Pojawi się jedna z trzech pieczątek: „Uwaga”, „Niejasne” lub „Raczej nieszkodliwe”. Aplikacja poda trzy powody takiej oceny i podpowie, co można zrobić dalej.<br><br>Ocena może być błędna. Nawet pieczątka „Raczej nieszkodliwe” nie daje gwarancji bezpieczeństwa. W razie wątpliwości warto skontaktować się z bankiem lub policją, korzystając ze sprawdzonego numeru telefonu. | Sämtliche informellen Imperative entfernt. Keine männliche Form „sam“. Klare Aussage zur fehlenden Sicherheitsgarantie. |
| **3. WARTO WIEDZIEĆ** | Duża czcionka, każdy przycisk opisany słowem […] Z subskrypcją więcej pytań, można anulować w każdej chwili. | **WARTO WIEDZIEĆ**<br>• [A17]<br>• Duża czcionka i przyciski z napisami. Można ustawić tempo czytania na głos. Aplikacja jest dostępna w ośmiu językach.<br>• Nachgefragt nie zastępuje porady medycznej, finansowej ani prawnej. Aplikacja może wskazać, do kogo warto się zwrócić.<br>• Codziennie można bezpłatnie zadać trzy pytania. Subskrypcja pozwala zadawać więcej pytań. Można ją anulować w dowolnym momencie. | Vollständige, höfliche und unpersönliche Formulierungen. |
| **4. Stichwörter** | `pytania,pomocnik,seniorzy,czytanie,oszustwo,sms,duża czcionka,proste,wyjaśnić,zdjęcie,mówić` (97 B) | `oszustwo,sms,na wnuczka,fałszywy policjant,seniorzy,zdjęcie,duża czcionka,pytania,pomoc,phishing` **(99 B)** | „Na wnuczka“ ist die polnische Entsprechung des Enkeltricks. „Fałszywy policjant“ ergänzt eine konkrete Betrugsmasche. |

**Sprachurteil:** Hier besteht der größte Korrekturbedarf aller acht Sprachen.

Meine klare Empfehlung ist die **unpersönliche Form mit gelegentlichem „Proszę“**, nicht durchgehendes Pan/Pani und keinesfalls eine Mischung aus Duzen und höflicher Anrede.

Der Knopf „Mów“ ist grammatisch selbst ein informeller Imperativ. Ich habe ihn auftragsgemäß unverändert übernommen. Falls appseitig eine konsequente unpersönliche Bedienung gewünscht ist, wären beispielsweise „Mówienie“ oder eine funktionale Beschriftung wie „Zadaj pytanie głosowo“ gesondert zu prüfen. Letztere bleibt allerdings ebenfalls eine informelle Aufforderung. Eine wirklich neutrale Alternative wäre **„Pytanie głosowe“**. Eine solche Änderung muss gleichzeitig in App und Store erfolgen.

---

# Gesamturteil 1–5

Bewertungsskala: **1 = nicht verwendbar, 2 = erhebliche Überarbeitung nötig, 3 = brauchbarer Entwurf, 4 = gut und weitgehend veröffentlichungsreif, 5 = sehr gut und fachlich validiert.**

| Sprache | Original | Neufassung¹ | Hauptproblem des Originals |
|---|---:|---:|---|
| Deutsch | 3/5 | 4/5 | Stellenweise künstliche Seniorensprache |
| Englisch | 2/5 | 4/5 | Wörtliche Übersetzung und unnatürliche Wendungen |
| Französisch | 3/5 | 4/5 | Übersetzte Satzkonstruktionen |
| Spanisch | 2/5 | 4/5 | Unidiomatische Formulierungen und Überschriften |
| Italienisch | 2/5 | 4/5 | Wortwahl und Satzbau |
| Portugiesisch | 2/5 | 4/5 | Unklare Sprachvariante und Anrede |
| Niederländisch | 3/5 | 4/5 | Zu nah am deutschen Ausgangstext |
| Polnisch | 2/5 | 4/5 | Falsche Anrede und mehrere Übersetzungsfehler |

¹ Sprachliche und redaktionelle Bewertung der Neufassung, keine Bestätigung der technischen Datenschutzangaben oder der Apple-Freigabe.

| Übergreifendes Kriterium | Original | Neufassung |
|---|---:|---:|
| Muttersprachlichkeit und Verständlichkeit | 2/5 | 4/5 |
| Zeichengrenzen | 5/5 | 5/5 |
| Keyword-Strategie | 2/5 | 4/5 |
| Erkennbarer eigenständiger Produktnutzen | 3/5 | 4/5 |
| Ehrlichkeit des Betrugs-Checks | 3/5 | 4/5 |
| Datenschutz und KI-Weitergabe | Nicht verifizierbar | Nicht verifizierbar |
| Transparenz des Abonnementnutzens | 2/5 | 3/5 |

## Gesamtbewertung des vorgelegten Entwurfs: **3/5**

**Brauchbarer Entwurf, aber keine Veröffentlichungsfreigabe.** Die formalen Längen stimmen. Die sprachliche Lokalisierung ist dagegen überwiegend noch eine Rohübersetzung.

## Gesamtbewertung der vorgeschlagenen Neufassung: **4/5 – unter Vorbehalt**

Für die letzte Bewertungsstufe fehlen nicht weitere Wortspielereien, sondern fünf sachliche Entscheidungen beziehungsweise Nachweise:

1. **A17 technisch bestätigen.** Insbesondere lokale Spracherkennung, fehlende Speicherung, Trainingsausschluss und Aufbewahrungsdauer beim KI-Anbieter.
2. **Ausdrückliche KI-Einwilligung vor der Übertragung sicherstellen.** Nicht mit der Datenschutzerklärung oder dem Store-Text verwechseln.
3. **„Wohl harmlos“ in der tatsächlichen App absichern.** Ein Warnhinweis nur in der Store-Beschreibung schützt niemanden, der gerade eine verdächtige Zahlungsaufforderung beurteilen lässt.
4. **Abonnement konkretisieren.** „Mit Abo mehr Fragen“ ist als Kaufargument zu schwach. Sind es zehn, dreißig oder hundert Fragen täglich? Gibt es weitere Grenzen? Sobald das feststeht, den tatsächlichen Mehrwert nennen. Keine erfundene oder stillschweigend unterstellte unbegrenzte Nutzung.
5. **Produktnamen und App-Texte abgleichen.** Klarilo oder Nachgefragt, dazu sämtliche Knöpfe und Stempel in allen acht Sprachdateien.

**Mein strengstes Produkturteil:** Die App verkauft nicht „KI für Senioren“. Sie verkauft die Möglichkeit, eine Frage aus dem Alltag zu stellen, die Antwort tatsächlich lesen oder anhören zu können und bei Unsicherheit jemanden einzubeziehen. Genau dieser Ablauf ist ihr stärkstes Argument gegenüber austauschbaren KI-Apps – für Nutzer ebenso wie gegenüber Apple.
