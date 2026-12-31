# Store-Texte · Lucevia (früher Bibel & Glaube)

Stand 31.12.2026 (Widget, Vers als Bild, langes Drücken und Testwoche nur im Jahresabo angeglichen) · Entwurf, noch nicht in App Store Connect eingetragen · Zweig `claude/bibel-leitbild`

**Quellen:** `marke/README.md` (Name Lucevia in allen Sprachen, Untertitel je Sprache), `APP.md`, `SOLL.md`, `LIZENZ.md`, `UEBERGABE.md`, `werkzeuge/texte.py` (App-Namen `NAMEN`, Bildschirmtexte) und
`werkzeuge/sprachen/*.json`, `Sources/Recipe.swift` (Abos 24,99 €/Jahr, 3,99 €/Monat, 7 Tage Test nur im Jahresabo), `Sources/Models.swift`
(`FreeLimits`: 5 Notizen, 1 Plan gleichzeitig), `Sources/Plans.swift` (11 Pläne, 5 bis 365 Tage), `Sources/Bible.swift`
(8 Übersetzungen, Voreinstellung je Sprache; NL: Statenvertaling 1888, PL: Biblia Gdańska 1881), `Sources/Views/` (Gebetsliste gratis 1 Eintrag,
Notizen-Ausgabe nur mit Plus, Suche, Erinnerung, Aufholen/Verschieben, Teilen nur über das Teilen-Menü). Regeln:
`docs/EINREICHEN.md` und `docs/MESSLATTE.md` (Nr. 39: keine erfundenen Angaben) auf `claude/project-thread-cznay1`.

**Zählweise:** mit Python nachgezählt (Erzeuger im Bau-Chat, Ergebnis unten hinter jedem Text). Name, Untertitel, Werbetext,
Beschreibung, „Neu in dieser Version“ und Bildschirmfoto-Überschriften in Zeichen (`len()` über Unicode-Zeichen, wie App Store
Connect zählt); Schlüsselwörter in UTF-8-Bytes (`len(s.encode("utf-8"))`, Umlaute und Akzente zählen doppelt). Grenzen: Name 30,
Untertitel 30, Werbetext 170, Beschreibung 4000, Neu 4000, Schlüsselwörter 100 Bytes, Bildschirmfoto-Überschrift 40 (eigene Vorgabe).
Schlüsselwörter: kommagetrennt ohne Leerzeichen, kein Wort aus Name oder Untertitel derselben Sprache (geprüft).

**Ehrlichkeit:** keine Superlative, keine fremden Markennamen, keine Aussage „geprüft“; Daten genau benannt (Notizen,
Markierungen, Lesezeichen, Gebete, Pläne nur auf diesem iPhone, kein Konto, keine Übertragung an uns, Teilen nur durch den
Nutzer). NL und PL sagen offen, dass die voreingestellten Texte (Statenvertaling 1888, Biblia Gdańska 1881) alt sind und in historischer Sprache stehen. PT nennt die alte Sprache der Almeida 1911 (Umbau 22.12.: ersetzt die maschinell übersetzte Bíblia Portuguesa Mundial).
EN und PL nennen keinen Euro-Preis (Pfund bzw. Złoty setzt Apple je Land).


---


## App-Datenschutz in App Store Connect („App Privacy“) – Stand 16.12.2026

Antwort auf „Erfassen Sie oder Drittanbieter Daten von dieser App?“: **Nein – „Keine Daten erfasst“ (Data Not Collected).**
Begründung, im Code geprüft:
- Kein Netzwerkzugriff in `Sources/` (kein `URLSession`, kein Proxy, keine KI, keine Analyse- oder Werbe-Bausteine).
- Notizen, Markierungen, Lesezeichen, Pläne, Gebete: SwiftData nur auf dem Gerät; Einstellungen in UserDefaults (Grund im
  `Resources/PrivacyInfo.xcprivacy`: CA92.1 eigene App-Daten, 1C8F.1 gemeinsamer Speicher mit dem Widget, C617.1 Datum eigener Dateien). `NSPrivacyTracking` = false, `NSPrivacyCollectedDataTypes` leer.
- Käufe laufen über StoreKit/Apple; Apple zählt das nicht als Datenerfassung durch die App.
- Teilen eines Verses oder der Notizen nur über das Teilen-Menü von iOS, ausgelöst vom Nutzer (keine Übertragung an uns).
- Erinnerungen: lokale Mitteilungen auf dem Gerät.
Datenschutz-URL: https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html (Deutsch) und …/privacy-en.html (Englisch, für alle übrigen Länder;
Links gegenseitig). Alterseinstufung: 4+ (keine anstößigen Inhalte, keine offenen Nutzerinhalte für andere).

## DE · Deutsch (Deutschland, Österreich, Schweiz)

**App-Name** (26/30 Zeichen)

Lucevia: Bibel & Lesepläne

**Untertitel** (27/30 Zeichen)

Bibel lesen, still & privat

**Werbetext** (141/170 Zeichen)

Jeden Tag ein Stück Bibel: Tagesvers, Leseplan mit Erinnerung, Markierungen und Notizen. Ohne Konto, ohne Werbung, auch ohne Internet lesbar.

**Beschreibung** (3326/4000 Zeichen)

