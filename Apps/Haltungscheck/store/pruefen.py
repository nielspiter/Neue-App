#!/usr/bin/env python3
"""Erzeugt Apps/Haltungscheck/store/<lang>.md und prüft die Apple-Grenzen."""
import pathlib, re, sys

OUT = pathlib.Path(__file__).resolve().parent
EULA = "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"
PRIVACY = "https://nielspiter.github.io/Neue-App/haltungscheck/privacy.html"
LIMITS = {"name": 30, "subtitle": 30, "promo": 170, "keywords": 100, "description": 4000, "whatsnew": 4000}
BANNED = ["hevy", "strong", "fitbod", "jefit", "ladder", "chatgpt", "openai", "best", "#1", "nr. 1", "beste",
          "meilleur", "mejor", "migliore", "melhor", "beste", "najlepsz"]

T = {}

T["de"] = dict(
    lang="Deutsch (de-DE)",
    name="Setfolio – Trainingstagebuch",
    subtitle="Krafttraining ohne Konto",
    promo="Sätze, kg und Wiederholungen in wenigen Tipps eintragen, den Vorwert vom letzten Mal sehen, die Pausen-Uhr nutzen. Ganzer Verlauf immer gratis, ohne Konto.",
    keywords="gym,fitness,workout,kraftsport,hantel,muskelaufbau,pausentimer,trainingsplan,übungen,technik,log",
    description=f"""Setfolio ist ein Trainingstagebuch für Krafttraining, ohne Trainer und ohne Konto. Du trägst Sätze, Gewicht und Wiederholungen in wenigen Tipps ein, siehst, was du letztes Mal geschafft hast, und behältst deinen Fortschritt im Blick.

TRAINING EINTRAGEN
• Leeres Training mit einem Tipp starten oder eine Routine öffnen.
• Je Satz: Vorwert vom letzten Mal, kg, Wiederholungen, Haken. Ein Tipp auf den Vorwert übernimmt ihn.
• Satz-Arten: Aufwärmen, normal, Drop-Satz, bis zum Versagen.
• Die Pausen-Uhr startet nach dem Haken, ±15 Sekunden, auf Wunsch mit Mitteilung; die Pausenzeit stellst du je Übung ein.
• „Steigern?“: Hast du letztes Mal alle Sätze geschafft, schlägt Setfolio etwas mehr vor und nennt den Grund.
• Ein laufendes Training bleibt erhalten, auch wenn du die App schließt.

ROUTINEN UND ÜBUNGEN
• Eigene Routinen, sortiert in Ordnern.
• 6 Einsteiger-Pläne, z. B. Ganzkörper, zu Hause ohne Geräte oder Geräte-Zirkel.
• 120 Übungen mit Suche und Filter nach Muskelgruppe und Gerät, je Übung eine kurze Anleitung, dazu eigene Übungen.

FORTSCHRITT
• Verlauf aller Trainings mit Wochen-Serie und Kalender.
• Statistik: Volumen, Dauer, Wiederholungen und Trainings je Woche, Sätze je Muskelgruppe, persönliche Rekorde mit Datum.
• Körpergewicht, Körperfett und Umfänge (Taille, Brust, Hüfte, Arm, Bein) mit Verlauf.
• Daten sichern und wieder einlesen, Trainings als Tabelle (CSV) exportieren.

TECHNIK PRÜFEN
Auf der Übungs-Seite gibt es den Reiter „Technik“ für Kniebeuge, Kreuzheben, Liegestütz, Unterarmstütz, Ausfallschritt und Schulterdrücken:
• Video-Check: Das iPhone schätzt die Gelenkwinkel über die Bewegung und zählt Wiederholungen. Das Video wird nur auf dem iPhone ausgewertet. Immer gratis.
• Du siehst, welche geschätzten Winkel außerhalb des Zielbereichs liegen, und speicherst das Ergebnis in deinem Technik-Verlauf.
• Grenze: Das Video zeigt nur Winkel aus einem Blickwinkel. Einen runden Rücken oder einknickende Knie erkennt es nicht.

DATENSCHUTZ
Kein Konto. Tagebuch, Verlauf und Videos bleiben auf deinem iPhone. Die App überträgt keine Fotos oder Videos. Keine Werbung, kein Tracking. Alle Daten löschst du unter Ich → Einstellungen.

GRATIS UND ABO
Immer gratis: Trainings eintragen, der ganze Verlauf und alle Diagramme, alle Einsteiger-Pläne, 3 eigene Routinen, 7 eigene Übungen und der Video-Check.
Das Abo schaltet unbegrenzt eigene Routinen und Übungen frei: 2,99 € im Monat oder 21,99 € im Jahr mit 7 Tagen gratis. In anderen Ländern zeigt der App Store den Preis in deiner Währung.
Die Zahlung läuft über deine Apple-ID. Das Abo verlängert sich automatisch, wenn du es nicht mindestens 24 Stunden vor Ende des Zeitraums kündigst. Kündigen kannst du jederzeit in den iPhone-Einstellungen unter deinem Namen → Abonnements.

Nutzungsbedingungen (Apple-Standard-EULA): {EULA}
Datenschutz: {PRIVACY}

Setfolio ist ab 16 Jahren. Die App gibt Hinweise zur Technik und ersetzt keine Trainerin, keinen Trainer und keine medizinische Beratung. Bei Schmerzen brich die Übung ab.""",
    whatsnew="Die erste Version von Setfolio: Training schnell eintragen mit Vorwert und Pausen-Uhr, Routinen und Einsteiger-Pläne, Statistik, Kalender und Rekorde, dazu der Technik-Check per Video direkt auf dem iPhone.",
)

