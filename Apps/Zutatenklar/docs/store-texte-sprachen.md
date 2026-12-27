# Listinta (Ordner Zutatenklar): Store-Texte in sechs Sprachen

Stand 17.12.2026. Quelle: `store-texte-entwurf.md` (Felder-Tabelle, „Beschreibung DE“ maßgeblich, „Beschreibung EN“ als Hilfe, „Ehrlicher Datenschutz-Absatz“).
**Entwurf, nicht eingereicht; vor dem Einreichen von Muttersprachlern gegenlesen.**

Hinweise:
- Es gelten dieselben Leitplanken wie im deutschen Entwurf: kein religiöses Urteil, nie „ist halal/koscher“, kein „garantiert/zertifiziert/sicher“, kein Gesundheitsversprechen, keine Preise, keine fremden Markennamen in den Stichwörtern.
- Die Stufe „Keine fragliche Zutat gefunden“ ist sinngemäß übersetzt; die Stufen-Namen müssen vor dem Einreichen mit den App-Texten der jeweiligen Sprache übereinstimmen (die App ist bisher nur DE/EN).
- Der Bereich heißt überall „Verlauf“ (`ShelfView`), auch im Datenschutz-Absatz.
- „ohne Gewähr“ ist bewusst als „zur Orientierung / unter Vorbehalt“ übersetzt, damit kein Wort aus der Familie „garantiert“ im Text steht.
- Der Datenschutz-Abschnitt je Sprache übersetzt nur die fünf Punkte „Was das Gerät verlässt“ (ohne Code-Belege). Die „Offenen Punkte“ des deutschen Entwurfs gelten unverändert: kein „ohne Ortsangaben“, kein „nicht zum Training verwendet“.
- Zeichen mit python3 gezählt (`len()`, Unicode-Zeichen). Grenzen: Untertitel 30, Werbetext 170, Stichwörter 100, Beschreibung 4000.

## Français (FR)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Listinta | 8 |
| Untertitel | 30 | Vérifie la liste d'ingrédients | 30 |
| Werbetext | 170 | Photographie la liste d'ingrédients, vois chaque ingrédient avec sa raison et envoie une question prête au fabricant en cas de doute. Sans code-barres, sans jugement. | 166 |
| Stichwörter | 100 | halal,casher,vegan,végétarien,additifs,code E,étiquette,gélatine,composition,scanner,lexique,aliment | 100 |

### Beschreibung (FR, 3477 Zeichen, Grenze 4000)

