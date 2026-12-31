# Wortlaut: App-Store-Texte in 8 Sprachen (ENTWURF, nicht eingetragen)

**Stand:** 31.12.2026 (gegen den Code geprüft). Nichts davon ist in App Store Connect eingetragen oder eingereicht. Einreichen nur nach der
Freigaberegel der Messlatte und mit dem Ja von Niels.

**Grundlage (nur was die App wirklich kann):** `Apps/Wortlaut/APP.md`, `SOLL.md`, `UEBERGABE.md`, `Sources/Recipe.swift`
(Bezahlseite, Abos), `Sources/Views/*.swift`, `Sources/Export.swift`, `Sources/Summary.swift`, `Sources/Recorder.swift`,
`Sources/L10n.swift`, `Resources/de.lproj/Localizable.strings`, `Resources/PrivacyInfo.xcprivacy`, `project.yml`.

## Platzhalter und Regeln

- `{APPNAME}`: in der App steht heute „Fonotinta“ (Markenprüfung offen). Der Name steht
  nicht in Untertitel und Stichwörtern, damit die Texte für jeden Namen passen. Ein Name darf höchstens 30 Zeichen haben.
- `{PREIS_MONAT}`, `{PREIS_JAHR}`: Preise noch nicht entschieden; die Testpreise in `Config/Store.storekit` sind 6,99 € und 29,99 €. Apple zeigt die echten Preise ohnehin auf der Seite an.
- Gezählt mit Python `len` (Unicode-Zeichen), Stichwörter zusätzlich in Bytes (UTF-8). „Schlimmster Fall“ = `{APPNAME}`
  durch einen Namen mit 30 Zeichen ersetzt. Preis-Platzhalter sind länger als jeder echte Preis und zählen schon mit.
- Grenzen: Name 30, Untertitel 30, Werbetext 170, Beschreibung 4000, Stichwörter 100 (mit Kommas, ohne Leerzeichen danach).
- Keine Superlative, keine fremden App-Namen, keine Prozentangaben zur Genauigkeit, keine „KI“-Werbewörter. Die
  Zusammenfassung wird ehrlich als „nur auf iPhones mit Apple Intelligence ab iOS 26“ beschrieben.
- Anrede: Sie (DE), vous (FR), usted (ES), Lei (IT), neutral ohne Anrede (PT-PT, PL), u (NL), EN neutral.
- Stichwörter wiederholen kein Wort aus dem Untertitel (vom Skript geprüft). Den App-Namen und die Kategorie
  durchsucht Apple ohnehin.
- Sprachen in App Store Connect: Deutsch, Englisch (UK) und Englisch (USA) mit demselben englischen Text, Französisch,
  Spanisch (Spanien), Italienisch, Portugiesisch (Portugal), Niederländisch, Polnisch.

## Was die Texte behaupten, und wo es im Code steht

| Aussage | Beleg |
| --- | --- |
| Abschrift nur auf dem Gerät, kein Senden bei fehlender Sprache (dann nur Ton) | `Recorder.swift` (`requiresOnDeviceRecognition`), Text `rec.noTranscript`, `data.speech.body` |
| Kein Konto, kein Server, nichts übertragen, keine Analyse | `PrivacyInfo.xcprivacy` (leer), kein `URLSession` in `Apps/Wortlaut/Sources`; Kern-`AnalysisClient` wird angelegt, aber nur von `ScanFlow` benutzt, den Wortlaut nicht zeigt; kein Proxy-Rezept |
| Aufnahme läuft bei gesperrtem Bildschirm | `project.yml` `UIBackgroundModes: [audio]`, APP.md (Dateischutz `completeUnlessOpen`) |
| Markieren beim Aufnehmen und später | `RecordView` (`rec.mark`), `TranscriptView` (`transcript.mark`, Reiter „Markiert“) |
| Gespielter Absatz hervorgehoben, Tipp auf die Uhrzeit spielt ab Stelle, Tipp auf den Text öffnet „Text korrigieren“, Tempo, 15 s | `TranscriptView.swift` `ParagraphRow` (`onTime`, `onEdit`), `transcript.playFrom`, `player.rate`, `player.back/forward` |
| Sprecher von Hand, einzeln, mehrere oder abwechselnd | `SpeakerPicker`, `speaker.many`, `speaker.alternate`; keine automatische Stimmen-Erkennung behauptet |
| Text korrigieren, Ordner | `transcript.edit`, `FoldersView` |
| Volltextsuche mit Satz und Zeit, Sprung an die Stelle | `SearchView.swift`, `search.play` |
| Teilen: Text, PDF, SRT, M4A, Sprecher/Zeitmarken ein/aus | `Export.swift` (`pdf, txt, srt, audio`), `me.export.speakers/timestamps` |
| Zusammenfassung nur iOS 26 + Apple Intelligence, auf dem Gerät | `Summary.swift` (`FoundationModels`, `SystemLanguageModel.default.availability`), `summary.unavailable.body` |
| 8 App-Sprachen, in der App umschaltbar | `L10n.swift` `codes`, `ProfileView` „Sprache der App“ |
| Erkennung: de-DE/AT/CH, en-GB/US, fr, es, it, pt-PT, nl, pl, tr | `ProfileView.languages`; Hinweis, wenn die Sprache nicht auf dem Gerät geht |
| Gratis: 3 neue Gespräche/Woche, beliebig lang, Lesen, Suche, Teilen Text + Ton, 2 Ordner (sie sind mit „Privat“ und „Arbeit“ schon belegt, darum nicht „eigene“) | `Allowance.freePerWeek`, `FreePlan.folders`, `AppRecipe.starterFolders` |
| Plus: unbegrenzt, Ordner, PDF + SRT, Zusammenfassung | `FreePlan`, `PlusView`, `TranscriptView.makeSummary` |
| Tonaufnahme übernehmen, Widget, Kurzbefehl | `AudioImport`, `ImportSheet`, `Widget/WortlautWidget.swift`, `RecordShortcut`; am echten iPhone noch zu prüfen (APP.md „Offen“) |
| Anruf, Absturz: weiter und retten, bis zu 10 s fehlen | `Recorder`, `Rescue`, Text `home.rescued.body` |
| Abo Monat + Jahr, 7 Tage gratis nur beim Jahresabo, kein Wochenabo | `Recipe.swift` `SubscriptionConfig`, `Config/Store.storekit` |
| Hinweis „alle fragen“ | Blatt `consent.title`, Zeile `rec.consentDone`, Schalter `me.consent` |
| Alles löschen, Datenblatt | `ProfileView` (`me.delete`, `me.datasheet`) |

Bewusst **nicht** behauptet: Live-Anzeige auf dem Sperrbildschirm (APP.md „Offen“), automatische Sprechertrennung,
Telefonate aufnehmen, Genauigkeit, Wort-für-Wort-Markierung (die App hebt den Absatz hervor).

