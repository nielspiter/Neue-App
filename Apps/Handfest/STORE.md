# Metriva (intern Handfest): Store-Paket (Entwurf, gegen den Code geprüft am 31.12.2026)

Inhalt: Regeln, Store-Text in acht Sprachen (Deutsch, English, Français, Español, Italiano, Português, Nederlands, Polski),
Abo-Angaben (Vorschlag), Store-Bilder, Hinweise für die Apple-Prüfung, offene Punkte. **Nichts hiervon ist eingereicht.**
Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.

Grundlage: `APP.md`, `SOLL.md`, `LEITBILD.md`, `Sources/Recipe.swift`, `Sources/Billing/*`, Testversion 1.0.0 (3).

Regeln für diesen Text:
- **Keine steuerlichen oder rechtlichen Zusagen** (Inhaber bestätigt am 23.12.2026): nie „GoBD-konform“, „erfüllt die E-Rechnungspflicht“,
  „rechtssicher“ oder „finanzamtsicher“. Gesagt wird nur, was die App erzeugt: PDF und E-Rechnung im Format XRechnung 3.0
  (CII, EN 16931), dazu eine Prüfliste, die beim Ausfüllen hilft; steuerliche Fragen klärt der Steuerberater.
- KI nur als **Vorschlag**: „Positionen aus Foto vorschlagen“: jede Zeile ist ein Vorschlag und zählt erst, wenn der Nutzer sie
  übernimmt. Keine Preis-Zusage.
- Datenschutz nie pauschal („alles bleibt auf dem iPhone“): Angebote, Rechnungen, Kunden und Firmendaten werden nur auf dem iPhone
  gespeichert. Nur bei „Aus Foto“ gehen Fotos, eine freiwillige Beschreibung und das Gewerk über den Vermittler an den KI-Dienst.
- Keine Konkurrenten- oder Markennamen (Richtlinie 2.3.7), keine festen Euro-Beträge im Store-Text, kein „unbegrenzt“.
- Gratis und Testzeit getrennt: 3 Dokumente und 3 Foto-Vorschläge gratis ohne Ablaufdatum; 7 Tage Testzeit laut Code (`trialDays: 7`).
- Die App rechnet nur in Euro und nur mit deutschen Steuersätzen (19, 7, 0 %, § 13b, § 19; `TaxRate`), die XRechnung ist für Deutschland gedacht.
  Darum steht in jeder anderen Sprache schon im ersten Absatz und im Werbetext „für Betriebe in Deutschland“.
- Sie-Form im Deutschen (wie in der App); höfliche Form in FR (vous), ES (usted), IT (Lei), PT (você), NL (u); PL unpersönlich.
- Stichwörter: höchstens 100 Zeichen, Kommas ohne Leerzeichen, keine Wörter aus Name/Untertitel derselben Sprache.

Zeichenzahlen in Klammern sind maschinell nachgezählt (Name und Untertitel ≤ 30, Werbetext ≤ 170, Beschreibung ≤ 4000, Stichwörter ≤ 100).
Den Store-Namen legt der Inhaber in App Store Connect fest (Markenprüfung offen, koordination/HUERDEN.md).

## Deutsch

**Name (27):** Metriva: Rechnung & Angebot

**Untertitel (30):** E-Rechnung für Handwerk & Büro

**Werbetext (138):** Maße eintippen, Angebot fertig. Mit einem Tipp zur Rechnung machen, als PDF und XRechnung teilen. Offene Beträge im Blick, ohne Anmeldung.

**Stichwörter (99):** xrechnung,kostenvoranschlag,handwerker,abschlag,kleinunternehmer,mahnung,pdf,aufmaß,maler,baustelle

**Beschreibung (3171):**

Maße eintippen, Angebot fertig: Metriva rechnet Fläche, Preis und Steuer aus und macht daraus Angebot, Rechnung und E-Rechnung, noch auf der Baustelle. Für Handwerk und kleine Betriebe in Deutschland.

