import SwiftUI
import PhotoCore

/// Geprüftes Inserat: Angaben bestätigen, dann je Plattform Titel und Text kopieren (Pilot, docs/KOMPROMISS.md).
struct ListingCheckCard: View {
    @Environment(\.theme) private var theme
    let analysis: ResaleAnalysis
    /// Preis im Inserat, oder `nil`, wenn die Preis-Schätzung ausgeschaltet ist.
    let price: Double?
    let canCorrect: Bool
    let onChange: () -> Void
    /// Wird beim ersten Kopieren aufgerufen (Teil ablegen, Zeitpunkt merken).
    let onCopied: () -> Void

    @State private var confirmed: Set<String> = []
    @State private var platform: ListingPlatform
    @State private var copied: String?

    init(analysis: ResaleAnalysis, price: Double?, canCorrect: Bool, onChange: @escaping () -> Void, onCopied: @escaping () -> Void) {
        self.analysis = analysis
        self.price = price
        self.canCorrect = canCorrect
        self.onChange = onChange
        self.onCopied = onCopied
        _platform = State(initialValue: ListingPlatform(rawValue: analysis.bestMarket) ?? .vinted)
    }

    private var facts: [CheckedFact] { Selling.factsToConfirm(analysis) }
    private var allConfirmed: Bool { facts.allSatisfy { confirmed.contains($0.id) } }

    var body: some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Label(T("check.title"), systemImage: "checklist")
                    .font(theme.heading(.headline))
                Text(T("check.body")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(facts) { fact in
                    factRow(fact)
                }
                if canCorrect {
                    Button {
                        onChange()
                    } label: {
                        Label(T("check.change"), systemImage: "pencil")
                            .font(theme.font(.subheadline, weight: .semibold))
                    }
                    .tint(theme.accent)
                }
                Divider()
                Picker(T("check.platform"), selection: $platform) {
                    ForEach(ListingPlatform.allCases) { Text($0.name).tag($0) }
                }
                .pickerStyle(.segmented)
                let text = Selling.listing(analysis, for: platform, price: price)
                copyBlock(label: T("plan.listing.title"), text: text.title)
                copyBlock(label: T("plan.listing.text"), text: text.text)
                if !allConfirmed {
                    Label(T("check.first"), systemImage: "hand.raised.fill")
                        .font(theme.font(.footnote, weight: .medium)).foregroundStyle(.orange)
                }
                if let copied {
                    Text(copied).font(theme.font(.footnote, weight: .semibold)).foregroundStyle(theme.accent)
                }
            }
        }
    }

    private func factRow(_ fact: CheckedFact) -> some View {
        let isOn = confirmed.contains(fact.id)
        return Button {
            Haptics.tick()
            if isOn { confirmed.remove(fact.id) } else { confirmed.insert(fact.id) }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? Color.green : Color.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(fact.label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    Text(fact.value).font(theme.font(.body)).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Text(isOn ? T("check.ok") : T("check.tap")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(fact.label): \(fact.value)")
        .accessibilityValue(isOn ? T("check.ok") : T("check.tap"))
    }

    private func copyBlock(label: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                Spacer()
                Button {
                    UIPasteboard.general.string = text
                    Haptics.tick()
                    onCopied()
                    copied = T("plan.copied", label)
                    Task {
                        try? await Task.sleep(nanoseconds: 1_800_000_000)
                        copied = nil
                    }
                } label: {
                    Label(T("plan.copy"), systemImage: "doc.on.doc")
                        .font(theme.font(.caption, weight: .semibold))
                }
                .tint(theme.accent)
                .disabled(!allConfirmed)
                .accessibilityLabel(T("plan.copy.a11y", label))
            }
            Text(text)
                .font(theme.font(.subheadline))
                .foregroundStyle(allConfirmed ? .primary : .secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