**Vor dem Eintragen prüfen:** In App Store Connect gehört der 7-Tage-Gratis-Test nur zum **Jahresabo** (so in
`Config/Store.storekit`); bekommt auch das Monatsabo einen, den Preis-Satz anpassen.

## Übersicht der Längen

Format: Zeichen (schlimmster Fall mit 30 Zeichen langem Namen) / Grenze.

| Sprache | Untertitel | Werbetext | Beschreibung | Stichwörter (Zeichen / Bytes) | Neu in dieser Version |
| --- | --- | --- | --- | --- | --- |
| de | 29/30 | 136/170 | 3600 (3747)/4000 | 97/100 · 98 B | 179 (200)/4000 |
| en | 29/30 | 138/170 | 3586 (3733)/4000 | 99/100 · 99 B | 180 (201)/4000 |
| fr | 30/30 | 153/170 | 3838 (3985)/4000 | 96/100 · 98 B | 195 (216)/4000 |
| es | 28/30 | 140/170 | 3731 (3878)/4000 | 95/100 · 99 B | 170 (191)/4000 |
| it | 27/30 | 160/170 | 3803 (3950)/4000 | 97/100 · 97 B | 184 (205)/4000 |
| pt | 29/30 | 136/170 | 3689 (3836)/4000 | 94/100 · 96 B | 165 (186)/4000 |
| nl | 29/30 | 128/170 | 3645 (3792)/4000 | 94/100 · 94 B | 176 (197)/4000 |
| pl | 29/30 | 156/170 | 3764 (3911)/4000 | 94/100 · 97 B | 172 (193)/4000 |

Name (alle Sprachen): `{APPNAME}`; „Wortlaut“ 8/30, „Fonotinta“ 9/30.

---

## Deutsch (de-DE)

### Untertitel (29/30 Zeichen)

```text
Mitschrift nur auf dem iPhone
```

### Werbetext (136/170 Zeichen)

```text
Gespräch aufnehmen, sofort mitlesen, später durchsuchen und teilen. Die App überträgt weder Ton noch Abschrift: kein Konto, kein Server.
```

### Stichwörter (97/100 Zeichen, 98 Bytes)

```text
transkription,aufnahme,diktiergerät,protokoll,besprechung,vorlesung,arzttermin,notizen,untertitel
```

### Neu in dieser Version (179/4000 Zeichen, schlimmster Fall 200)

```text
Die erste Version von {APPNAME}: Gespräche aufnehmen, auf dem iPhone abschreiben lassen, durchsuchen und als Text, PDF, Untertitel oder Ton teilen. Die App überträgt nichts davon.
```

### Beschreibung (3600/4000 Zeichen, schlimmster Fall 3747)

```text
{APPNAME} nimmt Gespräche auf und schreibt sie mit, direkt auf Ihrem iPhone. Die App überträgt weder Ton noch Abschrift: kein Konto, kein eigener Server.

Für Arzttermine, Elterngespräche, Behördentermine, Kundentermine, Besprechungen und Vorlesungen. Überall dort, wo Sie lieber zuhören als mitschreiben.

AUFNEHMEN UND MITLESEN
• „Aufnehmen“ antippen, das Einverständnis bestätigen, und los. Der Text erscheint schon während des Gesprächs.
• Wichtige Stellen markieren Sie mit einem Tipp. Pause und Weiter jederzeit.
• Die Aufnahme läuft auch bei gesperrtem Bildschirm weiter.
• Nach einem Anruf geht es meist von selbst weiter. Bricht eine Aufnahme ab, rettet {APPNAME} beim nächsten Start, was gesichert ist; am Ende können bis zu 10 Sekunden fehlen.

NACHLESEN UND ORDNEN
• Text und Ton gehören zusammen: Der gerade gespielte Absatz wird hervorgehoben, ein Tipp auf die Uhrzeit am Absatz spielt ab dieser Stelle.
• Tempo einstellen, 15 Sekunden vor oder zurück.
• „Wer spricht?“: Namen tragen Sie selbst ein, für einen Absatz, für mehrere oder bei zwei Personen abwechselnd bis zum Ende.
• Absatz antippen und Erkennungsfehler korrigieren.
• Gespräche in Ordnern ablegen.
• Vorhandene Tonaufnahmen übernehmen und auf dem iPhone abschreiben lassen.
• Schneller aufnehmen mit Widget und Kurzbefehl.

WIEDERFINDEN
Die Suche geht durch alle Abschriften auf Ihrem iPhone und zeigt jeden Treffer mit Satz und Zeitpunkt im Gespräch. Ein Tipp führt genau an diese Stelle.

TEILEN
Als Text, PDF, Untertitel (SRT) oder Tondatei (M4A), wahlweise mit Sprechern und Zeitmarken. Eine Datei verlässt das iPhone nur, wenn Sie selbst auf „Teilen“ tippen.

ZUSAMMENFASSUNG AUF DEM GERÄT
Auf iPhones mit Apple Intelligence ab iOS 26 fasst {APPNAME} ein Gespräch mit Apples Sprachmodell auf dem Gerät zusammen, mit einer Liste „Zu erledigen“. Auf anderen iPhones gibt es diese Funktion nicht; dort helfen Ihre markierten Stellen.

PRIVATSPHÄRE
• Abgeschrieben wird mit der Spracherkennung Ihres iPhones im Modus „nur auf dem Gerät“. Ist eine Sprache dafür nicht geladen, nimmt {APPNAME} nur den Ton auf, statt ihn ins Internet zu schicken.
• Keine Werbung, keine Analyse-Werkzeuge. Das Datenblatt in der App zeigt, was gespeichert ist.
• Nur Ihre eigene iPhone-Sicherung, z. B. iCloud, enthält die Daten mit.
• Alle Gespräche lassen sich jederzeit vom iPhone löschen.

SPRACHEN
• App: Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch und Polnisch, in der App umschaltbar.
• Erkennung: Deutsch (Deutschland, Österreich, Schweiz), Englisch (UK, USA), Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch und Türkisch, sofern Ihr iPhone die Sprache ohne Internet erkennen kann.

GRATIS UND {APPNAME} PLUS
Gratis: 3 neue Gespräche pro Woche, beliebig lang, mit Lesen, Suche, Teilen als Text und Ton und 2 Ordnern.
{APPNAME} Plus: unbegrenzt viele Gespräche und Ordner, Teilen als PDF und Untertitel, Zusammenfassung (wo das iPhone sie kann). Monatlich {PREIS_MONAT} oder jährlich {PREIS_JAHR} mit 7 Tagen gratis zum Testen.

Die Zahlung erfolgt über Ihre Apple-ID. Das Abo verlängert sich automatisch, wenn es nicht spätestens 24 Stunden vor Ende des Zeitraums gekündigt wird. Kündigen können Sie jederzeit in den Einstellungen Ihrer Apple-ID, auch während der Gratis-Tage.

BITTE VORHER FRAGEN
Nehmen Sie ein Gespräch nur auf, wenn alle Beteiligten einverstanden sind. {APPNAME} erinnert Sie daran.

Datenschutz: https://nielspiter.github.io/Neue-App/wortlaut/privacy.html
Nutzungsbedingungen: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

---

## Englisch (en-GB und en-US)

### Untertitel (29/30 Zeichen)

```text
Private on-device transcripts
```

### Werbetext (138/170 Zeichen)

```text
Record a conversation, read along as it happens, search and share it later. The app uploads neither audio nor text: no account, no server.
```

### Stichwörter (99/100 Zeichen, 99 Bytes)

```text
recorder,transcribe,meeting notes,lecture,interview,voice memo,speech to text,subtitles,srt,offline
```

### Neu in dieser Version (180/4000 Zeichen, schlimmster Fall 201)

```text
The first version of {APPNAME}: record conversations, have them transcribed on your iPhone, search them and share them as text, PDF, subtitles or audio. The app uploads none of it.
```

### Beschreibung (3586/4000 Zeichen, schlimmster Fall 3733)

```text
{APPNAME} records conversations and writes them down, right on your iPhone. The app uploads neither the audio nor the transcript: no account, no server of our own.