T["en"] = dict(
    lang="English (en-US / en-GB)",
    name="Setfolio – Workout Log",
    subtitle="Strength training, no account",
    promo="Log sets, kg and reps in a few taps, see last time's numbers and run a rest timer. Your full history is always free, with no account.",
    keywords="gym,fitness,lifting,weightlifting,tracker,planner,routine,rest,timer,technique,progress,diary,sets",
    description=f"""Setfolio is a training log for strength training, without a coach and without an account. Log sets, weight and reps in a few taps, see what you did last time and keep an eye on your progress.

LOG YOUR WORKOUT
• Start an empty workout with one tap or open a routine.
• Each set: last time's numbers, kg, reps, check mark. Tap last time's numbers to copy them.
• Set types: warm-up, normal, drop set, to failure.
• The rest timer starts when you check off a set, ±15 seconds, with a notification if you like; set the rest time per exercise.
• "Go up?": if you hit every set last time, Setfolio suggests a little more and tells you why.
• A workout in progress is kept, even if you close the app.

ROUTINES AND EXERCISES
• Your own routines, sorted into folders.
• 6 beginner plans, e.g. full body, at home with no equipment, or a machine circuit.
• 120 exercises with search and filters for muscle group and equipment, a short how-to for each, plus your own exercises.

PROGRESS
• History of all workouts with weekly streak and calendar.
• Statistics: volume, duration, reps and workouts per week, sets per muscle group, personal records with dates.
• Track body weight, body fat and measurements (waist, chest, hips, arm, thigh).
• Back up and restore your data, export workouts as a table (CSV).

CHECK YOUR TECHNIQUE
The exercise page has a "Technique" tab for squat, deadlift, push-up, forearm plank, lunge and overhead press:
• Video check: your iPhone estimates joint angles across the movement and counts reps. The video is analysed only on your iPhone. Always free.
• See which estimated angles fall outside the target range and save the result to your technique history.
• Limit: the video only shows angles from one viewpoint. It cannot detect a rounded back or knees caving in.

PRIVACY
No account. Your log, history and videos stay on your iPhone. The app does not send any photos or videos. No ads, no tracking. Delete all data under Me → Settings.

FREE AND SUBSCRIPTION
Always free: logging workouts, your full history and all charts, all beginner plans, 3 own routines, 7 own exercises and the video check.
The subscription unlocks unlimited own routines and exercises: €2.99 a month or €21.99 a year with a 7-day free trial. In other countries the App Store shows the price in your currency.
Payment is charged to your Apple ID. The subscription renews automatically unless you cancel at least 24 hours before the end of the current period. Cancel anytime in iPhone Settings → your name → Subscriptions.

Terms of use (Apple standard EULA): {EULA}
Privacy policy: {PRIVACY}

Setfolio is for ages 16 and up. It gives pointers on technique and does not replace a coach or medical advice. If something hurts, stop the exercise.""",
    whatsnew="The first version of Setfolio: fast workout logging with last time's numbers and a rest timer, routines and beginner plans, statistics, calendar and records, plus the technique check by video, right on your iPhone.",
)

