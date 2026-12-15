# Gegenlesen: frage-store-vpn-1

Stand: 2026-12-15 01:45 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/store-vpn-auftrag.md docs/qualitaet/gegenlesen/eingabe/store-vpn.md · geschätzte Kosten: 0.96 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

# 1. Sprachprüfung und verbesserte Store-Texte

**Mein Befund: Die Produktidee ist besser als ihre bisherige Vermarktung.** Der Entwurf ist ungewöhnlich ehrlich, klingt aber in mehreren Sprachen wie eine sorgfältige Übersetzung aus dem Deutschen. Insbesondere die Notbremse, die Verbindung „nach Hause“ und die Datenschutzformulierungen wirken außerhalb des Deutschen teilweise unfreiwillig komisch.

Der stärkste Kaufgrund ist nicht „VPN ohne Abo“. Es ist die Kombination aus **eigenem Router, eigener IP-Adresse, automatischer Verbindung und Einmalkauf**. Diese Kombination muss sofort verständlich sein.

### Kennzeichnung der Verlässlichkeit

| Kürzel | Bedeutung |
|---|---|
| **[S]** | Sicher aus der Vorlage ableitbar, nachgezählt oder sprachlich eindeutig. |
| **[G]** | Fachwissen aus dem Gedächtnis, insbesondere Apple-Regeln. Kein Live-Abgleich mit dem Regelstand vom 15.12.2026. |
| **[E]** | Einschätzung, redaktionelle Empfehlung oder Vermutung über Suchverhalten. Keine gemessenen Marktdaten. |
| **[P]** | Vor Veröffentlichung am tatsächlichen Produkt, Quellcode, Gerät oder anhand aktueller Rechtsquellen zu prüfen. |

Ich habe weder den Commit `ba51b444` noch die Sprachdateien der App vorliegen. Die Funktionsangaben sind deshalb Produktvorgaben, keine von mir bestätigten Testergebnisse. Die Übereinstimmung der Schaltflächen mit der App kann ich nur anhand der gelieferten Texte beurteilen.

Die Sprachvarianten lege ich als **de-DE, en-US, fr-FR, es-ES, it-IT, pt-PT, nl-NL und pl-PL** aus.

Die folgenden Beschreibungen sind vollständige redaktionelle Ersatzfassungen. Die vorhandenen Schaltflächenbezeichnungen bleiben zunächst erhalten. Die Notbremse wird bewusst zurückhaltender beschrieben; ihre endgültige Formulierung hängt von der technischen Prüfung unter Punkt 3 ab. Auch der optionale Markenabsatz folgt dort.

---

## 1.1 Deutsch – de-DE

**Sprachurteil: 4/5.** Die beste Ausgangsfassung. Verständlich, eigenständig, aber zu erklärungsfreudig und an einigen Stellen technisch zu absolut.

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Name | Homevia: VPN nach Hause | **Homevia: VPN nach Hause** | Behalten. Kurz, verständlich, eigenständig. |
| Untertitel | WLAN-Schutz über dein Zuhause | **Über deinen Router ins Netz** | Konkreter Nutzen statt abstrakter Schutzbehauptung. |
| Werbetext | Dein eigener Router wird dein VPN: 1 Tipp nach Hause … | **Im Hotel-WLAN über deinen Anschluss zu Hause surfen. Ohne Konto oder Abo. Mit Plus startet das VPN in fremden WLANs automatisch.** | Nutzungssituation statt Technikmetapher. Kostenpflichtige Funktion kenntlich. |
| Schaltfläche | Nach Hause tunneln | **Nach Hause tunneln** | Ungewöhnlich, aber als wiedererkennbarer Produktbegriff gut. |
| Einrichtung | Einrichten in 5 Schritten | **Einrichtung in fünf Schritten** | Flüssiger. Zahl nur behalten, wenn die Einrichtung tatsächlich immer fünf Schritte umfasst. |
| Notbremse | Geht nichts am Tunnel vorbei | **Hilft, direkte Internetverbindungen bei einem VPN-Abbruch zu verhindern.** | Keine absolute Sicherheitsgarantie. |
| Mehrere Zuhause | Mehrere Zuhause | **Mehrere Heimnetze** | Natürliches Deutsch. „Mehrere Zuhause“ wirkt bemüht. |
| Datenschutz | Keine Daten an uns | **Homevia übermittelt keine Nutzungsdaten an uns.** | Präziser, sofern technisch bestätigt. |
| Abschnitt | EHRLICH GESAGT | **VORAUSSETZUNGEN UND DATENSCHUTZ** | Ehrlichkeit sollte selbstverständlich sein. Die Überschrift erzeugt unnötig Misstrauen. |

### Neue Beschreibung

```text
Mit Homevia surfst du auch unterwegs über deinen Internetanschluss zu Hause. Dein iPhone verbindet sich per VPN mit deinem eigenen Router. Du brauchst weder ein Konto noch ein VPN-Abo.

IM CAFÉ, IM HOTEL ODER UNTERWEGS
Statt eines externen VPN-Servers nutzt du deinen eigenen Router. So surfst du mit der öffentlichen IP-Adresse deines Anschlusses zu Hause.

KOSTENLOS
• Ein Heimnetz einrichten und die VPN-Verbindung manuell starten.
• Die App führt dich in fünf Schritten durch die Einrichtung.
• Mit „Nach Hause tunneln“ startest du die Verbindung.
• Die WLAN-Prüfung zeigt dir, ob das WLAN verschlüsselt ist, ob es eine Anmeldeseite gibt und ob dein Router erreichbar ist. Du siehst, welche Angaben von iOS stammen, gemessen oder geschätzt wurden.

HOMEVIA PLUS – EINMALKAUF, KEIN ABO
• Auto-Schutz: In fremden WLANs stellt iOS die VPN-Verbindung automatisch her. Deine vertrauten WLANs kannst du ausnehmen.
• Notbremse: Hilft, direkte Internetverbindungen bei einem VPN-Abbruch zu verhindern.
• Mehrere Heimnetze, etwa für deine Wohnung und dein Ferienhaus.
• Tagebuch: Sieh nach, wann und in welchem WLAN dein VPN aktiv war. Die Einträge bleiben auf deinem Gerät und lassen sich als Tabelle exportieren.

VORAUSSETZUNGEN
Du brauchst einen kompatiblen Router mit Unterstützung für IPsec oder IKEv2, der aus dem Internet erreichbar ist. Homevia bietet keine eigenen VPN-Server und keine Länderwahl.

DATENSCHUTZ
Kein Konto, keine Werbung, keine Nutzungsanalyse. Homevia übermittelt keine Nutzungsdaten an uns. Deine VPN-Zugangsdaten werden im Schlüsselbund deines iPhones gespeichert.
```

**Besonderer Einwand:** „1 Tipp“ würde ich ersatzlos streichen. Ein Tipp kann im Deutschen auch ein Ratschlag sein. „Einmal tippen“ wäre eindeutig.

---

## 1.2 Englisch – en-US

**Sprachurteil: 3/5.** Verständlich, aber deutlich übersetzt. Vor allem „connect by hand“, „Emergency brake“, „some company's server“ und „No data to us“ gehören nicht in eine professionelle englische Produktbeschreibung.

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Name | Homevia: VPN to Your Home | **Homevia: VPN to Your Router** | Präziser und weniger nach Heimautomatisierung klingend. |
| Untertitel | Safe Wi-Fi through your home | **Browse via your home network** | Natürliches Englisch, keine pauschale Sicherheitsbehauptung. |
| Werbetext | Your own router becomes your VPN: one tap home … | **On hotel Wi-Fi? Browse through your home router. No account or subscription. With Plus, your VPN can connect automatically on unfamiliar Wi-Fi networks.** | Konkreter Anwendungsfall, idiomatischer Satzbau. |
| Schaltfläche | Tunnel home | **Tunnel home** | Als Produktbegriff vertretbar. Im Fließtext aber „connect to your home network“. |
| Manuell | Connect by hand | **Connect manually** | „By hand“ klingt nach körperlicher Handarbeit. |
| Notbremse | Emergency brake | **Kill Switch** | Branchenüblicher Begriff. Nur nach technischer Bestätigung und gemeinsamer Umbenennung in der App verwenden. |
| Tagebuch | Diary | **Connection history** | „Diary“ klingt nach einem persönlichen Tagebuch. |
| Mehrere Zuhause | Several homes | **Multiple home networks** | Technisch und sprachlich eindeutig. |
| Datenschutz | No data to us | **We don’t collect usage data.** | Idiomatisch. |
| Abschnitt | TO BE HONEST | **REQUIREMENTS AND PRIVACY** | „To be honest“ ist in einem Store-Text besonders unglücklich. |

### Neue Beschreibung

```text
Use your home internet connection wherever you go. Homevia connects your iPhone to your own router over a VPN, with no account or subscription required.

YOUR HOME CONNECTION, EVEN WHEN YOU’RE AWAY
On hotel Wi-Fi or at a coffee shop, route your internet traffic through your home router instead of a third-party VPN server. You browse using your home connection’s public IP address.

FREE FEATURES
• Set up one home network and connect manually.
• Follow the five-step setup guide.
• Tap “Tunnel home” to connect.
• Check whether a Wi-Fi network is encrypted, whether it has a sign-in page, and whether your home router is reachable. See which results come from iOS, direct tests, or estimates.

HOMEVIA PLUS — ONE-TIME PURCHASE, NO SUBSCRIPTION
• Auto-protect: Let iOS connect to your VPN automatically on unfamiliar Wi-Fi networks. Exclude networks you trust.
• Emergency brake: Helps prevent direct internet connections if your VPN disconnects unexpectedly.
• Multiple home networks: Switch between your main home and a vacation home, for example.
• Connection history: See when your VPN was active and which Wi-Fi network you were using. Your history stays on your device and can be exported as a table.

REQUIREMENTS
You need a compatible router that supports IPsec or IKEv2 and is reachable over the internet. Homevia does not provide VPN servers or let you choose a virtual location.

PRIVACY
No account, ads, or analytics. We don’t collect usage data. Your VPN credentials are stored in your iPhone’s Keychain.
```

**Empfehlung zur App:** „Emergency brake“ sollte langfristig verschwinden. Die Beschreibung behält es hier nur wegen der geforderten Übereinstimmung mit der derzeitigen Oberfläche bei. Falls die Funktion kein vollwertiger Kill Switch ist, wäre **Disconnect protection** die bessere Bezeichnung.

