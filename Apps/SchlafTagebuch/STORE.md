# Tintono (Ordner `SchlafTagebuch`): Store-Angaben in 8 Sprachen (Entwurf, Stand 31.12.2026)

Alles, was App Store Connect beim Einreichen abfragt, fertig zum Einfügen. Tintono ist ein Schlaf-Tagebuch mit sanftem
Wecker: abends „Bettzeit merken“, morgens ein Glockenton, der im gewählten Fenster langsam lauter wird, danach ein Eintrag in
wenigen Sekunden. Die App misst nichts.

Regeln für diesen Text:
- nur Funktionen, die es im Code gibt (am 31.12.2026 in `Sources` und `Sources/Views` nachgesehen): Wecker stellen und „Bettzeit merken“ als zwei Schritte,
  Abend-Notizen (sechs feste, dazu eigene), sanfter Wecker mit Fenster bis 40 Min oder ohne Anlauf, Schlummern 5–15 Min (nie vor der Weckzeit zu Ende), Weckzeit
  nach dem Stellen ändern, Sicherung über Ersatzwecker (iOS 26) und Mitteilungen, abends von selbst dunkel, Erinnerung zur Schlafenszeit, Morgen-Eintrag, Nacht nachtragen, Schläfchen (zählen nicht in Schnitt und PDF), alle Nächte als Tabelle (gratis), Tagebuch, Verlauf 7/30 Tage,
  Abend-Notizen im Vergleich, Schlafprotokoll als PDF (14 Nächte), Sprachwahl (8 Sprachen), Alle Daten löschen
- Tintono misst nichts: kein Mikrofon, keine Bewegungssensoren, keine Schlafphasen, kein Schlafwert, kein Apple Health
- keine Gesundheits- oder Heilversprechen: kein „besser schlafen“, kein „garantiert“, keine Diagnose, kein Medizinprodukt;
  der Vergleich heißt immer „Zusammenhang, keine Ursache“; Hinweis auf ärztliche Abklärung steht in jeder Sprache
- keine erfundenen Nutzerzahlen, Bewertungen oder Auszeichnungen
- keine fremden Marken, auch nicht in den Stichwörtern (Richtlinie 2.3.7); der Marktführer wird nirgends genannt
- Bezahlmodell nur so, wie es in `Sources/Recipe.swift` und `APP.md` steht; kein Wochenabo
- Datenschutz nur so, wie es in `APP.md` (Datenblatt) und `Resources/PrivacyInfo.xcprivacy` steht: nichts verlässt das iPhone
- Wecker ehrlich beschreiben: sanfter Anlauf nur, wenn Tintono offen bleibt (Bildschirm darf gesperrt sein) und das iPhone
  am Ladekabel hängt; sonst klingelt ab iOS 26 ein Ersatzwecker des iPhones (1 Min nach der Weckzeit, zieht beim Schlummern mit um), davor kommen nur Mitteilungen mit kurzem Ton (bei Stumm/Fokus still)
- Stichwörter wiederholen kein Wort aus Name oder Untertitel derselben Sprache, keine Leerzeichen nach Kommas

Apples Grenzen: Name 30, Untertitel 30, Werbetext 170, Beschreibung 4000 Zeichen, Stichwörter 100 Bytes (Buchstaben mit
Akzent oder Umlaut wie ä, é, ñ, ł zählen doppelt). Die Zahlen in Klammern sind nachgezählt (Zeichen; bei Stichwörtern Bytes).

Preise: Abos `nachtbuch.premium.yearly` (35,99 €/Jahr, 7 Tage gratis testen) und `nachtbuch.premium.monthly`
(8,99 €/Monat), kein Wochenabo (`Sources/Recipe.swift`, dort als Beispielpreise; der echte Preis wird in App Store Connect
festgelegt). Die Euro-Preise stehen in den Texten für Länder mit Euro. Englisch (Großbritannien) und Polnisch nennen keinen
Betrag, weil dort in Pfund und Złoty abgerechnet wird. Ändert sich der Preis, müssen alle Texte mit.

## Deutsch (de-DE)

**Name (24):** Tintono: Schlaf-Tagebuch

**Untertitel (28):** Sanft wecken, kurz eintragen

**Werbetext (148):** Abends „Bettzeit merken“, morgens ein Glockenton, der langsam lauter wird. Danach in Sekunden eintragen, wie die Nacht war. Ohne Messen, ohne Konto.

**Beschreibung (3990):**

Tintono ist ein Schlaf-Tagebuch mit sanftem Wecker. Abends tippen Sie auf „Bettzeit merken“, morgens weckt Sie ein Glockenton, der langsam lauter wird. Danach tragen Sie in Sekunden ein, wie Sie geschlafen haben. Tintono misst nichts, es zeigt nur, was Sie eintragen. Ihre Einträge bleiben auf Ihrem iPhone.

ABENDS
• „Bettzeit merken“ mit einem Tipp auf der Startseite.
• Auf Wunsch kurz festhalten, wie der Abend war: Kaffee, Alkohol, Sport, Stress, spät gegessen, Bildschirm oder eine eigene Notiz. Überspringen geht immer.
• Eine Erinnerung zur Schlafenszeit, passend zu Ihrer Weckzeit und Ihrem Schlafbedarf.
• Lieber ohne Wecker? Dann „Nacht ohne Wecker“.
• Abends wird Tintono von selbst dunkel. Abschalten: „Ich“ › „Einstellungen“.

SANFTER WECKER
• Sie wählen die Weckzeit und ein Fenster bis 40 Minuten. Im Fenster beginnt der Ton leise und wird bis zur Weckzeit voll laut. Oder ganz ohne Anlauf, genau zur Weckzeit.
• Schlummern zwischen 5 und 15 Minuten, aber nie kürzer als bis zu Ihrer Weckzeit.
• So klappt es: abends auf die Sonne tippen, dann steht „Wecker gestellt“ da. Im Bett tippen Sie auf „Bettzeit merken“; vergessen Sie das, klingelt er trotzdem. Tintono offen lassen und das iPhone ans Ladekabel. Sperren dürfen Sie es, zu leise stellen nicht. Falls Tintono doch beendet wurde, klingelt ab iOS 26 mit Ihrer Erlaubnis eine Minute nach der Weckzeit ein Ersatzwecker des iPhones. Auf älteren iPhones kommen nur Mitteilungen mit kurzem Ton, die bei stummem iPhone still bleiben.

