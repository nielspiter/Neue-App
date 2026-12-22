import Foundation

extension LetterAnalysis {
    /// Setzt die Erklärung des Beispielbriefs in die Sprache der App (so, wie es die Auswertung auch täte).
    /// Brief, Zitate, Fachwörter und Antwort bleiben deutsch.
    mutating func useAppLanguage() {
        let amount = Letters.money(Amount(label: "", value: 412, currency: "EUR"))
        subject = T("demo.subject")
        inOneSentenceRaw = T("demo.sentence", amount)
        ifIgnoredRaw = T("demo.ignored")
        summary = T("demo.summary", amount)
        keyPoints = [T("demo.point.1"), T("demo.point.2"), T("demo.point.3")]
        deadline.description = T("demo.pay", amount)
        deadline.action = T("demo.pay", amount)
        if otherDeadlinesRaw?.isEmpty == false { otherDeadlinesRaw?[0].description = T("demo.objection") }
        if amounts.count == 2 {
            amounts[0].label = T("demo.amount.1")
            amounts[1].label = T("demo.amount.2")
        }
        if references.count == 3 {
            references[0].label = T("demo.ref.1")
            references[2].label = T("demo.ref.3")
        }
        steps = [
            Step(title: T("demo.step.1"), detail: T("demo.step.1.d")),
            Step(title: T("demo.step.2"), detail: T("demo.step.2.d")),
            Step(title: T("demo.step.3"), detail: T("demo.step.3.d"))
        ]
        let meanings = [T("demo.term.1"), T("demo.term.2"), T("demo.term.3")]
        terms = zip(terms, meanings).map { Term(term: $0.term, meaning: $1) }
        help.reason = T("demo.help")
    }
}
