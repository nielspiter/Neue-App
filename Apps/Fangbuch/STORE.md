# Fangbuch: Store-Paket (Entwurf, Stand 31.12.2026)

> **Name ab 14.12.2026: Finmetra** (Name Runde 2, blind: Astra Platz 1 mit 27/30, Claude Platz 2 mit 24/30, zusammen vorn; `marke/NAME.md`). „Fangbuch“ bleibt im Deutschen das Wort für das Tagebuch in der App. Markenprüfung offen (koordination/HUERDEN.md).

Inhalt: Regeln, Store-Text in acht Sprachen (Deutsch, English UK, Français, Español, Italiano, Português PT, Nederlands, Polski),
Abo-Angaben mit Preisvorschlag, Store-Bilder, Hinweise für die Apple-Prüfung, offene Punkte. Nichts hiervon ist eingereicht.
Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.

Grundlage: `APP.md`, `SOLL.md`, `LEITBILD.md` (Stand 14.12.2026), `Sources/Recipe.swift`, `Sources/Rules.swift`,
`Sources/CatchWeather.swift`, `project.yml`, `Resources/de.lproj/Localizable.strings`, `docs/fangbuch/privacy.html`.

Regeln für diesen Text:
- Art und Länge heißen überall „Schätzung“ bzw. „ca.“. Immer dazu: „bitte nachmessen“.
- Stand der Regel-Tabellen (30.12.2026, `RegionTable.proofs`, `Tests/LieferstandTests.swift`): Bayern, Hessen, Niedersachsen und
  Nordrhein-Westfalen sind mit dem amtlichen Text verglichen (95 von 119 Einträgen), Baden-Württemberg nicht. Der Text sagt „verglichen“,
  nie „amtlich“ oder „garantiert“. Erinnerungen gibt es nur für verglichene Schonzeiten, also nicht in Baden-Württemberg.
- Schonmaß und Schonzeit nur für diese fünf Bundesländer (Tabellen in `Sources/Rules.swift`). Immer „ohne Gewähr, keine Erlaubnis,
  Gewässerordnung geht vor“. Andere Bundesländer, Österreich, die Schweiz und alle anderen Länder: „Regeln nicht geprüft“.
- In den Texten für andere Länder steht ausdrücklich, dass es Regel-Tabellen derzeit nur für fünf deutsche Bundesländer gibt
  und was dort trotzdem geht (Fangbuch, Art-Schätzung, Messbrett, Statistik).
- Die Regel kommt aus der Tabelle auf dem iPhone, nie von der KI. So steht es auch im Text.
- Datenschutz nie pauschal „alles bleibt auf dem iPhone“: Das Fangbuch wird nur auf dem iPhone gespeichert; zur Auswertung gehen
  eine verkleinerte Kopie des Fotos ohne Standort- und Kameradaten, Sprache, Bundesland oder Land, Zielfische und eine freiwillige
  Notiz über den Vermittler an den KI-Dienst (derzeit OpenAI). Getrennt davon das Wetter zum Fang (siehe nächster Punkt).
- Standort: Die Karte der eigenen Fangplätze zeigt nur eigene Fänge (Ort auf etwa 1 km gerundet) auf Apple-Karten; Fänge und Nadeln
  verlassen das iPhone nicht. Der KI-Dienst bekommt nie einen Standort. **Aber** die App fragt für das
  Wetter zum Fang nach der Standort-Freigabe „beim Benutzen“ und sendet beim Speichern einmal den auf etwa 1 km gerundeten Ort an
  Apples Wetterdienst (`CatchWeather.swift`, `project.yml`). Deshalb steht im Store-Text **nicht** „kein Standort-Zugriff“,
  sondern genau dieser Satz. Siehe Offene Punkte Nr. 2.
- Keine Community, keine fremden Fänge: das wird als „privat“ gesagt, ohne andere Apps zu nennen.
- Keine Konkurrenten- oder Markennamen, weder im Text noch in Stichwörtern noch in Bildern (Richtlinie 2.3.7). Fischarten sind
  keine Marken. OpenAI wird nur im Datenschutz-Satz genannt, weil die App es in der Zustimmung auch nennt.
- Keine festen Euro-Beträge im Store-Text. Preisvorschlag steht nur unter „Abo-Angaben“ und ist als Vorschlag markiert.
- Kein „unbegrenzt“ für die Bestimmung per Foto: Seit 16.12.2026 gilt die faire Obergrenze (`Sources/FairCap.swift`, vorläufig
  25 am Tag und 150 im Monat, Testwoche 10 am Tag und 30 insgesamt). Der Store-Text nennt diese Zahlen; ändert der Inhaber sie,
  hier in allen acht Sprachen mitändern. „Ohne Grenze“ gilt nur für Eintragen ohne Foto und die Regel-Tabelle (laufen ohne KI).
- Gratis-Fänge und Testtage getrennt nennen: 3 Fänge gratis ohne Ablaufdatum; Testzeit nur beim Jahresabo, laut Code 7 Tage.
- Stichwörter: höchstens 100 Zeichen, Kommas ohne Leerzeichen, kein Wort aus Name oder Untertitel derselben Sprache, keine
  fremden App- oder Markennamen.
- Du-Form in allen Sprachen (FR tu, ES tú, IT tu, PT tu, NL je, PL ty).

Den Store-Namen legt der Inhaber in App Store Connect fest. Zeichenzahlen in Klammern sind am 31.12.2026 maschinell nachgezählt
(Name und Untertitel höchstens 30, Werbetext höchstens 170, Beschreibung höchstens 4000, Stichwörter höchstens 100).

## Deutsch

**Name, Vorschlag (26):** Finmetra: Fische bestimmen

**Untertitel (25):** Fangtagebuch mit Schonmaß

**Werbetext (155):** Fang fotografieren, Art und Länge als Schätzung sehen, Schonmaß aus der Tabelle auf dem Messbrett. Dein Fangbuch bleibt privat. Kein Konto, kein Wochenabo.

**Beschreibung (3986 Zeichen):**

Finmetra ist dein privates Fangtagebuch. Du fotografierst deinen Fang, Finmetra schätzt Art und Länge und zeigt dir auf einem digitalen Messbrett, wie die Länge zum Schonmaß aus der Tabelle deines Bundeslands steht. Dann trägst du den Fang mit Gewässer und Köder ein.

SO GEHT'S
• Foto machen: Fisch flach und seitlich hinlegen, am besten mit Maßband daneben. Ohne Bezug im Bild schätzt Finmetra keine Länge.
• Ergebnis ansehen: Art und Länge sind Schätzungen aus dem Foto. Ähnliche Arten nennt die App mit dem Merkmal, an dem du sie unterscheidest. Stimmt die Art nicht, wählst du die richtige.
• Nachmessen: Trag die selbst gemessene Länge ein, die Einordnung rechnet sofort neu.
• Eintragen: Gewässer, Köder, entnommen oder zurückgesetzt.

SCHONMASS UND SCHONZEIT
• Tabellen für Bayern, Baden-Württemberg, Hessen, Niedersachsen und Nordrhein-Westfalen mit Verweis auf die amtliche Quelle. Die Werte sind mit dem amtlichen Text verglichen, nur für Baden-Württemberg noch nicht. Prüfe sie vor der Entscheidung beim Amt. Für Bodensee und Küste gibt es keine Auskunft. Die Regel kommt aus der Tabelle auf deinem iPhone, nicht von der KI.
• Finmetra warnt, wenn dein Fisch laut Tabelle untermaßig ist, Schonzeit hat oder ganzjährig geschont ist.
• Für die übrigen Bundesländer, Österreich und die Schweiz steht „Regeln nicht geprüft“. Fangbuch, Rekorde und Statistik gehen dort trotzdem.
• Auf Wunsch Erinnerung an Schonzeiten deiner Zielfische (nicht in Baden-Württemberg).
• Eigene Vereins- oder Gewässerregel eintragen; die strengere zählt.
• Alles ohne Gewähr und keine Erlaubnis: Gewässerordnung und Erlaubnisschein gehen vor.

DEIN FANGBUCH
• Fänge nach Angeltagen mit Gewässer, Köder und Wetter, Filter nach Art, alles nachträglich änderbar.
• Persönliche Rekorde je Art (nur mit gemessener Länge) und Köder-Statistik: was bei dir wirklich fängt.
• Beißzeit aus deinen eigenen Fängen, nach Tageszeit und Luftdruck. Keine erfundene Vorhersage.
• Fangliste je Jahr, Gewässer und Art zum Teilen, zum Beispiel für die Fangmeldung beim Verein. Dazu Tabelle und Sicherungsdatei.
• Gewässer und Köder einmal eintragen, jeder Fang des Tages übernimmt sie.
• Karte deiner Fangplätze, nur für dich: Nadeln aus eigenen Fängen, auf etwa 1 km gerundet.
• Kein Netz? Trag den Fang von Hand ein, die Regeln sind dabei.

