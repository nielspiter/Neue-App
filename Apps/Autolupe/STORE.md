# Rondaro (intern Autolupe): Store-Paket (Entwurf, Stand 24.12.2026)

Inhalt: Regeln, Store-Text in acht Sprachen (Deutsch, English, Français, Español, Italiano, Português, Nederlands, Polski),
Abo-Angaben (Vorschlag), App-Datenschutz (Vorschlag), Store-Bilder, Hinweise für die Apple-Prüfung, offene Punkte.
**Nichts hiervon ist eingereicht.** Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.

Grundlage: `APP.md`, `SOLL.md`, `marke/einigung-name.md`, `Sources/Recipe.swift`, `Sources/Model/Garage.swift`,
`Sources/Model/Vin.swift`, `Resources/*.lproj/Localizable.strings`, `Resources/PrivacyInfo.xcprivacy`.

Regeln für diesen Text:
- **Kein Gutachten, keine Garantie:** Der Prüfbericht ist eine Einschätzung aus Fotos. Jede Sprache sagt klar, dass er keine Prüfung
  durch eine Werkstatt oder einen Sachverständigen ersetzt (DE wörtlich: „ersetzt keine Prüfung durch eine Werkstatt oder einen
  Sachverständigen“). Nie „Gutachten“, „zertifiziert“, „garantiert unfallfrei“ o. ä. als Zusage.
- KI-Ergebnisse sind **Schätzungen**: Sicherheitsstufe, Begründung, „geschätzte“ Verhandlungsspanne. Keine Preis- oder Wertzusage.
- Datenschutz nie pauschal („alles bleibt auf dem iPhone“): Autos und Berichte werden nur auf dem iPhone gespeichert.
  Zur Auswertung gehen die Fotos der Stationen (dazu, falls eingetragen, Modell, Erstzulassung, Kilometerstand und Verkäufertyp)
  über einen Vermittlungsserver an einen KI-Dienst. Wir speichern sie nicht; der Dienst kann Anfragen kurz vorhalten. Kein Konto.
- Keine Konkurrenten- oder Markennamen (Richtlinie 2.3.7), **keine Automarken in Stichwörtern**, keine festen Euro-Beträge im
  Store-Text, kein „unbegrenzt“/„unlimited“ (es gibt eine faire Tagesgrenze, `Rules.dailyAnalysisCap`).
- Gratis und Testzeit getrennt: Gratis ohne Ablaufdatum sind eine vollständige Besichtigung, Fahrgestellnummer entschlüsseln,
  Checklisten, Vergleich und gespeicherte Berichte. Abo monatlich oder jährlich, 3 Tage Testzeit laut Code (`trialDays: 3`).
- Anrede wie in der App (`Localizable.strings`): DE du, EN you, FR vous, ES tú, IT tu, PT você (europäisches Portugiesisch),
  NL je, PL ty.
- Begriffe wie in der App: DE Station/Befund/Sicherheitsstufe/Fahrgestellnummer, FR poste/niveau de certitude/VIN,
  ES punto/nivel de certeza/VIN, IT punto/livello di certezza/numero di telaio, PT ponto/nível de certeza/VIN,
  NL punt/zekerheid/chassisnummer, PL punkt/poziom pewności/VIN.
- Stichwörter: höchstens 100 Zeichen, Kommas ohne Leerzeichen, keine Wörter aus Name/Untertitel derselben Sprache.

Zeichenzahlen in Klammern sind maschinell nachgezählt (Name und Untertitel ≤ 30, Werbetext ≤ 170, Stichwörter ≤ 100,
Beschreibung 1500–2500, „Neu in dieser Version“ ≤ 4000). Prüfen: `python3 Apps/Autolupe/store/pruefen.py`.
Den Store-Namen legt der Inhaber in App Store Connect fest (Markenprüfung „Rondaro“ offen, siehe Offene Punkte).

## Deutsch

**Name (28):** Rondaro: Autocheck mit Fotos

**Untertitel (28):** Gebrauchtwagen selbst prüfen

**Werbetext (157):** Einmal ums Auto, 12 Stationen fotografieren, ein klarer Prüfbericht: Befunde mit Begründung, Fragen an den Verkäufer und eine Verhandlungsspanne. Ohne Konto.

**Stichwörter (100):** fin,fahrgestellnummer,vin,besichtigung,probefahrt,kaufvertrag,checkliste,unfall,rost,lack,verhandeln

**Beschreibung (2259):**

Rondaro begleitet dich bei der Besichtigung eines Gebrauchtwagens: Du gehst einmal ums Auto, fotografierst zwölf Stationen und bekommst einen sachlichen Prüfbericht – bevor du kaufst.