---

## 1.3 Französisch – fr-FR

**Sprachurteil: 3/5.** Grammatisch überwiegend ordentlich, aber „un geste pour rentrer“ klingt nach Heimkehr und „rien ne passe à côté“ ist keine verständliche Beschreibung einer VPN-Schutzfunktion.

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Name | Homevia : VPN vers chez toi | **Homevia : VPN vers ton routeur** | Eindeutiger technischer Zweck. Französischer Abstand vor dem Doppelpunkt bleibt erhalten. |
| Untertitel | Wi-Fi sûr via ta maison | **Ta connexion, même en voyage** | Idiomatischer und näher am Kundennutzen. |
| Werbetext | Ton propre routeur devient ton VPN : un geste pour rentrer … | **À l’hôtel, surfe via la box de chez toi. Pas de compte ni d’abonnement. Avec Plus, le VPN s’active automatiquement sur les réseaux Wi-Fi inconnus.** | „Box“ ist in Frankreich ein geläufiger Begriff für den heimischen Internetrouter. |
| Schaltfläche | Tunnel vers la maison | **Tunnel vers la maison** | Beibehalten, aber „Se connecter à la maison“ wäre als künftige UI-Alternative natürlicher. |
| Netzwerke | Les Wi-Fi inconnus | **Les réseaux Wi-Fi inconnus** | Professionelleres Französisch. |
| Notbremse | Si le tunnel tombe, rien ne passe à côté | **Aide à bloquer les connexions Internet directes en cas de coupure du VPN.** | Verständlich und technisch zurückhaltend. |
| Mehrere Zuhause | Plusieurs domiciles | **Plusieurs réseaux domestiques** | Kein Eindruck einer Immobilienverwaltung. |
| Datenschutz | Aucune donnée pour nous | **Nous ne collectons aucune donnée d’utilisation.** | Natürlich und präzise. |

### Neue Beschreibung

```text
Même loin de chez toi, utilise ta connexion Internet habituelle. Homevia relie ton iPhone à ton routeur grâce à un VPN, sans compte ni abonnement.

TA CONNEXION, OÙ QUE TU SOIS
Au café ou à l’hôtel, ton trafic Internet passe par le routeur de chez toi plutôt que par un serveur VPN tiers. Tu navigues avec l’adresse IP publique de ta connexion habituelle.

FONCTIONS GRATUITES
• Configure un réseau domestique et connecte-toi manuellement.
• Suis le guide de configuration en cinq étapes.
• Appuie sur « Tunnel vers la maison » pour te connecter.
• Vérifie si le réseau Wi-Fi est chiffré, s’il comporte une page de connexion et si ton routeur est accessible. L’app distingue les informations fournies par iOS, les résultats des tests et les estimations.

HOMEVIA PLUS — ACHAT UNIQUE, SANS ABONNEMENT
• Protection automatique : iOS établit la connexion VPN sur les réseaux Wi-Fi inconnus. Tu peux exclure les réseaux de confiance.
• Frein d’urgence : aide à bloquer les connexions Internet directes en cas de coupure du VPN.
• Plusieurs réseaux domestiques, par exemple pour ta résidence principale et ta maison de vacances.
• Journal : consulte les périodes d’activité du VPN et les réseaux Wi-Fi utilisés. Le journal reste sur ton appareil et peut être exporté sous forme de tableau.

PRÉREQUIS
Ton routeur doit être compatible avec IPsec ou IKEv2 et accessible depuis Internet. Homevia ne fournit pas de serveurs VPN et ne permet pas de choisir un pays de connexion.

CONFIDENTIALITÉ
Ni compte, ni publicité, ni analyse de ton utilisation. Nous ne collectons aucune donnée d’utilisation. Tes identifiants VPN sont enregistrés dans le trousseau de ton iPhone.
```

**Für Kanada:** Nicht unverändert übernehmen. „Box“ ist besonders französisch-französisch. Für fr-CA würde ich durchgehend „routeur“ verwenden.

---

## 1.4 Spanisch – es-ES

**Sprachurteil: 3,5/5.** Verständlich, aber mehrere Formulierungen sind direkte Übertragungen. „Un toque a casa“ und „nada pasa por fuera“ sind keine überzeugende spanische Produktsprache.

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Name | Homevia: VPN a tu casa | **Homevia: VPN a tu red de casa** | „Red de casa“ erklärt, womit sich das VPN verbindet. |
| Untertitel | Wifi seguro gracias a tu casa | **Navega a través de tu router** | Natürlichere Nutzenformulierung. |
| Werbetext | Tu propio router se convierte en tu VPN: un toque a casa … | **En el wifi del hotel, navega a través del router de casa. Sin cuenta ni suscripción. Con Plus, la VPN se activa automáticamente en redes wifi desconocidas.** | Verständliche Situation, klare Trennung von Plus. |
| Schaltfläche | Túnel a casa | **Túnel a casa** | Als kurzer Produktbegriff verwendbar. |
| Netzwerke | Wifis desconocidos | **Redes wifi desconocidas** | Professioneller und idiomatischer. |
| Erreichbarkeit | ¿Se puede llegar a tu casa? | **¿Se puede acceder al router de casa?** | Die alte Fassung klingt nach einer Wegbeschreibung. |
| Notbremse | Nada pasa por fuera | **Ayuda a bloquear las conexiones directas a Internet si se interrumpe la VPN.** | Konkrete Funktion statt räumlicher Metapher. |
| Tagebuch | Diario | **Historial de conexiones** | In einer technischen App wesentlich natürlicher. |

### Neue Beschreibung

```text
Usa la conexión a Internet de casa incluso cuando estás de viaje. Homevia conecta tu iPhone al router de casa mediante una VPN, sin necesidad de crear una cuenta ni pagar una suscripción.

TU CONEXIÓN DE CASA, TAMBIÉN FUERA
En una cafetería o en un hotel, tu tráfico de Internet pasa por tu router en lugar de por un servidor VPN de terceros. Navegas con la dirección IP pública de tu conexión de casa.

FUNCIONES GRATUITAS
• Configura una red doméstica y conéctate manualmente.
• Sigue la guía de configuración en cinco pasos.
• Pulsa «Túnel a casa» para conectarte.
• Comprueba si la red wifi está cifrada, si tiene una página de inicio de sesión y si tu router está accesible. La app distingue entre información de iOS, resultados de pruebas y estimaciones.

HOMEVIA PLUS — PAGO ÚNICO, SIN SUSCRIPCIÓN
• Protección automática: iOS activa la VPN en redes wifi desconocidas. Puedes excluir las redes de confianza.
• Freno de emergencia: ayuda a bloquear las conexiones directas a Internet si se interrumpe la VPN.
• Varias redes domésticas, por ejemplo, para tu vivienda habitual y tu casa de vacaciones.
• Historial de conexiones: consulta cuándo estuvo activa la VPN y qué red wifi utilizaste. El historial se guarda en tu dispositivo y puedes exportarlo en forma de tabla.

REQUISITOS
Necesitas un router compatible con IPsec o IKEv2 al que se pueda acceder desde Internet. Homevia no ofrece servidores VPN propios ni permite elegir el país de conexión.

PRIVACIDAD
Sin cuenta, anuncios ni análisis de uso. No recopilamos datos de uso. Tus credenciales de VPN se guardan en el llavero de tu iPhone.
```

**Regional:** Für Spanien passt „router“. Für Lateinamerika würde ich die Begriffe „router“, „enrutador“, „wifi“ und „red doméstica“ je Zielmarkt gesondert prüfen.

---

## 1.5 Italienisch – it-IT

**Sprachurteil: 3,5/5.** Gute Grundlage. „Niente passa fuori“, „Casa è raggiungibile?“ und „Nessun dato a noi“ verraten jedoch die Übersetzung.

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Name | Homevia: VPN verso casa | **Homevia: VPN verso casa** | Verständlich und knapp. |
| Untertitel | Wi-Fi sicuro passando da casa | **Naviga tramite il tuo router** | Weniger umständlich, konkreter Nutzen. |
| Werbetext | Il tuo router diventa la tua VPN: un tocco verso casa … | **Usi il Wi-Fi dell’hotel? Naviga tramite il router di casa. Senza account né abbonamento. Con Plus, la VPN si attiva da sola sulle reti Wi-Fi sconosciute.** | Natürlicher Einstieg und klare Produktabgrenzung. |
| Schaltfläche | Tunnel verso casa | **Tunnel verso casa** | Als UI-Begriff akzeptabel. |
| Erreichbarkeit | Casa è raggiungibile? | **Il router di casa è raggiungibile?** | Fachlich korrekt. |
| Netzwerke | Nei Wi-Fi sconosciuti | **Sulle reti Wi-Fi sconosciute** | Idiomatisches Italienisch. |
| Notbremse | Se il tunnel cade, niente passa fuori | **Aiuta a bloccare le connessioni dirette a Internet se la VPN si interrompe.** | Verständliche Produktsprache. |
| Datenschutz | Nessun dato a noi | **Non raccogliamo dati sull’utilizzo dell’app.** | Natürlich. |

### Neue Beschreibung

```text
Usa la connessione Internet di casa anche quando sei in viaggio. Homevia collega il tuo iPhone al router di casa tramite una VPN, senza account né abbonamento.

LA TUA CONNESSIONE, ANCHE FUORI CASA
Al bar o in hotel, il tuo traffico Internet passa attraverso il router di casa anziché attraverso un server VPN di terzi. Navighi con l’indirizzo IP pubblico della tua connessione domestica.

FUNZIONI GRATUITE
• Configura una rete domestica e connettiti manualmente.
• Segui la procedura guidata in cinque passaggi.
• Tocca «Tunnel verso casa» per connetterti.
• Verifica se la rete Wi-Fi è protetta da crittografia, se richiede l’accesso tramite una pagina dedicata e se il router di casa è raggiungibile. L’app distingue tra informazioni fornite da iOS, risultati dei test e stime.

HOMEVIA PLUS — ACQUISTO UNA TANTUM, SENZA ABBONAMENTO
• Protezione automatica: iOS attiva la VPN sulle reti Wi-Fi sconosciute. Puoi escludere le reti di fiducia.
• Freno d’emergenza: aiuta a bloccare le connessioni dirette a Internet se la VPN si interrompe.
• Più reti domestiche, ad esempio per l’abitazione principale e la casa vacanze.
• Cronologia delle connessioni: controlla quando la VPN era attiva e a quali reti Wi-Fi eri connesso. La cronologia rimane sul dispositivo ed è esportabile sotto forma di tabella.

REQUISITI
È necessario un router compatibile con IPsec o IKEv2 e raggiungibile da Internet. Homevia non offre server VPN propri e non consente di scegliere il Paese di connessione.

PRIVACY
Nessun account, nessuna pubblicità e nessuna analisi dell’utilizzo. Non raccogliamo dati sull’utilizzo dell’app. Le credenziali VPN sono salvate nel portachiavi dell’iPhone.
```

