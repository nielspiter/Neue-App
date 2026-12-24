# Quedo: Store-Paket (Entwurf, Stand 15.12.2026)

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.
Grundlage: `LEITBILD.md` Abschnitt 8 (Lob und Klage im Markt), `SOLL.md`, `APP.md` (Datenblatt, Abos). Längen am 15.12.2026 nachgezählt
(Name und Untertitel höchstens 30, Werbetext höchstens 170, Stichwörter höchstens 100 Zeichen).

## Regeln für diesen Text
- Kein Konkurrent wird genannt, auch nicht in Stichwörtern oder Bildern (Richtlinie 2.3.7).
- Datenschutz ehrlich (Messlatte A17), nie pauschal „alles bleibt auf dem iPhone“: Buchungen, Töpfe und Fixkosten bleiben auf dem iPhone;
  nur wenn der Nutzer „Bon fotografieren“ wählt, geht das Bon-Foto über unseren Vermittler zur KI-Auswertung, dazu Sprache, Land, Währung und eine zufällige Kennung.
  Wir speichern es nicht; der KI-Dienst kann Anfragen kurz vorhalten. Nie „wird dort nicht gespeichert“ schreiben.
- Der Gratis-Test gilt nur für das Jahresabo.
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
• Die große Zahl zeigt deinen Monatsrest und was pro Tag noch geht. Die Linie darunter fällt mit jeder Ausgabe; gestrichelt siehst du, wie das Geld bis zum Monatsende reicht. Mit dem Finger siehst du jeden vergangenen Tag.
• Kontoauszug als Datei einlesen (CAMT.053, CSV bei vielen Banken): gelesen wird auf dem iPhone. Quedo gleicht ihn mit deinen Buchungen ab und fragt im Zweifel nach.

TÖPFE UND FIXKOSTEN
• Töpfe für Lebensmittel, Freizeit oder Tanken: der Balken zeigt, was noch da ist, und wird rot, wenn du schneller ausgibst als der Monat vergeht. Der Vergleich zeigt jede Kategorie gegen den Vormonat.
• Miete, Strom, Handy, Versicherungen: Fixkosten mit Rhythmus (monatlich bis jährlich) und Kündigungsfrist. Quedo erinnert 14 und 3 Tage vorher und am letzten Tag. Abgehakte Fixkosten zählen nicht doppelt.

DEINE DATEN
• Kein Bankzugang, kein Konto, keine Werbung.
• Buchungen, Töpfe und Fixkosten bleiben auf deinem iPhone. Wenn du „Bon fotografieren“ wählst, geht das Foto zum Lesen an den KI-Dienst, dazu Sprache, Land, Währung und eine zufällige Kennung. Wir speichern es nicht; der Dienst kann es kurz vorhalten.
• Export als CSV und eine vollständige Sicherung zum Zurückspielen (ohne Bon-Fotos).
• App-Sperre mit Face ID und „Beträge verbergen“ für unterwegs.

GRATIS UND PREMIUM
Gratis: Eingabe von Hand ohne Grenze, Kontoauszug, Vergleich, Sicherung, 3 Töpfe und 10 Bon-Fotos im Monat. Premium (Monatsabo oder Jahresabo, das Jahresabo mit 7 Tagen Gratis-Test): bis zu 150 Bon-Fotos im Monat, beliebig viele Töpfe. Das Abo verlängert sich automatisch, wenn du es nicht mindestens 24 Stunden vor Ablauf in den Einstellungen deines Apple-Kontos kündigst.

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
• The big number is what's left of your month, with "per day" below it. The line below falls with every expense; the dashed part shows how the money lasts to the end of the month.
• Read a bank statement file (CAMT.053, or CSV from many banks): it is read on your iPhone, compared with your entries, and Quedo asks when in doubt.

ENVELOPES AND BILLS
• Envelopes for groceries, fun or fuel: the bar shows what's left and turns red when you spend faster than the month passes.
• Rent, power, phone, insurance: fixed costs with any rhythm (monthly to yearly) and notice period. Bills you have ticked off do not count twice.

