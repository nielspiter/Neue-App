# Zapuno: Store-Paket (Entwurf, Stand 14.12.2026)

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.
Name „Zapuno“ entschieden von Claude + Astra (koordination/entscheidungen/fernbedienung.md, cznay1); Marken- und Domainprüfung = Hürde vor dem Einreichen.

Regeln für diesen Text:
- Keine Herstellernamen in Name, Untertitel und Stichwörtern (Richtlinie 2.3.7, Hürde H3). In der Beschreibung nur beschreibend
  („für Fernseher von Samsung, LG …“) mit dem Satz zur Unabhängigkeit; keine Logos auf den Bildern.
- Nur versprechen, was gebaut ist: WLAN-Steuerung für Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips, Google TV / Android TV.
  Kein Infrarot, kein Spiegeln/Cast, keine Sprachsuche. Google TV erst nennen, wenn am echten Gerät getestet (Inhaber-Test).
- Datenschutz wie im Datenblatt (SOLL 10): Tasten gehen nur im eigenen WLAN an den Fernseher. Das Typenschild-Foto wird auf Wunsch
  zur Auswertung übertragen, dazu Sprache, Land und eine zufällige Kennung (Vermittler, speichert nichts). Nie pauschal „alles bleibt auf dem iPhone“.
- Keine festen Euro-Beträge, solange die Produkte nicht in App Store Connect angelegt sind (Kauf-IDs in Recipe.swift).
- Längen: Name und Untertitel ≤ 30, Werbetext ≤ 170, Stichwörter ≤ 100 (nachgezählt mit Python am 14.12.2026).

## Botschaften gegen die Ärgernisse im Markt (ohne Konkurrenten zu nennen)

| Ärgernis im Markt (Leitbild, Bewertungen, Videos) | Unsere Aussage | Darf stehen, weil |
| --- | --- | --- |
| Wochenabo, Bezahlseite vor der ersten Taste | „Grundtasten für einen Fernseher gratis. Kein Wochenabo – einmal kaufen genügt.“ | `TVStore.freeDevices = 1`, Einmalkauf zuerst im Rezept |
| Vollbild-Werbung | „Keine Werbung.“ | keine Werbe-Bausteine im Code |
| „Findet meinen Fernseher nicht“ | „Vorher wissen, ob es geht: Typenschild fotografieren, Zapuno sagt geht / geht nicht und was am Fernseher an sein muss.“ | LabelScanView + Guide |
| Rätselhafte Fehler | „Verbindungs-Prüfung in vier Klartext-Zeilen mit dem nächsten Schritt.“ | CheckView, ConnectionCheck |
| Kleine Tasten | „Große Tasten mit Haltesperre für Eltern, Großeltern und Kinder.“ | TafelView |

## Deutsch

**Name (24):** Zapuno: TV Fernbedienung

**Untertitel (23):** Ehrlich, ohne Wochenabo

**Werbetext (158):** Fernseher übers WLAN steuern – ohne Wochenabo und ohne Werbung. Vorher per Typenschild-Foto prüfen, ob Ihr Gerät mitmacht. Große Tasten für die ganze Familie.

**Stichwörter (97):** fernbedienung,smart tv,fernseher,universal,lautstärke,steuerkreuz,wlan,tastatur,sender,großtasten

**Beschreibung:**
Zapuno ist die Fernbedienung auf dem iPhone, die ehrlich sagt, was geht.

VORHER WISSEN, OB ES GEHT
Fotografieren Sie das Typenschild hinten am Fernseher. Zapuno erkennt Marke, Modell und Jahr und sagt klar: geht, wahrscheinlich, noch nicht oder geht nicht – und welche Einstellung am Fernseher eingeschaltet sein muss. Das Foto wird nur dafür übertragen, zusammen mit Sprache, Land und einer zufälligen Kennung. Wir speichern es nicht; der KI-Dienst kann es kurz vorhalten. Die ersten 3 Prüfungen sind gratis.