```text
Lucevia hilft dir, jeden Tag ein Stück in der Bibel zu lesen. In Ruhe und in deinem Tempo.

HEUTE
Beim Öffnen siehst du den Tagesvers und deinen heutigen Plan-Tag. Hake jedes Kapitel ab, sobald du es gelesen hast. Ist der Tag geschafft, kannst du einen Gedanken als Notiz festhalten, wenn du magst.

LESEN
• Die ganze Bibel mit allen 66 Büchern, auch ohne Internet
• Auf Deutsch die Lutherbibel 1912 (gemeinfrei, in der alten Schreibweise)
• Außerdem wählbar: Berean Standard Bible (Englisch), Louis Segond 1910 (Französisch), Reina-Valera 1909 (Spanisch), Riveduta 1927 (Italienisch), Almeida Revista e Corrigida 1911 (Portugiesisch), Statenvertaling 1888 (Niederländisch) und Biblia Gdańska 1881 (Polnisch)
• Stelle schnell wählen: Buch und Kapitel antippen oder zum Beispiel „Joh 3,16“ eingeben
• Schriftgröße einstellen, hell oder dunkel lesen
• Suche im ganzen Bibeltext
• Kapitel vorlesen lassen, mit der Stimme deines iPhones
• Einen Vers in allen acht Übersetzungen vergleichen
• Widget „Vers des Tages“ für Home- und Sperrbildschirm, auch ohne Internet

VERSE FESTHALTEN
Halte einen Vers lange gedrückt: in fünf Farben markieren, Lesezeichen setzen, eine Notiz schreiben, kopieren oder teilen, auch als Bild. Unter „Ich“ findest du Markierungen und Notizen wieder, nach Buch geordnet und durchsuchbar.

LESEPLÄNE
11 Pläne von 5 Tagen bis zu einem Jahr, zum Beispiel „Erste Schritte“, „Trost in 7 Tagen“, „Psalmen in 30 Tagen“, „Die Evangelien in 40 Tagen“, „Das Neue Testament in 90 Tagen“ und „Die Bibel in einem Jahr“. Auf Wunsch erinnert dich die App täglich zur Uhrzeit deiner Wahl. Einen Tag verpasst? Setze den Plan ab heute fort oder lies die offenen Tage nach.

ENTDECKEN UND BETEN
Verse zu Themen wie Trost, Angst, Hoffnung, Frieden, Dank und Liebe. Dazu eine Gebetsliste: Schreib deine Anliegen auf und vermerke, wenn eines erhört wurde.

DEINE EINTRÄGE
Du brauchst kein Konto. Notizen, Markierungen, Lesezeichen, Gebete und Pläne werden nur auf diesem iPhone gespeichert und nicht an uns übertragen. Ein Vers oder deine Notizen verlassen das iPhone nur, wenn du sie selbst über „Teilen“ weitergibst.

GRATIS, OHNE ZEITGRENZE
Die ganze Bibel lesen, Vorlesen, Übersetzungen vergleichen, Suche, Tagesvers, Widget, Markieren, Lesezeichen, tägliche Erinnerung, ein Leseplan zur Zeit, bis zu 5 Notizen und ein Gebetsanliegen.

LUCEVIA PLUS
• Mehrere Lesepläne gleichzeitig
• Notizen ohne Grenze
• Gebetsliste ohne Grenze
• Alle Notizen gesammelt als Text teilen oder sichern

Plus gibt es als Abo für 24,99 € im Jahr oder 3,99 € im Monat. Das Jahresabo kannst du als neuer Abonnent 7 Tage kostenlos testen. Die Zahlung wird bei Bestätigung des Kaufs über deinen Apple-Account abgerechnet. Das Abo verlängert sich automatisch, wenn du es nicht mindestens 24 Stunden vor Ende des laufenden Zeitraums kündigst. Kündigst du während des Tests nicht, beginnt danach das bezahlte Abo. Verwalten und kündigen kannst du es in den Einstellungen deines Apple-Accounts.

GUT ZU WISSEN
Die Bibeltexte sind vollständige, gemeinfreie Ausgaben; Druckfehler der Vorlage sind möglich. Die Lesepläne und Themen sind schlichte Zusammenstellungen ohne eigene Auslegung.

Datenschutz: https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html
Nutzungsbedingungen: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

**Schlüsselwörter** (98/100 Bytes)

`Tagesvers,Andacht,Gebet,Psalmen,Evangelium,Trost,Jesus,Gott,christlich,Kirche,Vers,Notizen,offline`

**Neu in dieser Version** (159/4000 Zeichen)

Die erste Fassung von Lucevia: die ganze Bibel, Tagesvers, 11 Lesepläne mit Erinnerung, Markierungen, Notizen und Gebetsliste. Schreib uns gern, was dir fehlt.

**Bildschirmfoto-Überschriften**

1. Heute: Tagesvers und Plan auf einen Blick (34/40 Zeichen)
2. Lesen: In Ruhe lesen, auch ohne Internet (33/40 Zeichen)
3. Stelle wählen: Buch und Kapitel schnell gewählt (32/40 Zeichen)
4. Pläne: 11 Lesepläne, 5 Tage bis 1 Jahr (31/40 Zeichen)
5. Tag geschafft: Tag geschafft, in deinem Tempo (30/40 Zeichen)


---

## EN · English (UK, Ireland)

**App-Name** (28/30 Zeichen)

Lucevia: Bible Reading Plans

**Untertitel** (28/30 Zeichen)

Quiet, private Bible reading

**Werbetext** (141/170 Zeichen)

A little Bible every day: verse of the day, reading plans with reminders, highlights and notes. No account, no ads, and you can read offline.

**Beschreibung** (3161/4000 Zeichen)

```text
Lucevia helps you read a little of the Bible every day. Quietly, at your own pace.

TODAY
When you open the app, you see the verse of the day and today's reading in your plan. Tick off each chapter once you've read it. When the day is done, you can keep a thought as a note, if you like.

