# Gradino (Ordner Lichtprobe): App-Store-Texte in 8 Sprachen

Stand 18.12.2026 · Entwurf, nicht eingereicht · vor dem Einreichen von Muttersprachlern gegenlesen (Empfehlung, `koordination/FUER_NIELS_AM_ENDE.md`).
Leitplanken: keine fremden Markennamen (CapCut, Lightroom) in Text und Stichwörtern, kein „KI“-Versprechen (es gibt keine Online-KI), keine Preise im Text, Datenschutz nur so weit, wie der Code ihn belegt (`Sources/Werkstatt.swift`: Fotoauswahl, Sichern nur „hinzufügen“, Archiv in SwiftData).
Zeichen mit python3 `len()` gezählt. Grenzen: Name/Untertitel 30, Werbetext 170, Stichwörter 100, Beschreibung 4000.

## App-Datenschutz (App Store Connect, „App Privacy“)
- **Keine Daten erfasst** („Data Not Collected“). Begründung: kein Server, keine Analyse, keine Werbung; Käufe laufen über Apple.
- Datenschutz-URL: https://nielspiter.github.io/Neue-App/lichtprobe/privacy.html · Hilfe-URL: …/lichtprobe/support.html (Dateien `docs/lichtprobe/`; Name/Anschrift/E-Mail fehlen noch → FUER_NIELS_AM_ENDE).
- Altersfreigabe: 4+. Kategorie: Foto und Video (Neben: Dienstprogramme).

## Abo-Produkte (Annahme, Geld entscheidet Niels)
| Produkt-ID | Art | Preis (Annahme) |
|---|---|---|
| lichtprobe.voll.monthly | Abo 1 Monat | 3,99 € |
| lichtprobe.voll.yearly | Abo 1 Jahr | 24,99 € |
| lichtprobe.voll.lifetime | Dauerkauf (nicht verbrauchbar) | 49,99 € |

## Deutsch (DE)

| Feld | Grenze | Text | Zeichen |
|---|---|---|---|
| Name | 30 | Gradino | 7 |
| Untertitel | 30 | Foto prüfen, per Tipp richten | 29 |
| Werbetext | 170 | Gradino sagt dir, was an deinem Foto nicht stimmt – schief, zu dunkel, Gesicht im Schatten – und richtet es mit einem Tipp. Alles auf dem iPhone, ohne Konto. | 157 |
| Stichwörter | 100 | foto,bearbeiten,horizont,gerade,aufhellen,belichtung,farbstich,unscharf,korrigieren,serie,editor | 96 |

### Beschreibung (DE, 1242 Zeichen)

```text
Gradino sagt dir in Sekunden, was an einem Foto nicht stimmt, und richtet es mit einem Tipp.

WAS GRADINO FINDET
- Horizont schief (mit Gradzahl)
- zu dunkel oder zu hell (in Blendenstufen)
- Gesicht im Schatten
- Farbstich (zu blau, zu warm)
- unscharf – ehrlich als „lieber anderes Foto nehmen“, ohne erfundene Details

PROBESTREIFEN STATT REGLER
Fünf Stufen nebeneinander, wie beim Fotografen in der Dunkelkammer. Du tippst die schönste an – fertig. Kein Regler, kein Fachwissen.

ALLES RICHTEN
Ein Tipp richtet Horizont, Licht und Schatten. Die Farbe ändert Gradino nie ungefragt: Farbe ist Geschmackssache, du wählst sie im Probestreifen.

SERIEN
Bis zu 50 Fotos einer Reihe auf einmal (Urlaub, Feier, Verein). Jedes Foto bekommt seinen eigenen Befund. Was Aufmerksamkeit braucht, steht zuerst.

DEIN ORIGINAL BLEIBT
Gradino sichert immer eine neue Kopie. Das Archiv zeigt Vorher und Nachher.

PRIVAT
Befund und Korrektur rechnet dein iPhone selbst. Kein Konto, kein Hochladen, keine Werbung, kein Tracking.

GRATIS UND VOLL
Gratis: 5 Befunde pro Woche, ohne Wasserzeichen. Gradino Voll: unbegrenzt und Serien – als Monats- oder Jahresabo oder einmal kaufen. Preise siehst du vor dem Kauf; kündigen jederzeit in den iPhone-Einstellungen.
```

