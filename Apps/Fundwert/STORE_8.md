# Estimaro: Store-Paket in 8 Sprachen (Entwurf, Stand 16.12.2026)

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.
Ersetzt für die Texte `STORE.md` (Name „Fundwert“, 4.12.2026). Sprachen: de, en, fr, es, it, pt (Portugal), nl, pl.
Alle Regeln aus `STORE.md` gelten unverändert (keine Trefferquote, keine Echtheitsversprechen, keine fremden Namen in Stichwörtern,
ehrliche Datenangabe, keine festen Preise, nur Gebautes). Längen in eckigen Klammern sind mit Python (`len`) gemessen.

## Was sich gegenüber STORE.md geändert hat

- Name jetzt „Estimaro“ (Name beginnt in jeder Sprache mit „Estimaro“). Datenschutz-Adresse unverändert (Ordner heißt noch `fundwert`).
- Neu aufgenommen (im Code gefunden): Reiter „Fragen“ (`QuestionsView`, `tab.questions`), Wert als Spanne in offener Klammer („Wertklammer“,
  `Parts.swift`), Rückfrage „Passt die Spanne …?“ (`plaus.question`, Antwort bleibt auf dem iPhone, `plaus.yes.done`), Sprachwahl für
  8 Sprachen im Profil (`LanguagePicker`, `FundLanguage.options`), Menü Start · Fragen · Kamera (runder Knopf) · Sammlung · Profil (`RootView`).
- Datenangabe genauer: bei Fragen zum Stück gehen zusätzlich die Frage (und bis zu drei Belegfotos, `AskSheet`) an den KI-Dienst; „Antwort zur Lage“
  heißt jetzt „Antworten aus dem Fragebogen“, weil auch der Möbel-Bereich Antworten (Ziel, Geschick) sendet (`mw.privacy.sentence`).
  Bitte vor dem Einreichen gegen `APP.md` A17 prüfen.
- Flohmarkt: „Gegenangebot“ heißt jetzt „Vorschlag zum Handeln“ (App-Text „Biete etwa …“); Urteile wie in der App: lohnt sich, lohnt sich wenn echt, Wert unklar, lieber liegen lassen.
- Gesamtwert: „unklare Stücke getrennt gezählt“ ersetzt durch „unklare Stücke zählen nicht mit“ (so steht es in `collection.unclear`).
- Gekürzt wegen der 4000 Zeichen (Funktion bleibt in der App, steht nur nicht mehr im Text): Einleitungssatz mit Erbstück/Haushaltsauflösung (steht im Untertitel),
  Punkt „Du weißt mehr? Ergänze und lass neu einschätzen“, Beispiele „für Versicherung oder Erbengemeinschaft“, Aufzählung der acht Leitfäden.
- Entfernt, weil nicht belegt: „Grün wird ein Urteil nur, wenn die Echtheit belegt ist“ und „Wert nach Zustand“ (im Code nicht eindeutig gefunden).

- 24.12.2026: Punkt „Nachlass aufteilen“ aufgenommen (`Teilung.swift`), dafür die Aufzählung der Menüpunkte gestrichen (wegen 4000 Zeichen).

## Alte Funktionen, die im Code NICHT gefunden wurden (gestrichen)

Keine. Alle Punkte der alten Fassung sind belegt: PDF (`export.pdf`, `FindDetailView`, `CollectionView`), Tabelle CSV (`export.csv`), Regale
(`shelf.*`), Suche (`search.prompt`), Leitfäden (acht: Fotos, Marken, Porzellan, Silber, Kopien, Pflege, Verkaufen, vor dem Verkauf klären; `AntiqueGuidesView`),
Möbel-Bereich (`Sources/Furniture`), Flohmarkt-Urteil (`FleaMarketView`), „Verkaufte Stücke ansehen“ und „Ähnliche Bilder suchen“ (`SoldItems.swift`),
Merkmal-Checkliste, Mappe für Gutachter, Anfrage an Auktionshaus und Anzeigentext, Sicherung (`Backup.swift`), Fragen zum Stück, 3 Gratis-Einschätzungen,
10 am Tag und 100 im Monat (`FairUse`), Jahresabo mit 7 Tagen und Monatsabo (`Recipe.swift`). Das Wort „Bestandsliste“ steht nicht mehr im Text (die Liste heißt jetzt Tabelle/CSV).
Bildschirmfotos zu diesen Punkten sind nicht geprüft; die Hinweise der alten Fassung („erst nach grünem Bau und Bildschirmfotos bewerben“) gelten weiter.

Preise stehen nirgends als Betrag. Apple-Nutzungsbedingungen: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/


## Deutsch (de)

**Name (28):** Estimaro: Antik & Kunst Wert

**Untertitel (25):** Erbstück & Flohmarkt-Fund

**Werbetext (137):** Foto machen, Wertspanne mit Begründung sehen, Stücke vergleichen. Am Flohmarkt ein ehrliches Urteil. Kein Konto, 3 Einschätzungen gratis.

**Stichwörter (97):** antiquitäten,porzellan,silber,trödel,sammlung,punze,gemälde,möbel,auktion,schätzen,uhr,marke,glas

**Beschreibung (3960 von 4000):**

Estimaro hilft dir einzuschätzen, was ein altes Stück sein könnte und was es grob wert ist: Porzellan, Silber, Bilder, Uhren, Glas, Möbel und mehr.

