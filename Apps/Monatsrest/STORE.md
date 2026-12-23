# Quedo: Store-Paket (Entwurf, Stand 15.12.2026)

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.
Grundlage: `LEITBILD.md` Abschnitt 8 (Lob und Klage im Markt), `SOLL.md`, `APP.md` (Datenblatt, Abos). Längen am 15.12.2026 nachgezählt
(Name und Untertitel höchstens 30, Werbetext höchstens 170, Stichwörter höchstens 100 Zeichen).

## Regeln für diesen Text
- Kein Konkurrent wird genannt, auch nicht in Stichwörtern oder Bildern (Richtlinie 2.3.7).
- Datenschutz ehrlich (Messlatte A17), nie pauschal „alles bleibt auf dem iPhone“: Buchungen, Töpfe und Fixkosten bleiben auf dem iPhone;
  nur wenn der Nutzer „Bon fotografieren“ wählt, geht das Bon-Foto über unseren Vermittler zur KI-Auswertung und wird dort nicht gespeichert.
- Die KI liest den Bon, der Nutzer bestätigt. Kein „automatisch gebucht“, kein „100 % genau“.
- Keine Finanzberatung, keine Spar-Versprechen („spart X € im Monat“).
- Keine festen Euro-Preise in der Beschreibung, bis der Inhaber die Preise in App Store Connect bestätigt hat.
- Gratis-Grenze (10 Bon-Fotos im Monat) und faire Premium-Grenze (150 im Monat, `AppRecipe.premiumReceiptsPerMonth`) stehen im Text. Kein „unbegrenzt“ für Bons.
- Nur beschreiben, was die App wirklich kann (Stand: Prüflauf grün, am iPhone noch nicht getestet).

## Botschaften aus dem Markt (ohne Namen)
| Ärgernis im Markt | Unsere Aussage | Darf stehen, weil |
| --- | --- | --- |
| Bankverbindung bricht ab, Konten aktualisieren nicht | „Ohne Bankzugang – nichts kann abbrechen.“ | die App keine Bankanbindung hat |
| Zugriff auf alle Bankdaten nötig | „Deine Bankdaten bleiben bei deiner Bank.“ | die App sie nie anfragt |
| Bargeld nur mühsam von Hand | „Bon fotografieren, fertig.“ | Bon lesen gebaut ist (Kern `ScanFlowView`, Rezept `receipt`) |
| Grundfunktionen nur im Abo | „Eingabe von Hand, Monatsrest und 3 Töpfe bleiben gratis.“ | `APP.md` Gratis-Umfang |
| Werbung in der Gratis-Fassung | „Keine Werbung.“ | die App keine Werbung kennt |

## Deutsch
**Name (20):** Quedo: Haushaltsbuch
**Untertitel (28):** Was bleibt – ohne Bankzugang
**Werbetext (155):** Bon fotografieren oder Betrag tippen: Quedo zeigt jeden Tag, was vom Monat noch bleibt. Ohne Bankzugang, ohne Konto, ohne Werbung. 10 Bons im Monat gratis.
**Stichwörter (98):** budget,ausgaben,kassenbon,bon,fixkosten,sparen,geld,finanzen,haushalt,monat,töpfe,verträge,bargeld

**Beschreibung:**
Wie viel darf ich heute noch ausgeben? Quedo beantwortet genau diese Frage – jeden Tag, auf einen Blick.

SO FUNKTIONIERT ES
• Gehalt und Fixkosten einmal eintragen. Dein Monat beginnt, wann du willst – zum Beispiel am Gehaltstag.
• Ausgaben in Sekunden: Betrag tippen oder den Kassenbon fotografieren. Die KI liest Summe, Geschäft, Datum und Posten, du prüfst und bestätigst.
• Die große Zahl zeigt deinen Monatsrest und was pro Tag noch geht. Die Rampe darunter fällt mit jeder Ausgabe; mit dem Finger siehst du jeden vergangenen Tag.
• Kontoauszug als Datei (CSV oder CAMT.053) einlesen: gelesen wird auf dem iPhone, doppelte Umsätze erkennt Quedo.

TÖPFE UND FIXKOSTEN
• Töpfe für Lebensmittel, Freizeit oder Tanken: der Balken wird rot, wenn du schneller ausgibst als der Monat vergeht. Der Vergleich zeigt jede Kategorie gegen den Vormonat.
• Miete, Strom, Handy, Versicherungen: Fixkosten mit Rhythmus (monatlich bis jährlich) und Kündigungsfrist. Quedo erinnert 14 und 3 Tage vorher und am letzten Tag. Bereits gebuchte Fixkosten zählen nie doppelt.