Made for doctor's appointments, parent–teacher meetings, appointments with public offices, client meetings, team meetings and lectures. Wherever you would rather listen than take notes.

RECORD AND READ ALONG
• Tap "Record", confirm that everyone agrees, and start. The text appears while the conversation is still going.
• Mark important moments with a tap. Pause and resume at any time.
• Recording continues while the screen is locked.
• After a phone call, recording usually continues by itself. If a recording breaks off, {APPNAME} recovers what was saved the next time you open it; up to 10 seconds may be missing at the end.

REVIEW AND ORGANIZE
• Text and audio stay in step: the paragraph being played is highlighted, and tapping the time next to a paragraph plays from that point.
• Adjust the playback speed, skip 15 seconds forward or back.
• "Who is speaking?": you add the names yourself, for one paragraph, for several, or taking turns to the end when two people talk.
• Tap a paragraph to correct recognition errors.
• File conversations in folders.
• Import existing audio recordings and have them transcribed on your iPhone.
• Start faster with the widget or a shortcut.

FIND IT AGAIN
Search looks through every transcript on your iPhone and shows each match with its sentence and its time in the conversation. One tap takes you to that exact spot.

SHARE
As text, PDF, subtitles (SRT) or an audio file (M4A), with or without speaker names and timestamps. A file only leaves your iPhone when you tap "Share" yourself.

ON-DEVICE SUMMARY
On iPhones with Apple Intelligence running iOS 26 or later, {APPNAME} can summarize a conversation using Apple's on-device language model, including a "To do" list. On other iPhones this feature is not available; your marked moments help you find what matters instead.

PRIVACY
• Transcription uses your iPhone's speech recognition in on-device-only mode. If a language is not available for that, {APPNAME} records the audio only rather than sending it over the internet.
• No ads, no analytics tools. The data sheet in the app shows what is stored.
• Only your own iPhone backup, such as iCloud, includes this data.
• You can delete all conversations from your iPhone at any time.

LANGUAGES
• App: English, German, French, Spanish, Italian, Portuguese, Dutch and Polish, switchable within the app.
• Recognition: English (UK, US), German (Germany, Austria, Switzerland), French, Spanish, Italian, Portuguese, Dutch, Polish and Turkish, provided your iPhone can recognize the language without an internet connection.

FREE AND {APPNAME} PLUS
Free: 3 new conversations per week, any length, with reading, search, sharing as text and audio, and 2 folders.
{APPNAME} Plus: unlimited conversations and folders, sharing as PDF and subtitles, and the summary (where your iPhone supports it). {PREIS_MONAT} per month or {PREIS_JAHR} per year with a 7-day free trial.

Payment is charged to your Apple ID. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the current period. You can cancel at any time in your Apple ID settings, including during the free days.

PLEASE ASK FIRST
Only record a conversation if everyone taking part agrees. {APPNAME} reminds you to ask.

Privacy policy: https://nielspiter.github.io/Neue-App/wortlaut/privacy.html
Terms of use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

---

## Französisch (fr-FR)

### Untertitel (30/30 Zeichen)

```text
Transcrire en privé sur iPhone
```

### Werbetext (153/170 Zeichen)

```text
Enregistrez une conversation, lisez-la en direct, retrouvez-la et partagez-la plus tard. L'app ne transmet ni le son ni le texte : ni compte, ni serveur.
```

### Stichwörter (96/100 Zeichen, 98 Bytes)

```text
enregistreur,dictaphone,réunion,cours,entretien,compte rendu,notes,sous-titres,srt,médecin,audio
```

### Neu in dieser Version (195/4000 Zeichen, schlimmster Fall 216)

```text
Première version de {APPNAME} : enregistrez vos conversations, faites-les transcrire sur votre iPhone, retrouvez-les et partagez-les en texte, PDF, sous-titres ou audio. L'app n'en transmet rien.
```

### Beschreibung (3838/4000 Zeichen, schlimmster Fall 3985)