T["fr"] = dict(
    lang="Français (fr-FR)",
    name="Setfolio – Carnet de muscu",
    subtitle="Musculation, sans compte",
    promo="Note séries, kg et répétitions en quelques touches, retrouve tes valeurs de la dernière fois, lance le repos. Historique complet toujours gratuit, sans compte.",
    keywords="salle,fitness,entraînement,poids,haltères,force,programme,minuteur,repos,séance,technique,suivi",
    description=f"""Setfolio est un carnet d’entraînement pour la musculation, sans coach et sans compte. Tu notes séries, poids et répétitions en quelques touches, tu vois ce que tu as fait la dernière fois et tu suis tes progrès.

NOTER TA SÉANCE
• Lance une séance vide d’une touche ou ouvre une routine.
• Pour chaque série : valeurs de la dernière fois, kg, répétitions, coche. Une touche sur les valeurs précédentes les reprend.
• Types de série : échauffement, normale, série dégressive, jusqu’à l’échec.
• Le minuteur de repos démarre quand tu coches une série, ±15 secondes, avec une notification si tu veux ; le temps de repos se règle par exercice.
• « Augmenter ? » : si tu as réussi toutes les séries la dernière fois, Setfolio propose un peu plus et explique pourquoi.
• Une séance en cours est conservée, même si tu fermes l’app.

ROUTINES ET EXERCICES
• Tes propres routines, rangées dans des dossiers.
• 6 programmes débutant, p. ex. full body, à la maison sans matériel ou circuit machines.
• 120 exercices avec recherche et filtres par groupe musculaire et par matériel, une courte explication pour chacun, plus tes propres exercices.

PROGRÈS
• Historique de toutes les séances avec série de semaines et calendrier.
• Statistiques : volume, durée, répétitions et séances par semaine, séries par groupe musculaire, records personnels avec date.
• Suivi du poids, de la masse grasse et des mensurations (taille, poitrine, hanches, bras, cuisse).
• Sauvegarde et restauration des données, export des séances en tableau (CSV).

VÉRIFIER TA TECHNIQUE
La page d’un exercice a un onglet « Technique » pour le squat, le soulevé de terre, la pompe, la planche sur les avant-bras, la fente et le développé militaire :
• Contrôle vidéo : l’iPhone estime les angles des articulations pendant le mouvement et compte les répétitions. La vidéo est analysée uniquement sur ton iPhone. Toujours gratuit.
• Tu vois quels angles estimés sont hors de la zone cible et tu enregistres le résultat dans ton historique technique.
• Limite : la vidéo ne montre que des angles depuis un seul point de vue. Elle ne détecte ni un dos rond ni des genoux qui rentrent vers l’intérieur.

CONFIDENTIALITÉ
Aucun compte. Ton carnet, ton historique et tes vidéos restent sur ton iPhone. L’app n’envoie aucune photo ni vidéo. Pas de publicité, pas de pistage. Tu supprimes toutes tes données dans Moi → Réglages.

GRATUIT ET ABONNEMENT
Toujours gratuit : noter tes séances, tout l’historique et tous les graphiques, tous les programmes débutant, 3 routines perso, 7 exercices perso et le contrôle vidéo.
L’abonnement débloque routines et exercices perso illimités : 2,99 € par mois ou 21,99 € par an avec 7 jours gratuits. Dans d’autres pays, l’App Store affiche le prix dans ta devise.
Le paiement est débité de ton identifiant Apple. L’abonnement se renouvelle automatiquement sauf si tu le résilies au moins 24 heures avant la fin de la période en cours. Résiliable à tout moment dans les Réglages de l’iPhone → ton nom → Abonnements.

Conditions d’utilisation (CLUF standard d’Apple) : {EULA}
Confidentialité : {PRIVACY}

Setfolio est destiné aux personnes de 16 ans et plus. L’app donne des conseils de technique et ne remplace ni un coach ni un avis médical. En cas de douleur, arrête l’exercice.""",
    whatsnew="Première version de Setfolio : noter ses séances rapidement avec valeurs précédentes et minuteur de repos, routines et programmes débutant, statistiques, calendrier et records, plus le contrôle de technique par vidéo, directement sur l’iPhone.",
)

