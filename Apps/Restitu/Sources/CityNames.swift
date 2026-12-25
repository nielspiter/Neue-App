import Foundation

/// Ortsnamen in der Sprache der App: Die Flughafenliste nennt Orte in der Landessprache („Lisboa“), ein deutscher Brief
/// schreibt „Lissabon“. Nur Orte, deren Name sich zwischen den acht Sprachen unterscheidet; alle anderen bleiben, wie sie sind.
enum CityNames {
    /// Reihenfolge der Spalten in `table`.
    private static let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    static func name(_ code: String, language: String = AppLang.current) -> String? {
        guard let column = languages.firstIndex(of: language), let row = table[code], row.indices.contains(column) else { return nil }
        return row[column]
    }

    static let table: [String: [String]] = [
        "LIS": ["Lissabon", "Lisbon", "Lisbonne", "Lisboa", "Lisbona", "Lisboa", "Lissabon", "Lizbona"],
        "OPO": ["Porto", "Porto", "Porto", "Oporto", "Porto", "Porto", "Porto", "Porto"],
        "FCO": ["Rom", "Rome", "Rome", "Roma", "Roma", "Roma", "Rome", "Rzym"],
        "CIA": ["Rom-Ciampino", "Rome Ciampino", "Rome-Ciampino", "Roma-Ciampino", "Roma-Ciampino", "Roma-Ciampino", "Rome-Ciampino", "Rzym-Ciampino"],
        "MXP": ["Mailand", "Milan", "Milan", "Milán", "Milano", "Milão", "Milaan", "Mediolan"],
        "LIN": ["Mailand-Linate", "Milan Linate", "Milan-Linate", "Milán-Linate", "Milano-Linate", "Milão-Linate", "Milaan-Linate", "Mediolan-Linate"],
        "BGY": ["Mailand-Bergamo", "Milan Bergamo", "Milan-Bergame", "Milán-Bérgamo", "Milano-Bergamo", "Milão-Bérgamo", "Milaan-Bergamo", "Mediolan-Bergamo"],
        "VCE": ["Venedig", "Venice", "Venise", "Venecia", "Venezia", "Veneza", "Venetië", "Wenecja"],
        "FLR": ["Florenz", "Florence", "Florence", "Florencia", "Firenze", "Florença", "Florence", "Florencja"],
        "NAP": ["Neapel", "Naples", "Naples", "Nápoles", "Napoli", "Nápoles", "Napels", "Neapol"],
        "TRN": ["Turin", "Turin", "Turin", "Turín", "Torino", "Turim", "Turijn", "Turyn"],
        "GOA": ["Genua", "Genoa", "Gênes", "Génova", "Genova", "Génova", "Genua", "Genua"],
        "WAW": ["Warschau", "Warsaw", "Varsovie", "Varsovia", "Varsavia", "Varsóvia", "Warschau", "Warszawa"],
        "WMI": ["Warschau-Modlin", "Warsaw Modlin", "Varsovie-Modlin", "Varsovia-Modlin", "Varsavia-Modlin", "Varsóvia-Modlin", "Warschau-Modlin", "Warszawa-Modlin"],
        "KRK": ["Krakau", "Krakow", "Cracovie", "Cracovia", "Cracovia", "Cracóvia", "Krakau", "Kraków"],
        "GDN": ["Danzig", "Gdansk", "Gdansk", "Gdansk", "Danzica", "Gdansk", "Gdansk", "Gdańsk"],
        "WRO": ["Breslau", "Wroclaw", "Wroclaw", "Breslavia", "Breslavia", "Wroclaw", "Wroclaw", "Wrocław"],
        "PRG": ["Prag", "Prague", "Prague", "Praga", "Praga", "Praga", "Praag", "Praga"],
        "ATH": ["Athen", "Athens", "Athènes", "Atenas", "Atene", "Atenas", "Athene", "Ateny"],
        "CFU": ["Korfu", "Corfu", "Corfou", "Corfú", "Corfù", "Corfu", "Corfu", "Korfu"],
        "RHO": ["Rhodos", "Rhodes", "Rhodes", "Rodas", "Rodi", "Rodes", "Rhodos", "Rodos"],
        "BRU": ["Brüssel", "Brussels", "Bruxelles", "Bruselas", "Bruxelles", "Bruxelas", "Brussel", "Bruksela"],
        "CPH": ["Kopenhagen", "Copenhagen", "Copenhague", "Copenhague", "Copenaghen", "Copenhaga", "Kopenhagen", "Kopenhaga"],
        "VIE": ["Wien", "Vienna", "Vienne", "Viena", "Vienna", "Viena", "Wenen", "Wiedeń"],
        "GVA": ["Genf", "Geneva", "Genève", "Ginebra", "Ginevra", "Genebra", "Genève", "Genewa"],
        "ZRH": ["Zürich", "Zurich", "Zurich", "Zúrich", "Zurigo", "Zurique", "Zürich", "Zurych"],
        "SVQ": ["Sevilla", "Seville", "Séville", "Sevilla", "Siviglia", "Sevilha", "Sevilla", "Sewilla"],
        "TFS": ["Teneriffa Süd", "Tenerife South", "Tenerife Sud", "Tenerife Sur", "Tenerife Sud", "Tenerife Sul", "Tenerife Zuid", "Teneryfa Południe"],
        "TFN": ["Teneriffa Nord", "Tenerife North", "Tenerife Nord", "Tenerife Norte", "Tenerife Nord", "Tenerife Norte", "Tenerife Noord", "Teneryfa Północ"],
        "MUC": ["München", "Munich", "Munich", "Múnich", "Monaco di Baviera", "Munique", "München", "Monachium"],
        "CGN": ["Köln/Bonn", "Cologne/Bonn", "Cologne/Bonn", "Colonia/Bonn", "Colonia/Bonn", "Colónia/Bona", "Keulen/Bonn", "Kolonia/Bonn"],
        "NUE": ["Nürnberg", "Nuremberg", "Nuremberg", "Núremberg", "Norimberga", "Nuremberga", "Neurenberg", "Norymberga"],
        "FRA": ["Frankfurt am Main", "Frankfurt", "Francfort", "Fráncfort", "Francoforte", "Frankfurt", "Frankfurt", "Frankfurt"],
        "BER": ["Berlin", "Berlin", "Berlin", "Berlín", "Berlino", "Berlim", "Berlijn", "Berlin"],
        "HAM": ["Hamburg", "Hamburg", "Hambourg", "Hamburgo", "Amburgo", "Hamburgo", "Hamburg", "Hamburg"],
        "STR": ["Stuttgart", "Stuttgart", "Stuttgart", "Stuttgart", "Stoccarda", "Estugarda", "Stuttgart", "Stuttgart"],
        "CDG": ["Paris", "Paris", "Paris", "París", "Parigi", "Paris", "Parijs", "Paryż"],
        "ORY": ["Paris-Orly", "Paris Orly", "Paris-Orly", "París-Orly", "Parigi-Orly", "Paris-Orly", "Parijs-Orly", "Paryż-Orly"],
        "BVA": ["Paris-Beauvais", "Paris Beauvais", "Paris-Beauvais", "París-Beauvais", "Parigi-Beauvais", "Paris-Beauvais", "Parijs-Beauvais", "Paryż-Beauvais"],
        "NCE": ["Nizza", "Nice", "Nice", "Niza", "Nizza", "Nice", "Nice", "Nicea"],
        "MRS": ["Marseille", "Marseille", "Marseille", "Marsella", "Marsiglia", "Marselha", "Marseille", "Marsylia"],
        "LHR": ["London", "London", "Londres", "Londres", "Londra", "Londres", "Londen", "Londyn"],
        "LGW": ["London-Gatwick", "London Gatwick", "Londres-Gatwick", "Londres-Gatwick", "Londra-Gatwick", "Londres-Gatwick", "Londen-Gatwick", "Londyn-Gatwick"],
        "LCY": ["London-City", "London City", "Londres-City", "Londres-City", "Londra-City", "Londres-City", "Londen-City", "Londyn-City"],
        "LTN": ["London-Luton", "London Luton", "Londres-Luton", "Londres-Luton", "Londra-Luton", "Londres-Luton", "Londen-Luton", "Londyn-Luton"],
        "EDI": ["Edinburgh", "Edinburgh", "Édimbourg", "Edimburgo", "Edimburgo", "Edimburgo", "Edinburgh", "Edynburg"],
        "DUB": ["Dublin", "Dublin", "Dublin", "Dublín", "Dublino", "Dublin", "Dublin", "Dublin"],
        "ARN": ["Stockholm", "Stockholm", "Stockholm", "Estocolmo", "Stoccolma", "Estocolmo", "Stockholm", "Sztokholm"],
        "OTP": ["Bukarest", "Bucharest", "Bucarest", "Bucarest", "Bucarest", "Bucareste", "Boekarest", "Bukareszt"],
        "BBU": ["Bukarest-Băneasa", "Bucharest Băneasa", "Bucarest-Băneasa", "Bucarest-Băneasa", "Bucarest-Băneasa", "Bucareste-Băneasa", "Boekarest-Băneasa", "Bukareszt-Băneasa"],
        "BUD": ["Budapest", "Budapest", "Budapest", "Budapest", "Budapest", "Budapeste", "Boedapest", "Budapeszt"],
        "BEG": ["Belgrad", "Belgrade", "Belgrade", "Belgrado", "Belgrado", "Belgrado", "Belgrado", "Belgrad"],
        "IST": ["Istanbul", "Istanbul", "Istanbul", "Estambul", "Istanbul", "Istambul", "Istanbul", "Stambuł"],
        "ZAG": ["Zagreb", "Zagreb", "Zagreb", "Zagreb", "Zagabria", "Zagrebe", "Zagreb", "Zagrzeb"],
        "LUX": ["Luxemburg", "Luxembourg", "Luxembourg", "Luxemburgo", "Lussemburgo", "Luxemburgo", "Luxemburg", "Luksemburg"],
        "AMS": ["Amsterdam", "Amsterdam", "Amsterdam", "Ámsterdam", "Amsterdam", "Amesterdão", "Amsterdam", "Amsterdam"],
        "PMI": ["Palma de Mallorca", "Palma de Mallorca", "Palma de Majorque", "Palma de Mallorca", "Palma di Maiorca", "Palma de Maiorca", "Palma de Mallorca", "Palma de Mallorca"],
        "MLA": ["Malta", "Malta", "Malte", "Malta", "Malta", "Malta", "Malta", "Malta"],
        "HEL": ["Helsinki", "Helsinki", "Helsinki", "Helsinki", "Helsinki", "Helsínquia", "Helsinki", "Helsinki"],
        "VNO": ["Vilnius", "Vilnius", "Vilnius", "Vilna", "Vilnius", "Vílnius", "Vilnius", "Wilno"]
    ]
}

extension Airport {
    /// Ort in der Sprache der App.
    var localCity: String { CityNames.name(code) ?? city }
}
