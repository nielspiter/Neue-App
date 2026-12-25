import SwiftUI
import PhotoCore

/// Aufmaß nehmen: Länge und Höhe eintragen, die Skizze wächst mit, Leistung antippen – fertig ist die Position.
/// Menge und Rechenweg stehen danach auf dem Blatt; Preis und Steuer kommen aus dem Artikel oder werden hier eingegeben.
struct MeasureSheet: View {
    @Environment(BillingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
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
    @FocusState private var focused: FieldID?
    @FocusState private var typesText: Bool

    init(start: SiteMeasurement = SiteMeasurement(), onAdd: @escaping (LineItem, Bool) -> Void) {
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
        item.isSuggestion = false
        if store.company.isSmallBusiness { item.tax = .smallBusiness }
        guard abs(item.netCents) <= Input.maxLineCents else { return nil }
        item.detail = [item.detail, T("measure.detail", measurement.text)].filter { !$0.isEmpty }.joined(separator: "\n")
        return item
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    WallSketch(walls: sizes(measurement.walls), openings: sizes(measurement.deductions), isLength: measurement.mode == .length)
                        .frame(height: typeSize.isAccessibilitySize ? 150 : 220)
                        .animation(.easeOut(duration: 0.2), value: measurement)
                    Picker(T("item.unit"), selection: $measurement.mode) {
                        Text(T("measure.area")).tag(SiteMeasurement.Mode.area)
                        Text(T("measure.length")).tag(SiteMeasurement.Mode.length)
                    }
                    .pickerStyle(.segmented)
                    .padding(.top, 14)
                    ForEach(measurement.walls + measurement.deductions) { part in
                        partRow(part).padding(.top, 18)
                    }
                    addButtons.padding(.top, 8)
                    work.padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.canvas.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
            .navigationTitle(T("measure.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(T("common.done")) {
                        focused = nil
                        typesText = false
                    }
                }
            }
        }
    }

    private func sizes(_ parts: [SiteMeasurement.Part]) -> [CGSize] {
        parts.compactMap { part in
            measurement.size(of: part).map { CGSize(width: CGFloat($0.length) / 1000, height: CGFloat($0.height) / 1000) }
        }
    }

    // MARK: Maße

    private func partRow(_ part: SiteMeasurement.Part) -> some View {
        let isArea = measurement.mode == .area
        let isOnlyWall = !part.isDeduction && measurement.walls.count == 1
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(part.isDeduction ? T("measure.deduction") : (isArea ? T("measure.wall") : T("measure.length")))
                    .font(.app(.subheadline, .semibold))
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                if !isOnlyWall {
                    Button(T("editor.delete")) {
                        withAnimation { measurement.parts.removeAll { $0.id == part.id } }
                    }
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.alert)
                    .buttonStyle(.plain)
                    .frame(minHeight: 32)
                }
            }
            HStack(alignment: .bottom, spacing: 14) {
                field(part, isHeight: false, label: isArea ? T("measure.width") : T("measure.length"))
                if isArea {
                    Text(verbatim: "×").font(.app(.title2)).foregroundStyle(Palette.muted).padding(.bottom, 8).accessibilityHidden(true)
                    field(part, isHeight: true, label: T("measure.height"))
                }
            }
        }
    }

    private func field(_ part: SiteMeasurement.Part, isHeight: Bool, label: String) -> some View {
        let id = FieldID(part: part.id, isHeight: isHeight)
        return VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.app(.footnote)).foregroundStyle(Palette.muted).accessibilityHidden(true)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                TextField("0,00", text: text(part.id, isHeight: isHeight))
                    .font(.app(.title, .medium))
                    .monospacedDigit()
                    .keyboardType(.decimalPad)
                    .focused($focused, equals: id)
                    .accessibilityLabel(label)
                Text(verbatim: "m").font(.app(.body)).foregroundStyle(Palette.muted)
            }
            Rectangle().fill(focused == id ? Palette.ink : Palette.faint).frame(height: focused == id ? 2 : 1)
        }
        .contentShape(Rectangle())
        .onTapGesture { focused = id }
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
            HStack(spacing: 28) { addButton(isDeduction: false); addButton(isDeduction: true) }
            VStack(alignment: .leading, spacing: 0) { addButton(isDeduction: false); addButton(isDeduction: true) }
        }
    }

    private func addButton(isDeduction: Bool) -> some View {
        let wall = measurement.mode == .area ? T("measure.addWall") : T("measure.addLength")
        return Button(isDeduction ? T("measure.addDeduction") : wall) {
            let part = SiteMeasurement.Part(isDeduction: isDeduction)
            withAnimation { measurement.parts.append(part) }
            focused = FieldID(part: part.id, isHeight: false)
        }
        .font(.app(.subheadline, .semibold))
        .foregroundStyle(Palette.ok)
        .buttonStyle(.plain)
        .lineLimit(1)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    // MARK: Leistung

    private var work: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("measure.work"))
                .font(.app(.title3, .semibold))
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 4)
            ForEach(articles) { entry in
                choice(entry.item.title, detail: T("measure.perUnit", entry.item.unitPriceCents.euro, DocumentPDF.unitText(entry.item.unit)),
                       isOn: entry.id == article?.id) {
                    isOwn = false
                    articleID = entry.id
                }
            }
            if !articles.isEmpty {
                choice(T("measure.other"), detail: "", isOn: isOwn) {
                    isOwn = true
                    typesText = true
                }
            }
            if asksForPrice { ownWork.padding(.top, 12) }
        }
    }

    private func choice(_ title: String, detail: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.app(.body, isOn ? .semibold : .regular)).foregroundStyle(Palette.ink)
                        if !detail.isEmpty { Text(detail).font(.app(.subheadline)).foregroundStyle(Palette.muted) }
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    if isOn { Image(systemName: "checkmark").font(.app(.body, .semibold)).foregroundStyle(Palette.ink).accessibilityHidden(true) }
                }
                .padding(.vertical, 13)
                Rectangle().fill(Palette.line).frame(height: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private var ownWork: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                TextField(T("item.title"), text: $title).font(.app(.body, .medium)).focused($typesText)
                Rectangle().fill(Palette.faint).frame(height: 1)
            }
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
            Rectangle().fill(Palette.faint).frame(height: 1).padding(.top, -10)
            Toggle(T("item.remember"), isOn: $remember).tint(Palette.ok)
        }
        .font(.app(.body))
        .foregroundStyle(Palette.ink)
    }

    // MARK: Ergebnis

    private var bottomBar: some View {
        let quantity = measurement.quantityMilli.map { (Input.text(milli: $0) + " " + DocumentPDF.unitText(measurement.mode.unit)).unbroken }
        let priceText = unitPrice.map { $0.euro }
        let line = [quantity, priceText].compactMap { $0 }.joined(separator: " × ")
        return ActionBar {
            SumAndButton(title: quantity == nil ? T("measure.hint") : line, amount: (item?.netCents ?? 0).euro) {
                Button(T("measure.add")) {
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
}