SO GEHT'S
• Auto anlegen, auf Wunsch mit Modell, Erstzulassung und Kilometerstand aus dem Inserat.
• Zwölf Stationen nacheinander fotografieren: Front, Kotflügel, Seiten, Heck, Motorraum, Innenraum und Tacho, Reifen und Bremsen, Kofferraum – je bis zu 4 Fotos.
• Die KI wertet jede Station aus, der Bericht wächst mit.

DER PRÜFBERICHT
• Befunde mit Sicherheitsstufe und Begründung: Du siehst, was auffällt, warum und wie sicher die Einschätzung ist.
• Passende Fragen an den Verkäufer.
• Verhandlungsliste mit geschätzter Spanne.
• Als PDF teilen, zum Beispiel mit deiner Werkstatt.

FAHRGESTELLNUMMER
• Mit der Kamera scannen oder eintippen.
• Offline entschlüsselt: Hersteller, Modelljahr, Werk und Prüfziffer.
• Abgleich mit den Angaben im Inserat – Abweichungen fallen sofort auf.

VERGLEICHEN UND CHECKLISTEN
• Bis zu 3 Autos nebeneinander vergleichen.
• Checklisten für Probefahrt, Unterlagen, Kaufvertrag und Fragen an den Verkäufer.

WICHTIG
Der Prüfbericht ist eine Einschätzung aus Fotos, kein Gutachten und keine Garantie. Er ersetzt keine Prüfung durch eine Werkstatt oder einen Sachverständigen. Verborgene Schäden sieht nur eine Werkstatt auf der Hebebühne. Alle KI-Ergebnisse sind Schätzungen.

DEINE DATEN
Kein Konto nötig. Autos und Berichte werden nur auf deinem iPhone gespeichert. Zur Auswertung gehen nur die Fotos der Stationen (und, falls eingetragen, Modell, Erstzulassung, Kilometerstand und Verkäufertyp) über einen Vermittlungsserver an einen KI-Dienst. Wir speichern sie nicht; der Dienst kann Anfragen kurz vorhalten. Sichtbare Kennzeichen oder Personen werden mit übertragen; außen und am Kofferraum kannst du sie vorher schwärzen.

GRATIS UND ABO
Immer gratis: eine vollständige Besichtigung, Fahrgestellnummer entschlüsseln, Checklisten, Vergleich und gespeicherte Berichte. Weitere Rundgänge mit Foto-Auswertung gibt es im Monats- oder Jahresabo, mit 3 Tagen Testzeit und bis zu 60 Auswertungen am Tag. Das Abo verlängert sich automatisch, wenn du es nicht mindestens 24 Stunden vor Ablauf in den Einstellungen deines Apple-Kontos kündigst.

**Neu in dieser Version (193):** Erste Version: Rundgang mit 12 Stationen, Prüfbericht mit Sicherheitsstufe und Begründung, Fahrgestellnummer offline entschlüsseln, Vergleich von bis zu 3 Autos, Checklisten und PDF zum Teilen.

## English

**Name (27):** Rondaro: Car Check by Photo

**Subtitle (27):** Inspect a used car yourself

**Promotional text (157):** Walk once around the car, photograph 12 stations and get a clear report: findings with reasons, questions for the seller and a negotiation range. No account.

**Keywords (96):** vin,decoder,pre-purchase,checklist,testdrive,vehicle,rust,dent,paint,bodywork,negotiate,mechanic

**Description (2135):**

Rondaro is at your side when you look at a used car: walk once around it, photograph twelve stations and get a factual inspection report – before you buy.

HOW IT WORKS
• Add the car, optionally with model, first registration and mileage from the listing.
• Photograph twelve stations one after the other: front, fenders, sides, rear, engine bay, interior and odometer, tyres and brakes, trunk – up to 4 photos each.
• The AI analyses each station and your report grows as you go.

THE REPORT
• Findings with confidence level and reasons: see what stands out, why, and how certain the assessment is.
• Matching questions for the seller.
• Negotiation list with an estimated range.
• Share it as a PDF, for example with your mechanic.

VIN
• Scan it with the camera or type it in.
• Decoded offline: manufacturer, model year, plant and check digit.
• Compared with the details in the listing – mismatches stand out right away.

COMPARE AND CHECKLISTS
• Compare up to 3 cars side by side.
• Checklists for the test drive, papers, purchase contract and questions for the seller.

IMPORTANT
The report is an assessment from photos – not an expert appraisal and no guarantee. It does not replace an inspection by a workshop or a qualified expert. Hidden damage can only be seen by a workshop on a lift. All AI results are estimates.

YOUR DATA
No account needed. Cars and reports are stored only on your iPhone. For the analysis, only the station photos (and, if entered, model, first registration, mileage and seller type) are sent through a relay server to an AI service. We do not store them; the service may keep requests briefly. Visible number plates or people are sent too; outside and at the boot you can black them out first.

