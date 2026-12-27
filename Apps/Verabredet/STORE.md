# PlanDuo (Ordner Verabredet): Store-Paket (Entwurf, Stand 18.12.2026)

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11), nach den Hürden H1–H5 (SOLL.md 13)
und mit dem Ja des Inhabers. Name: **PlanDuo** (entschieden 15.12., Markenprüfung offen, Ersatz Randevo); im Text steht `{Name}`, damit ein Wechsel eine Ersetzung ist.

Regeln für diesen Text:
- Keine Versprechen über Mitgliederzahlen, Erfolgsquoten oder „echte Menschen garantiert“. Die Echtheits-Prüfung ist eine Foto-KI und kann irren.
- Solange der Server fehlt, ist die App eine Testfassung mit Beispiel-Dienst: kein Store-Text vor dem Server-Betrieb. Bis dahin ist auch Plus gesperrt (`AppRecipe.plusIsForSale = false`); die Plus-Absätze unten gelten erst danach.
- Datenschutz wie im Datenblatt (`SOLL.md` 10): Fotos gehen nur zur Prüfung an den KI-Dienst; nie pauschal „alles bleibt auf dem iPhone“.
- Keine fremden App-Namen, keine Markennamen in Stichwörtern (Richtlinie 2.3.7). Keine festen Preise vor dem Abgleich in App Store Connect.
- Apple 4.3(b): Prüfnotiz (unten) erklärt den eigenen Ansatz. 1.2: Melden, Blockieren, Kontakt in der App.
- Längen: Name/Untertitel ≤ 30, Werbetext ≤ 170, Stichwörter ≤ 100 Zeichen (vor dem Einreichen mit `len()` nachzählen).

## Botschaften gegen die Ärgernisse im Markt

| Ärgernis | Unsere Aussage | Darf stehen, weil |
| --- | --- | --- |
| Wisch-Müdigkeit, endlose Chats | „Erst der Plan, dann die Person. Gespräche nur mit Termin.“ | `ChatRule`, Woche statt Stapel |
| Massen-Anschreiben | „Ein paar Anfragen pro Woche, jede mit einem Satz.“ | `Quota`, `ApplicationText` (200 Zeichen) |
| Fakes, Filter | „Echtheits-Prüfung per Selfie, ehrlich mit Sicherheitsstufe.“ | Rezept `verabredet`, Prüf-Protokoll |
| Bezahlte Sichtbarkeit, teure Stufen | „Niemand kann sich nach oben kaufen. Kein Wochenabo.“ | kein Boost im Code, nur Jahr/Monat |
| Unsicherheit beim ersten Treffen | „Treffen-Begleiter: Zeit und Stadtteil teilen, Rückmelde-Erinnerung.“ | `Companion`, `CheckIn` |

> FR, ES, IT, PT, NL, PL: von Claude übersetzt, Muttersprachler-Prüfung empfohlen (FUER_NIELS_AM_ENDE.md).

## Deutsch

**Name:** {Name}: Erst der Plan

**Untertitel (27):** Echte Treffen statt Wischen

**Werbetext (153):** Schlagen Sie ein echtes Treffen vor – Flohmarkt am Samstag, Lesung am Donnerstag. Wer mitwill, fragt mit einem Satz an. Gespräche gibt es nur mit Termin.

**Stichwörter (92):** partnersuche,dating,treffen,kennenlernen,singles,date,verabredung,ernst,beziehung,wochenende

**Beschreibung:**
{Name} dreht die Partnersuche um: Zuerst steht der Plan, dann kommt die Person.

DIE WOCHE
Statt eines Stapels aus Gesichtern sehen Sie die Pläne der Woche in Ihrer Stadt, nach Tag geordnet: Uhrzeit, was, welcher Stadtteil. Die Person steht klein darunter.

VORSCHLAGEN AUF EINER SEITE
Was, wann, Stadtteil – alles ist schon vorausgewählt, oft reicht ein Tipp. Ihr Plan liest sich wie ein Satz: „Spaziergang im Park – am Sonntag um 14:00, 90 Minuten, Wieden. Wer kommt mit?“ Andere sehen Ihre Idee, die Zeit und den Stadtteil. Nach Ihrem Standort fragt die App nie.

