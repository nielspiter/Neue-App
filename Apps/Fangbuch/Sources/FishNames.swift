import Foundation

/// Eine Artzuordnung für alle Namen: Kennung, deutscher oder fremdsprachiger Name, Zweitname und lateinischer Name führen zur selben Art.
/// Rekorde, Auswertung, Schonzeit und Schonmaß benutzen nur diese Stelle, sonst hieße derselbe Fisch einmal „Brachse“ und einmal
/// „Brachse (Blei)“. Reine Logik, getestet.
enum FishNames {
    /// Art zu Kennung und Namen. Eine bekannte Kennung gilt immer; fehlt sie, entscheidet allein der Name. Der lateinische Name daneben macht
    /// aus einem unbekannten Fisch keine Art: Aus „andere, Dorsch, Esox lucius“ würde sonst ein Hecht mit dessen Schonzeit.
    static func species(id: String, name: String) -> FishSpecies {
        if let known = FishSpecies(rawValue: id), known != .other { return known }
        return species(named: name) ?? .other
    }

    /// Passen Name und lateinischer Name zur Kennung? Nennt einer eine andere Art, nein. Kennt die App den Namen nicht, muss wenigstens der
    /// lateinische die Kennung stützen.
    static func agree(_ species: FishSpecies, name: String, latin: String) -> Bool {
        let named = self.species(named: name), scientific = self.species(named: latin)
        if let named, named != species { return false }
        if let scientific, scientific != species { return false }
        return named != nil || scientific != nil
    }

    /// Art zu einem Namen, auch mit Zusatz („Flussbarsch (Perca fluviatilis)“, „Döbel/Aitel“). Mehrdeutige und unbekannte Namen
    /// („Forelle“, „Weißfisch“) ergeben `nil`: Lieber keine Regel als eine geratene.
    static func species(named name: String) -> FishSpecies? {
        if let whole = index[CatchInsights.speciesKey(name)] { return whole }
        let parts = name.components(separatedBy: CharacterSet(charactersIn: "(),/;"))
            .map(CatchInsights.speciesKey).filter { !$0.isEmpty }
        let found = Set(parts.compactMap { index[$0] })
        return found.count == 1 ? found.first : nil
    }

    /// Schlüssel zu Art. Steht ein Name bei zwei Arten, fehlt er hier.
    static let index: [String: FishSpecies] = {
        var result: [String: FishSpecies] = [:]
        var doubled: Set<String> = []
        for (species, lines) in table {
            for name in lines.flatMap({ $0.split(separator: "|") }) {
                let key = CatchInsights.speciesKey(String(name))
                if let other = result[key], other != species { doubled.insert(key) }
                result[key] = species
            }
        }
        for key in doubled { result[key] = nil }
        return result
    }()