DEINE DATEN
• Kein Bankzugang, kein Konto, keine Werbung.
• Buchungen, Töpfe und Fixkosten bleiben auf deinem iPhone. Nur wenn du „Bon fotografieren“ wählst, geht das Bon-Foto über unseren Vermittler zur KI-Auswertung und wird dort nicht gespeichert.
• Export als CSV und eine vollständige Sicherung zum Zurückspielen (ohne Bon-Fotos).
• App-Sperre mit Face ID und „Beträge verbergen“ für unterwegs.

GRATIS UND PREMIUM
Gratis: Eingabe von Hand ohne Grenze, Quedo, 3 Töpfe und 10 Bon-Fotos im Monat. Premium (Monats- oder Jahresabo, 7 Tage kostenlos testen): bis zu 150 Bon-Fotos im Monat, beliebig viele Töpfe. Das Abo verlängert sich automatisch, wenn du es nicht mindestens 24 Stunden vor Ablauf in den Einstellungen deines Apple-Kontos kündigst.

In 8 Sprachen: Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch.
Quedo ist keine Finanzberatung.

## English
**Name (21):** Quedo: Budget Planner
**Subtitle (27):** What's left – no bank login
**Promotional text (143):** Snap a receipt or type an amount: Quedo shows every day what's left of your month. No bank login, no account, no ads. 10 receipts a month free.
**Keywords (91):** budget,expenses,receipt,spending,bills,savings,money,finance,household,month,envelopes,cash

**Description:**
How much can I still spend today? Quedo answers exactly that – every day, at a glance.

HOW IT WORKS
• Enter your income and fixed costs once. Your month starts when you want – on payday, for example.
• Add spending in seconds: type the amount or snap the receipt. AI reads total, shop, date and items; you check and confirm.
• The big number is what's left of your month, with "per day" below it. The day line shows where you are in the month.

ENVELOPES AND BILLS
• Envelopes for groceries, fun or fuel: a fine bar shows what's left in each.
• Rent, power, phone, insurance: fixed costs with any rhythm (monthly to yearly) and notice period. Bills you have already booked never count twice.

YOUR DATA
• No bank login, no account, no ads.
• Entries, envelopes and bills stay on your iPhone. Only when you choose "Photograph receipt" is the photo sent through our relay for AI analysis, and it is not stored there.
• Export to CSV whenever you like.
• App lock with Face ID and “Hide amounts” for when you're out.

FREE AND PREMIUM
Free: unlimited manual entries, your monthly rest, 3 envelopes and 10 receipt photos a month. Premium (monthly or yearly, 7-day free trial): up to 150 receipt photos a month, unlimited envelopes. The subscription renews automatically unless cancelled at least 24 hours before the end of the period in your Apple account settings.

In 8 languages. Quedo is not financial advice.

## Français
**Name (21):** Quedo: Budget mensuel
**Subtitle (28):** Ce qu'il reste – sans banque
**Promotional text (163):** Photographiez un ticket ou tapez un montant : Quedo montre chaque jour ce qu'il reste du mois. Sans accès bancaire, sans compte, sans pub. 10 tickets/mois offerts.
**Keywords (93):** budget,dépenses,ticket,caisse,factures,épargne,argent,finances,ménage,mois,enveloppes,espèces

**Description:**
Combien puis-je encore dépenser aujourd'hui ? Quedo répond exactement à cette question – chaque jour, en un coup d'œil.

COMMENT ÇA MARCHE
• Saisissez une fois vos revenus et vos charges fixes. Votre mois commence quand vous voulez – le jour de la paie, par exemple.
• Ajoutez une dépense en quelques secondes : tapez le montant ou photographiez le ticket. L'IA lit le total, le magasin, la date et les articles ; vous vérifiez et confirmez.
• Le grand chiffre, c'est ce qu'il reste de votre mois, avec « par jour » juste en dessous. La ligne du jour montre où vous en êtes dans le mois.

ENVELOPPES ET CHARGES FIXES
• Des enveloppes pour les courses, les loisirs ou le carburant : une fine barre montre ce qu'il reste dans chacune.
• Loyer, électricité, téléphone, assurances : des charges fixes de toute périodicité (de mensuelle à annuelle), avec délai de résiliation. Une charge déjà enregistrée ne compte jamais deux fois.

