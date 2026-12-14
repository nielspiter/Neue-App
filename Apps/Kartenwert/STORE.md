# Kartenwert: Store-Paket (Entwurf, Stand 14.12.2026)

> **Neuer Name ab 14.12.2026: Valtago** (Claude + Astra, `marke/ergebnis.md`). Im Fließtext unten „Kartenwert“ als „Valtago“ lesen; Namenszeilen FR–PL beim nächsten Durchgang nachziehen.

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.
Grundlage: App-Stand auf `claude/kartenwert-leitbild` (Bau nach Platz 1 vom 14.12.2026, Sprachauswahl mit 8 Sprachen),
`Apps/Kartenwert/APP.md` (Datenblatt), `UEBERGABE.md` („Gebaut“, „Neu“), `LEITBILD.md`, deutsche Texte der App
(`Resources/de.lproj/Localizable.strings`). Aufbau nach `Apps/Fundwert/STORE.md`.

Regeln für diesen Text:
- Der Wert heißt überall „Spanne“ oder „grob“, immer mit Herkunft. Kein „Wert sofort erkennen“, kein „genau“, keine Trefferquote,
  keine Nutzerzahlen, keine Sterne (Messlatte Nr. 38).
- Ist die Ausgabe nicht sicher erkannt, zeigt die App keinen Preis, bis der Nutzer die Ausgabe wählt („Welche Ausgabe ist es?“,
  Messlatte Nr. 37). Der Text verspricht nichts anderes.
- Keine Echtheitsprüfung, keine sichere Grading-Note, keine Kauf- oder Anlageempfehlung. Zustand immer „nach Foto geschätzt“.
- Keine Spiel-, Marken- oder Konkurrenznamen in Name, Untertitel, Stichwörtern und Bildern (Richtlinie 2.3.7).
  Pokémon, Magic: The Gathering und Yu-Gi-Oh! stehen nur als Sachangabe in der Beschreibung, eBay nur, weil die App dorthin
  verlinkt; jeweils mit dem Satz zur Unabhängigkeit.
- Datenschutz wie im Datenblatt (`APP.md`): Die Sammlung bleibt auf dem iPhone; zur Auswertung gehen Fotos und wenige Angaben über
  den Vermittler (speichert nichts) an OpenAI; für Marktpreise gehen nur Kartenname, Set und Nummer an freie Karten-Datenbanken,
  nie das Foto. Nie pauschal „alles bleibt auf dem iPhone“.
- Marktpreise aus den Karten-Datenbanken gibt es nur in Euro (`LivePrices.isSupported`: nur `EUR`). In den Texten für
  Großbritannien und Polen steht deshalb, dass dort sonst die KI-Spanne gilt.
- Gratis sind 5 Auswertungen **insgesamt**, nicht je Tag (`freeScans: 5`). Nur Jahres- und Monatsabo, kein Wochenabo.
- Keine festen Euro-Beträge, solange der Preis nicht in App Store Connect angelegt und abgeglichen ist.
- Kein Schmelzwert in Euro (nicht gebaut); bei Münzen nur Metall und Gewicht.
- Anrede: du / you / tu / tú / tu / tu / je / ty. Sammler-Wörter des jeweiligen Markts.

Längen sind am 14.12.2026 mit Python nachgezählt (Name und Untertitel höchstens 30, Werbetext höchstens 170, Stichwörter höchstens 100,
Stichwörter mit Komma ohne Leerzeichen danach). Die Zahl in Klammern ist die Zeichenzahl.

## Botschaften gegen die Ärgernisse im Markt (ohne Konkurrenten zu nennen)

| Ärgernis im Markt | Unsere Aussage | Darf stehen, weil |
| --- | --- | --- |
| Bezahlseite sofort, Wochenabos | „5 Auswertungen gratis. Kein Konto, kein Wochenabo.“ | `freeScans: 5`, im Rezept nur `yearlyID` und `monthlyID` |
| Falsche Ausgabe, Fantasiepreis | „Ist die Ausgabe unsicher, fragt Kartenwert nach. Einen Wert siehst du erst nach deiner Wahl.“ | `IdentityConfirmCard` („Welche Ausgabe ist es?“), `price.open.detail` |
| Deutsche Karte mit englischem Preis | „Die Sprache der Karte steht im Ergebnis. Stammt der Preis von der englischen Ausgabe, steht das dabei.“ | Zeile „Deutsch · ändern“, `live.caveat.english` |
| Preis ohne Herkunft | „Wert als Spanne, mit Quelle und Abrufzeit.“ | `LiveQuote` mit `source` und `fetchedAt`, KI-Schätzung als Spanne gekennzeichnet |
| Angebotspreise statt Verkäufe | „Mit einem Tipp echte Verkäufe ansehen und den Preis selbst eintragen.“ | `SoldItemsButton` (eBay, verkaufte Artikel, im Browser), eigener Preis |
| Grading-Note als Versprechen | „Zustand nach Foto geschätzt; der Rechner sagt, ob sich Grading lohnt.“ | `cond.photoNote`, Grading-Rechner |
| Konto-Zwang | „Kein Konto. Deine Sammlung bleibt auf deinem iPhone.“ | keine Anmeldung, SwiftData lokal |

## Deutsch

**Name, Vorschlag (25):** Valtago: Karten & Münzen

**Untertitel (30):** Sammelkarten per Foto bewerten

**Werbetext (155):** Karte oder Münze fotografieren: was es ist, Zustand und Wert als Spanne mit Quelle. Dazu echte Verkäufe. 5 Auswertungen gratis, kein Konto, kein Wochenabo.

**Beschreibung:**

Kartenwert sagt dir, welche Sammelkarte oder Münze du in der Hand hast, in welchem Zustand sie ist und was sie grob wert ist. Für deine Sammlung, die Kiste vom Dachboden, die Karten deiner Kinder und bevor du tauschst oder verkaufst.

