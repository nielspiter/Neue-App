import Foundation

/// Mappen-Vorschlag auf dem Gerät (SOLL.md P5): Schlüsselwörter in den 8 Sprachen der App bestimmen die Art des
/// Papiers, die Art bestimmt die Mappe. Kein Netz, keine KI. Der Vorschlag ist auf dem Laufzettel änderbar.
enum Classifier {
    struct Suggestion: Equatable {
        var kind: DocKind
        var folder: Folder
        var certainty: Certainty
        /// Gefundene Schlüsselwörter (für Tests und die Anzeige „erkannt an …“).
        var matched: [String]
    }

    /// Schlüsselwörter je Art, klein und ohne Akzente geschrieben (wie `TextFold`). Reihenfolge = Vorrang bei Gleichstand:
    /// genaue Arten zuerst, allgemeine (Police, Beleg, Garantie) zuletzt.
    static let keywords: [(DocKind, [String])] = [
        (.idCard, ["personalausweis", "identity card", "national identity", "carte nationale d'identite", "carte d'identite",
                   "documento nacional de identidad", "carta d'identita", "carta di identita", "cartao de cidadao",
                   "bilhete de identidade", "identiteitskaart", "identiteitsbewijs", "dowod osobisty"]),
        (.passport, ["reisepass", "passport", "passeport", "pasaporte", "passaporto", "passaporte", "paspoort", "paszport"]),
        (.driverLicense, ["fuhrerschein", "driving licence", "driver's license", "driver license", "driving license",
                          "permis de conduire", "permiso de conducir", "patente di guida", "carta de conducao", "rijbewijs",
                          "prawo jazdy"]),
        (.birthCertificate, ["geburtsurkunde", "birth certificate", "acte de naissance", "partida de nacimiento",
                             "certificado de nacimiento", "atto di nascita", "certidao de nascimento", "geboorteakte",
                             "akt urodzenia"]),
        (.handover, ["ubergabeprotokoll", "wohnungsubergabe", "handover protocol", "inventory report", "check-in report",
                     "etat des lieux", "acta de entrega", "verbale di consegna", "auto de vistoria", "opleveringsrapport",
                     "protokol zdawczo", "protokol odbioru"]),
        (.lease, ["mietvertrag", "wohnraummietvertrag", "vermieter", "tenancy agreement", "lease agreement", "rental agreement",
                  "landlord", "contrat de location", "bailleur", "contrato de arrendamiento", "contrato de alquiler", "arrendador",
                  "contratto di locazione", "contratto di affitto", "locatore", "contrato de arrendamento", "senhorio",
                  "huurovereenkomst", "huurcontract", "verhuurder", "umowa najmu", "wynajmujacy"]),
        (.utility, ["stromvertrag", "gasvertrag", "stromlieferung", "energieliefervertrag", "electricity contract",
                    "energy supply", "gas supply", "contrat d'electricite", "fourniture d'electricite", "contrato de luz",
                    "suministro electrico", "contratto luce", "fornitura di energia", "contrato de eletricidade",
                    "energiecontract", "leveringsovereenkomst", "umowa kompleksowa", "sprzedaz energii"]),
        (.carInsurance, ["kfz-versicherung", "kfz versicherung", "autoversicherung", "kfz-haftpflicht", "kraftfahrtversicherung",
                         "car insurance", "motor insurance", "vehicle insurance", "assurance auto", "seguro de coche",
                         "seguro del automovil", "assicurazione auto", "rc auto", "seguro automovel", "autoverzekering",
                         "ubezpieczenie samochodu", "oc pojazdu", "ubezpieczenie oc/ac"]),
        (.contents, ["hausratversicherung", "hausrat", "home contents", "contents insurance", "household insurance",
                     "assurance habitation", "multirrisque habitation", "seguro de hogar", "multirriesgo hogar",
                     "assicurazione casa", "seguro de habitacao", "seguro multirriscos", "inboedelverzekering",
                     "ubezpieczenie mieszkania", "ubezpieczenie domu"]),
        (.liability, ["haftpflichtversicherung", "privathaftpflichtversicherung", "privathaftpflicht", "privat-haftpflicht", "liability insurance",
                      "personal liability", "responsabilite civile", "responsabilidad civil", "responsabilita civile",
                      "responsabilidade civil", "aansprakelijkheidsverzekering", "odpowiedzialnosci cywilnej"]),
        (.healthInsurance, ["krankenversicherung", "krankenkasse", "zahnzusatz", "health insurance", "medical insurance",
                            "assurance maladie", "mutuelle", "seguro de salud", "seguro medico", "assicurazione sanitaria",
                            "seguro de saude", "zorgverzekering", "ubezpieczenie zdrowotne"]),
        (.registration, ["zulassungsbescheinigung", "fahrzeugschein", "fahrzeugbrief", "vehicle registration", "logbook v5c",
                         "certificat d'immatriculation", "carte grise", "permiso de circulacion", "carta di circolazione",
                         "documento unico automovel", "certificado de matricula", "kentekenbewijs", "kentekencard",
                         "dowod rejestracyjny"]),
        (.inspectionReport, ["hauptuntersuchung", "prufbericht", "untersuchungsbericht", "mot test", "mot certificate",
                             "vehicle inspection", "controle technique", "inspeccion tecnica", "revisione auto",
                             "inspecao periodica", "apk-keuring", "apk keuring", "przeglad techniczny", "badanie techniczne"]),
        (.livingWill, ["patientenverfugung", "living will", "advance directive", "directives anticipees", "testamento vital",
                       "instrucciones previas", "testamento biologico", "disposizioni anticipate", "diretivas antecipadas",
                       "wilsverklaring", "oswiadczenie pro futuro"]),
        (.powerOfAttorney, ["vorsorgevollmacht", "betreuungsverfugung", "generalvollmacht", "vollmacht", "power of attorney",
                            "lasting power", "procuration", "mandat de protection", "poder notarial", "poder preventivo",
                            "procura", "procuracao", "levenstestament", "volmacht", "pelnomocnictwo"]),
        (.vaccination, ["impfpass", "impfausweis", "impfung", "vaccination", "immunisation", "carnet de vaccination",
                        "cartilla de vacunacion", "libretto vaccinale", "certificato vaccinale", "boletim de vacinas",
                        "vaccinatiebewijs", "inentingsbewijs", "szczepien", "szczepienia"]),
        (.employment, ["arbeitsvertrag", "anstellungsvertrag", "dienstvertrag", "employment contract", "contract of employment",
                       "contrat de travail", "contrato de trabajo", "contratto di lavoro", "contrato de trabalho",
                       "arbeidsovereenkomst", "arbeidscontract", "umowa o prace"]),
        (.payslip, ["gehaltsabrechnung", "lohnabrechnung", "gehaltsnachweis", "entgeltabrechnung", "verdienstabrechnung",
                    "payslip", "pay slip", "salary statement", "bulletin de salaire", "bulletin de paie", "fiche de paie",
                    "nomina", "recibo de salario", "busta paga", "cedolino", "recibo de vencimento", "loonstrook",
                    "salarisstrook", "pasek wynagrodzenia", "odcinek placowy"]),
        (.reference, ["arbeitszeugnis", "zwischenzeugnis", "abschlusszeugnis", "zeugnis", "reference letter",
                      "letter of reference", "certificat de travail", "certificado de empresa", "carta de recomendacion",
                      "certificato di lavoro", "lettera di referenze", "declaracao de trabalho", "werkgeversverklaring",
                      "getuigschrift", "swiadectwo pracy"]),
        (.policy, ["versicherungsschein", "versicherungspolice", "versicherungsnummer", "versicherungsnehmer", "insurance policy",
                   "policy number", "policyholder", "police d'assurance", "assure", "poliza", "tomador del seguro", "polizza",
                   "contraente", "apolice", "tomador do seguro", "verzekeringspolis", "polisnummer", "polisa", "ubezpieczajacy"]),
        (.warrantyCard, ["garantieschein", "garantiekarte", "herstellergarantie", "warranty card", "warranty certificate",
                         "certificat de garantie", "tarjeta de garantia", "certificado de garantia", "certificato di garanzia",
                         "garantiebewijs", "karta gwarancyjna"]),
        (.receipt, ["kassenbon", "kaufbeleg", "rechnung", "quittung", "receipt", "invoice", "ticket de caisse", "facture",
                    "recibo", "factura", "ticket de compra", "scontrino", "fattura", "fatura", "talao", "kassabon", "factuur",
                    "paragon", "faktura", "rachunek"])
    ]