SO GEHT'S
• Foto machen, bis zu vier Bilder: das ganze Stück, die Marke, die Signatur, ein Detail. Die App sagt dir, welches Foto noch fehlt.
• Estimaro nennt Art, Zeit, Herkunft und Material und zeigt, woran es das erkannt hat.
• Der Wert steht als grobe Spanne in einer offenen Klammer, nie als einzelne Zahl, mit Begründung. Getrennt siehst du, was Händler verlangen. Ist ein Stück nicht sicher bestimmt, zeigt Estimaro bewusst keinen Wert.
• Unter jeder Einschätzung fragt die App: „Passt die Spanne zu dem, was du über das Stück weißt?“ Deine Antwort bleibt auf dem iPhone.
• Mit einem Tipp verkaufte Stücke ansehen oder ähnliche Bilder suchen. Findest du einen echten Verkaufspreis, trägst du ihn ein; er ersetzt dann die Schätzung.

FRAGEN ZUM STÜCK
Im Reiter „Fragen“ fragst du zu deinen eigenen Stücken: Pflege, Verkauf, Marke, Nachbau, Geschichte. Die Antwort bezieht sich auf deine Fotos und Angaben.

AM FLOHMARKT
Preis am Stand eingeben, Foto machen, Urteil lesen: lohnt sich, lohnt sich wenn echt, wert unklar oder lieber liegen lassen. Mit einem Vorschlag zum Handeln. Den Standpreis rechnet das iPhone, er wird nicht gesendet.

ORIGINAL ODER NACHBILDUNG
Estimaro zeigt Hinweise auf Nachbildungen und eine Merkmal-Checkliste zum Abhaken, mit eigenen Belegfotos. Eine Echtheitsgarantie gibt die App nicht.

DEINE SAMMLUNG
• Gesamtwert als Spanne; Stücke mit unklarem Wert zählen nicht mit.
• Regale nach Ort oder Thema, Suche nach Stück, Material und Notiz.
• Bericht je Stück und Sammlung als PDF, die ganze Liste als Tabelle (CSV).
• Fertige Anfrage an ein Auktionshaus oder ein Anzeigentext, zum Kopieren oder Teilen.
• Möbel mit eigener Rechnung: so lassen, auffrischen oder herrichten.
• Acht Leitfäden ohne Internet, von guten Fotos bis Verkaufen.
• Nachlass aufteilen: Personen und Wünsche eintragen, Vorschlag mit gerechtem Ausgleich bekommen, Liste teilen. Die Namen bleiben auf dem iPhone.

WANN DU BESSER EINEN PROFI FRAGST
Bei hohen Werten, bedeutenden Herstellern oder unklarer Echtheit sagt Estimaro dir das und hilft mit einer Mappe für Gutachter oder Auktionshaus. Die App ersetzt kein Gutachten.

GUT ZU WISSEN
• Kein Konto. Sammlung, Belegfotos, Notizen und eingetragene Werte speichert Estimaro nur auf diesem iPhone. Sichern kannst du sie als Datei.
• Vor der ersten Auswertung zeigt die App, was an wen geht: die Fotos und bestimmte Angaben (Sprache, Land, deine Antworten aus dem Fragebogen, freiwillig eingetippter Text, bei Fragen deine Frage) gehen über unseren Vermittler an OpenAI; von uns nicht gespeichert und nicht zum Training verwendet, der KI-Dienst kann Anfragen kurz vorhalten. Stimmst du nicht zu, wird nichts gesendet.
• Getrennt davon: Nur wenn du „Verkaufte Stücke ansehen“ oder „Ähnliche Bilder suchen“ antippst, geht ein Suchbegriff an eBay beziehungsweise Google. Kein Foto.
• Die Einschätzung macht eine KI. Sie kann sich irren.
• Estimaro ist unabhängig und nicht mit eBay, Google oder einem Auktionshaus verbunden.

PREMIUM
• Ohne Abo: 3 Einschätzungen gratis, ohne Testzeit und ohne Ablaufdatum. Sammlung, Checkliste, Leitfäden und Sicherung bleiben immer gratis.
• Mit Abo bis zu 10 Einschätzungen am Tag und 100 im Monat, Fragen zum Stück eingeschlossen. Gezählt werden nur gelungene Auswertungen.
• Zwei Preise: jährlich (für neue Abonnenten mit 7 Tagen gratis) oder monatlich. Kein Wochenabo. Den Preis in deinem Land und den Tag der ersten Abbuchung siehst du vor dem Kauf in der App.
• Das Abo verlängert sich automatisch, wenn du es nicht mindestens 24 Stunden vor Ablauf kündigst. Kündigen: iPhone-Einstellungen, dein Name, Abonnements. Die Zahlung läuft über dein Apple-Konto.
• Nutzungsbedingungen: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Datenschutz: https://nielspiter.github.io/Neue-App/fundwert/privacy.html

## English (en)

**Name (29):** Estimaro: Antique & Art Value

**Untertitel (29):** Heirlooms & flea market finds

**Werbetext (135):** Take a photo, see a value range with reasons, compare sold items. A straight verdict at the flea market. No account, 3 appraisals free.

**Stichwörter (97):** porcelain,silver,collectibles,hallmark,painting,auction,vintage,pottery,clock,furniture,appraisal

**Beschreibung (3793 von 4000):**

Estimaro helps you work out what an old piece might be and roughly what it is worth: porcelain, silver, paintings, clocks, glass, furniture and more.

HOW IT WORKS
• Take up to four photos: the whole piece, the mark, the signature, a detail. The app tells you which photo is still missing.
• Estimaro names type, period, origin and material and shows what it based them on.
• The value appears as a rough range in an open bracket, never as a single number, with reasons. Separately you see what dealers ask. If a piece is not clearly identified, Estimaro deliberately shows no value.
• Below every estimate the app asks: "Does the range match what you know about the piece?" Your answer stays on your iPhone.
• With one tap, look at sold items or search for similar images. If you find a real sale price, enter it; it then replaces the estimate.