**Hinweis:** „Acquisto una tantum“ ist eine natürliche italienische Formulierung für eine einmalige Zahlung. „Acquisto unico“ ist ebenfalls verständlich, aber weniger kaufmännisch eindeutig.

---

## 1.6 Portugiesisch – pt-PT

**Sprachurteil: 3/5.** Die Vorlage ist klar europäisches Portugiesisch. Das ist richtig, wenn Portugal gemeint ist. Sie ist keine gute gemeinsame Fassung für Portugal und Brasilien.

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Name | Homevia: VPN para casa | **Homevia: VPN para casa** | Kurz und verständlich. |
| Untertitel | Wi-Fi seguro através de casa | **Navega através do teu router** | Natürlichere Formulierung für Portugal. |
| Werbetext | O teu próprio router torna-se a tua VPN … | **No Wi-Fi do hotel, navega através do router de casa. Sem conta nem subscrição. Com o Plus, a VPN liga-se automaticamente em redes Wi-Fi desconhecidas.** | Europäisch-portugiesischer Wortschatz und klare Aussage. |
| Schaltfläche | Túnel para casa | **Túnel para casa** | Als UI-Begriff akzeptabel. |
| Abonnement | Assinatura | **Subscrição** | Im portugiesischen App- und Softwarekontext für Portugal vorzuziehen. |
| Netzwerk | Na mesma Wi-Fi | **Na mesma rede Wi-Fi** | Beseitigt die unnatürliche Konstruktion. |
| Notbremse | Nada passa por fora | **Ajuda a bloquear ligações diretas à Internet se a VPN for interrompida.** | Verständlich. |
| Datenschutz | Nenhum dado para nós | **Não recolhemos dados de utilização.** | Natürliches pt-PT. |

### Neue Beschreibung

```text
Usa a tua ligação à Internet de casa mesmo quando estás em viagem. O Homevia liga o teu iPhone ao router de casa através de uma VPN, sem conta nem subscrição.

A TUA LIGAÇÃO, MESMO FORA DE CASA
Num café ou num hotel, o teu tráfego de Internet passa pelo router de casa em vez de passar por um servidor VPN de terceiros. Navegas com o endereço IP público da tua ligação de casa.

FUNCIONALIDADES GRATUITAS
• Configura uma rede doméstica e estabelece a ligação manualmente.
• Segue o guia de configuração em cinco passos.
• Toca em «Túnel para casa» para estabeleceres a ligação.
• Verifica se a rede Wi-Fi está encriptada, se existe uma página de início de sessão e se o router de casa está acessível. A app distingue as informações fornecidas pelo iOS dos resultados dos testes e das estimativas.

HOMEVIA PLUS — COMPRA ÚNICA, SEM SUBSCRIÇÃO
• Proteção automática: o iOS ativa a VPN em redes Wi-Fi desconhecidas. Podes excluir as redes de confiança.
• Travão de emergência: ajuda a bloquear ligações diretas à Internet se a VPN for interrompida.
• Várias redes domésticas, por exemplo, para a tua residência habitual e a tua casa de férias.
• Histórico de ligações: consulta quando a VPN esteve ativa e que redes Wi-Fi utilizaste. O histórico fica guardado no dispositivo e pode ser exportado em formato de tabela.

REQUISITOS
Precisas de um router compatível com IPsec ou IKEv2 e acessível a partir da Internet. O Homevia não disponibiliza servidores VPN próprios nem permite escolher o país de ligação.

PRIVACIDADE
Sem conta, publicidade ou análise de utilização. Não recolhemos dados de utilização. As credenciais da VPN são guardadas no porta-chaves do iPhone.
```

**Wichtiger Widerspruch:** Acht Sprachen bedeuten nicht automatisch acht ausreichend lokalisierte Märkte. Für Brasilien wären unter anderem `roteador`, `celular`, `senha`, `assinatura` und eine andere Anrede erforderlich. `pt-PT` nicht als fertige Brasilien-Lokalisierung ausgeben.

---

## 1.7 Niederländisch – nl-NL

**Sprachurteil: 3,5/5.** Die Vorlage ist nah an natürlichem Niederländisch. „Naar huis tunnelen“ funktioniert als spielerischer Produktbegriff, „dan gaat er niets langs“ dagegen nicht.

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Name | Homevia: VPN naar huis | **Homevia: VPN naar huis** | Kurz, eingängig, verständlich. |
| Untertitel | Veilige wifi via je eigen huis | **Internet via je eigen router** | Konkreter und technisch glaubwürdiger. |
| Werbetext | Je eigen router wordt je VPN: één tik naar huis … | **Op de wifi van je hotel surf je via je router thuis. Geen account of abonnement nodig. Met Plus start de VPN automatisch op onbekende wifinetwerken.** | Natürliches Niederländisch, klare Plus-Abgrenzung. |
| Schaltfläche | Naar huis tunnelen | **Naar huis tunnelen** | Als Marken- und UI-Sprache behalten. |
| Netzwerke | Op onbekende wifi | **Op onbekende wifinetwerken** | Präziser. Niederländische Zusammenschreibung beachten. |
| Notbremse | Dan gaat er niets langs | **Helpt directe internetverbindingen te blokkeren als de VPN-verbinding wegvalt.** | Verständlich und weniger absolut. |
| Tagebuch | Logboek | **Logboek** | Gute, natürliche technische Bezeichnung. |
| Datenschutz | Geen gegevens naar ons | **We verzamelen geen gebruiksgegevens.** | Idiomatisch. |

### Neue Beschreibung

```text
Gebruik ook onderweg je internetverbinding van thuis. Homevia verbindt je iPhone via een VPN met je eigen router. Je hebt geen account of abonnement nodig.

JE EIGEN INTERNETVERBINDING, OOK ONDERWEG
In een café of hotel loopt je internetverkeer via je router thuis in plaats van via een externe VPN-server. Je surft met het openbare IP-adres van je eigen internetaansluiting.

GRATIS
• Stel één thuisnetwerk in en maak handmatig verbinding.
• Volg de installatiehandleiding in vijf stappen.
• Tik op ‘Naar huis tunnelen’ om verbinding te maken.
• Controleer of het wifinetwerk versleuteld is, of er een inlogpagina is en of je router thuis bereikbaar is. Je ziet welke informatie van iOS komt, wat de app heeft gemeten en wat een schatting is.

HOMEVIA PLUS — EENMALIGE AANKOOP, GEEN ABONNEMENT
• Automatische beveiliging: iOS start de VPN op onbekende wifinetwerken. Je kunt vertrouwde netwerken uitsluiten.
• Noodrem: helpt directe internetverbindingen te blokkeren als de VPN-verbinding wegvalt.
• Meerdere thuisnetwerken, bijvoorbeeld voor je woning en je vakantiehuis.
• Logboek: bekijk wanneer je VPN actief was en welk wifinetwerk je gebruikte. Het logboek blijft op je apparaat en is als tabel te exporteren.

VEREISTEN
Je hebt een router nodig die IPsec of IKEv2 ondersteunt en vanaf internet bereikbaar is. Homevia biedt geen eigen VPN-servers of keuze uit verschillende landen.

PRIVACY
Geen account, advertenties of gebruiksanalyses. We verzamelen geen gebruiksgegevens. Je VPN-inloggegevens worden opgeslagen in de sleutelhanger van je iPhone.
```

**Typografie:** Die deutschen Anführungszeichen `„…“` aus dem Entwurf würde ich im niederländischen Text ersetzen.

---

## 1.8 Polnisch – pl-PL

**Sprachurteil: 2,5/5.** Die schwächste Ausgangsfassung. Gut verständlich, aber hier ist die deutsche Satzstruktur am deutlichsten zu erkennen. Besonders die Notbremse und die Erreichbarkeit lesen sich stellenweise wie Rohübersetzungen.

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Name | Homevia: VPN do domu | **Homevia: VPN do domu** | Knapp und verständlich. |
| Untertitel | Bezpieczne Wi-Fi przez dom | **Internet przez Twój router** | „Przez dom“ klingt räumlich und unnatürlich. |
| Werbetext | Twój własny router staje się Twoim VPN … | **Korzystasz z hotelowego Wi-Fi? Przeglądaj internet przez domowy router. Bez konta i abonamentu. W wersji Plus VPN włącza się automatycznie w nieznanych sieciach Wi-Fi.** | Natürlichere Satzstruktur. |
| Schaltfläche | Tunel do domu | **Tunel do domu** | Als UI-Begriff beibehalten. |
| Automatik | Autoochrona | **Automatyczna ochrona** | Weniger künstliche Wortbildung. |
| Erreichbarkeit | Czy dom jest osiągalny? | **Czy można połączyć się z domowym routerem?** | Die alte Formulierung klingt nach physischer Erreichbarkeit des Hauses. |
| Notbremse | Gdy tunel padnie, nic nie idzie obok | **Pomaga blokować bezpośrednie połączenia z internetem po zerwaniu połączenia VPN.** | Der alte Satz ist für eine Sicherheits-App ungeeignet. |
| Tagebuch | W której Wi-Fi byłeś chroniony | **Kiedy połączenie VPN było aktywne i z jakiej sieci Wi-Fi korzystało urządzenie** | Grammatisch vollständig, geschlechtsneutral. |
| Datenschutz | Żadnych danych dla nas | **Nie zbieramy danych o korzystaniu z aplikacji.** | Natürliches Polnisch. |

### Neue Beschreibung