FREE AND SUBSCRIPTION
Always free: one complete inspection, VIN decoding, checklists, comparison and saved reports. More inspections with photo analysis are available with a monthly or yearly subscription, with a 3-day free trial and up to 60 analyses a day. The subscription renews automatically unless you cancel it in your Apple account settings at least 24 hours before the end of the current period.

**What's New (158):** First release: walk-around with 12 stations, report with confidence level and reasons, offline VIN decoding, compare up to 3 cars, checklists and PDF sharing.

## Français

**Nom (28) :** Rondaro : Inspection voiture

**Sous-titre (30) :** Vérifier soi-même une occasion

**Texte promotionnel (162) :** Faites le tour de la voiture, photographiez 12 postes et obtenez un rapport clair : constats justifiés, questions au vendeur et marge de négociation. Sans compte.

**Mots-clés (100) :** vin,décodeur,essai,checklist,contrat,achat,auto,rouille,carrosserie,peinture,négocier,garage,vendeur

**Description (2421) :**

Rondaro vous accompagne lors de la visite d’une voiture d’occasion : faites une fois le tour, photographiez douze postes et obtenez un rapport d’inspection factuel – avant d’acheter.

COMMENT ÇA MARCHE
• Ajoutez la voiture, si vous le souhaitez avec le modèle, la première immatriculation et le kilométrage de l’annonce.
• Photographiez douze postes l’un après l’autre : avant, ailes, côtés, arrière, compartiment moteur, habitacle et compteur, pneus et freins, coffre – jusqu’à 4 photos chacun.
• L’IA analyse chaque poste et le rapport se construit au fur et à mesure.

LE RAPPORT
• Constats avec niveau de certitude et justification : vous voyez ce qui ressort, pourquoi, et à quel point l’estimation est sûre.
• Questions adaptées à poser au vendeur.
• Liste de négociation avec une fourchette estimée.
• Partage en PDF, par exemple avec votre garage.

VIN (NUMÉRO DE SÉRIE)
• Scannez-le avec l’appareil photo ou saisissez-le.
• Décodé hors ligne : constructeur, année modèle, usine et chiffre de contrôle.
• Comparé aux informations de l’annonce – les écarts sautent aux yeux.

COMPARER ET LISTES
• Comparez jusqu’à 3 voitures côte à côte.
• Listes pour l’essai, les papiers, le contrat de vente et les questions au vendeur.

IMPORTANT
Le rapport est une estimation à partir de photos, pas une expertise ni une garantie. Il ne remplace pas le contrôle par un garage ou un expert automobile. Seul un garage sur pont voit les dégâts cachés. Tous les résultats de l’IA sont des estimations.

VOS DONNÉES
Aucun compte nécessaire. Voitures et rapports sont enregistrés uniquement sur votre iPhone. Pour l’analyse, seules les photos des postes (et, si vous les avez saisis, modèle, première immatriculation, kilométrage et type de vendeur) passent par un serveur relais vers un service d’IA. Nous ne les conservons pas ; le service peut garder brièvement les demandes. Les plaques ou personnes visibles sont aussi envoyées ; à l’extérieur et au coffre, vous pouvez les masquer avant.

GRATUIT ET ABONNEMENT
Toujours gratuit : une inspection complète, le décodage du VIN, les listes, la comparaison et les rapports enregistrés. Pour d’autres inspections avec analyse photo : abonnement mensuel ou annuel, avec 3 jours d’essai gratuit et jusqu’à 60 analyses par jour. L’abonnement se renouvelle automatiquement, sauf résiliation dans les réglages de votre compte Apple au moins 24 heures avant la fin de la période en cours.

**Nouveautés (164) :** Première version : tour de 12 postes, rapport avec niveau de certitude et justification, VIN décodé hors ligne, comparaison de 3 voitures, listes et partage en PDF.

## Español

**Nombre (26):** Rondaro: Revisión de coche

**Subtítulo (30):** Revisa un coche usado tú mismo

**Texto promocional (163):** Da una vuelta al coche, fotografía 12 puntos y recibe un informe claro: hallazgos con su motivo, preguntas para el vendedor y un margen de negociación. Sin cuenta.

**Palabras clave (100):** vin,bastidor,segunda,mano,ocasión,prueba,checklist,contrato,compraventa,óxido,chapa,pintura,negociar

**Descripción (2315):**

Rondaro te acompaña cuando vas a ver un coche de segunda mano: das una vuelta alrededor, fotografías doce puntos y recibes un informe objetivo – antes de comprar.

ASÍ FUNCIONA
• Añade el coche, si quieres con modelo, primera matriculación y kilometraje del anuncio.
• Fotografía doce puntos uno tras otro: frontal, aletas, laterales, trasera, motor, interior y cuentakilómetros, neumáticos y frenos, maletero – hasta 4 fotos cada uno.
• La IA analiza cada punto y el informe crece contigo.