YOUR DATA
• No bank login, no account, no ads.
• Entries, envelopes and bills stay on your iPhone. When you choose "Photograph receipt", the photo goes to the AI service to be read, with language, country, currency and a random ID. We don't store it; the service may keep it briefly.
• Export to CSV whenever you like.
• App lock with Face ID and “Hide amounts” for when you're out.

FREE AND PREMIUM
Free: unlimited manual entries, your monthly rest, 3 envelopes and 10 receipt photos a month. Premium (monthly, or yearly with a 7-day free trial): up to 150 receipt photos a month, unlimited envelopes. The subscription renews automatically unless cancelled at least 24 hours before the end of the period in your Apple account settings.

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
• Le grand chiffre, c'est ce qu'il reste de votre mois, avec « par jour » juste en dessous. La ligne en dessous descend à chaque dépense ; en pointillé, elle montre comment l'argent tient jusqu'à la fin du mois.
• Lisez un relevé bancaire (CAMT.053, ou CSV de nombreuses banques) : il est lu sur l'iPhone et comparé à vos écritures ; en cas de doute, Quedo demande.

ENVELOPPES ET CHARGES FIXES
• Des enveloppes pour les courses, les loisirs ou le carburant : la barre montre ce qu'il reste et devient rouge si vous dépensez plus vite que le mois ne passe.
• Loyer, électricité, téléphone, assurances : des charges fixes de toute périodicité (de mensuelle à annuelle), avec délai de résiliation. Une charge cochée ne compte pas deux fois.

VOS DONNÉES
• Pas d'accès bancaire, pas de compte, pas de publicité.
• Écritures, enveloppes et charges fixes restent sur votre iPhone. Si vous choisissez « Photographier le ticket », la photo est envoyée au service d'IA avec la langue, le pays, la devise et un identifiant aléatoire. Nous ne la conservons pas ; le service peut la garder brièvement.
• Export CSV quand vous voulez.
• Verrouillage par Face ID et « Masquer les montants » en déplacement.