## English (EN)

| Feld | Grenze | Text | Zeichen |
|---|---|---|---|
| Name | 30 | Gradino | 7 |
| Untertitel | 30 | Check a photo, fix it in 1 tap | 30 |
| Werbetext | 170 | Gradino tells you what is wrong with your photo – tilted, too dark, face in shadow – and fixes it in one tap. All on your iPhone, no account. | 141 |
| Stichwörter | 100 | photo,editor,horizon,straighten,brighten,exposure,color cast,blurry,fix,batch,correct | 85 |

### Beschreibung (EN, 1122 Zeichen)

```text
Gradino tells you in seconds what is wrong with a photo and fixes it in one tap.

WHAT GRADINO FINDS
- tilted horizon (in degrees)
- too dark or too bright (in stops)
- face in shadow
- colour cast (too blue, too warm)
- blurry – honestly marked as “better pick another photo”, no invented detail

TEST STRIP INSTEAD OF SLIDERS
Five steps side by side, like a darkroom test strip. Tap the best one – done. No sliders, no expertise.

FIX ALL
One tap straightens the horizon and fixes light and shadows. Gradino never changes colour on its own: colour is a matter of taste, you pick it in the strip.

BATCHES
Up to 50 photos of a series at once (holiday, party, club). Every photo gets its own check. What needs attention comes first.

YOUR ORIGINAL STAYS
Gradino always saves a new copy. The archive shows before and after.

PRIVATE
Your iPhone does the checking and fixing itself. No account, no upload, no ads, no tracking.

FREE AND FULL
Free: 5 checks per week, no watermark. Gradino Full: unlimited plus batches – monthly, yearly or a one-time purchase. You see prices before buying; cancel anytime in iPhone Settings.
```

## Français (FR)

| Feld | Grenze | Text | Zeichen |
|---|---|---|---|
| Name | 30 | Gradino | 7 |
| Untertitel | 30 | Vérifie ta photo, corrige-la | 28 |
| Werbetext | 170 | Gradino te dit ce qui ne va pas sur ta photo – penchée, trop sombre, visage dans l’ombre – et la corrige d’un geste. Tout sur l’iPhone, sans compte. | 148 |
| Stichwörter | 100 | photo,retouche,horizon,redresser,éclaircir,exposition,dominante,flou,corriger,série,éditeur | 91 |

### Beschreibung (FR, 1237 Zeichen)

```text
Gradino te dit en quelques secondes ce qui ne va pas sur une photo et la corrige d’un geste.

CE QUE GRADINO TROUVE
- horizon penché (en degrés)
- trop sombre ou trop claire (en diaphragmes)
- visage dans l’ombre
- dominante de couleur (trop bleue, trop chaude)
- flou – signalé honnêtement « mieux vaut une autre photo », sans détails inventés

BANDE D’ESSAI AU LIEU DE CURSEURS
Cinq niveaux côte à côte, comme en chambre noire. Tu touches le plus beau – c’est fait.

TOUT CORRIGER
Un geste redresse l’horizon et corrige lumière et ombres. Gradino ne change jamais la couleur sans te demander : tu la choisis dans la bande d’essai.

SÉRIES
Jusqu’à 50 photos d’une série à la fois. Chaque photo a son propre diagnostic. Ce qui demande ton attention vient en premier.

TON ORIGINAL RESTE
Gradino enregistre toujours une nouvelle copie. L’archive montre avant et après.

PRIVÉ
Ton iPhone fait lui-même le diagnostic et la correction. Pas de compte, pas d’envoi, pas de publicité, pas de suivi.

GRATUIT ET COMPLET
Gratuit : 5 diagnostics par semaine, sans filigrane. Gradino Complet : illimité et séries – abonnement mensuel, annuel ou achat unique. Tu vois les prix avant l’achat ; résiliation à tout moment dans les réglages de l’iPhone.
```

