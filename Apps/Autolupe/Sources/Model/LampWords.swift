import Foundation

/// Namen für offene Türen, Gurt und Tank in den acht Sprachen der App.
/// Regel: Mindestens ein Wort nennt das Teil, und **jedes** andere Wort steht auf der Liste der Füllwörter. Ein fremdes Wort genügt, und der Name gilt nicht mehr als
/// harmlos: „Fahrertür offen“ ja, „Seitenairbag Tür“ und „Rauch aus Motorhaube“ nein. Verglichen werden ganze Wörter, klein und ohne Akzente.
enum LampWords {
    static func isOpening(_ words: [String]) -> Bool {
        // Ein Deckel zählt nur am Tank: „Bouchon moteur“ ist der Öldeckel.
        isAll(words, naming: openings, with: openFillers) || (words.contains(where: capPlaces.contains) && isAll(words, naming: caps, with: capPlaces.union(states)))
    }
    static func isBelt(_ words: [String]) -> Bool { isAll(words, naming: belts, with: beltFillers) }
    /// Kraftstoff oder Wischwasser fast leer. Eine „Flüssigkeit“ ohne nähere Angabe zählt nicht: Es könnte die der Bremse sein.
    static func isRefill(_ words: [String]) -> Bool { isAll(words, naming: tanks, with: lows) || isAll(words, naming: washers, with: washerFillers.union(lows)) }

    /// Elektroauto fast leer. Ein Wort muss den Fahrakku oder das Laden nennen und eines sagen, dass Strom fehlt; „Batterie schwach“ allein bleibt die Starterbatterie.
    static func isCharge(_ words: [String]) -> Bool {
        isAll(words, naming: driveBatteries, with: chargeFillers.union(lows)) && words.contains { lows.contains($0) || chargeCalls.contains($0) }
    }

    private static func isAll(_ words: [String], naming parts: Set<String>, with fillers: Set<String>) -> Bool {
        words.contains(where: parts.contains) && words.allSatisfy { parts.contains($0) || fillers.contains($0) || common.contains($0) }
    }

    private static func set(_ text: String) -> Set<String> { Set(text.split(whereSeparator: \.isWhitespace).map(String.init)) }

    /// Zusammensetzungen: „fahrer“ + „tur“.
    private static func compounds(_ firsts: String, _ lasts: String) -> Set<String> {
        let ends = set(lasts)
        return ends.union(set(firsts).flatMap { first in ends.map { first + $0 } })
    }

    // MARK: Teile

    private static let openings: Set<String> = compounds(
        "fahrer beifahrer fahrzeug auto wagen vorder hinter seiten fond heck schiebe flugel lade kofferraum gepackraum motorraum tank front", "tur turen klappe deckel haube")
        .union(set("""
        motorhaube motordeckel
        kofferraum gepackraum schiebedach glasdach panoramadach verdeck
        door doors bonnet hood trunk boot tailgate liftgate hatch hatchback decklid sunroof
        porte portes portiere portieres coffre capot hayon trappe
        puerta puertas maletero capo porton portao
        porta portiera sportello sportelli portellone cofano bagagliaio baule
        portas mala bagageira
        deur deuren portier portieren kofferbak kofferdeksel motorkap schuifdak
        drzwi pokrywa maska maski klapa bagaznik bagaznika szyberdach tankdop
        toit techo tetto teto
        """)).union(compounds("bestuurders passagiers achter voor schuif koffer laad tank zij", "deur deuren klep"))

    private static let belts: Set<String> = compounds("sicherheits fahrer beifahrer auto", "gurt gurte gurtwarnung gurtwarnleuchte gurtanzeige gurtkontrolle").union(set("""
        anschnallen angeschnallt unangeschnallt anschnallzeichen
        belt belts seatbelt seatbelts buckle
        ceinture ceintures cinturon cinturones cintura cinture cinto cintos
        gordel gordels veiligheidsgordel veiligheidsgordels autogordel autogordels
        pas pasy pasow
        """))

    private static let caps = set("cap bouchon tapon tappo tampa korek")
    private static let capPlaces = set("fuel gas petrol filler carburant essence reservoir combustible gasolina deposito carburante serbatoio combustivel paliwa wlewu")

    private static let tanks: Set<String> = compounds("tank kraftstoff benzin sprit", "reserve stand vorrat").subtracting(["stand", "vorrat"]).union(set("""
        tank kraftstoff benzin sprit reservetank tanken betanken reichweite
        fuel petrol gasoline refuel range
        reserve carburant essence reservoir autonomie
        combustible gasolina deposito repostar autonomia
        carburante benzina serbatoio riserva
        combustivel reserva abastecer
        brandstof brandstofreserve brandstofniveau brandstoftank benzine
        paliwa paliwo rezerwa bak baku zatankuj
        """))

