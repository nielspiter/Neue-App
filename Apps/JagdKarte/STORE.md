# VentoMap (Arbeitsname Jagd-Karte): Store-Paket (Entwurf, Stand 27.12.2026)

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.
Grundlage: App-Stand auf `claude/jagdkarte-leitbild` (14.12.2026: `Sources/`, `strings_gen.py`, `i18n/<sprache>.json`),
Datenblatt `APP.md`, Soll `SOLL.md`, Leitbild `LEITBILD.md`, Aufbau nach `Apps/Fundwert/STORE.md`.
Fachwörter je Sprache sind aus den App-Texten übernommen (`strings_gen.py` für DE/EN, `i18n/<sprache>.json` für die übrigen),
damit Store und App gleich heißen.

Regeln für diesen Text:
- Nur beschreiben, was in `Sources/` gebaut ist. Wind aus Apple Wetter ist gebaut (auf Wunsch, `WindStore.swift`, Prüfung 22.12.). Nicht gebaut und darum nicht beworben: Jagdzeiten (erst mit geprüfter Tabelle je Land), Heatmap nach Tageszeit, Abschussplan, Teilen mit
  Mitjägern, Webversion, Abgleich zwischen Geräten.
- Daten nur auf dem iPhone: kein Konto, keine Analyse-Dienste, keine KI, nichts an eigene Server. Das Kartenbild lädt Apple-Karten
  (braucht Netz). Nie „Offline-Karten“ versprechen; erlaubt ist „Deine Einträge gehen auch ohne Netz“.
- Keine Flurstücke, Eigentümer oder Katasterdaten. Die Streckenliste ist eine Vorlage für die eigene Meldung; die App meldet
  nichts an Behörden.
- Büchsenlicht nur als Richtwert (bürgerliche Dämmerung), Nachtzeit nach § 19 BJagdG nur als Hinweis; maßgeblich sind Sicht und
  Landesrecht.
- Gratis und Premium genau wie im Code (`RootView.swift`, `SitView.swift`, `LogView.swift`, `Recipe.swift`): gratis 1 Revier und
  8 Einrichtungen, Strecke und Sichtungen unbegrenzt, „Welcher Sitz passt heute?“, Büchsenlicht und Mond, Streckenliste als Text,
  Sicherung. Premium sperrt nur: mehr als 1 Revier, mehr als 8 Einrichtungen, „Strecke je Sitz“, Streckenliste als Tabelle (CSV).
- Keine Euro-Beträge im Text, solange der Preis nicht in App Store Connect angelegt und abgeglichen ist. Kein Wochenabo
  (`weeklyID: nil`), 7 Tage gratis nur beim Jahresabo für neue Abonnenten (`trialDays: 7`).
- Keine Konkurrenten, keine fremden App- oder Markennamen in Stichwörtern und Bildern (Richtlinie 2.3.7), keine Sterne, keine
  Nutzerzahlen (Messlatte Nr. 38). „Apple-Karten“ steht nur als Quelle des Kartenbilds in der Beschreibung.
- Rechtsangaben (Nachtzeit § 19, Jagdjahr § 11) folgen dem deutschen Bundesjagdgesetz; die App sagt das in jeder Sprache,
  für Österreich und die Schweiz gelten eigene Regeln (Prüfung 22.12.). Eine Bundesland-Auswahl gibt es erst mit geprüften Jagdzeiten.
- Stichwörter: höchstens 100 Zeichen, kommagetrennt ohne Leerzeichen nach Kommas, keine Wörter aus Name oder Untertitel doppelt.

Längen sind am 14.12.2026 (Beschreibungen am 27.12.2026) mit Python (`len()`) nachgezählt: Name und Untertitel höchstens 30, Werbetext höchstens 170,
Stichwörter höchstens 100. Die Zahl in Klammern ist die gezählte Länge.
Beschreibungen: 2.719 (Português (Portugal)) bis 3.015 (Français) Zeichen, davon rund 130 für die beiden Pflicht-Links (Grenze bei Apple: 4.000).

## Botschaften gegen die Ärgernisse im Markt (ohne Konkurrenten zu nennen)

| Ärgernis im Markt | Unsere Aussage | Darf stehen, weil |
| --- | --- | --- |
| Gratis-Stufe zu knapp (wenige Markierungen, wenige Stück Strecke im Jahr) | „Gratis: 1 Revier, 8 Einrichtungen, Strecke und Sichtungen unbegrenzt.“ | `freeReviere = 1`, `freeFacilities = 8`; Strecke und Sichtungen ohne Grenze im Code |
| Konto und Cloud-Zwang, Daten auf fremden Servern | „Kein Konto. Deine Reviere, Sitze und Strecke bleiben auf deinem iPhone.“ | SwiftData lokal, keine Analyse-Dienste, `PrivacyInfo.xcprivacy` ohne gesammelte Daten |
| Wind nur als Kompass, man rechnet selbst | „Welcher Sitz passt heute? Grün, orange oder rot auf der Karte, mit Begründung.“ | `WindFit` je Sitz aus guten Windrichtungen und dem Wind (von Hand oder auf Wunsch aus Apple Wetter) |
| Wichtiges erst im teuren Abo | „Welcher Sitz passt heute?, Büchsenlicht und Mond sind gratis.“ | nur Reviere über 1, Einrichtungen über 8, Strecke je Sitz und CSV sind gesperrt |
| „Offline-Karten“-Versprechen, die dann nicht tragen | „Das Kartenbild braucht Netz. Deine Einträge gehen immer auch ohne Netz.“ | MapKit lädt keine Kartenpakete; Einträge liegen lokal |
| Wochenabo, Bezahlseite vor dem Nutzen | „Kein Wochenabo. Erst das Revier, dann die Bezahlseite.“ | Einstieg `planThenMain`, nur Jahres- und Monatsabo |