READ
• The whole Bible, all 66 books, even without internet
• In English: the Berean Standard Bible (public domain)
• Also available: Lutherbibel 1912 (German), Louis Segond 1910 (French), Reina-Valera 1909 (Spanish), Riveduta 1927 (Italian), Almeida Revista e Corrigida 1911 (Portuguese), Statenvertaling 1888 (Dutch) and Biblia Gdańska 1881 (Polish)
• Find a passage quickly: tap the book and chapter, or type something like "John 3:16"
• Adjust the text size, read in light or dark mode
• Search the whole Bible text
• Have a chapter read aloud in your iPhone's voice
• Compare a verse in all eight translations
• Verse of the day widget for your Home and Lock Screen, even offline

KEEP VERSES
Touch and hold a verse to highlight it in one of five colours, add a bookmark, write a note, copy it or share it, also as an image. Under "Me" you'll find your highlights and notes again, sorted by book and searchable.

READING PLANS
11 plans from 5 days to a year, for example "First steps", "Comfort in 7 days", "Psalms in 30 days", "The Gospels in 40 days", "The New Testament in 90 days" and "The Bible in one year". If you want, the app reminds you every day at a time you choose. Missed a day? Continue the plan from today, or catch up on the days you missed.

DISCOVER AND PRAY
Verses on topics such as comfort, fear, hope, peace, thanks and love. And a prayer list: write down your requests and mark when one has been answered.

YOUR ENTRIES
You don't need an account. Notes, highlights, bookmarks, prayers and plans are stored only on this iPhone and are not sent to us. A verse or your notes only leave your iPhone when you share them yourself.

FREE, WITH NO TIME LIMIT
Read the whole Bible, listen, compare translations, search, verse of the day, widget, highlights, bookmarks, daily reminder, one reading plan at a time, up to 5 notes and one prayer request.

LUCEVIA PLUS
• Several reading plans at the same time
• Unlimited notes
• Unlimited prayer list
• Share or save all your notes together as text

Plus is a yearly or monthly subscription. The yearly one starts with a 7-day free trial for new subscribers. The price in your currency is shown in the app and in the App Store before you confirm. Payment is charged to your Apple Account when you confirm the purchase. The subscription renews automatically unless you cancel it at least 24 hours before the end of the current period. If you don't cancel during the trial, the paid subscription starts afterwards. You can manage and cancel it in your Apple Account settings.

GOOD TO KNOW
The Bible texts are complete public domain editions; printing errors in the source may remain. The reading plans and topics are simple selections without commentary.

Privacy: https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html
Terms of use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

**Schlüsselwörter** (92/100 Bytes)

`devotional,prayer,psalms,gospel,scripture,jesus,god,christian,church,verse,BSB,offline,notes`

**Neu in dieser Version** (171/4000 Zeichen)

The first version of Lucevia: the whole Bible, verse of the day, 11 reading plans with reminders, highlights, notes and a prayer list. Tell us what you'd like to see next.

**Bildschirmfoto-Überschriften**

1. Heute: Verse of the day and your plan (30/40 Zeichen)
2. Lesen: Read quietly, even offline (26/40 Zeichen)
3. Stelle wählen: Any book and chapter in moments (31/40 Zeichen)
4. Pläne: 11 plans, from 5 days to a year (31/40 Zeichen)
5. Tag geschafft: Day done, at your own pace (26/40 Zeichen)


---

## FR · Français (France)

**App-Name** (26/30 Zeichen)

Lucevia : plans de lecture

**Untertitel** (27/30 Zeichen)

Lire la Bible en toute paix

**Werbetext** (154/170 Zeichen)

Un peu de Bible chaque jour : verset du jour, plan de lecture avec rappel, surlignages et notes. Sans compte, sans publicité, lisible même hors connexion.

**Beschreibung** (3410/4000 Zeichen)

