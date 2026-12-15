# -*- coding: utf-8 -*-
import pathlib
L = {
"de": dict(sprache="Deutsch", name="Homevia: VPN nach Hause", sub="WLAN-Schutz über dein Zuhause",
 promo="Dein eigener Router wird dein VPN: 1 Tipp nach Hause, automatischer Schutz in Café, Hotel und Zug. Kein Konto, kein Abo, kein fremder Server.",
 kw="router,heimnetz,wlan,hotspot,tunnel,ipsec,ikev2,schutz,unterwegs,café,hotel,nas,zuhause,sicher",
 desc="""Homevia verbindet dein iPhone mit deinem eigenen Zuhause – über den Router, den du schon hast (zum Beispiel eine FRITZ!Box). Dein Verkehr nimmt unterwegs den Weg über deinen eigenen Anschluss, nicht über den Server einer fremden Firma.

SO FUNKTIONIERT ES
• Einrichten in 5 Schritten: Die App sagt, wo du die Angaben in deinem Router findest. Kennwörter liegen nur im Schlüsselbund deines iPhones.
• WireGuard per QR-Code: Neuere FRITZ!Boxen und viele Router zeigen einen QR-Code – einlesen, Namen geben, fertig. Das Bild bleibt auf deinem iPhone.
• 1 Tipp: „Nach Hause tunneln“ – die Strecke Handy · WLAN · Zuhause zeigt, welcher Abschnitt geschützt ist.
• WLAN-Prüfung: Ist dieses WLAN verschlüsselt? Gibt es eine Anmeldeseite? Ist dein Zuhause erreichbar? Drei klare Sätze, und bei jedem steht, ob iOS es meldet, ob gemessen oder nur vermutet wurde.

MIT HOMEVIA PLUS (EINMALKAUF, KEIN ABO)
• Auto-Schutz: In fremden WLANs baut iOS den Tunnel selbst auf, in deinen vertrauten WLANs nicht – auch wenn die App geschlossen ist.
• Notbremse: Reißt der Tunnel ab, geht nichts am Tunnel vorbei. Drucker und Fernseher im selben WLAN bleiben erreichbar.
• Mehrere Zuhause (zum Beispiel Wohnung und Ferienhaus).
• Tagebuch: wann und in welchem WLAN du geschützt warst – nur auf deinem Gerät, als Tabelle exportierbar.

GRATIS
1 Zuhause, Verbinden von Hand, WLAN-Prüfung.

EHRLICH GESAGT
• Homevia verkauft keine Server und keine Länderwahl. Du surfst mit der Adresse deines eigenen Anschlusses.
• Dein Router muss VPN können (IPSec, IKEv2 oder WireGuard) und von außen erreichbar sein, zum Beispiel über MyFRITZ! oder DynDNS.
• Keine Daten an uns: kein Konto, keine Werbung, keine Auswertung. Das Datenblatt im App Store sagt: keine Daten erhoben.
• Homevia ist nicht mit AVM oder einem Router-Hersteller verbunden. FRITZ!Box ist eine Marke der AVM GmbH. WireGuard ist eine eingetragene Marke von Jason A. Donenfeld.

Sprachen: Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch – in der App umschaltbar."""),
"en": dict(sprache="English", name="Homevia: VPN to Your Home", sub="Safe Wi-Fi through your home",
 promo="Your own router becomes your VPN: one tap home, automatic protection in cafés, hotels and trains. No account, no subscription, no third-party server.",
 kw="router,home network,wifi,hotspot,tunnel,ipsec,ikev2,secure,travel,hotel,nas,remote,safe",
 desc="""Homevia connects your iPhone to your own home – through the router you already have (for example a FRITZ!Box). On the road, your traffic goes via your own internet line, not through some company's server.

HOW IT WORKS
• Set up in 5 steps: the app tells you where to find each setting in your router. Passwords stay in your iPhone's keychain.
• WireGuard by QR code: newer FRITZ!Boxes and many routers show a QR code – scan it, give it a name, done. The image stays on your iPhone.
• One tap: "Tunnel home" – the line Phone · Wi-Fi · Home shows which part is protected.
• Wi-Fi check: Is this Wi-Fi encrypted? Is there a login page? Can your home be reached? Three plain sentences, each marked as reported by iOS, measured, or only assumed.

WITH HOMEVIA PLUS (ONE-TIME PURCHASE, NO SUBSCRIPTION)
• Auto-protect: on unfamiliar Wi-Fi, iOS opens the tunnel by itself; on your trusted Wi-Fi it doesn't – even when the app is closed.
• Emergency brake: if the tunnel drops, nothing bypasses it. Printers and TVs on the same Wi-Fi stay reachable.
• Several homes (for example flat and holiday home).
• Diary: when and on which Wi-Fi you were protected – only on your device, exportable as a table.

FREE
1 home, connect by hand, Wi-Fi check.

TO BE HONEST
• Homevia sells no servers and no country selection. You browse with your own home connection's address.
• Your router must support VPN (IPSec, IKEv2 or WireGuard) and be reachable from outside, e.g. via MyFRITZ! or dynamic DNS.
• No data to us: no account, no ads, no analytics. The App Store privacy label says: data not collected.
• Homevia is not affiliated with AVM or any router maker. FRITZ!Box is a trademark of AVM GmbH. WireGuard is a registered trademark of Jason A. Donenfeld.

Languages: English, German, French, Spanish, Italian, Portuguese, Dutch, Polish – switchable in the app."""),
"fr": dict(sprache="Français", name="Homevia : VPN vers chez toi", sub="Wi-Fi sûr via ta maison",
 promo="Ton propre routeur devient ton VPN : un geste pour rentrer, protection automatique au café, à l’hôtel, dans le train. Sans compte, sans abonnement.",
 kw="routeur,réseau domestique,wifi,hotspot,tunnel,ipsec,ikev2,sécurité,voyage,hôtel,nas,maison",
 desc="""Homevia relie ton iPhone à ton propre domicile – via le routeur que tu as déjà (par exemple une FRITZ!Box). En déplacement, ton trafic passe par ta propre connexion, pas par le serveur d’une entreprise tierce.

COMMENT ÇA MARCHE
• Configuration en 5 étapes : l’app indique où trouver chaque réglage dans ton routeur. Les mots de passe restent dans le trousseau de ton iPhone.
• WireGuard par code QR : les FRITZ!Box récentes et de nombreux routeurs affichent un code QR – scanne-le, donne un nom, c’est prêt. L’image reste sur ton iPhone.
• Un geste : « Tunnel vers la maison » – la ligne Téléphone · Wi-Fi · Maison montre quelle partie est protégée.
• Contrôle du Wi-Fi : est-il chiffré ? Y a-t-il une page de connexion ? Ton domicile est-il joignable ? Trois phrases claires, chacune indiquant si iOS le signale, si c’est mesuré ou seulement supposé.

AVEC HOMEVIA PLUS (ACHAT UNIQUE, SANS ABONNEMENT)
• Protection auto : sur les Wi-Fi inconnus, iOS ouvre le tunnel tout seul ; sur tes Wi-Fi de confiance, non – même app fermée.
• Frein d’urgence : si le tunnel tombe, rien ne passe à côté. Imprimantes et téléviseurs du même Wi-Fi restent accessibles.
• Plusieurs domiciles (appartement et maison de vacances, par exemple).
• Journal : quand et sur quel Wi-Fi tu étais protégé – uniquement sur ton appareil, exportable en tableau.

GRATUIT
1 domicile, connexion manuelle, contrôle du Wi-Fi.

EN TOUTE HONNÊTETÉ
• Homevia ne vend ni serveurs ni choix de pays. Tu navigues avec l’adresse de ta propre connexion.
• Ton routeur doit gérer le VPN (IPSec, IKEv2 ou WireGuard) et être joignable de l’extérieur, par ex. via MyFRITZ! ou DNS dynamique.
• Aucune donnée pour nous : pas de compte, pas de pub, pas d’analyse. Étiquette App Store : aucune donnée collectée.
• Homevia n’est lié ni à AVM ni à un fabricant de routeurs. FRITZ!Box est une marque d’AVM GmbH. WireGuard est une marque déposée de Jason A. Donenfeld."""),
"es": dict(sprache="Español", name="Homevia: VPN a tu casa", sub="Wifi seguro gracias a tu casa",
 promo="Tu propio router se convierte en tu VPN: un toque a casa y protección automática en cafés, hoteles y trenes. Sin cuenta, sin suscripción.",
 kw="router,red doméstica,wifi,hotspot,túnel,ipsec,ikev2,seguridad,viaje,hotel,nas,casa,remoto",
 desc="""Homevia conecta tu iPhone con tu propia casa, a través del router que ya tienes (por ejemplo, una FRITZ!Box). Fuera de casa, tu tráfico pasa por tu propia conexión, no por el servidor de otra empresa.

CÓMO FUNCIONA
• Configuración en 5 pasos: la app te dice dónde encontrar cada dato en tu router. Las contraseñas se quedan en el llavero de tu iPhone.
• WireGuard con código QR: las FRITZ!Box más nuevas y muchos routers muestran un código QR: escanéalo, ponle nombre y listo. La imagen se queda en tu iPhone.
• Un toque: «Túnel a casa»; la línea Móvil · Wifi · Casa muestra qué tramo está protegido.
• Revisión del wifi: ¿está cifrado? ¿Hay página de acceso? ¿Se puede llegar a tu casa? Tres frases claras, cada una indica si lo informa iOS, si se midió o solo se supone.

CON HOMEVIA PLUS (PAGO ÚNICO, SIN SUSCRIPCIÓN)
• Protección automática: en wifis desconocidos iOS abre el túnel solo; en tus wifis de confianza no, aunque la app esté cerrada.
• Freno de emergencia: si el túnel se cae, nada pasa por fuera. Impresoras y televisores del mismo wifi siguen accesibles.
• Varias casas (por ejemplo, piso y casa de vacaciones).
• Diario: cuándo y en qué wifi estabas protegido; solo en tu dispositivo, exportable como tabla.

GRATIS
1 casa, conexión manual, revisión del wifi.

CON FRANQUEZA
• Homevia no vende servidores ni elección de país. Navegas con la dirección de tu propia conexión.
• Tu router debe admitir VPN (IPSec, IKEv2 o WireGuard) y ser accesible desde fuera, p. ej. con MyFRITZ! o DNS dinámico.
• Ningún dato para nosotros: sin cuenta, sin anuncios, sin análisis. Etiqueta del App Store: no se recopilan datos.
• Homevia no está vinculada a AVM ni a ningún fabricante de routers. FRITZ!Box es una marca de AVM GmbH. WireGuard es una marca registrada de Jason A. Donenfeld."""),
"it": dict(sprache="Italiano", name="Homevia: VPN verso casa", sub="Wi-Fi sicuro passando da casa",
 promo="Il tuo router diventa la tua VPN: un tocco verso casa, protezione automatica in bar, hotel e treni. Niente account, niente abbonamento.",
 kw="router,rete domestica,wifi,hotspot,tunnel,ipsec,ikev2,sicurezza,viaggio,hotel,nas,casa",
 desc="""Homevia collega il tuo iPhone a casa tua, tramite il router che hai già (per esempio una FRITZ!Box). In giro, il tuo traffico passa dalla tua connessione, non dal server di un'altra azienda.

COME FUNZIONA
• Configurazione in 5 passi: l'app ti dice dove trovare ogni dato nel router. Le password restano nel portachiavi dell'iPhone.
• WireGuard con codice QR: le FRITZ!Box più recenti e molti router mostrano un codice QR – scansionalo, dagli un nome, fatto. L'immagine resta sull'iPhone.
• Un tocco: «Tunnel verso casa»; la linea Telefono · Wi-Fi · Casa mostra quale tratto è protetto.
• Controllo Wi-Fi: è cifrato? C'è una pagina di accesso? Casa è raggiungibile? Tre frasi chiare, ognuna indica se lo segnala iOS, se è misurato o solo presunto.

CON HOMEVIA PLUS (ACQUISTO UNICO, NESSUN ABBONAMENTO)
• Protezione automatica: nei Wi-Fi sconosciuti iOS apre il tunnel da solo, in quelli fidati no, anche con l'app chiusa.
• Freno d'emergenza: se il tunnel cade, niente passa fuori. Stampanti e TV nello stesso Wi-Fi restano raggiungibili.
• Più case (per esempio appartamento e casa vacanze).
• Diario: quando e in quale Wi-Fi eri protetto, solo sul tuo dispositivo, esportabile come tabella.

GRATIS
1 casa, connessione manuale, controllo Wi-Fi.

IN TUTTA ONESTÀ
• Homevia non vende server né scelta del paese. Navighi con l'indirizzo della tua connessione.
• Il router deve supportare la VPN (IPSec, IKEv2 o WireGuard) ed essere raggiungibile dall'esterno, ad es. con MyFRITZ! o DNS dinamico.
• Nessun dato a noi: niente account, pubblicità o analisi. Etichetta App Store: nessun dato raccolto.
• Homevia non è collegata ad AVM né ad altri produttori di router. FRITZ!Box è un marchio di AVM GmbH. WireGuard è un marchio registrato di Jason A. Donenfeld."""),
"pt": dict(sprache="Português", name="Homevia: VPN para casa", sub="Wi-Fi seguro através de casa",
 promo="O teu próprio router torna-se a tua VPN: um toque para casa, proteção automática em cafés, hotéis e comboios. Sem conta, sem assinatura.",
 kw="router,rede doméstica,wifi,hotspot,túnel,ipsec,ikev2,segurança,viagem,hotel,nas,casa",
 desc="""O Homevia liga o teu iPhone à tua própria casa, através do router que já tens (por exemplo, uma FRITZ!Box). Fora de casa, o teu tráfego passa pela tua própria ligação, não pelo servidor de outra empresa.

COMO FUNCIONA
• Configuração em 5 passos: a app indica onde encontrar cada dado no router. As palavras-passe ficam no porta-chaves do iPhone.
• WireGuard por código QR: as FRITZ!Box mais recentes e muitos routers mostram um código QR – lê-o, dá-lhe um nome, pronto. A imagem fica no iPhone.
• Um toque: «Túnel para casa»; a linha Telemóvel · Wi-Fi · Casa mostra que troço está protegido.
• Verificação do Wi-Fi: está cifrado? Há página de acesso? A tua casa está acessível? Três frases claras, cada uma indica se o iOS o informa, se foi medido ou apenas suposto.

COM HOMEVIA PLUS (COMPRA ÚNICA, SEM ASSINATURA)
• Proteção automática: em Wi-Fi desconhecidos, o iOS abre o túnel sozinho; nos de confiança não, mesmo com a app fechada.
• Travão de emergência: se o túnel cair, nada passa por fora. Impressoras e televisores na mesma Wi-Fi continuam acessíveis.
• Várias casas (por exemplo, apartamento e casa de férias).
• Diário: quando e em que Wi-Fi estiveste protegido, apenas no teu dispositivo, exportável como tabela.

GRÁTIS
1 casa, ligação manual, verificação do Wi-Fi.

COM FRANQUEZA
• O Homevia não vende servidores nem escolha de país. Navegas com o endereço da tua própria ligação.
• O router tem de suportar VPN (IPSec, IKEv2 ou WireGuard) e estar acessível do exterior, p. ex. com MyFRITZ! ou DNS dinâmico.
• Nenhum dado para nós: sem conta, sem anúncios, sem análises. Etiqueta da App Store: dados não recolhidos.
• O Homevia não está ligado à AVM nem a fabricantes de routers. FRITZ!Box é uma marca da AVM GmbH. WireGuard é uma marca registada de Jason A. Donenfeld."""),
"nl": dict(sprache="Nederlands", name="Homevia: VPN naar huis", sub="Veilige wifi via je eigen huis",
 promo="Je eigen router wordt je VPN: één tik naar huis, automatische bescherming in café, hotel en trein. Geen account, geen abonnement.",
 kw="router,thuisnetwerk,wifi,hotspot,tunnel,ipsec,ikev2,veilig,reizen,hotel,nas,thuis,onderweg",
 desc="""Homevia verbindt je iPhone met je eigen huis – via de router die je al hebt (bijvoorbeeld een FRITZ!Box). Onderweg gaat je verkeer via je eigen aansluiting, niet via de server van een ander bedrijf.

ZO WERKT HET
• Instellen in 5 stappen: de app zegt waar je elke instelling in je router vindt. Wachtwoorden blijven in de sleutelhanger van je iPhone.
• WireGuard via QR-code: nieuwere FRITZ!Boxen en veel routers tonen een QR-code – scannen, naam geven, klaar. Het beeld blijft op je iPhone.
• Eén tik: „Naar huis tunnelen” – de lijn Telefoon · Wifi · Thuis laat zien welk deel beveiligd is.
• Wifi-check: is deze wifi versleuteld? Is er een inlogpagina? Is je huis bereikbaar? Drie duidelijke zinnen, telkens met de vermelding of iOS het meldt, of het gemeten is of alleen vermoed.

MET HOMEVIA PLUS (EENMALIGE AANKOOP, GEEN ABONNEMENT)
• Auto-beveiliging: op onbekende wifi opent iOS de tunnel zelf, op vertrouwde wifi niet – ook als de app dicht is.
• Noodrem: valt de tunnel weg, dan gaat er niets langs. Printers en tv’s op dezelfde wifi blijven bereikbaar.
• Meerdere huizen (bijvoorbeeld woning en vakantiehuis).
• Logboek: wanneer en op welke wifi je beveiligd was – alleen op je toestel, te exporteren als tabel.

GRATIS
1 huis, handmatig verbinden, wifi-check.

EERLIJK GEZEGD
• Homevia verkoopt geen servers en geen landkeuze. Je surft met het adres van je eigen aansluiting.
• Je router moet VPN ondersteunen (IPSec, IKEv2 of WireGuard) en van buitenaf bereikbaar zijn, bijv. via MyFRITZ! of dynamische DNS.
• Geen gegevens naar ons: geen account, geen reclame, geen analyse. App Store-label: geen gegevens verzameld.
• Homevia is niet verbonden aan AVM of een routerfabrikant. FRITZ!Box is een merk van AVM GmbH. WireGuard is een gedeponeerd merk van Jason A. Donenfeld."""),
"pl": dict(sprache="Polski", name="Homevia: VPN do domu", sub="Bezpieczne Wi-Fi przez dom",
 promo="Twój własny router staje się Twoim VPN: jedno dotknięcie do domu, automatyczna ochrona w kawiarni, hotelu i pociągu. Bez konta, bez abonamentu.",
 kw="router,sieć domowa,wifi,hotspot,tunel,ipsec,ikev2,ochrona,podróż,hotel,nas,dom,zdalnie",
 desc="""Homevia łączy Twojego iPhone’a z Twoim domem – przez router, który już masz (na przykład FRITZ!Box). W podróży ruch idzie przez Twoje własne łącze, a nie przez serwer obcej firmy.

JAK TO DZIAŁA
• Konfiguracja w 5 krokach: aplikacja mówi, gdzie w routerze znaleźć każde ustawienie. Hasła zostają w pęku kluczy iPhone’a.
• WireGuard przez kod QR: nowsze FRITZ!Boxy i wiele routerów pokazuje kod QR – zeskanuj, nadaj nazwę, gotowe. Obraz zostaje na iPhonie.
• Jedno dotknięcie: „Tunel do domu” – linia Telefon · Wi-Fi · Dom pokazuje, który odcinek jest chroniony.
• Sprawdzenie Wi-Fi: czy sieć jest szyfrowana? Czy jest strona logowania? Czy dom jest osiągalny? Trzy jasne zdania, przy każdym informacja, czy zgłasza to iOS, czy zmierzono, czy tylko przypuszczamy.

Z HOMEVIA PLUS (JEDNORAZOWY ZAKUP, BEZ ABONAMENTU)
• Autoochrona: w obcych Wi-Fi iOS sam otwiera tunel, w zaufanych nie – nawet gdy aplikacja jest zamknięta.
• Hamulec awaryjny: gdy tunel padnie, nic nie idzie obok. Drukarki i telewizory w tej samej Wi-Fi pozostają dostępne.
• Kilka domów (na przykład mieszkanie i domek letniskowy).
• Dziennik: kiedy i w której Wi-Fi byłeś chroniony – tylko na Twoim urządzeniu, do eksportu jako tabela.

ZA DARMO
1 dom, łączenie ręczne, sprawdzenie Wi-Fi.

SZCZERZE MÓWIĄC
• Homevia nie sprzedaje serwerów ani wyboru kraju. Surfujesz z adresem własnego łącza.
• Router musi obsługiwać VPN (IPSec, IKEv2 lub WireGuard) i być osiągalny z zewnątrz, np. przez MyFRITZ! lub dynamiczny DNS.
• Żadnych danych dla nas: bez konta, reklam i analiz. Etykieta App Store: dane nie są zbierane.
• Homevia nie jest powiązana z AVM ani producentem routerów. FRITZ!Box jest znakiem towarowym AVM GmbH. WireGuard jest zastrzeżonym znakiem towarowym Jasona A. Donenfelda."""),
}
out = ["# Homevia (Arbeitsordner Heimtunnel): Store-Texte in 8 Sprachen – Entwurf, Stand 15.12.2026",
"",
"Nichts davon ist eingereicht. Eingereicht wird nur nach der Freigaberegel (Messlatte Nr. 11), der Freigabe-Sperre (SOLL.md 23:40 Nr. 3: Variante C, Katalog, Astra) und mit dem Ja des Inhabers.",
"Name **Homevia** ist vorläufig (Astra-Abstimmung + Markenprüfung offen, HUERDEN.md). Gegenlesen durch Muttersprachler/Astra steht aus.",
"",
"Regeln für diese Texte:",
"- Beworben wird nur, was gebaut und getestet ist (Stand Commit 369deb43, Prüflauf 49444379661 grün): IPSec/IKEv2, WireGuard per QR-Code/Datei, Auto-Schutz, Notbremse, WLAN-Prüfung, Tagebuch, mehrere Zuhause. WireGuard ist kein Stichwort (gleichnamige App, Richtlinie 2.3.7), nur beschreibend mit Markenhinweis.",
"- Keine fremden App- oder Anbieternamen (Richtlinie 2.3.7); FRITZ!Box nur beschreibend im Text, nie in Name, Untertitel oder Stichwörtern, mit Markenhinweis.",
"- Kein „anonym“, kein „Streaming freischalten“, keine Länderwahl: Der Nutzer surft mit der Adresse seines eigenen Anschlusses.",
"- Kein fester Preis im Text, solange der Einmalkauf nicht in App Store Connect angelegt ist (Annahme 9,99 €).",
"- Anrede wie in der App: du/tu/tú/je/Ty (Inhaber-Gespräch bleibt Sie).",
"- Datenschutz genau: keine Daten an uns; das Datenblatt sagt „keine Daten erhoben“ (Verkehr geht nur zum eigenen Router).",
"- Grenzen: Name und Untertitel ≤ 30 Zeichen, Werbetext ≤ 170 Zeichen, Stichwörter ≤ 100 Bytes (nachgezählt mit Python).",
""]
for k, d in L.items():
    for f, g in (("name",30),("sub",30),("promo",170)):
        assert len(d[f]) <= g, (k, f, len(d[f]))
    assert len(d["kw"].encode()) <= 100, (k, len(d["kw"].encode()))
    assert len(d["desc"]) <= 4000
    out += [f"## {d['sprache']} ({k})", "",
            f"**Name ({len(d['name'])}):** {d['name']}", "",
            f"**Untertitel ({len(d['sub'])}):** {d['sub']}", "",
            f"**Werbetext ({len(d['promo'])}):** {d['promo']}", "",
            f"**Stichwörter ({len(d['kw'].encode())} Bytes):** `{d['kw']}`", "",
            f"**Beschreibung ({len(d['desc'])} Zeichen):**", "", "```", d["desc"], "```", ""]
pathlib.Path(__file__).resolve().parent.parent.joinpath("STORE.md").write_text("\n".join(out), encoding="utf-8")
print("ok")