```text
Korzystaj z domowego łącza internetowego również w podróży. Homevia łączy Twojego iPhone’a z domowym routerem przez VPN. Nie potrzebujesz konta ani abonamentu.

DOMOWE ŁĄCZE TAKŻE POZA DOMEM
W kawiarni czy hotelu ruch internetowy przechodzi przez Twój router zamiast przez zewnętrzny serwer VPN. Korzystasz z publicznego adresu IP swojego domowego łącza.

FUNKCJE BEZPŁATNE
• Skonfiguruj jedną sieć domową i łącz się z nią ręcznie.
• Skorzystaj z instrukcji konfiguracji w pięciu krokach.
• Stuknij „Tunel do domu”, aby nawiązać połączenie.
• Sprawdź, czy sieć Wi-Fi jest szyfrowana, czy wymaga logowania na stronie internetowej i czy można połączyć się z domowym routerem. Aplikacja rozróżnia informacje z systemu iOS, wyniki testów i dane szacunkowe.

HOMEVIA PLUS — JEDNORAZOWY ZAKUP, BEZ ABONAMENTU
• Automatyczna ochrona: iOS włącza VPN w nieznanych sieciach Wi-Fi. Możesz wykluczyć zaufane sieci.
• Hamulec awaryjny: pomaga blokować bezpośrednie połączenia z internetem po zerwaniu połączenia VPN.
• Obsługa kilku sieci domowych, na przykład w mieszkaniu i w domku letniskowym.
• Dziennik połączeń: sprawdź, kiedy połączenie VPN było aktywne i z jakiej sieci Wi-Fi korzystało urządzenie. Dziennik jest przechowywany na urządzeniu i można go wyeksportować w formie tabeli.

WYMAGANIA
Potrzebujesz routera obsługującego IPsec lub IKEv2, z którym można się połączyć przez internet. Homevia nie oferuje własnych serwerów VPN ani możliwości wyboru kraju połączenia.

PRYWATNOŚĆ
Bez konta, reklam i analizy aktywności. Nie zbieramy danych o korzystaniu z aplikacji. Dane logowania do VPN są przechowywane w pęku kluczy iPhone’a.
```

**Anrede:** Die Großschreibung von `Twój`, `Twojego` usw. passt zur vereinbarten persönlichen und respektvollen Ansprache. Sie sollte innerhalb der App und im Store konsequent gleich sein.

---

### Sprachübergreifende Empfehlung zur App-Terminologie [E]

Die Forderung „gleiche Wortwahl wie die App“ ist richtig. Sie darf aber nicht dazu führen, dass schlechte Übersetzungen dauerhaft konserviert werden.

Bei diesen Begriffen würde ich **App und Store gemeinsam** überarbeiten:

| Sprache | Verbindungsschaltfläche vorerst behalten | Bessere Bezeichnung für Tagebuch | Bessere Bezeichnung für Notbremse, sofern kein vollständiger Kill Switch |
|---|---|---|---|
| DE | Nach Hause tunneln | Tagebuch oder Verbindungsverlauf | Schutz bei VPN-Abbruch |
| EN | Tunnel home | Connection history | Disconnect protection |
| FR | Tunnel vers la maison | Journal des connexions | Protection en cas de coupure |
| ES | Túnel a casa | Historial de conexiones | Protección ante desconexiones |
| IT | Tunnel verso casa | Cronologia delle connessioni | Protezione in caso di disconnessione |
| PT | Túnel para casa | Histórico de ligações | Proteção em caso de interrupção |
| NL | Naar huis tunnelen | Logboek | Beveiliging bij verbindingsverlies |
| PL | Tunel do domu | Dziennik połączeń | Ochrona po zerwaniu połączenia |

Die vorgeschlagenen Beschreibungen verwenden die neuen Bezeichnungen teilweise bereits als Funktionsbeschreibung, nicht als wörtliches UI-Zitat. Vor Übernahme ist ein Abgleich mit den tatsächlichen String-Katalogen erforderlich.

---

# 2. Zeichengrenzen und Nachzählung

## 2.1 Bestehende Texte

**[S] Die angegebenen Längen der vier begrenzten Metadatenfelder im Entwurf stimmen mit meiner Nachzählung überein.** Das ist ordentlich vorbereitet.

Zeichen einschließlich Leerzeichen und Satzzeichen; Stichwörter einschließlich Kommas in UTF-8, ohne Markdown-Auszeichnung.

| Sprache | Name ≤ 30 | Untertitel ≤ 30 | Werbetext ≤ 170 | Stichwörter ≤ 100 Bytes | Ergebnis |
|---|---:|---:|---:|---:|---|
| DE | 23 | 29 | 141 | 95 | ✓ |
| EN | 25 | 28 | 149 | 87 | ✓ |
| FR | 27 | 23 | 147 | 94 | ✓ |
| ES | 22 | 29 | 137 | 91 | ✓ |
| IT | 23 | 29 | 135 | 86 | ✓ |
| PT | 22 | 28 | 136 | 87 | ✓ |
| NL | 22 | 30 | 129 | 90 | ✓ |
| PL | 20 | 26 | 143 | 89 | ✓ |

## 2.2 Neue Texte

Die Stichwortlängen beziehen sich auf die konkreten Vorschläge unter Punkt 4.

| Sprache | Neuer Name | Zeichen | Neuer Untertitel | Zeichen | Werbung | Keywords, Bytes |
|---|---|---:|---|---:|---:|---:|
| DE | Homevia: VPN nach Hause | 23 | Über deinen Router ins Netz | 27 | 128 | 89 |
| EN | Homevia: VPN to Your Router | 27 | Browse via your home network | 28 | 152 | 86 |
| FR | Homevia : VPN vers ton routeur | 30 | Ta connexion, même en voyage | 28 | 146 | 91 |
| ES | Homevia: VPN a tu red de casa | 29 | Navega a través de tu router | 28 | 155 | 89 |
| IT | Homevia: VPN verso casa | 23 | Naviga tramite il tuo router | 28 | 153 | 93 |
| PT | Homevia: VPN para casa | 22 | Navega através do teu router | 28 | 150 | 94 |
| NL | Homevia: VPN naar huis | 22 | Internet via je eigen router | 28 | 148 | 92 |
| PL | Homevia: VPN do domu | 20 | Internet przez Twój router | 26 | 167 | 88 |
| **Grenze** | | **30** | | **30** | **170** | **100** |

**Ergebnis: Alle acht vorgeschlagenen Fassungen liegen innerhalb der vorgegebenen Grenzen.**

Die Zählung erfolgte hier rechnerisch, nicht durch Ausführung eines Python-Interpreters. Deshalb würde ich die endgültige Datei zwingend automatisiert prüfen, insbesondere nach typografischen Änderungen.

### Empfohlene Prüfung vor jeder Einreichung

```python
import unicodedata

def pruefe_store_text(
    sprache,
    name,
    untertitel,
    werbetext,
    stichwoerter,
    beschreibung
):
    def nfc(text):
        return unicodedata.normalize("NFC", text)

    felder = {
        "Name": (len(nfc(name)), 30),
        "Untertitel": (len(nfc(untertitel)), 30),
        "Werbetext": (len(nfc(werbetext)), 170),
        "Stichwörter": (
            len(nfc(stichwoerter).encode("utf-8")), 100
        ),
        "Beschreibung": (len(nfc(beschreibung)), 4000),
    }

    for feld, (ist, maximum) in felder.items():
        print(f"{sprache} {feld}: {ist}/{maximum}")
        assert ist <= maximum, (
            f"{sprache}: {feld} zu lang: {ist}/{maximum}"
        )
```

**[G]** Für die Beschreibung gilt meines Wissens eine Grenze von 4.000 Zeichen. Die neuen Fassungen sind deutlich kürzer. Die exakten Beschreibungszeichen habe ich nicht separat nachgerechnet, da der Auftrag die vier enger begrenzten Felder nennt.

**Anmerkungen:**

- FR nutzt beim Namen die gesamten 30 Zeichen. Keine zusätzlichen Leerzeichen einfügen.
- PL nutzt beim Werbetext 167 Zeichen. Nur drei Zeichen Reserve.
- Akzente nicht für Suchmaschinen oder Byte-Ersparnis entfernen.
- Die Normalisierung NFC muss auch für die tatsächlich hochgeladenen Texte gelten.
- Die App-Store-Connect-Validierung bleibt die letzte Instanz.

---

# 3. Ehrlichkeit und Apple-Regeln

## 3.1 Prüfung der Produktversprechen

Hier liegt das größte Risiko des gesamten Entwurfs. Nicht bei 2.3.7, nicht bei den Zeichengrenzen und auch nicht beim Namen.

**Die bisherige Beschreibung verspricht stellenweise mehr Sicherheit, als aus den vorliegenden Produktangaben belegt werden kann.**

| Aussage im Entwurf | Urteil | Empfehlung |
|---|---|---|
| Kein Konto | 🟢 [P] | Behalten, wenn kein Homevia-Konto nötig ist. Router-Zugangsdaten sind davon zu unterscheiden. |
| Kein Abo | 🟢 [P] | Behalten. Plus ausdrücklich als Einmalkauf ausweisen. |
| Kein fremder Server | 🟠 | Zu absolut. Besser: „Keine VPN-Server eines externen Anbieters.“ |
| Dein eigener Router wird dein VPN | 🟠 | Der Router ist bereits der VPN-Endpunkt oder muss entsprechend eingerichtet werden. Die App verwandelt nicht jeden Router in einen VPN-Server. |
| Der Router, den du schon hast | 🟠 | Nicht jeder vorhandene Router ist kompatibel. „Dein kompatibler Router“ oder klar sichtbare Voraussetzungen. |
| Einrichten in fünf Schritten | 🟡 [P] | Nur bewerben, wenn alle unterstützten Einrichtungswege tatsächlich fünf Schritte haben. Routerkonfiguration nicht unterschlagen. |
| Dein Verkehr geht über deinen eigenen Anschluss | 🟡 [P] | Nur zutreffend bei entsprechendem Routing. IPv4, IPv6 und DNS prüfen. |
| Automatischer Schutz im Café, Hotel und Zug | 🟠 | Plus-Kennzeichnung fehlt ursprünglich. Außerdem können Netzwerke eine funktionierende VPN-Verbindung verhindern. |
| Auch wenn die App geschlossen ist | 🟡 [P] | Nur nach realen Tests unterschiedlicher iOS-Zustände bewerben. Kein pauschales Versprechen aus der Architektur ableiten. |
| Reißt der Tunnel ab, geht nichts am Tunnel vorbei | 🔴 | Streichen. Das ist eine absolute Sicherheitsgarantie. |
| Drucker und Fernseher bleiben erreichbar | 🔴 | Ebenfalls zu absolut. Hängt unter anderem vom Netzwerk und dessen Gerätekonfiguration ab. |
| WLAN-Prüfung erkennt Verschlüsselung | 🟡 [P] | Informationsquelle und mögliche Nichtverfügbarkeit korrekt abbilden. Unbekannt darf nicht als sicher dargestellt werden. |
| Tagebuch zeigt, wann du geschützt warst | 🟠 | „Wann dein VPN aktiv war“ ist ehrlicher. Ein aktives VPN beweist keinen vollständigen Schutz. |
| Kennwörter liegen nur im Schlüsselbund des iPhones | 🟡 [P] | Speicherung, Schlüsselbundattribute, mögliche Synchronisierung und zusätzliche Kopien prüfen. |
| Keine Daten an uns | 🟡 [P] | Erst nach vollständiger Datenflussprüfung verwenden. |
| Das Datenblatt sagt: keine Daten erhoben | 🟠 | Streichen. Das Datenblatt ist eine Selbstauskunft, kein unabhängiger Beweis. |
| Keine Länderwahl | 🟢 | Behalten. Wichtig gegen falsche Erwartungen. |
| Keine Werbung, keine Nutzungsanalyse | 🟢 [P] | Sehr guter Vertrauensvorteil, falls tatsächlich zutreffend. |
| Acht Sprachen in der App umschaltbar | 🟢 [P] | Zulässig, aber im Store-Text nicht besonders verkaufsstark. In allen Beschreibungen weglassen oder konsequent lokalisieren. |