T["es"] = dict(
    lang="Español (es-ES)",
    name="Setfolio – Diario de gym",
    subtitle="Entreno de fuerza sin cuenta",
    promo="Apunta series, kg y repeticiones en pocos toques, mira tus valores de la última vez y usa el temporizador de descanso. Historial completo siempre gratis, sin cuenta.",
    keywords="gimnasio,fitness,pesas,musculación,rutina,entrenamiento,descanso,temporizador,técnica,ejercicios",
    description=f"""Setfolio es un diario de entrenamiento de fuerza, sin entrenador y sin cuenta. Apuntas series, peso y repeticiones en pocos toques, ves lo que hiciste la última vez y sigues tu progreso.

APUNTA TU ENTRENO
• Empieza un entreno vacío con un toque o abre una rutina.
• En cada serie: valores de la última vez, kg, repeticiones, marca. Un toque en los valores anteriores los copia.
• Tipos de serie: calentamiento, normal, drop set, al fallo.
• El temporizador de descanso arranca al marcar una serie, ±15 segundos, con aviso si quieres; el descanso se ajusta por ejercicio.
• «¿Subir?»: si la última vez completaste todas las series, Setfolio propone un poco más y te dice por qué.
• Un entreno en curso se conserva aunque cierres la app.

RUTINAS Y EJERCICIOS
• Tus propias rutinas, ordenadas en carpetas.
• 6 planes para principiantes, p. ej. cuerpo completo, en casa sin material o circuito de máquinas.
• 120 ejercicios con búsqueda y filtros por grupo muscular y material, una breve guía para cada uno, además de tus propios ejercicios.

PROGRESO
• Historial de todos los entrenos con racha semanal y calendario.
• Estadísticas: volumen, duración, repeticiones y sesiones por semana, series por grupo muscular, récords personales con fecha.
• Registro de peso, grasa corporal y medidas (cintura, pecho, cadera, brazo, muslo).
• Guarda y recupera tus datos, exporta los entrenos como tabla (CSV).

REVISA TU TÉCNICA
La página de cada ejercicio tiene la pestaña «Técnica» para sentadilla, peso muerto, flexión, plancha de antebrazos, zancada y press militar:
• Revisión por vídeo: el iPhone estima los ángulos de las articulaciones durante el movimiento y cuenta las repeticiones. El vídeo se analiza solo en tu iPhone. Siempre gratis.
• Ves qué ángulos estimados quedan fuera de la zona objetivo y guardas el resultado en tu historial de técnica.
• Límite: el vídeo solo muestra ángulos desde un punto de vista. No detecta la espalda redondeada ni las rodillas que se van hacia dentro.

PRIVACIDAD
Sin cuenta. Tu diario, tu historial y tus vídeos se quedan en tu iPhone. La app no envía fotos ni vídeos. Sin anuncios, sin rastreo. Borras todos tus datos en Yo → Ajustes.

GRATIS Y SUSCRIPCIÓN
Siempre gratis: apuntar entrenos, todo el historial y todos los gráficos, todos los planes para principiantes, 3 rutinas propias, 7 ejercicios propios y la revisión por vídeo.
La suscripción desbloquea rutinas y ejercicios propios ilimitados: 2,99 € al mes o 21,99 € al año con 7 días gratis. En otros países, el App Store muestra el precio en tu moneda.
El pago se carga a tu Apple ID. La suscripción se renueva automáticamente salvo que la canceles al menos 24 horas antes del final del periodo actual. Cancela cuando quieras en Ajustes del iPhone → tu nombre → Suscripciones.

Condiciones de uso (EULA estándar de Apple): {EULA}
Privacidad: {PRIVACY}

Setfolio es para mayores de 16 años. Da indicaciones sobre la técnica y no sustituye a un entrenador ni el consejo médico. Si algo duele, detén el ejercicio.""",
    whatsnew="Primera versión de Setfolio: apunta tus entrenos rápido con los valores anteriores y temporizador de descanso, rutinas y planes para principiantes, estadísticas, calendario y récords, además de la revisión de técnica por vídeo, directamente en el iPhone.",
)

