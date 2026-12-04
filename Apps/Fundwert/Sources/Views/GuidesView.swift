import SwiftUI
import PhotoCore

/// Leitfäden für Antiquitäten: geprüftes Grundwissen auf dem Gerät, ohne Internet und ohne KI.
struct AntiqueGuide: Identifiable, Hashable {
    let id: String
    let symbol: String

    var title: String { T("guide.\(id).title") }
    var short: String { T("guide.\(id).short") }
    var sections: [(heading: String, body: String)] {
        (1...4).map { (T("guide.\(id).s\($0).h"), T("guide.\(id).s\($0).b")) }
    }

    static func == (lhs: AntiqueGuide, rhs: AntiqueGuide) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    static let all: [AntiqueGuide] = [
        AntiqueGuide(id: "photo", symbol: "camera"),
        AntiqueGuide(id: "marks", symbol: "seal"),
        AntiqueGuide(id: "porcelain", symbol: "cup.and.saucer"),
        AntiqueGuide(id: "silver", symbol: "fork.knife"),
        AntiqueGuide(id: "copies", symbol: "doc.on.doc"),
        AntiqueGuide(id: "care", symbol: "hand.raised"),
        AntiqueGuide(id: "selling", symbol: "arrow.triangle.branch")
    ]
}

struct AntiqueGuidesView: View {
    @Environment(\.theme) private var theme

    var body: some View {
        List {
            Section {
                ForEach(AntiqueGuide.all) { guide in
                    NavigationLink { AntiqueGuideDetail(guide: guide) } label: {
                        HStack(spacing: 12) {
                            Image(systemName: guide.symbol).foregroundStyle(theme.accent).frame(width: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(guide.title).font(theme.font(.body, weight: .semibold))
                                Text(guide.short).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            } header: {
                Text(T("guide.list.lead")).textCase(nil)
            } footer: {
                Text(T("guide.footer"))
            }
        }
        .scrollContentBackground(.hidden)
        .screenBackground()
        .solidHeader()
        .navigationTitle(T("guide.list.title"))
        .hidesShellScanButton()
    }
}

struct AntiqueGuideDetail: View {
    @Environment(\.theme) private var theme
    let guide: AntiqueGuide

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Label(guide.short, systemImage: guide.symbol)
                    .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                ForEach(Array(guide.sections.enumerated()), id: \.offset) { _, section in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(section.heading).font(theme.font(.headline, weight: .semibold))
                            .accessibilityAddTraits(.isHeader)
                        Text(section.body).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Text(T("guide.footer")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
        }
        .screenBackground()
        .solidHeader()
        .navigationTitle(guide.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