SO GEHT'S
• Oben Karte oder Münze wählen und fotografieren. Bis zu vier Fotos: Vorderseite, Rückseite, Nahaufnahme der Ecken oder des Prägezeichens.
• Valtago nennt Name, Set, Nummer, Seltenheit, Variante (zum Beispiel Holo oder 1. Edition) und Sprache.
• Ist die Ausgabe nicht sicher erkannt, fragt die App nach: „Welche Ausgabe ist es?“ Einen Wert siehst du erst, wenn du gewählt hast.
• Ein Satz ganz oben sagt dir sofort, woran du bist: wertvoll, ein paar Euro oder Kleinkram.

WERT MIT HERKUNFT
• Für Karten aus Pokémon, Magic: The Gathering und Yu-Gi-Oh! holt Kartenwert aktuelle europäische Marktpreise in Euro aus freien Karten-Datenbanken und passt sie an den Zustand an. Dafür gehen nur Kartenname, Set und Nummer hinaus, nie dein Foto.
• Für alle anderen Karten schätzt die KI eine Spanne nach deinem Foto.
• Jeder Wert zeigt, woher er stammt und wann er abgerufen wurde. Stammt der Preis von der englischen Ausgabe, steht das dabei.
• „Echte Verkäufe ansehen“ öffnet im Browser die verkauften Artikel bei eBay. Findest du einen echten Preis, trägst du ihn selbst ein.

ZUSTAND UND GRADING
• Zustand in den üblichen Stufen von Mint bis Poor (MT, NM, EX, GD, LP, PL, PO), mit Teilnoten für Zentrierung, Ecken, Kanten und Oberfläche und sichtbaren Mängeln in Worten.
• Grading-Rechner: erwartete Note, Wert mit und ohne Note, deine Kosten. Am Ende steht, ob sich das Einschicken lohnt.

MÜNZEN
• Land, Jahr, Prägezeichen und Seltenheit.
• Wert je Erhaltungsgrad als Spanne, dazu der Zustand deiner Münze in Worten.
• Metall und Gewicht. Einen Metallwert in Euro zeigt die App noch nicht.

DEINE SAMMLUNG
• Karten und Münzen in Ordnern, mit Anzahl und Wert je Ordner und dem Gesamtwert oben.
• Als Liste oder als Raster mit Ordnerseiten zu je neun Karten.
• Suche, Filter, Tauschliste, Kaufpreis und Gewinn seit dem Kauf, Wertverlauf Monat für Monat.

GUT ZU WISSEN
• Kein Konto. Deine Sammlung mit Fotos und Notizen bleibt auf deinem iPhone.
• Zur Auswertung gehen deine Fotos und wenige Angaben (Sprache, Land, ein freiwillig eingetippter Text, deine Antworten aus dem Einstieg) über unseren Vermittler an einen KI-Dienst (OpenAI). Der Vermittler speichert nichts, wir verwenden nichts zum Training, der KI-Dienst kann Anfragen kurz vorhalten. Vor der ersten Auswertung fragt die App dich.
• Die App gibt es in 8 Sprachen, umstellbar im Profil.
• Die Einschätzung macht eine KI. Sie kann sich irren. Alle Werte sind Schätzungen ohne Gewähr und keine Kauf- oder Anlageempfehlung. Ob eine Karte oder Münze echt ist, kann die App nicht sicher sagen.
• Kartenwert ist unabhängig und nicht mit Kartenherstellern, Cardmarket, eBay oder Kleinanzeigen verbunden. Pokémon, Magic: The Gathering und Yu-Gi-Oh! sind Marken ihrer Inhaber.

PREMIUM
• Ohne Abo: 5 Auswertungen gratis, insgesamt, nicht pro Tag. Sammlung, Marktpreise, Grading-Rechner und „Preis nachsehen“ bleiben gratis.
• Mit Abo scannst du deine ganze Sammlung.
• Zwei Preise: jährlich (für neue Abonnenten mit 7 Tagen gratis) oder monatlich. Kein Wochenabo. Den Preis in deinem Land siehst du vor dem Kauf in der App.
• Das Abo verlängert sich automatisch, wenn du es nicht mindestens 24 Stunden vor Ablauf kündigst. Kündigen: iPhone-Einstellungen, dein Name, Abonnements. Die Zahlung läuft über dein Apple-Konto.
• Nutzungsbedingungen: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Datenschutz: https://nielspiter.github.io/Neue-App/kartenwert/privacy.html

**Stichwörter (99):** sammelkarten,tcg,münzen,münzsammlung,numismatik,scanner,grading,kartenpreis,ordner,holo,selten,wert

**Neu in dieser Version:** Erste Version: Karten und Münzen fotografieren, bestimmen und als Spanne bewerten, Sammlung in Ordnern mit Gesamtwert, App in 8 Sprachen.

## English (UK)

**Name, proposal (26):** Valtago: Card & Coin Value

**Subtitle (28):** Value trading cards by photo

**Promotional text (147):** Snap a card or coin: see what it is, its condition and a value range with source. Check real sold prices. 5 free scans, no account, no weekly plan.

**Description:**

Kartenwert tells you which trading card or coin you're holding, what condition it's in and roughly what it's worth. For your own collection, the box from the loft, your kids' cards, and before you swap or sell.

HOW IT WORKS
• Choose card or coin at the top and take a photo. Up to four photos: front, back, a close-up of the corners or the mint mark.
• Kartenwert names the card, set, number, rarity, variant (such as holo or 1st edition) and language.
• If the edition isn't clear, the app asks: "Which edition is it?" You only see a value once you've picked.
• One line at the very top tells you where you stand: valuable, a few euros or bulk.

VALUES WITH A SOURCE
• For Pokémon, Magic: The Gathering and Yu-Gi-Oh! cards, Kartenwert fetches current European market prices in euros from free card databases and adjusts them for condition. Only the card name, set and number are sent, never your photo. Where the app shows prices in pounds, you get an AI estimate as a range instead.
• For all other cards, the AI estimates a range from your photo.
• Every value shows where it comes from and when it was fetched. If the price is for the English edition, it says so.
• "See real sales" opens eBay sold listings in your browser. Found a real price? Enter it yourself.

