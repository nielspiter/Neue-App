import SwiftUI
import PhotoCore

/// Ein Eintrag der Merkmal-Fibel: geprüftes Grundwissen auf dem Gerät, ohne KI.
struct GuideEntry: Identifiable, Hashable {
    let id: String
    let symbol: String

    var title: String { T("mw.guide.\(id).title") }
    var short: String { T("mw.guide.\(id).short") }
    var body: String { T("mw.guide.\(id).body") }
    var look: String { T("mw.guide.\(id).look") }

    static let all: [GuideEntry] = [
        GuideEntry(id: "dovetail", symbol: "puzzlepiece.fill"),
        GuideEntry(id: "screws", symbol: "screwdriver.fill"),
        GuideEntry(id: "boards", symbol: "square.stack.3d.up.fill"),
        GuideEntry(id: "veneer", symbol: "rectangle.stack.fill"),
        GuideEntry(id: "labels", symbol: "seal.fill"),
        GuideEntry(id: "finish", symbol: "paintbrush.fill"),
        GuideEntry(id: "reissue", symbol: "arrow.triangle.2.circlepath"),
        GuideEntry(id: "woodworm", symbol: "ant.fill"),
        GuideEntry(id: "teak", symbol: "leaf.fill")
    ]

    /// Jeden Tag ein anderer Eintrag.
    static func ofTheDay(_ date: Date = .now) -> GuideEntry {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return all[day % all.count]
    }
}

/// Merkmal-Fibel: Woran man Alter, Bauweise und Nachbauten erkennt.
struct FurnitureGuideView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(spacing: 0) {
                        ForEach(GuideEntry.all) { entry in
                            NavigationLink { GuideDetail(entry: entry) } label: { InvZeile(title: entry.title) }.buttonStyle(.plain)
                        }
                    }
                    Text(T("mw.guide.footer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Inv.edge)
                .padding(.bottom, 24)
            }
            .background(Inv.paper.ignoresSafeArea())
            .solidHeader()
            .navigationTitle(T("mw.tab.guide"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
        }
    }
}

struct GuideDetail: View {
    let entry: GuideEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(entry.title).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(entry.body).font(InvFont.text(17)).foregroundStyle(Inv.ink).fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 6) {
                    CatalogHeading(T("mw.guide.look"))
                    Text(entry.look).font(InvFont.text(17)).foregroundStyle(Inv.ink).fixedSize(horizontal: false, vertical: true)
                }
                Text(T("mw.guide.footer")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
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
