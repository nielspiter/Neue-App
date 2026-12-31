import SwiftUI
import PhotoCore

/// Datei zum Teilen (Notfallmappe), erst beim Tippen erstellt.
struct SharedFile: Identifiable {
    let id = UUID()
    let url: URL
}

/// „Notfallmappe“: ein Satz, wozu sie da ist, darunter groß das Titelblatt, wie es im PDF aussieht, daneben die ersten Seiten dahinter, dann in Zeilen,
/// welche Papiere fehlen, und die Kontakte. Gratis ist die Mappe für die Familie, das steht unter dem Titelblatt; mit „Voll“ folgt die Frage, für wen sie ist. Geteilt wird erst, wenn der Nutzer das PDF erstellt und selbst wählt, wohin.
struct EmergencyView: View {
    enum Choice: Hashable {
        case recipient(EmergencyBinder.Recipient)
        case custom
    }

    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var choice: Choice = .recipient(.family)
    @State private var custom: Set<Folder> = []
    @State private var shared: SharedFile?
    @State private var editContacts = false
    @State private var showMissing = false
    /// Alle Seiten statt der ersten vier.
    @State private var showAllPages = false
    /// Fehlendes Papier, das nach dem Schließen der Liste gescannt wird.
    @State private var scanNext: DocKind?
    @State private var failed = false
    @State private var isBuilding = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var hasFull: Bool { core.purchases.hasAccess }

    /// Ohne „Voll“ gibt es nur die Mappe für die Familie (SOLL.md 11).
    private var current: Choice { hasFull ? choice : .recipient(.family) }

    private var folders: [Folder] {
        switch current {
        case .recipient(let r): return r.folders
        case .custom: return Folder.allCases.filter { custom.contains($0) }
        }
    }

    /// Mappen der Auswahl, in denen wirklich etwas liegt.
    private var sections: [EmergencyBinder.Section] { EmergencyBinder.sections(for: folders, in: store.docs) }

    private var plan: EmergencyBinder.Plan {
        let contacts = store.index.contacts
        return EmergencyBinder.plan(sections: sections, hasContacts: !contacts.isEmpty,
                                    contactPages: EmergencyBinder.contactPages(contacts).count) { $0.pageCount }
    }

    private var household: String {
        store.index.household.isEmpty ? "" : T("me.householdNamed", store.index.household)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(title: T("tab.emergency"))
                Text(purpose).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                overview.padding(.top, isLarge ? 14 : 20)
                // Bei sehr großer Schrift gleich hier: So steht der Knopf ohne Rollen ganz auf dem Bildschirm.
                if isLarge, !hasFull { bottom.padding(.top, 16) }
                rows.padding(.top, isLarge ? 20 : 12)
                if hasFull {
                    SectionLabel(title: T("emergency.forWhom")).padding(.top, 24)
                    options.padding(.top, 4)
                }
                if current == .custom {
                    SectionLabel(title: T("emergency.whatInside")).padding(.top, 24)
                    customPicker.padding(.top, 4)
                }
                if isLarge, hasFull { bottom.padding(.top, 20) }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .bottomButton(isPinned: !isLarge) { bottom.padding(.bottom, 12) }
        .background(Palette.paper.ignoresSafeArea())
        .sheet(item: $shared, onDismiss: EmergencyBinder.clear) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
        .sheet(isPresented: $editContacts) { ContactsEditor().holdsIncoming().dynamicTypeSize(...Typo.largest) }
        .sheet(isPresented: $showMissing, onDismiss: scanChosen) {
            MissingPapers(folders: folders) { kind in
                scanNext = kind
                showMissing = false
            }
            .holdsIncoming()
            .dynamicTypeSize(...Typo.largest)
        }
        .holdsIncoming(when: shared != nil || failed)
        .alert(T("emergency.failed"), isPresented: $failed) { Button(T("common.close"), role: .cancel) {} }
    }

    // MARK: Oben

    /// Wozu die Mappe da ist, in einem Satz.
    private var purpose: String { current == .recipient(.family) ? T("emergency.purpose.family") : T("emergency.purpose") }