ANFRAGEN MIT EINEM SATZ
Ein Satz, höchstens 200 Zeichen, warum Sie mitkommen möchten. Ein paar Anfragen pro Woche – das hält die Woche ruhig und ehrlich.

GESPRÄCH NUR MIT TERMIN
Ein Gespräch öffnet sich erst, wenn ein Treffen zugesagt ist, und schließt 48 Stunden danach, außer beide verlängern.

ECHTHEITS-PRÜFUNG UND FOTO-RAT
Ein Selfie wird mit Ihren ersten drei Profilfotos verglichen und auf starke Filter geprüft. Das Ergebnis zeigt, womit verglichen wurde und wie sicher die Prüfung ist. Der Foto-Rat sagt, ob Licht und Bildausschnitt passen, ohne Ihr Aussehen zu bewerten.

TREFFEN-BEGLEITER
Teilen Sie Zeit und Stadtteil mit einer Vertrauensperson und lassen Sie sich zwei Stunden nach Beginn erinnern, Bescheid zu geben.

SICHER UND FAIR
Melden und Blockieren mit drei Tipps, an jeder Person. Nur ab 18. Keine Werbung, kein Kauf von Sichtbarkeit. Für die Prüfung gehen Selfie und bis zu drei Profilfotos an einen KI-Dienst. Wir speichern sie nicht; der KI-Dienst kann Anfragen kurz vorhalten.

Gratis: 1 eigener Plan und 2 Anfragen pro Woche, Echtheits-Prüfung immer. {Name} Plus (Monat oder Jahr): 3 Pläne gleichzeitig, 5 Anfragen pro Woche, Foto-Rat jederzeit. Kein Wochenabo. Kündbar in den iPhone-Einstellungen.

**Prüfnotiz für Apple (4.3(b)):** Die App ist keine Profil-Wisch-App. Hauptobjekt ist ein Treffen-Vorschlag (Ort, Zeit, Aktivität); Anfragen sind ein Satz und wöchentlich begrenzt; Gespräche existieren nur für zugesagte Treffen und enden 48 h danach; Echtheits-Prüfung per Selfie-Vergleich; Treffen-Begleiter. Melden/Blockieren an jeder Person (1.2), Kontakt: Hilfeseite.

## English

**Name:** {Name}: Plan first

**Subtitle (28):** Real dates instead of swipes

**Promotional text (147):** Propose a real meeting – flea market on Saturday, a reading on Thursday. Whoever wants to join asks with one sentence. Chats only come with a date.

**Keywords (71):** dating,meet,singles,date,plans,relationship,weekend,serious,meetup,city

**Description:**
{Name} turns dating around: first the plan, then the person.

THE WEEKLY LIST
Instead of a stack of faces you see this week's plans in your city, sorted by day: time, what, which district. The person is shown small underneath.

PROPOSE ON ONE PAGE
What, when, district – everything is preselected, often one tap is enough. Your plan reads like a sentence. Others see your idea, the time and the district. The app never asks for your location.

ASK WITH ONE SENTENCE
One sentence, up to 200 characters, on why you'd like to come. A few requests per week keep the list calm and honest.

CHAT ONLY WITH A DATE
A conversation opens only once a meeting is agreed and closes 48 hours later unless you both extend it.

AUTHENTICITY CHECK AND PHOTO ADVICE
A selfie is compared with your first three profile photos and checked for strong filters. The result shows what was compared and how confident the check is. Photo advice tells you whether light and framing work – without rating your looks.

MEETING COMPANION
Share time and district with someone you trust and get a reminder two hours in to check in.

SAFE AND FAIR
Report and block in three taps, on every person. 18+ only. No ads, no buying visibility. For the check, your selfie and up to three profile photos go to an AI service. We don't store them; the AI service may keep requests briefly.

Free: 1 plan of your own and 2 requests per week, authenticity check always. {Name} Plus (monthly or yearly): 3 plans at once, 5 requests per week, photo advice any time. No weekly subscription. Cancel in iPhone Settings.

## Français

**Untertitel (25):** Des sorties, pas de swipe

**Werbetext (150):** Proposez une vraie sortie – brocante samedi, lecture jeudi. Qui veut venir le demande en une phrase. On ne discute qu’une fois le rendez-vous accepté.