DAS PULT
Rundes Steuerkreuz mit großer OK-Taste, hohe Ton-Säule für den Daumen, Sender, Zahlen, Farbtasten für Videotext und Mediatheken, Wiedergabe. Festhalten wiederholt die Taste.

DIE GROSSE TAFEL
Wenige, große Tasten mit Haltesperre gegen versehentliches Umschalten – für Eltern, Großeltern und Kinder. Drei Lieblingssender auf einen Tipp.

VERBINDUNGS-PRÜFUNG IN KLARTEXT
Gleiches WLAN? Fernseher erreichbar? Zugriff erlaubt? Antwortzeit? Vier Zeilen, bei Rot steht der nächste Schritt dabei.

TASTATUR UND APPS
Text über die iPhone-Tastatur eingeben. Bei Roku startet Zapuno Ihre installierten Apps direkt.

FÜR WELCHE FERNSEHER
Smart-TVs im eigenen WLAN: Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips (ältere Modelle) und Google TV / Android TV. Ältere Fernseher ohne WLAN-Steuerung erkennt das Typenschild-Foto und sagt es ehrlich. Zapuno ist eine unabhängige App und gehört zu keinem dieser Hersteller.

PREIS
Ein Fernseher mit allen Tasten, großer Ansicht, Tastatur und Apps ist gratis und ohne Werbung. „Zapuno Voll“ (beliebig viele Fernseher, Typenschild-Prüfung unbegrenzt) als Einmalkauf oder Jahresabo. Kein Wochenabo, kein Konto.

DATENSCHUTZ
Tastenbefehle gehen nur in Ihrem WLAN direkt an den Fernseher, nie ins Internet. Geräteliste und Kopplungs-Schlüssel bleiben auf dem iPhone. Wenn Sie ein Typenschild fotografieren, wird das Foto zur Auswertung übertragen, dazu Sprache, Land und eine zufällige Kennung gegen Missbrauch.

## Englisch

**Name (21):** Zapuno: TV Remote App

**Untertitel (28):** Honest, no weekly fee, Wi-Fi

**Werbetext (151):** Control your TV over Wi-Fi – no weekly subscription, no ads. Snap the label first to check that your TV works. A big-button board for the whole family.

**Stichwörter (94):** remote,smart tv,tv control,universal,volume,d-pad,wifi,keyboard,channel,big buttons,television

**Beschreibung:** wie Deutsch, sinngemäß übersetzt (Abschnitte: Know before you buy · The deck · The big board · Connection check in plain words ·
Keyboard and apps · Which TVs · Price · Privacy), Unabhängigkeits-Satz: „Zapuno is an independent app and not affiliated with any of these manufacturers.“

## Weitere Sprachen (Name · Untertitel · Werbetext; Beschreibung nach Deutsch übersetzen und durch ein zweites Modell gegenlesen)

| Sprache | Name | Untertitel | Werbetext |
| --- | --- | --- | --- |
| FR | Zapuno : Télécommande TV | Honnête, sans abo hebdo | Pilotez votre téléviseur en Wi-Fi, sans abonnement hebdo ni pub. Photographiez l'étiquette pour savoir s'il est compatible. |
| ES | Zapuno: Mando a distancia TV | Honesto, sin cuota semanal | Controle su televisor por wifi, sin suscripción semanal ni anuncios. Fotografíe la etiqueta para saber si es compatible. |
| IT | Zapuno: Telecomando TV | Senza abbonamento settimanale | Comandi il televisore via Wi-Fi, senza abbonamento settimanale né pubblicità. Fotografi l'etichetta per sapere se funziona. |
| PT | Zapuno: Comando TV | Honesto, sem plano semanal | Controle o televisor por Wi-Fi, sem assinatura semanal nem anúncios. Fotografe a etiqueta para saber se é compatível. |
| NL | Zapuno: Tv-afstandsbediening | Eerlijk, geen weekabonnement | Bedien uw tv via wifi, zonder weekabonnement en zonder reclame. Fotografeer het typeplaatje om te weten of het werkt. |
| PL | Zapuno: Pilot do TV | Uczciwie, bez opłat co tydzień | Steruj telewizorem przez Wi-Fi, bez tygodniowego abonamentu i reklam. Zrób zdjęcie tabliczki, by sprawdzić, czy zadziała. |