    @ViewBuilder private var overview: some View {
        let plan = self.plan
        if sections.isEmpty {
            Text(T("emergency.nothing")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
        } else if isLarge {
            summary(plan)
        } else {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: PageFit.gutter) {
                    BinderCover(title: T("emergency.pdf.titlePlain"), household: household, plan: plan, width: fit.cover)
                    pages
                }
                summary(plan)
            }
        }
    }

    private var pageItems: Int { sections.reduce(0) { $0 + $1.docs.count } + (store.index.contacts.isEmpty ? 0 : 1) }

    /// So viele Seiten stehen neben dem Titelblatt; die letzte nennt, wie viele noch folgen.
    private static let firstPages = 4
    private var isShort: Bool { pageItems > Self.firstPages && !showAllPages }

    /// Titelblatt und Seiten enden unten auf einer Linie. Zuerst ist das Titelblatt groß genug zum Lesen; sind alle Seiten zu sehen, wird es
    /// kleiner, und ab 13 Papieren wird geblättert.
    private var fit: PageFit {
        let count = isShort ? Self.firstPages : min(pageItems, 12)
        return PageFit.make(count, total: Typo.contentWidth, widest: (Typo.contentWidth * (count > Self.firstPages ? 0.39 : 0.476)).rounded())
    }

    /// „Familie, 6 Seiten“. Mit „Voll“ steht die Auswahl darunter, dann hier nur die Zahl. Was hineinkommt, nennt das Titelblatt.
    private func summary(_ plan: EmergencyBinder.Plan) -> some View {
        let pages = T("doc.pages", count: plan.totalPages).replacingOccurrences(of: " ", with: "\u{00A0}")
        let text = hasFull ? pages : option(.family).title + ", " + pages
        return Text(text).font(Typo.fitting(text, 19, .semibold, .title3, inset: 40)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Was hinter dem Titelblatt kommt, daneben und höchstens so hoch wie dieses: jede Seite ganz, so groß wie es geht. Ein Tipp öffnet das
    /// Papier. Zuerst sind es vier; ein Tipp auf „+2“ zeigt alle. Erst ab 13 Papieren wird geblättert, sonst wären sie zu klein zum Antippen.
    @ViewBuilder private var pages: some View {
        let docs = sections.flatMap(\.docs)
        let fit = self.fit
        if isShort {
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(fit.width), spacing: PageFit.gap), count: fit.columns), alignment: .leading,
                      spacing: PageFit.gap) {
                pageTiles(Array(docs.prefix(Self.firstPages - 1)), width: fit.width, hasContacts: false)
                morePages(docs, width: fit.width)
            }
            .frame(width: Typo.contentWidth - fit.cover - PageFit.gutter, alignment: .topLeading)
        } else if pageItems <= 12 {
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(fit.width), spacing: PageFit.gap), count: fit.columns), alignment: .leading,
                      spacing: PageFit.gap) {
                pageTiles(docs, width: fit.width)
            }
            .frame(width: Typo.contentWidth - fit.cover - PageFit.gutter, alignment: .topLeading)
        } else {
            let height = fit.width * Paper.ratio, rows = fit.rows
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHGrid(rows: Array(repeating: GridItem(.fixed(height), spacing: PageFit.gap), count: rows), alignment: .top,
                          spacing: PageFit.gap) {
                    pageTiles(docs, width: fit.width)
                }
                .padding(.leading, 2).padding(.trailing, 20)
                .padding(.vertical, 6)
            }
            // Rund um die Seiten bleibt Platz für ihren Schatten.
            .frame(height: CGFloat(rows) * height + CGFloat(rows - 1) * PageFit.gap + 12)
            .padding(.vertical, -6)
            .padding(.trailing, -20)
        }
    }

    /// Die vierte Seite, darauf „+2“: Ein Tipp zeigt alle.
    private func morePages(_ docs: [Doc], width: CGFloat) -> some View {
        let more = pageItems - Self.firstPages + 1
        return Button { withAnimation(.easeOut(duration: 0.2)) { showAllPages = true } } label: {
            // Mehr als vier Seiten heißt: mindestens vier Papiere, denn die Kontakte zählen als eine.
            PageMini(url: store.pdfURL(for: docs[Self.firstPages - 1]), width: width, radius: 4, isStack: true)
            .overlay {
                // Auf Papier: im Dunkeln dieselben Farben.
                Text(verbatim: "+\(more)").font(Typo.capped(22, limit: 30, .semibold, .title3)).foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .onPaper()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("archive.all", pageItems) + ", " + T("doc.pages", count: plan.totalPages))
        .accessibilityIdentifier("allPages")
    }

    @ViewBuilder private func pageTiles(_ docs: [Doc], width: CGFloat, hasContacts: Bool = true) -> some View {
        let contacts = store.index.contacts
        ForEach(docs) { doc in
            Button { nav.openDoc = doc } label: {
                pageStack(doc.pageCount, width: width) {
                    // Hier geht es um die Seiten des PDFs: Auch Ausweise liegen auf ihrem ganzen Bogen.
                    PageMini(url: store.pdfURL(for: doc), width: width, radius: 4, isStack: true)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(doc.pageCount > 1 ? doc.title + ", " + T("doc.pages", count: doc.pageCount) : doc.title)
        }
        if hasContacts, !contacts.isEmpty {
            Button { editContacts = true } label: {
                pageStack(EmergencyBinder.contactPages(contacts).count, width: width) { ContactMini(contacts: contacts, width: width) }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("emergency.pdf.contacts"))
        }
    }

    /// Mehrere Seiten: Hinter der ersten schaut der Rand der nächsten hervor. Wie viele es zusammen sind, steht darunter.
    private func pageStack<Page: View>(_ count: Int, width: CGFloat, @ViewBuilder _ page: () -> Page) -> some View {
        page()
            .background {
                if count > 1 {
                    Color.white.frame(width: width, height: width * Paper.ratio).paperSheet(4, isMini: true).offset(x: 3, y: 3)
                }
            }
            .contentShape(Rectangle())
    }

    /// Was noch fehlt (mit dem Weg zum Scannen), die Kontakte und, ohne „Voll“, die weiteren Empfänger.
    private var rows: some View {
        let missing = store.missingKinds(in: folders)
        let contacts = store.index.contacts.count
        return VStack(spacing: 0) {
            // Solange gar nichts abgelegt ist, fehlt auch nichts.
            if !missing.isEmpty, !store.docs.isEmpty {
                Button { showMissing = true } label: {
                    ValueRow(title: T("emergency.missing", count: missing.count), hint: missing.map(\.title).joined(separator: ", "), hintLines: 2)
                }
                .accessibilityIdentifier("missingPapers")
            }
            Button { editContacts = true } label: {
                ValueRow(title: contacts == 0 ? T("emergency.addContacts") : T("emergency.editContacts", count: contacts))
            }
            .accessibilityIdentifier("editContacts")
            if !hasFull { lockedRow }
        }
        .buttonStyle(.plain)
    }

    // MARK: Für wen

    private struct Option: Identifiable {
        let choice: Choice
        let title: String
        let detail: String
        var id: Choice { choice }
    }

    private var others: [Option] {
        let ready = EmergencyBinder.Recipient.allCases.filter { $0 != .family }.map(option)
        return ready + [Option(choice: .custom, title: T("emergency.custom"), detail: T("emergency.custom.detail"))]
    }

    private func option(_ r: EmergencyBinder.Recipient) -> Option {
        Option(choice: .recipient(r), title: r.title, detail: r.folders.map(\.title).joined(separator: ", "))
    }

    private var options: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(([option(.family)] + others).enumerated()), id: \.element.id) { i, item in
                optionRow(item).overlay(alignment: .top) { if i > 0 { Hairline().padding(.leading, isLarge ? 0 : 38) } }
            }
        }
    }

    /// Ohne „Voll“ stehen die weiteren Empfänger in einer Zeile, die zur Bezahlseite führt.
    private var lockedRow: some View {
        let title = T("emergency.moreWithFull", AppBrand.displayName)
        return Button { core.isPaywallPresented = true } label: {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(Typo.fitting(title, 17, .medium, inset: isLarge ? 130 : 110)).foregroundStyle(Palette.ink)
                    Text(others.map(\.title).joined(separator: ", ")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "lock").font(.system(size: isLarge ? 24 : 15, weight: .medium)).foregroundStyle(Palette.sub)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .overlay(alignment: .top) { Hairline() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("moreRecipients")
    }

    private func optionRow(_ item: Option) -> some View {
        let isOn = current == item.choice
        return Button {
            guard !isOn else { return }
            Haptics.tick()
            choice = item.choice
        } label: {
            HStack(spacing: 14) {
                RadioMark(on: isOn)
                VStack(alignment: .leading, spacing: 0) {
                    Text(item.title).font(Typo.fitting(item.title, 17, .medium, inset: isLarge ? 90 : 80)).foregroundStyle(Palette.ink)
                    Text(item.detail).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Mappen selbst wählen: Kästchen, Mappe, die ersten Papiere darin, Anzahl.
    private var customPicker: some View {
        VStack(spacing: 0) {
            ForEach(Array(Folder.allCases.enumerated()), id: \.element.id) { i, folder in
                customRow(folder).overlay(alignment: .top) { if i > 0 { Hairline() } }
            }
        }
    }

    private func customRow(_ folder: Folder) -> some View {
        let isOn = custom.contains(folder)
        let docs = store.docs(in: folder)
        return Button {
            Haptics.tick()
            if isOn { custom.remove(folder) } else { custom.insert(folder) }
        } label: {
            HStack(spacing: 14) {
                Image(systemName: isOn ? "checkmark.square.fill" : "square").font(.system(size: isLarge ? 32 : 23))
                    .foregroundStyle(isOn ? Palette.ink : Palette.empty)
                VStack(alignment: .leading, spacing: 0) {
                    Text(folder.title).font(Typo.fitting(folder.title, 17, .medium, inset: 110)).foregroundStyle(Palette.ink)
                    if !docs.isEmpty {
                        Text(docs.prefix(2).map(\.title).joined(separator: ", "))
                            .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                            .lineLimit(isLarge ? nil : 1)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Text("\(docs.count)").font(Typo.text(15, .regular, .subheadline).monospacedDigit()).foregroundStyle(Palette.sub)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 58)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(folder.title + ", " + T("me.papers", count: docs.count))
        .accessibilityAddTraits(isOn ? AccessibilityTraits([.isButton, .isSelected]) : AccessibilityTraits.isButton)
    }

    // MARK: Unten

    private var bottom: some View {
        Button(isBuilding ? T("emergency.creating") : T("emergency.create"), action: share)
            .buttonStyle(.slab)
            .disabled(isBuilding || sections.isEmpty)
            .accessibilityIdentifier("shareEmergency")
    }

    private func scanChosen() {
        guard let kind = scanNext else { return }
        scanNext = nil
        nav.scanMissing(kind)
    }

    /// Erstellt das PDF erst jetzt, legt es kurz in den Zwischenspeicher der App und öffnet das Teilen-Menü.
    private func share() {
        let title = T("emergency.pdf.titlePlain"), household = self.household
        let sections = self.sections, contacts = store.index.contacts, root = store.root
        isBuilding = true
        Task {
            let url = await Task.detached(priority: .userInitiated) {
                try? EmergencyBinder.write(title: title, household: household, sections: sections, contacts: contacts) {
                    root.appendingPathComponent($0.fileName)
                }
            }.value
            isBuilding = false
            guard let url else {
                failed = true
                return
            }
            shared = SharedFile(url: url)
            core.notePositiveMoment()
        }
    }
}

/// Titelblatt und daneben `count` ganze Seiten, beide unten auf einer Linie.
struct PageFit: Equatable {
    static let gap: CGFloat = 10
    /// Abstand zwischen Titelblatt und Seiten.
    static let gutter: CGFloat = 14
    let cover: CGFloat
    let columns: Int
    let rows: Int
    let width: CGFloat

    /// Die größten Seiten, bei denen das Titelblatt noch deutlich größer bleibt; es wird höchstens `widest` breit.
    static func make(_ count: Int, total: CGFloat, widest: CGFloat) -> PageFit {
        let count = max(count, 1), most = min(count, 4)
        var best = PageFit(cover: widest, columns: count, rows: 1, width: 0)
        for rows in 1...most {
            let columns = (count + rows - 1) / rows
            let share = CGFloat(rows) / CGFloat(columns)
            let free = total - gutter - CGFloat(columns - 1) * gap
            // Die Lücken zwischen den Reihen, umgerechnet in Breite.
            let lost = CGFloat(rows - 1) * gap / Paper.ratio
            // So breit, dass die Reihen genau so hoch sind wie das Titelblatt.
            let cover = min(widest, (share * free + lost) / (1 + share))
            let width = (cover - lost) / CGFloat(rows)
            guard cover >= widest * 0.87 || rows == most, width > best.width else { continue }
            best = PageFit(cover: cover, columns: columns, rows: rows, width: width)
        }
        return best
    }
}

/// Das Titelblatt als kleines Bild, gezeichnet wie die erste Seite des PDFs.
private struct BinderCover: View {
    let title: String
    let household: String
    let plan: EmergencyBinder.Plan
    let width: CGFloat

    var body: some View {
        let data = EmergencyBinder.cover(title: title, household: household, date: AppClock.now, plan: plan)
        PageMini(source: .draft(data), width: width, radius: 6)
            // Gleich lange PDFs mit anderem Inhalt: Der Inhalt entscheidet, ob neu gezeichnet wird.
            .id(household + plan.entries.map { "\($0.page)\($0.title)" }.joined(separator: "|"))
    }
}

private struct ContactMini: View {
    let contacts: [String]
    let width: CGFloat

    var body: some View {
        PageMini(source: .draft(EmergencyBinder.contactSheet(contacts)), width: width).id(contacts)
    }
}

/// Was in den gewählten Mappen noch fehlt, mit dem Weg zum Scannen gleich daneben.
struct MissingPapers: View {
    let folders: [Folder]
    let onScan: (DocKind) -> Void
    @Environment(DocStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    private var open: [Folder] { folders.filter { !store.completeness(of: $0).missing.isEmpty } }

    var body: some View {
        let count = store.missingKinds(in: folders).count
        VStack(alignment: .leading, spacing: 0) {
            Button { dismiss() } label: { RoundLabel(glyph: .close) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
                .padding(.top, 16).padding(.bottom, 4)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("emergency.missing", count: count)).font(Typo.title(for: T("emergency.missing", count: count))).tracking(-0.5)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 6)
                    Text(T("emergency.missing.body")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 6)
                    ForEach(open) { folder in
                        SectionLabel(title: folder.title).padding(.top, 26).padding(.bottom, 4)
                        ForEach(store.completeness(of: folder).missing) { kind in row(kind) }
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.paper.ignoresSafeArea())
        .onChange(of: count) { _, left in if left == 0 { dismiss() } }
    }

    private func row(_ kind: DocKind) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            VStack(alignment: .leading, spacing: 0) {
                Text(kind.title).font(Typo.fitting(kind.title, 17, .medium, inset: isLarge ? 40 : 180)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button { store.toggleDismissed(kind) } label: {
                    Text(T("check.markNotNeeded")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("check.markNotNeeded") + ": " + kind.title)
            }
            if !isLarge { Spacer(minLength: 0) }
            Button { onScan(kind) } label: {
                HStack(spacing: 7) {
                    GlyphView(glyph: .scan, size: 18, weight: 2)
                    Text(T("tab.scan"))
                }
            }
            .buttonStyle(.pill)
            .accessibilityLabel(T("tab.scan") + ": " + kind.title)
        }
        .padding(.top, 12).padding(.bottom, isLarge ? 12 : 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Hairline() }
    }
}

/// Kontaktblatt der Notfallmappe (eine Zeile je Kontakt).
struct ContactsEditor: View {
    @Environment(DocStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("contacts.hint")).font(Typo.text(15)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                TextEditor(text: $text)
                    .font(Typo.text(16))
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .surfaceBox(16)
            }
            .padding(20)
            .background(Palette.paper.ignoresSafeArea())
            .tint(Palette.ink)
            .navigationTitle(T("emergency.pdf.contacts"))
            .navigationBarTitleDisplayMode(.inline)
            .keepsDraft(text != store.index.contacts.joined(separator: "\n"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        if store.setContacts(text.components(separatedBy: .newlines)) {
                            dismiss()
                        } else {
                            // Das Blatt bleibt mit dem Getippten offen und sagt es selbst.
                            store.saveFailed = false
                            saveFailed = true
                        }
                    }
                }
            }
        }
        .alert(T("store.saveFailed"), isPresented: $saveFailed) { Button(T("common.close"), role: .cancel) {} }
        .onAppear { text = store.index.contacts.joined(separator: "\n") }
    }
}

/// Teilen-Menü von iOS (Mail, AirDrop, Dateien, Drucken …).
struct ActivitySheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