SO GEHT'S
• „Neu“ antippen, Angebot oder Rechnung wählen. Die nächste Nummer steht schon da.
• Aufmaß für Wand, Boden oder Strecke: Maße eintippen, Türen und Fenster abziehen, und die Position steht mit Skizze im Angebot.
• Kunde wählen, Positionen eintragen oder aus Ihren Artikeln übernehmen.
• Oder: Foto der Arbeit machen und Positionen vorschlagen lassen. Jeder Vorschlag ist markiert und zählt erst, wenn Sie ihn übernehmen.
• Weiter zum Senden: Die Prüfliste zeigt, welche Angaben noch fehlen. Dann PDF und E-Rechnung per E-Mail senden oder teilen.

ANGEBOT ZUR RECHNUNG
• Angenommenes Angebot mit einem Tipp in die Rechnung umwandeln.
• Erst einen Abschlag abrechnen (10 bis 50 %), später die Schlussrechnung. Bereits gestellte Abschläge werden abgezogen.
• Der Verlauf je Auftrag zeigt Angebot, Abschläge, Rechnung und was noch offen ist.

E-RECHNUNG
• Zusätzlich zum PDF eine XRechnung 3.0 (Syntax CII, EN 16931) als XML-Datei, z. B. für Firmen und Behörden.
• Käuferreferenz (Leitweg-ID) direkt beim Senden eintragen.
• Die Prüfliste hilft beim Ausfüllen. Steuerliche Fragen klärt Ihr Steuerberater.

ÜBERBLICK
• Die Startseite zeigt groß, was noch aussteht, und jede offene Rechnung an ihrem Fälligkeitstag.
• Überfällige Rechnungen mit einem Tipp freundlich erinnern.
• Zahlungen, Teilzahlungen und Skonto erfassen.
• Für den Steuerberater: die Rechnungen eines Jahres als Tabelle (CSV), dazu alle PDFs und XRechnungen als ZIP-Datei. Metriva ist keine Buchhaltung.

FÜR IHREN BETRIEB
• Briefkopf mit Logo, Steuernummer oder USt-IdNr., Bankverbindung und Zahlungsziel.
• Kleinunternehmer nach § 19 UStG: Rechnungen ohne Umsatzsteuer mit Hinweis.
• MwSt. 19 %, 7 %, 0 % und § 13b je Position, Rabatt auf alles.
• Rechnungen an Privatkunden: Hinweis zur Aufbewahrung und Summe der Arbeitskosten, auf Wunsch abschaltbar.
• Fotos der Arbeit, Unterschrift des Kunden und ein Zahlcode für die Banking-App im PDF.
• Acht Sprachen: Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch.

IHRE DATEN
Angebote, Rechnungen, Kunden und Firmendaten werden nur auf Ihrem iPhone gespeichert. Keine Anmeldung nötig. Auf Wunsch sichern Sie alles in eine Datei und lesen sie wieder ein. Nur wenn Sie „Positionen aus Foto vorschlagen“ nutzen, gehen die Fotos, Ihre freiwillige Beschreibung und Ihr Gewerk (dazu Sprache und Region des iPhones) zur Auswertung an einen KI-Dienst, nie Kunden, Beträge oder Bankdaten.

ABO
3 Dokumente (Angebote oder Rechnungen) und 3 Foto-Vorschläge sind gratis, insgesamt und ohne Ablaufdatum. Danach mit Metriva Plus im Monats- oder Jahresabo; das Jahresabo beginnt mit 7 Tagen Testzeit. Das Abo verlängert sich automatisch, wenn Sie es nicht mindestens 24 Stunden vor Ablauf in den Einstellungen Ihres Apple-Kontos kündigen.

Datenschutz: https://nielspiter.github.io/Neue-App/handfest/privacy.html
Nutzungsbedingungen (Apple-Standard): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

## English

**Name (26):** Metriva: Invoices & Quotes

**Subtitle (30):** Invoice maker for trades & SMB

**Promotional text (146):** For businesses in Germany: measure, quote, invoice with one tap, share as PDF and XRechnung e-invoice. See what’s still unpaid. No sign-up needed.

**Keywords (99):** estimate,billing,contractor,handyman,builder,deposit,reminder,xrechnung,einvoice,pdf,small business