T["it"] = dict(
    lang="Italiano (it-IT)",
    name="Setfolio – Diario palestra",
    subtitle="Allenamento pesi senza account",
    promo="Segna serie, kg e ripetizioni in pochi tocchi, vedi i valori dell’ultima volta e usa il timer di recupero. Cronologia completa sempre gratis, senza account.",
    keywords="fitness,gym,bodybuilding,scheda,esercizi,recupero,timer,tecnica,progressi,forza,routine,muscoli",
    description=f"""Setfolio è un diario di allenamento per i pesi, senza personal trainer e senza account. Segni serie, peso e ripetizioni in pochi tocchi, vedi cosa hai fatto l’ultima volta e tieni d’occhio i tuoi progressi.

SEGNA IL TUO ALLENAMENTO
• Avvia un allenamento vuoto con un tocco o apri una routine.
• Per ogni serie: valori dell’ultima volta, kg, ripetizioni, spunta. Un tocco sui valori precedenti li riprende.
• Tipi di serie: riscaldamento, normale, drop set, a cedimento.
• Il timer di recupero parte quando spunti una serie, ±15 secondi, con notifica se vuoi; il recupero si imposta per esercizio.
• «Aumentare?»: se l’ultima volta hai completato tutte le serie, Setfolio propone un po’ di più e ti dice perché.
• Un allenamento in corso resta salvato anche se chiudi l’app.

ROUTINE ED ESERCIZI
• Le tue routine, ordinate in cartelle.
• 6 programmi per principianti, ad es. total body, a casa senza attrezzi o circuito alle macchine.
• 120 esercizi con ricerca e filtri per gruppo muscolare e attrezzo, una breve guida per ognuno, più i tuoi esercizi.

PROGRESSI
• Cronologia di tutti gli allenamenti con serie di settimane e calendario.
• Statistiche: volume, durata, ripetizioni e allenamenti a settimana, serie per gruppo muscolare, record personali con data.
• Annota peso, massa grassa e circonferenze (vita, petto, fianchi, braccio, coscia).
• Backup e ripristino dei dati, esportazione degli allenamenti come tabella (CSV).

CONTROLLA LA TECNICA
La pagina di ogni esercizio ha la scheda «Tecnica» per squat, stacco da terra, piegamenti, plank sugli avambracci, affondi e lento avanti:
• Controllo video: l’iPhone stima gli angoli delle articolazioni durante il movimento e conta le ripetizioni. Il video viene analizzato solo sul tuo iPhone. Sempre gratis.
• Vedi quali angoli stimati sono fuori dalla zona obiettivo e salvi il risultato nella tua cronologia della tecnica.
• Limite: il video mostra solo angoli da un punto di vista. Non riconosce una schiena curva né le ginocchia che cedono verso l’interno.

PRIVACY
Nessun account. Diario, cronologia e video restano sul tuo iPhone. L’app non invia foto né video. Niente pubblicità, niente tracciamento. Elimini tutti i dati in Io → Impostazioni.

GRATIS E ABBONAMENTO
Sempre gratis: segnare gli allenamenti, tutta la cronologia e tutti i grafici, tutti i programmi per principianti, 3 routine personali, 7 esercizi personali e il controllo video.
L’abbonamento sblocca routine ed esercizi personali illimitati: 2,99 € al mese o 21,99 € all’anno con 7 giorni gratis. In altri Paesi l’App Store mostra il prezzo nella tua valuta.
Il pagamento viene addebitato sul tuo ID Apple. L’abbonamento si rinnova automaticamente se non lo disdici almeno 24 ore prima della fine del periodo in corso. Puoi disdire in qualsiasi momento in Impostazioni dell’iPhone → il tuo nome → Abbonamenti.

Condizioni d’uso (EULA standard di Apple): {EULA}
Privacy: {PRIVACY}

Setfolio è per persone dai 16 anni in su. Dà indicazioni sulla tecnica e non sostituisce un personal trainer né un consulto medico. Se senti dolore, interrompi l’esercizio.""",
    whatsnew="Prima versione di Setfolio: segna gli allenamenti in fretta con i valori precedenti e il timer di recupero, routine e programmi per principianti, statistiche, calendario e record, più il controllo della tecnica con video, direttamente sull’iPhone.",
)

T["pt"] = dict(
    lang="Português (pt-PT)",
    name="Setfolio – Diário de treino",
    subtitle="Musculação, sem conta",
    promo="Regista séries, kg e repetições em poucos toques, vê os valores da última vez e usa o temporizador de descanso. Histórico completo sempre grátis, sem conta.",
    keywords="ginásio,fitness,pesos,força,rotina,exercícios,descanso,temporizador,técnica,progresso,halteres",
    description=f"""O Setfolio é um diário de treino de força, sem treinador e sem conta. Registas séries, peso e repetições em poucos toques, vês o que fizeste da última vez e acompanhas o teu progresso.

REGISTA O TEU TREINO
• Começa um treino vazio com um toque ou abre uma rotina.
• Em cada série: valores da última vez, kg, repetições, visto. Um toque nos valores anteriores copia-os.
• Tipos de série: aquecimento, normal, drop set, até à falha.
• O temporizador de descanso arranca quando marcas uma série, ±15 segundos, com notificação se quiseres; o tempo de descanso define-se por exercício.
• «Subir?»: se da última vez completaste todas as séries, o Setfolio sugere um pouco mais e diz porquê.
• Um treino em curso fica guardado, mesmo que feches a app.

ROTINAS E EXERCÍCIOS
• As tuas rotinas, organizadas em pastas.
• 6 planos para principiantes, p. ex. corpo inteiro, em casa sem equipamento ou circuito de máquinas.
• 120 exercícios com pesquisa e filtros por grupo muscular e equipamento, um guia curto para cada um, e ainda os teus próprios exercícios.

PROGRESSO
• Histórico de todos os treinos com sequência semanal e calendário.
• Estatísticas: volume, duração, repetições e treinos por semana, séries por grupo muscular, recordes pessoais com data.
• Registo de peso, gordura corporal e medidas (cintura, peito, anca, braço, coxa).
• Guarda e recupera os teus dados, exporta os treinos como tabela (CSV).

VERIFICA A TUA TÉCNICA
A página de cada exercício tem o separador «Técnica» para agachamento, peso morto, flexões, prancha de antebraços, afundos e press militar:
• Verificação por vídeo: o iPhone estima os ângulos das articulações ao longo do movimento e conta as repetições. O vídeo é analisado apenas no teu iPhone. Sempre grátis.
• Vês que ângulos estimados ficam fora da zona-alvo e guardas o resultado no teu histórico de técnica.
• Limite: o vídeo só mostra ângulos de um ponto de vista. Não deteta costas arredondadas nem joelhos a fugir para dentro.

PRIVACIDADE
Sem conta. O teu diário, o histórico e os vídeos ficam no teu iPhone. A app não envia fotos nem vídeos. Sem anúncios, sem rastreio. Apagas todos os dados em Eu → Definições.

GRÁTIS E SUBSCRIÇÃO
Sempre grátis: registar treinos, todo o histórico e todos os gráficos, todos os planos para principiantes, 3 rotinas próprias, 7 exercícios próprios e a verificação por vídeo.
A subscrição desbloqueia rotinas e exercícios próprios ilimitados: 2,99 € por mês ou 21,99 € por ano com 7 dias grátis. Noutros países, a App Store mostra o preço na tua moeda.
O pagamento é cobrado no teu ID Apple. A subscrição renova-se automaticamente, a menos que a canceles pelo menos 24 horas antes do fim do período atual. Cancela quando quiseres em Definições do iPhone → o teu nome → Subscrições.

Termos de utilização (EULA padrão da Apple): {EULA}
Privacidade: {PRIVACY}

O Setfolio destina-se a maiores de 16 anos. Dá indicações sobre a técnica e não substitui um treinador nem aconselhamento médico. Se sentires dor, para o exercício.""",
    whatsnew="Primeira versão do Setfolio: regista treinos depressa com os valores anteriores e temporizador de descanso, rotinas e planos para principiantes, estatísticas, calendário e recordes, e ainda a verificação da técnica por vídeo, diretamente no iPhone.",
)