GUT ZU WISSEN
• Kein Konto, keine Werbung, kein Tracking, keine Community. Dein Fangbuch wird nur auf deinem iPhone gespeichert.
• Zur Auswertung geht nach deiner Zustimmung eine verkleinerte Kopie des Fotos ohne Standort- und Kameradaten, dazu Sprache, Bundesland oder Land, deine Zielfische und eine freiwillige Notiz, über unseren Vermittler an einen KI-Dienst (derzeit OpenAI). Wir speichern nichts davon; der KI-Dienst kann Anfragen kurz vorhalten. Gewässername und Standort gehen nicht mit.
• Wetter zum Fang: Erlaubst du es, geht beim Speichern einmal der ungefähre Ort (auf etwa 1 km gerundet) an Apples Wetterdienst. Ohne Erlaubnis trägst du das Wetter selbst ein.
• Fisch schonend behandeln: kurz an der Luft, untermaßige Fische schnell zurücksetzen.

PREMIUM
• Ohne Abo: 3 Fänge bestimmst du gratis, ohne Ablaufdatum. Fangbuch, Rekorde, Köder-Statistik und Fangliste bleiben immer frei.
• Mit Abo bestimmst du bis zu 25 Fänge am Tag und 150 im Monat per Foto, mit Messbrett und Regel-Tabelle (in der Testwoche bis zu 10 am Tag, 30 insgesamt). Eintragen ohne Foto mit Regel-Tabelle geht ohne Grenze.
• Zwei klare Preise: jährlich (für neue Abonnenten 7 Tage gratis) oder monatlich. Kein Wochenabo, keine Zusatzkäufe. Den Preis in deinem Land und den Tag der ersten Abbuchung siehst du vor dem Kauf in der App.
• Das Abo verlängert sich automatisch, wenn du nicht mindestens 24 Stunden vor Ablauf kündigst. Kündigen: iPhone-Einstellungen, dein Name, Abonnements. Die Zahlung läuft über dein Apple-Konto.
• Nutzungsbedingungen: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Datenschutz: https://nielspiter.github.io/Neue-App/fangbuch/privacy.html

**Stichwörter (99):** angeln,angler,hecht,zander,barsch,karpfen,forelle,schonzeit,köder,messbrett,fangmeldung,aal,schleie

Nicht in den Stichwörtern, weil schon in Name oder Untertitel: Fische, bestimmen, Fangtagebuch, Schonmaß.

**Neu in dieser Version (181):** Erste Version: Fang fotografieren, Art und Länge als Schätzung, Messbrett mit Schonmaß-Tabellen für fünf Bundesländer, privates Fangbuch mit Rekorden, Köder-Statistik und Fangliste.

## English (UK)

**Name, proposal (29):** Finmetra: Fish ID & Catch Log

**Subtitle (29):** Species and size from a photo

**Promotional text (139):** Snap your catch, see species and length as an estimate on a digital measuring board and keep a private logbook. No account, no weekly plan.

**Description (3860):**

Finmetra is your private fishing diary. Photograph your catch and Finmetra estimates species and length, shows them on a digital measuring board and saves the catch with water and bait in your own logbook.

HOW IT WORKS
• Take a photo: lay the fish flat and side-on, ideally next to a tape measure. Without a reference in the picture, Finmetra won't guess a length.
• Check the result: species and length are estimates from the photo. Look-alike species come with the feature that tells them apart. Wrong species? Pick the right one.
• Measure it yourself: enter the length you measured and the result updates straight away. Please always measure before you decide.
• Log it: water, bait, kept or released.

SIZE LIMITS AND CLOSED SEASONS
Rule tables currently cover five German states only: Bavaria, Baden-Württemberg, Hesse, Lower Saxony and North Rhine-Westphalia, with a link to the official source. For four of them the values have been compared with the official text, for Baden-Württemberg not yet, and the app says so. Check with the authority before you decide. The app warns you when the table says a fish is undersized, in closed season or protected. The rule comes from the table on your iPhone, never from the AI. Everywhere else the app shows "Rules not checked yet", while catch log, species estimate, measuring board and statistics work as usual. If you like, the app reminds you of closed seasons for your target fish (not in Baden-Württemberg). You can add your own club or water rule. Always without guarantee and not a permit: your local rules and licence come first.

YOUR LOGBOOK
• Catches by fishing day with water, bait and weather, filter by species, edit any time.
• Personal bests per species (measured length only) and bait statistics: what really works for you.
• Bite times from your own catches by time of day and air pressure. No made-up forecast.
• A yearly catch list per water and species to share, e.g. for your club return.
• Enter water and bait once and every catch that day picks them up.
• Map of your spots: pins only from your own catches with a place, rounded to about 1 km. Nobody else sees them.
• No signal at the water? Log the catch without photo ID; the rule table is on your iPhone.

GOOD TO KNOW
• No account, no ads, no tracking, no community. Your logbook is stored only on your iPhone.
• For the analysis, with your consent, a resized copy of the photo without location or camera data is sent with language, region, target species and an optional note through our relay to an AI service (currently OpenAI). We store none of it; the AI service may keep requests briefly. Water names and location are not sent.
• Weather for a catch: if you allow it, the approximate location (rounded to about 1 km) is sent once to Apple's weather service when you save. Otherwise you enter the weather yourself.
• Treat the fish with care: keep it out of the water as briefly as possible and return undersized fish quickly.

PREMIUM
• Free: identify 3 catches, no expiry. Logbook, records, bait statistics and catch list stay free for good.
• With a subscription you can identify up to 25 catches a day and 150 a month by photo, with measuring board and rule table (during the trial week up to 10 a day, 30 in total). Logging without a photo, with the rule table, has no limit.
• Two clear prices: yearly (7 days free for new subscribers) or monthly. No weekly plan, no add-ons. You see the price for your country and the date of the first charge before you buy.
• The subscription renews automatically unless cancelled at least 24 hours before the end of the period. Cancel in iPhone Settings, your name, Subscriptions. Payment is charged to your Apple account.
• Terms of use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy policy: https://nielspiter.github.io/Neue-App/fangbuch/privacy.html

**Keywords (97):** fishing,angler,angling,pike,perch,carp,trout,zander,bait,lure,diary,journal,measure,coarse,record

Not in the keywords because already in name or subtitle: Finmetra, fish, ID, catch, log, species, size, photo.

**What's new (181):** First release: photograph your catch, get species and length as an estimate, a measuring board, rule tables for five German states and a private logbook with records and bait stats.

## Français

**Nom, proposition (26):** Finmetra : carnet de pêche

**Sous-titre (26):** Identifier, mesurer, noter

**Texte promotionnel (148):** Photographie ta prise : espèce et longueur estimées sur une réglette numérique, puis tout dans ton carnet privé. Sans compte, sans abonnement hebdo.

**Description (3962):**

Finmetra est ton carnet de pêche privé. Tu photographies ta prise, l'app estime l'espèce et la longueur, les affiche sur une réglette numérique et range la prise dans ton carnet, avec le plan d'eau et l'appât.

COMMENT ÇA MARCHE
• Prends une photo : poisson à plat, de profil, idéalement à côté d'un mètre ruban. Sans repère dans l'image, Finmetra n'estime pas de longueur.
• Regarde le résultat : espèce et longueur sont des estimations. Les espèces qui se ressemblent sont signalées avec le détail qui les distingue. Espèce fausse ? Choisis la bonne.
• Mesure toi-même : saisis la longueur mesurée, le résultat se met à jour aussitôt. Mesure toujours avant de décider.
• Note-la : plan d'eau, appât, gardée ou relâchée.

TAILLES ET PÉRIODES DE FERMETURE
Pour l'instant, les tableaux de règles ne couvrent que cinq Länder allemands : Bavière, Bade-Wurtemberg, Hesse, Basse-Saxe et Rhénanie-du-Nord-Westphalie, avec un lien vers la source officielle. Les valeurs ont été comparées au texte officiel, sauf pour le Bade-Wurtemberg. Vérifie auprès des autorités avant de décider. L'app t'avertit si, selon le tableau, le poisson est trop petit, en période de fermeture ou protégé. La règle vient du tableau sur ton iPhone, jamais de l'IA. Partout ailleurs, l'app affiche « règles non vérifiées » ; le reste fonctionne normalement. Si tu veux, l'app te rappelle les fermetures de tes espèces cibles (sauf Bade-Wurtemberg). Tu peux ajouter la règle de ton club ou de ton plan d'eau. Sans garantie et sans valeur d'autorisation : la réglementation locale et ta carte de pêche priment.

