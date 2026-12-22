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
            hairline.padding(.vertical, 16)
            address
            titleBlock.padding(.top, 24)
            facts.padding(.top, 10)
            items.padding(.top, 20)
            totals.padding(.top, 18)
            note.padding(.top, 20)
            footer.padding(.top, 20)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        .environment(\.colorScheme, .light)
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
                        .font(.headline)
                        .foregroundStyle(party.name.isEmpty ? Palette.alert : Palette.ink)
                    if !address.isEmpty { Text(address).font(.caption).foregroundStyle(Palette.muted) }
                    if !contact.isEmpty { Text(contact).font(.caption).foregroundStyle(Palette.muted) }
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
        let lines = DocumentPDF.lines(doc.customer).components(separatedBy: "\n").filter { !$0.isEmpty }
        return tappable(actions?.customer, hint: T("editor.customer.edit")) {
            if let name = lines.first {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                    ForEach(Array(lines.dropFirst().enumerated()), id: \.offset) { _, line in
                        Text(line).font(.subheadline).foregroundStyle(Palette.ink)
                    }
                }
            } else {
                placeholder(actions == nil ? T("doc.noCustomer") : T("editor.customer.choose"), symbol: "person")
            }
        }
    }

    /// Leere Stelle auf dem Blatt: gestrichelter Rahmen wie ein Feld, das noch ausgefüllt wird.
    private func placeholder(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.body.weight(.semibold))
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
            Text(DocumentPDF.title(doc)).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink)
            Text(doc.number).font(.subheadline).monospacedDigit().foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var stampView: some View {
        if let stamp { PaperStamp(kind: stamp, flip: stampFlip).padding(.trailing, 4) }
    }

    private var facts: some View {
        tappable(actions?.details, hint: T("editor.details")) {
            VStack(alignment: .leading, spacing: 5) {
                ForEach(Array(factList.enumerated()), id: \.offset) { _, fact in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(fact.0).foregroundStyle(Palette.muted)
                        Spacer(minLength: 8)
                        Text(fact.1).foregroundStyle(Palette.ink).monospacedDigit().multilineTextAlignment(.trailing)
                    }
                    .font(.subheadline)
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
            .font(.caption)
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
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.ok)
                        .frame(minHeight: 44)
                    Text(T("item.suggestion.footer"))
                        .font(.footnote)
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
                placeholder(T("item.addLong"), symbol: "plus")
                    .contentShape(Rectangle())
            }
            .padding(.top, 14)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    photoButton(actions)
                    Spacer(minLength: 16)
                    articleButton(actions)
                }
                VStack(alignment: .leading, spacing: 0) {
                    photoButton(actions)
                    articleButton(actions)
                }
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(Palette.ok)
            .padding(.top, 4)
        }
    }

    private func photoButton(_ actions: Actions) -> some View {
        Button(action: actions.photo) {
            Label(T("paper.fromPhoto"), systemImage: "camera").lineLimit(1).frame(minHeight: 44).contentShape(Rectangle())
        }
        .accessibilityLabel(T("item.photoSuggest"))
    }

    private func articleButton(_ actions: Actions) -> some View {
        Button(action: actions.articles) {
            Label(T("paper.fromArticles"), systemImage: "tray.full").lineLimit(1).frame(minHeight: 44).contentShape(Rectangle())
        }
        .accessibilityLabel(T("articles.title"))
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
        let sums = DocumentSums(doc, isSmallBusiness: company.isSmallBusiness)
        return VStack(alignment: .leading, spacing: 7) {
            ForEach(Array(sums.head.enumerated()), id: \.offset) { _, row in sumRow(row) }
            if company.isSmallBusiness {
                Text(T("sum.smallBusiness")).font(.footnote).foregroundStyle(Palette.muted)
            }
            if !sums.deductions.isEmpty {
                Text(T("sum.deductions")).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink).padding(.top, 10)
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
        Text(row.title).font(.headline).foregroundStyle(Palette.ink)
    }

    private func totalAmount(_ row: DocumentSums.Row) -> some View {
        Text(row.cents.euro).font(.title.weight(.semibold)).monospacedDigit().foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.6)
    }

    private func sumRow(_ row: DocumentSums.Row) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(row.title)
            Spacer(minLength: 8)
            Text(row.cents.euro).monospacedDigit()
        }
        .font(.subheadline.weight(row.strong ? .semibold : .regular))
        .foregroundStyle(row.strong ? Palette.ink : Palette.muted)
        .accessibilityElement(children: .combine)
    }

    private func deductionRow(_ deduction: Deduction) -> some View {
        let date = XRechnungCII.germanDate(deduction.issueDate)
        return HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("sum.deduction.title", deduction.number, date))
                Text(company.isSmallBusiness || deduction.taxCents == 0
                     ? T("sum.deduction.net", deduction.netCents.euro)
                     : T("sum.deduction.parts", deduction.netCents.euro, deduction.taxCents.euro))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 8)
            Text((-deduction.grossCents).euro).monospacedDigit()
        }
        .font(.subheadline)
        .foregroundStyle(Palette.ink)
        .accessibilityElement(children: .combine)
    }

    // MARK: Notiz und Fuß

    @ViewBuilder
    private var note: some View {
        let texts = [DocumentPDF.stornoText(doc) ?? "", doc.note].filter { !$0.isEmpty }.joined(separator: "\n")
        if actions != nil || !texts.isEmpty {
            tappable(actions?.note, hint: T("editor.note")) {
                if texts.isEmpty {
                    Label(T("paper.note.add"), systemImage: "text.alignleft")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Palette.ok)
                        .frame(minHeight: 44)
                } else {
                    Text(texts).font(.subheadline).foregroundStyle(Palette.ink)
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
            .font(.caption)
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