MORGENS
• Wie haben Sie geschlafen? Gefühl von 1 bis 5, wie lange das Einschlafen gedauert hat, wie oft Sie nachts wach waren und eine Notiz. In wenigen Sekunden erledigt.
• Die Zeiten fürs Zubettgehen und Aufstehen kommen von „Bettzeit merken“ und „Aufstehen“. Sie können sie ändern.
• Nacht vergessen? Einfach nachtragen. Schläfchen gehen auch, ohne den Schnitt zu ändern.

TAGEBUCH UND VERLAUF
• Das Tagebuch zeigt jede Nacht mit Zeit im Bett, Gefühl und Abend-Notizen.
• Der Verlauf zeigt jede Nacht als Sonne: je höher, desto besser der Morgen. Dazu die durchschnittliche Zeit im Bett, Ihr Gefühl im Schnitt und wie gleichmäßig Sie ins Bett gehen.
• Abend-Notizen im Vergleich (Plus), zum Beispiel: mit Sport „Gut“, ohne Sport „Okay“. Das ist ein Zusammenhang in Ihren Einträgen, keine Ursache.

FÜR DEN ARZTTERMIN
• Schlafprotokoll der letzten 14 Nächte als PDF (Plus): Zubett- und Aufstehzeiten, Einschlafdauer, nächtliches Wachsein, Gefühl am Morgen und Abend-Notizen, mit Durchschnitten.
• Sie teilen es selbst über das Teilen-Menü des iPhones, zum Beispiel zum Ausdrucken.

GRATIS UND TINTONO PLUS
• Für immer gratis: sanfter Wecker, Schlaf-Tagebuch, Morgen-Eintrag, der Verlauf der letzten 7 Tage und alle Nächte als Tabelle (CSV).
• Tintono Plus: Verlauf über 30 Tage und alle Monate, Abend-Notizen im Vergleich und das Schlafprotokoll als PDF.
• 35,99 € im Jahr mit 7 Tagen gratis zum Testen oder 8,99 € im Monat. Kein Wochenabo.
• Das Abo verlängert sich automatisch, wenn Sie es nicht spätestens 24 Stunden vor Ende des Zeitraums kündigen. Kündigen geht jederzeit in den iPhone-Einstellungen unter Ihrem Namen › Abonnements.
• Endet der Test oder das Abo, bleiben alle Ihre Einträge im Tagebuch.

GUT ZU WISSEN
• Tintono misst Ihren Schlaf nicht: kein Mikrofon, keine Bewegungssensoren, keine Schlafphasen, kein Schlafwert.
• Tintono ist kein Medizinprodukt und stellt keine Diagnose. Bei anhaltenden Schlafproblemen bitte ärztlich abklären.
• Ihre Einträge bleiben auf Ihrem iPhone. Kein Konto, kein Tracking, keine Werbung. Das PDF verlässt das iPhone nur, wenn Sie es teilen. Unter „Ich“ löschen Sie auf Wunsch alle Daten.
• In 8 Sprachen: Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch und Polnisch. Die Sprache wählen Sie unter „Ich“ › „Einstellungen“.

Datenschutz: https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html
Nutzungsbedingungen (Apple-Standard): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

**Stichwörter (94 Bytes):** wecker,schlafprotokoll,einschlafen,aufwachen,schlummern,schlafenszeit,arzttermin,schichtarbeit

**Neu in dieser Version (173):** Die erste Version von Tintono: „Bettzeit merken“ mit Abend-Notizen, sanfter Wecker, Morgen-Eintrag in Sekunden, Tagebuch, Verlauf und Schlafprotokoll als PDF. In 8 Sprachen.

## English (en-GB)

**Name (20):** Tintono: Sleep Diary

**Untertitel (28):** Gentle alarm & morning notes

**Werbetext (148):** Tap “Save bedtime” in the evening, wake to bells that slowly get louder, then note how you slept in seconds. Nothing is measured, no account needed.

**Beschreibung (3899):**

Tintono is a sleep diary with a gentle alarm. In the evening you tap “Save bedtime”; in the morning a bell sound wakes you, slowly getting louder. Then you note how you slept in a few seconds. Tintono measures nothing; it only shows what you enter yourself. Everything stays on your iPhone.

IN THE EVENING
• “Save bedtime” with one tap on the start page.
• If you like, note how your evening was: coffee, alcohol, exercise, stress, a late meal, screen time or a note of your own. You can always skip it.
• A bedtime reminder that fits the sleep plan you set up with a few questions.
• Rather go without an alarm? Choose “Night without alarm”.
• In the evening Tintono turns dark by itself. You can switch this off under “Me” › “Settings”.

GENTLE ALARM
• Pick your latest wake-up time and a window of up to 40 minutes. Within the window, the “Morning bells” sound starts quietly and reaches full volume at your alarm time. Or skip the window and wake exactly on time.
• Snooze for 5 to 15 minutes, but never ending before your alarm time.
• How it works: tap the sun in the evening; the screen then says “Alarm set”. Tap “Save bedtime” when you lie down; if you forget, it still rings. Keep Tintono open and your iPhone on the charger. Locking it is fine, but keep the volume up. If Tintono was closed after all, from iOS 26 a backup alarm of the iPhone rings one minute after your alarm time, with your permission. On older iPhones only notifications with a short sound arrive, and they stay silent if the iPhone is on silent.

IN THE MORNING
• How did you sleep? Rate it from 1 to 5, note how long it took to fall asleep, how often you woke up, and add a note. Done in seconds.
• Bedtime and wake-up time come from “Save bedtime” and “Get up”. You can change them.
• Forgot a night? Simply add it later. Naps work too; they do not count towards your averages.

DIARY AND HISTORY
• The diary shows every night with time in bed, how you felt and your evening notes.
• History shows every night as a sun: the higher, the better the morning. Plus your average time in bed, your average rating and how regular your bedtime is.
• Evening notes compared (Plus), for example: “Good” with exercise, “Okay” without. This is a pattern in your entries, not a cause.

FOR YOUR DOCTOR’S APPOINTMENT
• A sleep log of the last 14 nights as a PDF (Plus): bedtimes and wake-up times, time to fall asleep, waking at night, how you felt in the morning and your evening notes, with averages.
• You share it yourself via the iPhone share menu, for example to print it.