TON CARNET
• Prises par journée de pêche avec plan d'eau, appât et météo, filtre par espèce, modifiables à tout moment.
• Records personnels par espèce (longueur mesurée uniquement) et statistiques d'appâts : ce qui marche vraiment chez toi.
• Heures de touche tirées de tes propres prises, selon l'heure et la pression. Aucune prévision inventée.
• Bilan annuel par plan d'eau et par espèce, à partager.
• Plan d'eau et appât saisis une fois, chaque prise du jour les reprend.
• Carte de tes coins, rien que pour toi (lieu arrondi à environ 1 km).
• Pas de réseau ? Note la prise sans photo.

BON À SAVOIR
• Pas de compte, pas de pub, pas de pistage, pas de communauté. Ton carnet est enregistré uniquement sur ton iPhone.
• Pour l'analyse, avec ton accord, une copie réduite de la photo sans données de lieu ni d'appareil est envoyée avec la langue, la région, tes espèces cibles et une note facultative, via notre relais, à un service d'IA (actuellement OpenAI). Nous ne conservons rien ; le service d'IA peut garder les requêtes peu de temps. Ni le nom du plan d'eau ni ta position ne sont envoyés.
• Météo de la prise : si tu l'autorises, la position approximative (arrondie à environ 1 km) est envoyée une fois au service météo d'Apple à l'enregistrement. Sinon, tu saisis la météo toi-même.
• Ménage le poisson : le moins longtemps possible hors de l'eau, remise à l'eau rapide des poissons trop petits.

PREMIUM
• Gratuit : 3 prises identifiées, sans date limite. Carnet, records, statistiques d'appâts et bilan restent gratuits.
• Avec l'abonnement, tu identifies par photo jusqu'à 25 prises par jour et 150 par mois, avec réglette et tableau des règles (pendant la semaine d'essai, jusqu'à 10 par jour et 30 au total). La saisie sans photo, avec le tableau des règles, reste sans limite.
• Deux prix clairs : annuel (7 jours offerts aux nouveaux abonnés) ou mensuel. Pas d'abonnement hebdomadaire, pas d'achats en plus. Le prix dans ton pays et la date du premier prélèvement s'affichent avant l'achat.
• L'abonnement se renouvelle automatiquement sauf résiliation au moins 24 heures avant la fin de la période. Résilier : Réglages de l'iPhone, ton nom, Abonnements. Paiement via ton compte Apple.
• Conditions d'utilisation : https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Confidentialité : https://nielspiter.github.io/Neue-App/fangbuch/privacy.html

**Mots-clés (97):** pêcheur,poisson,brochet,sandre,perche,carpe,truite,leurre,appât,espèce,taille,prise,record,maille

Pas dans les mots-clés car déjà dans le nom ou le sous-titre : Finmetra, carnet, pêche, identifier, mesurer, noter.

**Nouveautés (175):** Première version : photo de la prise, espèce et longueur estimées, réglette numérique, règles pour cinq Länder allemands et carnet privé avec records et statistiques d'appâts.

## Español

**Nombre, propuesta (25):** Finmetra: diario de pesca

**Subtítulo (30):** Identifica y mide tus capturas

**Texto promocional (146):** Haz una foto a tu captura: especie y longitud estimadas sobre una regla digital y todo en tu diario privado. Sin cuenta y sin suscripción semanal.

**Descripción (3910):**

Finmetra es tu diario de pesca privado. Fotografías la captura, la app estima especie y longitud, te las muestra sobre una regla digital y guarda la captura con el lugar de pesca y el cebo.

ASÍ FUNCIONA
• Haz la foto: el pez tumbado y de lado, mejor junto a una cinta métrica. Sin referencia en la imagen, Finmetra no estima la longitud.
• Mira el resultado: especie y longitud son estimaciones a partir de la foto. Las especies parecidas aparecen con el rasgo que las distingue. ¿No es esa especie? Elige la correcta.
• Mide tú: introduce la longitud medida y el resultado se actualiza al momento. Mide siempre antes de decidir.
• Anótala: lugar de pesca, cebo, sacrificada o devuelta al agua.

TALLAS MÍNIMAS Y VEDAS
De momento, las tablas de normas solo cubren cinco estados federados alemanes: Baviera, Baden-Wurtemberg, Hesse, Baja Sajonia y Renania del Norte-Westfalia, con enlace a la fuente oficial. En cuatro de ellos los valores se han comparado con el texto oficial, en Baden-Wurtemberg todavía no, y la app lo indica. Compruébalo con la autoridad antes de decidir. La app te avisa si, según la tabla, el pez no da la talla, está en veda o está protegido. La norma sale de la tabla de tu iPhone, nunca de la IA. En el resto de lugares la app muestra «normas sin comprobar»; el diario, la estimación de especie, la regla digital y las estadísticas funcionan igual. Si quieres, la app te recuerda las vedas de tus especies objetivo (no en Baden-Wurtemberg). Puedes añadir la norma de tu club o de tu coto. Sin garantía y sin valor de permiso: mandan la normativa local y tu licencia.

TU DIARIO
• Capturas por jornada con lugar, cebo y tiempo, filtro por especie, editables cuando quieras.
• Récords personales por especie (solo con longitud medida) y estadística de cebos: lo que de verdad te funciona.
• Horas de picada según tus propias capturas, por hora del día y presión. Ninguna previsión inventada.
• Resumen anual por lugar y especie para compartir.
• Anota lugar y cebo una vez y cada captura del día los recoge.
• Mapa de tus puestos: solo tus capturas con ubicación, redondeada a 1 km aproximadamente. Nadie más lo ve.
• ¿Sin cobertura? Registra la captura sin foto; la tabla de normas está en tu iPhone.

BUENO SABER
• Sin cuenta, sin anuncios, sin rastreo, sin comunidad. Tu diario se guarda solo en tu iPhone.
• Para el análisis, con tu permiso, se envía una copia reducida de la foto sin datos de ubicación ni de cámara, junto con idioma, región, especies objetivo y una nota opcional, a través de nuestro intermediario a un servicio de IA (ahora OpenAI). No guardamos nada; el servicio de IA puede conservar las peticiones poco tiempo. El nombre del lugar y tu ubicación no se envían.
• Tiempo de la captura: si lo permites, al guardar se envía una vez la ubicación aproximada (redondeada a 1 km) al servicio meteorológico de Apple. Si no, anotas el tiempo tú.
• Cuida al pez: el menor tiempo posible fuera del agua y devuelve rápido los que no dan la talla.

PREMIUM
• Gratis: 3 capturas identificadas, sin caducidad. Diario, récords, estadística de cebos y resumen siguen gratis.
• Con la suscripción identificas por foto hasta 25 capturas al día y 150 al mes, con regla digital y tabla de normas (en la semana de prueba, hasta 10 al día y 30 en total). Registrar sin foto, con la tabla de normas, no tiene límite.
• Dos precios claros: anual (7 días gratis para nuevos suscriptores) o mensual. Sin suscripción semanal ni compras extra. Antes de comprar ves el precio de tu país y la fecha del primer cargo.
• La suscripción se renueva automáticamente salvo que la canceles al menos 24 horas antes de que termine el periodo. Cancelar: Ajustes del iPhone, tu nombre, Suscripciones. El pago se carga a tu cuenta de Apple.
• Condiciones de uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacidad: https://nielspiter.github.io/Neue-App/fangbuch/privacy.html

**Palabras clave (93):** pescador,pez,peces,lucio,lucioperca,perca,carpa,trucha,cebo,señuelo,especie,talla,récord,veda

No están en las palabras clave porque ya figuran en nombre o subtítulo: Finmetra, diario, pesca, identifica, mide, capturas.

**Novedades (169):** Primera versión: foto de la captura, especie y longitud estimadas, regla digital, normas para cinco estados alemanes y diario privado con récords y estadística de cebos.

## Italiano

**Nome, proposta (25):** Finmetra: diario di pesca

**Sottotitolo (29):** Riconosci e misura le catture

**Testo promozionale (148):** Fotografa la cattura: specie e lunghezza stimate su un metro digitale e tutto nel tuo diario privato. Senza account e senza abbonamento settimanale.

**Descrizione (3973):**