```text
{APPNAME} enregistre vos conversations et les transcrit, directement sur votre iPhone. L'app ne transmet ni le son ni le texte : ni compte, ni serveur à nous.

Pour les rendez-vous médicaux, les réunions, les démarches et les cours. Partout où vous préférez écouter plutôt que prendre des notes.

ENREGISTRER ET LIRE EN DIRECT
• Touchez « Enregistrer », confirmez l'accord de tous, et c'est parti. Le texte s'affiche pendant la conversation.
• Marquez les passages importants d'un simple toucher. Pause et reprise à tout moment.
• L'enregistrement continue lorsque l'écran est verrouillé.
• Après un appel, l'enregistrement reprend le plus souvent tout seul. S'il s'interrompt, {APPNAME} récupère à la prochaine ouverture ce qui a été enregistré ; jusqu'à 10 secondes peuvent manquer à la fin.

RELIRE ET CLASSER
• Le texte suit le son : le paragraphe en cours de lecture est mis en évidence, et toucher son heure lance la lecture à cet endroit.
• Réglez la vitesse de lecture, avancez ou reculez de 15 secondes.
• « Qui parle ? » : vous indiquez les noms vous-même, pour un paragraphe, pour plusieurs, ou en alternance jusqu'à la fin à deux personnes.
• Touchez un paragraphe pour corriger les erreurs de reconnaissance.
• Rangez vos conversations dans des dossiers.
• Importez des enregistrements existants et faites-les transcrire sur votre iPhone.
• Démarrez plus vite avec le widget ou un raccourci.

RETROUVER
La recherche parcourt toutes les transcriptions de votre iPhone et affiche chaque résultat avec sa phrase et son heure. Un toucher vous y conduit.

PARTAGER
En texte, PDF, sous-titres (SRT) ou fichier audio (M4A), avec ou sans intervenants et horodatage. Un fichier ne quitte votre iPhone que si vous touchez vous-même « Partager ».

RÉSUMÉ SUR L'APPAREIL
Sur les iPhone compatibles avec Apple Intelligence et dotés d'iOS 26 ou version ultérieure, {APPNAME} résume une conversation grâce au modèle de langage d'Apple intégré à l'appareil, avec une liste « À faire ». Fonction absente sur les autres iPhone.

CONFIDENTIALITÉ
• La transcription utilise la reconnaissance vocale de votre iPhone en mode « sur l'appareil uniquement ». Si une langue n'est pas disponible dans ce mode, {APPNAME} enregistre seulement le son au lieu de l'envoyer sur Internet.
• Pas de publicité, pas d'outils d'analyse. La fiche de données de l'app montre ce qui est enregistré.
• Seule votre propre sauvegarde de l'iPhone, par exemple iCloud, contient aussi ces données.
• Toutes les conversations peuvent être supprimées à tout moment.

LANGUES
• App : français, allemand, anglais, espagnol, italien, portugais, néerlandais et polonais, à choisir dans l'app.
• Reconnaissance : français, allemand (Allemagne, Autriche, Suisse), anglais (Royaume-Uni, États-Unis), espagnol, italien, portugais, néerlandais, polonais et turc, à condition que votre iPhone puisse reconnaître la langue sans connexion Internet.

GRATUIT ET {APPNAME} PLUS
Gratuit : 3 nouvelles conversations par semaine, sans limite de durée, avec lecture, recherche, partage en texte et en audio, et 2 dossiers.
{APPNAME} Plus : conversations et dossiers illimités, partage en PDF et en sous-titres, résumé (si votre iPhone le permet). {PREIS_MONAT} par mois ou {PREIS_JAHR} par an avec 7 jours d'essai gratuit.

Le paiement est débité sur votre identifiant Apple. L'abonnement se renouvelle automatiquement s'il n'est pas résilié au moins 24 heures avant la fin de la période en cours. Résiliable à tout moment dans les réglages de votre identifiant Apple, même pendant l'essai.

DEMANDEZ D'ABORD
N'enregistrez une conversation qu'avec l'accord de toutes les personnes présentes. {APPNAME} vous le rappelle.

Confidentialité : https://nielspiter.github.io/Neue-App/wortlaut/privacy.html
Conditions d'utilisation : https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

---

## Spanisch (es-ES)

### Untertitel (28/30 Zeichen)

```text
Transcripción solo en iPhone
```

### Werbetext (140/170 Zeichen)

```text
Grabe una conversación, léala en directo, búsquela y compártala después. La app no envía ni el audio ni el texto: sin cuenta y sin servidor.
```

### Stichwörter (95/100 Zeichen, 99 Bytes)

```text
grabadora,dictáfono,reunión,clase,entrevista,acta,notas,subtítulos,srt,médico,voz a texto,audio
```

### Neu in dieser Version (170/4000 Zeichen, schlimmster Fall 191)

```text
Primera versión de {APPNAME}: grabe conversaciones, transcríbalas en su iPhone, búsquelas y compártalas como texto, PDF, subtítulos o audio. La app no envía nada de ello.
```

### Beschreibung (3731/4000 Zeichen, schlimmster Fall 3878)

```text
{APPNAME} graba conversaciones y las transcribe directamente en su iPhone. La app no envía ni el audio ni el texto: sin cuenta y sin servidor propio.

Para citas médicas, tutorías escolares, trámites, reuniones con clientes, reuniones de equipo y clases. Siempre que prefiera escuchar en lugar de tomar notas.

GRABAR Y LEER EN DIRECTO
• Toque «Grabar», confirme que todos están de acuerdo y empiece. El texto aparece mientras la conversación sigue.
• Marque los momentos importantes con un toque. Pausa y reanudación en cualquier momento.
• La grabación continúa con la pantalla bloqueada.
• Tras una llamada, la grabación suele continuar sola. Si se interrumpe, {APPNAME} recupera lo guardado la próxima vez que la abra; al final pueden faltar hasta 10 segundos.

REPASAR Y ORDENAR
• Texto y audio van a la par: el párrafo que se reproduce aparece resaltado y, al tocar la hora del párrafo, la reproducción empieza ahí.
• Ajuste la velocidad, avance o retroceda 15 segundos.
• «¿Quién habla?»: usted pone los nombres, para un párrafo, para varios o, si son dos personas, por turnos hasta el final.
• Toque un párrafo para corregir errores de reconocimiento.
• Guarde las conversaciones en carpetas.
• Importe grabaciones existentes y transcríbalas en su iPhone.
• Empiece antes con el widget o un atajo.

ENCONTRAR
La búsqueda recorre todas las transcripciones de su iPhone y muestra cada resultado con su frase y su momento en la conversación. Un toque le lleva justo a ese punto.

COMPARTIR
Como texto, PDF, subtítulos (SRT) o archivo de audio (M4A), con o sin interlocutores y marcas de tiempo. Un archivo solo sale de su iPhone cuando usted toca «Compartir».

RESUMEN EN EL DISPOSITIVO
En los iPhone compatibles con Apple Intelligence y con iOS 26 o posterior, {APPNAME} resume una conversación con el modelo de lenguaje de Apple en el propio dispositivo, con una lista «Por hacer». En otros iPhone esta función no está disponible; ahí le ayudan sus momentos marcados.

PRIVACIDAD
• La transcripción usa el reconocimiento de voz de su iPhone en modo «solo en el dispositivo». Si un idioma no está disponible en ese modo, {APPNAME} graba solo el audio en lugar de enviarlo por internet.
• Sin publicidad y sin herramientas de análisis. La ficha de datos de la app muestra qué se guarda.
• Solo su propia copia de seguridad del iPhone, por ejemplo en iCloud, incluye también estos datos.
• Puede borrar todas las conversaciones del iPhone en cualquier momento.

IDIOMAS
• App: español, alemán, inglés, francés, italiano, portugués, neerlandés y polaco, con cambio de idioma dentro de la app.
• Reconocimiento: español, alemán (Alemania, Austria, Suiza), inglés (Reino Unido, EE. UU.), francés, italiano, portugués, neerlandés, polaco y turco, siempre que su iPhone pueda reconocer el idioma sin conexión a internet.