## Español (ES)

| Feld | Grenze | Text | Zeichen |
|---|---|---|---|
| Name | 30 | Gradino | 7 |
| Untertitel | 30 | Revisa tu foto, arréglala ya | 28 |
| Werbetext | 170 | Gradino te dice qué falla en tu foto – torcida, oscura, cara en sombra – y la arregla con un toque. Todo en tu iPhone, sin cuenta. | 130 |
| Stichwörter | 100 | foto,editar,horizonte,enderezar,aclarar,exposición,dominante,borrosa,corregir,lote,editor | 89 |

### Beschreibung (ES, 1178 Zeichen)

```text
Gradino te dice en segundos qué falla en una foto y la arregla con un toque.

LO QUE GRADINO ENCUENTRA
- horizonte torcido (en grados)
- demasiado oscura o clara (en pasos)
- cara en sombra
- dominante de color (demasiado azul, demasiado cálida)
- borrosa – marcada con honestidad como «mejor elige otra foto», sin inventar detalles

TIRA DE PRUEBA EN LUGAR DE REGULADORES
Cinco niveles uno al lado del otro, como en el cuarto oscuro. Tocas el mejor y listo.

ARREGLAR TODO
Un toque endereza el horizonte y corrige luz y sombras. Gradino nunca cambia el color sin preguntar: lo eliges tú en la tira.

SERIES
Hasta 50 fotos de una serie a la vez. Cada foto recibe su propio diagnóstico. Lo que necesita atención aparece primero.

TU ORIGINAL SE QUEDA
Gradino siempre guarda una copia nueva. El archivo muestra antes y después.

PRIVADO
Tu iPhone hace el diagnóstico y la corrección. Sin cuenta, sin subir nada, sin anuncios, sin rastreo.

GRATIS Y COMPLETO
Gratis: 5 diagnósticos por semana, sin marca de agua. Gradino Completo: ilimitado y series, con suscripción mensual, anual o compra única. Ves los precios antes de comprar; cancela cuando quieras en los ajustes del iPhone.
```

## Italiano (IT)

| Feld | Grenze | Text | Zeichen |
|---|---|---|---|
| Name | 30 | Gradino | 7 |
| Untertitel | 30 | Controlla la foto, sistemala | 28 |
| Werbetext | 170 | Gradino ti dice cosa non va nella tua foto – storta, scura, volto in ombra – e la sistema con un tocco. Tutto sull’iPhone, senza account. | 137 |
| Stichwörter | 100 | foto,modifica,orizzonte,raddrizzare,schiarire,esposizione,dominante,sfocata,correggere,serie | 92 |

### Beschreibung (IT, 1166 Zeichen)

```text
Gradino ti dice in pochi secondi cosa non va in una foto e la sistema con un tocco.

COSA TROVA GRADINO
- orizzonte storto (in gradi)
- troppo scura o troppo chiara (in stop)
- volto in ombra
- dominante di colore (troppo blu, troppo calda)
- sfocata – indicata onestamente come «meglio un’altra foto», senza dettagli inventati

PROVINO INVECE DEI CURSORI
Cinque livelli affiancati, come nella camera oscura. Tocchi il migliore ed è fatta.

SISTEMA TUTTO
Un tocco raddrizza l’orizzonte e corregge luce e ombre. Gradino non cambia mai il colore senza chiedere: lo scegli tu nel provino.

SERIE
Fino a 50 foto di una serie insieme. Ogni foto ha la sua diagnosi. Ciò che richiede attenzione viene prima.

IL TUO ORIGINALE RESTA
Gradino salva sempre una nuova copia. L’archivio mostra prima e dopo.

PRIVATO
Diagnosi e correzione le fa il tuo iPhone. Nessun account, nessun caricamento, niente pubblicità, nessun tracciamento.

GRATIS E COMPLETO
Gratis: 5 diagnosi a settimana, senza filigrana. Gradino Completo: illimitato e serie, con abbonamento mensile, annuale o acquisto unico. Vedi i prezzi prima dell’acquisto; disdici quando vuoi nelle impostazioni dell’iPhone.
```