QUESTIONS ABOUT A PIECE
In the "Questions" tab you ask about your own pieces: care, selling, marks, reproductions, history. The answer draws on your photos and details.

AT THE FLEA MARKET
Enter the stall price, take a photo, read the verdict: worth it, worth it if genuine, value unclear or better leave it. With a suggestion for haggling. The iPhone does the maths on the stall price; it is not sent.

ORIGINAL OR REPRODUCTION
Estimaro shows signs of reproductions and a checklist of features to tick, with your own evidence photos. The app gives no guarantee of authenticity.

YOUR COLLECTION
• Total value as a range; pieces with an unclear value are not counted.
• Shelves by place or theme, search by piece, material and note.
• Report per piece and for the whole collection as PDF, the full list as a table (CSV).
• Ready-made enquiry to an auction house or a listing text, to copy or share.
• Furniture with its own sums: leave as is, refresh or restore.
• Eight offline guides, from good photos to selling.
• Divide an estate: enter people and wishes, get a suggested split with a fair settlement, share the list. The names stay on the iPhone.

WHEN TO ASK A PROFESSIONAL
For high values, important makers or unclear authenticity, Estimaro tells you so and helps with a folder for an appraiser or auction house. The app does not replace an appraisal.

GOOD TO KNOW
• No account. Estimaro stores your collection, evidence photos, notes and entered values only on this iPhone. You can back them up as a file.
• Before the first analysis the app shows what goes to whom: the photos and certain details (language, country, your questionnaire answers, optional typed text, for questions your question) go through our relay to OpenAI; we do not store them or use them for training, the AI service may keep requests for a short time. If you decline, nothing is sent.
• Separately: only when you tap "See sold items" or "Search similar images" does a search term go to eBay or Google. No photo.
• The estimate is made by an AI. It can be wrong.
• Estimaro is independent and not affiliated with eBay, Google or any auction house.

PREMIUM
• Without a subscription: 3 appraisals free, no trial period, no expiry. Collection, checklist, guides and backup always stay free.
• With a subscription up to 10 appraisals a day and 100 a month, questions about a piece included. Only successful analyses count.
• Two prices: yearly (with a 7-day free trial for new subscribers) or monthly. No weekly plan. The app shows the price for your country and the date of the first charge before you buy.
• The subscription renews automatically unless you cancel at least 24 hours before the end of the period. Cancel: iPhone Settings, your name, Subscriptions. Payment is charged to your Apple account.
• Terms of use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy policy: https://nielspiter.github.io/Neue-App/fundwert/privacy.html

## Français (fr)

**Name (27):** Estimaro : Antiquités & Art

**Untertitel (29):** Brocante et objets d'héritage

**Werbetext (154):** Prends une photo, vois une fourchette de valeur avec ses raisons, compare les ventes. À la brocante, un avis honnête. Sans compte, 3 estimations offertes.

**Stichwörter (98):** porcelaine,argenterie,collection,poinçon,tableau,meuble,enchères,vintage,estimation,valeur,pendule

**Beschreibung (3976 von 4000):**

Estimaro t'aide à comprendre ce que pourrait être un objet ancien et ce qu'il vaut à peu près : porcelaine, argenterie, tableaux, horloges, verre, meubles et plus encore.

COMMENT ÇA MARCHE
• Prends jusqu'à quatre photos : l'objet entier, la marque, la signature, un détail. L'appli te dit quelle photo manque.
• Estimaro indique le type, l'époque, l'origine et la matière, et montre sur quoi elle s'appuie.
• La valeur s'affiche en fourchette approximative entre crochets ouverts, jamais comme un chiffre unique, avec ses raisons. À part : les prix demandés par les pros. Si l'objet n'est pas identifié avec certitude, aucune valeur n'est affichée.
• L'appli demande aussi : « La fourchette correspond-elle à ce que tu sais de l'objet ? » Ta réponse reste sur ton iPhone.
• D'un geste, vois des objets vendus ou cherche des images similaires. Un vrai prix de vente trouvé ? Saisis-le : il remplace l'estimation.

QUESTIONS SUR UN OBJET
Dans l'onglet « Questions », tu poses des questions sur tes objets : entretien, vente, marque, copie, histoire. La réponse s'appuie sur tes photos.

À LA BROCANTE
Saisis le prix affiché, prends une photo, lis l'avis : ça vaut le coup, ça vaut le coup si c'est authentique, valeur incertaine ou mieux vaut laisser. Avec une idée pour marchander. L'iPhone calcule le prix affiché, il n'est pas envoyé.

ORIGINAL OU COPIE
Estimaro montre des indices de copies et une liste de contrôle à cocher, avec tes photos justificatives. L'appli ne garantit pas l'authenticité.

TA COLLECTION
• Valeur totale en fourchette ; les objets de valeur incertaine ne sont pas comptés.
• Étagères par lieu ou thème, recherche par objet, matière et note.
• Rapport PDF par objet ou pour toute la collection, liste en tableau (CSV).
• Demande prête pour une maison de ventes ou texte d'annonce, à partager.
• Meubles avec calcul à part : laisser, rafraîchir ou restaurer.
• Huit guides sans internet, des bonnes photos à la vente.
• Partager un héritage : souhaits, proposition équitable, liste à envoyer.

QUAND DEMANDER À UN PROFESSIONNEL
Pour les valeurs élevées ou une authenticité incertaine, Estimaro te le dit et t'aide avec un dossier pour un expert. L'appli ne remplace pas une expertise.