## Beschreibungen in allen Sprachen (15.12.2026, Teil 5; Gegenlesen durch Astra beauftragt)

### EN
Zapuno is the TV remote on your iPhone that tells you honestly what works.

KNOW BEFORE YOU START
Take a photo of the label on the back of your TV. Zapuno reads brand, model and year and tells you clearly: works, likely, not yet or doesn't work – and which setting must be switched on at the TV. The photo is sent only for this, together with language, country and a random ID. We do not store it; the AI service may keep it briefly. Your first 3 checks are free.

THE REMOTE
Round d-pad with a big OK button, tall volume column for your thumb, channels, numbers, colour keys for teletext and streaming apps, playback. Hold a key to repeat it.

THE BIG BOARD
A few large keys with a hold lock against accidental switching – for parents, grandparents and kids. Three favourite channels one tap away.

CONNECTION CHECK IN PLAIN WORDS
Same Wi-Fi? TV reachable? Access allowed? Response time? Four lines – and if one is red, the next step is right there.

KEYBOARD AND APPS
Type with the iPhone keyboard. On Roku, Zapuno opens your installed apps directly.

WHICH TVS
Smart TVs on your own Wi-Fi: Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips (older models) and Google TV / Android TV. Older TVs without Wi-Fi control are recognised from the label photo, and Zapuno says so honestly. Zapuno is an independent app and not affiliated with any of these manufacturers.

PRICE
One TV with all buttons, big board, keyboard and apps is free and without ads. “Zapuno Full” (as many TVs as you like, unlimited label checks) as a one-time purchase or yearly subscription. No weekly subscription, no account.

PRIVACY
Key commands go directly to your TV within your Wi-Fi, never over the internet. Your device list and pairing keys stay on your iPhone. If you choose to photograph the label, the photo is sent for analysis, plus language, country and a random ID to prevent abuse.

### FR
Zapuno est la télécommande TV sur votre iPhone qui vous dit honnêtement ce qui fonctionne.

SAVOIR AVANT DE COMMENCER
Photographiez l'étiquette au dos du téléviseur. Zapuno lit la marque, le modèle et l'année et vous dit clairement : compatible, probable, pas encore ou incompatible – et quel réglage activer sur le téléviseur. La photo est envoyée uniquement à cette fin, avec la langue, le pays et un identifiant aléatoire. Nous ne la conservons pas ; le service d’IA peut la garder brièvement. Les 3 premières vérifications sont gratuites.

LA TÉLÉCOMMANDE
Pavé directionnel rond avec grand bouton OK, haute colonne de volume pour le pouce, chaînes, chiffres, touches de couleur pour le télétexte et les services de replay, lecture. Maintenir une touche la répète.

LE GRAND TABLEAU
Quelques grandes touches avec verrou de maintien contre les changements involontaires – pour les parents, les grands-parents et les enfants. Trois chaînes favorites en un geste.

TEST DE CONNEXION EN CLAIR
Même Wi-Fi ? Téléviseur joignable ? Accès autorisé ? Temps de réponse ? Quatre lignes – et en cas de rouge, l'étape suivante est indiquée.

CLAVIER ET APPS
Saisissez du texte avec le clavier de l'iPhone. Sur Roku, Zapuno ouvre directement vos applications installées.

QUELS TÉLÉVISEURS
Smart TV sur votre propre Wi-Fi : Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips (modèles anciens) et Google TV / Android TV. Les anciens téléviseurs sans commande Wi-Fi sont reconnus grâce à la photo de l'étiquette, et Zapuno le dit franchement. Zapuno est une application indépendante, sans lien avec ces fabricants.

PRIX
Un téléviseur avec toutes les touches, le grand tableau, le clavier et les apps : gratuit et sans publicité. « Zapuno Complet » (autant de téléviseurs que vous voulez, vérifications illimitées) en achat unique ou en abonnement annuel. Pas d'abonnement hebdomadaire, pas de compte.

