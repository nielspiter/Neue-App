import SwiftUI
import SwiftData
import UniformTypeIdentifiers

/// Unterseite „Mitjäger“: Revier als Datei weitergeben oder die Datei eines anderen einlesen. Ohne Server.
struct ShareView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @AppStorage("map.revier") private var revierRaw = ""
    @State private var importing = false
    @State private var note: String?

    private var revier: Revier? { reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("share.intro")).jk(16).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true).padding(.bottom, 16)
                JKLine()
                send
                Button { importing = true } label: { JKRow(title: T("share.open"), symbol: "square.and.arrow.down") }.buttonStyle(.plain)
                JKLine()
                if let note {
                    Text(note).jk(15).foregroundStyle(AppRecipe.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 14)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, TabStrip.reserve)
        }
        .jkSubpage(T("share.title"))
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json, .plainText, .text], onCompletion: read)
    }

    @ViewBuilder private var send: some View {
        if let revier, revier.boundary.count >= 3, let text = RevierShare.json(revier, facilities: facilities) {
            let count = RevierShare.facilities(of: revier, in: facilities).count
            ShareLink(item: BackupFile(text: text, name: "VentoMap-Revier.json"), preview: SharePreview(revier.name)) {
                JKRow(title: T("share.send"), symbol: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
            Text(T("share.what", revier.name, count)).jk(13).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 10)
        } else {
            Text(T("share.needRevier")).jk(15).foregroundStyle(AppRecipe.muted).fixedSize(horizontal: false, vertical: true).padding(.vertical, 14)
        }
        JKLine()
    }

    private func read(_ result: Result<URL, Error>) {
        let url: URL
        switch result {
        case .success(let picked): url = picked
        case .failure(let error):
            if let text = BorderFile.pickFailure(error) { note = text }
            return
        }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else {
            note = T("file.unopened")
            return
        }
        let outcome = RevierShare.importText(data, into: context)
        note = outcome.text
        // Die Karte zeigt danach das eingelesene Revier.
        if let id = outcome.revierID { revierRaw = id.uuidString }
    }
}