BON À SAVOIR
• Pas de compte. Estimaro ne conserve ta collection, tes photos, tes notes et les valeurs saisies que sur cet iPhone. Sauvegarde possible dans un fichier.
• Avant la première analyse, l'appli montre ce qui part et vers qui : les photos et certaines indications (langue, pays, tes réponses au questionnaire, texte saisi facultatif, pour les questions ta question) passent par notre relais vers OpenAI ; nous ne les conservons pas et ne les utilisons pas pour l'entraînement, le service d'IA peut garder les requêtes brièvement. Si tu refuses, rien n'est envoyé.
• À part : seulement si tu touches « Voir les objets vendus » ou « Rechercher des images similaires », un terme de recherche est envoyé à eBay ou à Google. Aucune photo.
• L'estimation est faite par une IA. Elle peut se tromper.
• Estimaro est indépendante et n'est liée ni à eBay, ni à Google, ni à une maison de vente.

PREMIUM
• Sans abonnement : 3 estimations offertes, sans essai ni expiration. Collection, liste de contrôle, guides et sauvegarde restent gratuits.
• Avec abonnement : jusqu'à 10 estimations par jour et 100 par mois, questions incluses. Seules les analyses réussies comptent.
• Deux tarifs : annuel (7 jours gratuits pour les nouveaux abonnés) ou mensuel. Pas d'abonnement hebdomadaire. Prix pour ton pays et date du premier prélèvement affichés avant l'achat.
• L'abonnement se renouvelle automatiquement, sauf si tu le résilies au moins 24 heures avant la fin de la période. Résiliation : Réglages de l'iPhone, ton nom, Abonnements. Le paiement est prélevé sur ton compte Apple.
• Conditions d'utilisation : https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Politique de confidentialité : https://nielspiter.github.io/Neue-App/fundwert/privacy.html

## Español (es)

**Name (29):** Estimaro: Antigüedades y Arte

**Untertitel (29):** Rastro, herencias y hallazgos

**Werbetext (138):** Haz una foto, ve un rango de valor con sus razones, compara ventas. En el rastro, un veredicto honesto. Sin cuenta, 3 valoraciones gratis.

**Stichwörter (90):** porcelana,plata,colección,sello,cuadro,mueble,subasta,vintage,tasar,valor,reloj,mercadillo

**Beschreibung (3979 von 4000):**

Estimaro te ayuda a averiguar qué puede ser una pieza antigua y cuánto vale, más o menos: porcelana, plata, cuadros, relojes, cristal, muebles y mucho más.

CÓMO FUNCIONA
• Haz hasta cuatro fotos: la pieza entera, la marca, la firma, un detalle. La app te dice qué foto falta todavía.
• Estimaro indica tipo, época, origen y material, y muestra en qué se basa.
• El valor aparece como un rango aproximado entre corchetes abiertos, nunca como una sola cifra, con sus razones. Aparte ves lo que piden los profesionales. Si una pieza no está identificada con seguridad, Estimaro no muestra ningún valor a propósito.
• Debajo de cada valoración, la app te pregunta: «¿El rango encaja con lo que sabes de la pieza?». Tu respuesta se queda en tu iPhone.
• Con un toque, mira piezas vendidas o busca imágenes similares. Si hallas un precio de venta real, anótalo: sustituye a la estimación.

PREGUNTAS SOBRE UNA PIEZA
En la pestaña «Preguntas» preguntas por tus propias piezas: cuidado, venta, marca, réplicas, historia. La respuesta se basa en tus fotos y tus datos.

EN EL RASTRO
Introduce el precio del puesto, haz una foto y lee el veredicto: merece la pena, merece la pena si es auténtica, valor poco claro o mejor dejarla. Con una idea para regatear. El iPhone calcula el precio del puesto; no se envía.

ORIGINAL O RÉPLICA
Estimaro muestra indicios de réplicas y una lista de comprobación para ir marcando, con tus propias fotos de respaldo. La app no garantiza la autenticidad.

TU COLECCIÓN
• Valor total como rango; las piezas de valor poco claro no se cuentan.
• Estantes por lugar o tema, búsqueda por pieza, material y nota.
• Informe por pieza y de toda la colección en PDF, la lista completa como tabla (CSV).
• Consulta lista para una casa de subastas o texto de anuncio, para copiar o compartir.
• Muebles con su propio cálculo: dejar como están, renovar o restaurar.
• Ocho guías sin internet, de buenas fotos a vender.
• Repartir una herencia: deseos, propuesta con compensación justa, lista para enviar.

CUÁNDO PREGUNTAR A UN PROFESIONAL
Con valores altos, fabricantes importantes o autenticidad dudosa, Estimaro te lo dice y te ayuda con una carpeta para un tasador o una casa de subastas. La app no sustituye una tasación.

CONVIENE SABER
• Sin cuenta. Estimaro guarda tu colección, las fotos de respaldo, las notas y los valores anotados solo en este iPhone. Puedes hacer una copia de seguridad en un archivo.
• Antes del primer análisis, la app muestra qué se envía y a quién: las fotos y ciertos datos (idioma, país, tus respuestas del cuestionario, texto opcional, en las preguntas tu pregunta) pasan por nuestro intermediario hasta OpenAI; no los guardamos ni los usamos para entrenar, y el servicio de IA puede conservar las solicitudes un tiempo breve. Si no aceptas, no se envía nada.
• Aparte: solo si tocas «Ver objetos vendidos» o «Buscar imágenes similares», se envía un término de búsqueda a eBay o a Google. Ninguna foto.
• La valoración la hace una IA. Puede equivocarse.
• Estimaro es independiente y no está vinculada a eBay, Google ni a ninguna casa de subastas.