CONFIDENTIALITÉ
Les commandes vont directement au téléviseur dans votre Wi-Fi, jamais sur Internet. La liste des appareils et les clés d'appairage restent sur l'iPhone. Si vous photographiez l'étiquette, la photo est transmise pour analyse, avec la langue, le pays et un identifiant aléatoire contre les abus.

### ES
Zapuno es el mando de TV en su iPhone que le dice con honestidad qué funciona.

SABERLO ANTES DE EMPEZAR
Fotografíe la etiqueta de la parte trasera del televisor. Zapuno lee la marca, el modelo y el año y le dice claramente: funciona, probablemente, todavía no o no funciona, y qué ajuste debe activar en el televisor. La foto solo se envía para esto, junto con el idioma, el país y un identificador aleatorio. No la guardamos; el servicio de IA puede conservarla brevemente. Las 3 primeras comprobaciones son gratis.

EL MANDO
Cruceta redonda con un gran botón OK, columna de volumen alta para el pulgar, canales, números, teclas de color para teletexto y plataformas, reproducción. Mantener pulsada una tecla la repite.

EL PANEL GRANDE
Pocas teclas grandes con bloqueo de pulsación contra cambios accidentales: para padres, abuelos y niños. Tres canales favoritos a un toque.

COMPROBACIÓN DE CONEXIÓN EN LENGUAJE CLARO
¿Misma wifi? ¿Televisor accesible? ¿Acceso permitido? ¿Tiempo de respuesta? Cuatro líneas y, si una está en rojo, el siguiente paso aparece al lado.

TECLADO Y APPS
Escriba con el teclado del iPhone. En Roku, Zapuno abre directamente sus apps instaladas.

QUÉ TELEVISORES
Smart TV en su propia wifi: Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips (modelos antiguos) y Google TV / Android TV. Los televisores antiguos sin control por wifi se reconocen por la foto de la etiqueta y Zapuno lo dice con franqueza. Zapuno es una app independiente y no está vinculada a ninguno de estos fabricantes.

PRECIO
Un televisor con todas las teclas, panel grande, teclado y apps, gratis y sin anuncios. «Zapuno Completo» (tantos televisores como quiera, comprobaciones ilimitadas) como compra única o suscripción anual. Sin suscripción semanal, sin cuenta.

PRIVACIDAD
Las órdenes van directamente al televisor dentro de su wifi, nunca por internet. La lista de dispositivos y las claves de emparejamiento se quedan en el iPhone. Si decide fotografiar la etiqueta, la foto se envía para su análisis, junto con el idioma, el país y un identificador aleatorio contra abusos.

### IT
Zapuno è il telecomando TV sul Suo iPhone che Le dice onestamente cosa funziona.

SAPERLO PRIMA DI INIZIARE
Fotografi l'etichetta sul retro del televisore. Zapuno legge marca, modello e anno e Le dice chiaramente: funziona, probabile, non ancora o non funziona, e quale impostazione attivare sul televisore. La foto viene inviata solo a questo scopo, insieme a lingua, Paese e un codice casuale. Noi non la salviamo; il servizio di IA può conservarla brevemente. Le prime 3 verifiche sono gratuite.

IL TELECOMANDO
Croce direzionale rotonda con grande tasto OK, alta colonna del volume per il pollice, canali, numeri, tasti colorati per televideo e app di streaming, riproduzione. Tenendo premuto un tasto, si ripete.

LA TAVOLA GRANDE
Pochi tasti grandi con blocco a pressione prolungata contro i cambi involontari: per genitori, nonni e bambini. Tre canali preferiti a portata di tocco.

VERIFICA DELLA CONNESSIONE IN PAROLE SEMPLICI
Stesso Wi-Fi? Televisore raggiungibile? Accesso consentito? Tempo di risposta? Quattro righe e, se una è rossa, accanto c'è il passo successivo.