GRATIS Y {APPNAME} PLUS
Gratis: 3 conversaciones nuevas por semana, de cualquier duración, con lectura, búsqueda, opción de compartir como texto y audio, y 2 carpetas.
{APPNAME} Plus: conversaciones y carpetas ilimitadas, opción de compartir como PDF y subtítulos, y resumen (si su iPhone lo admite). {PREIS_MONAT} al mes o {PREIS_JAHR} al año con 7 días de prueba gratis.

El pago se carga a su Apple ID. La suscripción se renueva automáticamente salvo que se cancele al menos 24 horas antes del final del periodo actual. Puede cancelarla en cualquier momento en los ajustes de su Apple ID, también durante los días gratuitos.

PREGUNTE ANTES
Grabe una conversación solo si todas las personas participantes están de acuerdo. {APPNAME} se lo recuerda.

Privacidad: https://nielspiter.github.io/Neue-App/wortlaut/privacy.html
Condiciones de uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

---

## Italienisch (it)

### Untertitel (27/30 Zeichen)

```text
Trascrizioni solo su iPhone
```

### Werbetext (160/170 Zeichen)

```text
Registri una conversazione, la legga in tempo reale, la ritrovi e la condivida in seguito. L'app non trasmette né audio né testo: niente account, nessun server.
```

### Stichwörter (97/100 Zeichen, 97 Bytes)

```text
registratore,dittafono,riunione,lezione,intervista,verbale,appunti,sottotitoli,srt,medico,offline
```

### Neu in dieser Version (184/4000 Zeichen, schlimmster Fall 205)

```text
Prima versione di {APPNAME}: registri conversazioni, le trascriva sull'iPhone, le ritrovi con la ricerca e le condivida come testo, PDF, sottotitoli o audio. L'app non trasmette nulla.
```

### Beschreibung (3803/4000 Zeichen, schlimmster Fall 3950)

```text
{APPNAME} registra le conversazioni e le trascrive direttamente sul Suo iPhone. L'app non trasmette né l'audio né il testo: niente account, nessun server nostro.

Per visite mediche, scuola, uffici, clienti, riunioni e lezioni. Ovunque preferisca ascoltare anziché prendere appunti.

REGISTRARE E LEGGERE IN TEMPO REALE
• Tocchi «Registra», confermi che tutti sono d'accordo e inizi. Il testo compare mentre la conversazione è ancora in corso.
• Segni i passaggi importanti con un tocco. Pausa e ripresa in qualsiasi momento.
• La registrazione continua anche a schermo bloccato.
• Dopo una telefonata la registrazione di solito riprende da sola. Se si interrompe, {APPNAME} recupera all'apertura successiva quanto già salvato; alla fine possono mancare fino a 10 secondi.

RILEGGERE E ORDINARE
• Testo e audio procedono insieme: il paragrafo in riproduzione viene evidenziato e un tocco sull'ora del paragrafo avvia l'ascolto da quel punto.
• Regoli la velocità, vada avanti o indietro di 15 secondi.
• «Chi parla?»: i nomi li inserisce Lei, per un paragrafo, per più paragrafi o, con due persone, alternati fino alla fine.
• Tocchi un paragrafo per correggere gli errori di riconoscimento.
• Archivi le conversazioni in cartelle.
• Importi registrazioni esistenti e le faccia trascrivere sull'iPhone.
• Inizi più in fretta con il widget o un comando rapido.

RITROVARE
La ricerca scorre tutte le trascrizioni sul Suo iPhone e mostra ogni risultato con la frase e il momento della conversazione. Un tocco La porta esattamente a quel punto.

CONDIVIDERE
Come testo, PDF, sottotitoli (SRT) o file audio (M4A), con o senza interlocutori e indicazioni di tempo. Un file lascia l'iPhone solo quando è Lei a toccare «Condividi».

RIASSUNTO SUL DISPOSITIVO
Sugli iPhone compatibili con Apple Intelligence e con iOS 26 o versioni successive, {APPNAME} riassume una conversazione con il modello linguistico di Apple direttamente sul dispositivo, con un elenco «Da fare». Sugli altri iPhone questa funzione non è disponibile; lì l'aiutano i passaggi che ha segnato.

PRIVACY
• La trascrizione usa il riconoscimento vocale dell'iPhone in modalità «solo sul dispositivo». Se una lingua non è disponibile in questa modalità, {APPNAME} registra soltanto l'audio invece di inviarlo su Internet.
• Nessuna pubblicità, nessuno strumento di analisi. La scheda dati nell'app mostra che cosa viene salvato.
• Solo il Suo backup dell'iPhone, per esempio su iCloud, contiene anche questi dati.
• Può eliminare tutte le conversazioni dall'iPhone in qualsiasi momento.

LINGUE
• App: italiano, tedesco, inglese, francese, spagnolo, portoghese, olandese e polacco, da scegliere nell'app.
• Riconoscimento: italiano, tedesco (Germania, Austria, Svizzera), inglese (Regno Unito, Stati Uniti), francese, spagnolo, portoghese, olandese, polacco e turco, purché l'iPhone possa riconoscere la lingua senza connessione a Internet.

GRATIS E {APPNAME} PLUS
Gratis: 3 nuove conversazioni a settimana, di qualsiasi durata, con lettura, ricerca, condivisione come testo e audio e 2 cartelle.
{APPNAME} Plus: conversazioni e cartelle illimitate, condivisione come PDF e sottotitoli, riassunto (dove l'iPhone lo consente). {PREIS_MONAT} al mese o {PREIS_JAHR} all'anno con 7 giorni di prova gratuita.

Il pagamento viene addebitato sul Suo ID Apple. L'abbonamento si rinnova automaticamente se non viene disdetto almeno 24 ore prima della fine del periodo in corso. Può disdirlo in qualsiasi momento nelle impostazioni del Suo ID Apple, anche durante i giorni gratuiti.

PRIMA CHIEDA
Registri una conversazione solo se tutte le persone presenti sono d'accordo. {APPNAME} glielo ricorda.

Privacy: https://nielspiter.github.io/Neue-App/wortlaut/privacy.html
Condizioni d'uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

---

## Portugiesisch (pt-PT)

### Untertitel (29/30 Zeichen)

```text
Transcrição privada no iPhone
```

### Werbetext (136/170 Zeichen)

```text
Gravar uma conversa, ler em tempo real, pesquisar e partilhar mais tarde. A app não envia o áudio nem o texto: sem conta e sem servidor.
```

### Stichwörter (94/100 Zeichen, 96 Bytes)

```text
gravador,ditafone,reunião,aula,entrevista,ata,notas,legendas,srt,médico,offline,voz para texto
```

### Neu in dieser Version (165/4000 Zeichen, schlimmster Fall 186)

```text
Primeira versão de {APPNAME}: gravar conversas, transcrevê-las no iPhone, pesquisá-las e partilhá-las como texto, PDF, legendas ou áudio. A app não envia nada disso.
```

### Beschreibung (3689/4000 Zeichen, schlimmster Fall 3836)

```text
{APPNAME} grava conversas e transcreve-as diretamente no iPhone. A app não envia o áudio nem o texto: sem conta e sem servidor próprio.