```text
Lucevia t'aide à lire un peu de la Bible chaque jour. Au calme, à ton rythme.

AUJOURD'HUI
À l'ouverture, tu vois le verset du jour et la lecture du jour de ton plan. Coche chaque chapitre une fois lu. Quand la journée est terminée, tu peux garder une pensée sous forme de note, si tu le souhaites.

LIRE
• Toute la Bible, les 66 livres, même sans Internet
• En français : la Bible Louis Segond 1910 (domaine public)
• Également disponibles : Berean Standard Bible (anglais), Lutherbibel 1912 (allemand), Reina-Valera 1909 (espagnol), Riveduta 1927 (italien), Almeida Revista e Corrigida 1911 (portugais), Statenvertaling 1888 (néerlandais) et Biblia Gdańska 1881 (polonais)
• Trouver un passage rapidement : touche le livre et le chapitre, ou tape par exemple « Jean 3:16 »
• Taille du texte réglable, lecture en mode clair ou sombre
• Recherche dans tout le texte biblique
• Écouter un chapitre, lu par la voix de ton iPhone
• Comparer un verset dans les huit traductions
• Widget « Verset du jour » pour l'écran d'accueil et l'écran verrouillé, même sans Internet

GARDER UN VERSET
Appuie longuement sur un verset : surligne-le en cinq couleurs, ajoute un signet, écris une note, copie-le ou partage-le, aussi en image. Dans « Moi », tu retrouves tes surlignages et tes notes, classés par livre, avec une recherche.

PLANS DE LECTURE
11 plans de 5 jours à un an, par exemple « Premiers pas », « Réconfort en 7 jours », « Les Psaumes en 30 jours », « Les Évangiles en 40 jours », « Le Nouveau Testament en 90 jours » et « La Bible en un an ». Si tu veux, l'app te le rappelle chaque jour à l'heure de ton choix. Un jour manqué ? Reprends le plan aujourd'hui ou rattrape les jours en retard.

DÉCOUVRIR ET PRIER
Des versets sur des thèmes comme le réconfort, la peur, l'espérance, la paix, la gratitude et l'amour. Et une liste de prière : note tes intentions et indique quand l'une d'elles a été exaucée.

TES ENTRÉES
Pas besoin de compte. Tes notes, surlignages, signets, prières et plans sont enregistrés uniquement sur cet iPhone et ne nous sont pas transmis. Un verset ou tes notes ne quittent l'iPhone que si tu les partages toi-même.

GRATUIT, SANS LIMITE DE DURÉE
Lire toute la Bible, écoute, comparaison des traductions, recherche, verset du jour, widget, surlignage, signets, rappel quotidien, un plan de lecture à la fois, jusqu'à 5 notes et une intention de prière.

LUCEVIA PLUS
• Plusieurs plans de lecture en même temps
• Notes sans limite
• Liste de prière sans limite
• Partager ou sauvegarder toutes tes notes en un seul texte

Plus est un abonnement à 24,99 € par an ou 3,99 € par mois. L'abonnement annuel commence par 7 jours d'essai gratuit pour les nouveaux abonnés. Le paiement est débité sur ton compte Apple à la confirmation de l'achat. L'abonnement se renouvelle automatiquement, sauf si tu le résilies au moins 24 heures avant la fin de la période en cours. Si tu ne résilies pas pendant l'essai, l'abonnement payant commence ensuite. Tu peux le gérer et le résilier dans les réglages de ton compte Apple.

BON À SAVOIR
Les textes bibliques sont des éditions complètes du domaine public ; des coquilles de l'original peuvent subsister. Les plans et les thèmes sont de simples sélections, sans commentaire.

Confidentialité : https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html
Conditions d'utilisation : https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

**Schlüsselwörter** (95/100 Bytes)

`verset,prière,psaumes,évangile,Segond,Jésus,Dieu,chrétien,église,méditation,notes,offline`

**Neu in dieser Version** (163/4000 Zeichen)

La première version de Lucevia : toute la Bible, verset du jour, 11 plans de lecture avec rappel, surlignages, notes et liste de prière. Dis-nous ce qui te manque.

**Bildschirmfoto-Überschriften**

1. Heute: Verset du jour et plan en un coup d'œil (39/40 Zeichen)
2. Lesen: Lire au calme, même hors connexion (34/40 Zeichen)
3. Stelle wählen: Livre et chapitre choisis en un instant (39/40 Zeichen)
4. Pläne: 11 plans, de 5 jours à un an (28/40 Zeichen)
5. Tag geschafft: Journée terminée, à ton rythme (30/40 Zeichen)


---

## ES · Español (España)

**App-Name** (26/30 Zeichen)

Lucevia: planes de lectura

**Untertitel** (24/30 Zeichen)

Leer la Biblia con calma

**Werbetext** (149/170 Zeichen)

Un poco de Biblia cada día: versículo del día, plan de lectura con recordatorio, subrayados y notas. Sin cuenta, sin anuncios y también sin conexión.

**Beschreibung** (3216/4000 Zeichen)

```text
Lucevia te ayuda a leer un poco de la Biblia cada día. Con calma y a tu ritmo.

HOY
Al abrir la app ves el versículo del día y la lectura de hoy de tu plan. Marca cada capítulo cuando lo hayas leído. Al terminar el día, puedes guardar un pensamiento como nota, si quieres.

LEER
• Toda la Biblia, los 66 libros, también sin internet
• En español: Reina-Valera 1909 (dominio público)
• También disponibles: Berean Standard Bible (inglés), Lutherbibel 1912 (alemán), Louis Segond 1910 (francés), Riveduta 1927 (italiano), Almeida Revista e Corrigida 1911 (portugués), Statenvertaling 1888 (neerlandés) y Biblia Gdańska 1881 (polaco)
• Encuentra un pasaje con rapidez: toca el libro y el capítulo o escribe, por ejemplo, «Juan 3:16»
• Ajusta el tamaño de letra y lee en modo claro u oscuro
• Búsqueda en todo el texto bíblico
• Escucha un capítulo leído por la voz de tu iPhone
• Compara un versículo en las ocho traducciones
• Widget «Versículo del día» para la pantalla de inicio y de bloqueo, también sin internet

GUARDAR VERSÍCULOS
Mantén pulsado un versículo para subrayarlo en cinco colores, añadir un marcador, escribir una nota, copiarlo o compartirlo, también como imagen. En «Yo» encuentras tus subrayados y notas, ordenados por libro y con buscador.

PLANES DE LECTURA
11 planes de 5 días a un año, por ejemplo «Primeros pasos», «Consuelo en 7 días», «Salmos en 30 días», «Los Evangelios en 40 días», «El Nuevo Testamento en 90 días» y «La Biblia en un año». Si quieres, la app te lo recuerda cada día a la hora que elijas. ¿Te saltaste un día? Continúa el plan desde hoy o ponte al día con los días pendientes.

DESCUBRIR Y ORAR
Versículos sobre temas como consuelo, miedo, esperanza, paz, gratitud y amor. Y una lista de oración: apunta tus peticiones y marca cuándo una ha sido respondida.

TUS ENTRADAS
No necesitas cuenta. Tus notas, subrayados, marcadores, oraciones y planes se guardan solo en este iPhone y no se nos envían. Un versículo o tus notas solo salen del iPhone si tú mismo los compartes.

GRATIS, SIN LÍMITE DE TIEMPO
Leer toda la Biblia, escucharla, comparar traducciones, búsqueda, versículo del día, widget, subrayar, marcadores, recordatorio diario, un plan de lectura a la vez, hasta 5 notas y una petición de oración.

LUCEVIA PLUS
• Varios planes de lectura a la vez
• Notas sin límite
• Lista de oración sin límite
• Compartir o guardar todas tus notas juntas como texto