## Português (PT)

| Feld | Grenze | Text | Zeichen |
|---|---|---|---|
| Name | 30 | Gradino | 7 |
| Untertitel | 30 | Verifica a foto e corrige-a | 27 |
| Werbetext | 170 | O Gradino diz-te o que está mal na tua foto – torta, escura, rosto na sombra – e corrige-a com um toque. Tudo no iPhone, sem conta. | 131 |
| Stichwörter | 100 | foto,editar,horizonte,endireitar,clarear,exposição,dominante,desfocada,corrigir,série,editor | 92 |

### Beschreibung (PT, 1166 Zeichen)

```text
O Gradino diz-te em segundos o que está mal numa foto e corrige-a com um toque.

O QUE O GRADINO ENCONTRA
- horizonte torto (em graus)
- demasiado escura ou clara (em pontos)
- rosto na sombra
- dominante de cor (demasiado azul, demasiado quente)
- desfocada – assinalada com honestidade como «melhor escolher outra foto», sem detalhes inventados

TIRA DE TESTE EM VEZ DE CONTROLOS
Cinco níveis lado a lado, como na câmara escura. Tocas no melhor e pronto.

CORRIGIR TUDO
Um toque endireita o horizonte e corrige luz e sombras. O Gradino nunca muda a cor sem perguntar: és tu que a escolhes na tira.

SÉRIES
Até 50 fotos de uma série de uma vez. Cada foto tem o seu próprio diagnóstico. O que precisa de atenção aparece primeiro.

O TEU ORIGINAL FICA
O Gradino guarda sempre uma cópia nova. O arquivo mostra antes e depois.

PRIVADO
O teu iPhone faz o diagnóstico e a correção. Sem conta, sem envio, sem anúncios, sem rastreio.

GRÁTIS E COMPLETO
Grátis: 5 diagnósticos por semana, sem marca de água. Gradino Completo: ilimitado e séries, com assinatura mensal, anual ou compra única. Vês os preços antes de comprar; cancela quando quiseres nas definições do iPhone.
```

## Nederlands (NL)

| Feld | Grenze | Text | Zeichen |
|---|---|---|---|
| Name | 30 | Gradino | 7 |
| Untertitel | 30 | Foto checken, met 1 tik goed | 28 |
| Werbetext | 170 | Gradino zegt wat er mis is met je foto – scheef, te donker, gezicht in de schaduw – en maakt het met één tik goed. Alles op je iPhone, zonder account. | 150 |
| Stichwörter | 100 | foto,bewerken,horizon,rechtzetten,oplichten,belichting,kleurzweem,onscherp,corrigeren,reeks | 91 |

### Beschreibung (NL, 1155 Zeichen)