PREMIUM
• Sin suscripción: 3 valoraciones gratis, sin periodo de prueba y sin caducidad. Colección, lista de comprobación, guías y copia de seguridad son siempre gratis.
• Con suscripción: hasta 10 valoraciones al día y 100 al mes, preguntas sobre una pieza incluidas. Solo cuentan los análisis conseguidos.
• Dos precios: anual (con 7 días de prueba gratis para nuevos suscriptores) o mensual. Sin plan semanal. La app muestra el precio en tu país y la fecha del primer cargo antes de comprar.
• La suscripción se renueva automáticamente salvo que la canceles al menos 24 horas antes de que termine el periodo. Cancelar: Ajustes del iPhone, tu nombre, Suscripciones. El pago se carga a tu cuenta de Apple.
• Condiciones de uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Política de privacidad: https://nielspiter.github.io/Neue-App/fundwert/privacy.html

## Italiano (it)

**Name (29):** Estimaro: Antiquariato e Arte

**Untertitel (28):** Mercatino, eredità, scoperte

**Werbetext (144):** Scatta una foto, vedi un intervallo di valore con i motivi, confronta i venduti. Al mercatino un verdetto onesto. Senza account, 3 stime gratis.

**Stichwörter (90):** porcellana,argento,collezione,punzone,dipinto,mobile,asta,vintage,valutare,valore,orologio

**Beschreibung (3925 von 4000):**

Estimaro ti aiuta a capire che cosa potrebbe essere un oggetto antico e quanto vale all'incirca: porcellana, argento, quadri, orologi, vetro, mobili e altro.

COME FUNZIONA
• Scatta fino a quattro foto: l'oggetto intero, il marchio, la firma, un dettaglio. L'app ti dice quale foto manca ancora.
• Estimaro indica tipo, epoca, provenienza e materiale e mostra su che cosa si basa.
• Il valore compare come intervallo approssimativo tra parentesi aperte, mai come numero unico, con i motivi. A parte vedi quanto chiedono i commercianti. Se un oggetto non è identificato con sicurezza, Estimaro non mostra volutamente alcun valore.
• Sotto ogni stima l'app ti chiede: «L'intervallo corrisponde a ciò che sai dell'oggetto?» La tua risposta resta sul tuo iPhone.
• Con un tocco guarda i pezzi venduti o cerca immagini simili. Se trovi un vero prezzo di vendita, inseriscilo: sostituisce la stima.

DOMANDE SU UN OGGETTO
Nella scheda «Domande» chiedi dei tuoi oggetti: cura, vendita, marchio, copie, storia. La risposta si basa sulle tue foto e sui tuoi dati.

AL MERCATINO
Inserisci il prezzo della bancarella, scatta una foto e leggi il verdetto: conviene, conviene se autentico, valore incerto o meglio lasciar stare. Con un'idea per trattare. Il prezzo della bancarella lo calcola l'iPhone, non viene inviato.

ORIGINALE O COPIA
Estimaro mostra indizi di copie e una lista di controllo da spuntare, con le tue foto di prova. L'app non garantisce l'autenticità.

LA TUA COLLEZIONE
• Valore totale come intervallo; gli oggetti di valore incerto non vengono contati.
• Scaffali per luogo o tema, ricerca per oggetto, materiale e nota.
• Scheda per oggetto e per l'intera collezione in PDF, elenco completo come tabella (CSV).
• Richiesta pronta per una casa d'aste o testo d'annuncio, da copiare o condividere.
• Mobili con un calcolo a parte: lasciare così, rinfrescare o restaurare.
• Otto guide senza internet, dalle buone foto alla vendita.
• Dividere un'eredità: persone e desideri, proposta con conguaglio equo, elenco da condividere. I nomi restano sull'iPhone.

QUANDO CHIEDERE A UN ESPERTO
Per valori alti, produttori importanti o autenticità incerta, Estimaro te lo dice e ti aiuta con una cartella per un perito o una casa d'aste. L'app non sostituisce una perizia.

DA SAPERE
• Nessun account. Estimaro salva collezione, foto di prova, note e valori inseriti solo su questo iPhone. Puoi salvarli come file.
• Prima della prima analisi l'app mostra che cosa va a chi: le foto e alcuni dati (lingua, paese, le tue risposte al questionario, testo facoltativo, per le domande la tua domanda) passano dal nostro intermediario a OpenAI; non li conserviamo e non li usiamo per l'addestramento, il servizio di IA può trattenere le richieste per breve tempo. Se non accetti, non viene inviato nulla.
• A parte: solo se tocchi «Vedi pezzi venduti» o «Cerca immagini simili», un termine di ricerca va a eBay o a Google. Nessuna foto.
• La stima la fa un'IA. Può sbagliare.
• Estimaro è indipendente e non è collegata a eBay, Google o a una casa d'aste.

PREMIUM
• Senza abbonamento: 3 stime gratis, senza prova e senza scadenza. Collezione, lista di controllo, guide e salvataggio restano sempre gratis.
• Con l'abbonamento fino a 10 stime al giorno e 100 al mese, domande su un oggetto incluse. Contano solo le analisi riuscite.
• Due prezzi: annuale (con 7 giorni di prova gratuita per i nuovi abbonati) o mensile. Nessun abbonamento settimanale. L'app mostra il prezzo per il tuo paese e la data del primo addebito prima dell'acquisto.
• L'abbonamento si rinnova automaticamente se non lo annulli almeno 24 ore prima della fine del periodo. Annullare: Impostazioni di iPhone, il tuo nome, Abbonamenti. Il pagamento viene addebitato sul tuo ID Apple.
• Condizioni d'uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Informativa sulla privacy: https://nielspiter.github.io/Neue-App/fundwert/privacy.html