EL INFORME
• Hallazgos con nivel de certeza y motivo: ves qué llama la atención, por qué y lo segura que es la valoración.
• Preguntas para el vendedor que encajan con los hallazgos.
• Lista de negociación con un margen estimado.
• Compártelo en PDF, por ejemplo con tu taller.

VIN (NÚMERO DE BASTIDOR)
• Escanéalo con la cámara o escríbelo.
• Descifrado sin conexión: fabricante, año del modelo, planta y dígito de control.
• Comparado con los datos del anuncio – las diferencias saltan a la vista.

COMPARAR Y LISTAS
• Compara hasta 3 coches lado a lado.
• Listas para la prueba de conducción, los papeles, el contrato de compraventa y las preguntas al vendedor.

IMPORTANTE
El informe es una valoración a partir de fotos, no es un peritaje ni una garantía. No sustituye la revisión de un taller o de un perito. Los daños ocultos solo los ve un taller con elevador. Todos los resultados de la IA son estimaciones.

TUS DATOS
No necesitas cuenta. Los coches y los informes se guardan solo en tu iPhone. Para el análisis solo se envían las fotos de los puntos (y, si los has introducido, modelo, primera matriculación, kilometraje y tipo de vendedor) a través de un servidor intermediario a un servicio de IA. Nosotros no las guardamos; el servicio puede conservar las solicitudes por poco tiempo. Las matrículas o personas visibles también se envían; en el exterior y el maletero puedes taparlas antes.

GRATIS Y SUSCRIPCIÓN
Siempre gratis: una inspección completa, el VIN, las listas, la comparación y los informes guardados. Para más inspecciones con análisis de fotos hay una suscripción mensual o anual, con 3 días de prueba gratis y hasta 60 análisis al día. La suscripción se renueva automáticamente, salvo que la canceles en los ajustes de tu cuenta de Apple al menos 24 horas antes del final del periodo en curso.

**Novedades (159):** Primera versión: vuelta de 12 puntos, informe con nivel de certeza y motivo, VIN descifrado sin conexión, comparar hasta 3 coches, listas y PDF para compartir.

## Italiano

**Nome (23):** Rondaro: Controllo auto

**Sottotitolo (29):** Controlla da te un'auto usata

**Testo promozionale (159):** Fai un giro intorno all'auto, fotografa 12 punti e ricevi un rapporto chiaro: rilievi motivati, domande al venditore e un margine di trattativa. Senza account.

**Parole chiave (99):** telaio,vin,decodifica,ispezione,prova,checklist,contratto,compravendita,ruggine,carrozzeria,vernice

**Descrizione (2299):**

Rondaro ti accompagna quando vai a vedere un'auto usata: fai un giro intorno, fotografi dodici punti e ricevi un rapporto concreto – prima di comprare.

COME FUNZIONA
• Aggiungi l'auto, se vuoi con modello, prima immatricolazione e chilometraggio dell'annuncio.
• Fotografa dodici punti uno dopo l'altro: frontale, parafanghi, fiancate, retro, vano motore, interni e contachilometri, pneumatici e freni, bagagliaio – fino a 4 foto ciascuno.
• L'IA analizza ogni punto e il rapporto cresce con te.

IL RAPPORTO
• Rilievi con livello di certezza e motivazione: vedi cosa salta all'occhio, perché e quanto è sicura la valutazione.
• Domande adatte da fare al venditore.
• Lista per la trattativa con un margine stimato.
• Condividilo in PDF, per esempio con la tua officina.

NUMERO DI TELAIO (VIN)
• Scansionalo con la fotocamera o digitalo.
• Decodificato offline: costruttore, anno modello, stabilimento e cifra di controllo.
• Confrontato con i dati dell'annuncio – le differenze si notano subito.

CONFRONTO E CHECKLIST
• Confronta fino a 3 auto una accanto all'altra.
• Checklist per la prova su strada, i documenti, il contratto di compravendita e le domande al venditore.

IMPORTANTE
Il rapporto è una valutazione da foto, non è una perizia né una garanzia. Non sostituisce il controllo di un'officina o di un perito. I danni nascosti li vede solo un'officina sul ponte. Tutti i risultati dell'IA sono stime.

I TUOI DATI
Nessun account necessario. Auto e rapporti vengono salvati solo sul tuo iPhone. Per l'analisi vengono inviate solo le foto dei punti (e, se inseriti, modello, prima immatricolazione, chilometraggio e tipo di venditore) tramite un server intermedio a un servizio di IA. Noi non le salviamo; il servizio può conservare le richieste per breve tempo. Targhe o persone visibili vengono inviate anch'esse; all'esterno e al bagagliaio puoi oscurarle prima.