Plus es una suscripción de 24,99 € al año o 3,99 € al mes. La suscripción anual empieza con 7 días de prueba gratis para nuevos suscriptores. El pago se carga en tu cuenta de Apple al confirmar la compra. La suscripción se renueva automáticamente salvo que la canceles al menos 24 horas antes de que termine el periodo actual. Si no cancelas durante la prueba, después empieza la suscripción de pago. Puedes gestionarla y cancelarla en los ajustes de tu cuenta de Apple.

BUENO SABER
Los textos bíblicos son ediciones completas de dominio público; pueden quedar erratas del original. Los planes y temas son selecciones sencillas, sin comentarios.

Privacidad: https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html
Condiciones de uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

**Schlüsselwörter** (98/100 Bytes)

`versículo,oración,salmos,evangelio,Valera,Jesús,Dios,cristiano,iglesia,devocional,notas,offline`

**Neu in dieser Version** (172/4000 Zeichen)

La primera versión de Lucevia: toda la Biblia, versículo del día, 11 planes de lectura con recordatorio, subrayados, notas y lista de oración. Cuéntanos qué echas de menos.

**Bildschirmfoto-Überschriften**

1. Heute: Tu versículo y tu plan de un vistazo (36/40 Zeichen)
2. Lesen: Lee con calma, también sin conexión (35/40 Zeichen)
3. Stelle wählen: Libro y capítulo en un momento (30/40 Zeichen)
4. Pläne: 11 planes, de 5 días a un año (29/40 Zeichen)
5. Tag geschafft: Día completado, a tu ritmo (26/40 Zeichen)


---

## IT · Italiano (Italia)

**App-Name** (25/30 Zeichen)

Lucevia: piani di lettura

**Untertitel** (25/30 Zeichen)

Leggere la Bibbia in pace

**Werbetext** (154/170 Zeichen)

Un po' di Bibbia ogni giorno: versetto del giorno, piano di lettura con promemoria, evidenziazioni e note. Senza account, senza pubblicità, anche offline.

**Beschreibung** (3301/4000 Zeichen)

```text
Lucevia ti aiuta a leggere un po' di Bibbia ogni giorno. Con calma, con i tuoi tempi.

OGGI
Quando apri l'app vedi il versetto del giorno e la lettura di oggi del tuo piano. Spunta ogni capitolo appena l'hai letto. A giornata conclusa puoi fissare un pensiero come nota, se ti va.

LEGGERE
• Tutta la Bibbia, tutti i 66 libri, anche senza internet
• In italiano: la Riveduta 1927 di Giovanni Luzzi (pubblico dominio)
• Disponibili anche: Berean Standard Bible (inglese), Lutherbibel 1912 (tedesco), Louis Segond 1910 (francese), Reina-Valera 1909 (spagnolo), Almeida Revista e Corrigida 1911 (portoghese), Statenvertaling 1888 (olandese) e Biblia Gdańska 1881 (polacco)
• Trova un passo in fretta: tocca libro e capitolo oppure scrivi per esempio «Gv 3:16»
• Dimensione del testo regolabile, lettura in modalità chiara o scura
• Ricerca in tutto il testo biblico
• Ascolta un capitolo letto dalla voce del tuo iPhone
• Confronta un versetto in tutte e otto le traduzioni
• Widget «Versetto del giorno» per la schermata Home e di blocco, anche senza internet

CONSERVARE I VERSETTI
Tieni premuto un versetto per evidenziarlo in cinque colori, aggiungere un segnalibro, scrivere una nota, copiarlo o condividerlo, anche come immagine. In «Io» ritrovi evidenziazioni e note, ordinate per libro e con la ricerca.

PIANI DI LETTURA
11 piani da 5 giorni a un anno, per esempio «Primi passi», «Conforto in 7 giorni», «Salmi in 30 giorni», «I Vangeli in 40 giorni», «Il Nuovo Testamento in 90 giorni» e «La Bibbia in un anno». Se vuoi, l'app te lo ricorda ogni giorno all'ora che scegli. Hai saltato un giorno? Riprendi il piano da oggi oppure recupera i giorni rimasti indietro.

SCOPRIRE E PREGARE
Versetti su temi come conforto, paura, speranza, pace, gratitudine e amore. E una lista di preghiera: annota le tue intenzioni e segna quando una è stata esaudita.

LE TUE VOCI
Non serve un account. Note, evidenziazioni, segnalibri, preghiere e piani sono salvati solo su questo iPhone e non vengono inviati a noi. Un versetto o le tue note lasciano l'iPhone solo se li condividi tu.

GRATIS, SENZA SCADENZA
Leggere tutta la Bibbia, ascolto, confronto delle traduzioni, ricerca, versetto del giorno, widget, evidenziare, segnalibri, promemoria quotidiano, un piano di lettura alla volta, fino a 5 note e un'intenzione di preghiera.

LUCEVIA PLUS
• Più piani di lettura contemporaneamente
• Note senza limiti
• Lista di preghiera senza limiti
• Condividere o salvare tutte le note insieme come testo

Plus è un abbonamento da 24,99 € all'anno o 3,99 € al mese. L'abbonamento annuale inizia con 7 giorni di prova gratuita per i nuovi abbonati. Il pagamento viene addebitato sul tuo account Apple alla conferma dell'acquisto. L'abbonamento si rinnova automaticamente, a meno che tu non lo disdica almeno 24 ore prima della fine del periodo in corso. Se non disdici durante la prova, dopo inizia l'abbonamento a pagamento. Puoi gestirlo e disdirlo nelle impostazioni del tuo account Apple.

DA SAPERE
I testi biblici sono edizioni complete di pubblico dominio; possono restare refusi dell'originale. I piani e i temi sono semplici raccolte, senza commento.

Privacy: https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html
Condizioni d'uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

**Schlüsselwörter** (99/100 Bytes)

`versetto,preghiera,salmi,vangelo,Riveduta,Luzzi,Gesù,Dio,cristiano,chiesa,devozionale,note,offline`

**Neu in dieser Version** (167/4000 Zeichen)

La prima versione di Lucevia: tutta la Bibbia, versetto del giorno, 11 piani di lettura con promemoria, evidenziazioni, note e lista di preghiera. Dicci cosa ti manca.

**Bildschirmfoto-Überschriften**

1. Heute: Il versetto e il piano di oggi (30/40 Zeichen)
2. Lesen: Leggi con calma, anche offline (30/40 Zeichen)
3. Stelle wählen: Libro e capitolo in un attimo (29/40 Zeichen)
4. Pläne: 11 piani, da 5 giorni a un anno (31/40 Zeichen)
5. Tag geschafft: Giornata fatta, con i tuoi tempi (32/40 Zeichen)


---

## PT · Português (Portugal)

**App-Name** (26/30 Zeichen)

Lucevia: planos de leitura

**Untertitel** (22/30 Zeichen)

Ler a Bíblia com calma

**Werbetext** (148/170 Zeichen)

Um pouco da Bíblia todos os dias: versículo do dia, plano de leitura com lembrete, destaques e notas. Sem conta, sem anúncios e também sem internet.

**Beschreibung** (3253/4000 Zeichen)

```text
A app Lucevia ajuda-te a ler um pouco da Bíblia todos os dias. Com calma, ao teu ritmo.