Finmetra è il tuo diario di pesca privato. Fotografi la cattura, l'app stima specie e lunghezza, te le mostra su un metro digitale e salva la cattura con spot ed esca.

COME FUNZIONA
• Scatta la foto: pesce disteso e di lato, meglio accanto a un metro. Senza un riferimento nell'immagine Finmetra non stima la lunghezza.
• Guarda il risultato: specie e lunghezza sono stime dalla foto. Le specie simili compaiono con il dettaglio che le distingue. Specie sbagliata? Scegli quella giusta.
• Misura tu: inserisci la lunghezza misurata e il risultato si aggiorna subito. Misura sempre prima di decidere.
• Registra: spot, esca, trattenuto o rilasciato.

MISURE MINIME E PERIODI DI DIVIETO
Per ora le tabelle delle regole coprono solo cinque Länder tedeschi: Baviera, Baden-Württemberg, Assia, Bassa Sassonia e Renania Settentrionale-Vestfalia, con il link alla fonte ufficiale. Per quattro di essi i valori sono stati confrontati con il testo ufficiale, per il Baden-Württemberg non ancora, e l'app lo indica. Verifica presso l'autorità prima di decidere. L'app ti avvisa se, secondo la tabella, il pesce è sotto misura, in periodo di divieto o protetto. La regola arriva dalla tabella sul tuo iPhone, mai dall'IA. Altrove l'app mostra «regole non controllate»; diario, stima della specie, metro digitale e statistiche funzionano lo stesso. Se vuoi, l'app ti ricorda i periodi di divieto delle tue specie target (non nel Baden-Württemberg). Puoi aggiungere la regola del tuo club o del tuo spot. Senza garanzia e non vale come permesso: contano il regolamento locale e la tua licenza.

IL TUO DIARIO
• Catture per giornata con spot, esca e meteo, filtro per specie, modificabili quando vuoi.
• Record personali per specie (solo con lunghezza misurata) e statistiche delle esche: cosa funziona davvero per te.
• Orari di abboccata dalle tue catture, per fascia oraria e pressione. Nessuna previsione inventata.
• Riepilogo annuale per spot e specie da condividere.
• Inserisci spot ed esca una volta e ogni cattura del giorno li riprende.
• Mappa dei tuoi posti: solo le tue catture con luogo, arrotondato a circa 1 km. Nessun altro la vede.
• Senza rete? Registra la cattura senza foto; la tabella delle regole è sul tuo iPhone.

BUONO A SAPERSI
• Niente account, pubblicità, tracciamento o community. Il tuo diario è salvato solo sul tuo iPhone.
• Per l'analisi, con il tuo consenso, una copia ridotta della foto senza dati di posizione o fotocamera viene inviata con lingua, regione, specie target e una nota facoltativa, tramite il nostro relay, a un servizio di IA (attualmente OpenAI). Non conserviamo nulla; il servizio di IA può tenere le richieste per poco tempo. Nome dello spot e posizione non vengono inviati.
• Meteo della cattura: se lo consenti, al salvataggio la posizione approssimativa (arrotondata a circa 1 km) viene inviata una volta al servizio meteo di Apple. Altrimenti inserisci il meteo tu.
• Rispetta il pesce: il meno possibile fuori dall'acqua, rilascia subito quelli sotto misura.

PREMIUM
• Gratis: 3 catture riconosciute, senza scadenza. Diario, record, statistiche delle esche e riepilogo restano gratuiti.
• Con l'abbonamento riconosci con la foto fino a 25 catture al giorno e 150 al mese, con metro digitale e tabella delle regole (nella settimana di prova fino a 10 al giorno e 30 in tutto). La registrazione senza foto, con la tabella delle regole, non ha limiti.
• Due prezzi chiari: annuale (7 giorni gratis per i nuovi abbonati) o mensile. Niente abbonamento settimanale, niente acquisti extra. Prima dell'acquisto vedi il prezzo nel tuo Paese e la data del primo addebito.
• L'abbonamento si rinnova automaticamente se non lo disdici almeno 24 ore prima della scadenza. Disdire: Impostazioni dell'iPhone, il tuo nome, Abbonamenti. Il pagamento avviene tramite il tuo account Apple.
• Termini d'uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy: https://nielspiter.github.io/Neue-App/fangbuch/privacy.html

**Parole chiave (100):** pescatore,pesce,luccio,lucioperca,persico,carpa,trota,esca,artificiale,specie,taglia,record,spinning

Non nelle parole chiave perché già nel nome o nel sottotitolo: Finmetra, diario, pesca, riconosci, misura, catture.

**Novità (168):** Prima versione: foto della cattura, specie e lunghezza stimate, metro digitale, regole per cinque Länder tedeschi e diario privato con record e statistiche delle esche.

## Português (Portugal)

**Nome, proposta (25):** Finmetra: diário de pesca

**Subtítulo (29):** Identifica e mede as capturas

**Texto promocional (141):** Fotografa a tua captura: espécie e comprimento estimados numa régua digital e tudo no teu diário privado. Sem conta e sem subscrição semanal.

**Descrição (3912):**

O Finmetra é o teu diário de pesca privado. Fotografas a captura, a app estima a espécie e o comprimento, mostra-os numa régua digital e guarda a captura com o local de pesca e o isco.

COMO FUNCIONA
• Tira a foto: peixe deitado e de lado, de preferência ao lado de uma fita métrica. Sem referência na imagem, o Finmetra não estima o comprimento.
• Vê o resultado: espécie e comprimento são estimativas a partir da foto. As espécies parecidas aparecem com o pormenor que as distingue. Espécie errada? Escolhe a certa.
• Mede tu: introduz o comprimento medido e o resultado atualiza logo. Mede sempre antes de decidir.
• Regista: local, isco, levado ou devolvido à água.

TAMANHOS MÍNIMOS E DEFESOS
Por agora, as tabelas de regras abrangem apenas cinco estados federados alemães: Baviera, Bade-Vurtemberga, Hesse, Baixa Saxónia e Renânia do Norte-Vestefália, com ligação à fonte oficial. Em quatro deles os valores foram comparados com o texto oficial, em Bade-Vurtemberga ainda não, e a app indica-o. Confirma junto da autoridade antes de decidires. A app avisa se, segundo a tabela, o peixe não tiver o tamanho, estiver em defeso ou for protegido. A regra vem da tabela no teu iPhone, nunca da IA. Nos outros sítios a app mostra «regras não verificadas»; o diário, a estimativa da espécie, a régua digital e as estatísticas funcionam na mesma. Se quiseres, a app lembra-te dos defesos das tuas espécies-alvo (não em Bade-Vurtemberga). Podes acrescentar a regra do teu clube ou do teu local. Sem garantia e sem valor de licença: valem a regulamentação local e a tua licença.

O TEU DIÁRIO
• Capturas por dia de pesca com local, isco e tempo, filtro por espécie, editáveis quando quiseres.
• Recordes pessoais por espécie (só com comprimento medido) e estatística de iscos: o que resulta mesmo contigo.
• Horas de picada a partir das tuas capturas, por hora do dia e pressão. Nenhuma previsão inventada.
• Resumo anual por local e espécie para partilhar.
• Indica local e isco uma vez e cada captura do dia fica com eles.
• Mapa dos teus pesqueiros: só as tuas capturas com lugar, arredondado a cerca de 1 km. Mais ninguém o vê.
• Sem rede? Regista a captura sem foto; a tabela de regras está no teu iPhone.

BOM SABER
• Sem conta, sem anúncios, sem rastreio, sem comunidade. O teu diário fica guardado apenas no teu iPhone.
• Para a análise, com o teu consentimento, é enviada uma cópia reduzida da foto sem dados de localização nem da câmara, com idioma, região, espécies-alvo e uma nota opcional, através do nosso intermediário, para um serviço de IA (atualmente a OpenAI). Não guardamos nada; o serviço de IA pode manter os pedidos por pouco tempo. O nome do local e a tua localização não são enviados.
• Tempo da captura: se autorizares, ao guardar é enviada uma vez a localização aproximada (arredondada a cerca de 1 km) ao serviço meteorológico da Apple. Caso contrário, registas tu o tempo.
• Trata bem o peixe: o mínimo de tempo fora de água e devolve depressa os que não têm o tamanho.

