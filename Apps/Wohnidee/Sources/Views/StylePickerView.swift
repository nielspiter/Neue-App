import SwiftUI
import PhotoCore

/// Vor der Kamera: Stil und Budget wählen (ein Tipp je Wahl), dann „Zur Kamera“.
struct StylePickerView: View {
    let tool: Tool
    let onStart: (ScanRequest) -> Void
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @State private var style: Style? = .japandi
    @State private var budget: Budget = .medium
    @State private var swapItem = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    if tool == .swap {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("pick.swap")).textRole(.bodyStrong)
                            TextField(T("pick.swap.placeholder"), text: $swapItem)
                                .textFieldStyle(.roundedBorder)
                        }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("pick.style")).textRole(.bodyStrong)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                            styleTile(nil)
                            ForEach(Style.allCases) { styleTile($0) }
                        }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("pick.budget")).textRole(.bodyStrong)
                        Picker(T("pick.budget"), selection: $budget) {
                            ForEach(Budget.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        Text(T("pick.budget.note")).textRole(.note).foregroundStyle(.secondary)
                    }
                }
                .padding(PremiumMetrics.outer)
            }
            .safeAreaInset(edge: .bottom) {
                Button(T("pick.start")) {
                    onStart(ScanRequest(tool: tool, style: style, budget: budget, swapItem: swapItem))
                }
                .buttonStyle(.primary)
                .padding(PremiumMetrics.outer)
                .background(.bar)
                .accessibilityIdentifier("pick.start")
            }
            .navigationTitle(tool.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .screenBackground()
        }
    }

    private func styleTile(_ item: Style?) -> some View {
        let selected = item == style
        let colors = item?.swatch ?? (Color(hex: 0xF3EDE4), Color(hex: 0xB5583A))
        return Button { style = item } label: {
            VStack(spacing: 4) {
                ZStack {
                    LinearGradient(stops: [.init(color: colors.0, location: 0.58), .init(color: colors.1, location: 0.58)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    if item == nil { Image(systemName: "wand.and.stars").foregroundStyle(theme.accentSecondary) }
                }
                .frame(height: 58)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                Text(item?.title ?? T("style.auto")).textRole(.note).foregroundStyle(.primary).lineLimit(1).minimumScaleFactor(0.8)
            }
            .padding(6)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemGroupedBackground)))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected ? theme.accent : .clear, lineWidth: 3))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item?.title ?? T("style.auto"))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