### Drei Aussagen, die ich keinesfalls freigeben würde

**1. „Geht nichts am Tunnel vorbei.“**

Das ist die Art Satz, an der eine Sicherheits-App später gemessen wird. Dass gleichzeitig lokale Netzwerkgeräte ausgenommen werden, zeigt bereits, dass „nichts“ nicht wörtlich stimmen kann.

Eine technisch qualifizierte Schutzfunktion ist wertvoll. Dafür braucht es keine absolute Behauptung.

**2. „Der Verkehr geht nur zum eigenen Router.“**

Auch dieser Satz ist in der internen Datenschutzbegründung falsch verkürzt. Der Router ist der VPN-Endpunkt. Danach geht der Internetverkehr selbstverständlich weiter zu den jeweiligen Internetdiensten. Außerdem sind mögliche DNS-, Einrichtungs-, Erreichbarkeits- und Systemverbindungen gesondert zu betrachten.

Richtig ist gegebenenfalls:

> Homevia betreibt keine VPN-Server. Die VPN-Verbindung besteht zwischen deinem Gerät und deinem eigenen Router.

**3. „Das Datenblatt sagt: keine Daten erhoben.“**

Das ist ein Zirkelschluss. Der Entwickler füllt das Datenblatt selbst aus. Glaubwürdiger sind überprüfbare Aussagen darüber, was die App tatsächlich speichert und übermittelt.

---

## 3.2 Apple 2.3.7 – Namen, Marken und Metadaten

**[G] Aus meiner Erinnerung** behandelt 2.3.7 insbesondere die Wahl eines eindeutigen App-Namens, zutreffende Keywords, die Vermeidung irreführender oder manipulativer Metadaten und die unangemessene Nutzung fremder Marken beziehungsweise populärer App-Namen.

Die interne Regel ist vernünftig, aber etwas strenger als eine pauschale Wiedergabe der Apple-Regel sein sollte.

| Begriff | Name | Untertitel | Keywords | Beschreibung |
|---|---|---|---|---|
| Homevia | Ja, nach Namensprüfung | Möglich | Nicht wiederholen | Ja |
| VPN | Ja | Möglich | Nicht wiederholen | Ja |
| Router | Ja | Ja | Ja, wenn nicht bereits abgedeckt | Ja |
| IPsec | Möglich, aber wenig attraktiv | Möglich | Ja | Ja |
| IKEv2 | Möglich, aber wenig attraktiv | Möglich | Ja | Ja |
| FRITZ!Box | Nein nach eigener Regel | Nein | Nein | Beschreibend und nach Prüfung |
| AVM | Nein | Nein | Nein | Nur wenn zur korrekten Zuordnung erforderlich |
| MyFRITZ! | Nein | Nein | Nein | Allenfalls zur sachlichen Erläuterung |
| WireGuard | Nein | Nein | Nein | Nein, solange nicht tatsächlich unterstützt |
| Namen konkurrierender VPN-Apps | Nein | Nein | Nein | Für Homevia nicht erforderlich |

**IPsec und IKEv2 sind technische Protokollbezeichnungen**, nicht mit dem Namen einer konkurrierenden VPN-App gleichzusetzen.

Ich würde die Schreibweise `IPsec` statt `IPSec` verwenden. Das ist eine redaktionelle Standardisierung, keine bekannte Apple-Pflicht.

### FRITZ!Box: Markenhinweis

**[P] Den im Entwurf genannten Markeninhaber „AVM GmbH“ würde ich nicht ungeprüft übernehmen.** Markeninhaber, juristische Firmierung und aktuelle Markenrichtlinien müssen zum Einreichungszeitpunkt überprüft werden. Eine veraltete Firmierung wäre vermeidbar.

Ein Markenhinweis ersetzt außerdem keine Nutzungsberechtigung und macht eine unzutreffende Kompatibilitätsbehauptung nicht zulässig.

Meine Empfehlung ist ein kurzer optionaler Absatz am Ende der Beschreibung, nachdem konkrete Kompatibilität und Markeninhaber bestätigt wurden.

`[INHABER]` ist ausdrücklich ein zu ersetzender Platzhalter.

| Sprache | Empfohlener Markenabsatz |
|---|---|
| DE | Homevia unterstützt kompatible FRITZ!Box-Modelle. Homevia ist unabhängig vom Hersteller. FRITZ!Box ist eine Marke von [INHABER]. |
| EN | Homevia supports compatible FRITZ!Box models. Homevia is not affiliated with the manufacturer. FRITZ!Box is a trademark of [INHABER]. |
| FR | Homevia prend en charge les modèles FRITZ!Box compatibles. Homevia est indépendante du fabricant. FRITZ!Box est une marque de [INHABER]. |
| ES | Homevia es compatible con determinados modelos de FRITZ!Box. Homevia no está afiliada al fabricante. FRITZ!Box es una marca de [INHABER]. |
| IT | Homevia supporta i modelli FRITZ!Box compatibili. Homevia non è affiliata al produttore. FRITZ!Box è un marchio di [INHABER]. |
| PT | O Homevia suporta os modelos FRITZ!Box compatíveis. O Homevia é independente do fabricante. FRITZ!Box é uma marca de [INHABER]. |
| NL | Homevia ondersteunt compatibele FRITZ!Box-modellen. Homevia is niet verbonden aan de fabrikant. FRITZ!Box is een merk van [INHABER]. |
| PL | Homevia obsługuje zgodne modele FRITZ!Box. Homevia nie jest powiązana z producentem urządzeń. FRITZ!Box jest znakiem towarowym [INHABER]. |

**Strenger Rat:** Wenn ihr die Markenfrage vor der ersten Einreichung nicht sauber lösen könnt, lasst den Markenabsatz zunächst vollständig weg. Die App funktioniert als Produktpositionierung auch ohne diese Marke.

**Aber:** Im deutschen Markt ist die sachliche Nennung kompatibler FRITZ!Box-Modelle wahrscheinlich ein wertvoller Vertrauens- und Kaufgrund. [E] Auf Dauer würde ich sie daher nicht unnötig verschenken.

---

## 3.3 Apple 5.4 – VPN: entscheidende Einreichungshürde

**[G]** Nach meinem Kenntnisstand verlangt Apple bei Apps, die VPN-Dienste anbieten, insbesondere Folgendes:

| Anforderung | Bedeutung für Homevia | Priorität |
|---|---|---|
| Veröffentlichung durch eine als Organisation registrierte Entwicklereinheit | Ein individueller Entwickleraccount ist ein erhebliches Einreichungsrisiko. | **Sperre** |
| Verwendung der vorgesehenen VPN-API, insbesondere NEVPNManager | Tatsächliche Implementierung dokumentieren und prüfen. | **Sperre** |
| Eindeutige Datenschutzerklärung innerhalb der App vor Kauf oder Nutzung | Nicht allein im Store-Text, nicht nur als Link zur Datenschutzerklärung. | **Sperre** |
| Strenge Einschränkungen für Verkauf, Verwendung und Weitergabe von Daten | Vollständige Prüfung aller Datenflüsse und Drittanbieterkomponenten. | **Sperre** |
| Entsprechende Verpflichtung in der Datenschutzerklärung | VPN-spezifische Datenschutzbestimmungen, nicht nur allgemeine Standardtexte. | **Sperre** |
| Einhaltung lokaler VPN-Vorschriften | Verfügbarkeit je Land prüfen. | **Sperre je Markt** |
| Lizenzangaben für Regionen mit VPN-Lizenzpflicht | Gegebenenfalls in die App Review Notes aufnehmen. | **Sperre je Markt** |

### Kein eigener VPN-Server ist keine nachgewiesene Ausnahme

Das ist ein Punkt, an dem ich ausdrücklich widerspreche, falls intern anders argumentiert wird.

Homevia stellt zwar keine eigenen VPN-Server bereit, richtet aber VPN-Verbindungen ein, verwaltet sie und monetarisiert zusätzliche VPN-Funktionen.

**Ich würde Homevia so vorbereiten, als gelte 5.4 vollständig.** Ob Apple einen reinen VPN-Client zum eigenen Router im Einzelfall anders behandelt, kann ich ohne eine aktuelle schriftliche Auskunft von Apple nicht garantieren.

Insbesondere würde ich nicht darauf setzen, dass das Geschäftsmodell ohne Server-Abo eine Veröffentlichung über einen individuellen Entwickleraccount ermöglicht.

---

## 3.4 Was in der App selbst stehen sollte

Eine Beschreibung im App Store genügt für die VPN-spezifische Aufklärung nach meinem Kenntnisstand nicht.

Ich würde vor der ersten VPN-Einrichtung, vor einer VPN-Nutzung und vor einer gegebenenfalls früher erreichbaren Kaufmöglichkeit einen eigenen, verständlichen Informationsbildschirm vorsehen.

### Vorschlag für den deutschen Aufklärungsbildschirm