FREE AND TINTONO PLUS
• Free forever: gentle alarm, sleep diary, morning entry, the history of the last 7 days and all nights as a table (CSV).
• Tintono Plus: 30-day history and all months, evening notes compared and the sleep log as a PDF.
• Yearly with a 7-day free trial, or monthly. No weekly plan. The price in your currency is shown before you subscribe.
• The subscription renews automatically unless you cancel at least 24 hours before the end of the current period. Cancel any time in your iPhone Settings under your name › Subscriptions.
• When the trial or subscription ends, all your entries stay in your diary.

GOOD TO KNOW
• Tintono does not measure your sleep: no microphone, no motion sensors, no sleep stages, no sleep score.
• Tintono is not a medical device and does not diagnose anything. If sleep problems persist, please see a doctor.
• Your entries stay on your iPhone. No account, no tracking, no ads. The PDF only leaves your iPhone if you share it. You can delete all data under “Me”.
• In 8 languages: English, German, French, Spanish, Italian, Portuguese, Dutch and Polish. Choose your language in the app under “Me” › “Settings” › “Language”.

Privacy policy: https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html
Terms of use (Apple standard): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

**Stichwörter (99 Bytes):** bedtime,wake up,snooze,clock,log,doctor,shift work,routine,wind down,night,rest,habits,caffeine,pdf

**Neu in dieser Version (160):** The first version of Tintono: “Save bedtime” with evening notes, a gentle alarm, a morning entry in seconds, diary, history and a PDF sleep log. In 8 languages.

## Français (fr-FR)

**Name (28):** Tintono : journal du sommeil

**Untertitel (27):** Réveil doux, notes du matin

**Werbetext (165):** Le soir, « Noter l’heure du coucher ». Le matin, des cloches dont le son monte doucement. Puis notez votre nuit en quelques secondes. Rien n’est mesuré, sans compte.

**Beschreibung (3969):**

Tintono est un journal du sommeil avec un réveil en douceur. Le soir, vous réglez le réveil ; le matin, un son de cloches vous réveille en montant doucement. Ensuite, vous notez en quelques secondes comment vous avez dormi. Tintono ne mesure rien : il affiche seulement ce que vous saisissez. Tout reste sur votre iPhone.

LE SOIR
• Heure du coucher notée d’un geste sur la page d’accueil.
• Si vous le souhaitez, notez votre soirée : café, alcool, sport, stress, repas tardif, écrans ou une note personnelle.
• Un rappel du coucher, adapté au plan de sommeil établi en quelques questions.
• Sans réveil ? Choisissez « Nuit sans réveil ».
• Le soir, Tintono s’assombrit tout seul (« Moi » › « Réglages »).

RÉVEIL EN DOUCEUR
• Choisissez l’heure de réveil au plus tard et une fenêtre de 0 à 40 minutes. Dans cette fenêtre, le son « Cloches du matin » démarre tout bas et atteint son plein volume à l’heure du réveil. Ou sans montée progressive, pile à l’heure.
• Répétition de 5 à 15 minutes, jamais avant l’heure du réveil.
• Touchez le soleil : « Réveil réglé ». Au coucher, touchez « Noter l’heure du coucher ». Laissez Tintono ouvert et l’iPhone en charge. Vous pouvez le verrouiller ; gardez un volume suffisant. Si Tintono a quand même été fermé, un réveil de secours de l’iPhone sonne une minute après l’heure prévue à partir d’iOS 26, avec votre autorisation. Sur les iPhone plus anciens, seules arrivent des notifications au son bref, muettes en mode silencieux.

LE MATIN
• Comment avez-vous dormi ? Une note de 1 à 5, le temps d’endormissement, le nombre de réveils dans la nuit et une remarque. C’est fait en quelques secondes.
• Les heures de coucher et de lever viennent de « Noter l’heure du coucher » et « Se lever ». Vous pouvez les modifier.
• Une nuit oubliée ? Ajoutez-la après coup.

JOURNAL ET HISTORIQUE
• Le journal affiche chaque nuit avec le temps passé au lit, votre ressenti et vos notes du soir.
• L’historique montre chaque nuit comme un soleil : plus il est haut, meilleur était le matin. Et aussi le temps moyen au lit, votre ressenti moyen et la régularité de votre heure de coucher.
• Notes du soir comparées (Plus), par exemple : « Bien » avec sport, « Correct » sans. C’est une tendance dans vos saisies, pas une cause.

POUR VOTRE RENDEZ-VOUS MÉDICAL
• Un relevé du sommeil des 14 dernières nuits en PDF (Plus) : heures de coucher et de lever, temps d’endormissement, réveils nocturnes, ressenti au réveil et notes du soir, avec des moyennes.
• Vous le partagez vous-même, par exemple pour l’imprimer.

GRATUIT ET TINTONO PLUS
• Gratuit pour toujours : réveil en douceur, journal du sommeil, saisie du matin, historique de 7 jours et toutes les nuits en tableau (CSV).
• Tintono Plus : historique sur 30 jours et tous les mois, notes du soir comparées et relevé du sommeil en PDF.
• 35,99 € par an avec 7 jours d’essai gratuit, ou 8,99 € par mois. Pas d’abonnement hebdomadaire.
• L’abonnement se renouvelle automatiquement, sauf résiliation au moins 24 heures avant la fin de la période en cours. Résiliable à tout moment dans les Réglages de l’iPhone, sous votre nom › Abonnements.
• À la fin de l’essai ou de l’abonnement, toutes vos saisies restent dans votre journal.

BON À SAVOIR
• Tintono ne mesure pas votre sommeil : pas de micro, pas de capteurs de mouvement, pas de phases de sommeil, pas de score.
• Tintono n’est pas un dispositif médical et ne pose aucun diagnostic. Si vos difficultés de sommeil persistent, parlez-en à un médecin.
• Vos saisies restent sur votre iPhone. Pas de compte, pas de pistage, pas de publicité. Le PDF ne quitte l’iPhone que si vous le partagez. Sous « Moi », vous pouvez effacer toutes les données.
• En 8 langues : français, allemand, anglais, espagnol, italien, portugais, néerlandais et polonais.

Confidentialité : https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html
Conditions d’utilisation (standard Apple) : https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