CONDITION AND GRADING
• Condition on the usual scale from Mint to Poor (MT, NM, EX, GD, LP, PL, PO), with sub-grades for centring, corners, edges and surface, plus visible flaws in plain words.
• Grading calculator: expected grade, value with and without a grade, your costs. At the end it tells you whether sending the card off is worth it.

COINS
• Country, year, mint mark and rarity.
• Value per grade as a range, plus the condition of your coin in plain words.
• Metal and weight. The app does not show a melt value yet.

YOUR COLLECTION
• Cards and coins in binders, with count and value per binder and your total value at the top.
• As a list or a grid with binder pages of nine cards.
• Search, filters, trade list, purchase price and gain since purchase, value history month by month.

GOOD TO KNOW
• No account. Your collection, with photos and notes, stays on your iPhone.
• For analysis, your photos and a few details (language, country, optional typed text, your answers from the intro) go through our relay to an AI service (OpenAI). The relay stores nothing, we use nothing for training, the AI service may keep requests for a short time. The app asks you before the first analysis.
• The app comes in 8 languages; switch in your profile.
• The estimate is made by an AI. It can be wrong. All values are estimates without guarantee and not buying or investment advice. The app cannot say for certain whether a card or coin is genuine.
• Kartenwert is independent and not affiliated with any card publisher, Cardmarket or eBay. Pokémon, Magic: The Gathering and Yu-Gi-Oh! are trademarks of their respective owners.

PREMIUM
• Without a subscription: 5 free scans in total, not per day. Collection, market prices, grading calculator and price look-up stay free.
• With a subscription you can scan your whole collection.
• Two prices: yearly (with a 7-day free trial for new subscribers) or monthly. No weekly plan. The app shows the price for your country before you buy.
• The subscription renews automatically unless you cancel at least 24 hours before the end of the period. Cancel: iPhone Settings, your name, Subscriptions. Payment is charged to your Apple account.
• Terms of use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy policy: https://nielspiter.github.io/Neue-App/kartenwert/privacy.html

**Keywords (96):** trading cards,tcg,coins,coin identifier,numismatics,scanner,grading,card prices,binder,holo,rare

**What's New in This Version:** First version: photograph cards and coins, identify them and value them as a range, binders with total value, app in 8 languages.

## Français

**Nom, proposition (27):** Kartenwert: Cartes & Pièces

**Sous-titre (27):** Scanne et estime tes cartes

**Texte promotionnel (154):** Photographie une carte ou une pièce : identification, état et valeur en fourchette avec source. Vois les ventes réelles. 5 analyses offertes, sans compte.

**Description :**

Kartenwert te dit quelle carte à collectionner ou quelle pièce tu as entre les mains, dans quel état elle est et ce qu'elle vaut à peu près. Pour ta collection, le carton retrouvé au grenier, les cartes de tes enfants, et avant d'échanger ou de vendre.

COMMENT ÇA MARCHE
• Choisis carte ou pièce en haut, puis prends la photo. Jusqu'à quatre photos : recto, verso, gros plan sur les coins ou sur la marque d'atelier.
• Kartenwert indique le nom, l'extension, le numéro, la rareté, la variante (holo, 1re édition…) et la langue.
• Si l'édition n'est pas sûre, l'appli te demande : « Quelle édition est-ce ? » Tu ne vois une valeur qu'après avoir choisi.
• Une phrase tout en haut te dit tout de suite où tu en es : précieuse, quelques euros ou vrac.

UNE VALEUR AVEC SA SOURCE
• Pour les cartes Pokémon, Magic: The Gathering et Yu-Gi-Oh!, Kartenwert récupère les prix actuels du marché européen en euros dans des bases de cartes gratuites et les ajuste à l'état. Seuls le nom, l'extension et le numéro sont envoyés, jamais ta photo.
• Pour toutes les autres cartes, l'IA estime une fourchette d'après ta photo.
• Chaque valeur indique sa source et l'heure de consultation. Si le prix concerne la version anglaise, c'est écrit.
• « Voir les ventes réelles » ouvre dans ton navigateur les objets vendus sur eBay. Tu trouves un vrai prix ? Saisis-le toi-même.

ÉTAT ET GRADING
• État selon l'échelle habituelle de Mint à Poor (MT, NM, EX, GD, LP, PL, PO), avec des sous-notes pour le centrage, les coins, les bords et la surface, et les défauts visibles expliqués simplement.
• Calculateur de grading : note attendue, valeur avec et sans note, tes frais. À la fin, tu sais si l'envoi vaut le coup.

PIÈCES
• Pays, année, marque d'atelier et rareté.
• Valeur par état de conservation en fourchette, et l'état de ta pièce en mots simples.
• Métal et poids. L'appli n'affiche pas encore de valeur métal en euros.

TA COLLECTION
• Cartes et pièces rangées dans des classeurs, avec nombre et valeur par classeur, et la valeur totale en haut.
• En liste ou en grille, avec des pages de classeur de neuf cartes.
• Recherche, filtres, liste d'échange, prix d'achat et plus-value, évolution de la valeur mois par mois.

BON À SAVOIR
• Pas de compte. Ta collection, avec photos et notes, reste sur ton iPhone.
• Pour l'analyse, tes photos et quelques informations (langue, pays, un texte facultatif, tes réponses du début) passent par notre relais vers un service d'IA (OpenAI). Le relais ne conserve rien, nous n'utilisons rien pour l'entraînement, le service d'IA peut garder les requêtes peu de temps. L'appli te demande ton accord avant la première analyse.
• L'appli existe en 8 langues, à choisir dans ton profil.
• L'estimation est faite par une IA. Elle peut se tromper. Toutes les valeurs sont des estimations sans garantie, pas un conseil d'achat ni d'investissement. L'appli ne peut pas dire avec certitude si une carte ou une pièce est authentique.
• Kartenwert est indépendante et n'est affiliée à aucun éditeur de cartes, ni à Cardmarket ni à eBay. Pokémon, Magic: The Gathering et Yu-Gi-Oh! sont des marques de leurs propriétaires respectifs.

