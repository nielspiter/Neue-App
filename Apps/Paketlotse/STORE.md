# Pakuno (Projektordner Paketlotse): Store-Paket (Entwurf, Stand 22.12.2026)

Nichts hiervon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11) und mit dem Ja des Inhabers.
Grundlage: App-Stand `claude/paket-leitbild` (Prüflauf 49292561459 grün), `SOLL.md`, `APP.md`.

Regeln für diesen Text:
- Keine „Live-Verfolgung“, keine Ankunftszeit versprechen. Der Stand kommt vom Paketdienst (Seite auf Tippen) oder vom Nutzer.
  Automatische Abfrage erst erwähnen, wenn sie gebaut ist.
- Keine fremden App-Namen. Paketdienste werden nur in der Beschreibung genannt (die App öffnet deren Seiten), mit dem Satz,
  dass Pakuno unabhängig ist. In Stichwörtern keine Markennamen (Richtlinie 2.3.7).
- Datenschutz wie im Datenblatt: Sendungen werden nur in der App auf dem iPhone gespeichert; die Kamera liest nur die Nummer;
  „Bei … ansehen“ schickt die Sendungsnummer an den Paketdienst. Nie pauschal „alles bleibt auf dem iPhone“.
- Keine festen Euro-Beträge, solange die Preise nicht in App Store Connect angelegt und abgeglichen sind.
- Längen: Name/Untertitel ≤ 30, Werbetext ≤ 170, Stichwörter ≤ 100 Zeichen (nachgezählt mit `len()` am 14.12.2026).

## Botschaften gegen die Ärgernisse im Markt

| Ärgernis | Unsere Aussage | Darf stehen, weil |
| --- | --- | --- |
| Werbung in Tracking-Apps | „Keine Werbung.“ | kein Werbe-Baustein im Code |
| Status hängt, erfundene Zeiten | „Der Stand kommt vom Paketdienst oder von dir – nie geraten.“ | Zeitleiste mit Herkunft je Eintrag |
| Konto-Zwang, Postfach-Zugriff | „Kein Konto, kein Zugriff aufs Postfach.“ | keine Anmeldung, Einfügen statt Mail-Lesen |
| Abo-Ärger | „Bis 5 offene Sendungen gratis. Kein Wochenabo.“ | `Ledger.freeOpenShipments = 5`, nur Jahr/Monat |
| Rücksendung vergessen, Geld nicht da | „Rücksende-Wächter zeigt, wie viel Geld noch kommt.“ | `ReturnsView`, Erinnerungen |

## Deutsch

**Name (17):** Pakuno: Sendungen

**Untertitel (28):** Pakete, Abholen und Retouren

**Werbetext (140):** Alle Pakete in einer Liste: was heute kommt, was du abholen musst, wo noch Geld aus einer Rücksendung fehlt. Scannen oder einfügen – fertig.

**Stichwörter (93):** paket,sendungsverfolgung,tracking,retoure,rücksendung,abholen,packstation,lieferung,paketshop

**Beschreibung:**
Pakuno bringt Ordnung in deine Bestellungen.

SENDUNG IN DREI TIPPS
Plus tippen, Etikett scannen oder Nummer aus der Versandmail einfügen, speichern. Den Paketdienst erkennt die App an der Nummer. Passt eine Nummer zu mehreren Diensten, fragt sie nach, statt zu raten.

ALLES AUF EINEN BLICK
Heute erwartet, abholen, unterwegs, zugestellt – sauber getrennt. Zu jeder Sendung eine Zeitleiste, die zeigt, woher jeder Eintrag stammt. Mit einem Tipp öffnest du die Verfolgungsseite des Paketdienstes.

ABHOLEN OHNE SUCHEN
Abholcode groß zum Vorzeigen, Ort und Frist. Am Tag vor der Frist erinnert dich die App.

RÜCKSENDE-WÄCHTER
Was geht zurück, bis wann, wann abgeschickt, wann das Geld da sein sollte. Oben steht, wie viel Geld noch kommt. Erinnerungen an Rücksendefrist und Erstattung.