Para consultas médicas, reuniões de pais, atendimentos em serviços públicos, reuniões com clientes, reuniões de equipa e aulas. Sempre que for preferível ouvir em vez de tomar notas.

GRAVAR E LER EM TEMPO REAL
• Tocar em «Gravar», confirmar o acordo de todos e começar. O texto surge enquanto a conversa decorre.
• Os momentos importantes ficam marcados com um toque. Pausa e retoma a qualquer momento.
• A gravação continua com o ecrã bloqueado.
• Depois de uma chamada, a gravação costuma continuar sozinha. Se for interrompida, {APPNAME} recupera na abertura seguinte o que ficou guardado; no fim podem faltar até 10 segundos.

REVER E ORGANIZAR
• Texto e áudio andam a par: o parágrafo em reprodução fica destacado e um toque na hora do parágrafo reproduz a partir desse ponto.
• Velocidade ajustável, avançar ou recuar 15 segundos.
• «Quem fala?»: os nomes são atribuídos à mão, para um parágrafo, para vários ou, com duas pessoas, alternadamente até ao fim.
• Um toque num parágrafo permite corrigir erros de reconhecimento.
• Conversas arrumadas em pastas.
• Importar gravações existentes e transcrevê-las no iPhone.
• Começar mais depressa com o widget ou um atalho.

ENCONTRAR
A pesquisa percorre todas as transcrições guardadas no iPhone e mostra cada resultado com a frase e o momento na conversa. Um toque leva exatamente a esse ponto.

PARTILHAR
Como texto, PDF, legendas (SRT) ou ficheiro de áudio (M4A), com ou sem oradores e marcas de tempo. Um ficheiro só sai do iPhone depois de um toque em «Partilhar».

RESUMO NO DISPOSITIVO
Nos iPhone compatíveis com Apple Intelligence e com iOS 26 ou posterior, {APPNAME} resume uma conversa com o modelo de linguagem da Apple no próprio dispositivo, com uma lista «A fazer». Nos restantes iPhone esta função não está disponível; aí, os momentos marcados ajudam a encontrar o essencial.

PRIVACIDADE
• A transcrição usa o reconhecimento de voz do iPhone no modo «apenas no dispositivo». Se um idioma não estiver disponível nesse modo, {APPNAME} grava apenas o áudio em vez de o enviar pela internet.
• Sem publicidade, sem ferramentas de análise. A ficha de dados na app mostra o que fica guardado.
• Só a cópia de segurança do próprio iPhone, por exemplo no iCloud, inclui também estes dados.
• Todas as conversas podem ser apagadas do iPhone a qualquer momento.

IDIOMAS
• App: português, alemão, inglês, francês, espanhol, italiano, neerlandês e polaco, com mudança de idioma na própria app.
• Reconhecimento: português, alemão (Alemanha, Áustria, Suíça), inglês (Reino Unido, EUA), francês, espanhol, italiano, neerlandês, polaco e turco, desde que o iPhone consiga reconhecer o idioma sem ligação à internet.

GRATUITO E {APPNAME} PLUS
Gratuito: 3 conversas novas por semana, de qualquer duração, com leitura, pesquisa, partilha como texto e áudio e 2 pastas.
{APPNAME} Plus: conversas e pastas ilimitadas, partilha como PDF e legendas, resumo (quando o iPhone o suporta). {PREIS_MONAT} por mês ou {PREIS_JAHR} por ano com 7 dias de teste grátis.

O pagamento é cobrado no ID Apple. A subscrição renova-se automaticamente, exceto se for cancelada pelo menos 24 horas antes do fim do período em curso. O cancelamento é possível a qualquer momento nas definições do ID Apple, também durante os dias grátis.

PERGUNTAR PRIMEIRO
Só se deve gravar uma conversa com o acordo de todas as pessoas presentes. {APPNAME} lembra este passo.

Privacidade: https://nielspiter.github.io/Neue-App/wortlaut/privacy.html
Termos de utilização: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

---

## Niederländisch (nl-NL)

### Untertitel (29/30 Zeichen)

```text
Privé transcriberen op iPhone
```

### Werbetext (128/170 Zeichen)

```text
Neem een gesprek op, lees direct mee, doorzoek en deel het later. De app verstuurt geluid noch tekst: geen account, geen server.
```

### Stichwörter (94/100 Zeichen, 94 Bytes)

```text
dictafoon,vergadering,college,interview,notulen,ondertitels,srt,arts,offline,spraak naar tekst
```

### Neu in dieser Version (176/4000 Zeichen, schlimmster Fall 197)

```text
De eerste versie van {APPNAME}: gesprekken opnemen, op uw iPhone laten uitschrijven, doorzoeken en delen als tekst, pdf, ondertitels of geluid. De app verstuurt daar niets van.
```

### Beschreibung (3645/4000 Zeichen, schlimmster Fall 3792)