GRATIS E ABBONAMENTO
Sempre gratis: un'ispezione completa, il numero di telaio, le checklist, il confronto e i rapporti salvati. Per altre ispezioni con analisi delle foto c'è l'abbonamento mensile o annuale, con 3 giorni di prova gratuita e fino a 60 analisi al giorno. L'abbonamento si rinnova automaticamente, salvo disdetta nelle impostazioni del tuo account Apple almeno 24 ore prima della fine del periodo in corso.

**Novità (177):** Prima versione: giro di 12 punti, rapporto con livello di certezza e motivazione, numero di telaio decodificato offline, confronto fino a 3 auto, checklist e PDF da condividere.

## Português

**Nome (26):** Rondaro: Inspeção de carro

**Subtítulo (24):** Verifique um carro usado

**Texto promocional (159):** Dê uma volta ao carro, fotografe 12 pontos e receba um relatório claro: constatações justificadas, perguntas ao vendedor e uma margem de negociação. Sem conta.

**Palavras-chave (94):** vin,chassi,descodificar,segunda,mão,checklist,contrato,ferrugem,chapa,pintura,negociar,oficina

**Descrição (2234):**

O Rondaro acompanha-o quando vai ver um carro em segunda mão: dá uma volta ao carro, fotografa doze pontos e recebe um relatório de inspeção objetivo – antes de comprar.

COMO FUNCIONA
• Adicione o carro, se quiser com modelo, primeira matrícula e quilometragem do anúncio.
• Fotografe doze pontos, um após o outro: frente, guarda-lamas, laterais, traseira, motor, interior e conta-quilómetros, pneus e travões, bagageira – até 4 fotos cada.
• A IA analisa cada ponto e o relatório vai crescendo.

O RELATÓRIO
• Constatações com nível de certeza e justificação: vê o que se destaca, porquê e quão segura é a avaliação.
• Perguntas adequadas para fazer ao vendedor.
• Lista de negociação com uma margem estimada.
• Partilhe em PDF, por exemplo com a sua oficina.

VIN (NÚMERO DE CHASSI)
• Leia-o com a câmara ou escreva-o.
• Descodificado offline: fabricante, ano do modelo, fábrica e dígito de controlo.
• Comparado com os dados do anúncio – as diferenças saltam à vista.

COMPARAR E LISTAS
• Compare até 3 carros lado a lado.
• Listas para o test drive, os documentos, o contrato de compra e venda e as perguntas ao vendedor.

IMPORTANTE
O relatório é uma avaliação a partir de fotos, não é uma peritagem nem uma garantia. Não substitui a verificação por uma oficina ou um perito. Danos ocultos só uma oficina com elevador vê. Todos os resultados da IA são estimativas.

OS SEUS DADOS
Não é preciso conta. Carros e relatórios ficam guardados apenas no seu iPhone. Para a análise, só as fotos dos pontos (e, se os indicou, modelo, primeira matrícula, quilometragem e tipo de vendedor) são enviadas através de um servidor intermediário para um serviço de IA. Nós não as guardamos; o serviço pode conservar os pedidos por pouco tempo. Matrículas ou pessoas visíveis também são enviadas; no exterior e na bagageira pode tapá-las antes.

GRÁTIS E SUBSCRIÇÃO
Sempre grátis: uma inspeção completa, o VIN, as listas, a comparação e os relatórios guardados. Para mais inspeções com análise de fotos existe a subscrição mensal ou anual, com 3 dias de avaliação gratuita e até 60 análises por dia. A subscrição renova-se automaticamente, salvo cancelamento nas definições da sua conta Apple pelo menos 24 horas antes do fim do período em curso.

**Novidades (164):** Primeira versão: volta de 12 pontos, relatório com nível de certeza e justificação, VIN descodificado offline, comparação até 3 carros, listas e PDF para partilhar.

## Nederlands

**Naam (29):** Rondaro: Autokeuring met foto

**Ondertitel (28):** Controleer zelf een occasion

**Promotietekst (169):** Loop één keer rond de auto, fotografeer 12 punten en krijg een helder rapport: bevindingen met reden, vragen aan de verkoper en een onderhandelingsmarge. Zonder account.

**Trefwoorden (100):** chassisnummer,vin,tweedehands,proefrit,checklist,koopcontract,aankoop,roest,lak,schade,onderhandelen

**Beschrijving (2216):**

Rondaro staat naast je als je een tweedehands auto gaat bekijken: loop één keer rond de auto, fotografeer twaalf punten en krijg een zakelijk keuringsrapport – voordat je koopt.

ZO WERKT HET
• Voeg de auto toe, als je wilt met model, eerste toelating en kilometerstand uit de advertentie.
• Fotografeer twaalf punten na elkaar: voorkant, spatborden, zijkanten, achterkant, motorruimte, interieur en teller, banden en remmen, kofferbak – elk tot 4 foto's.
• De AI analyseert elk punt en het rapport groeit mee.