T["nl"] = dict(
    lang="Nederlands (nl-NL)",
    name="Setfolio – Trainingslogboek",
    subtitle="Krachttraining zonder account",
    promo="Noteer sets, kg en herhalingen in een paar tikken, zie je waarden van vorige keer en gebruik de rusttimer. Je volledige geschiedenis is altijd gratis, zonder account.",
    keywords="gym,fitness,sportschool,gewichten,schema,oefeningen,rust,timer,techniek,voortgang,routine,dagboek",
    description=f"""Setfolio is een trainingslogboek voor krachttraining, zonder trainer en zonder account. Je noteert sets, gewicht en herhalingen in een paar tikken, ziet wat je vorige keer deed en houdt je voortgang bij.

JE WORKOUT NOTEREN
• Start een lege workout met één tik of open een routine.
• Per set: waarden van vorige keer, kg, herhalingen, vinkje. Tik op de vorige waarden om ze over te nemen.
• Soorten sets: warming-up, normaal, dropset, tot falen.
• De rusttimer start zodra je een set afvinkt, ±15 seconden, met een melding als je wilt; de rusttijd stel je per oefening in.
• ‘Omhoog?’: haalde je vorige keer alle sets, dan stelt Setfolio iets meer voor en zegt waarom.
• Een lopende workout blijft bewaard, ook als je de app sluit.

ROUTINES EN OEFENINGEN
• Je eigen routines, geordend in mappen.
• 6 schema’s voor beginners, bijv. full body, thuis zonder materiaal of een machinecircuit.
• 120 oefeningen met zoeken en filters op spiergroep en materiaal, een korte uitleg per oefening, plus je eigen oefeningen.

VOORTGANG
• Geschiedenis van alle workouts met weekreeks en kalender.
• Statistieken: volume, duur, herhalingen en trainingen per week, sets per spiergroep, persoonlijke records met datum.
• Gewicht, vetpercentage en omtrekken bijhouden (taille, borst, heupen, arm, dijbeen).
• Back-up maken en terugzetten, workouts exporteren als tabel (CSV).

JE TECHNIEK CONTROLEREN
De pagina van een oefening heeft een tabblad ‘Techniek’ voor squat, deadlift, push-up, onderarmplank, lunge en overhead press:
• Videocheck: je iPhone schat de gewrichtshoeken tijdens de beweging en telt herhalingen. De video wordt alleen op je iPhone geanalyseerd. Altijd gratis.
• Je ziet welke geschatte hoeken buiten het doelbereik liggen en bewaart het resultaat in je techniekgeschiedenis.
• Grens: de video toont alleen hoeken vanuit één kijkhoek. Een ronde rug of naar binnen knikkende knieën herkent hij niet.

PRIVACY
Geen account. Je logboek, geschiedenis en video’s blijven op je iPhone. De app verstuurt geen foto’s of video’s. Geen advertenties, geen tracking. Alle gegevens wis je via Ik → Instellingen.

GRATIS EN ABONNEMENT
Altijd gratis: workouts noteren, je volledige geschiedenis en alle grafieken, alle beginnersschema’s, 3 eigen routines, 7 eigen oefeningen en de videocheck.
Het abonnement ontgrendelt onbeperkt eigen routines en oefeningen: € 2,99 per maand of € 21,99 per jaar met 7 dagen gratis. In andere landen toont de App Store de prijs in jouw valuta.
De betaling wordt via je Apple ID in rekening gebracht. Het abonnement wordt automatisch verlengd, tenzij je het minstens 24 uur voor het einde van de lopende periode opzegt. Opzeggen kan altijd in Instellingen op je iPhone → je naam → Abonnementen.

Gebruiksvoorwaarden (standaard-EULA van Apple): {EULA}
Privacy: {PRIVACY}

Setfolio is voor mensen vanaf 16 jaar. De app geeft aanwijzingen over techniek en vervangt geen trainer en geen medisch advies. Doet iets pijn, stop dan met de oefening.""",
    whatsnew="De eerste versie van Setfolio: snel workouts noteren met de waarden van vorige keer en een rusttimer, routines en beginnersschema’s, statistieken, kalender en records, plus de techniekcheck met video, direct op je iPhone.",
)