HOJE
Ao abrir a app, vês o versículo do dia e a leitura de hoje do teu plano. Marca cada capítulo quando o tiveres lido. No fim do dia, podes guardar um pensamento como nota, se quiseres.

LER
• A Bíblia inteira, os 66 livros, também sem internet
• Em português: a Almeida Revista e Corrigida 1911 (domínio público). Atenção: está em linguagem antiga, com a ortografia da época
• Também disponíveis: Berean Standard Bible (inglês), Lutherbibel 1912 (alemão), Louis Segond 1910 (francês), Reina-Valera 1909 (espanhol), Riveduta 1927 (italiano), Statenvertaling 1888 (neerlandês) e Biblia Gdańska 1881 (polaco)
• Encontra uma passagem depressa: toca no livro e no capítulo ou escreve, por exemplo, «João 3:16»
• Ajusta o tamanho do texto e lê em modo claro ou escuro
• Pesquisa em todo o texto bíblico
• Ouve um capítulo lido pela voz do teu iPhone
• Compara um versículo nas oito traduções
• Widget «Versículo do dia» para o ecrã principal e o ecrã bloqueado, também sem internet

GUARDAR VERSÍCULOS
Mantém o dedo num versículo para o destacar em cinco cores, pôr um marcador, escrever uma nota, copiá-lo ou partilhá-lo, também como imagem. Em «Eu» encontras os teus destaques e notas, organizados por livro e com pesquisa.

PLANOS DE LEITURA
11 planos de 5 dias a um ano, por exemplo «Primeiros passos», «Consolo em 7 dias», «Salmos em 30 dias», «Os Evangelhos em 40 dias», «O Novo Testamento em 90 dias» e «A Bíblia num ano». Se quiseres, a app lembra-te todos os dias à hora que escolheres. Falhaste um dia? Continua o plano a partir de hoje ou põe em dia as leituras em atraso.

DESCOBRIR E ORAR
Versículos sobre temas como consolo, medo, esperança, paz, gratidão e amor. E uma lista de oração: escreve os teus pedidos e marca quando um foi atendido.

AS TUAS ENTRADAS
Não precisas de conta. As tuas notas, destaques, marcadores, orações e planos ficam guardados só neste iPhone e não nos são enviados. Um versículo ou as tuas notas só saem do iPhone se fores tu a partilhá-los.

GRÁTIS, SEM LIMITE DE TEMPO
Ler a Bíblia inteira, ouvir, comparar traduções, pesquisa, versículo do dia, widget, destacar, marcadores, lembrete diário, um plano de leitura de cada vez, até 5 notas e um pedido de oração.

LUCEVIA PLUS
• Vários planos de leitura ao mesmo tempo
• Notas sem limite
• Lista de oração sem limite
• Partilhar ou guardar todas as notas juntas como texto

O Plus é uma subscrição de 24,99 € por ano ou 3,99 € por mês. A subscrição anual começa com 7 dias de teste gratuito para novos subscritores. O pagamento é cobrado na tua conta Apple quando confirmas a compra. A subscrição renova-se automaticamente, a não ser que a canceles pelo menos 24 horas antes do fim do período atual. Se não cancelares durante o teste, a subscrição paga começa a seguir. Podes gerir e cancelar a subscrição nas definições da tua conta Apple.

É BOM SABER
Os textos bíblicos são edições completas de domínio público; podem existir gralhas do original. Os planos e os temas são seleções simples, sem comentários.

Privacidade: https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html
Termos de utilização: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

**Schlüsselwörter** (97/100 Bytes)

`versículo,oração,salmos,evangelho,Jesus,Deus,cristão,igreja,devocional,notas,offline,marcador`

**Neu in dieser Version** (168/4000 Zeichen)

A primeira versão da app Lucevia: a Bíblia inteira, versículo do dia, 11 planos de leitura com lembrete, destaques, notas e lista de oração. Diz-nos o que te faz falta.

**Bildschirmfoto-Überschriften**

1. Heute: Versículo do dia e plano num relance (36/40 Zeichen)
2. Lesen: Lê com calma, também sem internet (33/40 Zeichen)
3. Stelle wählen: Livro e capítulo num instante (29/40 Zeichen)
4. Pläne: 11 planos, de 5 dias a um ano (29/40 Zeichen)
5. Tag geschafft: Dia concluído, ao teu ritmo (27/40 Zeichen)


---

## NL · Nederlands (Nederland, België)

**App-Name** (29/30 Zeichen)