TASTIERA E APP
Scriva con la tastiera dell'iPhone. Su Roku, Zapuno apre direttamente le app installate.

QUALI TELEVISORI
Smart TV sul Suo Wi-Fi: Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips (modelli meno recenti) e Google TV / Android TV. I televisori più vecchi senza controllo Wi-Fi vengono riconosciuti dalla foto dell'etichetta e Zapuno lo dice con onestà. Zapuno è un'app indipendente e non è affiliata a nessuno di questi produttori.

PREZZO
Un televisore con tutti i tasti, tavola grande, tastiera e app è gratis e senza pubblicità. «Zapuno Completo» (tutti i televisori che vuole, verifiche illimitate) come acquisto unico o abbonamento annuale. Nessun abbonamento settimanale, nessun account.

PRIVACY
I comandi vanno direttamente al televisore nella Sua rete Wi-Fi, mai su internet. L'elenco dei dispositivi e le chiavi di abbinamento restano sull'iPhone. Se sceglie di fotografare l'etichetta, la foto viene inviata per l'analisi, insieme a lingua, Paese e un codice casuale contro gli abusi.

### PT
O Zapuno é o comando de TV no seu iPhone que lhe diz com honestidade o que funciona.

SABER ANTES DE COMEÇAR
Fotografe a etiqueta na parte de trás do televisor. O Zapuno lê a marca, o modelo e o ano e diz-lhe claramente: funciona, provavelmente, ainda não ou não funciona – e que definição tem de ativar no televisor. A foto é enviada apenas para isso, juntamente com o idioma, o país e um identificador aleatório. Não a guardamos; o serviço de IA pode conservá-la por pouco tempo. As 3 primeiras verificações são gratuitas.

O COMANDO
Cruz direcional redonda com um grande botão OK, coluna de volume alta para o polegar, canais, números, teclas de cor para teletexto e serviços de streaming, reprodução. Manter uma tecla premida repete-a.

O PAINEL GRANDE
Poucas teclas grandes com bloqueio de pressão contra mudanças acidentais – para pais, avós e crianças. Três canais favoritos à distância de um toque.

VERIFICAÇÃO DA LIGAÇÃO EM LINGUAGEM SIMPLES
Mesma rede Wi-Fi? Televisor acessível? Acesso permitido? Tempo de resposta? Quatro linhas – e, se uma estiver a vermelho, o passo seguinte está logo ao lado.

TECLADO E APPS
Escreva com o teclado do iPhone. No Roku, o Zapuno abre diretamente as suas apps instaladas.

QUE TELEVISORES
Smart TV na sua própria rede Wi-Fi: Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips (modelos mais antigos) e Google TV / Android TV. Os televisores mais antigos sem controlo por Wi-Fi são reconhecidos pela foto da etiqueta, e o Zapuno di-lo com franqueza. O Zapuno é uma app independente, sem ligação a nenhum destes fabricantes.

PREÇO
Um televisor com todas as teclas, painel grande, teclado e apps, grátis e sem anúncios. «Zapuno Completo» (quantos televisores quiser, verificações ilimitadas) como compra única ou subscrição anual. Sem subscrição semanal, sem conta.

PRIVACIDADE
Os comandos vão diretamente para o televisor dentro da sua rede Wi-Fi, nunca pela internet. A lista de dispositivos e as chaves de emparelhamento ficam no iPhone. Se decidir fotografar a etiqueta, a foto é enviada para análise, com o idioma, o país e um identificador aleatório contra abusos.

### NL
Zapuno is de tv-afstandsbediening op uw iPhone die eerlijk zegt wat werkt.

WETEN VOORDAT U BEGINT
Fotografeer het typeplaatje achter op uw tv. Zapuno leest merk, model en jaar en zegt duidelijk: werkt, waarschijnlijk, nog niet of werkt niet – en welke instelling op de tv aan moet staan. De foto wordt alleen hiervoor verstuurd, samen met taal, land en een willekeurige code. Wij bewaren hem niet; de AI-dienst kan hem kort bewaren. De eerste 3 controles zijn gratis.