## Deutsch

**Name, Vorschlag (23):** VentoMap: Revier & Wind

**Untertitel (28):** Sitze, Strecke, Büchsenlicht

**Werbetext (158):** Vor dem Ansitz sehen, welcher Sitz zum Wind passt. Revier, Hochsitze und Strecke auf einer Karte, Büchsenlicht und Mond. Kein Konto, Daten nur auf dem iPhone.

**Beschreibung:**

VentoMap bringt dein Revier aufs iPhone: Grenze, Hochsitze, Strecke und Sichtungen auf einer Apple-Karte. Vor dem Ansitz siehst du, welcher Sitz heute zum Wind passt. Ohne Konto, alle Einträge bleiben auf deinem iPhone.

DIE KARTE
• Revier zeichnen: Ecken der Grenze antippen, die App nennt die Fläche in Hektar.
• 13 Arten von Einrichtungen, vom Hochsitz und der Kanzel über Kirrung und Wildkamera bis zum Rettungspunkt.
• Langer Druck auf die Karte: Abschuss, Sichtung oder Einrichtung genau dort eintragen.
• Tipp auf einen Sitz: wohin dein Geruch beim heutigen Wind zieht und der jüngste Eintrag von dort. Entfernungsringe 100–300 m auf Wunsch.

WELCHER SITZ PASST HEUTE?
Für jeden Sitz wählst du die guten Windrichtungen, den Wind stellst du von Hand ein oder holst ihn auf Wunsch aus Apple Wetter, auch für die nächsten Tage (dazu geht nur die gerundete Reviermitte an Apple). Die Karte zeigt jeden Sitz grün, orange oder rot, mit Begründung.

ANSITZ HEUTE
Sonnenauf- und -untergang, Büchsenlicht als Richtwert (bürgerliche Dämmerung), Nachtzeit nach § 19 BJagdG als Hinweis und die Mondphase. Auf dem iPhone gerechnet, auch ohne Netz. Maßgeblich sind Sicht und Landesrecht. Mit „Ansitz beginnen“ merkt sich die App Sitz, Beginn und Ende.

STRECKE UND SICHTUNGEN
• Abschuss mit wenigen Tipps: Wildart, Geschlecht, Altersklasse, Gewicht, Jagdart, Sitz, Foto und Notiz.
• Weidmännische Namen wie Rehbock, Ricke oder Überläufer.
• Strecke nach Jagdjahr, Filter nach Wildart; Sichtungen mit Anzahl und Uhrzeit.
• Streckenliste teilen: eine Vorlage für deine eigene Meldung. Die App meldet nichts an Behörden.

GUT ZU WISSEN
• Kein Konto, keine Analyse-Dienste, keine KI. Alle Einträge, Fotos und dein Standort bleiben nur auf diesem iPhone. Sicherung als Datei.
• Das Kartenbild kommt von Apple-Karten und braucht Netz. Deine Einträge gehen immer auch ohne Netz.
• Keine Flurstücke, keine Eigentümer- oder Katasterdaten.
• 8 Sprachen, wählbar unter Ich → Aussehen und Sprache. Rechtsangaben (Nachtzeit, Jagdjahr) nach deutschem Bundesjagdgesetz; in Österreich und der Schweiz gelten eigene Regeln.

PREMIUM
• Gratis ohne Ablauf: 1 Revier, 8 Einrichtungen, Strecke und Sichtungen unbegrenzt, „Welcher Sitz passt heute?“, Büchsenlicht und Mond.
• Mit Premium: unbegrenzt Reviere und Einrichtungen, Strecke je Sitz, Streckenliste als Tabelle (CSV).
• Jährlich (7 Tage gratis für neue Abonnenten) oder monatlich, kein Wochenabo. Preis und ersten Abbuchungstag zeigt die App vor dem Kauf.
• Verlängert sich automatisch, wenn du nicht 24 Stunden vor Ablauf kündigst (iPhone-Einstellungen, dein Name, Abonnements). Zahlung über dein Apple-Konto.
• Nutzungsbedingungen: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Datenschutz: https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html

**Stichwörter (92):** jäger,hochsitz,ansitz,kanzel,kirrung,wildkamera,abschuss,streckenliste,jagdjahr,mond,rehwild

**Neu in dieser Version:** Erste Fassung: Revier zeichnen, Hochsitze und Einrichtungen setzen, „Welcher Sitz passt heute?“, Büchsenlicht und Mond, Strecke und Sichtungen nach Jagdjahr, 8 Sprachen.

