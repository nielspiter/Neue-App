#if DEBUG
import UIKit

/// Beispiel-Akte für Bildschirmfotos in der CI (`-seedDemo YES`), nur im Testbau. Die Seiten sind erfundene Musterpapiere; Fristen
/// entstehen wie im echten Ablauf aus der Zeile auf dem Papier (DeadlineFinder). Heute ist der Tag des Geräts (`AppClock.demo`).
enum DemoData {
    struct Sample {
        let paper: DemoPaper.Kind
        let kind: DocKind
        /// Schlüssel in `DemoWords`; ohne ihn heißt das Papier wie seine Art.
        var titleKey: String? = nil
        /// Name dahinter und Person des Papiers.
        var person: String? = nil
        /// Person, die auf dem Papier steht, ohne im Titel genannt zu sein.
        var owner: String? = nil
        /// So viele Tage vor heute abgelegt.
        let age: Int
        var noDeadline = false

        var title: String { titleKey.map(DemoWords.text) ?? [kind.title, person].compactMap { $0 }.joined(separator: " ") }
    }

    /// Zehn Papiere: drei Mappen vollständig (Ausweise, Wohnen, Garantien), vier mit Lücken; fünf Fristen.
    static let samples: [Sample] = [
        Sample(paper: .idCard, kind: .idCard, person: "Jana", age: 60),
        Sample(paper: .passport, kind: .passport, person: "Tobias", age: 58),
        Sample(paper: .lease, kind: .lease, age: 40, noDeadline: true),
        Sample(paper: .handover, kind: .handover, age: 40),
        Sample(paper: .contents, kind: .contents, age: 21),
        Sample(paper: .registration, kind: .registration, titleKey: "title.car", owner: "Tobias", age: 18),
        Sample(paper: .carInsurance, kind: .carInsurance, owner: "Tobias", age: 18),
        Sample(paper: .livingWill, kind: .livingWill, owner: "Jana", age: 11),
        Sample(paper: .payslip, kind: .payslip, owner: "Tobias", age: 6),
        Sample(paper: .receipt, kind: .receipt, titleKey: "title.washer", age: 2)
    ]

    /// Frist aus der Zeile auf dem Papier, mit derselben Erkennung wie bei echten Papieren.
    static func deadline(for paper: DemoPaper.Kind, now: Date = AppClock.demo) -> Deadline? {
        guard let quote = DemoPaper.quote(paper) else { return nil }
        return DeadlineFinder.find(pages: [quote], now: now)?.deadline
    }

    @MainActor
    static func seed(into store: DocStore, now: Date = AppClock.demo, isOverdue: Bool = UserDefaults.standard.bool(forKey: "shotOverdue"),
                     isSeveral: Bool = UserDefaults.standard.bool(forKey: "shotOverdueMore")) {
        let calendar = Calendar.current
        func ago(_ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: now) ?? now }

        store.setHousehold("Berger")
        ["Jana", "Tobias", "Lea"].forEach { store.addPerson($0) }
        for sample in samples {
            guard let folder = sample.kind.folder else { continue }
            let name = sample.person ?? sample.owner
            let person = store.people.first { $0.name == name }?.id
            var doc = Doc(title: sample.title, kind: sample.kind, folder: folder, personID: person, created: ago(sample.age),
                          pageCount: 1, pageTexts: [DemoPaper.text(sample.paper)], deadline: deadline(for: sample.paper, now: now))
            if sample.noDeadline { doc.noDeadline = true }
            _ = try? store.add(doc, pdf: DemoPaper.pdf(sample.paper))
        }
        // Nur für das Foto „abgelaufen“: eine Frist, deren Tag vorbei ist und die niemand abgehakt hat.
        if isOverdue {
            let past = Deadline(kind: .contractEnd, date: ago(4), certainty: .manual)
            _ = try? store.add(Doc(title: DemoWords.text("title.power"), kind: .utility, folder: .home, created: ago(70), pageCount: 1,
                                   pageTexts: [DemoPaper.text(.electricity)], deadline: past), pdf: DemoPaper.pdf(.electricity))
        }
        // `-shotOverdueMore YES`: dazu eine zweite abgelaufene Frist.
        if isOverdue, isSeveral {
            let past = Deadline(kind: .cancelBy, date: ago(9), certainty: .manual)
            _ = try? store.add(Doc(title: DocKind.liability.title, kind: .liability, folder: .insurance, created: ago(80), pageCount: 1,
                                   pageTexts: [DemoPaper.text(.liability)], deadline: past), pdf: DemoPaper.pdf(.liability))
        }
        store.setContacts([DemoWords.text("contact.doctor"), DemoWords.text("contact.neighbour")])
    }
}
#endif
