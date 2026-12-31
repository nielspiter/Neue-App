import SwiftUI
import PhotoCore

/// Rechnung oder Angebot schreiben: ein ruhiges Formular aus Zeilen, in derselben Reihenfolge wie im PDF. Jede Zeile ist
/// antippbar. Ohne `actions` ist es nur zum Ansehen (ausgestellte, gesperrte Rechnung).
struct DocumentForm: View {
    struct Actions {
        var company: () -> Void
        var customer: () -> Void
        var details: () -> Void
        var item: (LineItem) -> Void
        var acceptItem: (UUID) -> Void
        var acceptAll: () -> Void
        var deleteItem: (UUID) -> Void
        var newItem: () -> Void
        var articles: () -> Void
        var photo: () -> Void
        var measure: () -> Void
        var note: () -> Void
    }

    let doc: BillingDocument
    let company: Company
    var actions: Actions?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            titleRow
            if company.party.name.isEmpty, let actions { companyRow(actions) }
            // Kunde und Angaben höchstens bis hier: Darüber passt ein langes Wort („Zahnarztpraxis“, „Leistungsdatum“) auf kleinen
            // iPhones nicht in die Zeile und bräche mitten im Wort um.
            Group {
                customerRow
                DocumentFacts(doc: doc, onEdit: actions?.details)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            items
            DocumentTotals(doc: doc, isSmallBusiness: company.isSmallBusiness).padding(.top, 14)
            discountRow
            noteRow
        }
    }

    private var titleRow: some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(DocumentPDF.title(doc)).font(.appSize(30, .semibold, relativeTo: .title)).foregroundStyle(Palette.ink)
        } trailing: {
            Text(doc.number).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
        }
        .padding(.bottom, 4)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// Fehlt der eigene Name, steht das zuerst da: ohne ihn ist keine Rechnung gültig.
    private func companyRow(_ actions: Actions) -> some View {
        FormRow(action: actions.company, hint: T("more.letterhead.edit")) {
            Text(T("paper.company.add")).font(.app(.body, .medium)).foregroundStyle(Palette.alert)
        }
    }

    private var customerRow: some View {
        let lines = DocumentPDF.lines(doc.customer).components(separatedBy: "\n").filter { !$0.isEmpty }
        return FormRow(action: actions?.customer, hint: T("editor.customer.edit"), minHeight: 52, showsDivider: false) {
            if let name = lines.first {
                VStack(alignment: .leading, spacing: 1) {
                    Text(name).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                    if lines.count > 1 {
                        Text(lines.dropFirst().joined(separator: ", ")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                    }
                }
            } else {
                Text(actions == nil ? T("doc.noCustomer") : T("editor.customer.choose")).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
            }
        }
    }

    // MARK: Positionen

    private var items: some View {
        VStack(alignment: .leading, spacing: 0) {
            GroupTitle(title: T("editor.items"))
            ForEach(doc.items) { item in
                itemRow(item).transition(.opacity)
            }
            if let actions {
                if doc.items.contains(where: \.isSuggestion) { suggestionFooter(actions) }
                addRow(actions)
            } else {
                Hairline().padding(.top, 6)
            }
        }
    }

    private func suggestionFooter(_ actions: Actions) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("item.suggestion.footer")).font(.app(.footnote)).foregroundStyle(Palette.muted)
            if doc.items.filter(\.isSuggestion).count > 1 {
                Button(T("item.acceptAll"), action: actions.acceptAll).buttonStyle(OutlinePillStyle())
            }
        }
        .padding(.vertical, 12)
    }

    @ViewBuilder
    private func itemRow(_ item: LineItem) -> some View {
        let row = LineItemRow(item: item, isSmallBusiness: company.isSmallBusiness, isCalm: true)
            .padding(.vertical, 7)
            .frame(minHeight: 52, alignment: .leading)
            .contentShape(Rectangle())
        VStack(alignment: .leading, spacing: 0) {
            if let actions {
                Button { actions.item(item) } label: { row }
                    .buttonStyle(.plain)
                    .contextMenu {
                        if item.isSuggestion {
                            Button(T("item.accept"), systemImage: "checkmark") { actions.acceptItem(item.id) }
                        }
                        Button(T("editor.delete"), systemImage: "trash", role: .destructive) { actions.deleteItem(item.id) }
                    }
                    .accessibilityAction(named: T("editor.delete")) { actions.deleteItem(item.id) }
                if item.isSuggestion {
                    Button(T("item.accept")) { actions.acceptItem(item.id) }
                        .buttonStyle(OutlinePillStyle())
                        .padding(.bottom, 12)
                        .accessibilityHint(item.title)
                }
            } else {
                row
            }
        }
        .background { if item.isSuggestion { Palette.soft.padding(.horizontal, -20) } }
    }

    /// Eine Zeile, vier Wege: gemessen, aus einem Foto, aus den eigenen Artikeln oder selbst geschrieben.
    private func addRow(_ actions: Actions) -> some View {
        Menu {
            Button(T("measure.title"), systemImage: "ruler", action: actions.measure)
            Button(T("item.photoSuggest"), systemImage: "camera", action: actions.photo)
            Button(T("articles.title"), systemImage: "list.bullet", action: actions.articles)
            Button(T("item.own"), systemImage: "square.and.pencil", action: actions.newItem)
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Image(systemName: "plus").font(.app(.body, .medium)).foregroundStyle(Palette.ink).accessibilityHidden(true)
                    Text(T("item.addLong")).font(.app(.body, .medium)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 8)
                .frame(minHeight: 48)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .accessibilityHint(T("item.add.sub"))
    }

    // MARK: Rabatt und Notiz

    @ViewBuilder
    private var discountRow: some View {
        if let actions {
            FormRow(action: actions.details, hint: T("editor.details")) {
                DetailLine(title: T("editor.discount"), detail: doc.discountBasisPoints == 0 ? "" : T("tax.percent", "\(doc.discountBasisPoints / 100)"))
            }
            .padding(.top, 14)
        }
    }

    @ViewBuilder
    private var noteRow: some View {
        let texts = ([DocumentPDF.stornoText(doc) ?? "", doc.note] + doc.addedTexts(money: DocumentPDF.euro, date: DocumentPDF.date)).filter { !$0.isEmpty }.joined(separator: "\n")
        if actions != nil || !texts.isEmpty {
            FormRow(action: actions?.note, hint: T("editor.note")) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(texts.isEmpty ? T("paper.note.add") : T("editor.note")).font(.app(.body)).foregroundStyle(Palette.ink)
                    if !texts.isEmpty {
                        // Beim Schreiben reicht der Anfang; ganz steht die Notiz einen Tipp tiefer und im PDF.
                        Text(texts).font(.app(.subheadline)).foregroundStyle(Palette.muted).lineLimit(actions == nil ? nil : 2)
                    }
                }
            }
        }
    }
}