Lucevia: Bijbel & leesplannen

**Untertitel** (22/30 Zeichen)

Rustig de Bijbel lezen

**Werbetext** (151/170 Zeichen)

De Bijbel in de Statenvertaling (1888): oude, vertrouwde taal. Met tekst van de dag, leesplannen, herinnering en notities. Zonder account, ook offline.

**Beschreibung** (3531/4000 Zeichen)

```text
Lucevia helpt je om elke dag een stukje in de Bijbel te lezen. Rustig en in je eigen tempo.

DE BIJBELTEKST
Standaard lees je de Statenvertaling (spelling van 1888, publiek domein). Het is een oude vertaling in historische taal, met woorden en zinsbouw van vroeger. Veel lezers kennen en waarderen die taal, maar ze leest anders dan hedendaags Nederlands. Een moderne Nederlandse vertaling zit er niet in. Liever een andere vertaling? Kies dan de Berean Standard Bible (Engels), Lutherbibel 1912 (Duits), Louis Segond 1910 (Frans), Reina-Valera 1909 (Spaans), Riveduta 1927 (Italiaans) of Almeida Revista e Corrigida 1911 (Portugees).

VANDAAG
Als je de app opent, zie je de tekst van de dag en de lezing van vandaag uit je plan. Vink elk hoofdstuk af zodra je het gelezen hebt. Is de dag klaar, dan kun je een gedachte als notitie bewaren, als je wilt.

LEZEN
• De hele Bijbel, alle 66 boeken, ook zonder internet
• Snel een gedeelte kiezen: tik op boek en hoofdstuk of typ bijvoorbeeld „Johannes 3:16”
• Lettergrootte instellen, lezen in licht of donker
• Zoeken in de hele bijbeltekst
• Laat een hoofdstuk voorlezen door de stem van je iPhone
• Vergelijk een vers in alle acht vertalingen
• Widget „Tekst van de dag” voor je begin- en toegangsscherm, ook zonder internet

VERZEN BEWAREN
Houd een vers ingedrukt om het in vijf kleuren te markeren, een bladwijzer te zetten, een notitie te schrijven, het te kopiëren of te delen, ook als afbeelding. Onder „Ik” vind je je markeringen en notities terug, per boek geordend en doorzoekbaar.

LEESPLANNEN
11 plannen van 5 dagen tot een jaar, bijvoorbeeld „Eerste stappen”, „Psalmen in 30 dagen”, „Het Nieuwe Testament in 90 dagen” en „De Bijbel in één jaar”. Als je wilt, herinnert de app je elke dag op een tijd die je zelf kiest. Een dag gemist? Zet het plan vanaf vandaag voort of haal de gemiste dagen in.

ONTDEKKEN EN BIDDEN
Verzen bij thema's als troost, angst, hoop, vrede, dank en liefde. En een gebedslijst: schrijf je gebedspunten op en geef aan wanneer er een verhoord is.

JOUW GEGEVENS
Je hebt geen account nodig. Notities, markeringen, bladwijzers, gebeden en plannen worden alleen op deze iPhone bewaard en niet naar ons gestuurd. Een vers of je notities verlaten je iPhone alleen als je ze zelf deelt.

GRATIS, ZONDER TIJDSLIMIET
De hele Bijbel lezen, laten voorlezen, vertalingen vergelijken, zoeken, tekst van de dag, widget, markeren, bladwijzers, dagelijkse herinnering, één leesplan tegelijk, tot 5 notities en één gebedspunt.

LUCEVIA PLUS
• Meerdere leesplannen tegelijk
• Onbeperkt aantal notities
• Onbeperkte gebedslijst
• Al je notities samen als tekst delen of bewaren

Plus is een abonnement van € 24,99 per jaar of € 3,99 per maand. Het jaarabonnement begint voor nieuwe abonnees met 7 dagen gratis proefperiode. De betaling wordt bij bevestiging van de aankoop via je Apple Account afgerekend. Het abonnement wordt automatisch verlengd, tenzij je het minstens 24 uur voor het einde van de lopende periode opzegt. Zeg je tijdens de proefperiode niet op, dan begint daarna het betaalde abonnement. Beheren en opzeggen doe je in de instellingen van je Apple Account.

GOED OM TE WETEN
De bijbelteksten zijn volledige uitgaven uit het publieke domein, in historische taal en spelling; drukfouten uit het origineel zijn mogelijk. De leesplannen en thema's zijn eenvoudige selecties, zonder uitleg.

Privacy: https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html
Gebruiksvoorwaarden: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

**Schlüsselwörter** (92/100 Bytes)

`dagtekst,gebed,psalmen,evangelie,Jezus,God,christelijk,kerk,notities,offline,Statenvertaling`

**Neu in dieser Version** (184/4000 Zeichen)

De eerste versie van Lucevia: de hele Bijbel in de Statenvertaling (1888) en andere vertalingen, tekst van de dag, 11 leesplannen met herinnering, markeringen, notities en gebedslijst.

**Bildschirmfoto-Überschriften**

1. Heute: Tekst van de dag en je plan in één blik (39/40 Zeichen)
2. Lesen: De Statenvertaling, ook zonder internet (39/40 Zeichen)
3. Stelle wählen: Boek en hoofdstuk snel gekozen (30/40 Zeichen)
4. Pläne: 11 plannen, van 5 dagen tot een jaar (36/40 Zeichen)
5. Tag geschafft: Dag klaar, in je eigen tempo (28/40 Zeichen)


---

## PL · Polski (Polska)

**App-Name** (23/30 Zeichen)

Lucevia: plany czytania

**Untertitel** (23/30 Zeichen)

Czytaj Biblię w spokoju

**Werbetext** (142/170 Zeichen)

Biblia Gdańska (wyd. 1881): stary przekład, historyczny język. Werset dnia, plany czytania, przypomnienie i notatki. Bez konta, także offline.

**Beschreibung** (3582/4000 Zeichen)

```text
Lucevia pomaga ci codziennie przeczytać fragment Biblii. Spokojnie, we własnym tempie.