## Português (Portugal) (pt)

**Name (29):** Estimaro: Antiguidades e Arte

**Untertitel (29):** Feira de velharias e heranças

**Werbetext (147):** Tira uma foto, vê um intervalo de valor com as razões, compara vendas. Na feira de velharias, um veredicto honesto. Sem conta, 3 avaliações grátis.

**Stichwörter (92):** porcelana,prata,coleção,punção,pintura,mobília,leilão,vintage,avaliar,valor,relógio,cerâmica

**Beschreibung (3975 von 4000):**

O Estimaro ajuda-te a perceber o que pode ser uma peça antiga e quanto vale, mais ou menos: porcelana, prata, quadros, relógios, vidro, móveis e muito mais.

COMO FUNCIONA
• Tira até quatro fotos: a peça inteira, a marca, a assinatura, um pormenor. A app diz-te que foto ainda falta.
• O Estimaro indica tipo, época, origem e material e mostra em que se baseia.
• O valor surge como um intervalo aproximado entre parênteses retos abertos, nunca como um número único, com as razões. À parte, vês o que os comerciantes pedem. Se uma peça não estiver identificada com segurança, o Estimaro não mostra valor, de propósito.
• Por baixo de cada avaliação, a app pergunta: «O intervalo corresponde ao que sabes sobre a peça?» A tua resposta fica no teu iPhone.
• Com um toque, vê peças vendidas ou pesquisa imagens semelhantes. Se encontrares um preço de venda real, regista-o: passa a substituir a estimativa.

PERGUNTAS SOBRE UMA PEÇA
No separador «Perguntas» perguntas sobre as tuas peças: cuidados, venda, marca, cópias, história. A resposta baseia-se nas tuas fotos e nos teus dados.

NA FEIRA DE VELHARIAS
Introduz o preço da banca, tira uma foto e lê o veredicto: compensa, compensa se for autêntica, valor incerto ou melhor deixar. Com uma sugestão para regatear. O iPhone calcula o preço da banca; não é enviado.

ORIGINAL OU CÓPIA
O Estimaro mostra indícios de cópias e uma lista de verificação para assinalar, com as tuas próprias fotos de prova. A app não garante a autenticidade.

A TUA COLEÇÃO
• Valor total como intervalo; peças de valor incerto não são contadas.
• Prateleiras por local ou tema, pesquisa por peça, material e nota.
• Relatório por peça e de toda a coleção em PDF, lista completa como tabela (CSV).
• Pedido pronto para uma casa de leilões ou texto de anúncio, para copiar ou partilhar.
• Móveis com cálculo próprio: deixar como estão, renovar ou restaurar.
• Oito guias sem internet, das boas fotos à venda.
• Dividir uma herança: pessoas e desejos, sugestão com compensação justa, lista para partilhar. Os nomes ficam no iPhone.

QUANDO PERGUNTAR A UM PROFISSIONAL
Com valores altos, fabricantes importantes ou autenticidade incerta, o Estimaro diz-te e ajuda com uma pasta para um perito ou casa de leilões. A app não substitui uma peritagem.

BOM SABER
• Sem conta. O Estimaro guarda a tua coleção, as fotos de prova, as notas e os valores registados apenas neste iPhone. Podes fazer uma cópia de segurança num ficheiro.
• Antes da primeira análise, a app mostra o que vai para quem: as fotos e certos dados (idioma, país, as tuas respostas ao questionário, texto opcional, nas perguntas a tua pergunta) passam pelo nosso intermediário até à OpenAI; não os guardamos nem os usamos para treino, o serviço de IA pode reter os pedidos por pouco tempo. Se não aceitares, não é enviado nada.
• À parte: só quando tocas em «Ver peças vendidas» ou «Pesquisar imagens semelhantes» é enviado um termo de pesquisa ao eBay ou à Google. Nenhuma foto.
• A avaliação é feita por uma IA. Pode enganar-se.
• O Estimaro é independente e não está ligado ao eBay, à Google nem a qualquer casa de leilões.

PREMIUM
• Sem subscrição: 3 avaliações grátis, sem período de teste e sem prazo. Coleção, lista de verificação, guias e cópia de segurança são sempre grátis.
• Com subscrição: até 10 avaliações por dia e 100 por mês, perguntas sobre uma peça incluídas. Só contam as análises bem-sucedidas.
• Dois preços: anual (com 7 dias de teste grátis para novos subscritores) ou mensal. Sem plano semanal. A app mostra o preço no teu país e a data da primeira cobrança antes da compra.
• A subscrição renova automaticamente, a menos que a cancelares pelo menos 24 horas antes do fim do período. Cancelar: Definições do iPhone, o teu nome, Subscrições. O pagamento é debitado na tua conta Apple.
• Termos de utilização: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Política de privacidade: https://nielspiter.github.io/Neue-App/fundwert/privacy.html

## Nederlands (nl)

**Name (24):** Estimaro: Antiek & Kunst

**Untertitel (25):** Rommelmarkt en erfstukken

**Werbetext (154):** Maak een foto, zie een waardebereik met redenen, vergelijk verkochte stukken. Op de rommelmarkt een eerlijk oordeel. Geen account, 3 inschattingen gratis.

**Stichwörter (99):** porselein,zilver,collectie,keurmerk,schilderij,meubel,veiling,vintage,taxeren,waarde,klok,herkennen

**Beschreibung (3976 von 4000):**

Estimaro helpt je te ontdekken wat een oud stuk kan zijn en wat het ongeveer waard is: porselein, zilver, schilderijen, klokken, glas, meubels en meer.