DE AFSTANDSBEDIENING
Rond pijltjeskruis met grote OK-knop, hoge volumekolom voor uw duim, zenders, cijfers, kleurtoetsen voor teletekst en streamingapps, afspelen. Een toets ingedrukt houden herhaalt hem.

HET GROTE BORD
Een paar grote toetsen met vasthoudslot tegen per ongeluk omschakelen – voor ouders, grootouders en kinderen. Drie favoriete zenders met één tik.

VERBINDINGSCONTROLE IN GEWONE TAAL
Zelfde wifi? Tv bereikbaar? Toegang toegestaan? Reactietijd? Vier regels – en staat er één op rood, dan staat de volgende stap ernaast.

TOETSENBORD EN APPS
Typ met het iPhone-toetsenbord. Op Roku opent Zapuno uw geïnstalleerde apps direct.

WELKE TV'S
Smart-tv's in uw eigen wifi: Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips (oudere modellen) en Google TV / Android TV. Oudere tv's zonder wifi-bediening herkent Zapuno aan de foto van het typeplaatje, en zegt dat eerlijk. Zapuno is een onafhankelijke app en is niet verbonden aan deze fabrikanten.

PRIJS
Eén tv met alle toetsen, groot bord, toetsenbord en apps is gratis en zonder reclame. "Zapuno Volledig" (zoveel tv's als u wilt, onbeperkt controleren) als eenmalige aankoop of jaarabonnement. Geen weekabonnement, geen account.

PRIVACY
Toetsopdrachten gaan binnen uw wifi rechtstreeks naar de tv, nooit via internet. De apparatenlijst en koppelsleutels blijven op uw iPhone. Kiest u ervoor het typeplaatje te fotograferen, dan wordt de foto verzonden voor analyse, plus taal, land en een willekeurige code tegen misbruik.

### PL
Zapuno to pilot do telewizora na iPhonie, który uczciwie mówi, co działa.

WIEDZ, ZANIM ZACZNIESZ
Zrób zdjęcie tabliczki znamionowej z tyłu telewizora. Zapuno odczyta markę, model i rok i powie jasno: działa, prawdopodobnie, jeszcze nie albo nie działa – oraz które ustawienie trzeba włączyć w telewizorze. Zdjęcie jest wysyłane tylko w tym celu, razem z językiem, krajem i losowym identyfikatorem. My go nie zapisujemy; usługa AI może je krótko przechować. Pierwsze 3 sprawdzenia są bezpłatne.

PILOT
Okrągły krzyżyk kierunkowy z dużym przyciskiem OK, wysoka kolumna głośności pod kciuk, kanały, cyfry, kolorowe przyciski do telegazety i serwisów streamingowych, odtwarzanie. Przytrzymanie przycisku powtarza go.

DUŻA TABLICA
Kilka dużych przycisków z blokadą przytrzymania przeciw przypadkowemu przełączaniu – dla rodziców, dziadków i dzieci. Trzy ulubione kanały na jedno dotknięcie.

SPRAWDZENIE POŁĄCZENIA PROSTYMI SŁOWAMI
To samo Wi-Fi? Telewizor osiągalny? Dostęp dozwolony? Czas odpowiedzi? Cztery wiersze – a gdy któryś jest czerwony, obok widać następny krok.

KLAWIATURA I APLIKACJE
Pisz klawiaturą iPhone'a. Na Roku Zapuno otwiera zainstalowane aplikacje bezpośrednio.

JAKIE TELEWIZORY
Smart TV we własnej sieci Wi-Fi: Samsung (Tizen), LG (webOS), Roku, Sony Bravia, Philips (starsze modele) oraz Google TV / Android TV. Starsze telewizory bez sterowania przez Wi-Fi Zapuno rozpozna po zdjęciu tabliczki i uczciwie to powie. Zapuno jest niezależną aplikacją, niezwiązaną z żadnym z tych producentów.

CENA
Jeden telewizor ze wszystkimi przyciskami, dużą tablicą, klawiaturą i aplikacjami za darmo i bez reklam. „Zapuno Pełny” (dowolna liczba telewizorów, bez limitu sprawdzeń) jako jednorazowy zakup lub subskrypcja roczna. Bez subskrypcji tygodniowej, bez konta.

PRYWATNOŚĆ
Polecenia trafiają bezpośrednio do telewizora w Twojej sieci Wi-Fi, nigdy przez internet. Lista urządzeń i klucze parowania zostają na iPhonie. Jeśli zrobisz zdjęcie tabliczki, trafia ono do analizy razem z językiem, krajem i losowym identyfikatorem przeciw nadużyciom.

## App-Datenschutz im App Store (gleich wie `Resources/PrivacyInfo.xcprivacy`)
Quelle: developer.apple.com/app-store/app-privacy-details. „Erfasst“ heißt dort: übertragen und länger zugänglich, als die Antwort braucht.

| Apples Kategorie | Bei Zapuno | Zweck | Mit der Identität verknüpft | Tracking |
| --- | --- | --- | --- | --- |
| Benutzerinhalte › Fotos oder Videos | Foto vom Typenschild; der KI-Dienst kann es kurz vorhalten | App-Funktionalität | nein (geht ohne Kennung und Namen an den KI-Dienst) | nein |
| Kennungen › Geräte-ID | zufällige Kennung; der Vermittlungsserver zählt damit Anfragen je Minute | App-Funktionalität (Schutz vor Missbrauch) | ja (vorsichtig: gehört zu diesem Gerät) | nein |

- Nicht angegeben: Sprache und Land. Die Sprache steuert nur die Sprache der Antwort, das Land wird für Zapuno nicht weitergegeben; beides ist
  kein Standort im Sinne von Apple. Zustimmung und Datenschutzseite nennen beides trotzdem.
- Die Ausnahme „freiwillige Angabe“ gilt nicht: Apple verlangt dafür alle Bedingungen zugleich, auch einen sichtbaren Namen des Nutzers.
- Gründe für geschützte Systemfunktionen („Required Reason API“) in derselben Datei: Einstellungen in der App (UserDefaults, CA92.1) und
  Datei-Zeitstempel (FileTimestamp, C617.1). Der Kern liest in `AI/ResultCache.swift` das Alter gemerkter Ergebnisse aus der Datei im
  eigenen Ordner der App; nichts davon verlässt das iPhone.
- Käufe wickelt Apple ab. Fernseher, Tasten und Getipptes bleiben im eigenen WLAN.

## Bildschirmfotos (Reihenfolge)
1. Pult mit Steuerkreuz und Ton-Säule – „Ihr Fernseher. Ihr Daumen. Kein Wochenabo.“
2. Typenschild-Ergebnis mit Foto und grünem Haken „Geht“ – „Vorher wissen, ob es geht.“
3. Große Tafel – „Große Tasten für die ganze Familie.“
4. Verbindungs-Prüfung – „Fehler in Klartext, mit dem nächsten Schritt.“
5. Geräte/Gleisplan – „Alle Fernseher im Haus.“

## Offene Punkte
- Marken-/Domainprüfung „Zapuno“ (EUIPO, DPMA, ÖPA, USPTO, App Store) – Hürde.
- Produkte `schaltpult.voll.lifetime` / `schaltpult.voll.yearly` in App Store Connect anlegen (asc-abos.yml); Kennungen bleiben intern.
- Google TV erst nach Test am echten Gerät in Beschreibung und Bildern nennen.
- Beschreibungen EN/FR/ES/IT/PT/NL/PL ausformuliert (15.12.); Gegenlesen durch Astra (frage-texte-zapuno-store-1) offen. Freie Modelle sind aus der Cloud-Umgebung gesperrt.

## Vor dem Einreichen (Prüfung 21.12.2026)
Marken nur nennen, wenn sie an einem echten Gerät geprüft sind (suchen, koppeln, 20 Tasten, 5 Min. Ruhe, Taste): offen für alle Marken; mindestens Samsung, LG und Google TV.