O TEKŚCIE BIBLII
Domyślnie czytasz Biblię Gdańską (wydanie z 1881 roku, domena publiczna). To stary przekład w historycznym języku, ze starszym słownictwem i dawną pisownią. Wielu czytelników zna i ceni to brzmienie, ale czyta się je inaczej niż współczesną polszczyznę. Współczesnego polskiego przekładu w aplikacji nie ma. Wolisz inny przekład? Wybierz Berean Standard Bible (angielski), Lutherbibel 1912 (niemiecki), Louis Segond 1910 (francuski), Reina-Valera 1909 (hiszpański), Riveduta 1927 (włoski) lub Almeida Revista e Corrigida 1911 (portugalski).

DZIŚ
Po otwarciu aplikacji widzisz werset dnia i dzisiejszy fragment z twojego planu. Odhacz każdy rozdział, gdy go przeczytasz. Kiedy dzień jest zaliczony, możesz zapisać myśl jako notatkę, jeśli chcesz.

CZYTANIE
• Cała Biblia, wszystkie 66 ksiąg, także bez internetu
• Szybki wybór fragmentu: stuknij księgę i rozdział albo wpisz na przykład „Jana 3,16”
• Regulowany rozmiar tekstu, czytanie w trybie jasnym lub ciemnym
• Wyszukiwanie w całym tekście Biblii
• Posłuchaj rozdziału czytanego głosem iPhone’a
• Porównaj werset we wszystkich ośmiu przekładach
• Widżet „Werset dnia” na ekran początkowy i ekran blokady, także bez internetu

ZACHOWAJ WERSET
Przytrzymaj werset, aby zaznaczyć go jednym z pięciu kolorów, dodać zakładkę, napisać notatkę, skopiować go lub udostępnić, także jako obraz. W zakładce „Ja” znajdziesz swoje zaznaczenia i notatki, uporządkowane według ksiąg, z wyszukiwaniem.

PLANY CZYTANIA
11 planów od 5 dni do roku, na przykład „Pierwsze kroki”, „Psalmy w 30 dni”, „Nowy Testament w 90 dni” i „Biblia w rok”. Jeśli chcesz, aplikacja codziennie przypomni ci o czytaniu o wybranej godzinie. Ominął cię dzień? Kontynuuj plan od dziś albo nadrób zaległe dni.

ODKRYWAJ I MÓDL SIĘ
Wersety na tematy takie jak pocieszenie, lęk, nadzieja, pokój, wdzięczność i miłość. Do tego lista modlitw: zapisuj swoje intencje i zaznacz, gdy któraś zostanie wysłuchana.

TWOJE WPISY
Nie potrzebujesz konta. Notatki, zaznaczenia, zakładki, modlitwy i plany są zapisywane tylko na tym iPhonie i nie są do nas przesyłane. Werset lub twoje notatki opuszczają iPhone'a tylko wtedy, gdy sam je udostępnisz.

ZA DARMO, BEZ LIMITU CZASU
Czytanie całej Biblii, słuchanie, porównywanie przekładów, wyszukiwanie, werset dnia, widżet, zaznaczanie, zakładki, codzienne przypomnienie, jeden plan czytania naraz, do 5 notatek i jedna intencja modlitewna.

LUCEVIA PLUS
• Kilka planów czytania jednocześnie
• Notatki bez limitu
• Lista modlitw bez limitu
• Udostępnianie lub zapisywanie wszystkich notatek razem jako tekst

Plus to subskrypcja roczna lub miesięczna. Roczna zaczyna się od 7-dniowego bezpłatnego okresu próbnego dla nowych subskrybentów. Cena w twojej walucie jest widoczna w aplikacji i w App Store przed potwierdzeniem. Płatność zostanie pobrana z twojego konta Apple po potwierdzeniu zakupu. Subskrypcja odnawia się automatycznie, chyba że anulujesz ją co najmniej 24 godziny przed końcem bieżącego okresu. Jeśli nie anulujesz w czasie okresu próbnego, potem zaczyna się płatna subskrypcja. Możesz nią zarządzać i ją anulować w ustawieniach swojego konta Apple.

DOBRZE WIEDZIEĆ
Teksty Biblii to pełne wydania z domeny publicznej, w historycznym języku i pisowni; mogą zdarzyć się błędy drukarskie oryginału. Plany i tematy to proste zestawienia, bez komentarza.

Prywatność: https://nielspiter.github.io/Neue-App/bibelglaube/privacy.html
Warunki korzystania: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

**Schlüsselwörter** (91/100 Bytes)

`werset,modlitwa,psalmy,ewangelia,Jezus,Bóg,kościół,notatki,offline,Gdańska,rozważanie`

**Neu in dieser Version** (179/4000 Zeichen)

Pierwsza wersja aplikacji Lucevia: cała Biblia (Biblia Gdańska z 1881 r. i inne przekłady), werset dnia, 11 planów czytania z przypomnieniem, zaznaczenia, notatki i lista modlitw.

**Bildschirmfoto-Überschriften**

1. Heute: Werset dnia i twój plan w jednym miejscu (40/40 Zeichen)
2. Lesen: Biblia Gdańska, także bez internetu (35/40 Zeichen)
3. Stelle wählen: Księga i rozdział w mgnieniu oka (32/40 Zeichen)
4. Pläne: 11 planów, od 5 dni do roku (27/40 Zeichen)
5. Tag geschafft: Dzień zaliczony, we własnym tempie (34/40 Zeichen)