T["pl"] = dict(
    lang="Polski (pl-PL)",
    name="Setfolio – Dziennik treningów",
    subtitle="Trening siłowy bez konta",
    promo="Zapisuj serie, kg i powtórzenia w kilku dotknięciach, sprawdzaj wyniki z ostatniego razu i korzystaj z minutnika przerwy. Pełna historia zawsze za darmo, bez konta.",
    keywords="siłownia,fitness,ciężary,ćwiczenia,przerwa,minutnik,technika,postęp,rutyna,mięśnie,hantle",
    description=f"""Setfolio to dziennik treningu siłowego, bez trenera i bez konta. Zapisujesz serie, ciężar i powtórzenia w kilku dotknięciach, widzisz, co zrobiłeś ostatnio, i śledzisz swoje postępy.

ZAPISZ TRENING
• Zacznij pusty trening jednym dotknięciem albo otwórz rutynę.
• W każdej serii: wynik z ostatniego razu, kg, powtórzenia, odhaczenie. Dotknięcie poprzedniego wyniku go przepisuje.
• Rodzaje serii: rozgrzewka, normalna, drop set, do upadku.
• Minutnik przerwy startuje po odhaczeniu serii, ±15 sekund, z powiadomieniem, jeśli chcesz; czas przerwy ustawiasz dla każdego ćwiczenia.
• „Więcej?”: jeśli ostatnio zaliczyłeś wszystkie serie, Setfolio proponuje trochę więcej i mówi dlaczego.
• Trwający trening zostaje zapisany, nawet gdy zamkniesz aplikację.

RUTYNY I ĆWICZENIA
• Własne rutyny, uporządkowane w folderach.
• 6 planów dla początkujących, np. całe ciało, w domu bez sprzętu albo obwód na maszynach.
• 120 ćwiczeń z wyszukiwaniem i filtrami grup mięśni i sprzętu, krótka instrukcja do każdego, do tego własne ćwiczenia.

POSTĘPY
• Historia wszystkich treningów z serią tygodni i kalendarzem.
• Statystyki: objętość, czas, powtórzenia i treningi na tydzień, serie na grupę mięśni, rekordy osobiste z datą.
• Zapisywanie masy ciała, tkanki tłuszczowej i obwodów (talia, klatka, biodra, ramię, udo).
• Kopia zapasowa i jej wczytanie, eksport treningów jako tabela (CSV).

SPRAWDŹ TECHNIKĘ
Strona ćwiczenia ma kartę „Technika” dla przysiadu, martwego ciągu, pompki, deski na przedramionach, wykroku i wyciskania nad głowę:
• Sprawdzenie z wideo: iPhone szacuje kąty w stawach w trakcie ruchu i liczy powtórzenia. Wideo jest analizowane tylko na Twoim iPhonie. Zawsze za darmo.
• Widzisz, które szacowane kąty są poza zakresem docelowym, i zapisujesz wynik w historii techniki.
• Ograniczenie: wideo pokazuje tylko kąty z jednej perspektywy. Nie rozpozna zaokrąglonych pleców ani kolan uciekających do środka.

PRYWATNOŚĆ
Bez konta. Dziennik, historia i filmy zostają na Twoim iPhonie. Aplikacja nie wysyła zdjęć ani filmów. Bez reklam, bez śledzenia. Wszystkie dane usuniesz w Ja → Ustawienia.

ZA DARMO I SUBSKRYPCJA
Zawsze za darmo: zapisywanie treningów, cała historia i wszystkie wykresy, wszystkie plany dla początkujących, 3 własne rutyny, 7 własnych ćwiczeń i sprawdzenie z wideo.
Subskrypcja odblokowuje nieograniczone własne rutyny i ćwiczenia: 2,99 € miesięcznie lub 21,99 € rocznie z 7 dniami za darmo. W innych krajach, także w Polsce, App Store pokazuje cenę w Twojej walucie.
Płatność jest pobierana z Twojego Apple ID. Subskrypcja odnawia się automatycznie, jeśli nie anulujesz jej co najmniej 24 godziny przed końcem bieżącego okresu. Anulować możesz w każdej chwili w Ustawieniach iPhone’a → Twoje imię i nazwisko → Subskrypcje.

Warunki korzystania (standardowa umowa EULA Apple): {EULA}
Prywatność: {PRIVACY}

Setfolio jest dla osób od 16 lat. Daje wskazówki dotyczące techniki i nie zastępuje trenera ani porady lekarskiej. Jeśli coś boli, przerwij ćwiczenie.""",
    whatsnew="Pierwsza wersja Setfolio: szybkie zapisywanie treningów z wynikiem z ostatniego razu i minutnikiem przerwy, rutyny i plany dla początkujących, statystyki, kalendarz i rekordy, a także sprawdzanie techniki z wideo, bezpośrednio na iPhonie.",
)