**Description (2836):**

Type in the measurements and the quote is done: Metriva works out area, price and tax and turns them into a quote or invoice, right on site. Made for tradespeople and small businesses in Germany: amounts in euros, German VAT rates (19, 7 and 0 %).

HOW IT WORKS
• Tap “New”, choose quote or invoice. The next number is already there.
• Measurements for walls, floors or lengths: enter the sizes, deduct doors and windows, and the item is in your quote, sketch included.
• Pick a customer, add line items or choose from your saved items.
• Or take a photo of the job and get suggested items. Every suggestion is marked and only counts once you accept it.
• Continue to send: a checklist shows what’s still missing. Then share the PDF by email or Messages, or save it to Files.

QUOTE TO INVOICE
• Turn an accepted quote into an invoice with one tap.
• Bill a deposit first (10 to 50 %) and the final invoice later. Deposits already billed are deducted.
• The job history shows quote, deposits, invoice and what is still open.

E-INVOICE FOR GERMANY
• In addition to the PDF, an XRechnung 3.0 XML file (CII syntax, EN 16931) for German businesses and public authorities.
• Add the buyer reference (Leitweg-ID) right before sending.
• The checklist helps you fill everything in. For tax questions, ask your tax advisor.

OVERVIEW
• The start page shows how much is still to come in and every open invoice on its due date.
• Send a friendly reminder for overdue invoices.
• Record payments, partial payments and early payment discounts.
• For your accountant: a year’s invoices as a table (CSV), plus all PDFs and XRechnung files as a ZIP. Metriva is not bookkeeping software.
• Logo, photos of the job and the customer’s signature in the PDF.
• Eight languages: English, German, French, Spanish, Italian, Portuguese, Dutch, Polish.
• Invoices to private clients in Germany: a note on keeping the invoice and the labour total, if you want them.

YOUR DATA
Quotes, invoices, customers and company details are stored only on your iPhone. No sign-up needed. You can back up everything to a file and restore it. Only when you use “Suggest items from a photo” are the photos, your optional description and your trade (plus your iPhone’s language and region) sent to an AI service, never customers, amounts or bank details.

SUBSCRIPTION
3 documents (quotes or invoices) and 3 photo suggestions are free in total, with no expiry date. After that, Metriva Plus monthly or yearly; the yearly plan starts with a 7-day free trial. The subscription renews automatically unless you cancel it in your Apple account settings at least 24 hours before the end of the current period.

Privacy policy: https://nielspiter.github.io/Neue-App/handfest/privacy.html
Terms of use (Apple standard): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

## Français

**Nom (26) :** Metriva : Factures & Devis

**Sous-titre (26) :** Facturation artisans & PME

**Texte promotionnel (149) :** Pour les entreprises en Allemagne : saisissez les mesures, le devis est prêt. Facture d’un geste, PDF et XRechnung, impayés en vue. Sans inscription.

**Mots-clés (91) :** acompte,relance,impayé,allemagne,métré,chantier,bâtiment,plombier,électricien,pdf,xrechnung

**Description (2488) :**

Saisissez les mesures, le devis est prêt : Metriva calcule surface, prix et TVA et en fait un devis ou une facture, directement sur le chantier. Conçu pour les artisans et petites entreprises en Allemagne : montants en euros, taux de TVA allemands (19, 7 et 0 %).

• Touchez « Nouveau », choisissez devis ou facture. Le prochain numéro s’affiche déjà.
• Métré pour mur, sol ou longueur : saisissez les dimensions, déduisez portes et fenêtres, et la ligne est dans le devis avec son croquis.
• Choisissez le client, ajoutez des lignes ou reprenez vos articles.
• Ou prenez une photo du travail et laissez Metriva proposer des lignes. Chaque proposition est signalée et ne compte qu’une fois acceptée.
• Transformez un devis accepté en facture d’un geste ; facturez d’abord un acompte (10 à 50 %), puis la facture de solde (les acomptes déjà facturés sont déduits).
• Avant l’envoi, une liste de contrôle indique les mentions manquantes. Pour les questions fiscales, adressez-vous à votre expert-comptable.
• Pour l’Allemagne : facture électronique XRechnung 3.0 (EN 16931) en plus du PDF.
• La page d’accueil montre ce qui reste à encaisser et chaque facture ouverte à son échéance ; relance aimable en un geste.
• Paiements, paiements partiels et escompte ; pour votre expert-comptable, les factures de l’année en tableau (CSV). Metriva n’est pas un logiciel de comptabilité.
• Logo, photos du travail et signature du client dans le PDF.
• Huit langues au choix dans l’app.

