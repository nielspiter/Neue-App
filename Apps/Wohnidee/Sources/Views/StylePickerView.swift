import SwiftUI
import PhotoCore

/// Vor der Kamera (Grundriss, Stil und Budget P1): Stile als Materialtafeln (drei Farben + Materialien),
/// Budget als Stufen auf einer Maßkette, ein Knopf „Zur Kamera“.
struct StylePickerView: View {
    let tool: Tool
    let onStart: (ScanRequest) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var style: Style? = .japandi
    @State private var budget: Budget = .medium
    @State private var swapItem = ""
    @State private var showsAllStyles = false

    /// So viele Stile stehen ohne „weitere Stile“ da (wie im Entwurf).
    private static let shortList = 5

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    if tool == .swap { swapField }
                    styleSection
                    budgetSection
                }
                .padding(Grundriss.gutter)
            }
            .safeAreaInset(edge: .bottom) {
                Button(T("pick.start")) {
                    onStart(ScanRequest(tool: tool, style: style, budget: budget, swapItem: swapItem))
                }
                .buttonStyle(.grundriss)
                .padding(Grundriss.gutter)
                .background(Grundriss.bg)
                .overlay(alignment: .top) { Hairline() }
                .accessibilityIdentifier("pick.start")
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
            GrundrissTitle(title: T("pick.style"), font: Grundriss.title2)
                .padding(.bottom, PremiumMetrics.row)
            VStack(spacing: -1) {
                materialRow(nil)
                ForEach(visibleStyles) { materialRow($0) }
            }
            if !showsAllStyles {
                let hidden = Style.allCases.count - visibleStyles.count
                if hidden > 0 {
                    Button { showsAllStyles = true } label: {
                        Text(T("pick.more", hidden))
                            .font(Grundriss.figure)
                            .foregroundStyle(Grundriss.accent)
                            .frame(minHeight: PremiumMetrics.tapTarget)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("pick.more")
                }
            }
        }
    }

    /// Materialtafel-Zeile; die gewählte mit 2-pt-Akzentrand und hellem Akzentgrund.
    private func materialRow(_ item: Style?) -> some View {
        let selected = item == style
        let colors = item?.materialColors ?? Style.autoColors
        let name = item?.title ?? T("style.auto")
        let materials = item?.materials ?? T("style.auto.m")
        return Button { style = item } label: {
            HStack(spacing: 12) {
                HStack(spacing: 0) {
                    ForEach(0..<colors.count, id: \.self) { colors[$0] }
                }
                .frame(width: 66, height: 38)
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
            .background(selected ? Grundriss.tint : Grundriss.card)
            .overlay(Rectangle().strokeBorder(selected ? Grundriss.accent : Grundriss.line,
                                              lineWidth: selected ? 2 : Grundriss.hairline))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .zIndex(selected ? 1 : 0)
        .accessibilityLabel(name + ", " + materials)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: Budget

    private var budgetProgress: Double {
        let all = Budget.allCases
        guard let index = all.firstIndex(of: budget) else { return 0 }
        return Double(index + 1) / Double(all.count)
    }

    private var budgetSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionLabel(T("pick.budget"))
            HStack(spacing: 0) {
                ForEach(Budget.allCases) { item in
                    Button { budget = item } label: {
                        Text(item.title)
                            .font(Grundriss.figure)
                            .underline(item == budget)
                            .foregroundStyle(item == budget ? Grundriss.accent : Grundriss.ink)
                            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget, alignment: alignment(for: item))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("pick.budget") + ": " + item.title)
                    .accessibilityAddTraits(item == budget ? .isSelected : [])
                }
            }
            Masskette(progress: budgetProgress)
            Text(T("pick.budget.note"))
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, PremiumMetrics.tight)
        }
    }

    private func alignment(for item: Budget) -> Alignment {
        if item == Budget.allCases.first { return .leading }
        if item == Budget.allCases.last { return .trailing }
        return .center
    }
}
