import Foundation

/// Land, Branche und Anbieter, soweit sie sich belegen lassen: aus der Kennung, dem Namen des Wertpapiers oder der Tabelle bekannter Fonds.
/// Alles ist als Vorschlag gekennzeichnet und in der Position änderbar; was sich nicht belegen lässt, bleibt offen.
enum Vorschlag {
    struct Angaben: Equatable {
        var land: String?
        var branche: String?
        var anbieter: String?

        /// Für `Position.vorschlaege`.
        var kennungen: String {
            var liste: [Rechner.Merkmal] = []
            if land != nil { liste.append(.land) }
            if branche != nil { liste.append(.branche) }
            if anbieter != nil { liste.append(.anbieter) }
            return liste.map(\.rawValue).joined(separator: ",")
        }
    }

    static func angaben(isin: String, name: String, art: PapierArt) -> Angaben {
        let kennung = isin.uppercased()
        guard art == .etf || art == .fonds else { return Angaben(land: land(isin: kennung, art: art)) }
        let bekannt = fonds[kennung]
        let streuung = index(bekannt?.index ?? name)
        return Angaben(land: streuung.land, branche: streuung.branche, anbieter: anbieter(name: name, art: art) ?? bekannt?.anbieter)
    }

    /// Land aus der ISIN, nur für Aktien und Anleihen: Das ist der Sitz, nicht wo das Unternehmen verdient. Bei Fonds steht dort nur der Sitz
    /// des Fonds, nicht wo er anlegt; Irland und Luxemburg bleiben offen, weil hinter diesen Kennungen meist ein Fonds steckt.
    static func land(isin: String, art: PapierArt) -> String? {
        guard art == .aktie || art == .anleihe else { return nil }
        let code = String(isin.prefix(2)).uppercased()
        guard !["IE", "LU"].contains(code), Locale.Region.isoRegions.contains(where: { $0.identifier == code }) else { return nil }
        return code
    }

    /// Anbieter eines Fonds, wenn der Name mit einem bekannten Haus beginnt.
    static func anbieter(name: String, art: PapierArt) -> String? {
        guard art == .etf || art == .fonds else { return nil }
        let bekannt = ["iShares", "Vanguard", "Xtrackers", "Amundi", "Lyxor", "Invesco", "SPDR", "UBS", "Deka", "DWS", "Union", "VanEck",
                       "WisdomTree", "HSBC", "Fidelity", "Franklin", "JPMorgan", "Flossbach", "Allianz", "BNP Paribas", "L&G"]
        let klein = name.lowercased()
        return bekannt.first { klein.hasPrefix($0.lowercased()) } ?? kuerzel.first { klein.hasPrefix($0.anfang) }?.anbieter
    }

    /// So kürzen deutsche Banken die Fondsnamen: „ISHSIII-CORE MSCI WLD“, „VANG.FTSE A.-WO.“, „XTR.(IE)-MSCI WORLD“.
    private static let kuerzel: [(anfang: String, anbieter: String)] = [("ishs", "iShares"), ("ish.", "iShares"), ("vang.", "Vanguard"), ("xtr.", "Xtrackers"), ("amund.", "Amundi")]

    /// Sieht die Kennung oder der Name nach einem Indexfonds aus, auch wenn „ETF“ nicht dasteht?
    static func istFonds(isin: String, name: String) -> Bool {
        let klein = name.lowercased()
        return fonds[isin.uppercased()] != nil || kuerzel.contains { klein.hasPrefix($0.anfang) }
    }

    /// Was der Name des Index sagt: Ein Weltindex streut über Länder, der S&P 500 enthält Unternehmen aus den USA. Nennt er eine Branche, gilt
    /// sie; einen nicht erkannten Index errät die App nicht.
    static func index(_ name: String) -> (land: String?, branche: String?) {
        let klein = name.lowercased()
        func hat(_ muster: String) -> Bool { !DokumentLeser.treffer(muster, in: klein).isEmpty }
        // „World ex USA“ und Ähnliches meint nicht den ganzen Index.
        guard !hat("\\bex[ .-]") else { return (nil, nil) }
        let welt = hat("\\b(?:msci|ftse)\\s+(?:all[ -]world|all country world|acwi|world)\\b")
        let usa = hat("\\bs&p\\s?500\\b|\\bmsci usa\\b")
        let breit = welt || usa || hat("\\bstoxx europe 600\\b|\\bmsci (?:europe|emerging markets|em)\\b")
        let zweige: [(muster: String, branche: Branche?)] = [
            ("\\binformation technology\\b|\\btechnology\\b", .technik), ("\\bhealth ?care\\b", .gesundheit), ("\\benergy\\b", .energie),
            ("\\bfinancials?\\b|\\bbanks?\\b", .finanzen), ("\\binsurance\\b", .versicherung), ("\\bindustrials?\\b", .industrie),
            ("\\bconsumer (?:staples|discretionary)\\b", .konsum),
            ("\\bmaterials\\b|\\butilities\\b|\\breal estate\\b|\\bcommunication\\b|\\bsector\\b", nil),
        ]
        let zweig = zweige.first { hat($0.muster) }
        return (welt ? LandName.welt : usa ? "US" : nil, zweig.map { $0.branche?.rawValue } ?? (breit ? Branche.breit.rawValue : nil))
    }

    /// Verbreitete Fonds mit ihrem Anbieter und Index. Nur Kennungen, die fest dazu gehören; jede hat eine gültige Prüfziffer (Test).
    static let fonds: [String: (anbieter: String, index: String)] = [
        "IE00BK5BQT80": ("Vanguard", "FTSE All-World"),
        "IE00B3RBWM25": ("Vanguard", "FTSE All-World"),
        "IE00B8GKDB10": ("Vanguard", "FTSE All-World High Dividend Yield"),
        "IE00B3XXRP09": ("Vanguard", "S&P 500"),
        "IE00BFMXXD54": ("Vanguard", "S&P 500"),
        "IE00B4L5Y983": ("iShares", "MSCI World"),
        "IE00B0M62Q58": ("iShares", "MSCI World"),
        "IE00B6R52259": ("iShares", "MSCI ACWI"),
        "IE00B5BMR087": ("iShares", "S&P 500"),
        "IE00BKM4GZ66": ("iShares", "MSCI Emerging Markets IMI"),
        "IE00B53SZB19": ("iShares", "Nasdaq 100"),
        "DE0005933931": ("iShares", "DAX"),
        "DE0002635307": ("iShares", "STOXX Europe 600"),
        "IE00BJ0KDQ92": ("Xtrackers", "MSCI World"),
        "LU0274208692": ("Xtrackers", "MSCI World"),
        "LU1681043599": ("Amundi", "MSCI World"),
        "LU0908500753": ("Amundi", "STOXX Europe 600"),
        "IE00B44Z5B48": ("SPDR", "MSCI ACWI"),
        "IE00B3YLTY66": ("SPDR", "MSCI ACWI"),
    ]
}