EHRLICH
Kein Konto, keine Werbung, kein Zugriff auf dein Postfach. Deine Sendungen werden nur in der App auf deinem iPhone gespeichert. Sicherst du dein iPhone mit iCloud oder am Computer, liegen die Daten auch in dieser Sicherung. Die Kamera liest nur die Nummer, das Bild wird nicht gespeichert. Erst wenn du „Beim Paketdienst ansehen“ tippst, geht die Sendungsnummer an den Dienst.

Funktioniert mit DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichischer Post, Schweizer Post, PostNL und weltweit über 17TRACK. Pakuno ist unabhängig und gehört zu keinem Paketdienst.

Gratis: bis zu 5 offene Sendungen und 2 offene Retouren mit allen Grundfunktionen. Pakuno Plus (Jahresabo mit 7 Tagen Gratis-Test oder Monatsabo) hebt die Grenzen auf. Kein Wochenabo. Kündbar jederzeit in den iPhone-Einstellungen.

In 8 Sprachen: Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch.

**Neu in 1.0:** Erste Fassung.

## English

**Name (17):** Pakuno: Shipments

**Subtitle (28):** Parcels, pickups and returns

**Promotional text (141):** All your parcels in one list: what arrives today, what to pick up, where a refund is still missing. Scan or paste – done. No account, no ads.

**Keywords (83):** parcel,package,tracking,return,refund,pickup,locker,delivery,order,shipment,tracker

**Description:**
Pakuno brings order to your orders.

A PARCEL IN THREE TAPS
Tap +, scan the label or paste the number from the shipping email, save. The app recognizes the carrier from the number. If a number fits several carriers, it asks instead of guessing.

EVERYTHING AT A GLANCE
Expected today, to pick up, on the way, delivered – neatly separated. Every parcel has a timeline that shows where each entry comes from. One tap opens the carrier’s tracking page.

PICK UP WITHOUT SEARCHING
Pickup code in large type to show, place and deadline. The day before the deadline the app reminds you.

RETURNS WATCH
What goes back, by when, when it was sent, when the money should arrive. At the top you see how much money is still to come. Reminders for the return deadline and the refund.

HONEST
No account, no ads, no access to your mailbox. Your parcels are stored only in the app on your iPhone. If you back up your iPhone with iCloud or a computer, the data is also in that backup. The camera reads only the number, the image is not saved. Only when you tap “View at the carrier” is the tracking number sent to the carrier.

Works with DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichische Post, Swiss Post, PostNL and worldwide via 17TRACK. Pakuno is independent and does not belong to any carrier.

Free: up to 5 open shipments and 2 open returns with all basic features. Pakuno Plus (yearly with a 7-day free trial, or monthly) lifts the limits. No weekly subscription. Cancel anytime in the iPhone settings.

In 8 languages: German, English, French, Spanish, Italian, Portuguese, Dutch, Polish.

## Français

**Name (13):** Pakuno: Colis

**Untertitel (26):** Colis, retraits et retours

**Werbetext (169):** Tous tes colis dans une liste : ce qui arrive aujourd’hui, ce que tu dois retirer, où un remboursement manque encore. Scanne ou colle, c’est fait. Sans compte, sans pub.

**Stichwörter (80):** suivi,retour,remboursement,retrait,livraison,commande,casier,expédition,traqueur

**Beschreibung:**
Pakuno met de l’ordre dans tes commandes.

UN COLIS EN TROIS TOUCHES
Touche +, scanne l’étiquette ou colle le numéro de l’e-mail d’expédition, enregistre. L’app reconnaît le transporteur grâce au numéro. Si un numéro correspond à plusieurs transporteurs, elle te demande au lieu de deviner.

TOUT D’UN COUP D’ŒIL
Attendus aujourd’hui, à retirer, en route, livrés – bien séparés. Pour chaque colis, une chronologie qui montre d’où vient chaque entrée. D’un simple toucher, tu ouvres la page de suivi du transporteur.

RETIRER SANS CHERCHER
Code de retrait en grand pour le présenter, lieu et délai. La veille de l’échéance, l’app te le rappelle.

GARDIEN DES RETOURS
Ce qui repart, jusqu’à quand, quand c’est envoyé, quand l’argent devrait arriver. En haut, l’argent qu’il te reste à recevoir. Rappels pour le délai de retour et le remboursement.