> **Deine VPN-Verbindung und deine Daten**
>
> Homevia verbindet dein iPhone mit deinem eigenen Router. Wir betreiben keine VPN-Server.
>
> Deine VPN-Zugangsdaten werden im Schlüsselbund deines iPhones gespeichert. Für die WLAN-Prüfung und den automatischen Verbindungsaufbau verarbeitet Homevia Informationen über deine Netzwerkverbindung auf deinem Gerät.
>
> Wenn du das Tagebuch verwendest, speichert Homevia Verbindungszeiten und WLAN-Informationen auf deinem Gerät. Du kannst diese Einträge selbst exportieren.
>
> Wir erhalten weder deinen Browserverlauf noch den Inhalt deines Internetverkehrs. Wir verkaufen deine Daten nicht, verwenden sie nicht für Werbung oder Analyse und geben sie nicht zu solchen Zwecken weiter.
>
> Weitere Informationen findest du in unserer Datenschutzerklärung.
>
> **[Datenschutzerklärung ansehen]**
>
> **[Weiter]**

**[P] Dieser Text ist ein Entwurf, kein voreiliges Datenschutztestat.** Er muss an die tatsächlichen Datenflüsse angepasst werden. Insbesondere müssen die Verpflichtungen über die Datennutzung und Weitergabe den aktuellen, möglicherweise strengeren Wortlaut von Apple 5.4 vollständig erfüllen. Eine Beschränkung allein auf Werbe- und Analysezwecke wäre dafür nicht ausreichend.

Der Bildschirm muss in allen acht App-Sprachen verständlich verfügbar sein.

Ich würde ihn nicht mit langen juristischen Texten, Werbeaussagen oder einem Plus-Angebot vermischen.

---

## 3.5 Datenschutz: „Keine Daten erhoben“ tatsächlich prüfen

**[G]** Apples Datenschutzkennzeichnung unterscheidet grundsätzlich zwischen Verarbeitung auf dem Gerät und der Erhebung beziehungsweise Übermittlung von Daten außerhalb des Geräts. Die genauen Definitionen und Ausnahmen sind anhand der aktuellen App-Store-Connect-Dokumentation zu überprüfen.

Die Aussage „keine Daten erhoben“ kann für Homevia plausibel sein. Sie ist aber noch nicht durch die Produktbeschreibung bewiesen.

| Prüffrage | Warum relevant |
|---|---|
| Gibt es eigene Server für Konfiguration, Support, Status oder Erreichbarkeitstests? | Mögliche Übermittlung von IP-Adressen und weiteren Informationen. |
| Nutzt die WLAN-Prüfung externe Testdienste? | Die Prüfung selbst könnte Netzwerkdaten an Dritte übermitteln. |
| Werden öffentliche IP-Adressen über einen externen Dienst bestimmt? | Besonders relevant für ein VPN-Produkt mit Datenschutzversprechen. |
| Gibt es Analyse-, Werbe- oder Absturzbericht-SDKs? | Drittanbieter können Daten erheben, auch ohne eigene Nutzerkonten. |
| Werden Supportprotokolle automatisch versandt? | Können sensible SSIDs, IP-Adressen oder Routerinformationen enthalten. |
| Werden WLAN-Namen im Tagebuch gespeichert? | Potenziell persönliche oder ortsbezogene Informationen. |
| Werden Tagebuch oder Konfiguration synchronisiert beziehungsweise gesichert? | „Nur auf deinem Gerät“ muss dazu passen. |
| Werden Zugangsdaten ausschließlich in vorgesehenen sicheren Speichern gehalten? | Schlüsselbundversprechen muss technisch stimmen. |
| Werden Kaufdaten selbst verarbeitet oder ausschließlich über Apple abgewickelt? | Relevant für Datenschutzangaben und Architektur. |
| Welche Dienste werden bei dynamischer Namensauflösung verwendet? | Keine pauschale Aussage über ausschließlich lokale Datenwege treffen. |

**[E] Empfehlung:** Für diese App möglichst konsequent ohne Analyse- und Werbe-SDKs arbeiten. Der messbare Verzicht auf solche Komponenten ist hier selbst Teil des Produkts.

Ein beliebtes Wachstums-SDK wäre in dieser App möglicherweise wirtschaftlich weniger wert als das glaubwürdige Datenschutzversprechen, das dadurch verloren geht.

---

## 3.6 Technische Aussagen, die vor der Veröffentlichung belegt werden müssen

| Funktion | Mindestnachweis für die Werbeaussage |
|---|---|
| IPsec/IKEv2 | Dokumentierte Kompatibilitätsmatrix mit tatsächlich geprüften Routermodellen, Firmwareständen und Verbindungsarten. |
| Eigene öffentliche IP | Bestätigung des tatsächlichen Internet-Routings einschließlich unterstützter IP-Versionen. |
| Auto-Schutz | Tests mit bekannten und unbekannten WLANs, Netzwechsel, Gerätesperre, Neustart und unterschiedlichen App-Zuständen. |
| Notbremse | Dokumentiertes Verhalten bei unerwartetem VPN-Abbruch, Verbindungsaufbau und Netzwechsel; bekannte Ausnahmen klar benennen. |
| Lokale Geräte | Feststellen, ob die Ausnahme überhaupt zuverlässig und sicher zugesagt werden kann. |
| WLAN-Prüfung | Korrekte Darstellung von nicht verfügbaren, gemessenen und lediglich abgeleiteten Informationen. |
| Tagebuch | Keine falschen Aussagen darüber, wann Schutz bestand. Verbindungstatus und Sicherheit nicht gleichsetzen. |
| Mehrere Heimnetze | Tatsächlich nutzbare Speicherung und Auswahl mehrerer Routerprofile. |
| Schlüsselbund | Prüfung der tatsächlichen Speicherung und möglicher zusätzlicher Kopien. |

**Besonders wichtig bei FRITZ!Box:** Die bloße Aussage „Router unterstützt IPsec oder IKEv2“ reicht nicht aus. Ein Router kann grundsätzlich VPN unterstützen, ohne die von Homevia konkret erwartete Konfiguration zu unterstützen. Modell, Firmware und unterstützte VPN-Variante müssen zusammenpassen.

Dynamisches DNS macht einen technisch nicht von außen erreichbaren Anschluss zudem nicht automatisch erreichbar. Die ursprüngliche Erwähnung von MyFRITZ! und DynDNS ist deshalb als allgemeines Einrichtungshinweis zu optimistisch.

---

## 3.7 Was in die Prüfnotiz für Apple gehört

Ich würde die Prüfnotiz auf Englisch schreiben, unabhängig von der primären Store-Sprache.

### Vorschlag für App Review Notes

Die eckigen Klammern sind vor Einreichung mit echten, geprüften Angaben zu ersetzen.

```text
HOMEVIA – VPN CLIENT FOR USER-OWNED ROUTERS

Homevia is a VPN client that connects an iPhone to a compatible
router owned or controlled by the user.

Homevia does not operate commercial VPN servers, provide a
network of VPN exit locations, or offer country selection.
Users connect to their own router using their own VPN
credentials.

VPN IMPLEMENTATION

The app uses Apple's [verified API and configuration details]
to configure and manage supported IPsec and IKEv2 connections.

The following VPN configurations have been tested:
[Supported configurations, router models and firmware versions.]

PRIVACY – GUIDELINE 5.4

Before users can purchase or use VPN functionality, the app
displays a dedicated privacy disclosure explaining which data
is processed, where it is stored, and how it is used.

The disclosure can be found at:
[Exact navigation path.]

Homevia does not operate VPN traffic servers or collect
browsing history or VPN traffic contents.

[Insert verified statement covering all local processing,
network checks, third-party services and data transmission.]

Our privacy policy is available at:
[Public privacy policy URL.]

BUSINESS MODEL

The free version includes:
- One home network profile
- Manual VPN connections
- Wi-Fi checks

Homevia Plus is a non-consumable, one-time in-app purchase.
There is no subscription.

Plus includes automatic VPN connections, disconnect
protection, multiple home network profiles and local
connection history.

Product ID: [Actual product ID.]

REVIEW INSTRUCTIONS

No Homevia account is required.

To test the VPN functionality, please use the dedicated
review environment described below:

[Provide working review configuration or a suitable,
fully documented review method.]

1. Launch Homevia.
2. Read the VPN privacy disclosure.
3. Open [exact screen name].
4. Follow [exact setup instructions].
5. Approve the iOS VPN configuration request.
6. Tap [exact connection button].
7. Verify [expected connection status].

To review the Plus purchase and restoration flow:
[Exact instructions.]

Additional documentation:
[Optional working demonstration video URL.]

REGULATORY INFORMATION

[Provide applicable territorial VPN licensing information
where required.]
```

### Was mir in vielen solchen Prüfnotizen fehlt

**Apple braucht einen realistischen Weg, die App zu prüfen.**

Die Aussage „Der Prüfer braucht einfach einen eigenen kompatiblen Router“ halte ich nicht für ausreichend.

Ich würde für die Einreichung bereitstellen:

- Eine funktionierende, isolierte Testumgebung ausschließlich für die Prüfung.
- Eindeutige Einrichtungsschritte.
- Keine persönlichen oder produktiven Heimnetz-Zugangsdaten.
- Einen erreichbaren Ansprechpartner.
- Ein kurzes echtes Demonstrationsvideo als Ergänzung.
- Eine genaue Erklärung, wie Plus und „Käufe wiederherstellen“ geprüft werden können.

Eine solche Testumgebung widerspricht nicht zwangsläufig der Produktpositionierung, solange sie tatsächlich nur der Prüfung dient und nicht als allgemeiner VPN-Dienst für Kunden angeboten wird.

---

## 3.8 Einmalkauf und Preisangaben

| Punkt | Urteil |
|---|---|
| Einmalkauf statt Abo | **Richtig.** Für dieses Produkt überzeugend, weil kein fortlaufender Serverdienst verkauft wird. |
| Plus ohne fest hinterlegten Preis bewerben | Richtig, solange die Funktion tatsächlich als entsprechender In-App-Kauf bereitgestellt wird. |
| 9,99 € in jeden Store-Text schreiben | Nein. Lokale Preise, Währungen und spätere Änderungen würden unnötige Inkonsistenzen erzeugen. |
| Kaufart | [G] Nicht verbrauchbarer In-App-Kauf, sofern Plus dauerhaft für den erwerbenden Nutzer freigeschaltet wird. |
| Wiederherstellung | [G] Wiederherstellung dauerhaft erworbener Funktionen vorsehen. |
| Gratis-Funktionen | In der Beschreibung vor Plus nennen. Das reduziert Missverständnisse. |
| Automatik im Werbetext | Immer Plus zuordnen. Der bisherige Entwurf lässt sie wie eine kostenlose Standardfunktion erscheinen. |