VOS DONNÉES
• Pas d'accès bancaire, pas de compte, pas de publicité.
• Écritures, enveloppes et charges fixes restent sur votre iPhone. Ce n'est que si vous choisissez « Photographier le ticket » que la photo passe par notre relais pour être analysée par l'IA ; elle n'y est pas conservée.
• Export CSV quand vous voulez.
• Verrouillage par Face ID et « Masquer les montants » en déplacement.

GRATUIT ET PREMIUM
Gratuit : saisie manuelle illimitée, reste du mois, 3 enveloppes et 10 photos de tickets par mois. Premium (mensuel ou annuel, 7 jours d'essai gratuit) : jusqu'à 150 photos de tickets par mois, enveloppes illimitées. L'abonnement se renouvelle automatiquement sauf résiliation dans les réglages de votre compte Apple au moins 24 heures avant la fin de la période en cours.

En 8 langues. Quedo ne constitue pas un conseil financier.

## Español
**Name (18):** Quedo: Presupuesto
**Subtitle (27):** Lo que queda – sin tu banco
**Promotional text (161):** Fotografía un tique o escribe un importe: Quedo te muestra cada día lo que queda del mes. Sin acceso al banco, sin cuenta, sin anuncios. 10 tiques al mes gratis.
**Keywords (89):** presupuesto,gastos,tique,recibo,facturas,ahorro,dinero,finanzas,hogar,mes,sobres,efectivo

**Description:**
¿Cuánto puedo gastar todavía hoy? Quedo responde justo a eso: cada día, de un vistazo.

CÓMO FUNCIONA
• Introduce una vez tus ingresos y gastos fijos. Tu mes empieza cuando quieras, por ejemplo el día de cobro.
• Anota gastos en segundos: escribe el importe o fotografía el tique. La IA lee el total, la tienda, la fecha y los artículos; tú lo revisas y confirmas.
• La cifra grande es lo que queda de tu mes, con «por día» debajo. La línea del día muestra en qué punto del mes estás.

SOBRES Y GASTOS FIJOS
• Sobres para la compra, el ocio o la gasolina: una barra fina muestra lo que queda en cada uno.
• Alquiler, luz, móvil, seguros: gastos fijos con cualquier periodicidad (de mensual a anual) y plazo de preaviso. Los gastos fijos ya anotados nunca cuentan dos veces.

TUS DATOS
• Sin acceso al banco, sin cuenta, sin anuncios.
• Movimientos, sobres y gastos fijos se quedan en tu iPhone. Solo cuando eliges «Fotografiar tique», la foto se envía a través de nuestro servidor intermediario para que la IA la analice, y allí no se guarda.
• Exporta a CSV cuando quieras.
• Bloqueo con Face ID y «Ocultar importes» para fuera de casa.

GRATIS Y PREMIUM
Gratis: anotaciones a mano sin límite, lo que queda del mes, 3 sobres y 10 fotos de tiques al mes. Premium (mensual o anual, 7 días de prueba gratis): hasta 150 fotos de tiques al mes, sobres ilimitados. La suscripción se renueva automáticamente salvo que la canceles en los ajustes de tu cuenta de Apple al menos 24 horas antes del final del periodo en curso.

En 8 idiomas. Quedo no es asesoramiento financiero.

## Italiano
**Name (21):** Quedo: Budget mensile
**Subtitle (26):** Quanto resta – senza banca
**Promotional text (165):** Fotografa lo scontrino o digita l'importo: Quedo mostra ogni giorno quanto resta del mese. Senza banca, senza account, senza pubblicità. 10 scontrini al mese gratis.
**Keywords (87):** budget,spese,scontrino,bollette,risparmio,soldi,finanze,casa,mese,buste,contanti,uscite

**Description:**
Quanto posso ancora spendere oggi? Quedo risponde proprio a questo: ogni giorno, a colpo d'occhio.

COME FUNZIONA
• Inserisci una volta entrate e spese fisse. Il tuo mese inizia quando vuoi, per esempio il giorno dello stipendio.
• Registra una spesa in pochi secondi: digita l'importo o fotografa lo scontrino. L'IA legge totale, negozio, data e articoli; tu controlli e confermi.
• Il numero grande è quanto resta del tuo mese, con «al giorno» sotto. La linea del giorno mostra a che punto del mese sei.

BUSTE E SPESE FISSE
• Buste per la spesa, il tempo libero o il carburante: una barra sottile mostra quanto resta in ciascuna.
• Affitto, luce, telefono, assicurazioni: spese fisse con qualsiasi cadenza (da mensile ad annuale) e termine di disdetta. Le spese fisse già registrate non contano mai due volte.

I TUOI DATI
• Nessun accesso alla banca, nessun account, nessuna pubblicità.
• Movimenti, buste e spese fisse restano sul tuo iPhone. Solo se scegli «Fotografa lo scontrino» la foto passa dal nostro server intermediario per l'analisi con l'IA, e lì non viene salvata.
• Esporta in CSV quando vuoi.
• Blocco con Face ID e «Nascondi importi» quando sei fuori.

GRATIS E PREMIUM
Gratis: inserimento manuale senza limiti, quanto resta del mese, 3 buste e 10 foto di scontrini al mese. Premium (mensile o annuale, 7 giorni di prova gratuita): fino a 150 foto di scontrini al mese, buste illimitate. L'abbonamento si rinnova automaticamente se non lo disdici nelle impostazioni del tuo account Apple almeno 24 ore prima della fine del periodo in corso.

In 8 lingue. Quedo non è una consulenza finanziaria.

## Português (Portugal)
**Name (16):** Quedo: Orçamento
**Subtitle (29):** O que sobra – sem o seu banco
**Promotional text (160):** Fotografe um talão ou escreva um valor: o Quedo mostra todos os dias o que sobra do mês. Sem acesso ao banco, sem conta, sem anúncios. 10 talões por mês grátis.
**Keywords (94):** orçamento,despesas,talão,recibo,contas,poupança,dinheiro,finanças,casa,mês,envelopes,numerário

**Description:**
Quanto ainda posso gastar hoje? O Quedo responde exatamente a isso – todos os dias, num relance.

COMO FUNCIONA
• Introduza uma vez o seu rendimento e as despesas fixas. O seu mês começa quando quiser – no dia do ordenado, por exemplo.
• Registe despesas em segundos: escreva o valor ou fotografe o talão. A IA lê o total, a loja, a data e os artigos; depois é só verificar e confirmar.
• O número grande é o que sobra do seu mês, com «por dia» por baixo. A linha do dia mostra em que ponto do mês está.

ENVELOPES E DESPESAS FIXAS
• Envelopes para supermercado, lazer ou combustível: uma barra fina mostra o que sobra em cada um.
• Renda, luz, telemóvel, seguros: despesas fixas com qualquer ritmo (de mensal a anual) e prazo de aviso prévio. Despesas fixas já registadas nunca contam a dobrar.

OS SEUS DADOS
• Sem acesso ao banco, sem conta, sem anúncios.
• Movimentos, envelopes e despesas fixas ficam no seu iPhone. Só quando escolhe «Fotografar talão» é que a foto segue pelo nosso servidor intermediário para ser analisada pela IA, e não fica lá guardada.
• Exportação para CSV sempre que quiser.
• Bloqueio com Face ID e «Ocultar valores» para quando está fora.

GRÁTIS E PREMIUM
Grátis: registos manuais sem limite, o que sobra do mês, 3 envelopes e 10 fotos de talões por mês. Premium (mensal ou anual, 7 dias de avaliação gratuita): até 150 fotos de talões por mês, envelopes ilimitados. A subscrição renova-se automaticamente, a menos que seja cancelada nas definições da sua conta Apple pelo menos 24 horas antes do fim do período em curso.

Em 8 idiomas. O Quedo não é aconselhamento financeiro.

## Nederlands
**Name (21):** Quedo: Huishoudboekje
**Subtitle (28):** Wat overblijft – zonder bank
**Promotional text (159):** Fotografeer een bon of tik een bedrag in: Quedo toont elke dag wat er van je maand over is. Geen bankkoppeling, account of reclame. 10 bonnen per maand gratis.
**Keywords (94):** budget,uitgaven,kassabon,bon,vastelasten,sparen,geld,financiën,huishouden,maand,potjes,contant

**Description:**
Hoeveel kan ik vandaag nog uitgeven? Quedo beantwoordt precies die vraag – elke dag, in één oogopslag.

ZO WERKT HET
• Vul één keer je inkomen en vaste lasten in. Je maand begint wanneer jij wilt – bijvoorbeeld op je salarisdag.
• Uitgaven in een paar seconden: tik het bedrag in of fotografeer de kassabon. De AI leest totaal, winkel, datum en artikelen; jij controleert en bevestigt.
• Het grote getal is wat er van je maand overblijft, met „per dag” eronder. De daglijn laat zien waar je in de maand staat.

POTJES EN VASTE LASTEN
• Potjes voor boodschappen, uitjes of tanken: een dunne balk laat zien wat er in elk potje over is.
• Huur, energie, telefoon, verzekeringen: vaste lasten met elk ritme (maandelijks tot jaarlijks) en opzegtermijn. Al geboekte vaste lasten tellen nooit dubbel.

JOUW GEGEVENS
• Geen bankkoppeling, geen account, geen reclame.
• Boekingen, potjes en vaste lasten blijven op je iPhone. Alleen als je „Bon fotograferen” kiest, gaat de foto via onze tussenserver naar de AI voor analyse, en daar wordt hij niet bewaard.
• Exporteer naar CSV wanneer je wilt.
• App-vergrendeling met Face ID en „Bedragen verbergen” voor onderweg.

GRATIS EN PREMIUM
Gratis: onbeperkt zelf intikken, je maandrest, 3 potjes en 10 bonfoto's per maand. Premium (maand- of jaarabonnement, 7 dagen gratis proberen): tot 150 bonfoto's per maand, een onbeperkt aantal potjes. Het abonnement wordt automatisch verlengd, tenzij je het minstens 24 uur voor het einde van de lopende periode opzegt in de instellingen van je Apple-account.

In 8 talen. Quedo is geen financieel advies.

## Polski
**Name (20):** Quedo: Budżet domowy
**Subtitle (23):** Ile zostało – bez banku
**Promotional text (164):** Sfotografuj paragon lub wpisz kwotę: Quedo codziennie pokazuje, ile zostało z miesiąca. Bez dostępu do banku, bez konta, bez reklam. 10 paragonów w miesiącu gratis.
**Keywords (90):** budżet,wydatki,paragon,rachunki,oszczędzanie,pieniądze,finanse,dom,miesiąc,koperty,gotówka

**Description:**
Ile mogę dziś jeszcze wydać? Quedo odpowiada właśnie na to pytanie – codziennie, na pierwszy rzut oka.

JAK TO DZIAŁA
• Raz wpisz dochód i koszty stałe. Twój miesiąc zaczyna się, kiedy chcesz – na przykład w dniu wypłaty.
• Wydatki w kilka sekund: wpisz kwotę albo zrób zdjęcie paragonu. AI odczytuje sumę, sklep, datę i pozycje, a ty sprawdzasz i potwierdzasz.
• Duża liczba to kwota, która zostaje z miesiąca, a pod nią „dziennie”. Linia dnia pokazuje, w którym miejscu miesiąca jesteś.

KOPERTY I KOSZTY STAŁE
• Koperty na zakupy, rozrywkę czy paliwo: cienki pasek pokazuje, ile zostało w każdej.
• Czynsz, prąd, telefon, ubezpieczenia: koszty stałe z dowolną częstotliwością (od miesięcznej do rocznej) i okresem wypowiedzenia. Już zapisane koszty stałe nigdy nie liczą się podwójnie.

TWOJE DANE
• Bez dostępu do banku, bez konta, bez reklam.
• Wpisy, koperty i koszty stałe zostają na twoim iPhonie. Tylko gdy wybierzesz „Zrób zdjęcie paragonu”, zdjęcie trafia przez nasz serwer pośredniczący do analizy przez AI i nie jest tam przechowywane.
• Eksport do CSV, kiedy chcesz.
• Blokada Face ID i „Ukryj kwoty” na wyjście z domu.

GRATIS I PREMIUM
Gratis: ręczne wpisy bez limitu, kwota pozostała w miesiącu, 3 koperty i 10 zdjęć paragonów w miesiącu. Premium (subskrypcja miesięczna lub roczna, 7-dniowy bezpłatny okres próbny): do 150 zdjęć paragonów w miesiącu, nieograniczona liczba kopert. Subskrypcja odnawia się automatycznie, chyba że anulujesz ją w ustawieniach konta Apple co najmniej 24 godziny przed końcem bieżącego okresu.

W 8 językach. Quedo nie jest doradztwem finansowym.

## Offen
- FR, ES, IT, PT (Portugal), NL, PL sind entworfen und am 15.12.2026 von einem zweiten Prüfer gegengelesen.
- Bildschirmfotos (Plan in `screenshots.txt`), erst nach dem Gerätetest.
- Preise und Premium-Grenze (Annahme 150 Bons im Monat) entscheidet der Inhaber; danach Text anpassen.
- App-Store-Datenschutzangaben: „Fotos“ (nicht mit Identität verknüpft, nicht zum Tracking, nur zur App-Funktion), sonst keine Daten erhoben.
