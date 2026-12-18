import SwiftUI
import PhotoCore

/// Vor der Kamera (Grundriss, Stil und Budget P1): Stile als Materialtafeln (drei Farben + Materialien),
/// Budget als Stufen auf einer Maßkette, ein Knopf „Zur Kamera“.
struct StylePickerView: View {
    let tool: Tool
    let onStart: (ScanRequest) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @State private var style: Style? = .japandi
    @State private var budget: Budget = .medium
    @State private var swapItem = ""
    @State private var showsAllStyles = false
    @State private var fromPhoto = false

    /// So viele Stile stehen ohne „weitere Stile“ da (wie im Entwurf).
    private static let shortList = 3

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    GrundrissTitle(title: T("pick.title"))
                    if tool == .swap { swapField }
                    // Blindtest 5: das kompakte Budget zuerst, damit es ohne Scrollen sichtbar ist.
                    budgetSection
                    styleSection
                }
                .padding(Grundriss.gutter)
                .padding(.bottom, 24) // Blindtest 6: gewählte Kachel nicht unter der unteren Leiste
            }
            .safeAreaInset(edge: .bottom) {
                VStack(alignment: .leading, spacing: 10) {
                    if !core.purchases.hasAccess, core.gate.freeScans > 0, core.gate.freeScansLeft > 0 {
                        Text(T("pick.free", core.gate.freeScans - core.gate.freeScansLeft + 1, core.gate.freeScans))
                            .font(Grundriss.note)
                            .foregroundStyle(Grundriss.ink)
                    }
                    Button(T("pick.start")) {
                        onStart(ScanRequest(tool: tool, style: fromPhoto ? nil : style, budget: budget, swapItem: swapItem, styleFromPhoto: fromPhoto))
                    }
                    .buttonStyle(.grundriss)
                    .accessibilityIdentifier("pick.start")
                }
                .padding(Grundriss.gutter)
                .background(Grundriss.bg)
                .overlay(alignment: .top) { Hairline() }
            }
            .navigationTitle(tool.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .grundrissScreen()
        }
    }

    // MARK: Ein Teil ändern

    private var swapField: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(T("pick.swap"))
            TextField(T("pick.swap.placeholder"), text: $swapItem)
                .textFieldStyle(.plain)
                .padding(.horizontal, 12)
                .frame(minHeight: 48)
                .grundrissBox()
        }
    }

    // MARK: Stil

    private var visibleStyles: [Style] {
        if showsAllStyles { return Style.allCases }
        var list = Array(Style.allCases.prefix(Self.shortList))
        if let style, !list.contains(style) { list.append(style) }
        return list
    }

    private var styleSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(T("pick.style"))
                .padding(.bottom, PremiumMetrics.row)
            // Große Bildkacheln im Raster statt Formularzeilen (Blindtest 16.12.).
            VStack(spacing: 10) {
                inspirationRow
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    styleTile(nil)
                    ForEach(visibleStyles) { styleTile($0) }
                }
            }
            if !showsAllStyles {
                let hidden = Style.allCases.count - visibleStyles.count
                if hidden > 0 {
                    Button { showsAllStyles = true } label: {
                        HStack {
                            Text(T("pick.all", Style.allCases.count))
                            Spacer(minLength: 8)
                            Image(systemName: "arrow.right")
                        }
                        .font(Grundriss.rowTitle)
                        .foregroundStyle(Grundriss.accent)
                        .frame(minHeight: PremiumMetrics.tapTarget)
                        .accessibilityHint(T("pick.more", hidden))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("pick.more")
                }
            }
        }
    }

    /// „Stil aus einem Foto“: Vorbild (z. B. Bildschirmfoto aus dem Netz) als zweites Foto, die KI übernimmt Stil und Farben.
    private var inspirationRow: some View {
        Button { fromPhoto = true } label: {
            HStack(spacing: 12) {
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(.title3, weight: .semibold))
                    .foregroundStyle(Grundriss.accent)
                    .frame(width: 66, height: 38)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .background(Grundriss.tint)
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("style.photo")).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
                    Text(T("style.photo.m")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                if fromPhoto {
                    Image(systemName: "checkmark")
                        .font(.system(.body, design: .default, weight: .semibold))
                        .foregroundStyle(Grundriss.accent)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).fill(fromPhoto ? Grundriss.tint : Grundriss.card))
            .overlay(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).strokeBorder(fromPhoto ? Grundriss.accent : Grundriss.line,
                                              lineWidth: fromPhoto ? 1.5 : Grundriss.hairline))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .zIndex(fromPhoto ? 1 : 0)
        .accessibilityLabel(T("style.photo") + ", " + T("style.photo.m"))
        .accessibilityAddTraits(fromPhoto ? .isSelected : [])
        .accessibilityIdentifier("pick.style.photo")
    }

    /// Stil-Kachel: gezeichneter Raum in den Farben des Stils, darunter Name und Materialien; die gewählte mit Akzentrand.
    private func styleTile(_ item: Style?) -> some View {
        let selected = !fromPhoto && item == style
        let name = item?.title ?? T("style.auto")
        let materials = item?.materials ?? T("style.auto.m")
        return Button { style = item; fromPhoto = false } label: {
            VStack(alignment: .leading, spacing: 6) {
                Group {
                    if let item {
                        RoomArt(style: item)
                    } else {
                        // Blindtest 5: „Passend“ als ruhige Akzentfläche mit Funken statt grauer Streifen.
                        ZStack {
                            Grundriss.tint
                            Image(systemName: "sparkles")
                                .font(.system(size: 30, weight: .regular))
                                .foregroundStyle(Grundriss.accent)
                        }
                    }
                }
                .frame(maxWidth: .infinity).frame(height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(Grundriss.onAccent, Grundriss.accentFill)
                            .padding(6)
                    }
                }
                Text(name).font(Grundriss.rowTitle).foregroundStyle(Grundriss.ink).lineLimit(1).minimumScaleFactor(0.8)
                // Gleich hohe Kacheln: immer Platz für zwei Zeilen (Blindtest 5).
                Text(materials).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    .lineLimit(2, reservesSpace: true)
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).fill(Grundriss.bg))
            .overlay(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous)
                .strokeBorder(selected ? Grundriss.accent : Color.clear, lineWidth: 2))
            .contentShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(name + ", " + materials)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /// Materialtafel-Zeile (früher; ersetzt durch styleTile); die gewählte mit Akzentrand und hellem Akzentgrund.
    private func materialRow(_ item: Style?) -> some View {
        let selected = !fromPhoto && item == style
        let colors = item?.materialColors ?? Style.autoColors
        let name = item?.title ?? T("style.auto")
        let materials = item?.materials ?? T("style.auto.m")
        return Button { style = item; fromPhoto = false } label: {
            HStack(spacing: 12) {
                HStack(spacing: 0) {
                    ForEach(0..<colors.count, id: \.self) { colors[$0] }
                }
                .frame(width: 66, height: 38)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
                    Text(materials).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(.body, design: .default, weight: .semibold))
                        .foregroundStyle(Grundriss.accent)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).fill(selected ? Grundriss.tint : Grundriss.card))
            .overlay(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).strokeBorder(selected ? Grundriss.accent : Grundriss.line,
                                              lineWidth: selected ? 1.5 : Grundriss.hairline))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .zIndex(selected ? 1 : 0)
        .accessibilityLabel(name + ", " + materials)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: Budget

    /// Budget als große Zahl mit −/+ (gemeinsame Wahl Stil & Budget E), Stufen aus `Budget`, ganz oben „frei“.
    private var budgetSection: some View {
        let all = Budget.allCases
        let index = all.firstIndex(of: budget) ?? 0
        return VStack(alignment: .leading, spacing: 10) {
            Text(T("pick.budget.q")).font(Grundriss.rowTitle).foregroundStyle(Grundriss.ink)
            HStack(spacing: 12) {
                stepButton("minus", enabled: index > 0) { budget = all[index - 1] }
                    .accessibilityLabel(T("pick.budget.less"))
                Text(budget.title)
                    .font(.system(size: 48, weight: .regular, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .foregroundStyle(Grundriss.ink)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel(T("pick.budget") + ": " + budget.title)
                stepButton("plus", enabled: index < all.count - 1) { budget = all[index + 1] }
                    .accessibilityLabel(T("pick.budget.more"))
            }
            Text(T("pick.budget.scope") + " " + T("pick.budget.note"))
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .contain)
    }

    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(.title3, weight: .semibold))
                .foregroundStyle(enabled ? Grundriss.ink : Grundriss.mute.opacity(0.5))
                .frame(width: 52, height: 52)
                .background(Circle().fill(Grundriss.card))
                .overlay(Circle().strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}