VOS DONNÉES
Devis, factures, clients et données de l’entreprise sont enregistrés uniquement sur votre iPhone. Aucune inscription requise. Vous pouvez tout sauvegarder dans un fichier et le restaurer. Les photos, votre description facultative et votre métier (ainsi que la langue et la région de l’iPhone) ne sont envoyés à un service d’IA que si vous utilisez « Proposer des lignes à partir d’une photo », jamais les clients, montants ou coordonnées bancaires.

ABONNEMENT
3 documents (devis ou factures) et 3 propositions photo sont gratuits, au total et sans date limite. Ensuite Metriva Plus au mois ou à l’année ; l’abonnement annuel commence par 7 jours d’essai. L’abonnement se renouvelle automatiquement, sauf résiliation dans les réglages de votre compte Apple au moins 24 heures avant la fin de la période en cours.

Confidentialité : https://nielspiter.github.io/Neue-App/handfest/privacy.html
Conditions d’utilisation (standard Apple) : https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

## Español

**Nombre (30):** Metriva: Factura y presupuesto

**Subtítulo (26):** Facturación para autónomos

**Texto promocional (150):** Para empresas en Alemania: introduzca las medidas y el presupuesto está listo. Factura con un toque, PDF y XRechnung, cobros a la vista. Sin registro.

**Palabras clave (87):** anticipo,recordatorio,cobro,pdf,xrechnung,obra,reformas,fontanero,electricista,alemania

**Descripción (2399):**

Introduzca las medidas y el presupuesto está listo: Metriva calcula superficie, precio e impuesto y los convierte en presupuesto o factura, directamente en la obra. Pensado para oficios y pequeñas empresas en Alemania: importes en euros, tipos de IVA alemanes (19, 7 y 0 %).

• Toque «Nuevo», elija presupuesto o factura. El siguiente número ya aparece.
• Medición de pared, suelo o longitud: introduzca las medidas, descuente puertas y ventanas, y la partida queda en el presupuesto con su croquis.
• Elija el cliente, añada partidas o elíjalas de sus artículos guardados.
• O haga una foto del trabajo y deje que Metriva sugiera partidas. Cada sugerencia está marcada y solo cuenta cuando usted la acepta.
• Convierta un presupuesto aceptado en factura con un toque; primero un anticipo (del 10 al 50 %), después la factura final (con los anticipos ya facturados descontados).
• Antes de enviar, una lista de comprobación muestra qué dato obligatorio falta. Para dudas fiscales, consulte a su gestor o asesor fiscal.
• Para Alemania: factura electrónica XRechnung 3.0 (EN 16931) además del PDF.
• La página de inicio muestra lo pendiente de cobro y cada factura abierta en su vencimiento; recordatorio amable con un toque.
• Pagos, pagos parciales y descuento por pronto pago; para su gestor, las facturas del año en una tabla (CSV). Metriva no es un programa de contabilidad.
• Logotipo, fotos del trabajo y firma del cliente en el PDF.
• Ocho idiomas a elegir en la app.

SUS DATOS
Presupuestos, facturas, clientes y datos de la empresa se guardan solo en su iPhone. No necesita registrarse. Puede guardar todo en un archivo y restaurarlo. Solo si usa «Sugerir partidas desde una foto» se envían las fotos, su descripción opcional y su oficio (además del idioma y la región del iPhone) a un servicio de IA, nunca clientes, importes ni datos bancarios.

SUSCRIPCIÓN
3 documentos (presupuestos o facturas) y 3 sugerencias por foto son gratis, en total y sin fecha límite. Después, Metriva Plus mensual o anual; el plan anual empieza con 7 días de prueba gratis. La suscripción se renueva automáticamente, salvo que la cancele en los ajustes de su cuenta de Apple al menos 24 horas antes del final del periodo en curso.