**Stichwörter (78):** rencontre,dating,célibataires,sortie,rendez-vous,couple,week-end,sérieux,ville

**Beschreibung:**
{Name} inverse la rencontre : d’abord le plan, ensuite la personne.

LA SEMAINE EN UN COUP D’ŒIL
Au lieu d’une pile de visages, vous voyez les plans de la semaine dans votre ville, par jour : heure, activité, quartier.

PROPOSER SUR UNE PAGE
Quoi, quand, quel quartier – tout est présélectionné. Les autres voient votre idée, l’heure et le quartier. L’app ne demande jamais votre position.

DEMANDER EN UNE PHRASE
Une phrase, 200 caractères au plus. Quelques demandes par semaine gardent l’ambiance calme et honnête.

DISCUTER SEULEMENT AVEC UN RENDEZ-VOUS
La conversation s’ouvre quand la sortie est acceptée et se ferme 48 heures après.

VÉRIFICATION PAR SELFIE ET CONSEILS PHOTO
Un selfie est comparé à vos trois premières photos de profil. Les conseils photo parlent de lumière et de cadrage – jamais de votre apparence.

SÛR ET ÉQUITABLE
Signaler et bloquer en trois gestes, pour chaque personne. 18 ans et plus. Pas de pub, pas de visibilité achetée. Pour la vérification, le selfie et jusqu’à trois photos sont envoyés à un service d’IA. Nous ne les conservons pas ; le service d’IA peut garder brièvement les requêtes.

Gratuit : 1 plan et 2 demandes par semaine. {Name} Plus (mois ou année) : 3 plans, 5 demandes, conseils photo illimités. Pas d’abonnement hebdomadaire.

## Español

**Untertitel (26):** Citas reales, sin deslizar

**Werbetext (148):** Propón un plan real: mercadillo el sábado, lectura el jueves. Quien quiera venir se apunta con una frase. Solo se chatea cuando hay cita confirmada.

**Stichwörter (68):** citas,solteros,quedar,conocer,pareja,plan,fin de semana,serio,ciudad

**Beschreibung:**
{Name} le da la vuelta a las citas: primero el plan, después la persona.

LA SEMANA DE UN VISTAZO
En lugar de un montón de caras ves los planes de la semana en tu ciudad, por día: hora, actividad, barrio.

PROPONER EN UNA PÁGINA
Qué, cuándo, barrio: todo viene preseleccionado. Los demás ven tu idea, la hora y el barrio. La app nunca pide tu ubicación.

APUNTARSE CON UNA FRASE
Una frase de 200 caracteres como máximo. Pocas solicitudes por semana mantienen todo tranquilo y honesto.

CHAT SOLO CON CITA
La conversación se abre cuando se acepta el plan y se cierra 48 horas después.

COMPROBACIÓN CON SELFIE Y CONSEJO DE FOTOS
Un selfie se compara con tus tres primeras fotos de perfil. El consejo habla de luz y encuadre, nunca de tu aspecto.

SEGURO Y JUSTO
Denunciar y bloquear en tres toques, en cada persona. Solo mayores de 18. Sin anuncios, sin comprar visibilidad. Para la comprobación, el selfie y hasta tres fotos van a un servicio de IA. Nosotros no las guardamos; el servicio de IA puede conservar las solicitudes un tiempo breve.

Gratis: 1 plan y 2 solicitudes por semana. {Name} Plus (mes o año): 3 planes, 5 solicitudes, consejo de fotos siempre. Sin suscripción semanal.

## Italiano

**Untertitel (27):** Incontri veri, niente swipe

**Werbetext (149):** Proponi un incontro vero: mercatino sabato, lettura giovedì. Chi vuole venire lo chiede con una frase. Si chatta solo con un appuntamento confermato.

**Stichwörter (72):** incontri,single,appuntamento,conoscere,coppia,uscita,weekend,serio,città

**Beschreibung:**
{Name} capovolge gli incontri: prima il piano, poi la persona.

LA SETTIMANA IN UNA PAGINA
Invece di una pila di volti vedi i piani della settimana nella tua città, per giorno: ora, attività, quartiere.