PREMIUM
• Grátis: 3 capturas identificadas, sem prazo. Diário, recordes, estatística de iscos e resumo continuam grátis.
• Com a subscrição identificas por foto até 25 capturas por dia e 150 por mês, com régua digital e tabela de regras (na semana de teste, até 10 por dia e 30 no total). Registar sem foto, com a tabela de regras, não tem limite.
• Dois preços claros: anual (7 dias grátis para novos subscritores) ou mensal. Sem subscrição semanal nem compras extra. Antes de comprar vês o preço no teu país e a data da primeira cobrança.
• A subscrição renova-se automaticamente, a não ser que a canceles pelo menos 24 horas antes do fim do período. Cancelar: Definições do iPhone, o teu nome, Subscrições. O pagamento é feito pela tua conta Apple.
• Termos de utilização: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacidade: https://nielspiter.github.io/Neue-App/fangbuch/privacy.html

**Palavras-chave (93):** pescador,peixe,lúcio,lucioperca,perca,carpa,truta,isco,amostra,espécie,tamanho,recorde,defeso

Não estão nas palavras-chave por já constarem do nome ou do subtítulo: Finmetra, diário, pesca, identifica, mede, capturas.

**Novidades (169):** Primeira versão: foto da captura, espécie e comprimento estimados, régua digital, regras para cinco estados alemães e diário privado com recordes e estatística de iscos.

## Nederlands

**Naam, voorstel (20):** Finmetra: vislogboek

**Ondertitel (30):** Vissoort en lengte uit je foto

**Promotietekst (146):** Fotografeer je vangst, zie soort en lengte als schatting op een digitale meetlat en houd een privé logboek bij. Geen account, geen weekabonnement.

**Beschrijving (3854):**

Finmetra is je privé visdagboek. Je fotografeert je vangst, de app schat soort en lengte, toont ze op een digitale meetlat en zet de vangst met water en aas in je eigen logboek.

ZO WERKT HET
• Maak een foto: vis plat en van opzij, het liefst naast een meetlint. Zonder referentie in beeld schat Finmetra geen lengte.
• Bekijk het resultaat: soort en lengte zijn schattingen op basis van de foto. Soorten die op elkaar lijken krijg je met het kenmerk waaraan je ze herkent. Klopt de soort niet? Kies de juiste.
• Meet zelf: vul de gemeten lengte in en het resultaat past zich meteen aan. Meet altijd na voordat je beslist.
• Noteer: water, aas, meegenomen of teruggezet.

MINIMUMMATEN EN GESLOTEN TIJDEN
Regeltabellen zijn er voorlopig alleen voor vijf Duitse deelstaten: Beieren, Baden-Württemberg, Hessen, Nedersaksen en Noordrijn-Westfalen, met link naar de officiële bron. Voor vier daarvan zijn de waarden met de officiële tekst vergeleken, voor Baden-Württemberg nog niet; dat staat erbij. Controleer het bij de instantie voordat je beslist. De app waarschuwt als de vis volgens de tabel ondermaats is, in de gesloten tijd valt of beschermd is. De regel komt uit de tabel op je iPhone, nooit van de AI. Overal elders toont de app „regels niet gecontroleerd”; logboek, soortschatting, meetlat en statistieken werken gewoon. Als je wilt, herinnert de app je aan gesloten tijden van je doelsoorten (niet in Baden-Württemberg). Je kunt de regel van je vereniging of je water zelf toevoegen. Zonder garantie en geen vergunning: lokale regels en je vispas gaan voor.

JE LOGBOEK
• Vangsten per visdag met water, aas en weer, filter op soort, altijd te wijzigen.
• Persoonlijke records per soort (alleen met gemeten lengte) en aasstatistiek: wat bij jou echt vangt.
• Bijttijden uit je eigen vangsten, naar tijdstip en luchtdruk. Geen verzonnen voorspelling.
• Jaaroverzicht per water en soort om te delen.
• Vul water en aas één keer in, elke vangst van die dag neemt ze over.
• Kaart van je stekken: alleen je eigen vangsten met plaats, afgerond op ongeveer 1 km. Niemand anders ziet die.
• Geen bereik? Noteer de vangst zonder foto; de regeltabel staat op je iPhone.

GOED OM TE WETEN
• Geen account, geen advertenties, geen tracking, geen community. Je logboek wordt alleen op je iPhone bewaard.
• Voor de analyse wordt, met jouw toestemming, een verkleinde kopie van de foto zonder locatie- of cameragegevens samen met taal, regio, doelsoorten en een optionele notitie via onze tussenserver naar een AI-dienst (nu OpenAI) gestuurd. Wij bewaren niets; de AI-dienst kan verzoeken kort bewaren. De naam van je water en je locatie gaan niet mee.
• Weer bij de vangst: als je het toestaat, gaat bij het opslaan één keer je globale locatie (afgerond op ongeveer 1 km) naar de weerdienst van Apple. Anders vul je het weer zelf in.
• Behandel de vis met zorg: zo kort mogelijk uit het water, ondermaatse vis snel terugzetten.

PREMIUM
• Gratis: 3 vangsten laten herkennen, zonder einddatum. Logboek, records, aasstatistiek en jaaroverzicht blijven gratis.
• Met een abonnement laat je per foto tot 25 vangsten per dag en 150 per maand herkennen, met meetlat en regeltabel (in de proefweek tot 10 per dag en 30 in totaal). Noteren zonder foto, met de regeltabel, heeft geen grens.
• Twee duidelijke prijzen: per jaar (7 dagen gratis voor nieuwe abonnees) of per maand. Geen weekabonnement, geen extra aankopen. De prijs in jouw land en de datum van de eerste afschrijving zie je vóór de aankoop.
• Het abonnement wordt automatisch verlengd, tenzij je het minstens 24 uur voor het einde van de periode opzegt. Opzeggen: Instellingen op je iPhone, je naam, Abonnementen. Betaling via je Apple-account.
• Gebruiksvoorwaarden: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy: https://nielspiter.github.io/Neue-App/fangbuch/privacy.html

**Trefwoorden (94):** vissen,hengelen,visser,snoek,snoekbaars,baars,karper,forel,aas,kunstaas,vangst,meetlat,dagboek

Niet in de trefwoorden omdat ze al in naam of ondertitel staan: Finmetra, vislogboek, vissoort, lengte, foto.

**Nieuw in deze versie (169):** Eerste versie: foto van je vangst, soort en lengte als schatting, digitale meetlat, regels voor vijf Duitse deelstaten en een privé logboek met records en aasstatistiek.

## Polski

**Nazwa, propozycja (27):** Finmetra: dziennik wędkarza

**Podtytuł (28):** Gatunek i długość ze zdjęcia

**Tekst promocyjny (146):** Zrób zdjęcie połowu: gatunek i długość jako szacunek na cyfrowej miarce, a wszystko w prywatnym dzienniku. Bez konta, bez abonamentu tygodniowego.

**Opis (3898):**

Finmetra to twój prywatny dziennik połowów. Robisz zdjęcie ryby, aplikacja szacuje gatunek i długość, pokazuje je na cyfrowej miarce i zapisuje połów razem z łowiskiem i przynętą.

JAK TO DZIAŁA
• Zrób zdjęcie: ryba płasko, bokiem, najlepiej obok taśmy mierniczej. Bez punktu odniesienia na zdjęciu Finmetra nie szacuje długości.
• Sprawdź wynik: gatunek i długość to szacunki ze zdjęcia. Podobne gatunki widzisz z cechą, po której je odróżnisz. Zły gatunek? Wybierz właściwy.
• Zmierz sam: wpisz zmierzoną długość, a wynik od razu się przeliczy. Zawsze zmierz, zanim zdecydujesz.
• Zapisz: łowisko, przynęta, zabrana czy wypuszczona.

WYMIARY OCHRONNE I OKRESY OCHRONNE
Na razie tabele przepisów obejmują tylko pięć krajów związkowych Niemiec: Bawarię, Badenię-Wirtembergię, Hesję, Dolną Saksonię i Nadrenię Północną-Westfalię, z linkiem do źródła urzędowego. W czterech z nich wartości porównano z tekstem urzędowym, w Badenii-Wirtembergii jeszcze nie, i aplikacja to zaznacza. Sprawdź w urzędzie, zanim zdecydujesz. Aplikacja ostrzega, gdy według tabeli ryba jest niewymiarowa, w okresie ochronnym lub pod ochroną. Przepis pochodzi z tabeli w twoim iPhonie, nigdy od AI. W innych miejscach aplikacja pokazuje „przepisy niesprawdzone”; dziennik, szacowanie gatunku, miarka i statystyki działają normalnie. Na życzenie aplikacja przypomni o okresach ochronnych twoich gatunków docelowych (nie w Badenii-Wirtembergii). Możesz dodać własny przepis koła lub łowiska. Bez gwarancji i nie zastępuje zezwolenia: pierwszeństwo mają przepisy łowiska i twoja licencja.