ZO WERKT HET
• Maak tot vier foto's: het hele stuk, het merk, de signatuur, een detail. De app zegt je welke foto nog ontbreekt.
• Estimaro noemt soort, tijd, herkomst en materiaal en laat zien waarop het is gebaseerd.
• De waarde staat als globale bandbreedte tussen open haken, nooit als één getal, met redenen. Apart zie je wat handelaren vragen. Is een stuk niet zeker bepaald, dan toont Estimaro bewust geen waarde.
• Onder elke inschatting vraagt de app: "Past de bandbreedte bij wat je over het stuk weet?" Je antwoord blijft op je iPhone.
• Bekijk met één tik verkochte stukken of zoek vergelijkbare afbeeldingen. Vind je een echte verkoopprijs, vul die in: hij vervangt dan de schatting.

VRAGEN OVER EEN STUK
In het tabblad "Vragen" stel je vragen over je eigen stukken: verzorging, verkoop, merk, namaak, geschiedenis. Het antwoord gaat uit van je foto's en je gegevens.

OP DE ROMMELMARKT
Vul de prijs op de kraam in, maak een foto en lees het oordeel: de moeite waard, de moeite waard als het echt is, waarde onduidelijk of laat maar liggen. Met een voorstel om af te dingen. De kraamprijs rekent je iPhone zelf uit; hij wordt niet verstuurd.

ORIGINEEL OF NAMAAK
Estimaro toont aanwijzingen voor namaak en een checklist om af te vinken, met je eigen bewijsfoto's. De app geeft geen garantie op echtheid.

JE COLLECTIE
• Totale waarde als bandbreedte; stukken met onduidelijke waarde tellen niet mee.
• Planken per plek of thema, zoeken op stuk, materiaal en notitie.
• Rapport per stuk en voor de hele collectie als pdf, de volledige lijst als tabel (CSV).
• Kant-en-klare aanvraag voor een veilinghuis of advertentietekst, om te kopiëren of te delen.
• Meubels met een eigen berekening: laten zoals het is, opknappen of laten restaureren.
• Acht gidsen zonder internet, van goede foto's tot verkopen.
• Nalatenschap verdelen: wensen, voorstel met eerlijke verrekening, lijst om te delen.

WANNEER JE BETER EEN EXPERT VRAAGT
Bij hoge waarden, belangrijke makers of onzekere echtheid zegt Estimaro dat en helpt het met een map voor een taxateur of veilinghuis. De app vervangt geen taxatie.

HANDIG OM TE WETEN
• Geen account. Estimaro bewaart je collectie, bewijsfoto's, notities en ingevulde waarden alleen op deze iPhone. Je kunt ze als bestand back-uppen.
• Vóór de eerste analyse laat de app zien wat naar wie gaat: de foto's en bepaalde gegevens (taal, land, je antwoorden uit de vragenlijst, optionele tekst, bij vragen je vraag) gaan via onze doorgeefdienst naar OpenAI; wij bewaren ze niet en gebruiken ze niet voor training, de AI-dienst kan verzoeken kort bewaren. Ga je niet akkoord, dan wordt er niets verstuurd.
• Los daarvan: alleen als je "Verkochte stukken bekijken" of "Naar vergelijkbare afbeeldingen zoeken" aantikt, gaat een zoekterm naar eBay of Google. Geen foto.
• De inschatting wordt gemaakt door een AI. Die kan zich vergissen.
• Estimaro is onafhankelijk en niet verbonden met eBay, Google of een veilinghuis.

PREMIUM
• Zonder abonnement: 3 inschattingen gratis, zonder proefperiode en zonder einddatum. Collectie, checklist, gidsen en back-up blijven altijd gratis.
• Met abonnement tot 10 inschattingen per dag en 100 per maand, vragen over een stuk inbegrepen. Alleen geslaagde analyses tellen mee.
• Twee prijzen: jaarlijks (met 7 dagen gratis proberen voor nieuwe abonnees) of maandelijks. Geen weekabonnement. De app toont de prijs voor jouw land en de dag van de eerste afschrijving voordat je koopt.
• Het abonnement wordt automatisch verlengd, tenzij je het minstens 24 uur voor het einde van de periode opzegt. Opzeggen: iPhone-instellingen, je naam, Abonnementen. De betaling loopt via je Apple-account.
• Gebruiksvoorwaarden: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacybeleid: https://nielspiter.github.io/Neue-App/fundwert/privacy.html

## Polski (pl)

**Name (25):** Estimaro: Antyki i Sztuka

**Untertitel (19):** Pchli targ i spadki

**Werbetext (135):** Zrób zdjęcie, zobacz przedział wartości z uzasadnieniem, porównaj sprzedane. Na pchlim targu szczera ocena. Bez konta, 3 wyceny gratis.

**Stichwörter (99):** porcelana,srebro,kolekcja,punca,obraz,meble,aukcja,vintage,wycena,wartość,zegar,rozpoznawanie,szkło

**Beschreibung (3978 von 4000):**

Estimaro pomaga ocenić, czym może być stary przedmiot i ile mniej więcej jest wart: porcelana, srebro, obrazy, zegary, szkło, meble i nie tylko.

JAK TO DZIAŁA
• Zrób do czterech zdjęć: cały przedmiot, znak, sygnaturę, szczegół. Aplikacja podpowie ci, którego zdjęcia jeszcze brakuje.
• Estimaro podaje rodzaj, czas powstania, pochodzenie i materiał oraz pokazuje, na czym się opiera.
• Wartość pojawia się jako przybliżony przedział w otwartym nawiasie, nigdy jako jedna liczba, z uzasadnieniem. Osobno widzisz, ile żądają handlarze. Jeśli przedmiot nie jest pewnie rozpoznany, Estimaro celowo nie pokazuje wartości.
• Pod każdą wyceną aplikacja pyta: „Czy przedział pasuje do tego, co wiesz o przedmiocie?”. Twoja odpowiedź zostaje na twoim iPhonie.
• Jednym dotknięciem zobaczysz sprzedane egzemplarze albo wyszukasz podobne obrazy. Jeśli znajdziesz prawdziwą cenę sprzedaży, wpisz ją: zastąpi wycenę.