HET RAPPORT
• Bevindingen met zekerheid en reden: je ziet wat opvalt, waarom en hoe zeker de inschatting is.
• Passende vragen aan de verkoper.
• Onderhandelingslijst met een geschatte marge.
• Deel het als pdf, bijvoorbeeld met je garage.

CHASSISNUMMER (VIN)
• Scan het met de camera of typ het in.
• Offline ontcijferd: fabrikant, modeljaar, fabriek en controlecijfer.
• Vergeleken met de gegevens in de advertentie – verschillen vallen meteen op.

VERGELIJKEN EN CHECKLISTS
• Vergelijk tot 3 auto's naast elkaar.
• Checklists voor de proefrit, de papieren, het koopcontract en vragen aan de verkoper.

BELANGRIJK
Het rapport is een inschatting uit foto's, geen expertise en geen garantie. Het vervangt geen controle door een garage of een erkend expert. Verborgen schade ziet alleen een garage op de brug. Alle AI-resultaten zijn schattingen.

JOUW GEGEVENS
Geen account nodig. Auto's en rapporten worden alleen op je iPhone opgeslagen. Voor de analyse gaan alleen de foto's van de punten (en, als je ze hebt ingevuld, model, eerste toelating, kilometerstand en type verkoper) via een tussenserver naar een AI-dienst. Wij bewaren ze niet; de dienst kan aanvragen kort bewaren. Zichtbare kentekens of personen worden meegestuurd; buiten en bij de kofferbak kun je ze vooraf afdekken.

GRATIS EN ABONNEMENT
Altijd gratis: één volledige keuring, chassisnummer ontcijferen, checklists, vergelijken en opgeslagen rapporten. Voor meer keuringen met foto-analyse is er een maand- of jaarabonnement, met 3 dagen gratis proberen en tot 60 analyses per dag. Het abonnement wordt automatisch verlengd, tenzij je het ten minste 24 uur voor het einde van de periode opzegt in de instellingen van je Apple-account.

**Nieuw in deze versie (160):** Eerste versie: ronde langs 12 punten, rapport met zekerheid en reden, chassisnummer offline ontcijferd, tot 3 auto's vergelijken, checklists en pdf om te delen.

## Polski

**Nazwa (22):** Rondaro: Kontrola auta

**Podtytuł (24):** Sam sprawdź używane auto

**Tekst promocyjny (145):** Obejdź auto dookoła, sfotografuj 12 punktów i otrzymaj jasny raport: uwagi z uzasadnieniem, pytania do sprzedawcy i zakres negocjacji. Bez konta.

**Słowa kluczowe (99):** vin,dekoder,samochód,oględziny,jazda,próbna,checklista,umowa,kupna,rdza,lakier,blacharka,negocjacje

**Opis (2132):**

Rondaro towarzyszy ci przy oglądaniu używanego samochodu: obchodzisz auto dookoła, fotografujesz dwanaście punktów i dostajesz rzeczowy raport z oględzin – zanim kupisz.

JAK TO DZIAŁA
• Dodaj auto, jeśli chcesz z modelem, datą pierwszej rejestracji i przebiegiem z ogłoszenia.
• Sfotografuj po kolei dwanaście punktów: przód, błotniki, boki, tył, komora silnika, wnętrze i licznik, opony i hamulce, bagażnik – do 4 zdjęć każdy.
• AI analizuje każdy punkt, a raport rośnie z każdym krokiem.

RAPORT
• Uwagi z poziomem pewności i uzasadnieniem: widzisz, co się wyróżnia, dlaczego i na ile pewna jest ocena.
• Dopasowane pytania do sprzedawcy.
• Lista do negocjacji z szacowanym zakresem.
• Udostępnij jako PDF, na przykład swojemu warsztatowi.

VIN (NUMER NADWOZIA)
• Zeskanuj go aparatem albo wpisz.
• Odczytany offline: producent, rok modelowy, fabryka i cyfra kontrolna.
• Porównany z danymi z ogłoszenia – rozbieżności widać od razu.

PORÓWNANIE I LISTY
• Porównaj do 3 aut obok siebie.
• Listy kontrolne na jazdę próbną, dokumenty, umowę kupna i pytania do sprzedawcy.

WAŻNE
Raport to ocena na podstawie zdjęć, a nie ekspertyza ani gwarancja. Nie zastępuje kontroli w warsztacie ani przez rzeczoznawcę. Ukryte uszkodzenia zobaczy tylko warsztat na podnośniku. Wszystkie wyniki AI są szacunkami.