HONNÊTE
Pas de compte, pas de publicité, aucun accès à ta messagerie. Tes colis sont enregistrés uniquement dans l’app, sur ton iPhone. Si tu sauvegardes ton iPhone avec iCloud ou un ordinateur, les données figurent aussi dans cette sauvegarde. La caméra lit seulement le numéro, l’image n’est pas enregistrée. Ce n’est que lorsque tu touches « Voir chez le transporteur » que le numéro de suivi est envoyé au transporteur.

Fonctionne avec DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichische Post, Swiss Post, PostNL et dans le monde entier via 17TRACK. Pakuno est indépendant et n’appartient à aucun transporteur.

Gratuit : jusqu’à 5 envois en cours et 2 retours en cours avec toutes les fonctions de base. Pakuno Plus (à l’année avec 7 jours d’essai gratuit, ou au mois) supprime les limites. Pas d’abonnement hebdomadaire. Résiliable à tout moment dans les réglages de l’iPhone.

En 8 langues : allemand, anglais, français, espagnol, italien, portugais, néerlandais, polonais.

**Neu in 1.0:** Première version.

## Español

**Name (14):** Pakuno: Envíos

**Untertitel (30):** Paquetes, recogida, devolución

**Werbetext (153):** Todos tus paquetes en una lista: qué llega hoy, qué tienes que recoger, dónde falta aún un reembolso. Escanea o pega y listo. Sin cuenta, sin publicidad.

**Stichwörter (81):** seguimiento,devolución,reembolso,recogida,entrega,pedido,paquete,taquilla,rastreo

**Beschreibung:**
Pakuno pone orden en tus pedidos.

UN ENVÍO EN TRES TOQUES
Toca +, escanea la etiqueta o pega el número del correo de envío y guarda. La app reconoce la empresa de transporte por el número. Si un número encaja con varias, te pregunta en lugar de adivinar.

TODO DE UN VISTAZO
Esperados hoy, para recoger, en camino, entregados: bien separados. Para cada envío, una cronología que muestra de dónde viene cada entrada. Con un toque abres la página de seguimiento de la empresa de transporte.

RECOGER SIN BUSCAR
Código de recogida en grande para enseñarlo, lugar y plazo. El día antes del plazo, la app te lo recuerda.

VIGILANTE DE DEVOLUCIONES
Qué vuelve, hasta cuándo, cuándo se envió y cuándo debería llegar el dinero. Arriba, el dinero que aún falta por recibir. Recordatorios del plazo de devolución y del reembolso.

CON HONESTIDAD
Sin cuenta, sin publicidad, sin acceso a tu buzón de correo. Tus envíos solo se guardan en la app, en tu iPhone. Si haces una copia de tu iPhone en iCloud o en un ordenador, los datos también están en esa copia. La cámara solo lee el número; la imagen no se guarda. Solo cuando tocas «Ver en la empresa de transporte» se envía el número de seguimiento a la empresa.

Funciona con DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichische Post, Swiss Post, PostNL y en todo el mundo a través de 17TRACK. Pakuno es independiente y no pertenece a ninguna empresa de transporte.

Gratis: hasta 5 envíos abiertos y 2 devoluciones abiertas con todas las funciones básicas. Pakuno Plus (anual con 7 días de prueba gratis, o mensual) elimina los límites. Sin suscripción semanal. Cancelable en cualquier momento en los ajustes del iPhone.

En 8 idiomas: alemán, inglés, francés, español, italiano, portugués, neerlandés, polaco.

**Neu in 1.0:** Primera versión.

## Italiano

**Name (18):** Pakuno: Spedizioni

**Untertitel (21):** Pacchi, ritiri e resi

**Werbetext (169):** Tutti i tuoi pacchi in un elenco: cosa arriva oggi, cosa devi ritirare, dove manca ancora un rimborso. Scansiona o incolla e hai finito. Senza account, senza pubblicità.

**Stichwörter (80):** pacco,tracking,reso,rimborso,ritiro,consegna,ordine,locker,tracciamento,corriere