**Stichwörter (95 Bytes):** dormir,coucher,endormissement,alarme,relevé,médecin,nuit,routine,travail posté,habitudes,pdf

**Neu in dieser Version (201):** La première version de Tintono : « Noter l’heure du coucher » avec notes du soir, réveil en douceur, saisie du matin en quelques secondes, journal, historique et relevé du sommeil en PDF. En 8 langues.

## Español (es-ES)

**Name (24):** Tintono: diario de sueño

**Untertitel (29):** Alarma suave, notas matinales

**Werbetext (161):** Por la noche, «Guardar hora de dormir». Por la mañana, unas campanas que suben poco a poco. Luego anota en segundos qué tal dormiste. Sin mediciones, sin cuenta.

**Beschreibung (3940):**

Tintono es un diario de sueño con una alarma suave. Por la noche tocas «Guardar hora de dormir»; por la mañana te despierta un sonido de campanas que sube poco a poco. Después anotas en pocos segundos qué tal has dormido. Tintono no mide nada: solo muestra lo que tú anotas. Todo se queda en tu iPhone.

POR LA NOCHE
• «Guardar hora de dormir» con un toque en la página de inicio.
• Si quieres, anota cómo fue la tarde: café, alcohol, ejercicio, estrés, cenar tarde, pantallas o una nota propia. Puedes saltártelo.
• Un recordatorio para acostarte, según el plan de sueño que creas con unas pocas preguntas.
• ¿Prefieres sin alarma? Elige «Noche sin alarma».
• Por la noche Tintono se oscurece solo. Puedes desactivarlo en «Yo» › «Ajustes».

ALARMA SUAVE
• Elige la hora máxima para despertarte y una ventana de 0 a 40 minutos. Dentro de la ventana, el sonido «Campanas matutinas» empieza muy bajo y llega al volumen máximo a la hora de la alarma. O sin subida, justo a la hora.
• Posponer de 5 a 15 minutos, pero nunca antes de tu hora.
• Para que funcione: por la noche toca el sol; la pantalla dice «Alarma puesta». Al acostarte toca «Guardar hora de dormir»; si se te olvida, suena igual. Deja Tintono abierto y el iPhone cargando. Puedes bloquearlo, pero no bajes el volumen. Si Tintono se cerró de todos modos, a partir de iOS 26 suena una alarma de reserva del iPhone un minuto después de tu hora, con tu permiso. En iPhone más antiguos solo llegan notificaciones con un sonido corto, que no suenan si el iPhone está en silencio.

POR LA MAÑANA
• ¿Qué tal has dormido? Valóralo del 1 al 5, indica cuánto tardaste en dormirte, cuántas veces te despertaste y añade una nota. Listo en segundos.
• Las horas de acostarte y levantarte salen de «Guardar hora de dormir» y «Levantarse». Puedes cambiarlas.
• ¿Se te olvidó una noche? Añádela después.

DIARIO E HISTORIAL
• El diario muestra cada noche con el tiempo en la cama, cómo te sentiste y tus notas de la noche.
• El historial muestra cada noche como un sol: cuanto más alto, mejor la mañana. También el tiempo medio en la cama, tu valoración media y lo regular que es tu hora de acostarte.
• Notas de la noche comparadas (Plus), por ejemplo: «Bien» con ejercicio, «Normal» sin él. Es un patrón en tus entradas, no una causa.

PARA TU CITA MÉDICA
• Un registro de sueño de las últimas 14 noches en PDF (Plus): horas de acostarte y levantarte, tiempo hasta dormirte, despertares, cómo te sentiste por la mañana y notas de la noche, con medias.
• Lo compartes tú mismo desde el menú Compartir del iPhone, por ejemplo para imprimirlo.

GRATIS Y TINTONO PLUS
• Gratis para siempre: alarma suave, diario de sueño, registro de la mañana, historial de 7 días y todas las noches en una tabla (CSV).
• Tintono Plus: historial de 30 días y de todos los meses, notas de la noche comparadas y registro de sueño en PDF.
• 35,99 € al año con 7 días de prueba gratis, o 8,99 € al mes. Sin plan semanal.
• La suscripción se renueva automáticamente salvo que la canceles al menos 24 horas antes de que termine el periodo. Puedes cancelarla cuando quieras en Ajustes del iPhone, en tu nombre › Suscripciones.
• Cuando termina la prueba o la suscripción, todas tus entradas se quedan en el diario.

BUENO SABER
• Tintono no mide tu sueño: ni micrófono, ni sensores de movimiento, ni fases de sueño, ni puntuación.
• Tintono no es un producto sanitario y no hace diagnósticos. Si los problemas de sueño continúan, consulta a un médico.
• Tus entradas se quedan en tu iPhone. Sin cuenta, sin rastreo, sin anuncios. El PDF solo sale del iPhone si tú lo compartes. En «Yo» puedes borrar todos los datos.
• En 8 idiomas: español, alemán, inglés, francés, italiano, portugués, neerlandés y polaco. Se cambia en «Yo» › «Ajustes».

