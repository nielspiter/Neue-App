import UIKit

/// Beispiel-Akte für Bildschirmfotos in der CI (`-seedDemo YES`). Die Seiten sind erfundene Musterpapiere;
/// Fristen entstehen wie im echten Ablauf aus dem Text (DeadlineFinder), damit die Fotos den echten Weg zeigen.
enum DemoData {
    @MainActor
    static func seed(into store: DocStore, now: Date = .now) {
        guard store.docs.isEmpty else { return }
        let cal = Calendar.current
        func date(months: Int, day: Int = 0) -> Date {
            let m = cal.date(byAdding: .month, value: months, to: now) ?? now
            return cal.date(byAdding: .day, value: day, to: m) ?? m
        }
        func d(_ date: Date) -> String {
            let c = cal.dateComponents([.day, .month, .year], from: date)
            return String(format: "%02d.%02d.%04d", c.day ?? 1, c.month ?? 1, c.year ?? 2027)
        }
        func my(_ date: Date) -> String {
            let c = cal.dateComponents([.month, .year], from: date)
            return String(format: "%02d/%02d", c.month ?? 1, (c.year ?? 2027) % 100)
        }

        store.setHousehold("Berger")
        store.addPerson("Jana")
        store.addPerson("Tobias")
        store.addPerson("Lea")
        let jana = store.people.first { $0.name == "Jana" }?.id
        let tobias = store.people.first { $0.name == "Tobias" }?.id

        typealias Sample = (style: DemoPaper.Style, title: String, person: UUID?, lines: [String])
        let samples: [Sample] = [
            (.idCard, "", jana, ["BUNDESREPUBLIK DEUTSCHLAND", "PERSONALAUSWEIS", "Berger, Jana", "Gültig bis " + d(date(months: 27))]),
            (.passport, "", tobias, ["REISEPASS", "Berger, Tobias", "Date of expiry " + d(date(months: 11, day: 3))]),
            (.registration, "TÜV VW Golf", nil, ["Zulassungsbescheinigung Teil I", "VW Golf · M-TB 2048",
                                                 "Nächste HU " + my(date(months: 2))]),
            (.insurance, "", nil, ["Nordstern Versicherung AG", "Hausratversicherung · Versicherungsschein Nr. HR-4471-208",
                                   "Versicherungsnehmer Tobias und Jana Berger, Lindenstraße 12",
                                   "Der Vertrag verlängert sich um ein Jahr, wenn er nicht spätestens drei Monate vor Ablauf (" +
                                   String(d(date(months: 9, day: 14)).prefix(6)) + ") gekündigt wird."]),
            (.receipt, "Garantie Waschmaschine", nil, ["Elektro Lindner GmbH", "Kaufbeleg Waschmaschine Kalmo W7",
                                                       "Garantie 24 Monate ab " + d(date(months: -21, day: 4))]),
            (.lease, "", nil, ["Wohnraummietvertrag", "Vermieter: Hausverwaltung Sommer", "Mieter: Jana und Tobias Berger"]),
            (.handover, "", nil, ["Übergabeprotokoll", "Lindenstraße 12 · Mieter Jana und Tobias Berger"]),
            (.will, "", jana, ["Patientenverfügung", "Jana Berger, geboren 1986"]),
            (.payslip, "", tobias, ["Gehaltsabrechnung November", "Muster Logistik GmbH", "Tobias Berger"])
        ]
        for sample in samples {
            let pdf = DemoPaper.pdf(sample.style, sample.lines)
            var draft = FilingDraft.make(pageTexts: [sample.lines.joined(separator: "\n")], pdf: pdf, pageCount: 1, now: now)
            if !sample.title.isEmpty { draft.title = sample.title }
            let doc = Doc(title: draft.title, kind: draft.kind, folder: draft.folder, personID: sample.person,
                          created: cal.date(byAdding: .day, value: -store.docs.count * 3, to: now) ?? now,
                          pageCount: 1, pageTexts: draft.pageTexts, deadline: draft.deadline)
            _ = try? store.add(doc, pdf: pdf)
        }
        // Eine schon abgehakte Frist, damit „Erledigt“ auf den Fotos zu sehen ist.
        let oldLines = ["Kfz-Versicherung · Kündigungsbestätigung", "Vertrag endet zum " + d(date(months: 1))]
        var done = Deadline(kind: .cancelBy, date: date(months: 0, day: 12), quote: oldLines[1], page: 1, line: 2, certainty: .sure)
        done.doneAt = date(months: 0, day: -2)
        _ = try? store.add(Doc(title: "Kfz-Versicherung (alt)", kind: .carInsurance, folder: .car, personID: tobias,
                               created: cal.date(byAdding: .day, value: -40, to: now) ?? now, pageCount: 1,
                               pageTexts: [oldLines.joined(separator: "\n")], deadline: done), pdf: DemoPaper.pdf(.letter, oldLines))
        // Nur für das Foto „abgelaufen“: eine Frist, deren Tag vorbei ist und die niemand abgehakt hat.
        if UserDefaults.standard.bool(forKey: "shotOverdue") {
            let lines = ["Kündigungsbestätigung Stromvertrag", "Vertrag endet zum " + d(date(months: 0, day: -4))]
            let past = Deadline(kind: .contractEnd, date: date(months: 0, day: -4), quote: lines[1], page: 1, line: 2, certainty: .sure)
            _ = try? store.add(Doc(title: "Stromvertrag", kind: .utility, folder: .home, created: date(months: -2), pageCount: 1,
                                   pageTexts: [lines.joined(separator: "\n")], deadline: past), pdf: DemoPaper.pdf(.letter, lines))
        }
        store.setContacts(["Hausarzt Dr. Kraus · 089 123 456", "Nachbarin Frau Öztürk · 0170 555 0101"])
    }
}
