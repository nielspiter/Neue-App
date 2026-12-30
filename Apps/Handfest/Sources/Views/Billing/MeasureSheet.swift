import SwiftUI
import PhotoCore

/// Aufmaß nehmen: Wand, Boden oder Strecke wählen, Maße eintragen, die Skizze wächst maßstäblich mit – fertig ist die
/// Position. Preis und Steuer kommen aus dem Artikel oder aus der eigenen Leistung. Die Position merkt sich ihr Aufmaß.
struct MeasureSheet: View {
    @Environment(BillingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let kind: DocumentKind
    let customer: String
    let onAdd: (LineItem, Bool) -> Void

    private struct FieldID: Hashable {
        let part: UUID
        let isHeight: Bool
    }

    @State private var measurement: SiteMeasurement
    /// Gewählter Artikel; `nil` = eigene Leistung mit Preis.
    @State private var articleID: UUID?
    @State private var isOwn = false
    @State private var title = ""
    @State private var price = ""
    @State private var remember = true
    @State private var asksDiscard = false
    @FocusState private var focused: FieldID?

    private var hasInput: Bool {
        measurement.parts.contains { !measurement.isBlank($0) } || !title.isEmpty || !price.isEmpty
    }

    /// `kind` und `customer`: wohin das Aufmaß kommt, steht oben und auf dem Knopf.
    init(start: SiteMeasurement = SiteMeasurement(), kind: DocumentKind, customer: String, onAdd: @escaping (LineItem, Bool) -> Void) {
        self.kind = kind
        self.customer = customer
        self.onAdd = onAdd
        _measurement = State(initialValue: start)
    }

    private var articles: [Article] { store.articles.filter { $0.item.unit == measurement.mode.unit } }
    private var article: Article? { isOwn ? nil : (articles.first { $0.id == articleID } ?? articles.first) }
    private var asksForPrice: Bool { article == nil }
    private var unitPrice: Int? { article?.item.unitPriceCents ?? Input.cents(price) }

    /// Die fertige Position; `nil`, solange Maß, Leistung oder Preis fehlen.
    private var item: LineItem? {
        guard let quantity = measurement.quantityMilli, let cents = unitPrice else { return nil }
        var item: LineItem
        if let article {
            item = article.item
            item.id = UUID()
        } else {
            let name = title.trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty else { return nil }
            item = LineItem(title: name, unit: measurement.mode.unit, unitPriceCents: cents)
        }
        item.quantityMilli = quantity
        item.measurement = measurement
        item.isSuggestion = false
        if store.company.isSmallBusiness { item.tax = .smallBusiness }
        guard abs(item.netCents) <= Input.maxLineCents else { return nil }
        item.detail = [item.detail, T("measure.detail", measurement.text)].filter { !$0.isEmpty }.joined(separator: "\n")
        return item
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Eine Zeile je Fläche passt nur bis zu dieser Schriftgröße; darüber stehen die Maße untereinander.
    private var isStacked: Bool { typeSize > .xLarge }
    private var target: String { customer.isEmpty ? kind.title : T("measure.for", kind.title, customer) }

    var body: some View {
        NavigationStack {
            // Bei sehr großer Schrift bleiben Betrag und Hauptknopf stehen; beim Tippen gehört der Platz dem Feld.
            FooterPage(showsFooter: !isLarge || focused == nil, keepsFooter: true) {
                VStack(alignment: .leading, spacing: 0) {
                    WallSketch(measurement, showsMeasures: true)
                        .frame(height: isLarge ? 226 : 238)
                        .animation(UIAccessibility.isReduceMotionEnabled ? nil : .easeOut(duration: 0.2), value: measurement)
                    VStack(alignment: .leading, spacing: 0) {
                        modePicker.padding(.top, 18).padding(.bottom, 8)
                        ForEach(measurement.walls + measurement.deductions) { partRow($0).padding(.top, isStacked ? 16 : 8) }
                        addButtons.padding(.top, 16)
                        work
                    }
                    .padding(.horizontal, 20)
                }
            } footer: {
                result
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(T("measure.title"))
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .top, spacing: 0) { SheetHeader(title: T("measure.title"), subtitle: target) { if hasInput { asksDiscard = true } else { dismiss() } } }
            .guardsInput(hasInput, asking: $asksDiscard) { dismiss() }
            .toolbar(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    if let part = focusedPart, canRemove(part) {
                        Button(T("measure.remove")) { remove(part) }
                    }
                    Spacer()
                    Button(T("common.done")) {
                        focused = nil
                        removeBlanks(except: nil)
                    }
                }
            }
            .onChange(of: focused) { _, new in
                // Eine leer gelassene Zeile verschwindet, sobald woanders getippt wird.
                if let new { removeBlanks(except: new.part) }
            }
        }
    }

    // MARK: Wand, Boden oder Strecke

    private static func title(_ mode: SiteMeasurement.Mode) -> String {
        switch mode {
        case .wall: T("measure.wall")
        case .floor: T("measure.floor")
        case .length: T("measure.strip")
        }
    }

    /// Umschalter; bei sehr großer Schrift eine Auswahlzeile, damit kein Wort gequetscht wird.
    @ViewBuilder
    private var modePicker: some View {
        if isLarge {
            Menu {
                Picker(T("measure.title"), selection: $measurement.mode) {
                    ForEach(SiteMeasurement.Mode.allCases, id: \.self) { Text(Self.title($0)).tag($0) }
                }
            } label: {
                VStack(spacing: 6) {
                    HStack {
                        Text(Self.title(measurement.mode)).font(.app(.body, .semibold)).foregroundStyle(Palette.ink)
                        Spacer(minLength: 8)
                        RowArrow(symbol: "chevron.down")
                    }
                    Hairline()
                }
                .contentShape(Rectangle())
            }
        } else {
            HStack(spacing: 0) {
                ForEach(SiteMeasurement.Mode.allCases, id: \.self) { segment($0) }
            }
            .padding(3)
            .background(Palette.soft, in: Capsule())
        }
    }

    private func segment(_ mode: SiteMeasurement.Mode) -> some View {
        let isOn = measurement.mode == mode
        return Button {
            Haptics.tick()
            withMotion(.snappy(duration: 0.2)) { measurement.mode = mode }
        } label: {
            Text(Self.title(mode))
                .font(.app(.subheadline, isOn ? .semibold : .regular))
                .foregroundStyle(isOn ? Palette.ink : Palette.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background {
                    if isOn { Capsule().fill(Palette.raised).shadow(color: .black.opacity(0.10), radius: 3, y: 1) }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    // MARK: Maße

    private func partTitle(_ part: SiteMeasurement.Part) -> String {
        part.isDeduction ? T("measure.minus") : Self.title(measurement.mode)
    }

    private var focusedPart: SiteMeasurement.Part? { measurement.parts.first { $0.id == focused?.part } }

    /// Eine Wand bleibt immer stehen.
    private func canRemove(_ part: SiteMeasurement.Part) -> Bool { part.isDeduction || measurement.walls.count > 1 }

    private func remove(_ part: SiteMeasurement.Part) {
        guard canRemove(part) else { return }
        focused = nil
        withMotion { measurement.parts.removeAll { $0.id == part.id } }
    }

    private func removeBlanks(except kept: UUID?) {
        for part in measurement.parts where part.id != kept && measurement.isBlank(part) && canRemove(part) {
            withMotion { measurement.parts.removeAll { $0.id == part.id } }
        }
    }

    /// Eine Zeile je Fläche: „Wand 4,80 × 2,50 m  12,00 m²“. Entfernen: langer Druck, Tastaturleiste oder Vorlesehilfe.
    @ViewBuilder
    private func partRow(_ part: SiteMeasurement.Part) -> some View {
        if canRemove(part) {
            partContent(part)
                .contentShape(Rectangle())
                .contextMenu { Button(T("measure.remove"), systemImage: "trash", role: .destructive) { remove(part) } }
                .accessibilityAction(named: T("measure.remove")) { remove(part) }
        } else {
            partContent(part)
        }
    }

    private func partContent(_ part: SiteMeasurement.Part) -> some View {
        let first = part.isDeduction && measurement.mode == .wall ? T("measure.breadth") : T("measure.length")
        let second = measurement.mode == .wall ? T("measure.height") : T("measure.breadth")
        return Group {
            if isStacked {
                VStack(alignment: .leading, spacing: 10) {
                    SideBySide(alignment: .firstTextBaseline) {
                        Text(partTitle(part)).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                    } trailing: {
                        partResult(part)
                    }
                    wideField(part, isHeight: false, label: first)
                    if measurement.mode.isArea { wideField(part, isHeight: true, label: second) }
                }
            } else {
                HStack(spacing: 0) {
                    Text(partTitle(part))
                        .font(.app(.body, .medium))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.trailing, 6)
                        .frame(width: 64, alignment: .leading)
                    input(part, isHeight: false, label: first).frame(width: 76)
                    if measurement.mode.isArea {
                        Text(verbatim: "×").font(.app(.body)).foregroundStyle(Palette.muted).frame(width: 24).accessibilityHidden(true)
                        input(part, isHeight: true, label: second).frame(width: 76)
                    }
                    Text(verbatim: "m").font(.app(.body)).foregroundStyle(Palette.muted).padding(.leading, 7).accessibilityHidden(true)
                    Spacer(minLength: 8)
                    partResult(part)
                }
            }
        }
    }

    /// „12,00 m²“, beim Abzug „− 1,89 m²“. Eine Strecke hat kein eigenes Ergebnis, sie steht schon im Feld.
    @ViewBuilder
    private func partResult(_ part: SiteMeasurement.Part) -> some View {
        if measurement.mode.isArea, let milli = measurement.areaMilli(of: part) {
            let number = SiteMeasurement.metres(abs(milli)) + " " + DocumentPDF.unitText(measurement.mode.unit)
            Text(((milli < 0 ? "− " : "") + number).unbroken)
                .font(.app(.body))
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    /// Große Schrift: Beschriftung und Feld nebeneinander, bei sehr großer immer untereinander, damit alle Felder gleich breit sind.
    @ViewBuilder
    private func wideField(_ part: SiteMeasurement.Part, isHeight: Bool, label: String) -> some View {
        if isLarge {
            stackedField(part, isHeight: isHeight, label: label)
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    fieldLabel(label).fixedSize()
                    Spacer(minLength: 0)
                    input(part, isHeight: isHeight, label: label).frame(width: 130)
                    Text(verbatim: "m").font(.app(.body)).foregroundStyle(Palette.muted).accessibilityHidden(true)
                }
                stackedField(part, isHeight: isHeight, label: label)
            }
        }
    }

    private func stackedField(_ part: SiteMeasurement.Part, isHeight: Bool, label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            fieldLabel(label)
            HStack(spacing: 12) {
                input(part, isHeight: isHeight, label: label)
                Text(verbatim: "m").font(.app(.body)).foregroundStyle(Palette.muted).accessibilityHidden(true)
            }
        }
    }

    private func fieldLabel(_ label: String) -> some View {
        Text(label).font(.app(.body)).foregroundStyle(Palette.muted).accessibilityHidden(true)
    }

    /// Graues Feld mit der Zahl in der Mitte; leer steht darin, was hineingehört.
    private func input(_ part: SiteMeasurement.Part, isHeight: Bool, label: String) -> some View {
        let id = FieldID(part: part.id, isHeight: isHeight)
        let isEmpty = (isHeight ? part.height : part.length).isEmpty
        return TextField("", text: text(part.id, isHeight: isHeight))
            .font(isLarge ? .app(.body) : .appSize(22, .regular, relativeTo: .title3))
            .monospacedDigit()
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.6)
            .keyboardType(.decimalPad)
            .focused($focused, equals: id)
            .accessibilityLabel(partTitle(part) + ", " + label)
            .padding(.horizontal, 6)
            .frame(minHeight: 48)
            .background {
                if isEmpty {
                    Text(isStacked ? "0,00" : label)
                        .font(.app(isLarge ? .body : .subheadline))
                        .foregroundStyle(Palette.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 6)
                        .opacity(focused == id ? 0.4 : 1)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            // Auch der Rand des Felds nimmt den Tipp an; im Text selbst setzt iOS die Schreibmarke.
            .background { RoundedRectangle(cornerRadius: 14).fill(Palette.soft).onTapGesture { focused = id } }
            .overlay {
                RoundedRectangle(cornerRadius: 14).strokeBorder(focused == id ? Palette.ink : Color.clear, lineWidth: 1.5).allowsHitTesting(false)
            }
    }

    private func text(_ id: UUID, isHeight: Bool) -> Binding<String> {
        Binding(
            get: {
                guard let part = measurement.parts.first(where: { $0.id == id }) else { return "" }
                return isHeight ? part.height : part.length
            },
            set: { value in
                guard let index = measurement.parts.firstIndex(where: { $0.id == id }) else { return }
                if isHeight { measurement.parts[index].height = value } else { measurement.parts[index].length = value }
            }
        )
    }

    private var addButtons: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) { addButton(isDeduction: false); addButton(isDeduction: true) }
            VStack(alignment: .leading, spacing: 10) { addButton(isDeduction: false); addButton(isDeduction: true) }
        }
    }

    private var addTitle: String {
        switch measurement.mode {
        case .wall: T("measure.addWall")
        case .floor: T("measure.addFloor")
        case .length: T("measure.addLength")
        }
    }

    private func addButton(isDeduction: Bool) -> some View {
        Button(isDeduction ? T("measure.addDeduction") : addTitle) {
            let part = SiteMeasurement.Part(isDeduction: isDeduction)
            withMotion { measurement.parts.append(part) }
            focused = FieldID(part: part.id, isHeight: false)
        }
        .buttonStyle(OutlinePillStyle())
    }

    // MARK: Leistung

    /// Eine Zeile mit der gewählten Leistung; dahinter die eigenen Artikel und „Andere Leistung“.
    private var work: some View {
        let own = title.trimmingCharacters(in: .whitespaces)
        let name = article?.item.title ?? own
        return VStack(alignment: .leading, spacing: 0) {
            Hairline().padding(.top, 34)
            NavigationLink {
                MeasureWorkPage(articles: articles, selectedID: article?.id, articleID: $articleID, isOwn: $isOwn,
                                title: $title, price: $price, remember: $remember)
            } label: {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(name.isEmpty ? T("measure.choose") : name).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                        if let unitPrice, !name.isEmpty {
                            Text(T("measure.perUnit", unitPrice.euro.unbroken, DocumentPDF.unitText(measurement.mode.unit)))
                                .font(.app(.subheadline))
                                .foregroundStyle(Palette.muted)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    RowArrow()
                }
                .padding(.vertical, 11)
                .frame(minHeight: 63)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Ergebnis

    /// Was unter dem Betrag steht: was noch fehlt, sonst „netto“ (ohne Umsatzsteuer der Rechenweg).
    private var resultNote: String {
        guard let quantity = measurement.quantityMilli else { return T("measure.hint") }
        guard let unitPrice, item != nil else { return T("measure.choose") }
        guard store.company.isSmallBusiness else { return T("measure.net") }
        let unit = measurement.mode.unit
        return (SiteMeasurement.metres(quantity) + " " + DocumentPDF.unitText(unit)).unbroken + " × " + unitPrice.euro.unbroken
    }

    private var result: some View {
        SumAndButton(title: resultNote, amount: (item?.netCents ?? 0).euro) {
            Button(kind == .offer ? T("measure.add.offer") : T("measure.add.invoice")) {
                guard let item else { return }
                Haptics.success()
                onAdd(item, asksForPrice && remember)
                dismiss()
            }
            .buttonStyle(InkPillStyle())
            .disabled(item == nil)
        }
    }
}

/// Leistung zum Aufmaß wählen: eigene Artikel mit Preis oder eine andere Leistung selbst eintragen.
private struct MeasureWorkPage: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let articles: [Article]
    let selectedID: UUID?
    @Binding var articleID: UUID?
    @Binding var isOwn: Bool
    @Binding var title: String
    @Binding var price: String
    @Binding var remember: Bool
    @FocusState private var typesText: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(articles) { entry in
                    choice(entry.item.title, detail: T("measure.perUnit", entry.item.unitPriceCents.euro.unbroken, DocumentPDF.unitText(entry.item.unit)),
                           isOn: !isOwn && entry.id == selectedID) {
                        isOwn = false
                        articleID = entry.id
                        dismiss()
                    }
                }
                if !articles.isEmpty {
                    choice(T("measure.other"), detail: "", isOn: isOwn) {
                        isOwn = true
                        typesText = true
                    }
                }
                if isOwn || articles.isEmpty { ownWork.padding(.top, 16) }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.canvas.ignoresSafeArea())
        .subpage(T("measure.choose"))
    }

    private func choice(_ title: String, detail: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(title).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                        if !detail.isEmpty { Text(detail).font(.app(.subheadline)).foregroundStyle(Palette.muted) }
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    if isOn { Image(systemName: "checkmark").font(.app(.body, .semibold)).foregroundStyle(Palette.ink).accessibilityHidden(true) }
                }
                .padding(.vertical, 11)
                .frame(minHeight: 63)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var ownWork: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                TextField(T("item.title"), text: $title).font(.app(.body, .medium)).focused($typesText)
                Rectangle().fill(Palette.tick).frame(height: 1)
            }
            VStack(alignment: .leading, spacing: 6) {
                SideBySide(alignment: .firstTextBaseline) {
                    Text(T("item.price")).foregroundStyle(Palette.muted)
                } trailing: {
                    HStack(spacing: 4) {
                        TextField("0,00", text: $price)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                            .accessibilityLabel(T("item.price"))
                        Text(verbatim: "€")
                    }
                    .frame(maxWidth: 140)
                }
                Rectangle().fill(Palette.tick).frame(height: 1)
            }
            Toggle(T("item.remember"), isOn: $remember).toggleStyle(InkSwitchStyle())
            Button(T("common.done")) { dismiss() }
                .buttonStyle(InkPillStyle())
                .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || Input.cents(price) == nil)
        }
        .font(.app(.body))
        .foregroundStyle(Palette.ink)
        .onAppear { if articles.isEmpty { typesText = true } }
    }
}
