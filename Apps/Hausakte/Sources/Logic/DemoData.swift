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

        let samples: [(String, UUID?, [String])] = [
            ("", jana, ["BUNDESREPUBLIK DEUTSCHLAND", "PERSONALAUSWEIS", "Berger, Jana", "Gültig bis " + d(date(months: 27))]),
            ("", tobias, ["REISEPASS / PASSPORT", "Berger, Tobias", "Date of expiry " + d(date(months: 11, day: 3))]),
            ("TÜV VW Golf", nil, ["Zulassungsbescheinigung Teil I (Fahrzeugschein)", "VW Golf · M-TB 2048",
                                  "Nächste HU " + my(date(months: 2))]),
            ("", nil, ["Nordstern Versicherung AG", "Hausratversicherung · Versicherungsschein Nr. HR-4471-208",
                       "Versicherungsnehmer Tobias und Jana Berger, Lindenstraße 12",
                       "Der Vertrag verlängert sich um ein Jahr, wenn er nicht spätestens drei Monate vor Ablauf (" +
                       String(d(date(months: 9, day: 14)).prefix(6)) + ") gekündigt wird."]),
            ("Garantie Waschmaschine", nil, ["Elektro Lindner GmbH", "Kaufbeleg Waschmaschine Kalmo W7",
                                             "Garantie 24 Monate ab " + d(date(months: -21, day: 4))]),
            ("", nil, ["Wohnraummietvertrag", "Vermieter: Hausverwaltung Sommer", "Mieter: Jana und Tobias Berger"]),
            ("", jana, ["Patientenverfügung", "Jana Berger, geboren 1986"]),
            ("", tobias, ["Gehaltsabrechnung November", "Muster Logistik GmbH", "Tobias Berger"])
        ]
        for (title, person, lines) in samples {
            let pdf = page(lines)
            var draft = FilingDraft.make(pageTexts: [lines.joined(separator: "\n")], pdf: pdf, pageCount: 1, now: now)
            if !title.isEmpty { draft.title = title }
            let doc = Doc(title: draft.title, kind: draft.kind, folder: draft.folder, personID: person,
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
                               pageTexts: [oldLines.joined(separator: "\n")], deadline: done), pdf: page(oldLines))
        store.setContacts(["Hausarzt Dr. Kraus · 089 123 456", "Nachbarin Frau Öztürk · 0170 555 0101"])
    }

    /// Eine schlichte Musterseite mit den Zeilen als Text.
    static func page(_ lines: [String]) -> Data {
        UIGraphicsPDFRenderer(bounds: PDFMaker.a4).pdfData { ctx in
            ctx.beginPage()
            var y: CGFloat = 70
            for (i, line) in lines.enumerated() {
                let font = i == 0 ? UIFont.boldSystemFont(ofSize: 18) : UIFont.systemFont(ofSize: 13)
                let text = NSAttributedString(string: line, attributes: [.font: font])
                text.draw(in: CGRect(x: 60, y: y, width: PDFMaker.a4.width - 120, height: 80))
                y += i == 0 ? 40 : 28
            }
        }
    }
}