    private static let washers = set("""
        wischwasser waschwasser wischwaschwasser scheibenwischwasser scheibenwaschwasser wischwasserstand waschwasserstand scheibenwaschwasserstand
        washer lave limpiaparabrisas lavaparabrisas lavavetri limpavidros lavavidros ruitensproeiervloeistof ruitensproeier spryskiwacza spryskiwaczy
        """)

    private static let driveBatteries = set("""
        ladestand akkustand akku antriebsbatterie fahrbatterie hochvoltbatterie traktionsbatterie laden aufladen
        ev traction recharge recharger recharging traccion recargar recarga trazione ricaricare tracao recarregar tractiebatterij opladen naladuj trakcyjna trakcyjnej
        """)

    // MARK: Füllwörter

    /// Artikel, Leuchte, Fahrer, Seite.
    private static let common = set("""
        bitte ist sind ein eine der die das im am von vom zu links rechts linke linker rechte rechter vorn vorne vordere hinten hintere hinterer mitte seite
        fahrer beifahrer fahrerseite beifahrerseite warnung warnleuchte leuchte kontrollleuchte anzeige symbol hinweis nicht
        the a is are your please car vehicle left right front rear back side driver drivers s passenger passengers warning light lamp indicator reminder not
        le la les l un une du de des d votre vos voyant temoin temoins avant arriere gauche droite droit cote conducteur passager non est
        el los las del su sus testigo delantera delantero trasera trasero izquierda izquierdo derecha derecho conductor acompanante pasajero lado no
        il lo gli i della dello spia anteriore posteriore anteriori posteriori sinistra sinistro destra destro guidatore conducente passeggero lato di
        o os as do da dos das luz dianteira dianteiro traseira traseiro esquerda esquerdo direita direito condutor passageiro nao
        het een van aub u b lampje linker rechter linksvoor rechtsvoor linksachter rechtsachter achter voor bestuurder passagier niet
        kontrolka lewe lewy lewa prawe prawy prawa przednie przedni przednia tylne tylny tylna kierowcy pasazera pasazer nie z tylu przodu
        """)

    private static let openFillers = set("""
        offen geoffnet auf geschlossen schliessen schließen verriegelt zu richtig ganz
        open opened ajar closed shut close latched properly fully lid lids fuel gas filler cap engine compartment sliding
        ouvert ouverte ouverts ouvertes mal ferme fermee fermes fermees fermer moteur carburant reservoir a toit ouvrant bouchon
        abierta abierto abiertas abiertos cerrada cerrado cerradas cerrados cerrar techo solar deposito tapa motor
        aperta aperto aperte aperti chiusa chiuso chiuse chiusi chiudere tetto apribile motore serbatoio
        aberta aberto abertas abertos fechada fechado fechadas fechados fechar teto abrir tampa combustivel
        geopend gesloten dicht sluiten
        otwarte otwarta otwarty niezamkniete niezamknieta niezamkniety niedomkniete niedomknieta zamkniete zamknieta zamknij silnika paliwa wlewu
        """)

    private static let beltFillers = set("""
        angelegt anlegen geschlossen schliessen schließen offen angeschnallt
        seat safety fasten fastened unfastened unbuckled up put on
        securite attachez attacher attache attachee attachees bouclez boucler bouclee bouclees
        seguridad abroche abrochar abrochese abrochado abrochados desabrochado desabrochados pongase
        sicurezza allacciare allacciate allacciata allacciato slacciata slacciate
        seguranca coloque colocar ponha aperte apertar apertado desapertado
        doe om omdoen vast vastmaken draag losse los
        zapnij zapiety zapiete niezapiety niezapiete bezpieczenstwa bez zapiac
        """)

    /// Offen oder zu, für den Tankdeckel.
    private static let states = set("offen open opened loose ouvert ouverte mal ferme fermee abierto abierta aperto aperta aberto aberta otwarty otwarta")

    private static let washerFillers = set("""
        fluid liquid windshield windscreen glace liquide liquido vidros vloeistof plyn plynu do
        """)

    /// Fast leer, nachfüllen.
    private static let lows = set("""
        leer fast niedrig gering wenig knapp bald nachfullen auffullen fullstand
        low level almost empty nearly soon top up refill
        niveau bas basse faible presque vide tres remplir
        nivel bajo baja casi vacio vacia poco rellenar
        livello basso bassa quasi vuoto vuota scarso rabboccare
        baixo baixa quase vazio vazia pouco atestar
        laag bijna leeg bijvullen weinig
        niski niska poziom malo prawie pusty pusta uzupelnij
        """)

    /// Aufforderung zu laden.
    private static let chargeCalls = set("laden aufladen recharge recharger recargar recarga ricaricare recarregar opladen naladuj")

    private static let chargeFillers = set("batterie battery bateria batteria batterij accu charge charging hochvolt high voltage hv drive")
}