HEAD = [("name", "Name"), ("subtitle", "Untertitel / Subtitle"), ("promo", "Werbetext / Promotional text"),
        ("keywords", "Schlüsselwörter / Keywords"), ("description", "Beschreibung / Description"),
        ("whatsnew", "Neu in 1.0 / What's New in 1.0")]

def trim(desc):
    lines = desc.split("\n"); out = []; sec = 0; bullet = 0
    for l in lines:
        if l and l.upper() == l and not l.startswith("•") and len(l) > 3:
            sec += 1; bullet = 0
        if l.startswith("•"):
            bullet += 1
            if sec == 1 and bullet in (3, 6):
                continue
        out.append(l)
    return "\n".join(out)

for _t in T.values():
    _t["description"] = trim(_t["description"])

def check(code, t):
    errs = []
    for k, lim in LIMITS.items():
        if len(t[k]) > lim:
            errs.append(f"{code} {k}: {len(t[k])} > {lim}")
    kw = t["keywords"]
    if ", " in kw or " ," in kw:
        errs.append(f"{code}: Leerzeichen an Komma")
    if len(kw.encode("utf-8")) > 100:
        errs.append(f"{code}: keywords {len(kw.encode())} Bytes > 100")
    name_words = {w.lower() for w in re.split(r"[\s–\-]+", t["name"]) if w}
    words = [w.lower() for w in kw.split(",")]
    if len(set(words)) != len(words):
        errs.append(f"{code}: doppeltes Stichwort")
    for w in words:
        if w in name_words or "satzbuch" in w:
            errs.append(f"{code}: Stichwort '{w}' steht im Namen")
    blob = " ".join(t[k] for k in LIMITS).lower()
    for b in BANNED:
        if re.search(r"(?<![a-zäöüß])" + re.escape(b) + r"(?![a-zäöüß])", blob):
            errs.append(f"{code}: verbotenes Wort '{b}'")
    if PRIVACY not in t["description"] or EULA not in t["description"]:
        errs.append(f"{code}: Links fehlen")
    return errs

all_errs = []
summary = []
for code, t in T.items():
    all_errs += check(code, t)
    counts = {k: len(t[k]) for k in LIMITS}
    kwb = len(t["keywords"].encode("utf-8"))
    line = (f"Name {counts['name']}/30 · Untertitel {counts['subtitle']}/30 · Werbetext {counts['promo']}/170 · "
            f"Schlüsselwörter {counts['keywords']}/100 Zeichen ({kwb} Bytes UTF-8) · Beschreibung {counts['description']}/4000 · "
            f"Neu in 1.0 {counts['whatsnew']}/4000")
    summary.append(f"{code}: {line}")
    md = [f"# Setfolio: App-Store-Texte, {t['lang']}", "",
          "Entwurf vom 14.12.2026 für Version 1.0, Stand 16.12.2026: ohne KI-Foto-Prüfung, nur Video-Prüfung auf dem iPhone (App-Ordner `Apps/Haltungscheck`, Bundle `com.nielspiter.haltungscheck`). "
          "Noch nicht in App Store Connect eingetragen. Texte unverändert aus den Kästen kopieren.", ""]
    for k, h in HEAD:
        md += [f"## {h}", "", "```text", t[k], "```", ""]
    md += ["## Zeichenzahlen / Character counts", "",
           "Nachgezählt mit Python (`len()`, Unicode-Zeichen); Grenzen von Apple in Klammern.", "",
           line, ""]
    (OUT / f"{code}.md").write_text("\n".join(md), encoding="utf-8")

print("\n".join(summary))
if all_errs:
    print("FEHLER:\n" + "\n".join(all_errs)); sys.exit(1)
print("Alle Grenzen eingehalten.")
