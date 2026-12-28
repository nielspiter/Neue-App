import SwiftUI
import PhotoCore

/// Leitfäden für Antiquitäten: geprüftes Grundwissen auf dem Gerät, ohne Internet und ohne KI.
struct AntiqueGuide: Identifiable, Hashable {
    let id: String
    let symbol: String

    var title: String { T("guide.\(id).title") }
    var short: String { T("guide.\(id).short") }
    var sections: [(heading: String, body: String)] {
        // Beim Klären steht „So gehst du vor“ (4) nach den Ausgrabungsfunden (5).
        (id == "clear" ? [1, 2, 3, 5, 4] : [1, 2, 3, 4]).map { (T("guide.\(id).s\($0).h"), T("guide.\(id).s\($0).b")) }
    }

    static func == (lhs: AntiqueGuide, rhs: AntiqueGuide) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    /// Vor dem Verkauf klären: geschützte Arten, Waffen, Zeichen verbotener Organisationen, Ausgrabungsfunde und Kulturgut.
    static let clear = AntiqueGuide(id: "clear", symbol: "checkmark.shield")

    static let all: [AntiqueGuide] = [
        AntiqueGuide(id: "photo", symbol: "camera"),
        AntiqueGuide(id: "marks", symbol: "seal"),
        AntiqueGuide(id: "porcelain", symbol: "cup.and.saucer"),
        AntiqueGuide(id: "silver", symbol: "fork.knife"),
        AntiqueGuide(id: "copies", symbol: "doc.on.doc"),
        AntiqueGuide(id: "care", symbol: "hand.raised"),
        AntiqueGuide(id: "selling", symbol: "arrow.triangle.branch"),
        clear
    ]
}

struct AntiqueGuidesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(spacing: 0) {
                    ForEach(AntiqueGuide.all) { guide in
                        NavigationLink { AntiqueGuideDetail(guide: guide) } label: { InvZeile(title: guide.title) }
                            .buttonStyle(.plain)
                    }
                }
                Text(T("guide.footer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 24)
        }
        .background(Inv.paper.ignoresSafeArea())
        .solidHeader()
        .navigationTitle(T("guide.list.title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AntiqueGuideDetail: View {
    let guide: AntiqueGuide

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(guide.title).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                        .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                    Text(guide.short).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(Array(guide.sections.enumerated()), id: \.offset) { _, section in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(section.heading).font(InvFont.head(20, relativeTo: .title3)).foregroundStyle(Inv.ink)
                            .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
                        Text(section.body).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Text(T("guide.footer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 24)
        }
        .background(Inv.paper.ignoresSafeArea())
        .solidHeader()
        .navigationBarTitleDisplayMode(.inline)
    }
}