**Beschreibung:**
Pakuno mette ordine nei tuoi acquisti online.

UNA SPEDIZIONE IN TRE TOCCHI
Tocca +, scansiona l’etichetta o incolla il numero dell’e-mail di spedizione, salva. L’app riconosce il corriere dal numero. Se un numero corrisponde a più corrieri, te lo chiede invece di tirare a indovinare.

TUTTO A COLPO D’OCCHIO
Attesi oggi, da ritirare, in viaggio, consegnati: ben separati. Per ogni spedizione una cronologia che mostra da dove proviene ogni voce. Con un tocco apri la pagina di tracking del corriere.

RITIRARE SENZA CERCARE
Codice di ritiro in grande da mostrare, luogo e scadenza. Il giorno prima della scadenza l’app te lo ricorda.

GUARDIANO DEI RESI
Cosa torna indietro, entro quando, quando è stato spedito, quando dovrebbe arrivare il rimborso. In alto il denaro ancora in arrivo. Promemoria per il termine del reso e per il rimborso.

CON ONESTÀ
Nessun account, nessuna pubblicità, nessun accesso alla tua casella di posta. Le tue spedizioni vengono salvate solo nell’app, sul tuo iPhone. Se fai il backup dell’iPhone con iCloud o un computer, i dati si trovano anche in quel backup. La fotocamera legge solo il numero, l’immagine non viene salvata. Solo quando tocchi «Vedi sul sito del corriere» il numero di spedizione viene inviato al corriere.

Funziona con DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichische Post, Swiss Post, PostNL e in tutto il mondo tramite 17TRACK. Pakuno è indipendente e non appartiene a nessun corriere.

Gratis: fino a 5 spedizioni aperte e 2 resi aperti con tutte le funzioni di base. Pakuno Plus (annuale con 7 giorni di prova gratis, o mensile) elimina i limiti. Nessun abbonamento settimanale. Disdicibile in qualsiasi momento nelle impostazioni dell’iPhone.

In 8 lingue: tedesco, inglese, francese, spagnolo, italiano, portoghese, olandese, polacco.

**Neu in 1.0:** Prima versione.

## Português

**Name (18):** Pakuno: Encomendas

**Untertitel (28):** Pacotes, levantar e devolver

**Werbetext (165):** Todas as suas encomendas numa lista: o que chega hoje, o que tem de levantar, onde ainda falta um reembolso. Digitalize ou cole – pronto. Sem conta, sem publicidade.

**Stichwörter (97):** pacote,seguimento,devolução,reembolso,levantamento,entrega,pedido,rastreio,compras,transportadora

**Beschreibung:**
O Pakuno põe ordem nas suas compras online.

UMA ENCOMENDA EM TRÊS TOQUES
Toque em +, digitalize a etiqueta ou cole o número do e-mail de envio e guarde. A app reconhece a transportadora pelo número. Se um número corresponder a várias transportadoras, pergunta em vez de adivinhar.

TUDO NUM RELANCE
Esperadas hoje, a levantar, a caminho, entregues – bem separadas. Para cada encomenda, uma cronologia que mostra de onde vem cada entrada. Com um toque abre a página de seguimento da transportadora.

LEVANTAR SEM PROCURAR
Código de levantamento em grande para mostrar, local e prazo. No dia anterior ao prazo, a app avisa-o.

GUARDA DAS DEVOLUÇÕES
O que volta, até quando, quando foi enviado, quando o dinheiro deve chegar. Em cima, o dinheiro que ainda falta receber. Lembretes do prazo de devolução e do reembolso.

COM HONESTIDADE
Sem conta, sem publicidade, sem acesso à sua caixa de correio. As suas encomendas são guardadas apenas na app, no seu iPhone. Se fizer uma cópia de segurança do iPhone no iCloud ou num computador, os dados também ficam nessa cópia. A câmara lê só o número, a imagem não é guardada. Só quando toca em «Ver na transportadora» é que o número de seguimento é enviado à transportadora.

Funciona com DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichische Post, Swiss Post, PostNL e em todo o mundo através do 17TRACK. O Pakuno é independente e não pertence a nenhuma transportadora.