Privacidad: https://nielspiter.github.io/Neue-App/handfest/privacy.html
Condiciones de uso (estándar de Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

## Italiano

**Nome (29):** Metriva: Fatture e preventivi

**Sottotitolo (27):** Fatture per artigiani e PMI

**Testo promozionale (155):** Per imprese in Germania: inserisca le misure e il preventivo è pronto. Fattura con un tocco, PDF e XRechnung, incassi sotto controllo. Senza registrazione.

**Parole chiave (90):** acconto,sollecito,germania,pdf,xrechnung,cantiere,idraulico,elettricista,imbianchino,edile

**Descrizione (2362):**

Inserisca le misure e il preventivo è pronto: Metriva calcola superficie, prezzo e imposta e ne fa un preventivo o una fattura, direttamente in cantiere. Pensata per artigiani e piccole imprese in Germania: importi in euro, aliquote IVA tedesche (19, 7 e 0 %).

• Tocchi «Nuovo», scelga preventivo o fattura. Il prossimo numero è già pronto.
• Misure di pareti, pavimenti o lunghezze: inserisca le dimensioni, detragga porte e finestre, e la voce è nel preventivo con lo schizzo.
• Scelga il cliente, aggiunga voci o le scelga tra i Suoi articoli salvati.
• Oppure scatti una foto del lavoro e lasci che Metriva suggerisca le voci. Ogni suggerimento è segnalato e conta solo quando lo accetta.
• Trasformi un preventivo accettato in fattura con un tocco; prima un acconto (dal 10 al 50 %), poi la fattura a saldo (con gli acconti già fatturati detratti).
• Prima dell’invio, una lista di controllo mostra i dati obbligatori mancanti. Per le questioni fiscali, si rivolga al Suo commercialista.
• Per la Germania: fattura elettronica XRechnung 3.0 (EN 16931) oltre al PDF.
• La pagina iniziale mostra quanto resta da incassare e ogni fattura aperta alla sua scadenza; sollecito cortese con un tocco.
• Pagamenti, pagamenti parziali e sconto cassa; per il commercialista, le fatture dell’anno in una tabella (CSV). Metriva non è un programma di contabilità.
• Logo, foto del lavoro e firma del cliente nel PDF.
• Otto lingue a scelta nell’app.

I SUOI DATI
Preventivi, fatture, clienti e dati aziendali vengono salvati solo sul Suo iPhone. Non serve registrarsi. Può salvare tutto in un file e ripristinarlo. Solo se usa «Suggerisci voci da una foto» le foto, la Sua descrizione facoltativa e il Suo mestiere (oltre a lingua e area geografica dell’iPhone) vengono inviati a un servizio di IA, mai clienti, importi o dati bancari.

ABBONAMENTO
3 documenti (preventivi o fatture) e 3 suggerimenti da foto sono gratuiti, in totale e senza scadenza. Poi Metriva Plus mensile o annuale; l’abbonamento annuale inizia con 7 giorni di prova gratuita. L’abbonamento si rinnova automaticamente, salvo disdetta nelle impostazioni del Suo account Apple almeno 24 ore prima della fine del periodo in corso.

Privacy: https://nielspiter.github.io/Neue-App/handfest/privacy.html
Condizioni d’uso (standard Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

## Português

**Nome (29):** Metriva: Faturas e orçamentos

**Subtítulo (28):** Faturação para profissionais

**Texto promocional (154):** Para empresas na Alemanha: introduza as medidas e o orçamento está pronto. Fatura com um toque, PDF e XRechnung, valores por receber à vista. Sem registo.

**Palavras-chave (85):** obra,adiantamento,lembrete,pdf,xrechnung,canalizador,eletricista,remodelação,alemanha

**Descrição (2342):**

Introduza as medidas e o orçamento está pronto: o Metriva calcula área, preço e imposto e faz deles um orçamento ou uma fatura, diretamente na obra. Feito para profissionais e pequenas empresas na Alemanha: valores em euros, taxas de IVA alemãs (19, 7 e 0 %).

• Toque em «Novo», escolha orçamento ou fatura. O próximo número já está lá.
• Medição de parede, chão ou comprimento: introduza as medidas, desconte portas e janelas, e o item fica no orçamento com o esboço.
• Escolha o cliente, adicione itens ou escolha-os dos seus artigos guardados.
• Ou tire uma foto do trabalho e deixe o Metriva sugerir itens. Cada sugestão está assinalada e só conta depois de a aceitar.
• Transforme um orçamento aceite em fatura com um toque; primeiro um adiantamento (de 10 a 50 %), depois a fatura final (com os adiantamentos já faturados descontados).
• Antes de enviar, uma lista de verificação mostra o que falta. Para questões fiscais, consulte o seu contabilista.
• Para a Alemanha: fatura eletrónica XRechnung 3.0 (EN 16931) além do PDF.
• A página inicial mostra o que está por receber e cada fatura em aberto na data de vencimento; lembrete cordial com um toque.
• Pagamentos, pagamentos parciais e desconto de pronto pagamento; para o contabilista, as faturas do ano em tabela (CSV). O Metriva não é um programa de contabilidade.
• Logótipo, fotos do trabalho e assinatura do cliente no PDF.
• Oito idiomas à escolha na app.

OS SEUS DADOS
Orçamentos, faturas, clientes e dados da empresa ficam guardados apenas no seu iPhone. Não é preciso registo. Pode guardar tudo num ficheiro e repô-lo. Só quando usa «Sugerir itens a partir de uma foto» são enviadas as fotos, a sua descrição opcional e a sua profissão (além do idioma e da região do iPhone) a um serviço de IA, nunca clientes, valores ou dados bancários.

SUBSCRIÇÃO
3 documentos (orçamentos ou faturas) e 3 sugestões por foto são gratuitos, no total e sem data limite. Depois, Metriva Plus mensal ou anual; o plano anual começa com 7 dias de avaliação gratuita. A subscrição renova-se automaticamente, salvo cancelamento nas definições da sua conta Apple pelo menos 24 horas antes do fim do período em curso.

Privacidade: https://nielspiter.github.io/Neue-App/handfest/privacy.html
Termos de utilização (padrão Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

## Nederlands

**Naam (26):** Metriva: Factuur & Offerte

**Ondertitel (29):** Facturen voor vakmensen & mkb

**Promotietekst (149):** Voor bedrijven in Duitsland: maten intikken en de offerte is klaar. Factuur met één tik, als pdf en XRechnung. Zie wat nog openstaat. Zonder account.

**Trefwoorden (93):** factureren,duitsland,aannemer,loodgieter,elektricien,bouw,voorschot,herinnering,pdf,xrechnung

**Beschrijving (2355):**

Maten intikken en de offerte is klaar: Metriva rekent oppervlakte, prijs en btw uit en maakt er een offerte of factuur van, direct op de bouwplaats. Gemaakt voor vakmensen en kleine bedrijven in Duitsland: bedragen in euro, Duitse btw-tarieven (19, 7 en 0%).

• Tik op „Nieuw”, kies offerte of factuur. Het volgende nummer staat al klaar.
• Opmeten van wand, vloer of lengte: voer de maten in, trek deuren en ramen af, en de regel staat met schets in de offerte.
• Kies de klant, voeg regels toe of neem ze over uit uw artikelen.
• Of maak een foto van het werk en laat Metriva regels voorstellen. Elk voorstel is gemarkeerd en telt pas als u het overneemt.
• Zet een geaccepteerde offerte met één tik om in een factuur; eerst een voorschot (10 tot 50%), later de eindfactuur (eerder gefactureerde voorschotten worden afgetrokken).
• Voor het versturen toont een controlelijst welke verplichte gegevens ontbreken. Met belastingvragen kunt u terecht bij uw boekhouder.
• Voor Duitsland: e-factuur XRechnung 3.0 (EN 16931) naast de pdf.
• De startpagina toont wat nog moet binnenkomen en elke open factuur op de vervaldag; vriendelijke herinnering met één tik.
• Betalingen, deelbetalingen en betalingskorting; voor uw boekhouder de facturen van een jaar als tabel (CSV). Metriva is geen boekhoudprogramma.
• Logo, foto’s van het werk en handtekening van de klant in de pdf.
• Acht talen, in de app te kiezen.

UW GEGEVENS
Offertes, facturen, klanten en bedrijfsgegevens worden alleen op uw iPhone opgeslagen. U hoeft zich niet te registreren. U kunt alles in een bestand bewaren en terugzetten. Alleen als u „Regels voorstellen uit een foto” gebruikt, gaan de foto’s, uw optionele beschrijving en uw vak (plus de taal en regio van uw iPhone) naar een AI-dienst, nooit klanten, bedragen of bankgegevens.

ABONNEMENT
3 documenten (offertes of facturen) en 3 fotovoorstellen zijn gratis, in totaal en zonder einddatum. Daarna Metriva Plus per maand of per jaar; het jaarabonnement begint met een gratis proefperiode van 7 dagen. Het abonnement wordt automatisch verlengd, tenzij u het ten minste 24 uur voor het einde van de periode opzegt in de instellingen van uw Apple-account.

Privacy: https://nielspiter.github.io/Neue-App/handfest/privacy.html
Gebruiksvoorwaarden (standaard van Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

## Polski

**Nazwa (25):** Metriva: Faktury i oferty

**Podtytuł (28):** Faktury dla fachowców i firm

**Tekst promocyjny (139):** Dla firm w Niemczech: wpisz wymiary i oferta gotowa. Faktura jednym dotknięciem, PDF i XRechnung, należności pod kontrolą. Bez rejestracji.

**Słowa kluczowe (92):** wycena,kosztorys,zaliczka,przypomnienie,rachunek,zlecenie,pdf,xrechnung,remont,budowa,niemcy

**Opis (2219):**

Wpisz wymiary i oferta gotowa: Metriva liczy powierzchnię, cenę i podatek i robi z tego ofertę lub fakturę, prosto na budowie. Dla fachowców i małych firm w Niemczech: kwoty w euro, niemieckie stawki VAT (19, 7 i 0%).

• Dotknij „Nowy”, wybierz ofertę lub fakturę. Następny numer jest już gotowy.
• Obmiar ściany, podłogi lub długości: wpisz wymiary, odejmij drzwi i okna, a pozycja trafia do oferty razem ze szkicem.
• Wybierz klienta, dodaj pozycje albo wybierz je z zapisanych artykułów.
• Albo zrób zdjęcie pracy, a Metriva zaproponuje pozycje. Każda propozycja jest oznaczona i liczy się dopiero po zatwierdzeniu.
• Przyjętą ofertę jednym dotknięciem zamienisz w fakturę; najpierw zaliczka (od 10 do 50%), potem faktura końcowa (z odliczeniem zafakturowanych zaliczek).
• Przed wysłaniem lista kontrolna pokazuje brakujące dane. W sprawach podatkowych skonsultuj się z księgowym lub doradcą podatkowym.
• Dla Niemiec: e-faktura XRechnung 3.0 (EN 16931) oprócz PDF.
• Strona główna pokazuje, ile jest jeszcze do otrzymania, i każdą otwartą fakturę w dniu terminu; uprzejme przypomnienie jednym dotknięciem.
• Wpłaty, wpłaty częściowe i rabat za szybką płatność; dla księgowego faktury z roku jako tabela (CSV). Metriva nie jest programem księgowym.
• Logo, zdjęcia pracy i podpis klienta w PDF.
• Osiem języków do wyboru w aplikacji.

TWOJE DANE
Oferty, faktury, klienci i dane firmy są zapisywane tylko na iPhonie. Rejestracja nie jest potrzebna. Wszystko można zapisać w pliku i przywrócić. Tylko przy funkcji „Zaproponuj pozycje ze zdjęcia” zdjęcia, opcjonalny opis i branża (oraz język i region iPhone’a) trafiają do usługi AI, nigdy klienci, kwoty ani dane bankowe.

SUBSKRYPCJA
3 dokumenty (oferty lub faktury) i 3 propozycje ze zdjęcia są bezpłatne, łącznie i bez terminu ważności. Potem Metriva Plus miesięcznie lub rocznie; plan roczny zaczyna się od 7-dniowego bezpłatnego okresu próbnego. Subskrypcja odnawia się automatycznie, jeśli nie zostanie anulowana co najmniej 24 godziny przed końcem okresu w ustawieniach konta Apple.

Prywatność: https://nielspiter.github.io/Neue-App/handfest/privacy.html
Warunki korzystania (standard Apple): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

## Abo-Angaben (Vorschlag, Inhaber entscheidet in App Store Connect)
- Gruppe „Metriva Plus“: `handfest.premium.monthly` (Vorschlag 12,99 €), `handfest.premium.yearly` (Vorschlag 134,99 €, 7 Tage Testzeit).
- Gratis ohne Abo: 3 Dokumente, 3 Foto-Vorschläge.

## Store-Bilder (geplant)
Aus den Bildschirmfotos der Testversion (`screenshots.txt`, CI-Lauf mit `-seedDemo YES`): 1 Start „stehen noch aus“, 2 Rechnung schreiben,
3 Angebot → Rechnung, 4 Senden mit Prüfliste und „+ XML“, 5 Auftrag im Verlauf, 6 Foto-Vorschläge. Store-Bilder erst mit Build 21 neu aufnehmen (neue Schrift). Je Bild eine kurze Zeile in der
Sprache des Stores; keine Marken- oder Konkurrenznamen.

## Hinweise für die Apple-Prüfung
- Aufmaß ohne Foto und ohne Internet: „Neu“ › „Mit Aufmaß beginnen“, Länge und Höhe eintippen, „Ins Angebot“.
- Demo ohne Konto: die App braucht keine Anmeldung. „Aus Foto“: ein beliebiges Foto einer Handwerksarbeit aufnehmen (z. B. Wand, Wasserhahn); die KI schlägt Positionen mit Preisspanne vor, die einzeln übernommen werden. Dafür ist eine Internetverbindung nötig.
- Eigener Nutzen (4.3): Angebot → Rechnung, Abschlag/Schlussrechnung, XRechnung-Export, Foto-Vorschläge.

## Offene Punkte
1. Steuerliche/rechtliche Aussagen: bleibt bei „erzeugt Dateien nach Norm“, keine Zusage (Frage an den Inhaber).
2. Markenprüfung „Metriva“ (App Store, Domains, Marken) – Hürde in koordination/HUERDEN.md.
3. Datenschutz-/Hilfeseite `docs/handfest/`: umgeschrieben; Name, Anschrift und Support-Adresse trägt der Inhaber ein.
4. Gegenlesen der Übersetzungen durch ein zweites Modell (Astra oder qa/frei_llm.py) vor dem Einreichen.
   Erledigt 16.12.2026 (zweites Modell): Stichwörter ohne Wiederholungen aus Name/Untertitel, Längen nachgezählt.
5. „Jahresabo beginnt mit 7 Tagen Testzeit“: Die App liest die Testzeit je Produkt aus dem App Store; dass nur das Jahresabo
   eine Testzeit hat, muss in App Store Connect so eingerichtet werden (sonst Abo-Absatz in allen Sprachen anpassen).
6. In welchen Ländern soll Metriva erscheinen? Außerhalb Deutschlands (auch Österreich und Schweiz) passen Steuersätze und Pflichtangaben nicht.
   Vorschlag: zuerst nur Deutschland. Die sieben anderen Sprachen helfen dort Betrieben, die nicht auf Deutsch arbeiten.

## Datenschutz-Angaben für Apple

Kein Tracking. Zweck überall „App-Funktionalität“, nicht mit der Person verknüpft. Muss zu `Resources/PrivacyInfo.xcprivacy` passen.

- Fotos oder Videos (Fotos der Arbeit, nur bei „Aus Foto“)
- Andere Nutzerinhalte (freiwillige Beschreibung, Gewerk)
- Geräte-ID (zufällige Kennung zur Begrenzung der Anfragen)