```text
Listinta lit la liste d'ingrédients sur l'emballage et te montre chaque ingrédient séparément : avec une raison, avec la source du classement et, si l'origine n'est pas claire, avec une question toute prête pour le fabricant.

Pas besoin de code-barres : tu photographies la vraie liste d'ingrédients, y compris pour les produits importés, en voyage et pour les nouvelles recettes qui ne figurent dans aucune base de données.

COMMENT ÇA MARCHE
- Tu choisis comment tu manges : halal, casher, végétarien ou vegan, aussi combinés, et si tu veux l'interprétation courante ou une interprétation stricte.
- Tu photographies la liste d'ingrédients (si besoin avec une deuxième photo pour la suite de la liste et une pour un label).
- Pour chaque ingrédient, tu vois l'un des trois niveaux : « Aucun ingrédient douteux trouvé », « Douteux » ou « Ne convient pas », avec la raison (« Parce que … »).
- Le même texte lu et le même profil donnent toujours le même résultat, car le classement est calculé sur ton iPhone avec le tableau d'ingrédients intégré.

CE QUE TU PEUX EN FAIRE
- Tu vois d'où vient un classement : du tableau, de l'emballage, de ta propre indication ou d'une supposition de l'IA.
- Les points discutés (par exemple l'alcool comme support dans un arôme, le carmin, les fruits de mer), c'est toi qui les tranches.
- Tu envoies au fabricant une question toute prête (copier ou partager) et tu reçois un rappel au bout d'une semaine si tu autorises les notifications.
- Si tu saisis la réponse du fabricant, la comparaison est refaite aussitôt.
- Tu compares le texte lu avec l'emballage, tu le corriges et tu relances la vérification.
- Tu poses une question sur un ingrédient et tu reçois une explication courte et générale. Elle ne change pas le classement.
- Tu consultes les codes E et les ingrédients dans le lexique, sans connexion et sans abonnement, avec date de mise à jour et source.
- Ton Historique rassemble toutes tes vérifications et les produits enregistrés, avec recherche, liste de courses et partage en texte ou en carte image.

POUR ÊTRE HONNÊTE
- Listinta ne rend aucun avis religieux et ne qualifie rien de « halal » ou de « casher ». « Aucun ingrédient douteux trouvé » signifie seulement que rien sur la liste ne s'y oppose.
- Casher : l'app trouve seulement les ingrédients qui ne conviennent pas (et la viande associée au lait). Seul un label atteste qu'un produit est casher.
- L'app affiche les labels présents sur l'emballage, mais ne les vérifie pas et ne change donc pas le niveau à cause d'eux.
- Si la liste n'est pas entièrement lisible, le résultat est au mieux « Douteux », avec une demande de nouvelle photo.
- Ce qui compte, ce sont toujours les indications du fabricant, le label ou ton autorité religieuse.
- Pas pour les allergies : pour cela, lis toujours l’emballage.
- Le tableau d'ingrédients a été établi par Listinta à partir de connaissances spécialisées générales, à titre indicatif. Les noms et les codes E suivent la liste des additifs alimentaires de l'UE.

CONFIDENTIALITÉ
Pour la lecture, la photo de la liste d'ingrédients (avec la langue et la région de l'app) est envoyée via notre propre relais à un service d'IA. Listinta ne la conserve pas. Ton profil, tes classements, ton Historique et tes questions aux fabricants restent sur ton iPhone et ne sont jamais transmis.

Gratuit : 10 vérifications. Le lexique, les questions aux fabricants et l'Historique restent gratuits. Ensuite, abonnement pour des vérifications illimitées ; tu vois les prix et la durée avant l'achat.
```

### Datenschutz-Absatz (FR)

Ce qui quitte l'appareil:

- Lors d'une vérification : jusqu'à 3 photos (liste, suite de la liste, label), recalculées en JPEG, côté le plus long 2048 px au maximum. En plus : langue de l'app, région et un identifiant d'appareil aléatoire (uniquement contre les abus). Trajet : notre propre relais Cloudflare, puis un service d'IA (par défaut OpenAI).
- Lors d'une question sur un ingrédient : uniquement ta question et un résumé de l'ingrédient (2 000 caractères au maximum), aucune photo.
- Jamais transmis : profil de vérification (régime, niveau de rigueur, choix personnels), classements, Historique, questions aux fabricants, corrections personnelles. Le résultat est calculé sur l'iPhone.
- Conservation : le relais ne stocke rien. Le service d'IA peut conserver brièvement les requêtes.
- Déclaration de confidentialité de l'app : données collectées « Photos », non liées à la personne, aucun suivi, finalité : fonctionnement de l'app.

## Español (ES)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Listinta | 8 |
| Untertitel | 30 | Comprueba los ingredientes | 26 |
| Werbetext | 170 | Fotografía la lista de ingredientes, ve cada ingrediente con su motivo y envía una pregunta lista al fabricante si algo no está claro. Sin código de barras ni veredictos. | 170 |
| Stichwörter | 100 | halal,kosher,vegano,vegetariano,aditivos,números E,etiqueta,gelatina,escáner,glosario,composición | 97 |

### Beschreibung (ES, 3266 Zeichen, Grenze 4000)