Grátis: até 5 encomendas em aberto e 2 devoluções em aberto com todas as funções básicas. O Pakuno Plus (anual com 7 dias de teste grátis, ou mensal) elimina os limites. Sem subscrição semanal. Cancelável a qualquer momento nas definições do iPhone.

Em 8 idiomas: alemão, inglês, francês, espanhol, italiano, português, neerlandês, polaco.

**Neu in 1.0:** Primeira versão.

## Nederlands

**Name (17):** Pakuno: Zendingen

**Untertitel (30):** Pakketten, ophalen en retouren

**Werbetext (159):** Al je pakketten in één lijst: wat vandaag komt, wat je moet ophalen, waar nog geld van een retour mist. Scannen of plakken – klaar. Geen account, geen reclame.

**Stichwörter (87):** pakket,tracking,retour,terugbetaling,afhaalpunt,bezorging,bestelling,tracken,pakketpunt

**Beschreibung:**
Pakuno brengt orde in je bestellingen.

EEN ZENDING IN DRIE TIKKEN
Tik op +, scan het etiket of plak het nummer uit de verzendmail en bewaar. De app herkent de vervoerder aan het nummer. Past een nummer bij meerdere vervoerders, dan vraagt ze het je in plaats van te gokken.

ALLES IN ÉÉN OOGOPSLAG
Vandaag verwacht, ophalen, onderweg, bezorgd – netjes gescheiden. Bij elke zending een tijdlijn die laat zien waar elke vermelding vandaan komt. Met één tik open je de trackingpagina van de vervoerder.

OPHALEN ZONDER ZOEKEN
Afhaalcode groot om te laten zien, plaats en termijn. De dag voor de termijn herinnert de app je eraan.

RETOURENWACHTER
Wat teruggaat, tot wanneer, wanneer verstuurd, wanneer het geld er moet zijn. Bovenaan staat hoeveel geld er nog komt. Herinneringen voor de retourtermijn en de terugbetaling.

EERLIJK
Geen account, geen reclame, geen toegang tot je mailbox. Je zendingen worden alleen in de app op je iPhone bewaard. Maak je een reservekopie van je iPhone met iCloud of een computer, dan staan de gegevens ook in die reservekopie. De camera leest alleen het nummer, het beeld wordt niet bewaard. Pas als je op „Bekijk bij de vervoerder” tikt, gaat het trackingnummer naar de vervoerder.

Werkt met DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichische Post, Swiss Post, PostNL en wereldwijd via 17TRACK. Pakuno is onafhankelijk en hoort bij geen enkele vervoerder.

Gratis: tot 5 open zendingen en 2 open retouren met alle basisfuncties. Pakuno Plus (per jaar met 7 dagen gratis proberen, of per maand) heft de grenzen op. Geen weekabonnement. Altijd opzegbaar in de iPhone-instellingen.

In 8 talen: Duits, Engels, Frans, Spaans, Italiaans, Portugees, Nederlands, Pools.

**Neu in 1.0:** Eerste versie.

## Polski

**Name (17):** Pakuno: Przesyłki

**Untertitel (23):** Paczki, odbiór i zwroty

**Werbetext (164):** Wszystkie paczki na jednej liście: co przyjdzie dziś, co musisz odebrać, gdzie brakuje jeszcze pieniędzy za zwrot. Skanuj lub wklej – gotowe. Bez konta, bez reklam.

**Stichwörter (74):** paczka,śledzenie,zwrot,odbiór,paczkomat,dostawa,zamówienie,kurier,tracking

**Beschreibung:**
Pakuno porządkuje twoje zamówienia.

PRZESYŁKA W TRZECH DOTKNIĘCIACH
Dotknij +, zeskanuj etykietę albo wklej numer z maila o wysyłce i zapisz. Aplikacja rozpoznaje przewoźnika po numerze. Jeśli numer pasuje do kilku przewoźników, pyta zamiast zgadywać.

WSZYSTKO NA JEDNYM EKRANIE
Oczekiwane dziś, do odbioru, w drodze, doręczone – wyraźnie rozdzielone. Przy każdej przesyłce oś czasu pokazująca, skąd pochodzi każdy wpis. Jednym dotknięciem otwierasz stronę śledzenia przewoźnika.

