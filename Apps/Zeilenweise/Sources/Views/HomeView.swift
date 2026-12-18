import SwiftUI
import SwiftData
import PhotoCore

/// Start „Lesen“ (Platz 1, Entwurf 1-2): zuletzt gelesene Seite mit Lesbarkeits-Lineal, drei Zeilen mit Bildstreifen,
/// „Weiterlesen ab Zeile …“ und darunter die Personen-Reiter mit einer kurzen Liste (keine leere Fläche).
struct HomeView: View {
    @Query(sort: \SavedDocument.lastOpened, order: .reverse) private var documents: [SavedDocument]
    let onScan: () -> Void
    @State private var person = ""
    @State private var preview: (id: PersistentIdentifier, cache: StripCache)?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("ManuLinea").font(Typo.caps(22)).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                        Spacer()
                        if let last = documents.first {
                            Text(T("home.lastRead", last.lastOpened.formatted(.relative(presentation: .named).locale(AppLang.locale))))
                                .font(Typo.mono(14, .caption)).foregroundStyle(Ink.muted).lineLimit(1)
                        }
                    }
                    if let last = documents.first, let reading = last.reading {
                        lastRead(last, reading)
                    } else {
                        firstVisit
                    }
                    shelf
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, StyleMetrics.floatingClearance)
            }
            .deskBackground()
            .toolbar(.hidden, for: .navigationBar)
            .task(id: documents.first?.persistentModelID) {
                if let last = documents.first { preview = (last.persistentModelID, StripCache(pages: last.images)) }
            }
            .navigationDestination(for: SavedDocument.self) { DocumentScreen(document: $0) }
            .navigationDestination(for: String.self) { _ in DemoReadingScreen() }
        }
    }

    private func lastRead(_ document: SavedDocument, _ reading: HandwritingReading) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(document.title).font(Typo.bold(30, .title)).foregroundStyle(Ink.text)
            Text([document.person, reading.approximateYear, reading.scriptName].filter { !$0.isEmpty }.joined(separator: " · "))
                .font(Typo.small).foregroundStyle(Ink.muted)
            LegibilityRuler(lines: reading.lines, current: document.lastLine)
            RulerLegend(lines: reading.lines)
            let lines = Self.window(reading.lines, around: document.lastLine)
            VStack(alignment: .leading, spacing: 12) {
                ForEach(lines) { line in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(line.line)").font(Typo.monoSmall).foregroundStyle(Ink.muted).frame(minWidth: 20, alignment: .trailing).padding(.top, 10)
                        VStack(alignment: .leading, spacing: 4) {
                            LineStrip(image: preview?.id == document.persistentModelID ? preview?.cache.strip(for: line) : nil, height: 38)
                            MarkedLineText(text: Readings.apply(line.modern, line: line, chosen: document.chosenReadings),
                                           words: line.uncertainWords.filter { document.chosenReadings[Readings.key(line, $0)] == nil },
                                           font: Typo.reading)
                            if !line.uncertainWords.isEmpty {
                                Text(T("reading.readings", line.uncertainWords.reduce(0) { $0 + max(1, $1.readings.count) }))
                                    .font(Typo.monoSmall).foregroundStyle(Ink.unsure)
                            }
                        }
                    }
                }
            }
            .padding(.top, 4)
            NavigationLink(value: document) {
                HStack {
                    Text(T("home.continue", document.lastLine)).font(Typo.bold(18))
                    Spacer()
                    Image(systemName: "arrow.right")
                }
                .foregroundStyle(Ink.text)
                .padding(.horizontal, 16)
                .frame(minHeight: 54)
                .background(Ink.tint, in: Capsule())
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }


    /// Drei Zeilen rund um die zuletzt gelesene Zeile.
    static func window(_ lines: [ReadLine], around current: Int) -> [ReadLine] {
        guard !lines.isEmpty else { return [] }
        let index = lines.firstIndex { $0.line >= current } ?? lines.count - 1
        let start = max(0, min(index - 1, lines.count - 3))
        return Array(lines[start..<min(lines.count, start + 3)])
    }

    /// Erster Besuch: Beispiel zeigen statt leerer Fläche.
    private var firstVisit: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("home.empty.title")).font(Typo.bold(30, .title)).foregroundStyle(Ink.text)
            Text(T("home.empty.body", AppRecipe.freePages)).font(Typo.body).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true)
            if let demo = UIImage(named: "demo-feldpost.jpg") {
                LineStrip(image: LineGeometry.strip(of: demo, top: 0.299, bottom: 0.381), height: 42)
                Text(T("home.empty.sample")).font(Typo.reading).foregroundStyle(Ink.text)
                Text(T("home.empty.sample.translation")).font(Typo.italic(18)).foregroundStyle(Ink.translation)
            }
            Button(action: onScan) {
                Label(T("home.empty.scan"), systemImage: "text.viewfinder").frame(maxWidth: .infinity)
            }
            .buttonStyle(BlockButtonStyle(filled: true))
            NavigationLink(value: "demo") {
                Text(T("home.empty.demo")).frame(maxWidth: .infinity)
            }
            .buttonStyle(BlockButtonStyle())
        }
    }

    @ViewBuilder private var shelf: some View {
        let people = Folder.people(documents)
        if !people.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                IndexTabs(titles: people, selection: Binding(get: { person.isEmpty ? people[0] : person }, set: { person = $0 }))
                VStack(spacing: 0) {
                    ForEach(Folder.documents(of: person.isEmpty ? people[0] : person, in: documents).prefix(4)) { document in
                        NavigationLink(value: document) {
                            HStack(spacing: 10) {
                                KindMark(kind: document.reading?.documentKind ?? "other")
                                Text(document.title).font(Typo.body).foregroundStyle(Ink.text).lineLimit(2)
                                Spacer(minLength: 8)
                                Text(document.reading?.approximateYear ?? "").font(Typo.mono(15)).foregroundStyle(Ink.text)
                            }
                            .padding(.horizontal, 14)
                            .frame(minHeight: 50)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Rectangle().fill(Ink.hair).frame(height: 1).padding(.horizontal, 14)
                    }
                }
                .sheetBox()
            }
            .padding(.top, 8)
        }
    }
}