PYTANIA O PRZEDMIOT
W zakładce „Pytania” pytasz o własne przedmioty: pielęgnacja, sprzedaż, znak, podróbki, historia. Odpowiedź opiera się na twoich zdjęciach i danych.

NA PCHLIM TARGU
Wpisz cenę ze stoiska, zrób zdjęcie i przeczytaj werdykt: opłaca się, opłaca się, jeśli prawdziwy, wartość niejasna albo lepiej zostawić. Z propozycją do targowania. Cenę ze stoiska przelicza iPhone, nie jest wysyłana.

ORYGINAŁ CZY PODRÓBKA
Estimaro pokazuje wskazówki dotyczące podróbek i listę kontrolną do odhaczania, z twoimi własnymi zdjęciami dowodowymi. Aplikacja nie gwarantuje autentyczności.

TWOJA KOLEKCJA
• Wartość łączna jako przedział; przedmioty o niejasnej wartości nie są wliczane.
• Półki według miejsca lub tematu, wyszukiwanie po przedmiocie, materiale i notatce.
• Raport dla przedmiotu i całej kolekcji jako PDF, pełna lista jako tabela (CSV).
• Gotowe zapytanie do domu aukcyjnego albo tekst ogłoszenia, do skopiowania lub udostępnienia.
• Meble z osobnym rachunkiem: zostawić, odświeżyć albo odnowić.
• Osiem poradników bez internetu, od dobrych zdjęć po sprzedaż.
• Podział spadku: osoby i życzenia, propozycja, wyrównanie, lista do wysłania.

KIEDY LEPIEJ ZAPYTAĆ EKSPERTA
Przy wysokich wartościach, ważnych wytwórcach lub niepewnej autentyczności Estimaro ci to powie i pomoże teczką dla rzeczoznawcy lub domu aukcyjnego. Aplikacja nie zastępuje ekspertyzy.

WARTO WIEDZIEĆ
• Bez konta. Estimaro zapisuje kolekcję, zdjęcia dowodowe, notatki i wpisane wartości tylko na tym iPhonie. Możesz zrobić kopię zapasową w pliku.
• Przed pierwszą analizą aplikacja pokazuje, co trafia do kogo: zdjęcia i niektóre dane (język, kraj, twoje odpowiedzi z kwestionariusza, opcjonalny wpisany tekst, przy pytaniach twoje pytanie) trafiają przez nasz pośrednik do OpenAI; nie zapisujemy ich i nie używamy do trenowania, usługa AI może krótko przechowywać zapytania. Jeśli się nie zgodzisz, nic nie jest wysyłane.
• Osobno: tylko gdy dotkniesz „Zobacz sprzedane egzemplarze” albo „Szukaj podobnych obrazów”, hasło wyszukiwania trafia do eBay lub Google. Bez zdjęcia.
• Wyceny dokonuje AI. Może się mylić.
• Estimaro jest niezależna i nie jest powiązana z eBay, Google ani żadnym domem aukcyjnym.

PREMIUM
• Bez subskrypcji: 3 wyceny gratis, bez okresu próbnego i bez terminu ważności. Kolekcja, lista kontrolna, poradniki i kopia zapasowa zawsze pozostają bezpłatne.
• Z subskrypcją do 10 wycen dziennie i 100 miesięcznie, pytania o przedmiot wliczone. Liczą się tylko udane analizy.
• Dwie ceny: roczna (z 7 dniami za darmo dla nowych subskrybentów) lub miesięczna. Bez planu tygodniowego. Cenę w twoim kraju i dzień pierwszego obciążenia zobaczysz w aplikacji przed zakupem.
• Subskrypcja odnawia się automatycznie, jeśli nie anulujesz jej co najmniej 24 godziny przed końcem okresu. Anulowanie: Ustawienia iPhone’a, twoje imię i nazwisko, Subskrypcje. Płatność jest pobierana z twojego konta Apple.
• Warunki użytkowania: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Polityka prywatności: https://nielspiter.github.io/Neue-App/fundwert/privacy.html

## Bildschirmfotos je Sprache: Plan (Konto 1, 16.12.2026)

- Technik: `scripts/screenshots.sh` startet immer mit `-AppleLanguages (de)`; die App-Texte lassen sich je Bild über das eigene Startargument
  `-fundwert.language <fr|es|…>` umschalten (UserDefaults-Argument, `FundLanguage`). Kern-Seiten (Bezahlseite, Zustimmung) bleiben dabei deutsch → für den
  Store nur App-eigene Bildschirme nehmen (Start, Ergebnis, Sammlung, Fragen, Profil-Karte ist Kern → weglassen).
- Hürde: Die Beispieldaten (`Resources/DemoFind.json`, `DemoPiece.json`, Sammlungs-Demo) sind deutsch. Ein französisches Store-Bild mit deutschem
  Ergebnistext geht nicht. Nötig: Beispieldaten je Sprache (z. B. `DemoFind.<lang>.json`), Auswahl nach `FundLanguage.effective`.
- Lauf erst, wenn die Mac-Warteschlange frei ist (Stau-Regel), dann eine Zeile je Sprache in `screenshots.txt` und Commit mit `[fotos:…]`.