TWÓJ DZIENNIK
• Połowy według dni na rybach z łowiskiem, przynętą i pogodą, filtr według gatunku, edycja w każdej chwili.
• Osobiste rekordy dla każdego gatunku (tylko ze zmierzoną długością) i statystyka przynęt: co naprawdę u ciebie łowi.
• Pory brań z twoich własnych połowów, według pory dnia i ciśnienia. Żadnych wymyślonych prognoz.
• Roczne zestawienie według łowiska i gatunku do udostępnienia.
• Raz wpisujesz łowisko i przynętę, każdy połów tego dnia je przejmuje.
• Mapa twoich łowisk: tylko twoje połowy z miejscem, zaokrąglonym do ok. 1 km. Nikt inny jej nie widzi.
• Brak zasięgu? Zapisz połów bez zdjęcia; tabela przepisów jest w twoim iPhonie.

DOBRZE WIEDZIEĆ
• Bez konta, bez reklam, bez śledzenia, bez społeczności. Twój dziennik jest zapisany tylko na twoim iPhonie.
• Do analizy, za twoją zgodą, wysyłana jest pomniejszona kopia zdjęcia bez danych o lokalizacji i aparacie, razem z językiem, regionem, gatunkami docelowymi i opcjonalną notatką, przez nasz serwer pośredniczący do usługi AI (obecnie OpenAI). Niczego nie przechowujemy; usługa AI może krótko zatrzymać zapytania. Nazwa łowiska i twoja lokalizacja nie są wysyłane.
• Pogoda do połowu: jeśli pozwolisz, przy zapisie raz wysyłane jest przybliżone położenie (zaokrąglone do ok. 1 km) do serwisu pogodowego Apple. Bez zgody wpisujesz pogodę sam.
• Szanuj rybę: jak najkrócej poza wodą, niewymiarowe szybko wypuszczaj.

PREMIUM
• Za darmo: 3 rozpoznane połowy, bez terminu ważności. Dziennik, rekordy, statystyka przynęt i zestawienie zostają darmowe.
• Z subskrypcją rozpoznajesz ze zdjęcia do 25 połowów dziennie i do 150 miesięcznie, z miarką i tabelą przepisów (w tygodniu próbnym do 10 dziennie i 30 łącznie). Zapis bez zdjęcia, z tabelą przepisów, jest bez limitu.
• Dwie jasne ceny: rocznie (7 dni za darmo dla nowych subskrybentów) lub miesięcznie. Bez abonamentu tygodniowego, bez dodatkowych zakupów. Cenę w twoim kraju i datę pierwszego obciążenia widzisz przed zakupem.
• Subskrypcja odnawia się automatycznie, jeśli nie anulujesz jej co najmniej 24 godziny przed końcem okresu. Anulowanie: Ustawienia iPhone'a, twoje imię i nazwisko, Subskrypcje. Płatność przez twoje konto Apple.
• Warunki korzystania: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Prywatność: https://nielspiter.github.io/Neue-App/fangbuch/privacy.html

**Słowa kluczowe (92):** wędkarstwo,ryby,szczupak,sandacz,okoń,karp,pstrąg,przynęta,połów,wymiar,rekord,miarka,wobler

Nie ma ich w słowach kluczowych, bo są już w nazwie lub podtytule: Finmetra, dziennik, wędkarza, gatunek, długość, zdjęcie.

**Nowości (186):** Pierwsza wersja: zdjęcie połowu, gatunek i długość jako szacunek, cyfrowa miarka, przepisy dla pięciu niemieckich krajów związkowych i prywatny dziennik z rekordami i statystyką przynęt.

## Abo-Angaben (Stand 14.12.2026)

### Produkte

| Produkt | Kennung | Preis | Gratiszeit |
| --- | --- | --- | --- |
| Jahresabo | `fangbuch.premium.yearly` | **Vorschlag: 24,99 € pro Jahr** (`Recipe.swift` nennt ihn „entschieden“, in App Store Connect abgleichen) | **7 Tage**, nur für neue Abonnenten (laut Code) |
| Monatsabo | `fangbuch.premium.monthly` | **Vorschlag: 4,99 € pro Monat** (`Recipe.swift` nennt ihn „entschieden“, in App Store Connect abgleichen) | keine (Vorschlag, wie bei Wiederwert) |

Abgleich mit der App:
- `Sources/Recipe.swift`: beide Kennungen stimmen, `weeklyID: nil` (kein Wochenabo), `freeScans: 3`, `trialDays: 7`.
- Testzeit: `APP.md` und Code sagen beide 7 Tage. Die Bezahlseite nimmt die Testtage aus dem Apple-Angebot, darum dort 7 Tage für das
  Jahresabo eintragen.
- Gratis ohne Abo: 3 Fänge bestimmen (Bezahlseite: „Fischart bestimmen 3×“, „Schonmaß und Schonzeit laut Tabelle“ ohne Grenze); Fangbuch, Rekorde,
  Köder-Statistik und Fangliste bleiben ohne Abo nutzbar („✓“ in der Gratis-Spalte).
- Gerechnet: 24,99 € im Jahr sind 2,08 € im Monat, also günstiger als 4,99 €. Ein Schild „günstiger pro Monat“ wäre wahr.
- In der App steht kein fest eingetragener Preis (Kern baut die Tarife aus StoreKit). Der Store-Text nennt bewusst keinen Betrag.
- Faire Obergrenze wie bei Wiederwert (`Sources/FairCap.swift`, vorläufig): mit Abo bis zu 25 Bestimmungen per Foto am Tag und 150 im
  Monat, in der Testwoche bis zu 10 am Tag und 30 insgesamt. Gezählt werden nur gelungene KI-Bestimmungen auf diesem iPhone; Fehlschläge,
  Fotos ohne Fisch und Beispiel-Ergebnisse zählen nicht. Eintragen ohne Foto und die Regel-Tabelle zählen nie. Die Bezahlseite zeigt
  „bis 25/Tag“ und „ohne Grenze“ (Regel-Tabelle) statt „∞“; `paywall.sub` nennt beide Zahlen. Ohne Abo ändert sich nichts (3 Gratis-Fänge).

### Abo-Texte für App Store Connect (Vorschlag)

| Sprache | Name der Abo-Gruppe | Jahresabo, Anzeigename | Monatsabo, Anzeigename | Beschreibung (beide) |
| --- | --- | --- | --- | --- |
| Deutsch | Finmetra Plus | Finmetra Plus (Jahr) | Finmetra Plus (Monat) | Weitere Fänge bestimmen und messen |
| English | Finmetra Plus | Finmetra Plus (yearly) | Finmetra Plus (monthly) | Identify and measure more catches |
| Français | Finmetra Plus | Finmetra Plus (annuel) | Finmetra Plus (mensuel) | Identifie et mesure plus de prises |
| Español | Finmetra Plus | Finmetra Plus (anual) | Finmetra Plus (mensual) | Identifica y mide más capturas |
| Italiano | Finmetra Plus | Finmetra Plus (annuale) | Finmetra Plus (mensile) | Riconosci e misura altre catture |
| Português | Finmetra Plus | Finmetra Plus (anual) | Finmetra Plus (mensal) | Identifica e mede mais capturas |
| Nederlands | Finmetra Plus | Finmetra Plus (jaar) | Finmetra Plus (maand) | Herken en meet meer vangsten |
| Polski | Finmetra Plus | Finmetra Plus (rok) | Finmetra Plus (miesiąc) | Rozpoznawaj i mierz więcej ryb |

In der App heißt das Abo „Finmetra Plus“ (`me.plus`). Alle Anzeigenamen haben höchstens 30 Zeichen, alle Beschreibungen höchstens 45 Zeichen (Apple-Grenze).
Einführungsangebot: Jahresabo 7 Tage gratis, nur neue Abonnenten; Monatsabo keines.

## Store-Bilder (Plan vom 14.12.2026)

Sechs Bilder, Hochformat. Die ersten drei stehen in der Suche neben dem Namen und zeigen den Kern. Quelle sind die Zeilen in
`Apps/Fangbuch/screenshots.txt` (Startargumente dort). Jede Überschrift sagt nur, was auf dem Bild wirklich zu sehen ist.