/// Zeile eines Formulars, meist mit Linie darunter; mit Aktion antippbar und mit Pfeil.
struct FormRow<Content: View>: View {
    var action: (() -> Void)?
    var hint = ""
    var minHeight: CGFloat = 63
    var showsDivider = true
    @ViewBuilder let content: () -> Content

    var body: some View {
        if let action {
            Button(action: action) { row(hasArrow: true) }
                .buttonStyle(.plain)
                .accessibilityHint(hint)
        } else {
            row(hasArrow: false).accessibilityElement(children: .combine)
        }
    }

    private func row(hasArrow: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                content().frame(maxWidth: .infinity, alignment: .leading)
                if hasArrow { RowArrow() }
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, showsDivider ? 11 : 6)
            .frame(minHeight: minHeight)
            if showsDivider { Hairline() }
        }
        .contentShape(Rectangle())
    }
}

/// Bezeichnung links, leiser Wert rechts.
struct DetailLine: View {
    let title: String
    var detail = ""

    var body: some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title).font(.app(.body)).foregroundStyle(Palette.ink)
        } trailing: {
            if !detail.isEmpty { Text(detail).font(.app(.body)).monospacedDigit().foregroundStyle(Palette.muted) }
        }
    }
}

/// Die Frist als liegendes Maßband: Belegdatum und Zahlungsziel stehen beschriftet genau an seinen Enden, dazwischen ein Strich je Tag.
/// Der Leistungstag liegt nicht auf dieser Strecke und hat seine eigene Zeile. Ohne Frist und bei sehr großer Schrift steht jede Angabe
/// in ihrer Zeile. Dann Bestellnummer, USt-IdNr. des Kunden und Bezug einer Stornorechnung.
private struct DocumentFacts: View {
    let doc: BillingDocument
    let onEdit: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private struct Fact: Identifiable {
        var id: String { title }
        let title: String
        let value: String
    }

    var body: some View {
        FormRow(action: onEdit, hint: T("editor.details")) {
            VStack(alignment: .leading, spacing: 10) {
                if let days = termDays, let end, !typeSize.isAccessibilitySize {
                    term(days, to: end)
                    if let service { line(service) }
                } else {
                    line(start)
                    if let service { line(service) }
                    if let end { line(end) }
                }
                ForEach(references) { line($0) }
            }
        }
    }

    /// Länge der Frist in Tagen, wenn es eine gibt.
    private var termDays: Int? {
        guard doc.cancelsNumber == nil, let due = doc.dueDate else { return nil }
        let days = doc.issueDate.days(to: due)
        return days > 0 ? days : nil
    }