Privacidad: https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html
Condiciones de uso (estándar de Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

**Stichwörter (97 Bytes):** dormir,despertador,acostarse,despertar,descanso,registro,médico,noche,rutina,turnos,hábitos,pdf

**Neu in dieser Version (187):** La primera versión de Tintono: «Guardar hora de dormir» con notas de la noche, alarma suave, registro de la mañana en segundos, diario, historial y registro de sueño en PDF. En 8 idiomas.

## Italiano (it)

**Name (25):** Tintono: diario del sonno

**Untertitel (29):** Sveglia dolce, note mattutine

**Werbetext (165):** La sera «Segna l’ora di dormire», al mattino campane che salgono piano piano. Poi annoti in pochi secondi com’è andata la notte. Nessuna misurazione, nessun account.

**Beschreibung (3982):**

Tintono è un diario del sonno con una sveglia dolce. La sera tocchi «Segna l’ora di dormire»; al mattino ti sveglia un suono di campane che sale piano piano. Poi annoti in pochi secondi come hai dormito. Tintono non misura nulla: mostra solo ciò che inserisci tu. Tutto resta sul tuo iPhone.

LA SERA
• «Segna l’ora di dormire» con un tocco nella pagina iniziale.
• Se vuoi, annota com’è andata la serata: caffè, alcol, sport, stress, pasto tardivo, schermi o una nota personale. Puoi saltare.
• Un promemoria per andare a letto, in linea con il piano del sonno creato con poche domande.
• Preferisci senza sveglia? Scegli «Notte senza sveglia».
• La sera Tintono diventa scuro da solo. Puoi disattivarlo in «Io» › «Impostazioni».

SVEGLIA DOLCE
• Scegli l’orario di sveglia più tardo e una finestra da 0 a 40 minuti. Nella finestra il suono «Campane del mattino» parte piano e arriva al volume pieno all’ora della sveglia. Oppure senza crescendo, esattamente all’ora.
• Posticipa da 5 a 15 minuti, ma mai prima della tua ora.
• Perché funzioni: la sera tocca il sole; sullo schermo compare «Sveglia impostata». Quando ti corichi tocca «Segna l’ora di dormire»; se lo dimentichi, suona lo stesso. Lascia Tintono aperto e l’iPhone in carica. Puoi bloccarlo, ma non abbassare il volume. Se Tintono viene chiuso comunque, da iOS 26 un minuto dopo la tua ora suona una sveglia di riserva dell’iPhone, con la tua autorizzazione. Sugli iPhone meno recenti arrivano solo notifiche con un suono breve, che restano mute se l’iPhone è in modalità silenziosa.

AL MATTINO
• Come hai dormito? Un voto da 1 a 5, quanto ci hai messo ad addormentarti, quante volte ti sei svegliato e una nota. Fatto in pochi secondi.
• Gli orari in cui sei andato a letto e ti sei alzato arrivano da «Segna l’ora di dormire» e «Alzarsi». Puoi modificarli.
• Hai dimenticato una notte? Aggiungila dopo.

DIARIO E STORICO
• Il diario mostra ogni notte con il tempo a letto, come ti sei sentito e le note della sera.
• Lo storico mostra ogni notte come un sole: più è alto, migliore è stata la mattina. Inoltre il tempo medio a letto, il voto medio e quanto è regolare l’ora in cui vai a dormire.
• Serate a confronto (Plus), per esempio: «Bene» con lo sport, «Discreto» senza. È una tendenza nelle tue annotazioni, non una causa.

PER LA VISITA DAL MEDICO
• Un registro del sonno delle ultime 14 notti in PDF (Plus): orari di andata a letto e di risveglio, tempo per addormentarti, risvegli notturni, come ti sei sentito al mattino e note della sera, con le medie.
• Lo condividi tu dall’iPhone, per esempio per stamparlo.

GRATIS E TINTONO PLUS
• Gratis per sempre: sveglia dolce, diario del sonno, annotazione del mattino, storico di 7 giorni e tutte le notti in tabella (CSV).
• Tintono Plus: storico di 30 giorni e di tutti i mesi, serate a confronto e registro del sonno in PDF.
• 35,99 € all’anno con 7 giorni di prova gratuita, oppure 8,99 € al mese. Nessun abbonamento settimanale.
• L’abbonamento si rinnova automaticamente se non lo disdici almeno 24 ore prima della fine del periodo. Puoi disdirlo quando vuoi nelle Impostazioni dell’iPhone › il tuo nome › Abbonamenti.
• Alla fine della prova o dell’abbonamento, tutte le tue annotazioni restano nel diario.

BUONO A SAPERSI
• Tintono non misura il tuo sonno: niente microfono, niente sensori di movimento, niente fasi del sonno, nessun punteggio.
• Tintono non è un dispositivo medico e non fa diagnosi. Se i problemi di sonno persistono, rivolgiti a un medico.
• Le tue annotazioni restano sul tuo iPhone. Nessun account, nessun tracciamento, nessuna pubblicità. Il PDF lascia l’iPhone solo se lo condividi tu. In «Io» puoi cancellare tutti i dati.
• In 8 lingue: italiano, tedesco, inglese, francese, spagnolo, portoghese, olandese e polacco. Si cambia in «Io» › «Impostazioni».

Privacy: https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html
Condizioni d’uso (standard Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

**Stichwörter (96 Bytes):** dormire,addormentarsi,risveglio,allarme,registro,medico,notte,riposo,routine,turni,abitudini,pdf

**Neu in dieser Version (190):** La prima versione di Tintono: «Segna l’ora di dormire» con note della sera, sveglia dolce, annotazione del mattino in pochi secondi, diario, storico e registro del sonno in PDF. In 8 lingue.

## Português (pt-PT)

**Name (23):** Tintono: diário do sono

**Untertitel (29):** Alarme suave e notas da manhã

**Werbetext (134):** À noite, «Guardar hora de deitar». De manhã, sinos que sobem devagar. Depois registe em segundos como dormiu. Sem medições, sem conta.

**Beschreibung (3900):**

O Tintono é um diário do sono com um alarme suave. À noite toca em «Guardar hora de deitar»; de manhã acorda com um som de sinos que vai subindo devagar. Depois regista em poucos segundos como dormiu. O Tintono não mede nada: mostra apenas o que regista. Tudo fica no seu iPhone.

À NOITE
• «Guardar hora de deitar» com um toque na página inicial.
• Se quiser, registe como foi o fim do dia: café, álcool, exercício, stress, refeição tardia, ecrãs ou uma nota própria. Pode sempre saltar este passo.
• Um lembrete para deitar, de acordo com o plano de sono criado com poucas perguntas.
• Prefere sem alarme? Escolha «Noite sem alarme».
• À noite, o Tintono escurece sozinho. Pode desligar isso em «Eu» › «Definições».

ALARME SUAVE
• Escolha a hora limite para acordar e uma janela de 0 a 40 minutos. Dentro da janela, o som «Sinos da manhã» começa baixinho e chega ao volume máximo à hora do alarme. Ou sem subida, exatamente à hora.
• Adiar de 5 a 15 minutos, mas nunca antes da sua hora.
• Para funcionar: à noite, toque no sol; o ecrã mostra «Alarme definido». Ao deitar-se, toque em «Guardar hora de deitar»; se se esquecer, toca na mesma. Deixe o Tintono aberto e o iPhone a carregar. Pode bloqueá-lo, mas não baixe o volume. Se o Tintono tiver sido fechado, a partir do iOS 26 toca um alarme de reserva do iPhone um minuto depois da sua hora, com a sua autorização. Em iPhones mais antigos chegam apenas notificações com um som curto, que ficam em silêncio se o iPhone estiver no modo silencioso.

DE MANHÃ
• Como dormiu? Uma nota de 1 a 5, quanto tempo demorou a adormecer, quantas vezes acordou e uma nota escrita. Fica feito em segundos.
• As horas de deitar e de levantar vêm de «Guardar hora de deitar» e «Levantar». Pode alterá-las.
• Esqueceu-se de uma noite? Adicione-a depois. As sestas também cabem no diário, sem contar para as médias.

DIÁRIO E HISTÓRICO
• O diário mostra cada noite com o tempo na cama, como se sentiu e as notas do fim do dia.
• O histórico mostra cada noite como um sol: quanto mais alto, melhor a manhã. E também o tempo médio na cama, a nota média e a regularidade da sua hora de deitar.
• Noites comparadas (Plus), por exemplo: «Bem» com exercício, «Razoável» sem. É um padrão nos seus registos, não uma causa.

PARA A CONSULTA MÉDICA
• Um registo do sono das últimas 14 noites em PDF (Plus): horas de deitar e de levantar, tempo para adormecer, despertares, como se sentiu de manhã e notas do fim do dia, com médias.
• Partilha-o quando quiser, através do menu Partilhar do iPhone, por exemplo para o imprimir.

GRÁTIS E TINTONO PLUS
• Grátis para sempre: alarme suave, diário do sono, registo da manhã, histórico dos últimos 7 dias e todas as noites em tabela (CSV).
• Tintono Plus: histórico de 30 dias e de todos os meses, noites comparadas e registo do sono em PDF.
• 35,99 € por ano com 7 dias de teste grátis, ou 8,99 € por mês. Sem plano semanal.
• A subscrição renova-se automaticamente, a menos que a cancele pelo menos 24 horas antes do fim do período. Pode cancelar a qualquer momento nas Definições do iPhone, no seu nome › Subscrições.
• Quando o teste ou a subscrição terminam, todos os seus registos ficam no diário.

BOM SABER
• O Tintono não mede o seu sono: sem microfone, sem sensores de movimento, sem fases do sono, sem pontuação.
• O Tintono não é um dispositivo médico e não faz diagnósticos. Se os problemas de sono persistirem, consulte um médico.
• Os seus registos ficam no seu iPhone. Sem conta, sem rastreio, sem anúncios. O PDF só sai do iPhone se o partilhar. Em «Eu» pode apagar todos os dados.
• Em 8 idiomas: português, alemão, inglês, francês, espanhol, italiano, neerlandês e polaco. Escolha o idioma na app, em «Eu» › «Definições» › «Idioma».

Privacidade: https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html
Termos de utilização (padrão Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

**Stichwörter (94 Bytes):** dormir,despertador,adormecer,acordar,registo,médico,noite,descanso,rotina,turnos,hábitos,pdf

**Neu in dieser Version (181):** A primeira versão do Tintono: «Guardar hora de deitar» com notas do fim do dia, alarme suave, registo da manhã em segundos, diário, histórico e registo do sono em PDF. Em 8 idiomas.

## Nederlands (nl-NL)

**Name (21):** Tintono: slaapdagboek

**Untertitel (29):** Zachte wekker, ochtendnotitie

**Werbetext (159):** ’s Avonds „Bedtijd onthouden”, ’s ochtends klokjes die langzaam luider worden. Daarna noteer je in een paar seconden hoe je sliep. Niets gemeten, geen account.

**Beschreibung (3921):**

Tintono is een slaapdagboek met een zachte wekker. ’s Avonds tik je op „Bedtijd onthouden”, ’s ochtends word je gewekt door klokjes die langzaam luider worden. Daarna noteer je in een paar seconden hoe je hebt geslapen. Tintono meet niets: het laat alleen zien wat je zelf invult. Alles blijft op je iPhone.

’S AVONDS
• „Bedtijd onthouden” met één tik op de startpagina.
• Als je wilt, noteer je hoe je avond was: koffie, alcohol, sport, stress, laat gegeten, scherm of een eigen notitie. Overslaan kan altijd.
• Een bedtijdherinnering die past bij het slaapplan dat je met een paar vragen maakt.
• Liever zonder wekker? Kies „Nacht zonder wekker”.
• ’s Avonds wordt Tintono vanzelf donker. Uitzetten kan onder „Ik” › „Instellingen”.

ZACHTE WEKKER
• Kies je uiterste wektijd en een venster van 0 tot 40 minuten. In dat venster begint het geluid „Ochtendklokken” zacht en is het op je wektijd op vol volume. Of zonder aanloop, precies op tijd.
• Sluimeren van 5 tot 15 minuten, maar nooit korter dan tot je wektijd.
• Zo werkt het: tik ’s avonds op de zon, dan staat er „Wekker gezet”. Tik bij het slapengaan op „Bedtijd onthouden”; vergeet je dat, dan gaat hij toch af. Laat Tintono open en je iPhone aan de oplader. Vergrendelen mag, het geluid zacht zetten niet. Is Tintono toch gesloten, dan gaat vanaf iOS 26 met je toestemming een minuut na je wektijd een reservewekker van de iPhone af. Op oudere iPhones krijg je alleen meldingen met een kort geluid, en die blijven stil als je iPhone op stil staat.

’S OCHTENDS
• Hoe heb je geslapen? Een cijfer van 1 tot 5, hoe lang het inslapen duurde, hoe vaak je wakker werd en een notitie. Klaar in een paar seconden.
• Je bedtijd en opstatijd komen van „Bedtijd onthouden” en „Opstaan”. Je kunt ze aanpassen.
• Een nacht vergeten? Voeg hem later toe. Dutjes kunnen ook en tellen niet mee in het gemiddelde.

DAGBOEK EN VERLOOP
• Het dagboek toont elke nacht met tijd in bed, hoe je je voelde en je avondnotities.
• Het verloop toont elke nacht als een zon: hoe hoger, hoe beter de ochtend. Ook je gemiddelde tijd in bed, je gemiddelde cijfer en hoe regelmatig je naar bed gaat.
• Avondnotities vergeleken (Plus), bijvoorbeeld: „Goed” met sport, „Oké” zonder. Dat is een patroon in je invoer, geen oorzaak.

VOOR JE AFSPRAAK MET DE ARTS
• Een slaaplog van de laatste 14 nachten als pdf (Plus): bedtijden en opstatijden, inslaaptijd, wakker worden in de nacht, hoe je je ’s ochtends voelde en avondnotities, met gemiddelden.
• Je deelt het zelf via het deelmenu van je iPhone, bijvoorbeeld om het te printen.

GRATIS EN TINTONO PLUS
• Altijd gratis: zachte wekker, slaapdagboek, ochtendinvoer, het verloop van de laatste 7 dagen en alle nachten als tabel (CSV).
• Tintono Plus: verloop over 30 dagen en alle maanden, avondnotities vergeleken en de slaaplog als pdf.
• € 35,99 per jaar met 7 dagen gratis proberen, of € 8,99 per maand. Geen weekabonnement.
• Het abonnement wordt automatisch verlengd, tenzij je het uiterlijk 24 uur voor het einde van de periode opzegt. Opzeggen kan altijd in de iPhone-instellingen onder je naam › Abonnementen.
• Als de proefperiode of het abonnement afloopt, blijven al je invoeren in je dagboek.

GOED OM TE WETEN
• Tintono meet je slaap niet: geen microfoon, geen bewegingssensoren, geen slaapfasen, geen slaapscore.
• Tintono is geen medisch hulpmiddel en stelt geen diagnose. Houden slaapproblemen aan, praat er dan over met een arts.
• Je invoer blijft op je iPhone. Geen account, geen tracking, geen advertenties. De pdf verlaat je iPhone alleen als je hem deelt. Onder „Ik” kun je alle gegevens wissen.
• In 8 talen: Nederlands, Duits, Engels, Frans, Spaans, Italiaans, Portugees en Pools. Kies je taal in de app onder „Ik” › „Instellingen” › „Taal”.

Privacy: https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html
Gebruiksvoorwaarden (standaard van Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

**Stichwörter (98 Bytes):** slapen,slaap,inslapen,opstaan,wakker,bedtijd,slaaplog,dagboek,huisarts,ploegendienst,sluimeren,pdf

**Neu in dieser Version (164):** De eerste versie van Tintono: „Bedtijd onthouden” met avondnotities, een zachte wekker, ochtendinvoer in seconden, dagboek, verloop en slaaplog als pdf. In 8 talen.

## Polski (pl)

**Name (21):** Tintono: dziennik snu

**Untertitel (28):** Łagodny budzik, notatki rano

**Werbetext (152):** Wieczorem „Zapisz porę snu”, rano dzwonki, które powoli stają się głośniejsze. Potem w kilka sekund zapisujesz, jak minęła noc. Bez pomiarów, bez konta.

**Beschreibung (3969):**

Tintono to dziennik snu z łagodnym budzikiem. Wieczorem stukasz „Zapisz porę snu”, a rano budzi cię dźwięk dzwonków, który powoli staje się głośniejszy. Potem w kilka sekund zapisujesz, jak spałeś. Tintono niczego nie mierzy: pokazuje tylko to, co sam wpiszesz. Wszystko zostaje na twoim iPhonie.

WIECZOREM
• „Zapisz porę snu” jednym stuknięciem na stronie głównej.
• Jeśli chcesz, zapisz, jak minął wieczór: kawa, alkohol, sport, stres, późny posiłek, ekrany albo własna notatka. Zawsze możesz to pominąć.
• Przypomnienie o pójściu spać, dopasowane do planu snu ustalonego w kilku pytaniach.
• Wolisz bez budzika? Wybierz „Noc bez budzika”.
• Wieczorem Tintono samo robi się ciemne. Możesz to wyłączyć w „Ja” › „Ustawienia”.

ŁAGODNY BUDZIK
• Wybierz najpóźniejszą godzinę pobudki i okno od 0 do 40 minut. W tym oknie dźwięk „Poranne dzwonki” zaczyna się cicho i o godzinie budzika osiąga pełną głośność. Albo bez narastania, dokładnie o czasie.
• Drzemka od 5 do 15 minut, ale nigdy krócej niż do pory pobudki.
• Żeby to działało: wieczorem stuknij słońce, a na ekranie pojawi się „Budzik ustawiony”. Gdy się kładziesz, stuknij „Zapisz porę snu”; jeśli zapomnisz, i tak zadzwoni. Zostaw Tintono otwarte, a iPhone’a na ładowarce. Możesz go zablokować, ale nie ściszaj. Jeśli Tintono zostało jednak zamknięte, od iOS 26 za twoją zgodą minutę po porze pobudki zadzwoni budzik zapasowy iPhone’a. Na starszych iPhone’ach przyjdą tylko powiadomienia z krótkim dźwiękiem, które przy wyciszonym iPhonie pozostają nieme.

RANO
• Jak spałeś? Ocena od 1 do 5, ile trwało zasypianie, ile razy się budziłeś i notatka. Gotowe w kilka sekund.
• Godziny pójścia spać i wstania biorą się z „Zapisz porę snu” i „Wstaję”. Możesz je zmienić.
• Zapomniałeś o jakiejś nocy? Dodaj ją później. Drzemki też można zapisać, nie liczą się do średniej.

DZIENNIK I HISTORIA
• Dziennik pokazuje każdą noc z czasem w łóżku, samopoczuciem i notatkami z wieczoru.
• Historia pokazuje każdą noc jako słońce: im wyżej, tym lepszy poranek. Do tego średni czas w łóżku, średnią ocenę i to, jak regularnie kładziesz się spać.
• Porównanie wieczorów (Plus), na przykład: „Dobrze” ze sportem, „W porządku” bez. To zależność w twoich wpisach, nie przyczyna.

NA WIZYTĘ U LEKARZA
• Zapis snu z ostatnich 14 nocy jako PDF (Plus): godziny pójścia spać i wstania, czas zasypiania, nocne przebudzenia, samopoczucie rano i notatki z wieczoru, ze średnimi.
• Udostępniasz go sam przez menu udostępniania iPhone’a, na przykład żeby go wydrukować.

ZA DARMO I TINTONO PLUS
• Zawsze za darmo: łagodny budzik, dziennik snu, poranny wpis, historia z ostatnich 7 dni i wszystkie noce w tabeli (CSV).
• Tintono Plus: historia z 30 dni i wszystkich miesięcy, porównanie wieczorów i zapis snu jako PDF.
• Subskrypcja roczna z 7-dniowym bezpłatnym okresem próbnym albo miesięczna. Bez planu tygodniowego. Cenę w twojej walucie zobaczysz przed zakupem.
• Subskrypcja odnawia się automatycznie, jeśli nie anulujesz jej co najmniej 24 godziny przed końcem okresu. Anulować możesz w każdej chwili w Ustawieniach iPhone’a, pod swoim imieniem › Subskrypcje.
• Po zakończeniu okresu próbnego lub subskrypcji wszystkie twoje wpisy zostają w dzienniku.

DOBRZE WIEDZIEĆ
• Tintono nie mierzy twojego snu: bez mikrofonu, bez czujników ruchu, bez faz snu, bez wyniku snu.
• Tintono nie jest wyrobem medycznym i nie stawia diagnozy. Jeśli problemy ze snem się utrzymują, skonsultuj się z lekarzem.
• Twoje wpisy zostają na twoim iPhonie. Bez konta, bez śledzenia, bez reklam. PDF opuszcza iPhone’a tylko wtedy, gdy go udostępnisz. W zakładce „Ja” możesz usunąć wszystkie dane.
• W 8 językach: polskim, niemieckim, angielskim, francuskim, hiszpańskim, włoskim, portugalskim i niderlandzkim. Język wybierasz w aplikacji w zakładce „Ja” › „Ustawienia” › „Język”.

Prywatność: https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html
Warunki korzystania (standard Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

**Stichwörter (93 Bytes):** sen,spanie,zasypianie,pobudka,drzemka,lekarz,noc,dzienniczek,zapis,wieczór,nawyki,zmiany,pdf

**Neu in dieser Version (166):** Pierwsza wersja Tintono: „Zapisz porę snu” z notatkami z wieczoru, łagodny budzik, poranny wpis w kilka sekund, dziennik, historia i zapis snu jako PDF. W 8 językach.

## Einmal für alle Sprachen

### Kategorie

- **Hauptkategorie: Gesundheit und Fitness.** Dort suchen Menschen nach Schlaf-Apps, dort stehen die Wettbewerber, und die
  Abend-Notizen und das Protokoll für den Arzttermin passen zum Thema Wohlbefinden. Die Texte machen trotzdem keine
  Gesundheitsaussage.
- **Zweite Kategorie: Lifestyle** (Tagebuch, Abendroutine).
- **Nicht „Medizin“:** Tintono misst nichts, stellt nichts fest und ist kein Medizinprodukt. „Medizin“ würde eine
  medizinische Aufgabe nahelegen und strengere Prüfung auslösen.

### Altersfreigabe: Antworten für App Store Connect

Der Inhaber füllt den Fragebogen selbst aus (App-Informationen › Altersfreigabe). Die Bezeichnungen können leicht anders lauten.

| Frage | Antwort | Grund |
| --- | --- | --- |
| Medizinische oder Behandlungsinformationen | Keine | Keine Diagnose, keine Behandlung; nur der Satz „bei anhaltenden Schlafproblemen ärztlich abklären“ |
| Gesundheits- oder Wellness-Themen (falls gefragt) | Ja | Schlaf-Tagebuch; ehrlich angeben |
| Alkohol, Tabak, Drogen | Keine | „Alkohol“ ist nur eine Abend-Notiz zum Ankreuzen, keine Darstellung und keine Werbung |
| Gewalt, Horror, Sexualität, Nacktheit, Glücksspiel, Wettbewerbe, grobe Sprache | Keine | nicht in der App |
| Von Nutzern erstellte Inhalte, Chat, Nachrichten | Nein | kein Konto, kein Austausch; Teilen nur über das Teilen-Menü des iPhones |
| Werbung | Nein | keine Werbung |
| Uneingeschränkter Internetzugang (Browser) | Nein | nur Links zu Datenschutz, Hilfe und Nutzungsbedingungen |
| Alterskontrolle in der App | Nein | nicht nötig |

Erwartetes Ergebnis: 4+. Stuft App Store Connect wegen der Gesundheits-Frage höher ein, das Ergebnis so übernehmen.

### App-Datenschutz („Datenschutzangaben“)

**Daten werden nicht erfasst** („Data Not Collected“). Grund: Tagebuch, Abend-Notizen und Einstellungen liegen nur auf dem
iPhone (SwiftData). Es gibt kein Konto, keinen Server, keine Analyse-Werkzeuge, keine Werbung und kein Tracking. Wecker und
Erinnerungen werden nur lokal geplant. Das PDF verlässt das iPhone nur, wenn der Nutzer es selbst teilt. Abos laufen ganz
über Apple; wir sehen keine Kaufdaten. Passt zu `Resources/PrivacyInfo.xcprivacy` (kein Tracking, keine erfassten Datentypen)
und zum Datenblatt in `APP.md`.

### Links (aus `Sources/Recipe.swift`)

- Datenschutz-URL: https://nielspiter.github.io/Neue-App/nachtbuch/privacy.html
- Support-URL: https://nielspiter.github.io/Neue-App/nachtbuch/support.html
- Nutzungsbedingungen: Apples Standard-Lizenzvertrag (EULA), https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
  (steht auch am Ende jeder Beschreibung, weil Apple bei Abos einen Link zu den Nutzungsbedingungen verlangt)

### Hinweise für Apples Prüfer

Text zum Einfügen unter „App-Prüfinformationen › Hinweise“: siehe `APPREVIEW.md` (Englisch; erklärt den Hintergrund-Ton
für den Wecker, die Sicherungs-Mitteilungen und den Prüfweg). Ein Testkonto ist nicht nötig.

## Offen vor dem Einreichen (nicht in diesem Text lösbar)

- Testschalter „Gestaltung zum Testen“ abschalten: `LookVariant.isOffered` auf `false` (Apples Prüfer sähen ihn sonst).
- Marken-, App-Store- und Domainprüfung des Namens „Tintono“ (Inhaber, siehe `SOLL.md` Abschnitt 13).
- Preise in App Store Connect anlegen; stimmen sie nicht mit 35,99 € und 8,99 € überein, Texte anpassen.
- Datenschutz- und Hilfeseite unter den Links oben veröffentlichen.
- Bildschirmfotos je Sprache aufnehmen (`screenshots.txt`).