    /// Fertig übersetzte Suchmuster je Art (Wortgrenzen, damit „dni“ nicht in „dnia“ passt).
    private static let patterns: [(DocKind, [(String, NSRegularExpression)])] = keywords.map { entry in
        let compiled: [(String, NSRegularExpression)] = entry.1.compactMap { word in
            guard let regex = try? NSRegularExpression(pattern: TextFold.wordPattern(word)) else { return nil }
            return (word, regex)
        }
        return (entry.0, compiled)
    }

    /// Vorschlag für Art und Mappe. Ohne Treffer: Art „Sonstiges“, Mappe Wohnen, Sicherheit „bitte prüfen“.
    static func suggest(text: String) -> Suggestion {
        let folded = TextFold.fold(text)
        let range = NSRange(folded.startIndex..., in: folded)
        var best: (kind: DocKind, score: Int, words: [String])?
        for (kind, list) in patterns {
            var score = 0
            var words: [String] = []
            for (word, regex) in list {
                let n = regex.numberOfMatches(in: folded, range: range)
                if n > 0 {
                    // Lange, eindeutige Wörter zählen doppelt; Wiederholungen zählen nur begrenzt.
                    score += (word.count >= 9 ? 2 : 1) * min(n, 3)
                    words.append(word)
                }
            }
            if score > (best?.score ?? 0) { best = (kind, score, words) }
        }
        guard let best, let folder = best.kind.folder else {
            return Suggestion(kind: .other, folder: .home, certainty: .likely, matched: [])
        }
        return Suggestion(kind: best.kind, folder: folder, certainty: best.score >= 2 ? .sure : .likely, matched: best.words)
    }