```text
Listinta lee la lista de ingredientes del envase y te muestra cada ingrediente por separado: con un motivo, con la fuente de la clasificación y, si el origen no está claro, con una pregunta lista para el fabricante.

No hace falta código de barras: fotografías la lista de ingredientes real, también en productos importados, de viaje y con recetas nuevas que no están en ninguna base de datos.

CÓMO FUNCIONA
- Eliges cómo comes: halal, kosher, vegetariano o vegano, también combinados, y si quieres la interpretación habitual o una estricta.
- Fotografías la lista de ingredientes (si hace falta, con una segunda foto para el resto de la lista y otra para un sello).
- Para cada ingrediente ves uno de tres niveles: «No se ha encontrado ningún ingrediente dudoso», «Dudoso» o «No encaja», junto con el motivo («Porque…»).
- El mismo texto leído y el mismo perfil dan siempre el mismo resultado, porque la clasificación se calcula en tu iPhone con la tabla de ingredientes integrada.

QUÉ PUEDES HACER CON ELLA
- Ves de dónde viene una clasificación: de la tabla, del envase, de tu propia indicación o de una suposición de la IA.
- Los puntos discutidos (por ejemplo, el alcohol como soporte en un aroma, el carmín, el marisco) los decides tú.
- Envías al fabricante una pregunta lista (copiar o compartir) y recibes un recordatorio al cabo de una semana si permites las notificaciones.
- Si introduces la respuesta del fabricante, se vuelve a comparar al momento.
- Comparas el texto leído con el envase, lo corriges y vuelves a comprobar.
- Preguntas por un ingrediente y recibes una explicación breve y general. No cambia la clasificación.
- Consultas números E e ingredientes en el glosario, sin conexión y sin suscripción, con fecha de actualización y fuente.
- Tu Historial reúne todas tus comprobaciones y productos guardados, con búsqueda, lista de la compra y opción de compartir como texto o tarjeta de imagen.

CON SINCERIDAD
- Listinta no emite ningún juicio religioso y no llama a nada «halal» ni «kosher». «No se ha encontrado ningún ingrediente dudoso» solo significa que nada en la lista habla en contra.
- Kosher: la app solo encuentra ingredientes que no encajan (y carne junto con leche). Que un producto sea kosher solo lo acredita un sello.
- La app muestra los sellos del envase, pero no los comprueba y por eso no cambian el nivel.
- Si la lista no se lee del todo, el resultado es como mucho «Dudoso», con la petición de una foto nueva.
- Lo decisivo son siempre los datos del fabricante, el sello o tu autoridad religiosa.
- No sirve para alergias: para eso, lee siempre el envase.
- Listinta ha elaborado la tabla de ingredientes a partir de conocimientos técnicos generales, a título orientativo. Los nombres y números E siguen la lista de aditivos alimentarios de la UE.

PRIVACIDAD
Para leerla, la foto de la lista de ingredientes (junto con el idioma y la región de la app) se envía a través de nuestro propio intermediario a un servicio de IA. Listinta no la guarda. Tu perfil, tus clasificaciones, tu Historial y tus preguntas a fabricantes se quedan en tu iPhone y nunca se transmiten.

Gratis: 10 comprobaciones. El glosario, las preguntas a fabricantes y el Historial siguen siendo gratis. Después, suscripción para comprobaciones ilimitadas; ves los precios y la duración antes de comprar.
```

### Datenschutz-Absatz (ES)

Lo que sale del dispositivo:

- Al comprobar: hasta 3 fotos (lista, resto de la lista, sello), recalculadas como JPEG, lado largo de 2048 px como máximo. Además: idioma de la app, región y un identificador de dispositivo aleatorio (solo contra abusos). Recorrido: nuestro propio intermediario en Cloudflare y después un servicio de IA (por defecto OpenAI).
- Al preguntar por un ingrediente: solo tu pregunta y un resumen del ingrediente (2000 caracteres como máximo), ninguna foto.
- Nunca se transmite: perfil de comprobación (forma de alimentación, nivel de rigor, elecciones propias), clasificaciones, Historial, preguntas a fabricantes, correcciones propias. El resultado se calcula en el iPhone.
- Conservación: el intermediario no guarda nada. El servicio de IA puede conservar las solicitudes durante poco tiempo.
- Declaración de privacidad de la app: se recopilan «Fotos», no vinculadas a la persona, sin seguimiento, finalidad: funcionamiento de la app.

## Italiano (IT)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Listinta | 8 |
| Untertitel | 30 | Controlla gli ingredienti | 25 |
| Werbetext | 170 | Fotografa l'elenco degli ingredienti, vedi ogni ingrediente con il suo motivo e manda una domanda pronta al produttore se hai dubbi. Senza codice a barre, senza giudizi. | 169 |
| Stichwörter | 100 | halal,kosher,vegano,vegetariano,additivi,codici E,etichetta,gelatina,scanner,glossario,alimenti | 95 |