PROPORRE IN UNA PAGINA
Cosa, quando, quartiere: tutto è già preselezionato. Gli altri vedono la tua idea, l’ora e il quartiere. L’app non chiede mai la tua posizione.

CHIEDERE CON UNA FRASE
Una frase, al massimo 200 caratteri. Poche richieste a settimana rendono tutto calmo e onesto.

CHAT SOLO CON APPUNTAMENTO
La conversazione si apre quando l’incontro è accettato e si chiude 48 ore dopo.

VERIFICA CON SELFIE E CONSIGLI FOTO
Un selfie viene confrontato con le tue prime tre foto del profilo. I consigli parlano di luce e inquadratura, mai del tuo aspetto.

SICURO ED EQUO
Segnala e blocca in tre tocchi, per ogni persona. Solo maggiorenni. Niente pubblicità, nessuna visibilità a pagamento. Per la verifica, il selfie e fino a tre foto vanno a un servizio di IA. Noi non le salviamo; il servizio di IA può conservare le richieste per breve tempo.

Gratis: 1 piano e 2 richieste a settimana. {Name} Plus (mese o anno): 3 piani, 5 richieste, consigli foto sempre. Nessun abbonamento settimanale.

## Português

**Untertitel (29):** Encontros reais, sem deslizar

**Werbetext (138):** Proponha um encontro real: feira no sábado, leitura na quinta. Quem quiser vir pede com uma frase. Só se conversa com encontro confirmado.

**Stichwörter (74):** encontros,solteiros,namoro,conhecer,casal,plano,fim de semana,sério,cidade

**Beschreibung:**
{Name} vira os encontros ao contrário: primeiro o plano, depois a pessoa.

A SEMANA NUMA PÁGINA
Em vez de uma pilha de caras vê os planos da semana na sua cidade, por dia: hora, atividade, bairro.

PROPOR NUMA PÁGINA
O quê, quando, bairro: tudo já vem selecionado. Os outros veem a sua ideia, a hora e o bairro. A app nunca pede a sua localização.

PEDIR COM UMA FRASE
Uma frase, no máximo 200 caracteres. Poucos pedidos por semana mantêm tudo calmo e honesto.

CONVERSA SÓ COM ENCONTRO
A conversa abre quando o encontro é aceite e fecha 48 horas depois.

VERIFICAÇÃO POR SELFIE E CONSELHO DE FOTOS
Uma selfie é comparada com as três primeiras fotos do perfil. O conselho fala de luz e enquadramento, nunca da sua aparência.

SEGURO E JUSTO
Denunciar e bloquear em três toques, em cada pessoa. Só maiores de 18. Sem anúncios, sem comprar visibilidade. Para a verificação, a selfie e até três fotos vão para um serviço de IA. Nós não as guardamos; o serviço de IA pode manter os pedidos por pouco tempo.

Grátis: 1 plano e 2 pedidos por semana. {Name} Plus (mês ou ano): 3 planos, 5 pedidos, conselho de fotos sempre. Sem assinatura semanal.

## Nederlands

**Untertitel (28):** Echte afspraken, niet swipen

**Werbetext (153):** Stel een echte afspraak voor – rommelmarkt op zaterdag, lezing op donderdag. Wie mee wil, vraagt het met één zin. Chatten kan pas met een vaste afspraak.

**Stichwörter (69):** daten,singles,afspraak,kennismaken,relatie,uitje,weekend,serieus,stad

**Beschreibung:**
{Name} draait daten om: eerst het plan, dan de persoon.

DE WEEK IN ÉÉN OVERZICHT
Geen stapel gezichten, maar de plannen van deze week in jouw stad, per dag: tijd, activiteit, wijk.

VOORSTELLEN OP ÉÉN PAGINA
Wat, wanneer, wijk – alles is al voorgeselecteerd. Anderen zien je idee, de tijd en de wijk. De app vraagt nooit om je locatie.

VRAGEN MET ÉÉN ZIN
Eén zin van hoogstens 200 tekens. Een paar aanvragen per week houden het rustig en eerlijk.

CHATTEN ALLEEN MET AFSPRAAK
Het gesprek opent pas als de afspraak is geaccepteerd en sluit 48 uur later.

