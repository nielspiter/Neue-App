import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import PhotoCore

extension View {
    /// Sicherung erstellen oder einspielen, gleich in Sammlung und Profil: Wunsch setzen, der Rest läuft hier.
    func sicherung(_ wunsch: Binding<Sicherungswunsch?>) -> some View { modifier(Sicherungsablauf(wunsch: wunsch)) }
}

enum Sicherungswunsch { case erstellen, einspielen }

private struct Sicherungsablauf: ViewModifier {
    @Binding var wunsch: Sicherungswunsch?
    @Environment(\.modelContext) private var context
    @State private var fertig: BackupItem?
    @State private var waehltDatei = false
    @State private var meldung: String?

    func body(content: Content) -> some View {
        content
            .onChange(of: wunsch) { _, neu in
                guard let neu else { return }
                wunsch = nil
                if neu == .erstellen { erstellen() } else { waehltDatei = true }
            }
            .sheet(item: $fertig, onDismiss: Ablage.clear) { item in
                BackupShareSheet(url: item.url, count: item.count).presentationDetents([.medium, .large])
            }
            .fileImporter(isPresented: $waehltDatei, allowedContentTypes: [.json], onCompletion: einspielen)
            .alert(T("backup.title"), isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
                Button(T("common.ok")) {}
            } message: {
                Text(meldung ?? "")
            }
    }

    private func erstellen() {
        do {
            // Alle Stücke sichern, auch gemerkte Flohmarkt-Funde, die nicht in der Sammlung liegen.
            let finds = try context.fetch(FetchDescriptor<Find>())
            let pieces = try context.fetch(FetchDescriptor<Piece>())
            let heirs = try context.fetch(FetchDescriptor<Heir>())
            fertig = BackupItem(url: try Backup.write(finds, pieces: pieces, heirs: heirs), count: finds.count + pieces.count)
        } catch {
            meldung = T("backup.failed")
        }
    }

    private func einspielen(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { meldung = T("backup.failed"); return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let file = try Backup.decode(Data(contentsOf: url))
            // Lässt sich die Sammlung nicht lesen, wird nichts eingespielt: Sonst käme alles doppelt.
            let existing = Set(try context.fetch(FetchDescriptor<Find>()).map(\.id))
                .union(try context.fetch(FetchDescriptor<Piece>()).map(\.id))
            let ergebnis = Backup.spieleEin(file, existing: existing, into: context)
            guard context.sichern() else { meldung = T("backup.failed"); return }
            // Auch in einer alten Sicherung können Beispiele stecken.
            Beispiel.markiere(context: context)
            meldung = ergebnis.meldung
            let erinnerungen = ergebnis.erinnerungen
            Task { await Backup.setze(erinnerungen) }
        } catch {
            meldung = T("backup.failed")
        }
    }
}

/// Die fertige Sicherungsdatei zum Ablegen in „Dateien“ oder Verschicken an sich selbst.
struct BackupShareSheet: View {
    let url: URL
    let count: Int

    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: 14) {
            Text(T("backup.ready")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(TZ("backup.ready.body", count, count)).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("backup.hint")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Inv.edge)
        .padding(.top, 12)
        .frame(maxWidth: .infinity, alignment: .topLeading) }
        .safeAreaInset(edge: .bottom) {
            KnopfLeiste { ShareLink(item: url) { Text(T("backup.save")) }.buttonStyle(.haupt) }
        }
        .background(Inv.paper.ignoresSafeArea())
    }
}

/// Fertige Sicherungsdatei (für `.sheet(item:)`).
struct BackupItem: Identifiable {
    let url: URL
    /// Zahl der Stücke in der Sicherung.
    var count = 0
    var id: String { url.path }
}