TWOJE DANE
Konto nie jest potrzebne. Auta i raporty są zapisywane tylko na twoim iPhonie. Do analizy trafiają wyłącznie zdjęcia punktów (oraz, jeśli je wpiszesz, model, data pierwszej rejestracji, przebieg i typ sprzedawcy) przez serwer pośredniczący do usługi AI. My ich nie przechowujemy; usługa może krótko przechowywać zapytania. Widoczne tablice lub osoby też są wysyłane; na zewnątrz i przy bagażniku możesz je wcześniej zasłonić.

ZA DARMO I SUBSKRYPCJA
Zawsze za darmo: jedne pełne oględziny, odczyt VIN, listy kontrolne, porównanie i zapisane raporty. Kolejne oględziny z analizą zdjęć w subskrypcji miesięcznej lub rocznej, z 3-dniowym bezpłatnym okresem próbnym i do 60 analiz dziennie. Subskrypcja odnawia się automatycznie, jeśli nie anulujesz jej co najmniej 24 godziny przed końcem okresu w ustawieniach konta Apple.

**Co nowego (160):** Pierwsza wersja: obchód 12 punktów, raport z poziomem pewności i uzasadnieniem, odczyt VIN offline, porównanie do 3 aut, listy kontrolne i PDF do udostępnienia.

## Abo-Angaben (Vorschlag, Inhaber entscheidet in App Store Connect)
- Gruppe „Rondaro Premium“ (Anzeigename in allen Sprachen gleich):
  `autolupe.premium.monthly` (Vorschlag 6,99 €), `autolupe.premium.yearly` (Vorschlag 24,99 €), je 3 Tage Testzeit
  (Einführungsangebot „kostenlos“, 3 Tage; `trialDays: 3` in `Sources/Recipe.swift`). Kein Wochenabo.
- Gratis ohne Abo und ohne Ablaufdatum: eine vollständige Besichtigung (12 Stationen, je Station bis zu 2 Auswertungen),
  Fahrgestellnummer entschlüsseln, Checklisten, Vergleich, gespeicherte Berichte und PDF.
- Mit Abo: weitere Rundgänge mit Foto-Auswertung; faire Grenze 60 Auswertungen am Tag (`Rules.dailyAnalysisCap`),
  deshalb nirgends „unbegrenzt“.
- Beschreibung der Abo-Stufe (DE): „Weitere Rundgänge mit Foto-Auswertung für jedes Auto, das du dir ansiehst.“
  (EN): „More walk-arounds with photo analysis for every car you look at.“
- Begründung Preis (aus `SOLL.md` 7): Käufer sehen sich meist 3–6 Autos in wenigen Wochen an; ein Monat reicht oft.

## App-Datenschutz (Vorschlag für „App Privacy“ in App Store Connect)
Passt zu `Resources/PrivacyInfo.xcprivacy` (dort Fotos und Geräte-ID, nicht verknüpft, kein Tracking).
- **Tracking:** Nein. Keine Werbung, keine Analyse-Werkzeuge, keine Weitergabe an Datenhändler.
- **Erhobene Daten:** Ja, nur:
  - *Fotos oder Videos* – Zweck: **App-Funktionalität** (Auswertung der Stationsfotos durch den KI-Dienst).
    **Nicht mit der Identität verknüpft.** **Nicht für Tracking.** Werden vom Vermittlungsserver (`proxy/`) nur durchgereicht
    und dort nicht gespeichert; der KI-Dienst kann Anfragen kurz vorhalten (Missbrauchserkennung).
  - *Geräte-ID* – Zweck: **App-Funktionalität** (zufällige Kennung, begrenzt die Anfragen pro Minute gegen Missbrauch).
    **Nicht mit der Identität verknüpft.** **Nicht für Tracking.** Wird nicht gespeichert.
- **Kennzeichen und Personen:** Sind sie auf einem Foto zu sehen, werden sie mit dem Foto übertragen. Die App bietet an den
  Außenstationen und am Kofferraum das Schwärzen vor dem Senden an; die KI-Anweisung verbietet die Auswertung.
- **Nicht erhoben:** Kontaktdaten, Standort, Kaufhistorie, Nutzungsdaten, Diagnose. Kein Konto.
  Autos, Berichte, Checklisten und die Fahrgestellnummer bleiben auf dem Gerät (die Fahrgestellnummer wird offline
  entschlüsselt und nicht gesendet).
- Prüffrage (siehe Offene Punkte 3): Mit den Fotos gehen, falls eingetragen, Modell, Erstzulassungsjahr, Kilometerstand und
  Verkäufertyp mit (`scanConfig` → `context`). Vorschlag: zusätzlich *Andere Nutzerinhalte* – App-Funktionalität, nicht
  verknüpft, kein Tracking – angeben, damit das Datenblatt vollständig ist.

