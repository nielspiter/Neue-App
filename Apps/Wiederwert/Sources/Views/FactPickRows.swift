import SwiftUI
import PhotoCore

/// Paket WW-0004 (Bauplan WW-3), nur mit `NewSurface.isOn`: Marke, Größe und Zustand als Zeilen mit Wert rechts;
/// Antippen öffnet die Auswahl. Was gezeigt und gewählt wird, steht in `FactPick` (Test `FactPickTests`).
struct FactPickRows: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let analysis: ResaleAnalysis
    let canCorrect: Bool
    @Binding var confirmed: Set<String>
    /// Öffnet das Blatt „Ergänzen und neu auswerten“.
    let onChange: () -> Void
    /// Gewählte Zustandsstufe (aus `FactPick.grades`).
    let onGrade: (String) -> Void

    @State private var picking: FactPick.Field? = nil

    private var flaws: String {
        analysis.condition.flaws
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 0) {
            ForEach(FactPick.rows(analysis, confirmed: confirmed)) { row in
                if row.field != .brand {
                    Divider()
                }
                rowView(row, style: style)
            }
        }
        .confirmationDialog(dialogTitle, isPresented: Binding(get: { picking != nil }, set: { if !$0 { picking = nil } }),
                            titleVisibility: .visible) {
            if let field = picking {
                ForEach(FactPick.options(field, analysis: analysis, confirmed: confirmed, canCorrect: canCorrect), id: \.self) { option in
                    Button(FactPick.title(option, field: field)) {
                        choose(option, field: field)
                    }
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    private var dialogTitle: String {
        guard let picking else { return "" }
        switch picking {
        case .brand: return T("check.brand")
        case .size: return T("check.size")
        case .condition: return T("check.condition")
        }
    }

    private func choose(_ option: FactPick.Option, field: FactPick.Field) {
        Haptics.tick()
        if case .grade(let grade) = option { onGrade(grade) }
        if case .change = option {
            onChange()
            return
        }
        confirmed = FactPick.applying(option, field: field, to: confirmed)
    }

    private func rowView(_ row: FactPick.Row, style: SurfaceStyle) -> some View {
        Button {
            picking = row.field
        } label: {
            HStack(alignment: .center, spacing: style.spacing.s) {
                Image(systemName: row.isConfirmed ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(row.isConfirmed ? Color.goodText : Color.secondary)
                    .accessibilityHidden(true)
                // WW-0023: Bei sehr großer Schrift steht der Wert unter dem Namen statt daneben (sonst zu schmale Spalten).
                let large = dynamicTypeSize.isAccessibilitySize
                let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: style.spacing.xs))
                                   : AnyLayout(HStackLayout(alignment: .center, spacing: style.spacing.s))
                layout {
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Text(row.label).font(theme.font(.body)).foregroundStyle(Color.primary)
                    if row.field == .condition, !flaws.isEmpty {
                        Text(flaws).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // WW-0146 (A8): „weil …“ je Angabe.
                    if let because = FactPick.because(row.field, analysis: analysis, value: row.value) {
                        Text(because).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !large { Spacer(minLength: style.spacing.s) }
                Text(row.shownValue)
                    .font(theme.font(.body, weight: row.value == nil ? .regular : .semibold))
                    .foregroundStyle(row.value == nil ? Color.openText : Color.primary)
                    .multilineTextAlignment(large ? .leading : .trailing)
                    .fixedSize(horizontal: false, vertical: true)
                }
                if large { Spacer(minLength: 0) }
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, style.spacing.s)
            .frame(minHeight: PremiumMetrics.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // WW-0018: Mängel stehen sonst nur im Bild, nicht im Vorlesetext; der Hinweis sagt, was das Antippen tut.
        .accessibilityLabel(row.label + ": " + row.shownValue + (row.field == .condition && !flaws.isEmpty ? ". " + T("factpick.flaws", flaws) : "")
                            + (FactPick.because(row.field, analysis: analysis, value: row.value).map { ". " + $0 } ?? ""))
        .accessibilityValue(row.isConfirmed ? T("check.ok") : T("check.tap"))
        .accessibilityHint(T("factpick.hint"))
    }
}
