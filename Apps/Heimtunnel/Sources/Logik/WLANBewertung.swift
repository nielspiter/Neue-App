import Foundation

/// Ampel in drei Stufen. Reihenfolge: grün < gelb < rot (das Schlechteste zählt).
enum Ampel: Int, Comparable, Equatable {
    case gruen = 0, gelb = 1, rot = 2

    static func < (a: Ampel, b: Ampel) -> Bool { a.rawValue < b.rawValue }

    var textKey: String {
        switch self {
        case .gruen: return "check.light.green"
        case .gelb: return "check.light.yellow"
        case .rot: return "check.light.red"
        }
    }
}

/// Verschlüsselung des WLANs, wie iOS sie meldet.
enum WLANSicherheit: Equatable {
    case keinWLAN, offen, wep, wpaPersonal, wpaEnterprise, unbekannt
}

/// Ergebnis der Prüfung „Anmeldeseite?“ (Hotel-/Café-Portal).
enum AnmeldeseitenBefund: Equatable {
    case keine, vermutet, keinInternet
}

/// Ergebnis der Prüfung „Zuhause erreichbar?“.
enum ZuhauseBefund: Equatable {
    /// Noch kein Zuhause eingerichtet.
    case nichtGeprueft
    /// Name wird gefunden und der Router antwortet (TCP 443).
    case erreichbar
    /// Name wird gefunden; ob der Tunnel-Zugang (UDP 500/4500) offen ist, lässt sich vorab nicht prüfen.
    case adresseGefunden
    /// Name wird nicht gefunden (MyFRITZ!/DynDNS falsch oder Router aus).
    case nichtGefunden
}

/// Alles, was die WLAN-Prüfung gemessen hat – Eingabe der reinen Bewertung.
struct WLANBefund: Equatable {
    var name: String?
    var sicherheit: WLANSicherheit
    var anmeldeseite: AnmeldeseitenBefund
    var zuhause: ZuhauseBefund
    var vertraut: Bool = false
    /// Gemessenes Netz; nil: nicht gemessen.
    var netz: NetzArt? = nil

    /// Baut den Befund aus dem Gemessenen. Außerhalb eines WLANs gibt es weder WLAN-Namen noch Anmeldeseite: Kommt dort statt Apples Prüfseite
    /// etwas anderes, ist das Internet gerade nicht frei.
    static func gemessen(netz: NetzArt, name: String?, sicherheit: WLANSicherheit, anmeldeseite: AnmeldeseitenBefund, zuhause: ZuhauseBefund,
                         einstellungen: AutoSchutzEinstellungen) -> WLANBefund {
        if netz == .wlan {
            return WLANBefund(name: name, sicherheit: sicherheit, anmeldeseite: anmeldeseite, zuhause: zuhause,
                              vertraut: einstellungen.istVertraut(name), netz: .wlan)
        }
        // Internet ohne erkennbaren Anschluss: Dann ist nur sicher, dass eines da ist.
        if netz == .keines, anmeldeseite == .keine {
            return WLANBefund(name: nil, sicherheit: .unbekannt, anmeldeseite: .keine, zuhause: zuhause)
        }
        return WLANBefund(name: nil, sicherheit: .keinWLAN, anmeldeseite: anmeldeseite == .keine ? .keine : .keinInternet, zuhause: zuhause,
                          netz: netz)
    }

    /// Das Netz hat gewechselt, die neue Prüfung läuft noch: Vom alten Ort bleibt nichts stehen. `neuerOrt`: ein anderes Netz derselben Art,
    /// zum Beispiel von einem WLAN ins nächste.
    func imNetz(_ neu: NetzArt, neuerOrt: Bool = false) -> WLANBefund {
        guard neuerOrt || (netz ?? (sicherheit == .keinWLAN ? .mobilfunk : .wlan)) != neu else { return self }
        return WLANBefund(name: nil, sicherheit: neu == .wlan ? .unbekannt : .keinWLAN, anmeldeseite: neu == .keines ? .keinInternet : .keine,
                          zuhause: zuhause, netz: neu)
    }

    /// Wort für den Ort, wenn es kein WLAN ist.
    var netzKey: String? {
        guard sicherheit == .keinWLAN else { return nil }
        switch netz {
        case .kabel: return "start.place.cable"
        case .keines: return "start.place.none"
        case .mobilfunk, .wlan, nil: return "start.place.cellular"
        }
    }
}

enum ZeugnisThema: Equatable { case verschluesselung, anmeldeseite, zuhause }

/// Eine Zeile des WLAN-Zeugnisses: Thema, Ampel, Satz (als Text-Schlüssel).
struct ZeugnisZeile: Equatable {
    let thema: ZeugnisThema
    let ampel: Ampel
    let textKey: String
}

/// Ergebnis: drei Zeilen, Gesamt-Ampel und eine Empfehlung in einem Satz.
struct WLANZeugnis: Equatable {
    let zeilen: [ZeugnisZeile]
    let ampel: Ampel
    let empfehlungKey: String
}

/// Woher eine Aussage stammt (Herkunfts-Etikett): ehrlich unterscheiden, was gemessen und was nur vermutet ist.
enum Herkunft: Equatable {
    case vonIOS, gemessen, vermutet, adresseOk, nichtPruefbar, tagebuch