ECHTHEIDSCHECK MET SELFIE EN FOTOTIPS
Een selfie wordt vergeleken met je eerste drie profielfoto’s. De tips gaan over licht en uitsnede, nooit over je uiterlijk.

VEILIG EN EERLIJK
Melden en blokkeren in drie tikken, bij iedere persoon. Alleen 18+. Geen advertenties, geen gekochte zichtbaarheid. Voor de check gaan de selfie en tot drie foto’s naar een AI-dienst. Wij bewaren ze niet; de AI-dienst kan verzoeken kort bewaren.

Gratis: 1 plan en 2 aanvragen per week. {Name} Plus (maand of jaar): 3 plannen, 5 aanvragen, fototips altijd. Geen weekabonnement.

## Polski

**Untertitel (30):** Prawdziwe randki zamiast swipe

**Werbetext (150):** Zaproponuj prawdziwe spotkanie – pchli targ w sobotę, wieczór autorski w czwartek. Kto chce iść, pyta jednym zdaniem. Czat tylko z umówionym terminem.

**Stichwörter (70):** randki,single,spotkanie,poznać,związek,wyjście,weekend,poważnie,miasto

**Beschreibung:**
{Name} odwraca randkowanie: najpierw plan, potem osoba.

TYDZIEŃ NA JEDNEJ STRONIE
Zamiast stosu twarzy widzisz plany tygodnia w swoim mieście, według dni: godzina, co, dzielnica.

PROPONOWANIE NA JEDNEJ STRONIE
Co, kiedy, dzielnica – wszystko jest już wybrane. Inni widzą twój pomysł, godzinę i dzielnicę. Aplikacja nigdy nie pyta o lokalizację.

PYTANIE JEDNYM ZDANIEM
Jedno zdanie, najwyżej 200 znaków. Kilka próśb tygodniowo – spokojnie i uczciwie.

CZAT TYLKO Z TERMINEM
Rozmowa otwiera się po przyjęciu spotkania i zamyka 48 godzin później.

WERYFIKACJA SELFIE I PORADY DO ZDJĘĆ
Selfie porównujemy z trzema pierwszymi zdjęciami profilu. Porady dotyczą światła i kadru, nigdy wyglądu.

BEZPIECZNIE I UCZCIWIE
Zgłaszanie i blokowanie w trzech dotknięciach, przy każdej osobie. Tylko 18+. Bez reklam, bez kupowania widoczności. Do weryfikacji selfie i do trzech zdjęć trafiają do usługi AI. My ich nie zapisujemy; usługa AI może krótko przechowywać zapytania.

Za darmo: 1 plan i 2 prośby tygodniowo. {Name} Plus (miesiąc lub rok): 3 plany, 5 próśb, porady zawsze. Bez subskrypcji tygodniowej.

## App-Datenschutz-Angaben (App Store Connect, Entwurf für den Server-Betrieb)
- Erhobene Daten, mit Identität verknüpft (erst mit Server): Name (Vorname), Fotos, sonstige Nutzerinhalte (Pläne, Anfragen, Nachrichten), Geburtsdatum/Alter, grober Ort (Stadt/Stadtteil). Zweck: App-Funktion. Kein Tracking, keine Werbung.
- Fotos zur Auswertung (Selfie, Profilfotos): „Fotos oder Videos“, nicht mit der Identität verknüpft, kein Tracking, Zweck App-Funktion. Sie gehen über den Vermittlungs-Dienst an den KI-Dienst. Der Vermittlungs-Dienst speichert sie nicht, der KI-Dienst kann Anfragen kurz vorhalten.
- „Geräte-ID“, nicht mit der Identität verknüpft, kein Tracking, Zweck App-Funktion: zufällige Kennung gegen Missbrauch (Grenze je Gerät im Vermittlungs-Dienst); bleibt im Schlüsselbund, auch nach dem Löschen.
- Testfassung mit Beispiel-Dienst: Übertragen werden nur die Fotos zur Auswertung und dazu App-Name, Art der Prüfung, Zahl der Fotos, Sprache der Antwort, Sprache und Land des iPhones, zugestimmter Dienst und Geräte-Kennung. Dieselben zwei Datenarten stehen in `Resources/PrivacyInfo.xcprivacy`.