**[E]** Ob 9,99 € der wirtschaftlich optimale Preis ist, lässt sich aus den Store-Texten nicht ableiten. Ich würde ihn deshalb weder bestätigen noch widerlegen. Es fehlen Daten zu Nachfrage, Einrichtungserfolg, Supportaufwand und Zahlungsbereitschaft.

### Offizielle Quellen für die abschließende Prüfung

Nicht live von mir abgerufen; vor Freigabe anhand der dann geltenden Fassung prüfen:

- [Apple App Review Guidelines – insbesondere 2.3, 3.1.1, 5.1 und 5.4](https://developer.apple.com/app-store/review/guidelines/)
- [Apple – App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/)
- [Apple – App Store Connect Help](https://developer.apple.com/help/app-store-connect/)
- [Apple – Optimizing for App Store Search](https://developer.apple.com/app-store/search/)
- [Apple – NEVPNManager](https://developer.apple.com/documentation/networkextension/nevpnmanager)

---

# 4. Stichwörter – bessere Suchbegriffe je Land

## 4.1 Grundsätzliche Kritik am Entwurf

**[E] Die bisherigen Keyword-Listen sind ordentlich formatiert, aber zu mechanisch übersetzt.** Fast jedes Land hat dieselbe Wortfolge. Das ist keine echte Lokalisierung der Suchabsicht.

Außerdem enthalten die Listen mehrere Begriffe, deren Nutzen oder sachliche Berechtigung zweifelhaft ist.

| Begriff | Urteil | Begründung |
|---|---|---|
| VPN | Nicht im Keyword-Feld | Steht bereits im Namen. |
| Homevia | Nicht im Keyword-Feld | Steht bereits im Namen. |
| Router | Wichtig | Nur ins Keyword-Feld, wenn nicht in Name oder Untertitel vorhanden. |
| WLAN / Wi-Fi | Sehr wichtig | Zentraler Anwendungsfall. Je Land unterschiedlich schreiben. |
| IPsec | Behalten | Hohe technische Relevanz. Suchvolumen unbekannt. |
| IKEv2 | Behalten | Relevanter Begriff für Nutzer mit konkreter technischer Absicht. |
| Tunnel | Behalten | Gute sachliche Verbindung zum Produkt. |
| NAS | Vorerst entfernen | Erwartung eines NAS-Zugriffs oder NAS-Clients. Nicht ausdrücklich als getestete Funktion belegt. |
| Café | Eher entfernen | Sehr breite, vermutlich wenig qualifizierte Suchabsicht. |
| Hotel | Testweise behalten | Konkreter Nutzungsfall, aber nicht zwingend ein starker Suchbegriff. |
| Sicher / safe | Eher ersetzen | Allgemein und wenig differenzierend. |
| Anonym | Ausschließen | Falsche Produkterwartung. |
| Streaming | Ausschließen | Falsche Produkterwartung. |
| Kostenlos / free | Nicht verwenden | Unpräzise für ein Freemium-Produkt; außerdem keine Preiswerbung im Keyword-Feld. |
| WireGuard | Ausschließen | Noch nicht verfügbar. |
| FRITZ!Box und Varianten | Ausschließen | Entspricht der vereinbarten Markenregel. |

**[G]** Apple empfiehlt meines Wissens insbesondere relevante Begriffe und die Vermeidung unnötiger Wiederholungen bereits abgedeckter Wörter. Wie stark Wortformen, Komposita und mehrsprachige Varianten tatsächlich kombiniert werden, ist nicht vollständig öffentlich dokumentiert.

Es gibt deshalb keinen seriösen Grund, eine angeblich sichere ASO-Rangfolge zu behaupten.

Die folgenden Vorschläge sind **Startlisten für Tests**, keine gemessenen Suchvolumen.

---

## 4.2 Deutsch – Deutschland

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Stichwörter | `router,heimnetz,wlan,hotspot,tunnel,ipsec,ikev2,schutz,unterwegs,café,hotel,nas,zuhause,sicher` | `wlan,heimnetz,hotspot,tunnel,ipsec,ikev2,verschlüsselung,reisen,hotel,öffentlich,schutz` | Router steht im neuen Untertitel. Heimnetz, WLAN und Verschlüsselung sind sachlich stärker als Café und NAS. |
| UTF-8 | 95 Bytes | **89 Bytes** | 11 Bytes Reserve. |

**Ziel-Suchabsichten [E]:** WLAN-Schutz, VPN Heimnetz, öffentliches WLAN, VPN Router, IPsec VPN, VPN Reisen.

„Fernzugriff“ würde ich erst ergänzen, wenn der Zugriff auf Heimnetzgeräte tatsächlich zugesichert werden kann.

---

## 4.3 Englisch – USA

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Stichwörter | `router,home network,wifi,hotspot,tunnel,ipsec,ikev2,secure,travel,hotel,nas,remote,safe` | `wifi,hotspot,tunnel,ipsec,ikev2,public,travel,hotel,encryption,automatic,connection,ip` | Router, home und network sind bereits abgedeckt. Public Wi-Fi, automatic connection und encryption sind passgenauer. |
| UTF-8 | 87 Bytes | **86 Bytes** | 14 Bytes Reserve. |

**Ziel-Suchabsichten [E]:** home VPN, router VPN, public WiFi, VPN tunnel, automatic VPN, home IP.

„Kill switch“ erst nach technischer Bestätigung und entsprechender Produktbezeichnung.

---

## 4.4 Französisch – Frankreich

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Stichwörter | `routeur,réseau domestique,wifi,hotspot,tunnel,ipsec,ikev2,sécurité,voyage,hôtel,nas,maison` | `wifi,box,réseau,domestique,hotspot,tunnel,ipsec,ikev2,public,hôtel,chiffrement,protection` | „Box“ ist ein echter lokaler Begriff. Routeur und voyage sind bereits abgedeckt. |
| UTF-8 | 94 Bytes | **91 Bytes** | 9 Bytes Reserve. |

**Ziel-Suchabsichten [E]:** VPN box, réseau domestique, wifi public, protection wifi, chiffrement.

Von allen acht Lokalisierungen ist `box` hier eine der sinnvollsten landesspezifischen Ergänzungen.

---

## 4.5 Spanisch – Spanien

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Stichwörter | `router,red doméstica,wifi,hotspot,túnel,ipsec,ikev2,seguridad,viaje,hotel,nas,casa,remoto` | `wifi,doméstica,pública,túnel,ipsec,ikev2,viajes,hotel,cifrado,protección,punto,acceso` | Red, casa und router stehen bereits in den sichtbaren Metadaten. „Punto de acceso“ ist eine relevante lokale Alternative zu Hotspot. |
| UTF-8 | 91 Bytes | **89 Bytes** | 11 Bytes Reserve. |

**Ziel-Suchabsichten [E]:** red doméstica, red pública, wifi protección, VPN router, punto de acceso.

---

## 4.6 Italienisch – Italien

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Stichwörter | `router,rete domestica,wifi,hotspot,tunnel,ipsec,ikev2,sicurezza,viaggio,hotel,nas,casa` | `wifi,rete,domestica,hotspot,tunnel,ipsec,ikev2,pubblica,viaggio,hotel,crittografia,protezione` | Router und casa entfallen als Dubletten. „Rete pubblica“ und „crittografia“ passen zur Nutzungssituation. |
| UTF-8 | 86 Bytes | **93 Bytes** | 7 Bytes Reserve. |

**Ziel-Suchabsichten [E]:** VPN casa, rete domestica, wifi pubblico, protezione wifi, crittografia.

---

## 4.7 Portugiesisch – Portugal

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Stichwörter | `router,rede doméstica,wifi,hotspot,túnel,ipsec,ikev2,segurança,viagem,hotel,nas,casa` | `wifi,rede,doméstica,hotspot,túnel,ipsec,ikev2,pública,viagem,hotel,encriptação,proteção` | Europäisch-portugiesische Fachsprache. Router und casa bereits abgedeckt. |
| UTF-8 | 87 Bytes | **94 Bytes** | 6 Bytes Reserve. |

**Ziel-Suchabsichten [E]:** VPN casa, rede doméstica, rede pública, proteção wifi, encriptação.

Für Brasilien keine unveränderte Übernahme. Dort wäre beispielsweise `roteador` für die sichtbaren Metadaten und `criptografia` für die Keyword-Prüfung relevant.

---

## 4.8 Niederländisch – Niederlande

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Stichwörter | `router,thuisnetwerk,wifi,hotspot,tunnel,ipsec,ikev2,veilig,reizen,hotel,nas,thuis,onderweg` | `wifi,thuisnetwerk,hotspot,tunnel,ipsec,ikev2,openbaar,reizen,hotel,versleuteling,beveiliging` | Niederländische zusammengesetzte Fachbegriffe statt allgemeiner Adjektive. Router steht im Untertitel. |
| UTF-8 | 90 Bytes | **92 Bytes** | 8 Bytes Reserve. |

**Ziel-Suchabsichten [E]:** VPN thuisnetwerk, openbare wifi, wifi beveiliging, VPN router, versleuteling.

---

## 4.9 Polnisch – Polen

| Feld | Alt | Neu | Grund |
|---|---|---|---|
| Stichwörter | `router,sieć domowa,wifi,hotspot,tunel,ipsec,ikev2,ochrona,podróż,hotel,nas,dom,zdalnie` | `wifi,sieć,domowa,hotspot,tunel,ipsec,ikev2,publiczne,podróż,hotel,szyfrowanie,ochrona` | Router und dom sind bereits weitgehend abgedeckt. „Szyfrowanie“ ist fachlich sinnvoller als das allgemeine „zdalnie“. |
| UTF-8 | 89 Bytes | **88 Bytes** | 12 Bytes Reserve. |

**Ziel-Suchabsichten [E]:** VPN do domu, sieć domowa, publiczne wifi, ochrona wifi, szyfrowanie.

`domowa` ist hier kein versehentliches Duplikat von `domu`, sondern die notwendige Adjektivform für `sieć domowa`. Ob Apple die Formen ohnehin zusammenführt, ist nicht sicher bekannt.

---

### 4.10 Was ich nach der Veröffentlichung messen würde

Die hundert Bytes müssen nicht vollständig ausgeschöpft werden. Ein irrelevantes zusätzliches Wort ist nicht automatisch besser als fünf ungenutzte Bytes.

**[E] Meine Priorität für die erste Keyword-Runde:**

1. VPN zum eigenen Router beziehungsweise Heimnetz.
2. Öffentliche WLAN-Netzwerke.
3. IPsec und IKEv2.
4. Automatischer Verbindungsaufbau.
5. Reise- und Hotelsituationen.

Erst mit realen Daten würde ich die Reihenfolge ändern.

Besonders wichtig ist die **Qualität der gewonnenen Nutzer**. Eine hohe Downloadzahl von Menschen, die einen kostenlosen VPN-Server oder eine Länderwahl erwarten, wäre für Homevia kein Erfolg. Sie würde eher schlechte Bewertungen und Supportaufwand erzeugen.

---

# 5. Name „Homevia“

## 5.1 Sprachliche Prüfung in den acht Sprachen

**[E] Mir ist in keiner der acht Sprachen eine offensichtliche obszöne, beleidigende oder stark negative Bedeutung von „Homevia“ bekannt.** Das ersetzt weder regionale Muttersprachlerprüfung noch Markenrecherche.

| Sprache | Wahrscheinliche Aussprache, angenähert | Mögliche Assoziation | Risiko | Urteil |
|---|---|---|---|---|
| Deutsch | Hohm-wi-a | Home + via, Heimweg, Smart Home | Aussprache des V nicht völlig eindeutig. | **4/5** |
| Englisch | Home-vee-uh oder Home-vy-uh | Home + via, Heimverbindung | Zwei plausible Aussprachen; könnte auch eine Immobilien-App sein. | **4/5** |
| Französisch | Om-vi-a | Maison, Internet, eventuell Wohnservice | Englisches „Home“ weniger eindeutig als im Deutschen. | **3,5/5** |
| Spanisch | O-me-bia oder Hom-via | Heimweg, Wohnservice, familiäre Marke | Englisches H und spanische Aussprache von V beeinflussen die Aussprache. | **3,5/5** |
| Italienisch | Om-vì-a | Home + via, Weg oder Straße | „Via“ ist ein normales italienisches Wort und grundsätzlich passend. | **4/5** |
| Portugiesisch | O-me-vi-a oder Hom-vi-a | Wohn- oder Internetdienst | Schwankende Aussprache, aber keine auffällige negative Bedeutung. | **3,5/5** |
| Niederländisch | Hoom-vie-a | Verbindung nach Hause | Englisches „Home“ gut anschlussfähig. | **4/5** |
| Polnisch | Hom-wi-a | Technische oder internationale Marke | Englischer Namensanfang; Aussprache nicht völlig selbsterklärend. | **3,5/5** |

### Was für den Namen spricht

- Sieben Buchstaben.
- Keine Umlaute oder Sonderzeichen.
- In allen acht Sprachen grundsätzlich schreibbar.
- Gute Verbindung zur Produktidee: *via home*, über zu Hause.
- Kein technisches Protokoll im Markennamen.
- Kein Sicherheitsversprechen im Markennamen.
- Keine Bindung an einen einzelnen Routerhersteller.
- Gut mit **Homevia Plus** kombinierbar.
- Auch nach späteren technischen Erweiterungen verwendbar.

### Was gegen den Namen spricht

- Er erklärt allein nicht, dass es sich um ein VPN handelt.
- Er könnte ebenso eine Immobilien-, Reise-, Smart-Home- oder Pflegemarke sein.
- Die Aussprache ist international nicht einheitlich.
- Beide Bestandteile sind sprachlich wenig ungewöhnlich.
- Die markenrechtliche Unterscheidungskraft und Kollisionslage sind unbekannt.

Der wichtigste Einwand ist nicht die Aussprache, sondern die **unklare rechtliche und geschäftliche Verfügbarkeit**.

---

## 5.2 Marken- und Namensprüfung vor endgültiger Festlegung

**[P] Ich kann nicht bestätigen, dass Homevia frei, eintragungsfähig oder im App Store verfügbar ist.** Es wurde keine Live-Recherche durchgeführt.

Folgende Prüfungen würde ich nicht überspringen:

| Prüfung | Was gesucht werden sollte | Priorität |
|---|---|---|
| Apple App Store | Homevia, HomeVia, Home Via und ähnlich klingende App-Namen | Sehr hoch |
| Google Play | Gleichnamige oder verwechselbare Apps | Hoch |
| EUIPO / TMview | Identische und ähnliche Marken im EU-Raum | Sehr hoch |
| DPMAregister | Deutsche Marken und ältere Rechte | Sehr hoch |
| WIPO Global Brand Database | Internationale Marken | Hoch |
| USPTO | Bestehende Rechte bei geplanter US-Veröffentlichung | Hoch |
| UKIPO | Bestehende Rechte bei geplanter UK-Veröffentlichung | Hoch |
| Unternehmensnamen | Gleichnamige Software-, Netzwerk- und Internetanbieter | Hoch |
| Domains | Sinnvolle verfügbare Web- und Supportadressen | Mittel bis hoch |
| Aussprachetest | Name nur vorsprechen und anschließend aufschreiben lassen | Mittel |

Bei der Markenrecherche würde ich mindestens die für herunterladbare Software und technische Softwaredienste relevanten Waren- und Dienstleistungsbereiche betrachten, typischerweise insbesondere die Nizza-Klassen 9 und 42. Telekommunikationsbezogene Bereiche können je nach tatsächlichem Angebot zusätzlich relevant sein. Die endgültige Abgrenzung gehört in fachkundige Hände.

Auch ähnliche Schreibweisen gehören in die Recherche:

```text
Homevia
HomeVia
Home Via
Homvia
Homivia
Homevya
Homevea
Homeway
```

Das sind Recherchevarianten, keine Behauptungen über existierende Marken oder konkrete Konflikte.

### Namensentscheidung

**Ich würde Homevia als Arbeits- und bevorzugten Produktnamen behalten.**

Ich würde aber noch nicht:

- die endgültige Wortmarke gestalten,
- kostenintensive Grafikserien beauftragen,
- eine groß angelegte Marketingkampagne vorbereiten,
- oder den Namen intern als endgültig freigegeben behandeln.

Erst die Markenprüfung abschließen. Der Name ist gut genug, um ihn ernsthaft zu prüfen, aber nicht so außergewöhnlich, dass man für ihn ein großes rechtliches Risiko eingehen sollte.

---

# Gesamturteil 1–5

## Bewertung des vorliegenden Entwurfs

| Bereich | Bewertung | Begründung |
|---|---:|---|
| Produktpositionierung | **4/5** | Ehrlich und deutlich von klassischen VPN-Server-Abos unterscheidbar. |
| Deutsche Texte | **4/5** | Sehr brauchbar, teilweise zu technische oder absolute Aussagen. |
| Englische Texte | **3/5** | Verständlich, aber sichtbar übersetzt. |
| Französische Texte | **3/5** | Gute Grundlage, unnatürliche Metaphern. |
| Spanische Texte | **3,5/5** | Verständlich und grundsätzlich gut lokalisierbar. |
| Italienische Texte | **3,5/5** | Ordentlich, benötigt redaktionelle Glättung. |
| Portugiesische Texte | **3/5** | Für Portugal brauchbar, nicht für Brasilien. |
| Niederländische Texte | **3,5/5** | Gute Grundlage mit einigen Übersetzungsartefakten. |
| Polnische Texte | **2,5/5** | Deutlichster Überarbeitungsbedarf. |
| Zeichengrenzen | **5/5** | Sauber vorbereitet. |
| Ehrlichkeit der Werbeaussagen | **3/5** | Gute Absicht, aber zu weitgehende Sicherheits- und Datenschutzbehauptungen. |
| Stichwörter und ASO | **3/5** | Solide Basis, zu wenig lokale Suchabsicht. |
| Name Homevia | **4/5** | Sprachlich geeignet, rechtlich ungeprüft. |
| Nachgewiesene Einreichungsreife | **2/5** | Entscheidende Nachweise zu 5.4, Datenschutz, Routerkompatibilität und Schutzfunktion fehlen in den vorgelegten Unterlagen. |

## Verbindliche Freigabeempfehlung

| Voraussetzung | Status anhand der Vorlage |
|---|---|
| Zeichengrenzen | 🟢 Erfüllt |
| Keine Bewerbung von WireGuard oder QR | 🟢 Erfüllt |
| Keine Anonymitäts-, Streaming- oder Länderwahlversprechen | 🟢 Erfüllt |
| Klare Abgrenzung zwischen Gratis und Plus im Werbetext | 🟡 Mit Neufassung verbessert |
| Muttersprachlich wirkende Beschreibungen | 🟡 Mit Neufassung verbessert; abschließendes Gegenlesen offen |
| Übereinstimmung mit tatsächlichen App-Sprachdateien | ⚪ Nicht überprüfbar |
| Technischer Nachweis der Notbremse | ⚪ Nicht überprüfbar |
| Vollständiger Datenschutz- und Datenflussnachweis | ⚪ Nicht überprüfbar |
| Apple-5.4-Konformität | ⚪ Nicht überprüfbar |
| Tatsächliche Routerkompatibilität | ⚪ Nicht überprüfbar |
| Aktueller Markeninhaber FRITZ!Box | ⚪ Offen |
| Markenfreiheit Homevia | ⚪ Offen |
| Plus-Kaufprodukt und Wiederherstellung | ⚪ Offen |
| Interne Freigaberegeln und Zustimmung des Inhabers | ⚪ Ausstehend |

**⚪ bedeutet nicht „durchgefallen“, sondern „nicht nachgewiesen“. Für eine Freigabe reicht beides nicht.**

---

## Schlussurteil

**Vorliegender Entwurf: 3,5 von 5.**  
**Vorgeschlagene redaktionelle Neufassung: 4,5 von 5.**  
**Aktuell nachgewiesene Einreichungsreife: 2 von 5.**

Homevia hat eine glaubwürdige Nische. Gerade deshalb sollte die App nicht versuchen, wie ein gewöhnlicher kommerzieller VPN-Anbieter zu klingen.

Die stärkste Botschaft lautet für mich:

> **Dein Router. Dein Anschluss. Dein VPN.**  
> Auch unterwegs. Ohne Konto und ohne Abo.

Die größte Gefahr ist nicht, dass die Texte zu wenig versprechen. Sie ist, dass ausgerechnet eine auf Vertrauen aufgebaute App bei Notbremse, Routerkompatibilität oder Datenschutz einen Satz zu viel verspricht.

**Meine Entscheidung: Überarbeitung zur Weiterverwendung empfohlen. Name vorläufig beibehalten. Noch keine Einreichungsfreigabe.**