    var textKey: String {
        switch self {
        case .vonIOS: return "origin.ios"
        case .gemessen: return "origin.measured"
        case .vermutet: return "origin.guessed"
        case .adresseOk: return "origin.address"
        case .nichtPruefbar: return "origin.uncheckable"
        case .tagebuch: return "origin.diary"
        }
    }
}

/// Reine Bewertung (SOLL „WLAN-Prüfung“): Eingaben → Ampel + Sätze. Keine Netz-Zugriffe, voll testbar.
enum WLANBewertung {
    static func zeugnis(_ b: WLANBefund) -> WLANZeugnis {
        let zeilen = [verschluesselung(b), anmeldeseite(b.anmeldeseite), zuhause(b.zuhause)]
        let ampel = zeilen.map(\.ampel).max() ?? .gelb
        return WLANZeugnis(zeilen: zeilen, ampel: ampel, empfehlungKey: empfehlung(b))
    }

    static func verschluesselung(_ b: WLANBefund) -> ZeugnisZeile {
        switch b.sicherheit {
        case .keinWLAN: return ZeugnisZeile(thema: .verschluesselung, ampel: .gelb, textKey: "check.enc.none")
        case .offen: return ZeugnisZeile(thema: .verschluesselung, ampel: .rot, textKey: "check.enc.open")
        case .wep: return ZeugnisZeile(thema: .verschluesselung, ampel: .rot, textKey: "check.enc.weak")
        case .wpaPersonal, .wpaEnterprise:
            return ZeugnisZeile(thema: .verschluesselung, ampel: .gruen, textKey: "check.enc.ok")
        case .unbekannt: return ZeugnisZeile(thema: .verschluesselung, ampel: .gelb, textKey: "check.enc.unknown")
        }
    }

    static func anmeldeseite(_ a: AnmeldeseitenBefund) -> ZeugnisZeile {
        switch a {
        case .keine: return ZeugnisZeile(thema: .anmeldeseite, ampel: .gruen, textKey: "check.portal.none")
        case .vermutet: return ZeugnisZeile(thema: .anmeldeseite, ampel: .gelb, textKey: "check.portal.yes")
        case .keinInternet: return ZeugnisZeile(thema: .anmeldeseite, ampel: .rot, textKey: "check.portal.offline")
        }
    }

    static func zuhause(_ z: ZuhauseBefund) -> ZeugnisZeile {
        switch z {
        case .nichtGeprueft: return ZeugnisZeile(thema: .zuhause, ampel: .gelb, textKey: "check.home.none")
        case .erreichbar: return ZeugnisZeile(thema: .zuhause, ampel: .gruen, textKey: "check.home.ok")
        case .adresseGefunden: return ZeugnisZeile(thema: .zuhause, ampel: .gruen, textKey: "check.home.found")
        case .nichtGefunden: return ZeugnisZeile(thema: .zuhause, ampel: .rot, textKey: "check.home.notfound")
        }
    }

    /// Herkunft einer Zeugnis-Zeile: Verschlüsselung meldet iOS, Anmeldeseite „vermutet“ nur bei fremder Antwort,
    /// Zuhause „Adresse ok“, solange nur der Name gefunden wurde.
    static func herkunft(_ zeile: ZeugnisZeile, befund b: WLANBefund) -> Herkunft {
        switch zeile.thema {
        case .verschluesselung:
            return b.sicherheit == .unbekannt ? .nichtPruefbar : .vonIOS
        case .anmeldeseite:
            return b.anmeldeseite == .vermutet ? .vermutet : .gemessen
        case .zuhause:
            switch b.zuhause {
            case .nichtGeprueft: return .nichtPruefbar
            case .adresseGefunden: return .adresseOk
            case .erreichbar, .nichtGefunden: return .gemessen
            }
        }
    }

    /// Kurzfassung einer Zeugnis-Zeile für die Prüf-Leuchten auf „Unterwegs“ (Schlüssel + ".short").
    static func kurzKey(_ zeile: ZeugnisZeile) -> String {
        zeile.textKey + ".short"
    }

    /// Überschrift eines Prüfpunkts im Prüfprotokoll.
    static func titelKey(_ thema: ZeugnisThema) -> String {
        switch thema {
        case .verschluesselung: return "check.row.enc"
        case .anmeldeseite: return "check.row.portal"
        case .zuhause: return "check.row.home"
        }
    }

    /// Der eine nächste Schritt. Was zuerst gelöst werden muss, kommt zuerst.
    static func empfehlung(_ b: WLANBefund) -> String {
        if b.anmeldeseite == .keinInternet { return "check.advice.offline" }
        if b.anmeldeseite == .vermutet { return "check.advice.portal" }
        if b.zuhause == .nichtGefunden { return "check.advice.home" }
        if b.zuhause == .nichtGeprueft { return "check.advice.setup" }
        if b.vertraut && (b.sicherheit == .wpaPersonal || b.sicherheit == .wpaEnterprise) { return "check.advice.trusted" }
        if b.sicherheit == .offen || b.sicherheit == .wep { return "check.advice.tunnelNow" }
        return "check.advice.tunnel"
    }

    /// Deutung der Apple-Prüfseite: Antwort mit „Success“ = freies Internet; andere Antwort = Anmeldeseite; keine = kein Internet.
    static func deuteAnmeldeseite(status: Int?, inhalt: String?) -> AnmeldeseitenBefund {
        guard let status else { return .keinInternet }
        if status == 200, let inhalt, inhalt.contains("Success") { return .keine }
        return .vermutet
    }
}