PREMIUM
• Sans abonnement : 5 analyses offertes au total, pas par jour. Collection, prix du marché, calculateur de grading et recherche de prix restent gratuits.
• Avec l'abonnement, tu scannes toute ta collection.
• Deux formules : annuelle (7 jours d'essai gratuit pour les nouveaux abonnés) ou mensuelle. Pas d'abonnement hebdomadaire. L'appli affiche le prix de ton pays avant l'achat.
• L'abonnement se renouvelle automatiquement sauf résiliation au moins 24 heures avant la fin de la période. Résilier : Réglages de l'iPhone, ton nom, Abonnements. Le paiement est débité sur ton compte Apple.
• Conditions d'utilisation : https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Confidentialité : https://nielspiter.github.io/Neue-App/kartenwert/privacy.html

**Mots-clés (97):** cartes à collectionner,tcg,pièces,numismatique,scanner,grading,cote,classeur,holo,rare,collection

**Nouveautés de cette version :** Première version : photographie tes cartes et pièces, identifie-les et estime-les en fourchette, classeurs avec valeur totale, appli en 8 langues.

## Español

**Nombre, propuesta (28):** Kartenwert: Cartas y Monedas

**Subtítulo (27):** Escanea y valora tus cartas

**Texto promocional (156):** Haz una foto a una carta o moneda: qué es, su estado y su valor en un rango con fuente. Mira ventas reales. 5 análisis gratis, sin cuenta, sin plan semanal.

**Descripción:**

Kartenwert te dice qué carta coleccionable o qué moneda tienes en la mano, en qué estado está y cuánto vale más o menos. Para tu colección, la caja del trastero, las cartas de tus hijos y antes de cambiar o vender.

ASÍ FUNCIONA
• Elige carta o moneda arriba y haz la foto. Hasta cuatro fotos: anverso, reverso, primer plano de las esquinas o de la marca de ceca.
• Kartenwert te dice el nombre, la expansión, el número, la rareza, la variante (holo, 1.ª edición…) y el idioma.
• Si la edición no está clara, la app pregunta: «¿Qué edición es?». Solo ves un valor cuando has elegido.
• Una frase arriba del todo te dice al momento a qué atenerte: valiosa, unos euros o de montón.

VALOR CON FUENTE
• Para cartas de Pokémon, Magic: The Gathering y Yu-Gi-Oh!, Kartenwert obtiene precios actuales del mercado europeo en euros de bases de datos de cartas gratuitas y los ajusta al estado. Solo se envían el nombre, la expansión y el número, nunca tu foto.
• Para el resto de cartas, la IA estima un rango a partir de tu foto.
• Cada valor muestra de dónde viene y cuándo se consultó. Si el precio es de la versión inglesa, lo indica.
• «Ver ventas reales» abre en el navegador los artículos vendidos en eBay. ¿Encuentras un precio real? Lo apuntas tú.

ESTADO Y GRADEO
• Estado en la escala habitual de Mint a Poor (MT, NM, EX, GD, LP, PL, PO), con subnotas de centrado, esquinas, bordes y superficie, y los defectos visibles explicados con palabras sencillas.
• Calculadora de gradeo: nota esperada, valor con y sin nota, tus costes. Al final te dice si merece la pena mandarla a gradear.

MONEDAS
• País, año, marca de ceca y rareza.
• Valor por estado de conservación en un rango, y el estado de tu moneda explicado con palabras.
• Metal y peso. La app aún no muestra el valor del metal en euros.

TU COLECCIÓN
• Cartas y monedas en carpetas, con cantidad y valor por carpeta y el valor total arriba.
• En lista o en cuadrícula con páginas de carpeta de nueve cartas.
• Búsqueda, filtros, lista de cambios, precio de compra y ganancia, evolución del valor mes a mes.

BUENO SABER
• Sin cuenta. Tu colección, con fotos y notas, se queda en tu iPhone.
• Para el análisis, tus fotos y unos pocos datos (idioma, país, un texto opcional, tus respuestas del inicio) pasan por nuestro intermediario a un servicio de IA (OpenAI). El intermediario no guarda nada, no usamos nada para entrenar y el servicio de IA puede conservar las solicitudes poco tiempo. La app te pregunta antes del primer análisis.
• La app está en 8 idiomas; cámbialo en tu perfil.
• La estimación la hace una IA. Puede equivocarse. Todos los valores son estimaciones sin garantía, no una recomendación de compra ni de inversión. La app no puede asegurar si una carta o moneda es auténtica.
• Kartenwert es independiente y no está vinculada a ninguna editorial de cartas, ni a Cardmarket ni a eBay. Pokémon, Magic: The Gathering y Yu-Gi-Oh! son marcas de sus respectivos titulares.

PREMIUM
• Sin suscripción: 5 análisis gratis en total, no por día. Colección, precios de mercado, calculadora de gradeo y consulta de precios siguen gratis.
• Con la suscripción escaneas toda tu colección.
• Dos opciones: anual (7 días gratis para nuevos suscriptores) o mensual. Sin plan semanal. La app te muestra el precio de tu país antes de comprar.
• La suscripción se renueva automáticamente salvo que la canceles al menos 24 horas antes de que termine el periodo. Cancelar: Ajustes del iPhone, tu nombre, Suscripciones. El pago se carga en tu cuenta de Apple.
• Condiciones de uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacidad: https://nielspiter.github.io/Neue-App/kartenwert/privacy.html

**Palabras clave (92):** cartas coleccionables,tcg,monedas,numismática,escáner,gradeo,precio cartas,carpeta,holo,rara

**Novedades de esta versión:** Primera versión: fotografía cartas y monedas, identifícalas y valóralas en un rango, carpetas con valor total, app en 8 idiomas.

## Italiano

**Nome, proposta (26):** Kartenwert: Carte e Monete

**Sottotitolo (27):** Scansiona e valuta le carte

**Testo promozionale (139):** Fotografa una carta o una moneta: cos'è, stato e valore in una forbice con fonte. Guarda le vendite reali. 5 analisi gratis, senza account.

**Descrizione:**

Kartenwert ti dice quale carta collezionabile o quale moneta hai in mano, in che stato è e quanto vale all'incirca. Per la tua collezione, la scatola ritrovata in soffitta, le carte dei tuoi figli e prima di scambiare o vendere.

COME FUNZIONA
• Scegli carta o moneta in alto e scatta. Fino a quattro foto: fronte, retro, primo piano degli angoli o del segno di zecca.
• Kartenwert indica nome, espansione, numero, rarità, variante (holo, 1ª edizione…) e lingua.
• Se l'edizione non è sicura, l'app chiede: «Quale edizione è?». Vedi un valore solo dopo aver scelto.
• Una frase in cima ti dice subito come stai messo: di valore, pochi euro o carte da mazzo.

VALORE CON FONTE
• Per le carte Pokémon, Magic: The Gathering e Yu-Gi-Oh!, Kartenwert recupera i prezzi attuali del mercato europeo in euro da database di carte gratuiti e li adatta allo stato. Vengono inviati solo nome, espansione e numero, mai la tua foto.
• Per tutte le altre carte l'IA stima una forbice dalla tua foto.
• Ogni valore mostra da dove viene e quando è stato rilevato. Se il prezzo si riferisce alla versione inglese, è indicato.
• «Vedi vendite reali» apre nel browser gli oggetti venduti su eBay. Trovi un prezzo reale? Lo inserisci tu.

STATO E GRADING
• Stato secondo la scala abituale da Mint a Poor (MT, NM, EX, GD, LP, PL, PO), con sottovoti per centratura, angoli, bordi e superficie, e i difetti visibili spiegati a parole.
• Calcolatore di grading: voto atteso, valore con e senza voto, i tuoi costi. Alla fine sai se conviene mandarla a gradare.

MONETE
• Paese, anno, segno di zecca e rarità.
• Valore per stato di conservazione in una forbice, e lo stato della tua moneta spiegato a parole.
• Metallo e peso. L'app non mostra ancora il valore del metallo in euro.

LA TUA COLLEZIONE
• Carte e monete in raccoglitori, con numero e valore per raccoglitore e il valore totale in alto.
• In elenco o in griglia con pagine da nove carte.
• Ricerca, filtri, lista scambi, prezzo d'acquisto e guadagno, andamento del valore mese per mese.

BUONO A SAPERSI
• Nessun account. La tua collezione, con foto e note, resta sul tuo iPhone.
• Per l'analisi, le tue foto e pochi dati (lingua, paese, un testo facoltativo, le tue risposte iniziali) passano dal nostro intermediario a un servizio di IA (OpenAI). L'intermediario non salva nulla, non usiamo nulla per l'addestramento, il servizio di IA può conservare le richieste per poco tempo. L'app ti chiede il consenso prima della prima analisi.
• L'app è disponibile in 8 lingue, da scegliere nel profilo.
• La stima è fatta da un'IA. Può sbagliare. Tutti i valori sono stime senza garanzia, non consigli di acquisto o di investimento. L'app non può dire con certezza se una carta o una moneta è autentica.
• Kartenwert è indipendente e non è affiliata a editori di carte, Cardmarket o eBay. Pokémon, Magic: The Gathering e Yu-Gi-Oh! sono marchi dei rispettivi proprietari.

PREMIUM
• Senza abbonamento: 5 analisi gratis in totale, non al giorno. Collezione, prezzi di mercato, calcolatore di grading e ricerca prezzi restano gratis.
• Con l'abbonamento scansioni tutta la tua collezione.
• Due formule: annuale (7 giorni gratis per i nuovi abbonati) o mensile. Nessun abbonamento settimanale. L'app ti mostra il prezzo per il tuo paese prima dell'acquisto.
• L'abbonamento si rinnova automaticamente se non lo disdici almeno 24 ore prima della scadenza. Disdire: Impostazioni dell'iPhone, il tuo nome, Abbonamenti. Il pagamento viene addebitato sul tuo account Apple.
• Condizioni d'uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy: https://nielspiter.github.io/Neue-App/kartenwert/privacy.html

**Parole chiave (93):** carte collezionabili,tcg,monete,numismatica,scanner,grading,quotazione,raccoglitore,holo,rara

**Novità di questa versione:** Prima versione: fotografa carte e monete, identificale e valutale in una forbice, raccoglitori con valore totale, app in 8 lingue.

## Português (PT)

**Nome, proposta (27):** Kartenwert: Cartas e Moedas

**Subtítulo (26):** Avalia cartas com uma foto

**Texto promocional (148):** Fotografa uma carta ou moeda: o que é, o estado e o valor num intervalo com fonte. Vê vendas reais. 5 análises grátis, sem conta, sem plano semanal.

**Descrição:**

O Kartenwert diz-te que carta colecionável ou que moeda tens na mão, em que estado está e quanto vale, mais ou menos. Para a tua coleção, a caixa encontrada no sótão, as cartas dos teus filhos e antes de trocares ou venderes.

COMO FUNCIONA
• Escolhe carta ou moeda no topo e tira a foto. Até quatro fotos: frente, verso, grande plano dos cantos ou da marca da casa da moeda.
• O Kartenwert indica o nome, a expansão, o número, a raridade, a variante (holo, 1.ª edição…) e o idioma.
• Se a edição não for certa, a app pergunta: «Que edição é?». Só vês um valor depois de escolheres.
• Uma frase logo no topo diz-te de imediato o que tens: valiosa, uns euros ou sem valor especial.

VALOR COM FONTE
• Para cartas de Pokémon, Magic: The Gathering e Yu-Gi-Oh!, o Kartenwert obtém preços atuais do mercado europeu em euros a partir de bases de dados de cartas gratuitas e ajusta-os ao estado. Só são enviados o nome, a expansão e o número, nunca a tua foto.
• Para todas as outras cartas, a IA estima um intervalo a partir da tua foto.
• Cada valor mostra de onde vem e quando foi consultado. Se o preço for da versão inglesa, isso fica indicado.
• «Ver vendas reais» abre no navegador os artigos vendidos no eBay. Encontraste um preço real? Registas tu mesmo.

ESTADO E GRADAÇÃO
• Estado na escala habitual de Mint a Poor (MT, NM, EX, GD, LP, PL, PO), com subnotas para centragem, cantos, margens e superfície, e os defeitos visíveis explicados por palavras.
• Calculadora de gradação: nota esperada, valor com e sem nota, os teus custos. No fim sabes se vale a pena enviar a carta para gradação.

MOEDAS
• País, ano, marca da casa da moeda e raridade.
• Valor por estado de conservação num intervalo, e o estado da tua moeda explicado por palavras.
• Metal e peso. A app ainda não mostra o valor do metal em euros.

A TUA COLEÇÃO
• Cartas e moedas em dossiês, com quantidade e valor por dossiê e o valor total no topo.
• Em lista ou em grelha com páginas de nove cartas.
• Pesquisa, filtros, lista de trocas, preço de compra e ganho, evolução do valor mês a mês.

BOM SABER
• Sem conta. A tua coleção, com fotos e notas, fica no teu iPhone.
• Para a análise, as tuas fotos e poucos dados (idioma, país, um texto opcional, as tuas respostas do início) passam pelo nosso intermediário até um serviço de IA (OpenAI). O intermediário não guarda nada, não usamos nada para treino e o serviço de IA pode guardar os pedidos por pouco tempo. A app pede-te autorização antes da primeira análise.
• A app está disponível em 8 idiomas, à escolha no teu perfil.
• A estimativa é feita por uma IA. Pode enganar-se. Todos os valores são estimativas sem garantia, não uma recomendação de compra nem de investimento. A app não consegue dizer com certeza se uma carta ou moeda é autêntica.
• O Kartenwert é independente e não está associado a nenhuma editora de cartas, à Cardmarket nem ao eBay. Pokémon, Magic: The Gathering e Yu-Gi-Oh! são marcas dos respetivos titulares.

PREMIUM
• Sem subscrição: 5 análises grátis no total, não por dia. Coleção, preços de mercado, calculadora de gradação e consulta de preços continuam grátis.
• Com a subscrição digitalizas toda a tua coleção.
• Duas opções: anual (7 dias grátis para novos subscritores) ou mensal. Sem plano semanal. A app mostra o preço do teu país antes da compra.
• A subscrição renova-se automaticamente se não a cancelares pelo menos 24 horas antes do fim do período. Cancelar: Definições do iPhone, o teu nome, Subscrições. O pagamento é cobrado na tua conta Apple.
• Termos de utilização: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacidade: https://nielspiter.github.io/Neue-App/kartenwert/privacy.html

**Palavras-chave (90):** cartas colecionáveis,tcg,moedas,numismática,scanner,gradação,preço cartas,dossiê,holo,rara

**Novidades desta versão:** Primeira versão: fotografa cartas e moedas, identifica-as e avalia-as num intervalo, dossiês com valor total, app em 8 idiomas.

## Nederlands

**Naam, voorstel (28):** Kartenwert: Kaarten & Munten

**Ondertitel (27):** Scan en waardeer je kaarten

**Promotietekst (146):** Fotografeer een kaart of munt: wat het is, de staat en de waarde als bandbreedte met bron. Bekijk echte verkopen. 5 analyses gratis, geen account.

**Beschrijving:**

Kartenwert vertelt je welke verzamelkaart of munt je in handen hebt, in welke staat die is en wat die ongeveer waard is. Voor je eigen verzameling, de doos van zolder, de kaarten van je kinderen en voordat je ruilt of verkoopt.

ZO WERKT HET
• Kies bovenin kaart of munt en maak een foto. Tot vier foto's: voorkant, achterkant, een close-up van de hoeken of het muntteken.
• Kartenwert noemt naam, set, nummer, zeldzaamheid, variant (bijvoorbeeld holo of 1e editie) en taal.
• Is de editie niet zeker, dan vraagt de app: "Welke editie is het?" Een waarde zie je pas als je gekozen hebt.
• Eén zin helemaal bovenaan vertelt je meteen waar je staat: waardevol, een paar euro of bulk.

WAARDE MET BRON
• Voor kaarten van Pokémon, Magic: The Gathering en Yu-Gi-Oh! haalt Kartenwert actuele Europese marktprijzen in euro uit gratis kaartdatabases en past ze aan de staat aan. Alleen kaartnaam, set en nummer gaan de deur uit, nooit je foto.
• Voor alle andere kaarten schat de AI een bandbreedte op basis van je foto.
• Elke waarde laat zien waar die vandaan komt en wanneer die is opgehaald. Gaat de prijs over de Engelse uitgave, dan staat dat erbij.
• "Echte verkopen bekijken" opent in je browser de verkochte artikelen op eBay. Vind je een echte prijs? Vul hem zelf in.

STAAT EN GRADING
• Staat volgens de gebruikelijke schaal van Mint tot Poor (MT, NM, EX, GD, LP, PL, PO), met deelcijfers voor centrering, hoeken, randen en oppervlak, en zichtbare gebreken in gewone woorden.
• Grading-calculator: verwacht cijfer, waarde met en zonder cijfer, jouw kosten. Aan het eind weet je of opsturen de moeite waard is.

MUNTEN
• Land, jaar, muntteken en zeldzaamheid.
• Waarde per kwaliteit als bandbreedte, plus de staat van jouw munt in gewone woorden.
• Metaal en gewicht. Een metaalwaarde in euro toont de app nog niet.

JOUW VERZAMELING
• Kaarten en munten in verzamelmappen, met aantal en waarde per map en de totale waarde bovenaan.
• Als lijst of als raster met mappagina's van negen kaarten.
• Zoeken, filters, ruillijst, aankoopprijs en winst sinds aankoop, waardeverloop maand per maand.

GOED OM TE WETEN
• Geen account. Je verzameling, met foto's en notities, blijft op je iPhone.
• Voor de analyse gaan je foto's en een paar gegevens (taal, land, een optionele getypte tekst, je antwoorden uit de start) via onze doorgeefdienst naar een AI-dienst (OpenAI). De doorgeefdienst bewaart niets, wij gebruiken niets voor training, de AI-dienst kan verzoeken kort bewaren. De app vraagt je toestemming vóór de eerste analyse.
• De app is er in 8 talen, te kiezen in je profiel.
• De inschatting maakt een AI. Die kan zich vergissen. Alle waarden zijn schattingen zonder garantie, geen koop- of beleggingsadvies. De app kan niet met zekerheid zeggen of een kaart of munt echt is.
• Kartenwert is onafhankelijk en niet verbonden aan kaartuitgevers, Cardmarket of eBay. Pokémon, Magic: The Gathering en Yu-Gi-Oh! zijn merken van hun respectieve eigenaren.

PREMIUM
• Zonder abonnement: in totaal 5 analyses gratis, niet per dag. Verzameling, marktprijzen, grading-calculator en prijs opzoeken blijven gratis.
• Met een abonnement scan je je hele verzameling.
• Twee prijzen: jaarlijks (7 dagen gratis voor nieuwe abonnees) of maandelijks. Geen weekabonnement. De app toont de prijs voor jouw land vóór de aankoop.
• Het abonnement wordt automatisch verlengd, tenzij je het minstens 24 uur voor het einde van de periode opzegt. Opzeggen: Instellingen op je iPhone, je naam, Abonnementen. De betaling loopt via je Apple-account.
• Gebruiksvoorwaarden: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy: https://nielspiter.github.io/Neue-App/kartenwert/privacy.html

**Trefwoorden (98):** verzamelkaarten,tcg,munten,numismatiek,scanner,grading,kaartprijs,verzamelmap,holo,zeldzaam,waarde

**Nieuw in deze versie:** Eerste versie: fotografeer kaarten en munten, herken ze en waardeer ze als bandbreedte, verzamelmappen met totale waarde, app in 8 talen.

## Polski

**Nazwa, propozycja (26):** Kartenwert: Karty i Monety

**Podtytuł (27):** Wyceń karty kolekcjonerskie

**Tekst promocyjny (140):** Zrób zdjęcie karty lub monety: co to jest, stan i wartość w przedziale ze źródłem. Zobacz prawdziwe sprzedaże. 5 analiz za darmo, bez konta.

**Opis:**

Kartenwert powie ci, jaką kartę kolekcjonerską lub monetę trzymasz w ręku, w jakim jest stanie i ile mniej więcej jest warta. Do twojej kolekcji, pudełka ze strychu, kart twoich dzieci i zanim coś wymienisz albo sprzedasz.

JAK TO DZIAŁA
• Wybierz u góry kartę albo monetę i zrób zdjęcie. Do czterech zdjęć: awers, rewers, zbliżenie rogów albo znaku mennicy.
• Kartenwert podaje nazwę, dodatek, numer, rzadkość, wariant (np. holo albo 1. edycja) i język.
• Jeśli edycja nie jest pewna, aplikacja pyta: „Która to edycja?”. Wartość zobaczysz dopiero po wyborze.
• Jedno zdanie na samej górze od razu mówi ci, na czym stoisz: cenna, kilka euro albo drobnica.

WARTOŚĆ ZE ŹRÓDŁEM
• Dla kart Pokémon, Magic: The Gathering i Yu-Gi-Oh! Kartenwert pobiera aktualne ceny z rynku europejskiego w euro z darmowych baz danych kart i dopasowuje je do stanu. Wysyłane są tylko nazwa karty, dodatek i numer, nigdy twoje zdjęcie. Gdy aplikacja pokazuje ceny w złotych, dostajesz zamiast tego szacunek AI w przedziale.
• Dla wszystkich innych kart AI szacuje przedział na podstawie zdjęcia.
• Każda wartość pokazuje, skąd pochodzi i kiedy została pobrana. Jeśli cena dotyczy wersji angielskiej, jest to zaznaczone.
• „Zobacz prawdziwe sprzedaże” otwiera w przeglądarce sprzedane przedmioty w serwisie eBay. Znalazłeś prawdziwą cenę? Wpisz ją sam.

STAN I GRADING
• Stan według zwykłej skali od Mint do Poor (MT, NM, EX, GD, LP, PL, PO), z ocenami cząstkowymi za centrowanie, rogi, krawędzie i powierzchnię oraz widocznymi wadami opisanymi prostymi słowami.
• Kalkulator gradingu: przewidywana ocena, wartość z oceną i bez, twoje koszty. Na końcu wiesz, czy wysyłka do gradingu się opłaca.

MONETY
• Kraj, rok, znak mennicy i rzadkość.
• Wartość dla każdego stanu zachowania w przedziale oraz stan twojej monety opisany słowami.
• Metal i waga. Wartości kruszcu aplikacja jeszcze nie pokazuje.

TWOJA KOLEKCJA
• Karty i monety w segregatorach, z liczbą i wartością każdego segregatora oraz łączną wartością na górze.
• Jako lista albo siatka ze stronami segregatora po dziewięć kart.
• Wyszukiwanie, filtry, lista wymian, cena zakupu i zysk od zakupu, zmiana wartości miesiąc po miesiącu.

DOBRZE WIEDZIEĆ
• Bez konta. Twoja kolekcja ze zdjęciami i notatkami zostaje na twoim iPhonie.
• Do analizy twoje zdjęcia i kilka informacji (język, kraj, opcjonalny wpisany tekst, twoje odpowiedzi z początku) trafiają przez naszego pośrednika do usługi AI (OpenAI). Pośrednik niczego nie zapisuje, niczego nie używamy do trenowania, a usługa AI może krótko przechowywać zapytania. Przed pierwszą analizą aplikacja pyta cię o zgodę.
• Aplikacja jest dostępna w 8 językach, do wyboru w profilu.
• Ocenę wykonuje AI. Może się mylić. Wszystkie wartości to szacunki bez gwarancji, a nie porada zakupowa ani inwestycyjna. Aplikacja nie potrafi z pewnością stwierdzić, czy karta lub moneta jest oryginalna.
• Kartenwert jest niezależny i nie jest powiązany z żadnym wydawcą kart, Cardmarket ani eBay. Pokémon, Magic: The Gathering i Yu-Gi-Oh! są znakami towarowymi ich właścicieli.

PREMIUM
• Bez subskrypcji: łącznie 5 analiz za darmo, nie dziennie. Kolekcja, ceny rynkowe, kalkulator gradingu i sprawdzanie cen pozostają darmowe.
• Z subskrypcją zeskanujesz całą swoją kolekcję.
• Dwie opcje: roczna (7 dni za darmo dla nowych subskrybentów) lub miesięczna. Bez planu tygodniowego. Cenę dla twojego kraju aplikacja pokaże przed zakupem.
• Subskrypcja odnawia się automatycznie, jeśli nie anulujesz jej co najmniej 24 godziny przed końcem okresu. Anulowanie: Ustawienia iPhone'a, twoje imię i nazwisko, Subskrypcje. Płatność jest pobierana z twojego konta Apple.
• Warunki korzystania: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Prywatność: https://nielspiter.github.io/Neue-App/kartenwert/privacy.html

**Słowa kluczowe (97):** karty kolekcjonerskie,tcg,monety,numizmatyka,skaner,grading,wycena,segregator,holo,rzadkie,klaser

**Nowości w tej wersji:** Pierwsza wersja: fotografuj karty i monety, rozpoznawaj je i wyceniaj w przedziale, segregatory z łączną wartością, aplikacja w 8 językach.

## Längen (nachgezählt mit Python, 14.12.2026)

| Sprache | Name | Untertitel | Werbetext | Stichwörter | Beschreibung |
| --- | --- | --- | --- | --- | --- |
| Deutsch | 27/30 | 30/30 | 155/170 | 99/100 | 3685/4000 |
| English (UK) | 29/30 | 28/30 | 147/170 | 96/100 | 3618/4000 |
| Français | 27/30 | 27/30 | 154/170 | 97/100 | 3924/4000 |
| Español | 28/30 | 27/30 | 156/170 | 92/100 | 3680/4000 |
| Italiano | 26/30 | 27/30 | 139/170 | 93/100 | 3657/4000 |
| Português (PT) | 27/30 | 26/30 | 148/170 | 90/100 | 3681/4000 |
| Nederlands | 28/30 | 27/30 | 146/170 | 98/100 | 3689/4000 |
| Polski | 26/30 | 27/30 | 140/170 | 97/100 | 3797/4000 |

## Offene Punkte (vor dem Einreichen)

- **Bildschirmfotos in allen 8 Sprachen fehlen noch.** Nur echte Bildschirme der App mit erfundenen Beispielkarten (keine Spiel-Logos),
  Vorschlag für die Reihenfolge: (1) Ergebnis mit Urteil-Satz, Spanne, Quelle und Abrufzeit, (2) „Welche Ausgabe ist es?“,
  (3) Zustand und Grading-Rechner, (4) Münz-Ergebnis mit Wert je Erhaltungsgrad, Metall und Gewicht, (5) Sammlung mit Ordnern und
  Gesamtwert, (6) Startseite mit Umschalter Karte · Münze. Für (4) gibt es seit 14.12. `Resources/DemoCoin.json`
  (Bildschirmfoto `4-ergebnis-muenze` in `screenshots.txt`). Prüfläufe laufen ohne Rückfrage (Grundregel „Alles auf Auto“).
- **Preis in App Store Connect:** Vorschlag in `APP.md` (Jahr mit 7 Tagen gratis, Monat; kein Wochenabo) ist noch nicht angelegt.
  Die Texte nennen bewusst keinen Betrag. Vor dem Einreichen mit App Store Connect abgleichen.
- **Datenschutz-Adresse:** `https://nielspiter.github.io/Neue-App/kartenwert/privacy.html` steht im Rezept, die Seite braucht noch
  Name, Anschrift und E-Mail (Schritt des Inhabers, `APP.md`). Erst danach ist der Link in allen 8 Texten gültig.
- **„Mit Abo ganze Sammlung scannen“:** Die Bezahlseite sagt „Ohne Grenze scannen“; eine faire Grenze wie bei Fundwert ist in Kartenwert
  nicht gebaut. Falls eine Grenze kommt, Premium-Absatz in allen 8 Sprachen anpassen.
- Marktpreise aus den Karten-Datenbanken nur in Euro: In Großbritannien (Pfund) und Polen (Złoty) gibt es sie im Ergebnis nicht automatisch,
  dort steht das im Text. Wenn ein Markt außerhalb des Euro-Raums wichtiger wird, prüfen, ob die Vermarktung dort lohnt.
- Gegenlesen durch Muttersprachler oder ein zweites Modell (FR, ES, IT, PT, NL, PL), vor allem Sammler-Wörter wie „vrac“, „de montón“,
  „drobnica“, „gradeo“, „gradação“.
- Ob der Link „Echte Verkäufe ansehen“ je Land die passende eBay-Seite öffnet (eBay.co.uk, eBay.fr …), am gebauten Stand prüfen.