```text
{APPNAME} neemt gesprekken op en schrijft ze uit, direct op uw iPhone. De app verstuurt geluid noch tekst: geen account, geen eigen server.

Voor afspraken bij de huisarts, oudergesprekken, afspraken bij instanties, klantafspraken, vergaderingen en colleges. Overal waar u liever luistert dan aantekeningen maakt.

OPNEMEN EN MEELEZEN
• Tik op 'Opnemen', bevestig dat iedereen akkoord is en begin. De tekst verschijnt al tijdens het gesprek.
• Markeer belangrijke momenten met een tik. Pauzeren en hervatten wanneer u wilt.
• De opname loopt door als het scherm is vergrendeld.
• Na een telefoontje gaat de opname meestal vanzelf verder. Breekt een opname af, dan herstelt {APPNAME} bij de volgende start wat bewaard is; aan het einde kan tot 10 seconden ontbreken.

TERUGLEZEN EN ORDENEN
• Tekst en geluid lopen gelijk op: de alinea die wordt afgespeeld, is gemarkeerd, en een tik op de tijd bij een alinea speelt vanaf dat punt af.
• Pas de afspeelsnelheid aan, spring 15 seconden vooruit of terug.
• 'Wie spreekt er?': u vult de namen zelf in, voor één alinea, voor meerdere of, bij twee personen, om de beurt tot het einde.
• Tik op een alinea om herkenningsfouten te corrigeren.
• Berg gesprekken op in mappen.
• Importeer bestaande opnamen en laat ze op uw iPhone uitschrijven.
• Sneller beginnen met de widget of een opdracht.

TERUGVINDEN
De zoekfunctie doorzoekt alle uitgeschreven gesprekken op uw iPhone en toont elke vondst met de zin en het tijdstip in het gesprek. Eén tik brengt u precies naar die plek.

DELEN
Als tekst, pdf, ondertitels (SRT) of geluidsbestand (M4A), met of zonder sprekers en tijdcodes. Een bestand verlaat uw iPhone alleen als u zelf op 'Deel' tikt.

SAMENVATTING OP HET APPARAAT
Op iPhones met Apple Intelligence en iOS 26 of nieuwer vat {APPNAME} een gesprek samen met het taalmodel van Apple op het apparaat zelf, met een lijst 'Te doen'. Op andere iPhones is deze functie niet beschikbaar; daar helpen uw gemarkeerde momenten.

PRIVACY
• Het uitschrijven gebeurt met de spraakherkenning van uw iPhone in de modus 'alleen op het apparaat'. Is een taal daarvoor niet beschikbaar, dan neemt {APPNAME} alleen het geluid op in plaats van het via internet te versturen.
• Geen advertenties, geen analysetools. Het gegevensblad in de app laat zien wat er wordt bewaard.
• Alleen uw eigen reservekopie van de iPhone, bijvoorbeeld in iCloud, bevat deze gegevens ook.
• U kunt alle gesprekken op elk moment van uw iPhone verwijderen.

TALEN
• App: Nederlands, Duits, Engels, Frans, Spaans, Italiaans, Portugees en Pools, te wisselen in de app.
• Herkenning: Nederlands, Duits (Duitsland, Oostenrijk, Zwitserland), Engels (VK, VS), Frans, Spaans, Italiaans, Portugees, Pools en Turks, mits uw iPhone de taal zonder internetverbinding kan herkennen.

GRATIS EN {APPNAME} PLUS
Gratis: 3 nieuwe gesprekken per week, van elke lengte, met teruglezen, zoeken, delen als tekst en geluid en 2 mappen.
{APPNAME} Plus: onbeperkt gesprekken en mappen, delen als pdf en ondertitels, samenvatting (waar uw iPhone die ondersteunt). {PREIS_MONAT} per maand of {PREIS_JAHR} per jaar met 7 dagen gratis proberen.

De betaling loopt via uw Apple ID. Het abonnement wordt automatisch verlengd, tenzij het minstens 24 uur voor het einde van de lopende periode wordt opgezegd. U kunt op elk moment opzeggen in de instellingen van uw Apple ID, ook tijdens de gratis dagen.

EERST VRAGEN
Neem een gesprek alleen op als alle deelnemers ermee instemmen. {APPNAME} herinnert u daaraan.

Privacy: https://nielspiter.github.io/Neue-App/wortlaut/privacy.html
Gebruiksvoorwaarden: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

---

## Polnisch (pl)

### Untertitel (29/30 Zeichen)

```text
Transkrypcja tylko na iPhonie
```

### Werbetext (156/170 Zeichen)

```text
Nagranie rozmowy jednym dotknięciem, tekst na bieżąco, a później wyszukiwanie i udostępnianie. Aplikacja nie wysyła dźwięku ani tekstu: bez konta i serwera.
```

### Stichwörter (94/100 Zeichen, 97 Bytes)

```text
dyktafon,nagrywanie,spotkanie,wykład,wywiad,protokół,notatki,napisy,srt,lekarz,offline,rozmowa
```

### Neu in dieser Version (172/4000 Zeichen, schlimmster Fall 193)

```text
Pierwsza wersja {APPNAME}: nagrywanie rozmów, transkrypcja na iPhonie, wyszukiwanie i udostępnianie jako tekst, PDF, napisy lub dźwięk. Aplikacja niczego z tego nie wysyła.
```

### Beschreibung (3764/4000 Zeichen, schlimmster Fall 3911)

```text
{APPNAME} nagrywa rozmowy i zapisuje je jako tekst bezpośrednio na iPhonie. Aplikacja nie wysyła ani dźwięku, ani tekstu: bez konta i bez własnego serwera.

Na wizyty u lekarza, wywiadówki, sprawy w urzędzie, spotkania z klientami, narady zespołu i wykłady. Wszędzie tam, gdzie lepiej słuchać, niż robić notatki.

NAGRYWANIE I TEKST NA BIEŻĄCO
• Wystarczy dotknąć „Nagrywaj” i potwierdzić zgodę wszystkich. Tekst pojawia się jeszcze w trakcie rozmowy.
• Ważne fragmenty można oznaczyć jednym dotknięciem. Pauza i wznowienie w dowolnej chwili.
• Nagrywanie trwa także przy zablokowanym ekranie.
• Po rozmowie telefonicznej nagrywanie zwykle samo rusza dalej. Jeśli nagranie się urwie, {APPNAME} przy następnym uruchomieniu odzyska to, co zapisano; na końcu może brakować do 10 sekund.

PRZEGLĄDANIE I PORZĄDKOWANIE
• Tekst i dźwięk idą w parze: odtwarzany akapit jest wyróżniony, a dotknięcie godziny przy akapicie uruchamia odtwarzanie od tego miejsca.
• Regulacja tempa, przeskok o 15 sekund do przodu lub do tyłu.
• „Kto mówi?”: imiona wpisuje się samodzielnie, dla jednego akapitu, dla kilku albo przy dwóch osobach na zmianę do końca.
• Dotknięcie akapitu pozwala poprawić błędy rozpoznawania.
• Rozmowy uporządkowane w folderach.
• Import istniejących nagrań i ich transkrypcja na iPhonie.
• Szybszy start dzięki widżetowi lub skrótowi.

WYSZUKIWANIE
Wyszukiwarka przegląda wszystkie transkrypcje na iPhonie i pokazuje każdy wynik ze zdaniem i momentem w rozmowie. Jedno dotknięcie prowadzi dokładnie do tego miejsca.

UDOSTĘPNIANIE
Jako tekst, PDF, napisy (SRT) lub plik dźwiękowy (M4A), z rozmówcami i znacznikami czasu lub bez nich. Plik opuszcza iPhone’a tylko po dotknięciu przycisku „Udostępnij”.

PODSUMOWANIE NA URZĄDZENIU
Na iPhone’ach obsługujących Apple Intelligence, z systemem iOS 26 lub nowszym, {APPNAME} podsumowuje rozmowę za pomocą modelu językowego Apple działającego na urządzeniu, z listą „Do zrobienia”. Na innych iPhone’ach ta funkcja jest niedostępna; tam pomagają oznaczone fragmenty.