### Beschreibung (IT, 3217 Zeichen, Grenze 4000)

```text
Listinta legge l'elenco degli ingredienti sulla confezione e ti mostra ogni ingrediente singolarmente: con un motivo, con la fonte della classificazione e, se l'origine non è chiara, con una domanda già pronta per il produttore.

Non serve il codice a barre: fotografi il vero elenco degli ingredienti, anche per prodotti importati, in viaggio e per nuove ricette che non compaiono in nessuna banca dati.

COME FUNZIONA
- Scegli come mangi: halal, kosher, vegetariano o vegano, anche combinati, e se vuoi l'interpretazione comune o una rigorosa.
- Fotografi l'elenco degli ingredienti (se serve, con una seconda foto per il resto dell'elenco e una per un bollino).
- Per ogni ingrediente vedi uno di tre livelli: «Nessun ingrediente dubbio trovato», «Dubbio» o «Non adatto», con il motivo («Perché…»).
- Lo stesso testo letto e lo stesso profilo danno sempre lo stesso risultato, perché la classificazione viene calcolata sul tuo iPhone con la tabella degli ingredienti integrata.

COSA PUOI FARE
- Vedi da dove viene una classificazione: dalla tabella, dalla confezione, da una tua indicazione o da un'ipotesi dell'IA.
- I punti controversi (per esempio l'alcol come supporto negli aromi, il carminio, i frutti di mare) li decidi tu.
- Mandi al produttore una domanda già pronta (copia o condividi) e ricevi un promemoria dopo una settimana, se consenti le notifiche.
- Se inserisci la risposta del produttore, il confronto viene rifatto subito.
- Confronti il testo letto con la confezione, lo correggi e controlli di nuovo.
- Chiedi informazioni su un ingrediente e ricevi una spiegazione breve e generale. Non cambia la classificazione.
- Cerchi numeri E e ingredienti nel glossario, senza rete e senza abbonamento, con data di aggiornamento e fonte.
- La tua Cronologia raccoglie tutti i controlli e i prodotti salvati, con ricerca, lista della spesa e condivisione come testo o scheda immagine.

IN TUTTA ONESTÀ
- Listinta non dà alcun giudizio religioso e non definisce nulla «halal» o «kosher». «Nessun ingrediente dubbio trovato» significa solo che nell'elenco nulla parla contro.
- Kosher: l'app trova solo gli ingredienti non adatti (e la carne insieme al latte). Che un prodotto sia kosher lo attesta solo un bollino.
- L'app mostra i bollini sulla confezione, ma non li verifica e quindi non cambiano il livello.
- Se l'elenco non è del tutto leggibile, il risultato è al massimo «Dubbio», con la richiesta di una nuova foto.
- Contano sempre le indicazioni del produttore, il bollino o la tua autorità religiosa.
- Non per le allergie: per quelle leggi sempre la confezione.
- La tabella degli ingredienti è stata compilata da Listinta in base a conoscenze tecniche generali, a titolo indicativo. Nomi e numeri E seguono l'elenco UE degli additivi alimentari.

PRIVACY
Per la lettura, la foto dell'elenco degli ingredienti (con la lingua e la regione dell'app) viene inviata tramite un nostro intermediario a un servizio di IA. Listinta non la conserva. Il tuo profilo, le tue classificazioni, la tua Cronologia e le tue domande ai produttori restano sul tuo iPhone e non vengono mai trasmessi.

Gratis: 10 controlli. Glossario, domande ai produttori e Cronologia restano gratuiti. Poi abbonamento per controlli illimitati; vedi prezzi e durata prima dell'acquisto.
```

### Datenschutz-Absatz (IT)

Che cosa lascia il dispositivo:

- Durante un controllo: fino a 3 foto (elenco, resto dell'elenco, bollino), ricalcolate come JPEG, lato lungo al massimo 2048 px. Inoltre: lingua dell'app, regione e un identificativo casuale del dispositivo (solo contro gli abusi). Percorso: nostro intermediario su Cloudflare, poi un servizio di IA (predefinito OpenAI).
- Quando chiedi informazioni su un ingrediente: solo la tua domanda e un riassunto dell'ingrediente (al massimo 2000 caratteri), nessuna foto.
- Mai trasmessi: profilo di controllo (alimentazione, livello di rigore, scelte personali), classificazioni, Cronologia, domande ai produttori, correzioni personali. Il risultato nasce sull'iPhone.
- Conservazione: l'intermediario non salva nulla. Il servizio di IA può conservare brevemente le richieste.
- Dichiarazione privacy dell'app: dati raccolti «Foto», non collegati alla persona, nessun tracciamento, scopo: funzionamento dell'app.

## Português europeu (PT)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Listinta | 8 |
| Untertitel | 30 | Lê rótulos, vê ingredientes | 27 |
| Werbetext | 170 | Fotografa a lista de ingredientes, vê cada ingrediente com o motivo e envia uma pergunta pronta ao fabricante quando algo não é claro. Sem código de barras, sem juízos. | 168 |
| Stichwörter | 100 | halal,kosher,vegan,vegetariano,aditivos,números E,rótulo,gelatina,composição,scanner,glossário | 94 |

### Beschreibung (PT, 3146 Zeichen, Grenze 4000)

```text
O Listinta lê a lista de ingredientes na embalagem e mostra-te cada ingrediente individualmente: com um motivo, com a fonte da classificação e, quando a origem não é clara, com uma pergunta pronta para o fabricante.

Sem código de barras: fotografas a lista de ingredientes verdadeira, também em produtos importados, em viagem e em receitas novas que não estão em nenhuma base de dados.

COMO FUNCIONA
- Escolhes como comes: halal, kosher, vegetariano ou vegan, também em combinação, e se queres a interpretação habitual ou uma estrita.
- Fotografas a lista de ingredientes (se for preciso, com uma segunda foto para o resto da lista e outra para um selo).
- Para cada ingrediente vês um de três níveis: «Nenhum ingrediente duvidoso encontrado», «Duvidoso» ou «Não se adequa», com o motivo («Porque…»).
- O mesmo texto lido e o mesmo perfil dão sempre o mesmo resultado, porque a classificação é calculada no teu iPhone com a tabela de ingredientes integrada.

O QUE PODES FAZER
- Vês de onde vem uma classificação: da tabela, da embalagem, da tua própria indicação ou de uma suposição da IA.
- Os pontos discutíveis (por exemplo, álcool como veículo num aroma, carmim, marisco) decides tu.
- Envias ao fabricante uma pergunta pronta (copiar ou partilhar) e recebes um lembrete ao fim de uma semana, se permitires notificações.
- Se introduzires a resposta do fabricante, a comparação é refeita de imediato.
- Comparas o texto lido com a embalagem, corriges e verificas de novo.
- Perguntas sobre um ingrediente e recebes uma explicação curta e geral. Não altera a classificação.
- Consultas números E e ingredientes no glossário, sem internet e sem subscrição, com data e fonte.
- O teu Histórico reúne todas as verificações e produtos guardados, com pesquisa, lista de compras e partilha como texto ou cartão de imagem.

COM HONESTIDADE
- O Listinta não dá nenhum parecer religioso e não chama «halal» nem «kosher» a nada. «Nenhum ingrediente duvidoso encontrado» significa apenas que nada na lista vai contra.
- Kosher: a app só encontra ingredientes que não se adequam (e carne juntamente com leite). Só um selo comprova que um produto é kosher.
- A app mostra os selos da embalagem, mas não os verifica e, por isso, não alteram o nível.
- Se a lista não estiver totalmente legível, o resultado é no máximo «Duvidoso», com o pedido de uma nova foto.
- O que conta são sempre as indicações do fabricante, o selo ou a tua autoridade religiosa.
- Não serve para alergias: para isso, lê sempre a embalagem.
- A tabela de ingredientes foi elaborada pelo Listinta com base em conhecimentos técnicos gerais, a título indicativo. Os nomes e números E seguem a lista de aditivos alimentares da UE.

PRIVACIDADE
Para a leitura, a foto da lista de ingredientes (com o idioma e a região da app) é enviada através do nosso próprio intermediário para um serviço de IA. O Listinta não a guarda. O teu perfil, as tuas classificações, o teu Histórico e as tuas perguntas aos fabricantes ficam no teu iPhone e nunca são transmitidos.

Grátis: 10 verificações. Glossário, perguntas aos fabricantes e Histórico continuam gratuitos. Depois, subscrição para verificações ilimitadas; vês os preços e a duração antes da compra.
```

### Datenschutz-Absatz (PT)

O que sai do dispositivo:

- Ao verificar: até 3 fotos (lista, resto da lista, selo), recalculadas em JPEG, lado maior com 2048 px no máximo. Além disso: idioma da app, região e um identificador aleatório do dispositivo (apenas contra abusos). Percurso: o nosso próprio intermediário na Cloudflare e depois um serviço de IA (predefinição OpenAI).
- Ao perguntar sobre um ingrediente: apenas a tua pergunta e um resumo do ingrediente (no máximo 2000 caracteres), nenhuma foto.
- Nunca transmitido: perfil de verificação (alimentação, nível de rigor, escolhas próprias), classificações, Histórico, perguntas aos fabricantes, correções próprias. O resultado é calculado no iPhone.
- Conservação: o intermediário não guarda nada. O serviço de IA pode reter os pedidos por pouco tempo.
- Declaração de privacidade da app: recolhe-se «Fotos», não associadas à pessoa, sem rastreio, finalidade: funcionamento da app.

## Nederlands (NL)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Listinta | 8 |
| Untertitel | 30 | Controleer de ingrediënten | 26 |
| Werbetext | 170 | Fotografeer de ingrediëntenlijst, zie elk ingrediënt met een reden en stuur de fabrikant een kant-en-klare vraag als iets onduidelijk is. Zonder barcode, zonder oordeel. | 169 |
| Stichwörter | 100 | halal,koosjer,vegan,vegetarisch,E-nummers,etiket,gelatine,additieven,ingrediëntenlijst,scanner | 94 |

### Beschreibung (NL, 3224 Zeichen, Grenze 4000)

```text
Listinta leest de ingrediëntenlijst op de verpakking en laat je elk ingrediënt apart zien: met een reden, met de bron van de inschatting en, als de herkomst onduidelijk is, met een kant-en-klare vraag aan de fabrikant.

Geen barcode nodig: je fotografeert de echte ingrediëntenlijst, ook bij importproducten, op reis en bij nieuwe recepturen die in geen enkele database staan.

ZO WERKT HET
- Je kiest hoe je eet: halal, koosjer, vegetarisch of vegan, ook gecombineerd, en of je de gangbare uitleg of een strenge wilt.
- Je fotografeert de ingrediëntenlijst (zo nodig met een tweede foto voor de rest van de lijst en een voor een keurmerk).
- Per ingrediënt zie je een van drie niveaus: 'Geen twijfelachtig ingrediënt gevonden', 'Twijfelachtig' of 'Past niet', met de reden ('Omdat …').
- Dezelfde gelezen tekst en hetzelfde profiel geven altijd hetzelfde resultaat, omdat de inschatting op je iPhone wordt berekend met de ingebouwde ingrediëntentabel.

WAT JE ERMEE KUNT
- Je ziet waar een inschatting vandaan komt: uit de tabel, van de verpakking, uit je eigen opgave of als vermoeden van de AI.
- Over omstreden punten (bijvoorbeeld alcohol als drager in aroma, karmijn, schaal- en schelpdieren) beslis je zelf.
- Je stuurt de fabrikant een kant-en-klare vraag (kopiëren of delen) en krijgt na een week een herinnering als je meldingen toestaat.
- Vul je het antwoord van de fabrikant in, dan wordt er meteen opnieuw vergeleken.
- Je vergelijkt de gelezen tekst met de verpakking, verbetert hem en controleert opnieuw.
- Je stelt een vraag over een ingrediënt en krijgt een korte, algemene uitleg. Die verandert de inschatting niet.
- Je zoekt E-nummers en ingrediënten op in het lexicon, zonder internet en zonder abonnement, met datum en bron.
- Je Geschiedenis verzamelt al je controles en bewaarde producten, met zoeken, boodschappenlijst en delen als tekst of afbeeldingskaart.

EERLIJK GEZEGD
- Listinta geeft geen religieus oordeel en noemt niets 'halal' of 'koosjer'. 'Geen twijfelachtig ingrediënt gevonden' betekent alleen dat er op de lijst niets tegen spreekt.
- Koosjer: de app vindt alleen ingrediënten die niet passen (en vlees samen met melk). Of een product koosjer is, blijkt alleen uit een keurmerk.
- Keurmerken op de verpakking toont de app wel, maar controleert ze niet en verandert daarom het niveau niet.
- Is de lijst niet helemaal leesbaar, dan is het resultaat hooguit 'Twijfelachtig', met het verzoek om een nieuwe foto.
- Doorslaggevend zijn altijd de gegevens van de fabrikant, het keurmerk of je religieuze instantie.
- Niet voor allergieën: lees daarvoor altijd de verpakking.
- De ingrediëntentabel is door Listinta samengesteld op basis van algemene vakkennis, onder voorbehoud. Namen en E-nummers volgen de EU-lijst van levensmiddelenadditieven.

PRIVACY
Om de lijst te lezen wordt de foto van de ingrediëntenlijst (samen met de taal en regio van de app) via onze eigen tussenschakel naar een AI-dienst gestuurd. Listinta bewaart de foto niet. Je profiel, je inschattingen, je Geschiedenis en je vragen aan fabrikanten blijven op je iPhone en worden nooit verstuurd.

Gratis: 10 controles. Lexicon, vragen aan fabrikanten en Geschiedenis blijven gratis. Daarna een abonnement voor onbeperkte controles; prijzen en looptijd zie je vóór de aankoop.
```

### Datenschutz-Absatz (NL)

Wat het apparaat verlaat:

- Bij controleren: maximaal 3 foto's (lijst, rest van de lijst, keurmerk), opnieuw berekend als JPEG, lange zijde maximaal 2048 px. Daarnaast: taal van de app, regio en een willekeurige apparaat-ID (alleen tegen misbruik). Route: onze eigen tussenschakel bij Cloudflare, daarna een AI-dienst (standaard OpenAI).
- Bij een vraag over een ingrediënt: alleen je vraag en een samenvatting van het ingrediënt (maximaal 2000 tekens), geen foto.
- Nooit verstuurd: controleprofiel (eetwijze, strengheid, eigen keuzes), inschattingen, Geschiedenis, vragen aan fabrikanten, eigen correcties. Het resultaat ontstaat op de iPhone.
- Bewaren: de tussenschakel slaat niets op. De AI-dienst kan verzoeken kort bewaren.
- Privacyverklaring van de app: verzameld wordt 'Foto's', niet gekoppeld aan de persoon, geen tracking, doel: functie van de app.

## Polski (PL)

| Feld | Grenze | Text | Zeichen |
| --- | --- | --- | --- |
| Name | 30 | Listinta | 8 |
| Untertitel | 30 | Sprawdź skład produktu | 22 |
| Werbetext | 170 | Sfotografuj listę składników, zobacz każdy składnik z uzasadnieniem, a gdy coś jest niejasne, wyślij producentowi gotowe pytanie. Bez kodu kreskowego, bez orzekania. | 165 |
| Stichwörter | 100 | halal,koszerny,wegański,wegetariański,składniki,E-numery,dodatki E,etykieta,żelatyna,skaner,leksykon | 100 |

### Beschreibung (PL, 3182 Zeichen, Grenze 4000)

```text
Listinta odczytuje listę składników z opakowania i pokazuje ci każdy składnik osobno: z uzasadnieniem, ze źródłem oceny, a gdy pochodzenie jest niejasne – z gotowym pytaniem do producenta.

Bez kodu kreskowego: fotografujesz prawdziwą listę składników, także w produktach z importu, w podróży i w nowych recepturach, których nie ma w żadnej bazie danych.

JAK TO DZIAŁA
- Wybierasz sposób odżywiania: halal, koszerny, wegetariański lub wegański, także kilka naraz, oraz czy chcesz typową, czy surową interpretację.
- Fotografujesz listę składników (w razie potrzeby z drugim zdjęciem reszty listy i jednym zdjęciem znaku na opakowaniu).
- Przy każdym składniku widzisz jeden z trzech poziomów: „Nie znaleziono wątpliwego składnika”, „Wątpliwe” lub „Nie pasuje”, wraz z powodem („Ponieważ…”).
- Ten sam odczytany tekst i ten sam profil dają zawsze ten sam wynik, bo ocena jest obliczana na twoim iPhonie za pomocą wbudowanej tabeli składników.

CO MOŻESZ Z NIĄ ZROBIĆ
- Widzisz, skąd pochodzi ocena: z tabeli, z opakowania, z twojej własnej informacji czy jako przypuszczenie AI.
- O spornych kwestiach (na przykład alkohol jako nośnik w aromacie, karmin, owoce morza) decydujesz ty.
- Wysyłasz producentowi gotowe pytanie (kopiując lub udostępniając) i po tygodniu dostajesz przypomnienie, jeśli zezwolisz na powiadomienia.
- Gdy wpiszesz odpowiedź producenta, porównanie od razu zostaje wykonane ponownie.
- Porównujesz odczytany tekst z opakowaniem, poprawiasz go i sprawdzasz ponownie.
- Pytasz o składnik i dostajesz krótkie, ogólne wyjaśnienie. Nie zmienia ono oceny.
- Sprawdzasz numery E i składniki w leksykonie, bez internetu i bez subskrypcji, z datą aktualizacji i źródłem.
- Twoja Historia zbiera wszystkie sprawdzenia i zapisane produkty, z wyszukiwaniem, listą zakupów i udostępnianiem jako tekst lub karta graficzna.

SZCZERZE MÓWIĄC
- Listinta nie wydaje żadnego orzeczenia religijnego i niczego nie nazywa „halal” ani „koszernym”. „Nie znaleziono wątpliwego składnika” oznacza tylko, że na liście nic nie przemawia przeciw.
- Koszerność: aplikacja znajduje tylko składniki, które nie pasują (oraz mięso razem z mlekiem). To, czy produkt jest koszerny, potwierdza tylko znak na opakowaniu.
- Znaki na opakowaniu aplikacja wyświetla, ale ich nie sprawdza, więc nie zmieniają one poziomu.
- Jeśli lista nie jest w pełni czytelna, wynik to najwyżej „Wątpliwe”, z prośbą o nowe zdjęcie.
- Rozstrzygające są zawsze informacje producenta, znak na opakowaniu lub twoja instytucja religijna.
- Nie przy alergiach: w takim przypadku zawsze czytaj opakowanie.
- Tabelę składników Listinta opracowała na podstawie ogólnej wiedzy fachowej; ma ona charakter orientacyjny. Nazwy i numery E są zgodne z unijnym wykazem dodatków do żywności.

PRYWATNOŚĆ
Aby odczytać listę, zdjęcie listy składników (wraz z językiem i regionem aplikacji) jest wysyłane przez nasz własny serwer pośredniczący do usługi AI. Listinta go nie przechowuje. Twój profil, twoje oceny, twoja Historia i twoje pytania do producentów pozostają na twoim iPhonie i nigdy nie są przesyłane.

Bezpłatnie: 10 sprawdzeń. Leksykon, pytania do producentów i Historia pozostają bezpłatne. Potem subskrypcja na nieograniczone sprawdzenia; ceny i okres subskrypcji widzisz przed zakupem.
```

### Datenschutz-Absatz (PL)

Co opuszcza urządzenie:

- Przy sprawdzaniu: do 3 zdjęć (lista, reszta listy, znak na opakowaniu), przeliczone do formatu JPEG, dłuższy bok najwyżej 2048 px. Do tego: język aplikacji, region i losowy identyfikator urządzenia (wyłącznie do ochrony przed nadużyciami). Droga: nasz własny serwer pośredniczący w Cloudflare, potem usługa AI (domyślnie OpenAI).
- Przy pytaniu o składnik: tylko twoje pytanie i podsumowanie składnika (najwyżej 2000 znaków), bez zdjęcia.
- Nigdy nie są przesyłane: profil sprawdzania (sposób odżywiania, poziom rygoru, własne wybory), oceny, Historia, pytania do producentów, własne poprawki. Wynik powstaje na iPhonie.
- Przechowywanie: serwer pośredniczący niczego nie zapisuje. Usługa AI może krótko przechowywać zapytania.
- Deklaracja prywatności aplikacji: zbierane są „Zdjęcia”, niepowiązane z osobą, bez śledzenia, cel: działanie aplikacji.