GRATUIT ET PREMIUM
Gratuit : saisie manuelle illimitée, reste du mois, 3 enveloppes et 10 photos de tickets par mois. Premium (mensuel, ou annuel avec 7 jours d'essai gratuit) : jusqu'à 150 photos de tickets par mois, enveloppes illimitées. L'abonnement se renouvelle automatiquement sauf résiliation dans les réglages de votre compte Apple au moins 24 heures avant la fin de la période en cours.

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
• La cifra grande es lo que queda de tu mes, con «por día» debajo. La línea de debajo baja con cada gasto; la parte discontinua muestra cómo llega el dinero a fin de mes.
• Lee un extracto del banco (CAMT.053, o CSV de muchos bancos): se lee en el iPhone, se compara con tus movimientos y, en caso de duda, Quedo pregunta.

SOBRES Y GASTOS FIJOS
• Sobres para la compra, el ocio o la gasolina: la barra muestra lo que queda y se pone roja si gastas más rápido de lo que pasa el mes.
• Alquiler, luz, móvil, seguros: gastos fijos con cualquier periodicidad (de mensual a anual) y plazo de preaviso. Los gastos fijos marcados como pagados no cuentan dos veces.

TUS DATOS
• Sin acceso al banco, sin cuenta, sin anuncios.
• Movimientos, sobres y gastos fijos se quedan en tu iPhone. Cuando eliges «Fotografiar tique», la foto va al servicio de IA para leerla, con el idioma, el país, la moneda y un identificador aleatorio. No la guardamos; el servicio puede conservarla brevemente.
• Exporta a CSV cuando quieras.
• Bloqueo con Face ID y «Ocultar importes» para fuera de casa.

GRATIS Y PREMIUM
Gratis: anotaciones a mano sin límite, lo que queda del mes, 3 sobres y 10 fotos de tiques al mes. Premium (mensual, o anual con 7 días de prueba gratis): hasta 150 fotos de tiques al mes, sobres ilimitados. La suscripción se renueva automáticamente salvo que la canceles en los ajustes de tu cuenta de Apple al menos 24 horas antes del final del periodo en curso.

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
• Il numero grande è quanto resta del tuo mese, con «al giorno» sotto. La linea sotto scende a ogni spesa; la parte tratteggiata mostra come i soldi arrivano a fine mese.
• Leggi un estratto conto (CAMT.053, o CSV di molte banche): viene letto sull'iPhone e confrontato con i tuoi movimenti; nel dubbio Quedo chiede.

BUSTE E SPESE FISSE
• Buste per la spesa, il tempo libero o il carburante: la barra mostra quanto resta e diventa rossa se spendi più in fretta di quanto passa il mese.
• Affitto, luce, telefono, assicurazioni: spese fisse con qualsiasi cadenza (da mensile ad annuale) e termine di disdetta. Le spese fisse spuntate non contano due volte.

I TUOI DATI
• Nessun accesso alla banca, nessun account, nessuna pubblicità.
• Movimenti, buste e spese fisse restano sul tuo iPhone. Se scegli «Fotografa lo scontrino», la foto va al servizio di IA per la lettura, con lingua, Paese, valuta e un codice casuale. Noi non la salviamo; il servizio può conservarla per poco tempo.
• Esporta in CSV quando vuoi.
• Blocco con Face ID e «Nascondi importi» quando sei fuori.

GRATIS E PREMIUM
Gratis: inserimento manuale senza limiti, quanto resta del mese, 3 buste e 10 foto di scontrini al mese. Premium (mensile, o annuale con 7 giorni di prova gratuita): fino a 150 foto di scontrini al mese, buste illimitate. L'abbonamento si rinnova automaticamente se non lo disdici nelle impostazioni del tuo account Apple almeno 24 ore prima della fine del periodo in corso.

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
• O número grande é o que sobra do seu mês, com «por dia» por baixo. A linha por baixo desce com cada despesa; a parte tracejada mostra como o dinheiro chega ao fim do mês.
• Leia um extrato bancário (CAMT.053, ou CSV de muitos bancos): é lido no iPhone, comparado com os seus movimentos e, em caso de dúvida, o Quedo pergunta.

ENVELOPES E DESPESAS FIXAS
• Envelopes para supermercado, lazer ou combustível: a barra mostra o que sobra e fica vermelha se gastar mais depressa do que o mês passa.
• Renda, luz, telemóvel, seguros: despesas fixas com qualquer ritmo (de mensal a anual) e prazo de aviso prévio. Despesas fixas assinaladas como pagas não contam a dobrar.

OS SEUS DADOS
• Sem acesso ao banco, sem conta, sem anúncios.
• Movimentos, envelopes e despesas fixas ficam no seu iPhone. Quando escolhe «Fotografar talão», a foto vai para o serviço de IA para ser lida, com o idioma, o país, a moeda e um identificador aleatório. Nós não a guardamos; o serviço pode mantê-la por pouco tempo.
• Exportação para CSV sempre que quiser.
• Bloqueio com Face ID e «Ocultar valores» para quando está fora.

GRÁTIS E PREMIUM
Grátis: registos manuais sem limite, o que sobra do mês, 3 envelopes e 10 fotos de talões por mês. Premium (mensal, ou anual com 7 dias de avaliação gratuita): até 150 fotos de talões por mês, envelopes ilimitados. A subscrição renova-se automaticamente, a menos que seja cancelada nas definições da sua conta Apple pelo menos 24 horas antes do fim do período em curso.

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
• Het grote getal is wat er van je maand overblijft, met „per dag” eronder. De lijn eronder daalt bij elke uitgave; het gestippelde deel laat zien hoe het geld tot het einde van de maand reikt.
• Lees een bankafschrift in (CAMT.053, of CSV van veel banken): het wordt op je iPhone gelezen en met je boekingen vergeleken; bij twijfel vraagt Quedo het.

POTJES EN VASTE LASTEN
• Potjes voor boodschappen, uitjes of tanken: de balk laat zien wat er over is en wordt rood als je sneller uitgeeft dan de maand verstrijkt.
• Huur, energie, telefoon, verzekeringen: vaste lasten met elk ritme (maandelijks tot jaarlijks) en opzegtermijn. Afgevinkte vaste lasten tellen niet dubbel.

JOUW GEGEVENS
• Geen bankkoppeling, geen account, geen reclame.
• Boekingen, potjes en vaste lasten blijven op je iPhone. Kies je „Bon fotograferen”, dan gaat de foto om te lezen naar de AI-dienst, met taal, land, valuta en een willekeurig kenmerk. Wij bewaren hem niet; de dienst kan hem kort vasthouden.
• Exporteer naar CSV wanneer je wilt.
• App-vergrendeling met Face ID en „Bedragen verbergen” voor onderweg.

GRATIS EN PREMIUM
Gratis: onbeperkt zelf intikken, je maandrest, 3 potjes en 10 bonfoto's per maand. Premium (maandabonnement, of jaarabonnement met 7 dagen gratis proberen): tot 150 bonfoto's per maand, een onbeperkt aantal potjes. Het abonnement wordt automatisch verlengd, tenzij je het minstens 24 uur voor het einde van de lopende periode opzegt in de instellingen van je Apple-account.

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
• Duża liczba to kwota, która zostaje z miesiąca, a pod nią „dziennie”. Linia poniżej opada z każdym wydatkiem; część przerywana pokazuje, jak pieniądze starczą do końca miesiąca.
• Wczytaj wyciąg z banku (CAMT.053 lub CSV z wielu banków): odczyt odbywa się na iPhonie, Quedo porównuje go z twoimi wpisami i w razie wątpliwości pyta.

KOPERTY I KOSZTY STAŁE
• Koperty na zakupy, rozrywkę czy paliwo: pasek pokazuje, ile zostało, i robi się czerwony, gdy wydajesz szybciej, niż mija miesiąc.
• Czynsz, prąd, telefon, ubezpieczenia: koszty stałe z dowolną częstotliwością (od miesięcznej do rocznej) i okresem wypowiedzenia. Odhaczone koszty stałe nie liczą się podwójnie.

TWOJE DANE
• Bez dostępu do banku, bez konta, bez reklam.
• Wpisy, koperty i koszty stałe zostają na twoim iPhonie. Gdy wybierzesz „Zrób zdjęcie paragonu”, zdjęcie trafia do odczytu do usługi AI wraz z językiem, krajem, walutą i losowym identyfikatorem. My go nie przechowujemy; usługa może je krótko zatrzymać.
• Eksport do CSV, kiedy chcesz.
• Blokada Face ID i „Ukryj kwoty” na wyjście z domu.

GRATIS I PREMIUM
Gratis: ręczne wpisy bez limitu, kwota pozostała w miesiącu, 3 koperty i 10 zdjęć paragonów w miesiącu. Premium (subskrypcja miesięczna albo roczna z 7-dniowym bezpłatnym okresem próbnym): do 150 zdjęć paragonów w miesiącu, nieograniczona liczba kopert. Subskrypcja odnawia się automatycznie, chyba że anulujesz ją w ustawieniach konta Apple co najmniej 24 godziny przed końcem bieżącego okresu.

W 8 językach. Quedo nie jest doradztwem finansowym.

## Offen
- FR, ES, IT, PT (Portugal), NL, PL sind entworfen und am 15.12.2026 von einem zweiten Prüfer gegengelesen.
- Bildschirmfotos (Plan in `screenshots.txt`), erst nach dem Gerätetest.
- Preise und Premium-Grenze (Annahme 150 Bons im Monat) entscheidet der Inhaber; danach Text anpassen.
- App-Store-Datenschutzangaben: „Fotos“ und „Geräte-ID“ (zufällige Kennung zum Schutz vor Missbrauch), beide nicht mit der Identität verknüpft, nicht zum Tracking, nur zur App-Funktion; dazu gehen Sprache, Land und Währung mit. Sonst keine Daten erhoben.