| Nr. | Zeile in `screenshots.txt` | Zeigt |
| --- | --- | --- |
| 1 | `03-fangkarte` | Fangkarte: Foto, geschätzte Art, Länge als Balken auf dem Messbrett mit Schätzspanne, Schonmaß aus der Tabelle |
| 2 | `11-nachmessen` | Selbst gemessene Länge eintragen, Einordnung rechnet neu |
| 3 | `14-fangbuch` | Fangbuch nach Angeltagen mit Gewässer und Köder |
| 4 | `05-rekorde` | Persönliche Rekorde je Art und Köder-Statistik |
| 5 | `29-schonzeit-kalender` (DE) / `02-heute` (alle anderen Sprachen) | DE: Schonzeiten-Kalender Bayern. Sonst: „Heute“ mit Gewässer und Köder |
| 6 | `13-beisszeit` | Beißzeit aus den eigenen Fängen (Tageszeit, Luftdruck) |

Überschriften je Sprache (höchstens etwa sechs Wörter; zweite Zeile klein, wo angegeben):

| Nr. | Deutsch | English (UK) | Français | Español |
| --- | --- | --- | --- | --- |
| 1 | Art und Länge auf dem Messbrett · *Schätzung, bitte nachmessen* | Species and length on the board · *An estimate, please measure* | Espèce et taille sur la réglette · *Estimation, mesure toujours* | Especie y talla en la regla · *Estimación, mide siempre* |
| 2 | Selbst messen, sofort neu eingeordnet | Measure it, check it again | Mesure, revérifie aussitôt | Mide y vuelve a comprobar |
| 3 | Dein Fangbuch, nur auf dem iPhone | Your logbook, only on your iPhone | Ton carnet, sur ton iPhone | Tu diario, solo en tu iPhone |
| 4 | Rekorde und was wirklich fängt | Personal bests and what works | Records et appâts qui marchent | Récords y cebos que funcionan |
| 5 | Schonzeiten im Überblick · *Tabellenwerte, ohne Gewähr* | Set water and bait once | Plan d'eau et appât en un geste | Lugar y cebo, una sola vez |
| 6 | Beißzeit aus deinen Fängen · *Keine Vorhersage* | Bite times from your catches · *Not a forecast* | Heures de touche de tes prises · *Pas une prévision* | Picadas según tus capturas · *No es una previsión* |

| Nr. | Italiano | Português | Nederlands | Polski |
| --- | --- | --- | --- | --- |
| 1 | Specie e misura sul metro · *Stima, misura sempre* | Espécie e tamanho na régua · *Estimativa, mede sempre* | Soort en lengte op de meetlat · *Schatting, meet altijd na* | Gatunek i długość na miarce · *Szacunek, zawsze zmierz* |
| 2 | Misura e ricontrolla subito | Mede e volta a verificar | Zelf meten, direct opnieuw checken | Zmierz i sprawdź ponownie |
| 3 | Il tuo diario, solo sull'iPhone | O teu diário, só no iPhone | Je logboek, alleen op je iPhone | Twój dziennik tylko na iPhonie |
| 4 | Record ed esche che funzionano | Recordes e iscos que resultam | Records en aas dat vangt | Rekordy i przynęty, które łowią |
| 5 | Spot ed esca, una volta sola | Local e isco, uma só vez | Water en aas één keer instellen | Łowisko i przynęta raz na dzień |
| 6 | Abboccate dalle tue catture · *Non è una previsione* | Picadas das tuas capturas · *Não é uma previsão* | Beettijden uit je vangsten · *Geen voorspelling* | Pory brań z twoich połowów · *To nie prognoza* |

Regeln für die Bilder:
- Bild 1 zeigt die Beispiel-Forelle aus `Resources/DemoPhotos` (mit KI erzeugt, `LIZENZEN.md`), klein als „Beispielbild“ kennzeichnen.
  Ist die Länge geschätzt, muss „geschätzt“ zu sehen sein.
- Bild 5 für Deutschland zeigt bayerische Regeln (Beispiel-Profil); für alle anderen Sprachen bewusst kein Regel-Bild, weil die
  Tabellen dort nicht gelten.
- Nicht verwenden: Bezahlseite (`06-bezahlseite`, Beispielpreise), Zustimmung, Bilder mit Tastatur oder Dialog.
- Keine Überschrift nennt einen Betrag, eine fremde App oder vergleicht mit „anderen Apps“.
- Die Beispieldaten (`-seedDemo YES`) sind erfunden; Bild 3, 4 und 6 klein mit „Beispieldaten“ / „Sample data“ (je Sprache)
  kennzeichnen.
- `screenshots.txt` hat für jede Sprache „Heute“ und die Fangkarte, dazu dunkle Bilder und größte Schrift; ein Werkzeug, das Überschrift und Rahmen setzt, gibt es im Repo nicht (siehe
  Wiederwert `STORE.md`, Abschnitt „Werkzeug“).

## Hinweise für die Apple-Prüfung (App Review Notes)

Zum Einfügen in App Store Connect, Feld „Notizen“ der App-Prüfung. Englisch ist die Fassung für Apple, Deutsch zum Mitlesen.

### English

No account or login is needed. There is no demo account because there are no accounts.

How to see everything without buying:
1. Start the app. The first screen shows an example catch (AI-generated sample picture). Go through the short questions: region (choose "Bavaria" to see the rule table) and target species; both can be skipped.
2. Tap "Photograph catch" on the "Today" tab. Before the first photo the app asks for consent to the AI analysis. Tap "Agree and continue to camera".
3. Take a photo of a fish or choose one from the photo library. We attached a sample photo (pike next to a tape measure, AI-generated) to this submission; please save it to the photo library of the test device. The first 3 catches are free; no purchase is needed.
4. The result shows the estimated species, an estimated length on a measuring board (only if a reference such as a tape measure is visible) together with the minimum size and closed season from the rule table and a link to the official source. Enter a measured length to see the note update (for example 40 cm for a pike in Bavaria shows "Below the minimum size"). Save the catch with water and bait.
5. Tabs "Today", "Waters" (with the map of your own spots), "Bite times" and "Me" (logbook, records, bait statistics, catch list export, settings) are free without a subscription.
6. The paywall appears after the third free catch, or at any time under "Me" > "Finmetra Plus". It can be closed with the X.

What the AI does: it estimates species and length from the photo. It does not decide any rule. Minimum sizes and closed seasons come from tables built into the app for five German states (Bavaria, Baden-Württemberg, Hesse, Lower Saxony, North Rhine-Westphalia), each with its legal source and a link to the official text. The values for four states have been compared with the official text; for Baden-Württemberg they have not, the app says so and never shows a "green" result there. All other regions show "Rules not checked yet". Every result is labelled as an estimate without guarantee and not a permission.

Data: The catch log is stored only on the device. For the analysis, after consent, a resized photo without location or camera metadata, plus language, region, target species and an optional note, is sent through our relay (Cloudflare Workers, stores nothing) to OpenAI. Without consent nothing is sent; consent can be withdrawn under "Me". Separately, if the user allows location "while using", the app sends the approximate location (rounded to about 1 km) once to Apple WeatherKit when a fresh catch is saved, to add the weather; location is never sent to the AI service. The map of the user's own spots uses Apple Maps and shows only the user's own catches (place rounded to about 1 km, stored on the device). No ads, no tracking, no third-party analytics, no community or user-generated content shared with others.

Subscriptions (auto-renewable, one group, two products, no weekly plan, no consumables): fangbuch.premium.yearly, [PRICE AS SET IN APP STORE CONNECT] per year with a 7-day free trial for new subscribers; fangbuch.premium.monthly, [PRICE AS SET IN APP STORE CONNECT] per month, no trial. The paywall shows price, period, trial length, date of first charge, restore purchases, terms of use and privacy policy. Restore and manage/cancel are also under "Me".

Fair-use limit (stated on the paywall and in the description): with a subscription up to 25 photo identifications per day and 150 per month; during the free trial up to 10 per day and 30 in total. Logging a catch without a photo and the rule table work without any limit and offline. When the limit is reached, the camera does not open; a short notice explains when it resets and offers "Log without photo". The counter is kept only on the device.

### Deutsch

Kein Konto und keine Anmeldung nötig. Es gibt kein Demo-Konto, weil es keine Konten gibt.