    /// Titel-Vorschlag: erste sinnvolle Zeile mit einem Aussteller-Wort, sonst die Art.
    static func title(for text: String, kind: DocKind) -> String {
        kind == .other ? (firstLine(of: text) ?? kind.title) : kind.title
    }

    /// Wörter, an denen man einen Aussteller erkennt (Firmenform, Behörde, Versicherer, Bank) – 8 Sprachen.
    static let issuerWords = ["ag", "gmbh", "se", "kg", "ug", "versicherung", "versicherungen", "bank", "sparkasse", "krankenkasse",
                              "stadt", "amt", "ltd", "inc", "plc", "insurance", "assurance", "assurances", "sa", "sas", "seguros",
                              "spa", "srl", "assicurazioni", "lda", "bv", "nv", "verzekeringen", "sp. z o.o.", "ubezpieczenia"]

    private static let issuerRegex: NSRegularExpression? = {
        let alternation = issuerWords.map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|")
        return try? NSRegularExpression(pattern: "(?<![\\p{L}\\p{N}])(?:" + alternation + ")(?![\\p{L}\\p{N}])")
    }()

    /// Aussteller: erste kurze Zeile mit einem Aussteller-Wort („Nordstern Versicherung AG“).
    static func issuer(in text: String) -> String? {
        guard let regex = issuerRegex else { return nil }
        for raw in text.components(separatedBy: .newlines).prefix(40) {
            // Ein Firmenzeichen vor dem Namen liest die Texterkennung oft als Pfeil oder Punkt: weglassen.
            let line = String(raw.drop { !$0.isLetter && !$0.isNumber }).trimmingCharacters(in: .whitespacesAndNewlines)
            guard (3...42).contains(line.count) else { continue }
            let folded = TextFold.fold(line)
            if regex.firstMatch(in: folded, range: NSRange(location: 0, length: (folded as NSString).length)) != nil {
                return line
            }
        }
        return nil
    }

    /// Bausteine für den Titel (zum Antippen auf dem Laufzettel): Art, Aussteller, erstes Datum im Text.
    static func titleParts(text: String, kind: DocKind) -> [String] {
        var parts: [String] = []
        if kind != .other { parts.append(kind.title) }
        if let issuer = issuer(in: text) { parts.append(issuer) }
        for line in text.components(separatedBy: .newlines) {
            if let first = DateScan.scan(TextFold.fold(line)).first(where: { $0.hasYear }) {
                parts.append(first.date.numeric)
                break
            }
        }
        if parts.isEmpty, let line = firstLine(of: text) { parts.append(line) }
        var seen = Set<String>()
        return parts.filter { seen.insert($0).inserted }
    }

    private static func firstLine(of text: String) -> String? {
        text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .first { $0.count >= 4 && $0.count <= 40 && $0.rangeOfCharacter(from: .letters) != nil }
    }
}
