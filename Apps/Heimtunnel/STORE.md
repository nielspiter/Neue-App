# Homevia (Arbeitsordner Heimtunnel): Store-Texte in 8 Sprachen – Entwurf, Stand 15.12.2026

Nichts davon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11), der Freigabe-Sperre (SOLL.md 23:40 Nr. 3: Variante C, Katalog, Astra) und mit dem Ja des Inhabers.
Name **Homevia** ist vorläufig (Astra-Abstimmung + Markenprüfung offen, HUERDEN.md). Gegenlesen durch Muttersprachler/Astra steht aus.

Regeln für diese Texte:
- Beworben wird nur, was gebaut und getestet ist (Stand Commit 369deb43, Prüflauf 49444379661 grün): IPsec/IKEv2, WireGuard per QR-Code/Datei, Auto-Schutz, Notbremse, WLAN-Prüfung, Tagebuch, mehrere Zuhause. WireGuard ist kein Stichwort (gleichnamige App, Richtlinie 2.3.7), nur beschreibend mit Markenhinweis.
- Keine fremden App- oder Anbieternamen (Richtlinie 2.3.7); FRITZ!Box nur beschreibend im Text, nie in Name, Untertitel oder Stichwörtern, mit Markenhinweis. MyFRITZ!/DynDNS nicht mehr im Store-Text (Astra: als Erreichbarkeits-Versprechen zu optimistisch).
- Kein „anonym“, kein „Streaming freischalten“, keine Länderwahl: Der Nutzer surft mit der Adresse seines eigenen Anschlusses.
- Schutz-Aussagen zurückhaltend: keine absolute Sicherheitsgarantie („hilft zu verhindern“ statt „nichts geht vorbei“); „Tunnel aktiv“ statt „du warst geschützt“.
- Kein fester Preis im Text, solange der Einmalkauf nicht in App Store Connect angelegt ist (Annahme 9,99 €). Gratis und Plus getrennt aufgeführt, Automatik im Werbetext immer als Plus gekennzeichnet.
- Anrede wie in der App: du/you/tu/tú/tu/tu/je/Ty (Inhaber-Gespräch bleibt Sie). Funktionsnamen wie in der App (texte/*.py): EN Disconnect protection / Connection history, FR Protection en cas de coupure / Journal, ES Protección ante desconexiones / Historial, IT Protezione in caso di disconnessione / Cronologia, PT Proteção em caso de interrupção / Histórico, NL Beveiliging bij verbindingsverlies / Logboek / thuisnetwerk, PL Ochrona po zerwaniu połączenia / Dziennik / Automatyczna ochrona; DE bleibt Notbremse / Tagebuch / Zuhause.
- Datenschutz genau: „Homevia übermittelt keine Nutzungsdaten an uns“; kein Verweis auf das Datenblatt als Beweis (Astra: Zirkelschluss). Vor dem Einreichen Datenfluss prüfen (PRUEFNOTIZ.md).
- Grenzen: Name und Untertitel ≤ 30 Zeichen, Werbetext ≤ 170 Zeichen, Stichwörter ≤ 100 Bytes, Beschreibung ≤ 4000 Zeichen (nachgezählt mit Python, NFC).
- Datenschutz-Dateien (27.12.2026, Apple „Describing use of required reason API“: jedes Bündel mit eigenem Programm meldet, was dieses Programm benutzt): Die App (`Resources/PrivacyInfo.xcprivacy`) meldet nur UserDefaults (CA92.1); sie enthält den Foto-Kern nicht und liest keine Datei-Zeitstempel. Die Tunnel-Erweiterung hat eine eigene (`Tunnel/PrivacyInfo.xcprivacy`): Datei-Zeitstempel (C617.1) und Zeit seit dem Start (35F9.1), beides wegen der Go-Laufzeit in WireGuard. Der Test `testDatenschutzDateienLiegenBei` prüft, dass beide in der fertigen App liegen.
- Astra frage-store-vpn-1 eingearbeitet (15.12.): übernommen: neue Untertitel, Werbetexte, Beschreibungen und Stichwörter aller 8 Sprachen (um WireGuard, IPsec/IKEv2/WireGuard-Voraussetzung, Router oder Server und Markenhinweis ergänzt), Namen EN „VPN to Your Router“, FR „VPN vers ton routeur“, ES „VPN a tu red de casa“, Schreibweise IPsec, Überschrift „Voraussetzungen und Datenschutz“ statt „Ehrlich gesagt“, keine Sprachenliste, Umbenennungen in App und Store (EN/FR/ES/IT/PT/NL/PL Notbremse, EN/ES/IT/PT Tagebuch, NL thuis → thuisnetwerk). Verworfen: „Kill Switch“ (nicht auf dem Gerät nachgewiesen), DE „Mehrere Heimnetze“ (App heißt „Zuhause“; Store: „Mehr als ein Zuhause“), „fünf Schritte“ (gilt nicht für WireGuard), Markenabsatz mit [INHABER] (AVM GmbH bleibt, Prüfung in PRUEFNOTIZ.md). Liste: entwuerfe/astra_runde_store_uebersetzung.md.

## Deutsch (de)

**Name (23):** Homevia: VPN nach Hause

**Untertitel (27):** Über deinen Router ins Netz

**Werbetext (128):** Im Hotel-WLAN über deinen Anschluss zu Hause surfen. Ohne Konto oder Abo. Mit Plus startet das VPN in fremden WLANs automatisch.

**Stichwörter (89 Bytes):** `wlan,heimnetz,hotspot,tunnel,ipsec,ikev2,verschlüsselung,reisen,hotel,öffentlich,schutz`

**Beschreibung (1994 Zeichen):**

```
Mit Homevia surfst du auch unterwegs über deinen Internetanschluss zu Hause. Dein iPhone verbindet sich per VPN mit deinem eigenen Router. Du brauchst weder ein Konto noch ein VPN-Abo.

IM CAFÉ, IM HOTEL ODER UNTERWEGS
Statt eines externen VPN-Servers nutzt du deinen eigenen Router. So surfst du mit der öffentlichen IP-Adresse deines Anschlusses zu Hause.

KOSTENLOS
• Ein Zuhause einrichten und die VPN-Verbindung von Hand starten.
• Die App führt dich Schritt für Schritt durch die Einrichtung und sagt dir, wo du die Angaben in deinem Router findest.
• WireGuard per QR-Code oder Datei: Neuere FRITZ!Box-Modelle und viele andere Router zeigen einen QR-Code – einlesen, Namen geben, fertig. Das Bild bleibt auf deinem iPhone.
• Mit „Nach Hause tunneln“ startest du die Verbindung.
• WLAN-Prüfung: Ist das WLAN verschlüsselt? Gibt es eine Anmeldeseite? Ist dein Router erreichbar? Bei jeder Antwort steht, ob sie von iOS stammt, gemessen oder nur vermutet ist.

HOMEVIA PLUS – EINMALKAUF, KEIN ABO
• Auto-Schutz: In fremden WLANs stellt iOS die VPN-Verbindung automatisch her. Deine vertrauten WLANs kannst du ausnehmen.
• Notbremse: Hilft, direkte Internetverbindungen zu verhindern, wenn der Tunnel abreißt.
• Mehr als ein Zuhause, etwa für deine Wohnung und dein Ferienhaus.
• Tagebuch: Sieh nach, wann und in welchem WLAN dein Tunnel aktiv war. Die Einträge bleiben auf deinem Gerät und lassen sich als Tabelle exportieren.

VORAUSSETZUNGEN
Du brauchst einen Router oder Server, der VPN mit IPsec, IKEv2 oder WireGuard unterstützt und aus dem Internet erreichbar ist. Homevia bietet keine eigenen VPN-Server und keine Länderwahl.

DATENSCHUTZ
Kein Konto, keine Werbung, keine Nutzungsanalyse. Homevia übermittelt keine Nutzungsdaten an uns. Deine VPN-Zugangsdaten werden im Schlüsselbund deines iPhones gespeichert.

MARKEN
Homevia ist unabhängig von AVM und anderen Router-Herstellern. FRITZ!Box ist eine Marke der AVM GmbH. WireGuard ist eine eingetragene Marke von Jason A. Donenfeld.
```

## English (en)

**Name (27):** Homevia: VPN to Your Router

**Untertitel (28):** Browse via your home network

**Werbetext (152):** On hotel Wi-Fi? Browse through your home router. No account or subscription. With Plus, your VPN can connect automatically on unfamiliar Wi-Fi networks.

**Stichwörter (86 Bytes):** `wifi,hotspot,tunnel,ipsec,ikev2,public,travel,hotel,encryption,automatic,connection,ip`

**Beschreibung (1830 Zeichen):**

```
Use your home internet connection wherever you go. Homevia connects your iPhone to your own router over a VPN, with no account or subscription required.

YOUR HOME CONNECTION, EVEN WHEN YOU’RE AWAY
On hotel Wi-Fi or at a coffee shop, route your internet traffic through your home router instead of a third-party VPN server. You browse using your home connection’s public IP address.

FREE FEATURES
• Set up one home and connect manually.
• Step-by-step setup that tells you where to find each setting in your router.
• WireGuard by QR code or file: newer FRITZ!Box models and many other routers show a QR code – scan it, name it, done. The image stays on your iPhone.
• Tap “Tunnel home” to connect.
• Wi-Fi check: Is the network encrypted? Is there a sign-in page? Is your router reachable? Each answer shows whether it was reported by iOS, measured, or inferred.

HOMEVIA PLUS — ONE-TIME PURCHASE, NO SUBSCRIPTION
• Auto-protect: iOS connects your VPN automatically on unfamiliar Wi-Fi networks. Exclude networks you trust.
• Disconnect protection: helps prevent direct internet connections if the tunnel drops.
• Multiple homes, for example your main home and a vacation home.
• Connection history: see when the tunnel was active and which Wi-Fi network you were using. Your history stays on your device and can be exported as a table.

REQUIREMENTS
You need a router or server that supports IPsec, IKEv2 or WireGuard and is reachable over the internet. Homevia does not provide VPN servers or let you choose a virtual location.

PRIVACY
No account, ads, or analytics. We don’t collect usage data. Your VPN credentials are stored in your iPhone’s keychain.

TRADEMARKS
Homevia is not affiliated with AVM or any other router maker. FRITZ!Box is a trademark of AVM GmbH. WireGuard is a registered trademark of Jason A. Donenfeld.
```

## Français (fr)

**Name (30):** Homevia : VPN vers ton routeur

**Untertitel (28):** Ta connexion, même en voyage

**Werbetext (146):** À l’hôtel, surfe via la box de chez toi. Pas de compte ni d’abonnement. Avec Plus, le VPN s’active automatiquement sur les réseaux Wi-Fi inconnus.

**Stichwörter (91 Bytes):** `wifi,box,réseau,domestique,hotspot,tunnel,ipsec,ikev2,public,hôtel,chiffrement,protection`

**Beschreibung (2053 Zeichen):**

```
Même loin de chez toi, utilise ta connexion Internet habituelle. Homevia relie ton iPhone à ton propre routeur grâce à un VPN, sans compte ni abonnement.

TA CONNEXION, OÙ QUE TU SOIS
Au café ou à l’hôtel, ton trafic Internet passe par le routeur de chez toi plutôt que par un serveur VPN tiers. Tu navigues avec l’adresse IP publique de ta connexion habituelle.

FONCTIONS GRATUITES
• Configure un domicile et connecte-toi manuellement.
• La configuration pas à pas t’indique où trouver chaque réglage dans ton routeur.
• WireGuard par code QR ou fichier : les FRITZ!Box récentes et de nombreux autres routeurs affichent un code QR – scanne-le, donne un nom, c’est prêt. L’image reste sur ton iPhone.
• Touche « Tunnel vers la maison » pour te connecter.
• Contrôle du Wi-Fi : le réseau est-il chiffré ? Y a-t-il une page de connexion ? Ton routeur est-il joignable ? Chaque réponse indique si elle vient d’iOS, d’une mesure ou d’une supposition.

HOMEVIA PLUS — ACHAT UNIQUE, SANS ABONNEMENT
• Protection auto : iOS établit la connexion VPN sur les réseaux Wi-Fi inconnus. Tu peux exclure les réseaux de confiance.
• Protection en cas de coupure : aide à bloquer les connexions Internet directes si le tunnel se coupe.
• Plusieurs domiciles (réseaux domestiques), par exemple ta résidence principale et ta maison de vacances.
• Journal : consulte quand le tunnel était actif et sur quel réseau Wi-Fi. Le journal reste sur ton appareil et peut être exporté sous forme de tableau.

PRÉREQUIS
Ton routeur ou ton serveur doit prendre en charge IPsec, IKEv2 ou WireGuard et être accessible depuis Internet. Homevia ne fournit pas de serveurs VPN et ne permet pas de choisir un pays de connexion.

CONFIDENTIALITÉ
Ni compte, ni publicité, ni analyse de ton utilisation. Nous ne collectons aucune donnée d’utilisation. Tes identifiants VPN sont enregistrés dans le trousseau de ton iPhone.

MARQUES
Homevia n’est lié ni à AVM ni à aucun autre fabricant de routeurs. FRITZ!Box est une marque d’AVM GmbH. WireGuard est une marque déposée de Jason A. Donenfeld.
```

## Español (es)

**Name (29):** Homevia: VPN a tu red de casa

**Untertitel (28):** Navega a través de tu router

**Werbetext (155):** En el wifi del hotel, navega a través del router de casa. Sin cuenta ni suscripción. Con Plus, la VPN se activa automáticamente en redes wifi desconocidas.

**Stichwörter (89 Bytes):** `wifi,doméstica,pública,túnel,ipsec,ikev2,viajes,hotel,cifrado,protección,punto,acceso`

**Beschreibung (1977 Zeichen):**

```
Usa la conexión a Internet de casa incluso cuando estás de viaje. Homevia conecta tu iPhone al router de casa mediante una VPN, sin necesidad de crear una cuenta ni pagar una suscripción.

TU CONEXIÓN DE CASA, TAMBIÉN FUERA
En una cafetería o en un hotel, tu tráfico de Internet pasa por tu router en lugar de por un servidor VPN de terceros. Navegas con la dirección IP pública de tu conexión de casa.

FUNCIONES GRATUITAS
• Configura una casa y conéctate manualmente.
• La configuración paso a paso te indica dónde encontrar cada dato en tu router.
• WireGuard con código QR o archivo: las FRITZ!Box más recientes y muchos otros routers muestran un código QR; escanéalo, ponle nombre y listo. La imagen se queda en tu iPhone.
• Toca «Túnel a casa» para conectarte.
• Revisión del wifi: ¿está cifrada la red? ¿Hay una página de acceso? ¿Se puede acceder a tu router? Cada respuesta indica si procede de iOS, de una medición o de una suposición.

HOMEVIA PLUS — PAGO ÚNICO, SIN SUSCRIPCIÓN
• Protección automática: iOS activa la VPN en redes wifi desconocidas. Puedes excluir las redes de confianza.
• Protección ante desconexiones: ayuda a bloquear las conexiones directas a Internet si se interrumpe el túnel.
• Varias casas (redes domésticas), por ejemplo, tu vivienda habitual y tu casa de vacaciones.
• Historial: consulta cuándo estuvo activo el túnel y en qué red wifi. El historial se guarda en tu dispositivo y puedes exportarlo en forma de tabla.

REQUISITOS
Necesitas un router o servidor compatible con IPsec, IKEv2 o WireGuard al que se pueda acceder desde Internet. Homevia no ofrece servidores VPN propios ni permite elegir el país de conexión.

PRIVACIDAD
Sin cuenta, anuncios ni análisis de uso. No recopilamos datos de uso. Tus credenciales de VPN se guardan en el llavero de tu iPhone.

MARCAS
Homevia no está vinculada a AVM ni a ningún otro fabricante de routers. FRITZ!Box es una marca de AVM GmbH. WireGuard es una marca registrada de Jason A. Donenfeld.
```

## Italiano (it)

**Name (23):** Homevia: VPN verso casa

**Untertitel (28):** Naviga tramite il tuo router

**Werbetext (153):** Usi il Wi-Fi dell’hotel? Naviga tramite il router di casa. Senza account né abbonamento. Con Plus, la VPN si attiva da sola sulle reti Wi-Fi sconosciute.

**Stichwörter (93 Bytes):** `wifi,rete,domestica,hotspot,tunnel,ipsec,ikev2,pubblica,viaggio,hotel,crittografia,protezione`

**Beschreibung (1990 Zeichen):**

```
Usa la connessione Internet di casa anche quando sei in viaggio. Homevia collega il tuo iPhone al router di casa tramite una VPN, senza account né abbonamento.

LA TUA CONNESSIONE, ANCHE FUORI CASA
Al bar o in hotel, il tuo traffico Internet passa attraverso il router di casa anziché attraverso un server VPN di terzi. Navighi con l’indirizzo IP pubblico della tua connessione domestica.

FUNZIONI GRATUITE
• Configura una casa e connettiti manualmente.
• La configurazione guidata ti indica dove trovare ogni dato nel router.
• WireGuard con codice QR o file: le FRITZ!Box più recenti e molti altri router mostrano un codice QR – scansionalo, dagli un nome, fatto. L’immagine resta sull’iPhone.
• Tocca «Tunnel verso casa» per connetterti.
• Controllo Wi-Fi: la rete è cifrata? C’è una pagina di accesso? Il router di casa è raggiungibile? Ogni risposta indica se proviene da iOS, da una misurazione o da una supposizione.

HOMEVIA PLUS — ACQUISTO UNA TANTUM, SENZA ABBONAMENTO
• Protezione automatica: iOS attiva la VPN sulle reti Wi-Fi sconosciute. Puoi escludere le reti fidate.
• Protezione in caso di disconnessione: aiuta a bloccare le connessioni dirette a Internet se il tunnel si interrompe.
• Più case (reti domestiche), ad esempio l’abitazione principale e la casa vacanze.
• Cronologia: controlla quando il tunnel era attivo e su quale rete Wi-Fi. La cronologia rimane sul dispositivo ed è esportabile sotto forma di tabella.

REQUISITI
È necessario un router o server compatibile con IPsec, IKEv2 o WireGuard e raggiungibile da Internet. Homevia non offre server VPN propri e non consente di scegliere il Paese di connessione.

PRIVACY
Nessun account, nessuna pubblicità e nessuna analisi dell’utilizzo. Non raccogliamo dati sull’utilizzo dell’app. Le credenziali VPN sono salvate nel portachiavi dell’iPhone.

MARCHI
Homevia non è collegata ad AVM né ad altri produttori di router. FRITZ!Box è un marchio di AVM GmbH. WireGuard è un marchio registrato di Jason A. Donenfeld.
```

## Português (pt)

**Name (22):** Homevia: VPN para casa

**Untertitel (28):** Navega através do teu router

**Werbetext (150):** No Wi-Fi do hotel, navega através do router de casa. Sem conta nem subscrição. Com o Plus, a VPN liga-se automaticamente em redes Wi-Fi desconhecidas.

**Stichwörter (94 Bytes):** `wifi,rede,doméstica,hotspot,túnel,ipsec,ikev2,pública,viagem,hotel,encriptação,proteção`

**Beschreibung (2009 Zeichen):**

```
Usa a tua ligação à Internet de casa mesmo quando estás em viagem. O Homevia liga o teu iPhone ao router de casa através de uma VPN, sem conta nem subscrição.

A TUA LIGAÇÃO, MESMO FORA DE CASA
Num café ou num hotel, o teu tráfego de Internet passa pelo router de casa em vez de passar por um servidor VPN de terceiros. Navegas com o endereço IP público da tua ligação de casa.

FUNCIONALIDADES GRATUITAS
• Configura uma casa e estabelece a ligação manualmente.
• A configuração passo a passo indica onde encontrar cada dado no router.
• WireGuard por código QR ou ficheiro: as FRITZ!Box mais recentes e muitos outros routers mostram um código QR – lê-o, dá-lhe um nome, pronto. A imagem fica no iPhone.
• Toca em «Túnel para casa» para estabeleceres a ligação.
• Verificação do Wi-Fi: a rede está encriptada? Existe uma página de início de sessão? O router de casa está acessível? Cada resposta indica se vem do iOS, de uma medição ou de uma suposição.

HOMEVIA PLUS — COMPRA ÚNICA, SEM SUBSCRIÇÃO
• Proteção automática: o iOS ativa a VPN em redes Wi-Fi desconhecidas. Podes excluir as redes de confiança.
• Proteção em caso de interrupção: ajuda a bloquear ligações diretas à Internet se o túnel for interrompido.
• Várias casas (redes domésticas), por exemplo, a tua residência habitual e a tua casa de férias.
• Histórico: consulta quando o túnel esteve ativo e em que rede Wi-Fi. O histórico fica guardado no dispositivo e pode ser exportado em formato de tabela.

REQUISITOS
Precisas de um router ou servidor compatível com IPsec, IKEv2 ou WireGuard e acessível a partir da Internet. O Homevia não disponibiliza servidores VPN próprios nem permite escolher o país de ligação.

PRIVACIDADE
Sem conta, publicidade ou análise de utilização. Não recolhemos dados de utilização. As credenciais da VPN são guardadas no porta-chaves do iPhone.

MARCAS
O Homevia não está ligado à AVM nem a outros fabricantes de routers. FRITZ!Box é uma marca da AVM GmbH. WireGuard é uma marca registada de Jason A. Donenfeld.
```

## Nederlands (nl)

**Name (22):** Homevia: VPN naar huis

**Untertitel (28):** Internet via je eigen router

**Werbetext (148):** Op de wifi van je hotel surf je via je router thuis. Geen account of abonnement nodig. Met Plus start de VPN automatisch op onbekende wifinetwerken.

**Stichwörter (92 Bytes):** `wifi,thuisnetwerk,hotspot,tunnel,ipsec,ikev2,openbaar,reizen,hotel,versleuteling,beveiliging`

**Beschreibung (1927 Zeichen):**

```
Gebruik ook onderweg je internetverbinding van thuis. Homevia verbindt je iPhone via een VPN met je eigen router. Je hebt geen account of abonnement nodig.

JE EIGEN INTERNETVERBINDING, OOK ONDERWEG
In een café of hotel loopt je internetverkeer via je router thuis in plaats van via een externe VPN-server. Je surft met het openbare IP-adres van je eigen internetaansluiting.

GRATIS
• Stel één thuisnetwerk in en maak handmatig verbinding.
• De stapsgewijze installatie laat zien waar je elke instelling in je router vindt.
• WireGuard via QR-code of bestand: nieuwere FRITZ!Box-modellen en veel andere routers tonen een QR-code – scannen, naam geven, klaar. Het beeld blijft op je iPhone.
• Tik op ‘Naar huis tunnelen’ om verbinding te maken.
• Wificontrole: is het wifinetwerk versleuteld? Is er een inlogpagina? Is je router thuis bereikbaar? Bij elk antwoord zie je of het van iOS komt, gemeten is of vermoed.

HOMEVIA PLUS — EENMALIGE AANKOOP, GEEN ABONNEMENT
• Automatische beveiliging: iOS start de VPN op onbekende wifinetwerken. Je kunt vertrouwde netwerken uitsluiten.
• Beveiliging bij verbindingsverlies: helpt directe internetverbindingen te blokkeren als de tunnel wegvalt.
• Meerdere thuisnetwerken, bijvoorbeeld voor je woning en je vakantiehuis.
• Logboek: bekijk wanneer de tunnel actief was en op welk wifinetwerk. Het logboek blijft op je apparaat en is als tabel te exporteren.

VEREISTEN
Je hebt een router of server nodig die IPsec, IKEv2 of WireGuard ondersteunt en vanaf internet bereikbaar is. Homevia biedt geen eigen VPN-servers of keuze uit verschillende landen.

PRIVACY
Geen account, advertenties of gebruiksanalyses. We verzamelen geen gebruiksgegevens. Je VPN-inloggegevens worden opgeslagen in de sleutelhanger van je iPhone.

MERKEN
Homevia is niet verbonden aan AVM of een andere routerfabrikant. FRITZ!Box is een merk van AVM GmbH. WireGuard is een gedeponeerd merk van Jason A. Donenfeld.
```

## Polski (pl)

**Name (20):** Homevia: VPN do domu

**Untertitel (26):** Internet przez Twój router

**Werbetext (163):** Korzystasz z hotelowego Wi-Fi? Przeglądaj internet przez domowy router. Bez konta i abonamentu. W wersji Plus VPN włącza się automatycznie w obcych sieciach Wi-Fi.

**Stichwörter (88 Bytes):** `wifi,sieć,domowa,hotspot,tunel,ipsec,ikev2,publiczne,podróż,hotel,szyfrowanie,ochrona`

**Beschreibung (1988 Zeichen):**

```
Korzystaj z domowego łącza internetowego również w podróży. Homevia łączy Twojego iPhone’a z domowym routerem przez VPN. Nie potrzebujesz konta ani abonamentu.

DOMOWE ŁĄCZE TAKŻE POZA DOMEM
W kawiarni czy hotelu ruch internetowy przechodzi przez Twój router zamiast przez zewnętrzny serwer VPN. Korzystasz z publicznego adresu IP swojego domowego łącza.

FUNKCJE BEZPŁATNE
• Skonfiguruj jeden dom i łącz się ręcznie.
• Konfiguracja krok po kroku pokazuje, gdzie w routerze znaleźć każde ustawienie.
• WireGuard przez kod QR lub plik: nowsze modele FRITZ!Box i wiele innych routerów pokazuje kod QR – zeskanuj go, nadaj nazwę, gotowe. Obraz zostaje na iPhonie.
• Stuknij „Tunel do domu”, aby nawiązać połączenie.
• Sprawdzenie Wi-Fi: czy sieć jest szyfrowana? Czy wymaga logowania na stronie? Czy można połączyć się z domowym routerem? Przy każdej odpowiedzi widać, czy pochodzi z iOS, z pomiaru, czy jest przypuszczeniem.

HOMEVIA PLUS — JEDNORAZOWY ZAKUP, BEZ ABONAMENTU
• Automatyczna ochrona: iOS włącza VPN w obcych sieciach Wi-Fi. Możesz wykluczyć zaufane sieci.
• Ochrona po zerwaniu połączenia: pomaga blokować bezpośrednie połączenia z internetem, gdy tunel zostanie przerwany.
• Kilka domów, na przykład mieszkanie i domek letniskowy.
• Dziennik: sprawdź, kiedy tunel był włączony i z jakiej sieci Wi-Fi korzystało urządzenie. Dziennik jest przechowywany na urządzeniu i można go wyeksportować w formie tabeli.

WYMAGANIA
Potrzebujesz routera lub serwera obsługującego IPsec, IKEv2 lub WireGuard, z którym można się połączyć przez internet. Homevia nie oferuje własnych serwerów VPN ani możliwości wyboru kraju połączenia.

PRYWATNOŚĆ
Bez konta, reklam i analizy aktywności. Nie zbieramy danych o korzystaniu z aplikacji. Dane logowania do VPN są przechowywane w pęku kluczy iPhone’a.

ZNAKI TOWAROWE
Homevia nie jest powiązana z AVM ani innymi producentami routerów. FRITZ!Box jest znakiem towarowym AVM GmbH. WireGuard jest zastrzeżonym znakiem towarowym Jasona A. Donenfelda.
```