So sieht der Prüfer alles ohne Kauf:
1. App starten. Die erste Seite zeigt einen Beispielfang (mit KI erzeugtes Beispielbild). Die kurzen Fragen durchgehen: Region („Bayern“ wählen, um die Regel-Tabelle zu sehen) und Zielfische; beides lässt sich überspringen.
2. Auf „Heute“ den Knopf „Fang fotografieren“ antippen. Vor dem ersten Foto fragt die App nach der Zustimmung zur KI-Auswertung. „Einverstanden, weiter zur Kamera“ antippen.
3. Einen Fisch fotografieren oder ein Foto aus der Mediathek wählen. Ein Beispielfoto (Hecht am Maßband, mit KI erzeugt) hängt an der Einreichung; bitte auf dem Testgerät in die Mediathek sichern. Die ersten 3 Fänge sind gratis, ein Kauf ist nicht nötig.
4. Das Ergebnis zeigt die geschätzte Art, die geschätzte Länge auf dem Messbrett (nur wenn ein Bezug wie ein Maßband zu sehen ist) sowie Schonmaß und Schonzeit aus der Regel-Tabelle mit Verweis auf die amtliche Stelle. Gemessene Länge eintragen, dann ändert sich der Hinweis (zum Beispiel 40 cm beim Hecht in Bayern: „Unter dem Schonmaß“). Fang mit Gewässer und Köder speichern.
5. Die Reiter „Heute“, „Gewässer“ (mit der Karte der eigenen Fangplätze), „Beißzeit“ und „Ich“ (Fangbuch, Rekorde, Köder-Statistik, Fangliste, Einstellungen) gehen ohne Abo.
6. Die Bezahlseite erscheint nach dem dritten Gratis-Fang oder jederzeit unter „Ich“ > „Finmetra Plus“. Sie lässt sich mit dem X schließen.

Was die KI tut: Sie schätzt Art und Länge aus dem Foto. Sie entscheidet keine Regel. Schonmaß und Schonzeit kommen aus Tabellen in der App für fünf Bundesländer (Bayern, Baden-Württemberg, Hessen, Niedersachsen, Nordrhein-Westfalen), jeweils mit Rechtsquelle und Verweis auf den amtlichen Text. Für vier Länder sind die Werte mit dem amtlichen Text verglichen; für Baden-Württemberg nicht, dort sagt die App das und zeigt nie Grün. Alle anderen Regionen zeigen „Regeln noch nicht geprüft“. Jedes Ergebnis ist als Schätzung ohne Gewähr gekennzeichnet und keine Erlaubnis.

Daten: Das Fangbuch wird nur auf dem Gerät gespeichert. Zur Auswertung gehen nach Zustimmung ein verkleinertes Foto ohne Orts- und Kameradaten sowie Sprache, Region, Zielfische und eine freiwillige Notiz über unseren Vermittler (Cloudflare Workers, speichert nichts) an OpenAI. Ohne Zustimmung wird nichts gesendet; die Zustimmung lässt sich unter „Ich“ zurücknehmen. Getrennt davon: Erlaubt der Nutzer den Standort „beim Benutzen“, sendet die App beim Speichern eines frischen Fangs einmal den ungefähren Ort (auf etwa 1 km gerundet) an Apple WeatherKit, um das Wetter einzutragen. An den KI-Dienst geht nie ein Standort. Die Karte der eigenen Fangplätze nutzt Apple-Karten und zeigt nur eigene Fänge (Ort auf etwa 1 km gerundet, nur auf dem Gerät). Keine Werbung, kein Tracking, keine Analyse-Werkzeuge, keine Community und keine Inhalte, die andere Nutzer sehen.

Abos (verlängern sich automatisch, eine Gruppe, zwei Produkte, kein Wochenabo, keine Verbrauchskäufe): fangbuch.premium.yearly, [PREIS WIE IN APP STORE CONNECT] pro Jahr mit 7 Tagen gratis für neue Abonnenten; fangbuch.premium.monthly, [PREIS WIE IN APP STORE CONNECT] pro Monat, ohne Gratiszeit. Die Bezahlseite zeigt Preis, Zeitraum, Länge der Gratiszeit, Tag der ersten Abbuchung, „Käufe wiederherstellen“, Nutzungsbedingungen und Datenschutz. Wiederherstellen und Abo verwalten oder kündigen stehen auch unter „Ich“.

Faire Obergrenze (steht auf der Bezahlseite und in der Beschreibung): mit Abo bis zu 25 Foto-Bestimmungen am Tag und 150 im Monat; in der Gratiszeit bis zu 10 am Tag und 30 insgesamt. Fang ohne Foto eintragen und die Regel-Tabelle gehen ohne Grenze und ohne Netz. Ist die Grenze erreicht, öffnet sich keine Kamera; ein kurzer Hinweis sagt, wann es weitergeht, und bietet „Ohne Foto eintragen“. Der Zähler liegt nur auf dem Gerät.

### Vor dem Einfügen prüfen
- Preise in eckigen Klammern durch die Beträge aus App Store Connect ersetzen.
- `demo-hecht.jpg` aus `Apps/Fangbuch/Resources/DemoPhotos/` im Feld „Anhang“ der App-Prüfung hochladen. In der App aus dem
  App Store läuft immer die echte Auswertung (das eingebaute Beispiel-Ergebnis greift nur, wenn der Vermittler nicht eingerichtet
  ist); ohne Fischfoto sieht der Prüfer kein Ergebnis.
- Die Auswertung muss beim Prüfer laufen: Vermittler veröffentlicht, Guthaben beim KI-Dienst aufgeladen.
- Am iPhone nachsehen: Ob die Mediathek-Auswahl in der Kamera vorhanden ist,
  und ob die Bezahlseite wirklich nach dem dritten Fang erscheint. Wortlaut dann angleichen.

## Offene Punkte

1. **Name und Marke prüfen (Niels):** „Fangbuch“ ist ein gängiges deutsches Wort; ob der Name im App Store frei ist und ob eine
   eingetragene Marke entgegensteht, zeigt erst App Store Connect bzw. eine Markensuche (DPMA, EUIPO). Die Namens-Zusätze
   („Fische bestimmen“, „Fish ID & Catch Log“ …) sind Vorschläge.
2. **Standort:** erledigt, `APP.md` und Datenschutzseite nennen Wetter, Karte und gerundeten Ort. Name und Anschrift in
   `docs/fangbuch/privacy.html` fehlen noch (Niels).
3. **„Gestaltung zum Testen“** (`LookVariant.inThisBuild`) vor dem Einreichen auf `false` stellen, sonst sieht die Apple-Prüfung den Umschalter.
4. **App-Datenschutz in App Store Connect:** Fotos, andere Nutzerinhalte (freiwillige Notiz), Geräte-ID (zufällige Kennung) und ungefährer Standort (nur WeatherKit) für die
   App-Funktion, nicht mit der Person verknüpft, kein Tracking. Die Datenschutz-Datei (`PrivacyInfo.xcprivacy`) nennt dieselben vier.
5. **Endpreis:** 24,99 € im Jahr (7 Tage gratis) und 4,99 € im Monat, in App Store Connect anlegen und abgleichen.
6. **Erledigt (16.12.2026): „Unbegrenzt“ auf der Bezahlseite.** Faire Obergrenze wie bei Wiederwert eingebaut (`Sources/FairCap.swift`);
   Bezahlseite („bis 25/Tag“, „ohne Grenze“ für die Regel-Tabelle, ehrlicher `paywall.sub`) und Store-Text in allen acht Sprachen angeglichen.
   Offen bleibt nur die endgültige Zahl: Die Werte sind vorläufig und stehen an einer Stelle (`FairCap`); der Inhaber kann sie ändern,
   dann den Absatz PREMIUM in allen acht Sprachen mitändern.
7. **Store-Bilder je Sprache fehlen:** Die Zeilen in `screenshots.txt` gibt es für alle acht Sprachen. Offen: aufnehmen,
   ansehen (Texte abgeschnitten?) und Überschriften setzen. Ein Werkzeug dafür gibt es im Repo nicht.
8. **Farben:** Petrol auf weißem Grund, Werte in `Sources/Style/FangStyle.swift`.
9. **Märkte:** Für Länder außerhalb Deutschlands ist der Nutzen kleiner (keine Regel-Tabelle). Ob Fangbuch zum Start in allen
   175 Ländern oder zunächst nur in DE, AT, CH erscheint, entscheidet der Inhaber. Der Text ist für beides ehrlich.
10. **Übersetzungen gegenlesen:** FR, ES, IT, PT, NL und PL sind für den Store frei formuliert, aber nicht von Muttersprachlern
    geprüft. Fachwörter (z. B. PT „defeso“, PL „wymiar ochronny“, NL „gesloten tijd“) vor dem Einreichen einmal gegenlesen lassen.
11. **Regel-Tabellen (wichtigster Punkt vor dem Einreichen):** Verglichen wurde über ein Lesewerkzeug, nicht am Rohtext. Eine Stichprobe von
    Hand an den amtlichen Seiten steht aus; Baden-Württemberg ist noch gar nicht verglichen. Bis dahin bleibt der Satz im Store-Text so.