    private func term(_ days: Int, to end: Fact) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .bottom, spacing: 0) {
                column(start, .leading)
                Spacer(minLength: 8)
                Text(TermRuler.text(days)).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted).fixedSize()
                Spacer(minLength: 8)
                column(end, .trailing).multilineTextAlignment(.trailing)
            }
            if let due = doc.dueDate { TermRuler(start: doc.issueDate, end: due) }
        }
        .accessibilityElement(children: .combine)
    }

    private static func text(_ date: Date) -> String {
        date.formatted(.inApp.day().month(.defaultDigits).year().locale(LanguageSettings.shared.locale)).unbroken
    }

    private func column(_ fact: Fact, _ alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 1) {
            Text(fact.title).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            Text(fact.value).font(.app(.subheadline, .medium)).monospacedDigit().foregroundStyle(Palette.ink)
        }
    }

    private func line(_ fact: Fact) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(fact.title).foregroundStyle(Palette.muted)
        } trailing: {
            Text(fact.value).font(.app(.subheadline, .medium)).monospacedDigit().foregroundStyle(Palette.ink)
        }
        .font(.app(.subheadline))
        .accessibilityElement(children: .combine)
    }

    private var start: Fact { Fact(title: T("pdf.date"), value: Self.text(doc.issueDate)) }

    private var service: Fact? {
        guard doc.kind.isInvoice else { return nil }
        if doc.isServicePending { return Fact(title: T("pdf.service"), value: T("pdf.servicePending")) }
        return doc.serviceText(Self.text).map { Fact(title: doc.servicePeriod == nil ? T("pdf.serviceDate") : T("pdf.servicePeriod"), value: $0) }
    }

    private var end: Fact? {
        guard doc.cancelsNumber == nil, let due = doc.dueDate else { return nil }
        return Fact(title: doc.kind.isInvoice ? T("pdf.due") : T("pdf.validUntil"), value: Self.text(due))
    }

    private var references: [Fact] {
        var facts: [Fact] = []
        if let original = doc.cancelsNumber { facts.append(Fact(title: T("pdf.cancels"), value: original)) }
        if let skonto = doc.activeSkonto {
            facts.append(Fact(title: T("editor.skonto"), value: T("editor.skonto.short", skonto.percentText, skonto.days).unbroken))
        }
        if !doc.buyerReference.isEmpty { facts.append(Fact(title: T("pdf.reference"), value: doc.buyerReference)) }
        if !doc.customer.vatID.isEmpty { facts.append(Fact(title: T("pdf.buyerVatID"), value: FieldFormat.compact(doc.customer.vatID))) }
        return facts
    }
}

/// Netto, Steuer und Abzüge direkt unter den Positionen; der Endbetrag steht groß im Fuß der Seite.
private struct DocumentTotals: View {
    let doc: BillingDocument
    let isSmallBusiness: Bool

    var body: some View {
        let sums = DocumentSums(doc) { $0.euroInText }
        VStack(alignment: .leading, spacing: 7) {
            ForEach(Array(sums.head.enumerated()), id: \.offset) { _, row in sumRow(row) }
            // Mit Positionen steht der Grund schon in der Steuerzeile darüber.
            if isSmallBusiness, !doc.totals.breakdown.contains(where: { $0.rate.category == .exempt }) {
                Text(T("sum.smallBusiness")).font(.app(.footnote)).foregroundStyle(Palette.muted)
            }
            if !sums.deductions.isEmpty {
                Text(T("sum.deductions")).font(.app(.subheadline, .semibold)).foregroundStyle(Palette.ink).padding(.top, 10)
                ForEach(sums.deductions, id: \.self) { deduction in deductionRow(deduction) }
                Hairline().padding(.vertical, 3)
            }
            ForEach(Array(sums.rest.enumerated()), id: \.offset) { _, row in sumRow(row) }
        }
    }

    private func sumRow(_ row: DocumentSums.Row) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(row.title)
        } trailing: {
            Text(row.cents.euro).monospacedDigit().foregroundStyle(Palette.ink)
        }
        .font(.app(.subheadline, row.strong ? .semibold : .regular))
        .foregroundStyle(row.strong ? Palette.ink : Palette.muted)
        .accessibilityElement(children: .combine)
    }

    private func deductionRow(_ deduction: Deduction) -> some View {
        let date = DocumentPDF.date(deduction.issueDate)
        return SideBySide(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("sum.deduction.title", deduction.number, date))
                Text(deduction.taxCents == 0
                     ? T("sum.deduction.net", deduction.netCents.euro)
                     : T("sum.deduction.parts", deduction.netCents.euro, deduction.taxCents.euro))
                    .font(.app(.footnote))
                    .foregroundStyle(Palette.muted)
            }
        } trailing: {
            Text((-deduction.grossCents).euro).monospacedDigit()
        }
        .font(.app(.subheadline))
        .foregroundStyle(Palette.ink)
        .accessibilityElement(children: .combine)
    }
}