## English (UK)

**Name, proposal (23):** VentoMap: Stands & Wind

**Subtitle (30):** Hunting ground, harvest, light

**Promotional text (156):** See which stand fits the wind before you go. Ground, high seats and harvests on one map, plus shooting light and moon. No account, data on your iPhone only.

**Description:**

VentoMap puts your hunting ground on your iPhone: boundary, high seats, harvests and sightings on one Apple map. Before you go out, you see which stand fits today's wind. No account; all entries stay on your iPhone.

THE MAP
• Draw your hunting ground: tap the boundary corners and the app shows the area in hectares.
• 13 facility types, from high seat and enclosed stand to bait site, trail camera and rescue point.
• Long-press the map to add a harvest, sighting or facility exactly there.
• Tap a stand: where your scent drifts in today's wind and the latest entry from there. Distance rings at 100–300 m if you like.

WHICH STAND FITS TODAY?
For each stand you choose the good wind directions; you set the wind by hand or, if you like, get it from Apple Weather, also for the coming days (only the rounded centre of your ground is sent to Apple). The map shows every stand in green, orange or red, with the reason.

HUNT TODAY
Sunrise and sunset, shooting light as a guide (civil twilight), night time under German hunting law (§ 19 BJagdG) as a note, and the moon phase. Calculated on your iPhone, even offline. Visibility and local law decide. With "Start sitting" the app keeps the stand, start and end.

HARVESTS AND SIGHTINGS
• Log a harvest in a few taps: species, sex, age class, weight, hunt type, stand, photo and note.
• Proper names such as roebuck, roe doe or yearling boar.
• Harvests by hunting year, filter by species; sightings with number and time.
• Share the harvest list: a template for your own report. The app reports nothing to authorities.

GOOD TO KNOW
• No account, no analytics, no AI. All entries, photos and your location stay on this iPhone only. Backup as a file.
• Map imagery comes from Apple Maps and needs a connection. Your entries always work offline.
• No land parcels, no owner or land registry data.
• 8 languages, chosen under Me → Appearance and language. Legal times (night time, hunting year) follow German federal hunting law; Austria and Switzerland have their own rules.

PREMIUM
• Free with no expiry: 1 hunting ground, 8 facilities, unlimited harvests and sightings, "Which stand fits today?", shooting light and moon.
• With Premium: unlimited hunting grounds and facilities, harvest per stand, harvest list as a table (CSV).
• Yearly (7-day free trial for new subscribers) or monthly, no weekly plan. The app shows the price and first charge date before you buy.
• Renews automatically unless cancelled at least 24 hours before the period ends (iPhone Settings, your name, Subscriptions). Charged to your Apple account.
• Terms of use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy policy: https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html

**Keywords (91):** hunter,high seat,stalking,game log,trail camera,bait site,moon phase,twilight,roe deer,boar

**What's new in this version:** First version: draw your hunting ground, place high seats and facilities, "Which stand fits today?", shooting light and moon, harvests and sightings by hunting year, 8 languages.

## Français

**Nom, proposition (27):** VentoMap: Territoire & vent

**Sous-titre (26):** Miradors, tableau, lumière

**Texte promotionnel (154):** Avant l'affût, voir quel poste convient au vent. Territoire, miradors et tableau sur une carte, lumière de tir et lune. Sans compte, données sur l'iPhone.

**Description :**

VentoMap met ton territoire sur l'iPhone : limite, miradors, tableau et observations sur une carte Apple. Avant l'affût, tu vois quel poste convient au vent du jour. Sans compte, toutes tes entrées restent sur ton iPhone.

LA CARTE
• Dessiner le territoire : touche les angles de la limite, l'app indique la surface en hectares.
• 13 types d'installations, du mirador et du mirador fermé à l'agrainage, la caméra de chasse et le point de secours.
• Appui long sur la carte : prélèvement, observation ou installation à cet endroit précis.
• Touche un poste : où part ton odeur avec le vent du jour et la dernière entrée de ce poste. Cercles 100–300 m si tu le souhaites.

QUEL POSTE CONVIENT AUJOURD'HUI ?
Pour chaque poste, tu choisis les bonnes directions du vent ; le vent, tu le règles à la main ou, si tu le souhaites, il vient de Météo Apple, aussi pour les jours suivants (seul le centre arrondi du territoire est envoyé à Apple). La carte montre chaque poste en vert, orange ou rouge, avec la raison.

AFFÛT DU JOUR
Lever et coucher du soleil, lumière de tir indicative (crépuscule civil), nuit selon le § 19 BJagdG (loi allemande) à titre indicatif et phase de lune. Calculé sur l'iPhone, même hors ligne. La visibilité et le droit local font foi. Avec « Commencer l'affût », l'app retient le poste, le début et la fin.

TABLEAU ET OBSERVATIONS
• Prélèvement en quelques touches : espèce, sexe, classe d'âge, poids, mode de chasse, poste, photo et note.
• Noms de chasse comme brocard, chevrette ou bête de compagnie.
• Tableau par saison de chasse, filtre par espèce ; observations avec nombre et heure.
• Partager le tableau de chasse : un modèle pour ta propre déclaration. L'app ne transmet rien aux autorités.