ODBIÓR BEZ SZUKANIA
Kod odbioru dużą czcionką do pokazania, miejsce i termin. Dzień przed terminem aplikacja ci o tym przypomni.

STRÓŻ ZWROTÓW
Co wraca, do kiedy, kiedy wysłane, kiedy pieniądze powinny być na koncie. U góry widać, ile pieniędzy jeszcze wróci. Przypomnienia o terminie zwrotu i o zwrocie pieniędzy.

UCZCIWIE
Bez konta, bez reklam, bez dostępu do twojej skrzynki pocztowej. Twoje przesyłki są zapisywane tylko w aplikacji na twoim iPhonie. Jeśli tworzysz kopię zapasową iPhone’a w iCloud lub na komputerze, dane są też w tej kopii. Aparat odczytuje tylko numer, obraz nie jest zapisywany. Dopiero gdy dotkniesz „Zobacz u przewoźnika”, numer przesyłki trafia do przewoźnika.

Działa z DHL, Deutsche Post, Hermes, DPD, GLS, UPS, FedEx, Amazon, Österreichische Post, Swiss Post, PostNL oraz na całym świecie przez 17TRACK. Pakuno jest niezależny i nie należy do żadnego przewoźnika.

Za darmo: do 5 otwartych przesyłek i 2 otwarte zwroty ze wszystkimi podstawowymi funkcjami. Pakuno Plus (rocznie z 7 dniami próby za darmo lub miesięcznie) znosi limity. Bez subskrypcji tygodniowej. Można zrezygnować w każdej chwili w ustawieniach iPhone’a.

W 8 językach: niemiecki, angielski, francuski, hiszpański, włoski, portugalski, holenderski, polski.

**Neu in 1.0:** Pierwsza wersja.

## Offene Punkte
- Bildschirmfotos je Sprache (Workflow `screenshots.yml`, Startargumente `-seedDemo YES -startTab shipments|pickup|returns`).
- Datenschutzseite `paketlotse/privacy.html` und Hilfe-Seite auf GitHub Pages anlegen.
- Datenschutzangaben in App Store Connect: „Keine Daten erhoben“ (keine Übertragung an uns; die Paketdienst-Seite öffnet sich im Browser).

## Zusagen und wo sie im Quelltext stehen (Pfade ab `Apps/Paketlotse/Sources/`)

| Zusage | Stelle |
|---|---|
| Etikett scannen oder Nummer einfügen, drei Tipps | `Views/AddShipmentView.swift` (`LabelScanner`, `PasteBar`, `save`) |
| Paketdienst an der Nummer erkennen, bei mehreren nachfragen | `Carriers.swift` (`detect`, `isCertain`, `fieldText`) |
| heute, abholen, unterwegs, zugestellt getrennt | `Models.swift` (`Ledger.group`), `Views/ShipmentsView.swift` |
| Zeitleiste mit Herkunft jedes Eintrags | `Views/ShipmentDetailView.swift` (`verlauf`, `VerlaufZeile`) |
| ein Tipp öffnet die Seite des Paketdienstes | `Carriers.swift` (`trackingURL`), `ShipmentDetailView` (die Zwischenablage bleibt unberührt) |
| Abholcode groß, Ort und Frist | `Views/Code.swift` (`GrosserCode`), `Views/PickupView.swift` (`AbholTeil`) |
| Erinnerung vor der Abholfrist, Rücksendefrist, Erstattung | `PaketlotseApp.swift` (`ReminderPlanner`) |
| wie viel Geld noch kommt | `Models.swift` (`Ledger.refundPendingSum`), `Views/ReturnsView.swift` |
| 5 Sendungen und 2 Retouren gratis | `Models.swift` (`freeOpenShipments`, `freeOpenReturns`) |
| Kamera liest nur die Nummer, Bild wird nicht gespeichert | `LabelScanner` (nur erkannter Text, kein Foto) |
| kein Konto, keine Werbung, kein Postfach | kein solcher Baustein im Quelltext |

Nicht zugesagt, weil es das nicht gibt: automatische Abfrage beim Paketdienst.
