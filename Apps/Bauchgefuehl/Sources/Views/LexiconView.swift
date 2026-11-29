import SwiftUI
import PhotoCore

/// Lebensmittel-Liste zum Nachschlagen: Suche, Bereiche, Ampel mit kurzer Begründung. Immer frei, ohne Internet.
struct LexiconView: View {
    @Environment(\.theme) private var theme
    @State private var query = ""
    @State private var category: LexiconEntry.Category?

    let onScan: () -> Void

    private var results: [LexiconEntry] { Lexicon.search(query, in: category) }

    var body: some View {
        NavigationStack {
            List {
                if Lexicon.isExpired() {
                    Label(T("lexicon.expired"), systemImage: "calendar.badge.exclamationmark")
                        .font(theme.font(.footnote, weight: .semibold))
                        .foregroundStyle(Verdict.caution.color)
                }
                Section {
                    categoryPicker
                        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                        .listRowBackground(Color.clear)
                }
                Section {
                    ForEach(results) { entry in
                        HStack(alignment: .top, spacing: 12) {
                            VerdictDot(verdict: entry.verdict, size: 28)
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(entry.name).font(theme.font(.body, weight: .semibold))
                                    Spacer(minLength: 6)
                                    VerdictTag(verdict: entry.verdict)
                                }
                                Text(entry.detail)
                                    .font(theme.font(.subheadline))
                                    .foregroundStyle(.secondary)
                                if let question = entry.question {
                                    Text(T("lexicon.depends") + " " + question)
                                        .font(theme.font(.footnote, weight: .medium))
                                        .foregroundStyle(entry.verdict.color)
                                }
                                Text(entry.sourceText)
                                    .font(theme.font(.caption2))
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 4)
                        .accessibilityElement(children: .combine)
                    }
                    if results.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("lexicon.none")).font(theme.font(.subheadline))
                            Button(T("lexicon.scan"), action: onScan).buttonStyle(.primary)
                        }
                        .padding(.vertical, 6)
                    }
                } footer: {
                    BauchSourceNote().padding(.top, 8)
                }
                Section {
                    Button(action: onScan) {
                        Label(T("lexicon.scan"), systemImage: "camera.fill")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("tab.lexicon"))
            .searchable(text: $query, prompt: T("lexicon.search"))
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                chip(nil, title: T("lexicon.all"), symbol: "square.grid.2x2.fill")
                ForEach(LexiconEntry.Category.allCases) { item in
                    chip(item, title: T("cat.\(item.rawValue)"), symbol: item.symbol)
                }
            }
            .padding(.horizontal, 16)
        }
        .scrollIndicators(.hidden)
    }

    private func chip(_ value: LexiconEntry.Category?, title: String, symbol: String) -> some View {
        let selected = category == value
        return Button {
            withAnimation(.snappy) { category = value }
        } label: {
            Label(title, systemImage: symbol)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(selected ? theme.onAccent : .primary)
                .background(selected ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.cardBackground), in: Capsule())
                .overlay(Capsule().strokeBorder(Color.secondary.opacity(selected ? 0 : 0.25)))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