/// Personen und ihre Seiten in der Mappe.
enum Folder {
    /// Reiter: Personen nach Anzahl der Seiten, Seiten ohne Person unter „Ohne Person“ am Ende.
    static func people(_ documents: [SavedDocument]) -> [String] {
        var counts: [String: Int] = [:]
        for document in documents { counts[name(of: document), default: 0] += 1 }
        let unnamed = T("folder.noPerson")
        return counts.keys.sorted { a, b in
            if (a == unnamed) != (b == unnamed) { return b == unnamed }
            return counts[a, default: 0] != counts[b, default: 0] ? counts[a, default: 0] > counts[b, default: 0] : a < b
        }
    }

    static func name(of document: SavedDocument) -> String {
        document.person.trimmingCharacters(in: .whitespaces).isEmpty ? T("folder.noPerson") : document.person
    }

    static func documents(of person: String, in documents: [SavedDocument]) -> [SavedDocument] {
        documents.filter { name(of: $0) == person }.sorted { $0.createdAt > $1.createdAt }
    }
}

/// Eine Seite aus der Mappe: Lesung zeilenweise, Person ändern, löschen.
struct DocumentScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var document: SavedDocument
    @State private var renaming = false
    @State private var newPerson = ""
    @State private var confirmDelete = false

    var body: some View {
        Group {
            if let reading = document.reading {
                ReadingView(reading: reading, images: document.images, isDemo: false, document: document, target: document.targetLanguage)
            } else {
                Text(T("doc.broken")).font(Typo.body).padding()
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(T("doc.person"), systemImage: "person.crop.rectangle") { newPerson = document.person; renaming = true }
                    Button(T("doc.delete"), systemImage: "trash", role: .destructive) { confirmDelete = true }
                } label: {
                    Image(systemName: "ellipsis.circle").accessibilityLabel(T("doc.more"))
                }
            }
        }
        .alert(T("doc.person"), isPresented: $renaming) {
            TextField(T("doc.person.placeholder"), text: $newPerson)
            Button(T("common.save")) { document.person = newPerson.trimmingCharacters(in: .whitespaces); try? context.save() }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("doc.person.hint"))
        }
        .confirmationDialog(T("doc.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("doc.delete"), role: .destructive) {
                context.delete(document)
                try? context.save()
                dismiss()
            }
        }
    }
}

/// Das Beispiel „Feldpost an die Mutter“ zum Ansehen ohne Foto.
struct DemoReadingScreen: View {
    var body: some View {
        if let reading = ScreenshotSupport.demoReading() {
            ReadingView(reading: reading, images: [], isDemo: true, target: "en")
        }
    }
}