BON À SAVOIR
• Pas de compte, pas de services d'analyse, pas d'IA. Entrées, photos et position restent uniquement sur cet iPhone. Sauvegarde dans un fichier.
• Le fond de carte vient d'Apple Plans et nécessite une connexion. Tes entrées fonctionnent toujours hors ligne.
• Pas de parcelles, pas de données de propriétaires ni de cadastre.
• 8 langues, au choix sous Moi → Apparence et langue. Heure de nuit et année de chasse selon la loi fédérale allemande ; l’Autriche et la Suisse ont leurs propres règles.

PREMIUM
• Gratuit sans limite de durée : 1 territoire, 8 installations, tableau et observations illimités, « Quel poste convient aujourd'hui ? », lumière de tir et lune.
• Avec Premium : territoires et installations illimités, tableau par poste, tableau de chasse en tableur (CSV).
• Annuel (7 jours gratuits pour les nouveaux abonnés) ou mensuel, pas d'abonnement hebdomadaire. L'app affiche le prix et la date du premier prélèvement avant l'achat.
• Renouvellement automatique sauf résiliation au moins 24 heures avant la fin (Réglages de l'iPhone, ton nom, Abonnements). Paiement via ton compte Apple.
• Conditions d'utilisation : https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Confidentialité : https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html

**Mots-clés (96):** chasse,chasseur,affût,poste,battue,agrainage,caméra de chasse,lune,crépuscule,chevreuil,sanglier

**Nouveautés de cette version :** Première version : dessiner le territoire, placer miradors et installations, « Quel poste convient aujourd'hui ? », lumière de tir et lune, tableau et observations par saison, 8 langues.

## Español

**Nombre, propuesta (23):** VentoMap: Coto y viento

**Subtítulo (25):** Torretas, capturas y luna

**Texto promocional (154):** Antes de la espera, ve qué puesto encaja con el viento. Coto, torretas y capturas en un mapa, con luz de tiro y luna. Sin cuenta, datos solo en tu iPhone.

**Descripción:**

VentoMap lleva tu coto al iPhone: límite, torretas, capturas y avistamientos en un mapa de Apple. Antes de la espera ves qué puesto encaja con el viento de hoy. Sin cuenta; todas tus entradas se quedan en tu iPhone.

EL MAPA
• Dibujar el coto: toca las esquinas del límite y la app indica la superficie en hectáreas.
• 13 tipos de instalaciones, desde torreta y torreta cerrada hasta cebadero, cámara de fototrampeo y punto de rescate.
• Pulsación larga en el mapa: captura, avistamiento o instalación justo en ese punto.
• Toca un puesto: hacia dónde va tu olor con el viento de hoy y la última entrada de ese puesto. Anillos de 100–300 m si quieres.

¿QUÉ PUESTO ENCAJA HOY?
Para cada puesto eliges los vientos favorables; el viento lo fijas a mano o, si quieres, llega de El Tiempo de Apple, también para los próximos días (solo se envía a Apple el centro redondeado del coto). El mapa muestra cada puesto en verde, naranja o rojo, con el motivo.

ESPERA DE HOY
Salida y puesta del sol, luz de tiro orientativa (crepúsculo civil), noche según el § 19 BJagdG (ley alemana) como aviso y fase lunar. Calculado en el iPhone, también sin conexión. Mandan la visibilidad y la normativa local. Con «Empezar la espera» la app guarda puesto, inicio y fin.

CAPTURAS Y AVISTAMIENTOS
• Captura en pocos toques: especie, sexo, clase de edad, peso, modalidad, puesto, foto y nota.
• Nombres de caza como corzo macho, corza o primal.
• Capturas por temporada de caza, filtro por especie; avistamientos con número y hora.
• Compartir la lista de capturas: una plantilla para tu propia declaración. La app no comunica nada a las autoridades.

CONVIENE SABER
• Sin cuenta, sin servicios de análisis, sin IA. Entradas, fotos y ubicación se quedan solo en este iPhone. Copia de seguridad en un archivo.
• La imagen del mapa viene de Mapas de Apple y necesita conexión. Tus entradas funcionan siempre sin conexión.
• Sin parcelas catastrales ni datos de propietarios.
• 8 idiomas, a elegir en Yo → Aspecto e idioma. Hora nocturna y año cinegético según la ley federal alemana de caza; Austria y Suiza tienen sus propias normas.

PREMIUM
• Gratis y sin caducidad: 1 coto, 8 instalaciones, capturas y avistamientos ilimitados, «¿Qué puesto encaja hoy?», luz de tiro y luna.
• Con Premium: cotos e instalaciones ilimitados, capturas por puesto, lista de capturas como tabla (CSV).
• Anual (7 días gratis para nuevos suscriptores) o mensual, sin plan semanal. La app muestra el precio y la fecha del primer cargo antes de comprar.
• Se renueva automáticamente salvo cancelación al menos 24 horas antes del final (Ajustes del iPhone, tu nombre, Suscripciones). Cargo en tu cuenta de Apple.
• Términos de uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacidad: https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html

**Palabras clave (95):** caza,cazador,espera,puesto,cebadero,montería,rececho,fototrampeo,crepúsculo,corzo,jabalí,ciervo

**Novedades de esta versión:** Primera versión: dibujar el coto, colocar torretas e instalaciones, «¿Qué puesto encaja hoy?», luz de tiro y luna, capturas y avistamientos por temporada, 8 idiomas.

## Italiano

**Nome, proposta (25):** VentoMap: Riserva e vento

**Sottotitolo (30):** Altane, carniere, luce di tiro

**Testo promozionale (160):** Prima dell'aspetto, vedi quale postazione va bene col vento. Riserva, altane e carniere su una mappa, luce di tiro e luna. Senza account, dati solo sull'iPhone.

**Descrizione:**

VentoMap porta la tua riserva sull'iPhone: confine, altane, carniere e avvistamenti su una mappa Apple. Prima dell'aspetto vedi quale postazione va bene con il vento di oggi. Senza account; tutte le voci restano sul tuo iPhone.

LA MAPPA
• Disegna la riserva: tocca gli angoli del confine e l'app indica la superficie in ettari.
• 13 tipi di strutture, dall'altana e l'altana chiusa alla pasturazione, la fototrappola e il punto di soccorso.
• Pressione lunga sulla mappa: abbattimento, avvistamento o struttura proprio in quel punto.
• Tocca una postazione: dove va il tuo odore con il vento di oggi e l'ultima voce di quella postazione. Cerchi 100–300 m se vuoi.

QUALE POSTAZIONE VA BENE OGGI?
Per ogni postazione scegli i venti favorevoli; il vento lo imposti a mano o, se vuoi, arriva da Meteo Apple, anche per i giorni successivi (ad Apple va solo il centro arrotondato della riserva). La mappa mostra ogni postazione in verde, arancione o rosso, con il motivo.

ASPETTO DI OGGI
Alba e tramonto, luce di tiro indicativa (crepuscolo civile), notte secondo il § 19 BJagdG (legge tedesca) come indicazione e fase lunare. Calcolato sull'iPhone, anche offline. Contano la visibilità e la legge locale. Con «Inizia l'aspetto» l'app ricorda postazione, inizio e fine.

CARNIERE E AVVISTAMENTI
• Abbattimento in pochi tocchi: specie, sesso, classe d'età, peso, tipo di caccia, postazione, foto e nota.
• Nomi venatori come capriolo maschio, capriolo femmina o subadulto.
• Carniere per annata venatoria, filtro per specie; avvistamenti con numero e ora.
• Condividi il carniere: un modello per la tua comunicazione. L'app non invia nulla alle autorità.

BUONO A SAPERSI
• Nessun account, nessun servizio di analisi, nessuna IA. Voci, foto e posizione restano solo su questo iPhone. Backup in un file.
• L'immagine della mappa viene da Mappe di Apple e richiede la rete. Le tue voci funzionano sempre anche offline.
• Nessuna particella catastale, nessun dato sui proprietari.
• 8 lingue, a scelta in Io → Aspetto e lingua. Ora notturna e anno venatorio secondo la legge federale tedesca; Austria e Svizzera hanno regole proprie.

PREMIUM
• Gratis e senza scadenza: 1 riserva, 8 strutture, carniere e avvistamenti illimitati, «Quale postazione va bene oggi?», luce di tiro e luna.
• Con Premium: riserve e strutture illimitate, carniere per postazione, carniere come tabella (CSV).
• Annuale (7 giorni gratis per i nuovi abbonati) o mensile, nessun abbonamento settimanale. L'app mostra il prezzo e la data del primo addebito prima dell'acquisto.
• Rinnovo automatico se non disdici almeno 24 ore prima della scadenza (Impostazioni dell'iPhone, il tuo nome, Abbonamenti). Pagamento tramite il tuo account Apple.
• Condizioni d'uso: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy: https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html

**Parole chiave (90):** caccia,cacciatore,aspetto,postazione,pasturazione,fototrappola,braccata,capriolo,cinghiale

**Novità di questa versione:** Prima versione: disegna la riserva, posiziona altane e strutture, «Quale postazione va bene oggi?», luce di tiro e luna, carniere e avvistamenti per annata, 8 lingue.

## Português (Portugal)

**Nome, proposta (22):** VentoMap: Caça e vento

**Subtítulo (27):** Torres, abates, luz de tiro

**Texto promocional (146):** Antes da espera, vê que posto serve com o vento. Zona de caça, torres e abates num mapa, com luz de tiro e lua. Sem conta, dados só no teu iPhone.

**Descrição:**

A VentoMap leva a tua zona de caça para o iPhone: limite, torres de caça, abates e avistamentos num mapa da Apple. Antes da espera vês que posto serve com o vento de hoje. Sem conta; todos os registos ficam no teu iPhone.

O MAPA
• Desenhar zona de caça: toca nos cantos do limite e a app indica a área em hectares.
• 13 tipos de instalações, da torre de caça e do posto coberto à ceva, à foto-armadilha e ao ponto de resgate.
• Toque longo no mapa: abate, avistamento ou instalação exatamente nesse sítio.
• Toca num posto: para onde vai o teu cheiro com o vento de hoje e o último registo desse posto. Anéis de 100–300 m se quiseres.

QUE POSTO SERVE HOJE?
Para cada posto escolhes as direções de vento boas; o vento defines à mão ou, se quiseres, vem do Tempo da Apple, também para os próximos dias (só o centro arredondado da zona vai para a Apple). O mapa mostra cada posto a verde, laranja ou vermelho, com o motivo.

ESPERA HOJE
Nascer e pôr do sol, luz de tiro indicativa (crepúsculo civil), noite segundo o § 19 BJagdG (lei alemã) como nota e fase da lua. Calculado no iPhone, também sem rede. Decidem a visibilidade e a lei local. Com «Começar a espera» a app guarda posto, início e fim.

ABATES E AVISTAMENTOS
• Abate em poucos toques: espécie, sexo, classe de idade, peso, modalidade, posto, foto e nota.
• Nomes de caça como corço macho, corça ou marrão.
• Abates por época de caça, filtro por espécie; avistamentos com número e hora.
• Partilhar lista de abates: um modelo para a tua própria declaração. A app não comunica nada às autoridades.

BOM SABER
• Sem conta, sem serviços de análise, sem IA. Registos, fotos e localização ficam só neste iPhone. Cópia num ficheiro.
• A imagem do mapa vem do Mapas da Apple e precisa de rede. Os teus registos funcionam sempre sem rede.
• Sem parcelas cadastrais nem dados de proprietários.
• 8 idiomas, à escolha em Eu → Aspeto e idioma. Hora noturna e ano cinegético segundo a lei federal alemã da caça; a Áustria e a Suíça têm regras próprias.

PREMIUM
• Grátis e sem prazo: 1 zona de caça, 8 instalações, abates e avistamentos ilimitados, «Que posto serve hoje?», luz de tiro e lua.
• Com Premium: zonas de caça e instalações ilimitadas, abates por posto, lista de abates em tabela (CSV).
• Anual (7 dias grátis para novos subscritores) ou mensal, sem plano semanal. A app mostra o preço e a data da primeira cobrança antes da compra.
• Renova-se automaticamente se não cancelares pelo menos 24 horas antes do fim (Definições do iPhone, o teu nome, Subscrições). Pagamento pela tua conta Apple.
• Termos de utilização: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacidade: https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html

**Palavras-chave (83):** caçador,espera,posto,ceva,montaria,foto-armadilha,crepúsculo,lua,corço,javali,veado

**Novidades desta versão:** Primeira versão: desenhar zona de caça, colocar torres e instalações, «Que posto serve hoje?», luz de tiro e lua, abates e avistamentos por época, 8 idiomas.

## Nederlands

**Naam, voorstel (26):** VentoMap: Jachtveld & wind

**Ondertitel (29):** Hoogzit, afschot, schietlicht

**Promotietekst (162):** Zie voor de aanzit welke hoogzit bij de wind past. Jachtveld, hoogzitten en afschot op één kaart, met schietlicht en maan. Geen account, data alleen op je iPhone.

**Beschrijving:**

VentoMap zet je jachtveld op je iPhone: grens, hoogzitten, afschot en waarnemingen op één Apple-kaart. Voor de aanzit zie je welke hoogzit vandaag bij de wind past. Geen account; al je invoer blijft op je iPhone.

DE KAART
• Jachtveld tekenen: tik de hoeken van de grens aan, de app toont de oppervlakte in hectare.
• 13 soorten voorzieningen, van hoogzit en kansel tot lokplaats, wildcamera en reddingspunt.
• Lang drukken op de kaart: afschot, waarneming of voorziening precies daar invoeren.
• Tik op een hoogzit: waar je geur bij de wind van vandaag heen trekt en de laatste invoer van daar. Ringen 100–300 m als je wilt.

WELKE HOOGZIT PAST VANDAAG?
Per hoogzit kies je de goede windrichtingen; de wind stel je met de hand in of komt, als je wilt, van Apple Weer, ook voor de komende dagen (alleen het afgeronde midden van je jachtveld gaat naar Apple). De kaart toont elke hoogzit groen, oranje of rood, met de reden.

AANZIT VANDAAG
Zonsopgang en zonsondergang, schietlicht als richtwaarde (burgerlijke schemering), nachttijd volgens § 19 BJagdG (Duitse jachtwet) als hint en de maanfase. Berekend op je iPhone, ook zonder internet. Doorslaggevend zijn zicht en de plaatselijke wet. Met ‘Aanzit beginnen’ onthoudt de app zitplaats, begin en einde.

AFSCHOT EN WAARNEMINGEN
• Afschot in een paar tikken: wildsoort, geslacht, leeftijdsklasse, gewicht, jachtvorm, hoogzit, foto en notitie.
• Jachtnamen zoals reebok, reegeit of overloper.
• Afschot per jachtjaar, filter op wildsoort; waarnemingen met aantal en tijd.
• Afschotlijst delen: een sjabloon voor je eigen melding. De app meldt niets aan instanties.

GOED OM TE WETEN
• Geen account, geen analysediensten, geen AI. Invoer, foto's en locatie blijven alleen op deze iPhone. Back-up als bestand.
• Het kaartbeeld komt van Apple Kaarten en heeft internet nodig. Je invoer werkt altijd ook zonder internet.
• Geen kadastrale percelen, geen eigenaarsgegevens.
• 8 talen, te kiezen onder Ik → Weergave en taal. Nachttijd en jachtjaar volgens de Duitse federale jachtwet; Oostenrijk en Zwitserland hebben eigen regels.

PREMIUM
• Gratis zonder einddatum: 1 jachtveld, 8 voorzieningen, onbeperkt afschot en waarnemingen, ‘Welke hoogzit past vandaag?’, schietlicht en maan.
• Met Premium: onbeperkt jachtvelden en voorzieningen, afschot per hoogzit, afschotlijst als tabel (CSV).
• Per jaar (7 dagen gratis voor nieuwe abonnees) of per maand, geen weekabonnement. De app toont de prijs en de datum van de eerste afschrijving vóór de aankoop.
• Wordt automatisch verlengd, tenzij je minstens 24 uur voor het einde opzegt (iPhone-instellingen, je naam, Abonnementen). Betaling via je Apple-account.
• Gebruiksvoorwaarden: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Privacy: https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html

**Trefwoorden (82):** jacht,jager,aanzit,kansel,lokplaats,wildcamera,drijfjacht,bersjacht,maan,ree,zwijn

**Nieuw in deze versie:** Eerste versie: jachtveld tekenen, hoogzitten en voorzieningen plaatsen, ‘Welke hoogzit past vandaag?’, schietlicht en maan, afschot en waarnemingen per jachtjaar, 8 talen.

## Polski

**Nazwa, propozycja (25):** VentoMap: Łowisko i wiatr

**Podtytuł (30):** Ambony, pokot, świt i zmierzch

**Tekst promocyjny (158):** Przed zasiadką zobacz, która ambona pasuje do wiatru. Łowisko, ambony i pokot na jednej mapie, światło do strzału i księżyc. Bez konta, dane tylko na iPhonie.

**Opis:**

VentoMap przenosi twoje łowisko na iPhone'a: granica, ambony, pokot i obserwacje na jednej mapie Apple. Przed zasiadką widzisz, która ambona pasuje dziś do wiatru. Bez konta; wszystkie wpisy zostają na twoim iPhonie.

MAPA
• Narysuj łowisko: stuknij narożniki granicy, a aplikacja poda powierzchnię w hektarach.
• 13 rodzajów urządzeń, od ambony i ambony zakrytej po nęcisko, fotopułapkę i punkt ratunkowy.
• Długie przytrzymanie na mapie: odstrzał, obserwacja lub urządzenie dokładnie w tym miejscu.
• Stuknij ambonę: dokąd idzie twój zapach przy dzisiejszym wietrze, i ostatni wpis z tego miejsca. Pierścienie 100–300 m na życzenie.

KTÓRA AMBONA PASUJE DZIŚ?
Dla każdej ambony wybierasz dobre kierunki wiatru; wiatr ustawiasz ręcznie albo na życzenie pochodzi z Pogody Apple, także na kolejne dni (do Apple trafia tylko zaokrąglony środek łowiska). Mapa pokazuje każdą ambonę na zielono, pomarańczowo lub czerwono, z uzasadnieniem.

ZASIADKA DZIŚ
Wschód i zachód słońca, światło do strzału orientacyjnie (zmierzch cywilny), pora nocna wg § 19 BJagdG (niemieckie prawo łowieckie) jako wskazówka i faza księżyca. Liczone na iPhonie, także bez sieci. Decydują widoczność i prawo lokalne. Po „Zacznij zasiadkę” aplikacja zapamiętuje ambonę, początek i koniec.

POKOT I OBSERWACJE
• Odstrzał w kilku stuknięciach: gatunek, płeć, klasa wieku, masa, sposób polowania, ambona, zdjęcie i notatka.
• Łowieckie nazwy, jak rogacz, koza czy przelatek.
• Pokot według roku łowieckiego, filtr gatunku; obserwacje z liczbą i godziną.
• Udostępnij listę pokotu: wzór do własnego zgłoszenia. Aplikacja niczego nie zgłasza urzędom.

DOBRZE WIEDZIEĆ
• Bez konta, bez usług analitycznych, bez AI. Wpisy, zdjęcia i lokalizacja zostają tylko na tym iPhonie. Kopia zapasowa w pliku.
• Obraz mapy pochodzi z Map Apple i wymaga sieci. Twoje wpisy działają zawsze także bez sieci.
• Bez działek ewidencyjnych, bez danych właścicieli.
• 8 języków do wyboru w Ja → Wygląd i język. Pora nocna i rok łowiecki według niemieckiej federalnej ustawy łowieckiej; Austria i Szwajcaria mają własne przepisy.

PREMIUM
• Za darmo bez limitu czasu: 1 łowisko, 8 urządzeń, nieograniczony pokot i obserwacje, „Która ambona pasuje dziś?”, światło do strzału i księżyc.
• Z Premium: nieograniczona liczba łowisk i urządzeń, pokot na ambonę, lista pokotu jako tabela (CSV).
• Rocznie (7 dni za darmo dla nowych subskrybentów) lub miesięcznie, bez planu tygodniowego. Cenę i datę pierwszego obciążenia aplikacja pokazuje przed zakupem.
• Odnawia się automatycznie, jeśli nie anulujesz co najmniej 24 godziny przed końcem okresu (Ustawienia iPhone'a, twoje imię i nazwisko, Subskrypcje). Płatność przez konto Apple.
• Warunki korzystania: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
• Prywatność: https://nielspiter.github.io/Neue-App/jagdkarte/privacy.html

**Słowa kluczowe (86):** polowanie,myśliwy,zasiadka,ambona,nęcisko,fotopułapka,podchód,księżyc,sarna,dzik,jeleń

**Nowości w tej wersji:** Pierwsza wersja: rysowanie łowiska, ambony i urządzenia na mapie, „Która ambona pasuje dziś?”, światło do strzału i księżyc, pokot i obserwacje według roku łowieckiego, 8 języków.

## Store-Bilder (Reihenfolge, nur echte Bildschirme der App, je Sprache aus `screenshots.txt`)

1. Karte mit Revier und Sitzen in Grün/Orange/Rot (`02-karte`). Überschrift: „Welcher Sitz passt heute zum Wind?“
2. Sitzseite mit Windkranz, Geruchsfahne und „Ansitz beginnen“ (`03-sitz`). „Jeder Sitz auf einen Blick“
3. Ansitz heute mit Büchsenlicht, Nachtzeit und Mond (`17-ansitz`). „Büchsenlicht und Mond, auf dem iPhone gerechnet“
4. Abschuss eintragen (`04-abschuss`). „Abschuss in wenigen Tipps“
5. Strecke nach Jagdjahr (`05-strecke`). „Strecke und Streckenliste je Jagdjahr“
6. Ich mit Revier, Größe und Wind bei Erfolgen (`18-ich`). „Kein Konto. Deine Daten bleiben auf dem iPhone.“
7. Dunkel: Karte (`08-karte-dunkel`). „Auch für den frühen Ansitz“

## Hinweise für die Apple-Prüfung (Entwurf)

- Kein Konto nötig. Gratis-Stufe ohne Ablauf (1 Revier, 8 Einrichtungen); zum Testen des Abos ein Sandbox-Konto verwenden.
- Bildschirmfoto-Modus nur über Startargumente (`-shotStage`, `-seedDemo`), im Store-Build nicht erreichbar.
- Keine KI und kein Datenversand an eigene Server; Standort nur auf dem Gerät; Kartenbild von Apple-Karten.
- 4.3: eigener Nutzen im Datenblatt `APP.md` („Welcher Sitz passt heute?“, Büchsenlicht und Mond auf dem Gerät, Sitz-Karte mit
  Ringen, Strecke nach Jagdjahr mit weidmännischen Namen, Strecke je Sitz).

## Offene Punkte (vor dem Einreichen)

- Name im App Store und Marke prüfen (Inhaber): „VentoMap“ (entschieden 14.12., `marke/NAME.md`). Markenprüfung DPMA/EUIPO/USPTO und Domains vor dem Einreichen (koordination/FUER_NIELS_AM_ENDE.md).
- Preis in App Store Connect anlegen und abgleichen (Vorschlag 22,99 €/Jahr mit 7 Tagen gratis, 2,99 €/Monat, `APP.md`); erst
  danach Preise in andere Unterlagen übernehmen. Im Store-Text bleiben Beträge weg.
- Bildschirmfotos je Sprache (8 Sprachen × hell/dunkel nach `screenshots.txt`) erzeugen und prüfen; Überschriften der Bilder
  übersetzen. Bezahlseite und Fragebogen zeigen bis zur Kern-Aufgabe nur Deutsch oder Englisch (`SOLL.md` 9a): diese Bilder in den
  übrigen Sprachen nicht verwenden.
- Store-Texte FR, ES, IT, PT, NL, PL von einem zweiten Modell oder Muttersprachlern gegenlesen lassen (Jagd-Fachwörter, Stichwörter
  je Markt). Klären, ob die Store-Einträge außerhalb von DE/AT/CH überhaupt veröffentlicht werden sollen, da die App für die Jagd in
  Deutschland gebaut ist (Rechtsangaben nach deutschem Bundesjagdgesetz; AT/CH haben eigene Regeln).
- Name und Anschrift in `docs/jagdkarte/privacy.html`, Support-Adresse in `support.html` (Inhaber); Datenschutz-Link vorher prüfen.
- Später, erst nach Bau und Bildschirmfotos bewerben: geprüfte Jagdzeiten je Land, Heatmap nach
  Tageszeit, Webversion mit iCloud-Abgleich.
- App-Eintrag in App Store Connect fehlt noch (Frage an den Inhaber, `UEBERGABE.md`).
