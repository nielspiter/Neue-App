import SwiftUI
import PhotoCore

/// Lebensmittel-Liste zum Nachschlagen: Suche, Bereiche, Ampel mit kurzer Begründung. Immer frei, ohne Internet.
struct LexiconView: View {
    @State private var query = ""
    @State private var category: LexiconEntry.Category?

    let onScan: () -> Void

    /// Medikamente und Ähnliches: weder Treffer aus der Liste noch der Rat, es zu fotografieren.
    private var isRemedy: Bool { Remedies.isRemedy(typing: query) }
    private var results: [LexiconEntry] { isRemedy ? [] : Lexicon.search(query, in: category) }

    var body: some View {
        Group {
            List {
                if Lexicon.isExpired() {
                    Label(T("lexicon.expired"), systemImage: "calendar.badge.exclamationmark")
                        .font(Pass.body(15, bold: true))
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
                            VerdictDot(verdict: entry.verdict, size: 18)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(entry.name).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                                Text(entry.detail).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.ink)
                                if let question = entry.question {
                                    Text(T("lexicon.depends") + " " + question)
                                        .font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(entry.verdict.color)
                                }
                                Text(entry.sourceText).font(Pass.caption).foregroundStyle(Pass.mute)
                            }
                        }
                        .padding(.vertical, 4)
                        .accessibilityElement(children: .combine)
                    }
                    if isRemedy {
                        RemedyNote().padding(.vertical, 6)
                    } else if results.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("lexicon.none")).font(Pass.body(16))
                            Button(T("lexicon.scan"), action: onScan).buttonStyle(PassButtonStyle(height: 50))
                        }
                        .padding(.vertical, 6)
                    }
                } footer: {
                    BauchSourceNote().padding(.top, 8)
                }
                if !isRemedy {
                    Section {
                        Button(action: onScan) {
                            Label(T("lexicon.scan"), systemImage: "camera.fill")
                        }
                    }
                }
            }
            .passBackground()
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(T("tool.lexicon"))
            .searchable(text: $query, prompt: T("lexicon.search"))
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                chip(nil, title: T("lexicon.all"))
                ForEach(LexiconEntry.Category.allCases) { item in
                    chip(item, title: T("cat.\(item.rawValue)"))
                }
            }
            .padding(.horizontal, 16)
        }
        .scrollIndicators(.hidden)
    }

    private func chip(_ value: LexiconEntry.Category?, title: String) -> some View {
        let selected = category == value
        return Button {
            withAnimation(.snappy) { category = value }
        } label: {
            Text(title)
                .font(Pass.body(15, bold: true, relativeTo: .subheadline))
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .foregroundStyle(selected ? Pass.onButton : Pass.ink)
                .background(selected ? Pass.button : Pass.field, in: PassPill())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
