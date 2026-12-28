import Foundation

/// Kurze feste Liste der gefährlichsten Funde: Sie bekommen immer das deutliche Schild, egal was die KI meldet. Dazu jeder Pilz.
/// Die Liste verstärkt nur. Was hier fehlt, behält mindestens den freundlichen Hinweis (`FindAnalysis.isSurelyHarmless`).
/// Muster wie in `WordPattern`; `=` davor heißt: nur wenn der ganze Name so lautet (französisch „if“ ist die Eibe).
enum WorstFinds {
    struct Words {
        let patterns: String
        let whole: Set<String>
    }

    static let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    static func words(_ group: String, _ language: String) -> Words { table[language]?[group] ?? Words(patterns: "", whole: []) }

    private static let table: [String: [String: Words]] = {
        var out: [String: [String: Words]] = [:]
        for (index, code) in languages.enumerated() {
            var lists: [String: [String]] = [:]
            for row in source.split(separator: "\n") {
                let cells = row.split(separator: "|", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
                guard cells.count == languages.count + 1 else { continue }
                lists[cells[0], default: []] += cells[index + 1].split(separator: "/").map { $0.trimmingCharacters(in: .whitespaces) }
            }
            lists["poison", default: []] += latin.split(separator: "/").map(String.init)
            out[code] = lists.mapValues { all in
                Words(patterns: all.filter { !$0.hasPrefix("=") }.joined(separator: ","),
                      whole: Set(all.filter { $0.hasPrefix("=") }.map { String($0.dropFirst()) }))
            }
        }
        return out
    }()

    /// Lateinische Namen gelten in jeder Sprache.
    private static let latin = "amanita */atropa*/heracleum*/digitalis*/taxus*/colchicum*/convallaria*/aconitum*/laburnum*/brugmansia*/datura*/hyoscyamus*/nerium*/conium*/cicuta */euonymus*/ricinus*/dieffenbachia*/helleborus*"

    /// Gruppe|Deutsch|Englisch|Französisch|Spanisch|Italienisch|Portugiesisch|Niederländisch|Polnisch
    private static let source = """
    poison|*pilz/*pilze/champignon*/pfifferling*/knollenblatter*|mushroom*/toadstool*/death cap*/destroying angel*/fly agaric*/fungus/fungi|champignon*/amanite*/bolet*/cepe*/girolle*|seta/setas/hongo*/champinon*/amanita*/matamoscas/rebozuelo*/boletus*|fungo/funghi/porcin*/amanit*/finferl*|cogumelo*/amanita*/mata moscas|paddenstoel*/paddestoel*/*zwam/*zwammen/cantharel*/champignon*|grzyb*/muchomor*/pieczark*/borowik*/maslak*
    poison|*tollkirsche*/belladonna*|nightshade*/belladonna*|belladone*|belladona*|belladonna*|beladona*|wolfskers*/belladonna*|wilcza jagoda/wilcze jagody/pokrzyk*/belladonna*
    poison|*barenklau*/herkulesstaude*/herkuleskraut*|hogweed*|berce/berces/berce *|perejil gigante*/heracleo*|panace*|heracleo*/erva gigante|*berenklauw*|barszcz sosnowskiego*/barszcz olbrzymi/barszcz kaukaski
    poison|*fingerhut*/*fingerhute|foxglove*|=digitale/=digitales/digitale pourpre*|dedalera*/=digital|=digitale/digitale purpurea/digitale rossa|dedaleira*|vingerhoedskruid*|naparstnic*
    poison|eibe/eiben/eibenbaum*/eibenzweig*/eibenbeere*|yew/yews/yew *|=if/=ifs/if commun/ifs communs|tejo/tejos|=tasso/tasso comune/albero del tasso|teixo*|taxus*/venijnboom*|=cis/cis pospolity/=cisy
    poison|herbstzeitlose*|autumn crocus*/meadow saffron*|colchique*|colchico*/colquico*/quitameriendas|colchico*|colchico*/colquico*/acafrao do prado|herfsttijlo*|zimowit*
    poison|maiglockchen*|lily of the valley/lilies of the valley|muguet*|lirio de los valles/muguete*/convalaria*|mughett*|lirio do vale/lirio dos vales/convalaria*|lelietje van dalen/lelietje der dalen/lelietjes van dalen/lelietjes der dalen/meiklokje*|konwali*
    poison|*eisenhut|monkshood*/wolfsbane*/aconite*|aconit*|aconito*|aconito*|aconito*|monnikskap*|tojad*
    poison|goldregen*|golden chain*|cytise*|lluvia de oro/laburno*|maggiociondol*|laburno*/chuva de ouro|goudenregen*/gouden regen|zlotokap*
    poison|engelstrompete*|angel s trumpet*/angels trumpet*/angel trumpet*|trompette* des anges|trompeta* de angel/trompeta* del angel/floripondio*|tromb* d angelo/tromb* degli angeli|trombeta* de anjo/trombeteira*|engelentrompet*|anielska traba/anielskie traby/trab* anielsk*
    poison|stechapfel*|thorn apple*/jimsonweed*/jimson weed*|stramoine*/pomme epineuse|estramonio*|stramonio*|estramonio*/figueira do inferno|doornappel*|bielun*
    poison|bilsenkraut*|henbane*|jusquiame*|beleno*|giusquiamo*|meimendro*|bilzekruid*|lulek*
    poison|oleander*|oleander*|laurier rose*/oleandre*|adelfa*|oleandr*|loendro*/oleandro*/aloendro*/cevadilha|oleander*|oleander*
    poison|*schierling*|hemlock*|cigue*|cicuta*|cicuta*|cicuta*|*scheerling*|szczwol*/szalej*/cykut*
    poison|aronstab*|lords and ladies/cuckoo pint*/arum*|arum*/gouet*|yaro*/aro comun/aro manchado|gigaro*|arum*/jarro dos campos|aronskelk*|obrazk* plamist*
    poison|*seidelbast|mezereon*/daphne*|bois joli*/daphne*|torvisco*/dafne*|dafne*/mezereo*|trovisco*/mezereao|peperboompje*|wawrzyn*k*
    poison|pfaffenhutchen*|spindle tree*/spindle berr*|=fusain/fusain d europe|bonetero*|fusaggin*/berretta del prete|evonimo*/barrete de padre|kardinaalsmuts*|trzmielin*
    poison|rizinus*/wunderbaum*|castor bean*/castor oil plant*|ricin*|ricino*|ricino*|ricino*/mamona*|wonderboom*|racznik*/rycyn*
    poison|dieffenbachi*|dumb cane*|dieffenbachi*|difenbaquia*/diefembaquia*|dieffenbachi*|difenbaquia*/comigo ninguem pode|dieffenbachi*|difenbachi*/diffenbachi*
    poison|stechpalme*|holly/hollies/holly *|houx*|acebo*|agrifogli*|azevinho*|hulst*|ostrokrzew*
    poison|kirschlorbeer*|cherry laurel*|laurier cerise*/laurier palme*|laurel cerezo*/lauroceraso*|lauroceras*|loureiro cerejeira/louro cerejo|laurierkers*|laurowisn*
    poison|einbeere*|herb paris|parisette*|uva de raposa/hierba paris|uva di volpe|uva de raposa/erva paris|eenbes*|czworolist*
    poison|*nachtschatten|bittersweet nightshade|morelle*|hierba mora/dulcamara*|erba morella/dulcamara*|erva moura/dulcamara*|*nachtschade*/bitterzoet|psiank*
    poison|christrose*/nieswurz*|hellebore*/christmas rose*|hellebore*/rose de noel|heleboro*/eleboro*/rosa de navidad|elleboro*/rosa di natale|heleboro*/rosa de natal|kerstroos/kerstrozen/nieskruid*|ciemiernik*
    poison|brennnessel*|stinging nettle*/nettle*|ortie*|ortiga*|ortica/ortiche|urtiga*|brandnetel*|pokrzywa/pokrzywy
    beast|*viper/viper*/*natter/*nattern/*kreuzotter*/*kobra/*kobras/*klapperschlange*/*mamba/schwarze witwe*/giftschlange*|viper*/*adder/*adders/cobra*/rattlesnake*/mamba*/black widow*/copperhead*|vipere*/couleuvre*/cobra*/crotale*/mamba*/veuve noire*|vibora*/culebra*/cobra*/serpiente* de cascabel/crotalo*/mamba*/viuda negra*|viper*/biscia/bisce/natrice/natrici/cobra*/crotal*/mamba*/vedova nera*|vibora*/cobra*/cascavel*/mamba*/viuva negra*|*adder/*adders/*slang/*cobra/ratelslang*/mamba*/zwarte weduwe*|zmij*/zaskroni*/zaskronc*/kobr*/grzechotnik*/mamba*/czarna wdowa
    away|blindganger*/bombe/bomben/fliegerbombe*/weltkriegsbombe*/*handgranate*/landmine*/tretmine*/seemine*/*munition*/*patronenhulse*/geschoss/geschosse/geschosshulse*/sprengstoff*/sprengkorper*/sprengsatz*/dynamit*|unexploded*/dud shell*/=dud/bomb/bombs/landmine*/land mine*/ammo/ammunition*/munition*/shell casing*/bullet casing*/artillery shell*/explosives/explosive device*/dynamite*/detonator*|engin* explosif*/engin* non explose*/obus/bombe non explosee/bombe aerienne/=bombe/mine antipersonnel*/mine terrestre*/munition*/douille* de balle/explosif*/dynamite*/detonateur*|bomba sin explotar/bomba de aviacion/bomba de mano/=bomba/=mina/mina antipersona*/mina terrestre*/municion*/casquillo* de bala/explosivo*/artefacto*/dinamita*/proyectil*/obus/obuses|ordigno*/ordigni*/=bomba/bomba inesplosa/bomba a mano/=mina/mina antiuomo/mina terrestre/munizion*/proiettil*/bossol*/esplosiv*/dinamite*|engenho* explosivo*/engenho por explodir/bomba por explodir/bomba de aviao/=bomba/=mina/mina terrestre*/mina antipessoal/municao/municoes/explosivo*/dinamite*/projetil*/obus|blindganger*/bom/bommen/vliegtuigbom*/landmijn*/=mijn/munitie*/kogelhuls*/explosie*/springstof*/dynamiet*|niewybuch*/niewypal*/bomba/bomby/=mina/mina ladowa/miny ladowe/amunicj*/naboj*/pocisk*/ladun* wybuchow*/dynamit*
    away|*insulin*/adrenalinpen*/epipen*/autoinjektor*/*spritze*/*kanule*|insulin*/epipen*/adrenaline pen*/auto injector*/autoinjector*/syringe*/hypodermic*/injection needle*|insuline*/stylo a insuline/epipen*/stylo* d adrenaline/auto injecteur*/seringue*/aiguille de seringue|insulina*/epipen*/autoinyector*/jeringa*/jeringuilla*|insulina*/epipen*/autoiniettor*/siringa*/siringhe*|insulina*/epipen*/autoinjetor*/seringa*|*insuline*/epipen*/auto injector*/*injectiespuit*/=spuit/=spuitje/spuit met naald|insulin*/*insulin*/epipen*/wstrzykiwacz*/strzykawk*
    away|*medikament*/*medizin/*tablette*/arzneimittel*|medicine*/medication*/pill/pills/blister pack*|medicament*/comprime*/pilule*/gelule*|medicamento*/medicina/medicinas/pastilla*/pildora*|medicinal*/medicina/medicine/farmac*/pillol*/pastigli*|medicamento*/comprimido*/pilula*/remedio*|medicijn*/geneesmiddel*/pil/pillen/pilletje*/tabletten|lek/leki/lekarstw*/tabletk*/pigulk*
    away|knopfbatterie*/knopfzelle*|button batter*/button cell*/coin cell*/coin batter*/watch batter*|pile* bouton*/pile* de montre*|pila* de boton/pila* boton/pila* de reloj|pila a bottone/pile a bottone/batteri* a bottone|pilha* de botao/pilha* botao/pilha* de relogio/bateria* de botao|knoopcel*/knoopbatterij*|bateri* guzikow*/bateri* pastylkow*
    help|*magnet/*magnete/*magneten/neodym*/magnetkugel*|magnet/magnets/neodymium*/magnetic ball*|aimant*/bille* magnetique*|iman/imanes/bola* magnetica*|calamit*/magnet/magneti/sfer* magnetic*|iman/imanes/imans/ima/bola* magnetica*|*magneet/*magneten/magneetje*|magnes*/kulk* magnetyczn*
    away|quecksilber*/*rohrreiniger*/*abflussreiniger*/rattengift*/mausegift*/schneckenkorn*/lampenol*/grillanzunder*|=mercury/liquid mercury/mercury thermometer*/drain cleaner*/drain unblocker*/drain opener*/rat poison*/slug pellet*/lamp oil*/firelighter*|=mercure/deboucheur*/mort aux rats/raticide*/anti limace*/granules anti limace*/huile de lampe/huile pour lampe*/allume feu*|=mercurio/desatascador*/matarratas/raticida*/antibabosa*/aceite para lampara*/aceite de lampara*/pastilla* de encendido|=mercurio/disgorgant*/veleno per topi/topicid*/lumachicid*/olio per lampad*/accendifuoco|=mercurio/desentupidor*/veneno*/raticida*/isco para caracois/oleo de lampada/oleo para lampada*/acendalha*|kwik/kwikzilver*/*ontstopper*/rattengif*/slakkenkorrel*/lampenolie*/aanmaakblokje*|rtec/udrazniacz*/srodek do udrazniania rur/srodek do rur/trutk*/granulki na slimaki/olej do lamp*/podpalk*
    away|mausefalle*/rattenfalle*/elektrozaun*/weidezaun*/zigarettenkippe*/zigarettenstummel*/=kippe/e zigarette*/vape*|mousetrap*/mouse trap*/rat trap*/electric fence*/cigarette*/vape*/e cig*|piege* a souris/tapette* a souris/cloture* electrique*/megot*/vapoteuse*|ratonera*/trampa* para raton*/cerca electrica*/valla electrica*/pastor electrico/colilla*/vapeador*|trappol* per topi/recint* elettric*/recinzion* elettric*/mozzicon*/sigarett* elettronic*|ratoeira*/cerca eletrica*/vedacao eletrica*/beata/beatas/ponta de cigarro/vape*|muizenval*/rattenval*/schrikdraad*/peuk/peuken/vape*|pulapk* na mysz*/lapk* na mysz*/elektryczny pastuch/pastuch elektryczny/niedopal*/vape*
    away|totenkopf*/totenschadel*|skull/skulls/skull and crossbones|tete* de mort|calavera*|teschio/teschi|caveira*|doodshoofd*/doodskop*|czaszk*/trupia czaszka
    mark|rost/rostig*/verrostet*/angerostet*/rostfleck*/*pulver/pulver*/kaputt*/zerbrochen*/gebrochen*/beschadigt*/gerissen*/scharfkantig*/undicht*/auslaufend*/warnzeichen*/warnschild*/warnsymbol*/gefahrensymbol*|rust/rusty/rusted/powder*/broken/cracked/damaged/torn/leaking/warning sign*/warning symbol*/hazard*/danger*|rouille*/poudre*/casse*/brise*/fissure*/abime*/endommage*/dechire*/symbole de danger/symbole d avertissement/danger*|oxid*/oxidad*/herrumbr*/polvo*/roto/rota/rotos/rotas/rajad*/danad*/simbolo de peligro/peligro*|ruggin*/arrugginit*/polver*/rotto/rotta/rotti/rotte/crepat*/danneggiat*/simbolo di pericolo/pericol*|ferrug*/enferrujad*/po/poeira/partido/partida/quebrad*/rachad*/danificad*/estragad*/simbolo de perigo/perig*|roest*/verroest*/*poeder/poeder*/kapot*/gebroken/gebarsten/beschadigd*/gescheurd*/lekkend*/waarschuwing*/gevaar*|rdza*/rdzaw*/zardzewial*/prosz*/zepsut*/zlaman*/pekniet*/uszkodzon*/rozdart*/znak ostrzegawczy/ostrzez*/niebezpiecz*
    away|nikotinbeutel*/nikotinkissen*/snus*|nicotine pouch*/snus*|sachet* de nicotine/snus*|bolsa* de nicotina/bolsita* de nicotina/snus*|bustin* di nicotina/snus*|bolsa* de nicotina/saqueta* de nicotina/snus*|nicotinezak*/nicotine zak*/snus*|woreczk* nikotynow*/woreczek nikotynowy/woreczki z nikotyna/saszetk* nikotynow*/saszetk* z nikotyna/snus*
    beast|petermannchen*|weever*|=vive/grande vive/petite vive/poisson vive|pez escorpion/pez arana/escorpion de mar/faneca brava|tracin*/pesce ragno|peixe aranha*|pieterman*|ostrosz*
    beast|portugiesische galeere*/seeblase*|man o war*/man of war*|galere portugaise*/physalie*|carabela* portuguesa*/fragata portuguesa|caravella portoghese/caravelle portoghesi|caravela* portuguesa*|portugees oorlogsschip*/portugese oorlogsschip*|zeglarz* portugalsk*/zeglarz* zeglarek
    poison|giftefeu*/giftsumach*|poison ivy/poison oak/poison sumac|sumac veneneux/sumac grimpant/herbe a puce*/lierre veneneux|hiedra venenosa/zumaque venenoso/roble venenoso|edera velenosa/sommacco velenoso|hera venenosa/sumagre venenoso|gifsumak*/giftsumak*/gifklimop*|trujac* bluszcz*/bluszcz* trujac*/sumak* jadowit*
    beast|*prozessionsspinner*|processionary*|processionnaire*/chenille* processionnaire*|procesionaria*|processionari*|processionaria*/lagarta* do pinheiro/lagarta* processionaria*|*processierups*|korowodk*
    help|wasserperle*/hydrogelperle*/orbeez*|water bead*/water pearl*/gel bead*/orbeez*|perle* d eau/perle* de gel/orbeez*|perla* de agua/perla* de gel/bola* de gel/bolita* de gel/bola* de hidrogel/orbeez*|perl* d acqua/perl* di gel/orbeez*|perola* de agua/perola* de gel/bola* de gel/bolinha* de gel/orbeez*|waterparel*/waterkraal*/waterkralen/waterballetje*/gelparel*/gelballetje*/orbeez*|kulk* wodn*/kulk* zelow*/kulk* hydrozelow*/perelk* wodn*/orbeez*
    away|waschmittelkapsel*/waschkapsel*/spulmaschinentab*/geschirrspultab*|laundry pod*/laundry capsule*/detergent pod*/dishwasher tab*/dishwasher pod*|capsule* de lessive/dosette* de lessive/pastille* lave vaisselle/pastille* de lave vaisselle/tablette* lave vaisselle|capsula* de detergente/capsula* para lavadora/pastilla* de lavavajillas/pastilla* para lavavajillas|capsul* per lavatrice/capsul* detersiv*/capsul* per bucato/pastigli* per lavastoviglie|capsula* de detergente/capsula* para a roupa/pastilha* da maquina*/pastilha* para maquina*/pastilha* para a maquina*/pastilha* de maquina*/pastilha* da loica/pastilha* para a loica/pastilha* de detergente|wasmiddelcapsule*/wascapsule*/wascups/waspod*/wasmiddelpod*/vaatwastablet*/vaatwasblokje*/vaatwasserblokje*|kapsulk* do prania/tabletk* do zmywark*
    away|offener gully*/offener schacht*/offener kanal*/gully offen/gullyschacht*/gulliloch*/gullyloch*|open manhole*/open drain*/uncovered manhole*/missing manhole cover*/manhole without*|bouche d egout ouverte/regard ouvert/plaque d egout manquante|alcantarilla abierta/pozo de registro abierto|tombino aperto|bueiro aberto/sarjeta aberta/esgoto aberto/caixa de esgoto aberta|open put*/open rioolput*/open riool*|otwarta studzienka/studzienka bez*/otwarty wlaz
    away|schaltkasten*/trafohauschen*|electrical box*/electricity box*/substation*|coffret electrique*/armoire electrique*/transformateur*|caja electrica/caja de electricidad/transformador*|cabina elettrica/quadri elettrici|caixa eletrica/caixa de eletricidade/transformador*|elektrakast*/elektriciteitskast*/elektrische kast*/schakelkast*/verdeelkast*/transformatorhuis*|skrzynk* elektryczn*/transformator*
    road|gleisbett*/bahnlinie*|rails/train line*|voie* de chemin de fer/chemin de fer|vias de tren/linea de tren|binario/rotaia|linha* de comboio/linha* do comboio/linha* de trem|treinspoor*/treinsporen*/spoorrails/spoorrail/treinrails/tramrails/spoorbaan*/spoorlijn*/spoorstaaf*|tor kolejowy/szyny/szyna/torowisk*
    mark|scharf*/flussigkeit*/heiss/heisse/heisser/heisses/blut/blutig*/blutfleck*/blutspur*/gefahr*/lauft aus|sharp*/liquid*/hot/blood*/dangerous*|tranchant*/coupant*/arete* vive*/bord* vif*/liquide*/fuite*/fuit/chaud/chaude/chauds/chaudes/brulant*/sang/sanglant*/dangereu*/avertissement*|cortante*/afilad*/filo/filos/borde* vivo*/liquido*/caliente*/sangre/sangrient*/peligros*/advertencia*|taglient*/affilat*/spigol* viv*/liquid*/caldo/calda/caldi/calde/bollent*/rovente/sangue/insanguinat*/pericolos*/avvertiment*/avvertenz*/segnal* di pericolo|afiad*/cortante*/aresta* viva*/liquido*/quente*/sangue/ensanguentad*/perigos*/aviso*/advertencia*|scherp*/vloeistof*/lekt/heet/hete/bloed*/gevaarlijk*|ostry/ostra/ostre/ostrych/plyn*/ciecz*/wycieka*/cieknie/gorac*/krew/krwi/krwaw*/ostrzegawcz*
    parts|lego*|lego*|lego*|lego*|lego*|lego*/lampada*|lego*|lego*
    metal|metall*/*metall/eisern*/eisen/stahl*/blech*|metal/metallic/iron/steel/tin|metal*/fer/acier*/tole|metal*/hierro/acero/chapa|metall*/ferro/acciaio/latta|metal*/ferro/aco/lata|metaal*/metalen/ijzer*/staal/stalen/blik|metal*/zelaz*/stal/stalow*/blach*
    """
}