## Store-Bilder (geplant)
Aus den Bildschirmfotos der Testversion (`screenshots.txt`, CI-Lauf mit `-seedDemo YES`): 1 Garage, 2 Ergebnis einer Station,
3 Prüfbericht, 4 Fahrgestellnummer, 5 Berichte/Vergleich, 6 Checklisten, 7 Bezahlseite (nur intern, nicht als Store-Bild).
Je Bild eine kurze Zeile in der Sprache des Stores (z. B. DE „Einmal ums Auto: 12 Stationen“, „Befunde mit Begründung“,
„Fahrgestellnummer offline entschlüsselt“, „Bis zu 3 Autos vergleichen“). Keine Marken- oder Konkurrenznamen, keine Automarken
oder Kennzeichen im Bild (Demo-Auto ohne Logo).

## Hinweise für die Apple-Prüfung (Review Notes, EN zum Einfügen)
```
No account or login is needed.

How to test:
1. Open the app, answer the two short intro questions (the second can be skipped).
2. Add a car (name, optionally first registration and mileage) and start the walk-around.
   The first complete inspection is free, so the whole flow can be tested without a purchase.
3. Photograph any of the 12 stations. Any car works; a photo of a car on a screen or in a magazine
   also works for testing. An internet connection is needed for the analysis.
4. The report shows findings with a confidence level and a reason, questions for the seller and an
   estimated negotiation range. It can be shared as a PDF.
5. VIN: tap "Check VIN", scan or type any 17-character VIN (e.g. WVWZZZ1JZ3W386752). It is decoded
   offline on the device (manufacturer, model year, plant, check digit) and not sent anywhere.
6. Checklists tab: checklists for test drive, papers, purchase contract and questions for the seller.
   Reports tab: compare up to 3 cars.

The report is guidance from photos, not an expert appraisal and no guarantee. The app says so in
the report, in the PDF footer and in the store text, and recommends a workshop inspection.

Privacy: only the station photos (plus model, first registration year, mileage and seller type if
entered) go through our relay server to an AI service for analysis. We store nothing; the service may keep requests briefly.
Number plates or people visible in a photo are sent with it; at the exterior stations the app offers to
black them out before sending, and the AI is told not to analyse them. A random device ID is sent for
rate limiting only. Cars and reports stay on the device.

Subscription (monthly / yearly, 3-day free trial) unlocks further inspections with photo analysis.
Always free: one complete inspection, VIN decoding, checklists, comparison, saved reports.
```
- Eigener Nutzen (4.3): geführter Foto-Rundgang mit 12 Stationen, Bericht mit Sicherheitsstufe und Begründung,
  Fahrgestellnummer offline mit Abgleich zum Inserat, Vergleich, Checklisten – ohne Datenkauf, ohne Konto.
- Beispiel-Fahrgestellnummer in den Review Notes enthält einen Herstellercode; das ist erlaubt (nur Prüferhinweis, kein Store-Text).

## Offene Punkte
1. **Markenprüfung „Rondaro“** vor dem Einreichen: EUIPO, DPMA, USPTO, WIPO (Klassen 9 und 42), Name in App Store Connect frei?,
   Domain (`marke/einigung-name.md`, Hürde in `koordination/HUERDEN.md`). Ordner, Zielname und Bundle-Kennung bleiben intern „Autolupe“.
2. **Datenschutzerklärung – Verantwortlicher:** Wer steht als verantwortliche Stelle (Name, Anschrift, E-Mail) in der
   Datenschutzerklärung und im Impressum? Entscheidet der Inhaber. Die Seite `autolupe/privacy.html` (Link in `Recipe.swift`)
   muss auf „Rondaro“ umgeschrieben werden und den KI-Dienst samt Vermittlungsserver nennen (Website-Strang).
3. App-Datenschutz: Fahrzeugangaben (Modell, Jahr, Kilometerstand, Verkäufertyp) zusätzlich als „Andere Nutzerinhalte“
   angeben? Vorschlag ja (ehrlicher). Dann `PrivacyInfo.xcprivacy` angleichen.
4. Testzeit: Die App liest die Testzeit je Produkt aus dem App Store. Hier steht „3 Tage Testzeit“ für beide Abos – in
   App Store Connect bei Monats- **und** Jahresabo so einrichten (sonst den Abo-Absatz in allen Sprachen anpassen).
5. Preise (6,99 € / 24,99 €) sind Vorschlag; Geld entscheidet der Inhaber. Im Store-Text stehen bewusst keine Beträge.
6. Gegenlesen der Übersetzungen (FR, ES, IT, PT, NL, PL) durch ein zweites Modell (Astra oder `qa/frei_llm.py`) vor dem Einreichen.
7. Untertitel EN „Inspect a used car yourself“ und Name EN „Rondaro: Car Check by Photo“ enthalten beide „car“ – erlaubt,
   kostet aber ein Stichwort-Feld; Alternative Name EN „Rondaro: Vehicle Check“ (dann „vehicle“ aus den Stichwörtern nehmen).
