import SwiftUI
import PhotoCore

/// Das Rechnungsblatt (Prüfbericht D2): sieht aus wie das spätere Papier und ist zugleich das Formular. Immer hell wie
/// Papier, auch in der dunklen Ansicht. Ohne `actions` ist es nur zum Ansehen (ausgestellte, gesperrte Rechnung).
struct PaperSheet: View {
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
    var stamp: PaperStamp.Kind?
    var stampFlip: Double = 0
    var actions: Actions?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            letterhead
            address.padding(.top, 28)
            titleBlock.padding(.top, 28)
            facts.padding(.top, 10)
            items.padding(.top, 20)
            totals.padding(.top, 18)
            note.padding(.top, 20)
            footer.padding(.top, 20)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 26)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperSurface()
    }

    private var hairline: some View { Rectangle().fill(Palette.line).frame(height: 1) }

    // MARK: Briefkopf

    private var letterhead: some View {
        let party = company.party
        let address = [party.street, [party.postcode, party.city].filter { !$0.isEmpty }.joined(separator: " ")]
            .filter { !$0.isEmpty }.joined(separator: " · ")
        let contact = [party.phone, party.email].filter { !$0.isEmpty }.joined(separator: " · ")
        return tappable(actions?.company, hint: T("more.letterhead.edit")) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(party.name.isEmpty ? T("paper.company.add") : party.name)
                        .font(.app(.title3, .bold))
                        .foregroundStyle(party.name.isEmpty ? Palette.alert : Palette.ink)
                    if !address.isEmpty { Text(address).font(.app(.caption)).foregroundStyle(Palette.muted) }
                    if !contact.isEmpty { Text(contact).font(.app(.caption)).foregroundStyle(Palette.muted) }
                }
                Spacer(minLength: 0)
                if let logo = ImageStore.load(company.logoFileName) {
                    Image(uiImage: logo).resizable().scaledToFit().frame(maxWidth: 88, maxHeight: 44, alignment: .topTrailing)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    // MARK: Kunde

    private var address: some View {
        let sender = [company.party.name, company.party.street, [company.party.postcode, company.party.city].filter { !$0.isEmpty }.joined(separator: " ")]
            .filter { !$0.isEmpty }.joined(separator: " · ")
        let lines = DocumentPDF.lines(doc.customer).components(separatedBy: "\n").filter { !$0.isEmpty }
        return tappable(actions?.customer, hint: T("editor.customer.edit")) {
            if let name = lines.first {
                VStack(alignment: .leading, spacing: 2) {
                    // Absenderzeile wie im Fenster des Umschlags.
                    if !company.party.name.isEmpty, !company.party.street.isEmpty {
                        Text(sender)
                            .font(.appFixed(9))
                            .underline(true, color: Palette.faint)
                            .foregroundStyle(Palette.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.bottom, 4)
                            .accessibilityHidden(true)
                    }
                    Text(name).font(.app(.body, .semibold)).foregroundStyle(Palette.ink)
                    ForEach(Array(lines.dropFirst().enumerated()), id: \.offset) { _, line in
                        Text(line).font(.app(.subheadline)).foregroundStyle(Palette.ink)
                    }
                }
            } else {
                placeholder(actions == nil ? T("doc.noCustomer") : T("editor.customer.choose"))
            }
        }
    }

    /// Leere Stelle auf dem Blatt: gestrichelter Rahmen wie ein Feld, das noch ausgefüllt wird.
    private func placeholder(_ text: String) -> some View {
        Text(text)
            .font(.app(.body, .semibold))
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous)
                .strokeBorder(Palette.faint, style: StrokeStyle(lineWidth: 1, dash: [5, 4])))
    }

    // MARK: Titel, Stempel und Angaben

    private var titleBlock: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 12) {
                titleText.fixedSize()
                Spacer(minLength: 0)
                stampView
            }
            VStack(alignment: .leading, spacing: 14) {
                titleText
                stampView
            }
        }
    }

    private var titleText: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(DocumentPDF.title(doc)).font(.app(.title2, .semibold)).foregroundStyle(Palette.ink)
            Text(doc.number).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var stampView: some View {
        if let stamp {
            PaperStamp(kind: stamp, flip: stampFlip)
                .padding(.trailing, 4)
                .transition(.scale(scale: 1.8).combined(with: .opacity))
        }
    }

    private var facts: some View {
        tappable(actions?.details, hint: T("editor.details")) {
            VStack(alignment: .leading, spacing: 5) {
                ForEach(Array(factList.enumerated()), id: \.offset) { _, fact in
                    SideBySide(alignment: .firstTextBaseline) {
                        Text(fact.0).foregroundStyle(Palette.muted)
                    } trailing: {
                        Text(fact.1).foregroundStyle(Palette.ink).monospacedDigit()
                    }
                    .font(.app(.subheadline))
                }
            }
        }
    }

    private var factList: [(String, String)] {
        func text(_ date: Date) -> String {
            date.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale))
        }
        var facts: [(String, String)] = [(T("pdf.date"), text(doc.issueDate))]
        if let original = doc.cancelsNumber { facts.append((T("pdf.cancels"), original)) }
        if doc.kind.isInvoice, let service = doc.serviceDate { facts.append((T("pdf.serviceDate"), text(service))) }
        if let due = doc.dueDate, doc.cancelsNumber == nil {
            facts.append((doc.kind.isInvoice ? T("pdf.due") : T("pdf.validUntil"), text(due)))
        }
        if !doc.buyerReference.isEmpty { facts.append((T("pdf.reference"), doc.buyerReference)) }
        if !doc.customer.vatID.isEmpty { facts.append((T("pdf.buyerVatID"), FieldFormat.compact(doc.customer.vatID))) }
        return facts
    }

    // MARK: Positionen

    private var items: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("pdf.col.item"))
                Spacer()
                Text(T("pdf.col.net"))
            }
            .font(.app(.caption))
            .foregroundStyle(Palette.muted)
            .padding(.bottom, 6)
            .accessibilityHidden(true)
            Rectangle().fill(Palette.ink).frame(height: 1)
            ForEach(doc.items) { item in
                itemRow(item)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            if let actions {
                if doc.items.contains(where: \.isSuggestion) {
                    Button(T("item.acceptAll"), action: actions.acceptAll)
                        .font(.app(.subheadline, .semibold))
                        .foregroundStyle(Palette.ok)
                        .frame(minHeight: 44)
                    Text(T("item.suggestion.footer"))
                        .font(.app(.footnote))
                        .foregroundStyle(Palette.muted)
                        .padding(.bottom, 8)
                }
                adding(actions)
            }
        }
        .buttonStyle(.plain)
    }

    private func adding(_ actions: Actions) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: actions.newItem) {
                placeholder("+ " + T("item.add"))
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("item.addLong"))
            .padding(.top, 14)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    sourceButton(T("paper.measure"), label: T("measure.title"), action: actions.measure)
                    Spacer(minLength: 14)
                    sourceButton(T("paper.fromPhoto"), label: T("item.photoSuggest"), action: actions.photo)
                    Spacer(minLength: 14)
                    sourceButton(T("paper.fromArticles"), label: T("articles.title"), action: actions.articles)
                }
                VStack(alignment: .leading, spacing: 0) {
                    sourceButton(T("paper.measure"), label: T("measure.title"), action: actions.measure)
                    sourceButton(T("paper.fromPhoto"), label: T("item.photoSuggest"), action: actions.photo)
                    sourceButton(T("paper.fromArticles"), label: T("articles.title"), action: actions.articles)
                }
            }
            .font(.app(.subheadline, .semibold))
            .foregroundStyle(Palette.ok)
            .padding(.top, 4)
        }
    }

    /// Woher die Position kommt: gemessen, aus einem Foto oder aus den eigenen Artikeln.
    private func sourceButton(_ title: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).lineLimit(1).frame(minHeight: 44).contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }

    @ViewBuilder
    private func itemRow(_ item: LineItem) -> some View {
        let row = VStack(spacing: 0) {
            LineItemRow(item: item, isSmallBusiness: company.isSmallBusiness).padding(.vertical, 12)
            hairline
        }
        .contentShape(Rectangle())
        if let actions {
            Button { actions.item(item) } label: { row }
                .contextMenu {
                    if item.isSuggestion {
                        Button(T("item.accept"), systemImage: "checkmark") { actions.acceptItem(item.id) }
                    }
                    Button(T("editor.delete"), systemImage: "trash", role: .destructive) { actions.deleteItem(item.id) }
                }
                .accessibilityAction(named: T("editor.delete")) { actions.deleteItem(item.id) }
        } else {
            row
        }
    }

    // MARK: Summen

    private var totals: some View {
        let sums = DocumentSums(doc)
        return VStack(alignment: .leading, spacing: 7) {
            ForEach(Array(sums.head.enumerated()), id: \.offset) { _, row in sumRow(row) }
            if company.isSmallBusiness {
                Text(T("sum.smallBusiness")).font(.app(.footnote)).foregroundStyle(Palette.muted)
            }
            if !sums.deductions.isEmpty {
                Text(T("sum.deductions")).font(.app(.subheadline, .semibold)).foregroundStyle(Palette.ink).padding(.top, 10)
                ForEach(sums.deductions, id: \.self) { deduction in deductionRow(deduction) }
                hairline.padding(.vertical, 3)
            }
            ForEach(Array(sums.rest.enumerated()), id: \.offset) { _, row in sumRow(row) }
            VStack(spacing: 6) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        totalTitle(sums.total)
                        Spacer(minLength: 0)
                        totalAmount(sums.total).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        totalTitle(sums.total)
                        totalAmount(sums.total)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                RulerLine()
            }
            .padding(.top, 8)
            .accessibilityElement(children: .combine)
        }
    }

    private func totalTitle(_ row: DocumentSums.Row) -> some View {
        Text(row.title).font(.app(.headline)).foregroundStyle(Palette.ink)
    }

    private func totalAmount(_ row: DocumentSums.Row) -> some View {
        Text(row.cents.euro).font(.app(.title, .semibold)).monospacedDigit().foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
    }

    private func sumRow(_ row: DocumentSums.Row) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(row.title)
        } trailing: {
            Text(row.cents.euro).monospacedDigit()
        }
        .font(.app(.subheadline, row.strong ? .semibold : .regular))
        .foregroundStyle(row.strong ? Palette.ink : Palette.muted)
        .accessibilityElement(children: .combine)
    }

    private func deductionRow(_ deduction: Deduction) -> some View {
        let date = XRechnungCII.germanDate(deduction.issueDate)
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

    // MARK: Notiz und Fuß

    @ViewBuilder
    private var note: some View {
        let texts = ([DocumentPDF.stornoText(doc) ?? "", doc.note] + doc.homeownerHintTexts).filter { !$0.isEmpty }.joined(separator: "\n")
        if actions != nil || !texts.isEmpty {
            tappable(actions?.note, hint: T("editor.note")) {
                if texts.isEmpty {
                    Text(T("paper.note.add"))
                        .font(.app(.subheadline, .semibold))
                        .foregroundStyle(Palette.ok)
                        .frame(minHeight: 44)
                } else {
                    Text(texts).font(.app(.subheadline)).foregroundStyle(Palette.ink)
                }
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        let party = company.party
        let parts = [
            party.taxNumber.isEmpty ? "" : T("pdf.taxNumber") + " " + party.taxNumber,
            party.vatID.isEmpty ? "" : T("pdf.vatID") + " " + FieldFormat.compact(party.vatID),
            company.iban.isEmpty ? "" : "IBAN " + company.iban
        ].filter { !$0.isEmpty }
        if !parts.isEmpty {
            VStack(alignment: .leading, spacing: 2) {
                hairline.padding(.bottom, 8)
                ForEach(parts, id: \.self) { Text($0) }
            }
            .font(.app(.caption))
            .foregroundStyle(Palette.muted)
        }
    }

    /// Antippbare Stelle auf dem Blatt; ohne Aktion bleibt sie reiner Text.
    @ViewBuilder
    private func tappable<Content: View>(_ action: (() -> Void)?, hint: String, @ViewBuilder content: () -> Content) -> some View {
        let label = content().frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
        if let action {
            Button(action: action) { label }
                .buttonStyle(PaperFieldStyle())
                .accessibilityHint(hint)
        } else {
            label
        }
    }
}

/// Beim Antippen wird die Stelle auf dem Blatt kurz hellgrün hinterlegt, statt wie ein Knopf auszusehen.
private struct PaperFieldStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(configuration.isPressed ? Palette.limeSoft : Color.clear)
                    .padding(-6)
            }
    }
}