```text
Gradino zegt je binnen seconden wat er mis is met een foto en maakt het met één tik goed.

WAT GRADINO VINDT
- scheve horizon (in graden)
- te donker of te licht (in stops)
- gezicht in de schaduw
- kleurzweem (te blauw, te warm)
- onscherp – eerlijk gemeld als „neem liever een andere foto”, zonder verzonnen details

PROEFSTROOK IN PLAATS VAN SCHUIFJES
Vijf stappen naast elkaar, zoals in de donkere kamer. Tik de mooiste aan – klaar.

ALLES GOEDZETTEN
Eén tik zet de horizon recht en verbetert licht en schaduw. Gradino verandert nooit ongevraagd de kleur: die kies je zelf in de proefstrook.

REEKSEN
Tot 50 foto’s van een reeks tegelijk. Elke foto krijgt een eigen check. Wat aandacht nodig heeft, staat bovenaan.

JE ORIGINEEL BLIJFT
Gradino bewaart altijd een nieuwe kopie. Het archief toont voor en na.

PRIVÉ
Je iPhone doet de check en de correctie zelf. Geen account, geen upload, geen reclame, geen tracking.

GRATIS EN VOLLEDIG
Gratis: 5 checks per week, zonder watermerk. Gradino Volledig: onbeperkt en reeksen – maand- of jaarabonnement of eenmalige aankoop. Je ziet de prijzen vóór de aankoop; opzeggen kan altijd in de iPhone-instellingen.
```

## Polski (PL)

| Feld | Grenze | Text | Zeichen |
|---|---|---|---|
| Name | 30 | Gradino | 7 |
| Untertitel | 30 | Sprawdź i popraw zdjęcie | 24 |
| Werbetext | 170 | Gradino mówi, co jest nie tak ze zdjęciem – krzywe, za ciemne, twarz w cieniu – i poprawia je jednym dotknięciem. Wszystko na iPhonie, bez konta. | 145 |
| Stichwörter | 100 | zdjęcie,edycja,horyzont,prostowanie,rozjaśnij,ekspozycja,dominanta,nieostre,popraw,seria | 88 |

### Beschreibung (PL, 1149 Zeichen)

```text
Gradino w kilka sekund mówi, co jest nie tak ze zdjęciem, i poprawia je jednym dotknięciem.

CO ZNAJDUJE GRADINO
- krzywy horyzont (w stopniach)
- za ciemne lub za jasne (w działkach)
- twarz w cieniu
- dominanta barwna (za niebieskie, za ciepłe)
- nieostre – uczciwie oznaczone jako „lepiej wybierz inne zdjęcie”, bez wymyślonych szczegółów

PASEK PRÓBNY ZAMIAST SUWAKÓW
Pięć stopni obok siebie, jak w ciemni. Dotykasz najładniejszego – gotowe.

POPRAW WSZYSTKO
Jedno dotknięcie prostuje horyzont i poprawia światło oraz cienie. Gradino nigdy nie zmienia koloru bez pytania: wybierasz go sam w pasku próbnym.

SERIE
Do 50 zdjęć z serii naraz. Każde zdjęcie dostaje własną ocenę. To, co wymaga uwagi, jest na początku.

TWÓJ ORYGINAŁ ZOSTAJE
Gradino zawsze zapisuje nową kopię. Archiwum pokazuje przed i po.

PRYWATNIE
Ocenę i poprawki wykonuje sam iPhone. Bez konta, bez wysyłania, bez reklam, bez śledzenia.

ZA DARMO I PEŁNA WERSJA
Za darmo: 5 ocen tygodniowo, bez znaku wodnego. Gradino Pełna: bez limitu i serie – abonament miesięczny, roczny lub jednorazowy zakup. Ceny widzisz przed zakupem; anulujesz w każdej chwili w ustawieniach iPhone’a.
```
## Hinweis für die Apple-Prüfung (App Review Notes, EN) – gegen Regel 4.3

```text
Gradino is not a general photo or video editor. It answers one question: "What is wrong with this photo?"
It measures the photo on-device (Vision + Core Image): horizon tilt in degrees, exposure in stops, face in shadow, colour cast and blur,
lists each finding, and fixes the repairable ones in one tap. Instead of sliders, a five-step "test strip" lets the user choose the strength.
Blurry photos are flagged honestly and never "enhanced". Nothing is uploaded: no account, no server, no analytics.
How to test: open the app, tap "Try with a sample photo" on the first screen (works without photo access and without a purchase).
Batches (up to 50 photos) are part of Gradino Full; the paywall shows prices, the free weekly limit and a restore button.
```