    /// Namen in den acht Sprachen der App, gebräuchliche Zweitnamen und lateinische Namen.
    static let table: [FishSpecies: [String]] = [
        .pike: ["Hecht|Pike|Brochet|Lucio|Luccio|Snoek|Szczupak|Esox lucius|Flusshecht|Northern pike|Grand brochet|Lucio europeo",
            "Lucio del norte|Luccio europeo|Lúcio-europeu|Szczupak pospolity"],
        .zander: ["Zander|Sandre|Lucioperca|Snoekbaars|Sandacz|Sander lucioperca|Stizostedion lucioperca|Schill|Hechtbarsch",
            "Pikeperch|Pike-perch|Sandre doré|Sandra|Sander|Sandacz pospolity"],
        .perch: ["Flussbarsch|Perch|Perche|Perca|Persico reale|Baars|Okoń|Perca fluviatilis|Barsch|Egli|Kretzer|European perch",
            "Perche commune|Perche fluviatile|Perca europea|Perca de río|Persico|Pesce persico|Perca-europeia|Rivierbaars",
            "Okoń pospolity"],
        .ruffe: ["Kaulbarsch|Ruffe|Grémille|Acerina|Pos|Jazgarz|Gymnocephalus cernua|Gymnocephalus cernuus|Pfaffenlaus",
            "Eurasian ruffe|Pope|Perche goujonnière|Jazgarz pospolity"],
        .asp: ["Rapfen|Asp|Aspe|Aspio|Roofblei|Boleń|Leuciscus aspius|Aspius aspius|Schied|Aspe européen|Boleń pospolity"],
        .catfish: ["Wels|Wels catfish|Silure glane|Siluro|Meerval|Sum|Silurus glanis|Waller|Europäischer Wels|Flusswels",
            "European catfish|Silure|Silure européen|Siluro europeo|Siluro d'Europa|Siluro-europeu|Europese meerval",
            "Sum europejski|Sum pospolity"],
        .eel: ["Aal|Eel|Anguille|Anguila|Anguilla|Enguia|Paling|Węgorz|Anguilla anguilla|Flussaal|Europäischer Aal|European eel",
            "Anguille européenne|Anguille d'Europe|Anguila europea|Anguilla europea|Enguia-europeia|Europese paling",
            "Europese aal|Węgorz europejski"],
        .burbot: ["Quappe|Rutte|Burbot|Lotte|Lota|Bottatrice|Kwabaal|Miętus|Lota lota|Trüsche|Aalrutte|Aalquappe|Lotte de rivière",
            "Lote de rivière",
            "Lote|Lota de río|Miętus pospolity"],
        .brown_trout: ["Bachforelle|Brown trout|Truite fario|Trucha común|Trota fario|Truta-de-rio|Beekforel|Pstrąg potokowy",
            "Salmo trutta fario|Truite commune|Truite de rivière|Trucha de río|Trucha fario|Trota di torrente",
            "Trota di ruscello|Truta-fário|Truta-comum"],
        .rainbow_trout: ["Regenbogenforelle|Rainbow trout|Truite arc-en-ciel|Trucha arcoíris|Trota iridea|Truta-arco-íris|Regenboogforel",
            "Pstrąg tęczowy|Oncorhynchus mykiss|Salmo gairdneri|Regenbogner|Trucha arco iris"],
        .lake_trout: ["Seeforelle|Lake trout|Truite de lac|Trucha de lago|Trota lacustre|Truta-de-lago|Meerforel|Pstrąg jeziorowy",
            "Salmo trutta lacustris|Salmo trutta f. lacustris|Truite lacustre|Trucha lacustre|Trota di lago|Truta-lacustre",
            "Troć jeziorowa"],
        .sea_trout: ["Meerforelle|Sea trout|Truite de mer|Trucha marina|Trota di mare|Truta-marisca|Zeeforel|Troć wędrowna",
            "Salmo trutta trutta|Trucha de mar|Reo|Trota marina|Truta-do-mar|Truta-marinha|Troć"],
        .brook_trout: ["Bachsaibling|Brook trout|Saumon de fontaine|Salvelino|Salmerino di fonte|Truta-de-fonte|Bronforel",
            "Pstrąg źródlany|Salvelinus fontinalis|Brook char|Speckled trout|Omble de fontaine|Trucha de arroyo",
            "Trucha de fontana|Salvelino de fontana|Salmerino di fontana|Salvelino-das-fontes|Beekridder"],
        .char: ["Seesaibling|Arctic char|Omble chevalier|Salvelino alpino|Salmerino alpino|Salvelino-ártico|Poolzalm|Golec",
            "Salvelinus alpinus|Salvelinus umbla|Rötel|Arctic charr|Omble de l'Arctique|Trucha alpina|Trucha ártica",
            "Truta-ártica|Trekzalm|Golec zwyczajny|Palia alpejska|Palia"],
        .grayling: ["Äsche|Grayling|Ombre commun|Tímalo|Temolo|Vlagzalm|Lipień|Thymallus thymallus|Europäische Äsche",
            "European grayling|Ombre|Ombre de rivière|Tímalo europeo|Temolo europeo|Peixe-sombra|Lipień pospolity"],
        .huchen: ["Huchen|Huchon|Salmón del Danubio|Salmone del Danubio|Salmão-do-Danúbio|Donauzalm|Głowacica|Hucho hucho",
            "Donaulachs|Danube salmon|Saumon du Danube|Hucho|Głowacica dunajska"],
        .salmon: ["Lachs|Atlantic salmon|Saumon atlantique|Salmón atlántico|Salmone atlantico|Salmão-do-Atlântico|Atlantische zalm",
            "Łosoś atlantycki|Salmo salar|Atlantischer Lachs|Atlantiklachs|Salmon|Saumon|Salmone|Salmão|Zalm|Łosoś",
            "Łosoś szlachetny"],
        .whitefish: ["Renke|Felchen|Maräne|Whitefish|Corégone|Coregono|Grote marene|Sieja|Coregonus|Coregonus lavaretus",
            "Coregonus wartmanni|Coregonus sp|Coregonus spp|Coregonus maraena|Blaufelchen|Große Maräne|Ostseeschnäpel",
            "Reinanke|Balchen|Common whitefish|European whitefish|Lavaret|Corégone lavaret|Lavareto|Coregone lavarello",
            "Lavarello|Houting|Grote houting|Marene|Sieja pospolita"],
        .carp: ["Karpfen|Carp|Carpe|Carpa|Karper|Karp|Cyprinus carpio|Schuppenkarpfen|Spiegelkarpfen|Lederkarpfen|Zeilkarpfen",
            "Wildkarpfen|Common carp|Mirror carp|Leather carp|Carpe commune|Carpe miroir|Carpe cuir|Carpa común",
            "Carpa común europea|Carpa espejo|Carpa comune|Carpa a specchi|Carpa regina|Carpa-comum|Carpa-espelho|Schubkarper",
            "Spiegelkarper|Lederkarper|Karp królewski|Karp pełnołuski|Karp lustrzeń"],
        .crucian_carp: ["Karausche|Crucian carp|Carassin|Carpín|Carassio|Kroeskarper|Karaś pospolity|Carassius carassius|Carassin commun",
            "Carpín común|Carpín de Europa|Carassio comune|Pimpão-comum|Karaś|Karaś złocisty"],
        .prussian_carp: ["Giebel|Prussian carp|Carassin argenté|Carpín plateado|Carassio gibelio|Carassio-prateado|Karaś srebrzysty",
            "Carassius gibelio|Silberkarausche|Gibel carp|Carassin gibèle|Carpín de Prusia|Carpe prussienne"],
        .tench: ["Schleie|Tench|Tanche|Tenca|Tinca|Zeelt|Lin|Tinca tinca|Schlei|Doctor fish|Tanche commune|Tenca europea",
            "Tinca comune|Tenca-comum|Lin pospolity"],
        .bream: ["Brachse|Blei|Common bream|Brème commune|Brema común|Abramide|Brema|Brasem|Leszcz|Abramis brama|Brachsen|Brasse",
            "Brassen|Bresen|Bream|Bronze bream|Freshwater bream|Brème|Abramide comune|Brema-comum|Leszcz pospolity"],
        .white_bream: ["Güster|White bream|Brème bordelière|Brema blanca|Blicca|Brema-branca|Kolblei|Krąp|Blicca bjoerkna|Blicca bjorkna",
            "Abramis bjoerkna|Blicke|Halbbrachse|Pliete|Silver bream|Brème blanche|Krąp pospolity"],
        .roach: ["Rotauge|Roach|Gardon|Rutilo|Ruivaco|Blankvoorn|Płoć|Rutilus rutilus|Plötze|Schwal|Common roach|Gardon commun",
            "Gardon blanc|Rutilo común|Bermejuela del norte|Gardon rosso|Płotka"],
        .rudd: ["Rotfeder|Rudd|Rotengle|Gardí|Scardola|Escardinho|Rietvoorn|Wzdręga|Scardinius erythrophthalmus|Common rudd",
            "Rotengle commun|Gardon rouge|Escardino|Rutilo de aletas rojas|Scardola europea|Ruisvoorn"],
        .chub: ["Döbel|Aitel|Chub|Chevesne|Cacho|Cavedano|Escalo|Kopvoorn|Kleń|Squalius cephalus|Leuciscus cephalus|Alet|Dickkopf",
            "Cacho plateado|European chub|Chevaine|Chevesne commun|Chevaine commun|Cacho europeo|Cavedano europeo|Meun|Kleń pospolity"],
        .ide: ["Aland|Nerfling|Ide|Ide mélanote|Id|Ido|Winde|Jaź|Leuciscus idus|Orfe|Goldorfe|Orf|Golden orfe|Ide dorée",
            "Ido mélanote"],
        .dace: ["Hasel|Dace|Vandoise|Leucisco|Leuciscus|Serpeling|Jelec|Leuciscus leuciscus|Häsling|Common dace|Vandoise commune",
            "Leucisco común|Leucisco comune|Jelec pospolity"],
        .nase: ["Nase|Hotu|Madrilla|Naso|Sneep|Podusta|Chondrostoma nasus|Näsling|Common nase|Nase commun|Hotu commun",
            "Boga del Danubio|Świnka"],
        .barbel: ["Barbe|Barbel|Barbeau|Barbo|Barbeel|Brzana|Barbus barbus|Flussbarbe|Common barbel|River barbel|Barbeau commun",
            "Barbeau fluviatile|Barbo común|Barbo de río|Barbo comune|Barbo europeo|Barbo d'oltralpe|Barbo-comum",
            "Brzana pospolita"],
        .vimba: ["Zährte|Vimba|Vimbe|Blauwneus|Certa|Vimba vimba|Rußnase|Russnase|Blaunase|Vimba bream|Vimbe commune",
            "Certa pospolita"],
        .bleak: ["Ukelei|Laube|Bleak|Ablette|Alburno|Alborella|Alver|Ukleja|Alburnus alburnus|Lauben|Ukelay|Common bleak",
            "Ablette commune|Alburno común|Alborella europea|Ukleja pospolita"],
        .gudgeon: ["Gründling|Gudgeon|Goujon|Gobio|Gobione|Gobião|Riviergrondel|Kiełb|Gobio gobio|Kresse|Common gudgeon",
            "Goujon commun|Gobio común|Gobione europeo|Kiełb pospolity"],
        .minnow: ["Elritze|Minnow|Vairon|Piscardo|Sanguinerola|Vairão|Elrits|Strzebla potokowa|Phoxinus phoxinus|Pfrille",
            "Common minnow|European minnow|Eurasian minnow|Vairon commun|Piscardo europeo|Fregarolo|Strzebla"],
        .bullhead: ["Groppe|Koppe|Bullhead|Chabot|Cotto|Scazzone|Cabeçudo|Rivierdonderpad|Głowacz białopłetwy|Cottus gobio|Mühlkoppe",
            "European bullhead|Miller's thumb|Chabot commun|Coto|Cavilat|Scazzone europeo|Donderpad|Głowacz"],
        .bitterling: ["Bitterling|Bouvière|Amarguillo|Rodeo amaro|Rodeu|Bittervoorn|Różanka|Rhodeus amarus|Rhodeus sericeus",
            "Rhodeus sericeus amarus|Europäischer Bitterling|European bitterling|Bouvière commune|Rodeo|Różanka pospolita"],
        .sturgeon: ["Stör|Sturgeon|Esturgeon|Esturión|Storione|Esturjão|Steur|Jesiotr|Acipenser|Acipenser sturio|Acipenser baerii",
            "Acipenser gueldenstaedtii|Acipenser ruthenus|Acipenser stellatus|Acipenser oxyrinchus|Huso huso",
            "Europäischer Stör|Sterlet|Hausen|Beluga sturgeon|European sturgeon|Siberian sturgeon|Esturgeon européen",
            "Esturgeon commun|Esturión común|Storione comune|Esturjão-europeu|Solho|Jesiotr zachodni|Jesiotr ostronosy"]
    ]
}

