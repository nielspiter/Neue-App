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
    @Environment(\.theme) private var theme

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(T("mw.guide.intro")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .listRowBackground(Color.clear)
                }
                Section {
                    ForEach(GuideEntry.all) { entry in
                        NavigationLink { GuideDetail(entry: entry) } label: {
                            HStack(spacing: 12) {
                                Image(systemName: entry.symbol).foregroundStyle(theme.accent).frame(width: 28)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.title).font(theme.font(.headline, weight: .semibold))
                                    Text(entry.short).font(theme.font(.footnote)).foregroundStyle(.secondary).lineLimit(2)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                } footer: {
                    Text(T("mw.guide.footer"))
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("mw.tab.guide"))
        }
    }
}

struct GuideDetail: View {
    @Environment(\.theme) private var theme
    let entry: GuideEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Image(systemName: entry.symbol).font(.system(size: 44)).foregroundStyle(theme.gradient)
                Text(entry.title).font(theme.heading(.title))
                Text(entry.body).font(theme.font(.body)).fixedSize(horizontal: false, vertical: true)
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Label(T("mw.guide.look"), systemImage: "eye").font(theme.font(.headline, weight: .bold))
                        Text(entry.look).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Text(T("mw.guide.footer")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .padding(20)
        }
        .screenBackground()
        .navigationBarTitleDisplayMode(.inline)
    }
}