PRYWATNOŚĆ
• Transkrypcja korzysta z rozpoznawania mowy iPhone’a w trybie „tylko na urządzeniu”. Jeśli dany język nie jest dostępny w tym trybie, {APPNAME} nagrywa wyłącznie dźwięk, zamiast wysyłać go przez internet.
• Bez reklam i bez narzędzi analitycznych. Karta danych w aplikacji pokazuje, co jest zapisywane.
• Tylko własna kopia zapasowa iPhone’a, np. w iCloud, zawiera też te dane.
• Wszystkie rozmowy można w każdej chwili usunąć z iPhone’a.

JĘZYKI
• Aplikacja: polski, niemiecki, angielski, francuski, hiszpański, włoski, portugalski i niderlandzki, z możliwością zmiany w aplikacji.
• Rozpoznawanie: polski, niemiecki (Niemcy, Austria, Szwajcaria), angielski (Wielka Brytania, USA), francuski, hiszpański, włoski, portugalski, niderlandzki i turecki, o ile iPhone potrafi rozpoznać dany język bez połączenia z internetem.

BEZPŁATNIE I {APPNAME} PLUS
Bezpłatnie: 3 nowe rozmowy tygodniowo, dowolnej długości, z odczytem, wyszukiwaniem, udostępnianiem jako tekst i dźwięk oraz 2 folderami.
{APPNAME} Plus: nieograniczona liczba rozmów i folderów, udostępnianie jako PDF i napisy, podsumowanie (jeśli iPhone je obsługuje). {PREIS_MONAT} miesięcznie lub {PREIS_JAHR} rocznie z 7-dniowym bezpłatnym okresem próbnym.

Płatność jest pobierana z konta Apple ID. Subskrypcja odnawia się automatycznie, jeśli nie zostanie anulowana co najmniej 24 godziny przed końcem bieżącego okresu. Anulować można w każdej chwili w ustawieniach Apple ID, również w trakcie bezpłatnych dni.

NAJPIERW ZAPYTAĆ
Rozmowę należy nagrywać tylko za zgodą wszystkich uczestników. {APPNAME} o tym przypomina.

Prywatność: https://nielspiter.github.io/Neue-App/wortlaut/privacy.html
Warunki korzystania: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

---

## App-Datenschutz (Apple, „App-Datenschutz“ in App Store Connect)

**Vorschlag: „Keine Daten erfasst“ (Data Not Collected).** Damit entfallen alle Fragen zu Datentypen, Zweck,
Verknüpfung und Tracking.

Begründung aus dem Code (Apple zählt nur Daten, die das Gerät verlassen und für uns oder Partner verfügbar sind):

1. **Ton, Abschriften, Sprecher-Namen, Markierungen, Ordner, Einstellungen** bleiben im Speicher der App auf dem iPhone
   (APP.md „Datenblatt“, Texte `data.stored.*`). Es gibt keinen Server, kein Konto und kein Proxy-Rezept
   (`proxy/src/recipes/` hat keine Datei `wortlaut.ts`).
2. **Spracherkennung** läuft mit `requiresOnDeviceRecognition = true` (`Recorder.swift`). Ist die Sprache nicht auf dem
   Gerät verfügbar, wird nur Ton aufgenommen, nichts an Apples Server geschickt.
3. **Zusammenfassung** über Apples `FoundationModels` auf dem Gerät (`Summary.swift`), kein fremder Dienst.
4. **Kein Netzwerk-Code** in `Apps/Wortlaut/Sources` (kein `URLSession`, keine Adressen außer den Rechts-Links).
   Der Kern legt zwar einen `AnalysisClient` an, ruft ihn aber nur aus `ScanFlow` auf, den Wortlaut nicht verwendet.
5. **Keine Analyse-, Absturz- oder Werbe-Werkzeuge**; `PrivacyInfo.xcprivacy`: `NSPrivacyTracking = false`,
   `NSPrivacyCollectedDataTypes` leer, `NSPrivacyTrackingDomains` leer. Nur Pflicht-Gründe für UserDefaults (CA92.1),
   Datei-Zeitstempel (C617.1) und freien Speicher (E174.1), alles lokal.
6. **Käufe** (Abo) wickelt Apple über StoreKit 2 ab; die App erhält keine Zahlungsdaten. Das gilt nicht als „erfasst“.
7. **Teilen** geschieht nur, wenn die Person selbst auf „Teilen“ tippt, über das System-Teilen-Blatt an ein Ziel ihrer
   Wahl. Das ist keine Erfassung durch den Entwickler.
8. Apples eigene Absturzberichte (wenn die Person sie in iOS erlaubt) zählen nach Apple nicht.

Muss geändert werden, sobald irgendein Netzwerk-Dienst, ein Absturz- oder Analyse-Werkzeug oder ein Proxy-Rezept
dazukommt. Die Datenschutzseite (`docs/wortlaut/privacy.html`) muss dazu passen.

## Pflicht-Adressen und weitere Angaben

| Feld in App Store Connect | Wert | Quelle / Stand |
| --- | --- | --- |
| Datenschutzrichtlinie (URL) | https://nielspiter.github.io/Neue-App/wortlaut/privacy.html | `Recipe.swift` `LegalLinks.privacy`; Seite `docs/wortlaut/privacy.html` |
| Support-URL | https://nielspiter.github.io/Neue-App/wortlaut/support.html | `Recipe.swift` `LegalLinks.support`; Seite `docs/wortlaut/support.html` |
| Marketing-URL | leer lassen (freiwillig) | – |
| Nutzungsbedingungen (EULA) | Apple-Standard: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/ | `LegalLinks.appleStandardTerms` (Kern); steht auch am Ende jeder Beschreibung |
| Kategorie | Vorschlag: primär **Produktivität**, sekundär **Dienstprogramme** (oder Wirtschaft) | Vorschlag |
| Altersfreigabe | Vorschlag: **4+** (in allen Fragen „Nein/Keine“: keine Gewalt, keine Inhalte für Erwachsene, kein offenes Internet, keine Chats mit anderen, keine Glücksspiele) | Vorschlag; `minimumAge: nil` in `Recipe.swift` |
| Mindest-iOS | iOS 17.0 (Zusammenfassung erst ab iOS 26 mit Apple Intelligence) | `project.yml` `deploymentTarget` |
| Urheberrecht | `2026 {Name des Inhabers}` | offen |

**Offen vor dem Einreichen:** Auf `privacy.html` und `support.html` fehlen laut APP.md noch Name, Anschrift und E-Mail
des Anbieters (in der EU Pflicht). Beide Seiten müssen unter den Adressen oben erreichbar sein. App-Name nach der
Markenprüfung in `{APPNAME}` einsetzen; bei mehr als 9 Zeichen Länge einmal neu zählen (die Tabelle oben zeigt den
schlimmsten Fall mit 30 Zeichen, alle Felder bleiben darunter).