/// Arten, die im Foto leicht verwechselt werden, als feste Liste der App. Sie gilt immer mit, auch wenn die Auswertung keine nennt:
/// Ist eine davon gerade geschont, auch nur in bestimmten Gewässern, steht das bis zur Bestätigung der Art als Hinweis da.
extension FishSpecies {
    var lookalikes: [FishSpecies] {
        switch self {
        case .brown_trout: return [.sea_trout, .lake_trout, .rainbow_trout, .salmon, .huchen, .brook_trout]
        case .rainbow_trout: return [.brown_trout, .sea_trout, .lake_trout, .brook_trout, .salmon, .huchen]
        case .lake_trout: return [.brown_trout, .sea_trout, .rainbow_trout, .salmon, .huchen, .char]
        case .sea_trout: return [.salmon, .brown_trout, .lake_trout, .rainbow_trout]
        case .salmon: return [.sea_trout, .lake_trout, .brown_trout, .rainbow_trout, .huchen]
        case .brook_trout: return [.char, .brown_trout, .rainbow_trout]
        case .char: return [.brook_trout, .lake_trout, .brown_trout]
        case .huchen: return [.lake_trout, .brown_trout, .rainbow_trout, .salmon]
        case .grayling: return [.whitefish, .nase, .dace]
        case .whitefish: return [.grayling]
        case .carp: return [.crucian_carp, .prussian_carp]
        case .crucian_carp: return [.prussian_carp, .carp, .bitterling]
        case .prussian_carp: return [.crucian_carp, .carp]
        case .bitterling: return [.crucian_carp]
        case .bream: return [.white_bream, .vimba]
        case .white_bream: return [.bream, .vimba]
        case .vimba: return [.nase, .bream, .white_bream]
        case .roach: return [.rudd, .ide]
        case .rudd: return [.roach, .ide]
        case .chub: return [.ide, .dace, .asp]
        case .ide: return [.chub, .roach, .dace]
        case .dace: return [.chub, .ide, .nase, .grayling, .minnow]
        case .nase: return [.vimba, .dace, .grayling]
        case .asp: return [.chub, .bleak]
        case .bleak: return [.asp, .dace]
        case .barbel: return [.gudgeon]
        case .gudgeon: return [.barbel, .bullhead, .minnow]
        case .bullhead: return [.gudgeon, .burbot]
        case .minnow: return [.dace, .gudgeon]
        case .burbot: return [.catfish, .bullhead]
        case .catfish: return [.burbot]
        case .ruffe: return [.perch, .zander]
        case .perch: return [.ruffe, .zander]
        case .zander: return [.perch]
        case .pike, .tench, .eel, .sturgeon, .other: return []
        }
    }
}
