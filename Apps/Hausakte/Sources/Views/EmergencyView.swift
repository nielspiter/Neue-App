import SwiftUI
import PhotoCore

/// Datei zum Teilen (Notfallmappe), erst beim Tippen erstellt.
struct SharedFile: Identifiable {
    let id = UUID()
    let url: URL
}

/// „Notfallmappe“: oben das Titelblatt, wie es im PDF aussieht, mit Seitenzahl und den Seiten dahinter, darunter die Frage, für wen
/// sie ist. „Familie“ ist vorgewählt; geteilt wird trotzdem erst, wenn der Nutzer das PDF erstellt und selbst wählt, wohin.
/// Gratis ist die Mappe für die Familie; die weiteren gehören zu „Voll“. Fehlt etwas darin, steht es neben dem Titelblatt.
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
                overview.padding(.top, 14)
                SectionLabel(title: T("emergency.forWhom")).padding(.top, 24)
                options.padding(.top, 4)
                if current == .custom {
                    SectionLabel(title: T("emergency.whatInside")).padding(.top, 24)
                    customPicker.padding(.top, 4)
                }
                if isLarge { bottom.padding(.top, 24) }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .bottomButton(isPinned: !isLarge) { bottom.padding(.bottom, 12) }
        .background(Palette.paper.ignoresSafeArea())
        .sheet(item: $shared, onDismiss: EmergencyBinder.clear) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
        .sheet(isPresented: $editContacts) { ContactsEditor().dynamicTypeSize(...Typo.largest) }
        .sheet(isPresented: $showMissing, onDismiss: scanChosen) {
            MissingPapers(folders: folders) { kind in
                scanNext = kind
                showMissing = false
            }
            .dynamicTypeSize(...Typo.largest)
        }
        .alert(T("emergency.failed"), isPresented: $failed) { Button(T("common.close"), role: .cancel) {} }
    }

    // MARK: Oben

    @ViewBuilder private var overview: some View {
        let plan = self.plan
        if sections.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("emergency.nothing")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                    .fixedSize(horizontal: false, vertical: true)
                missingButton
                contactsButton
            }
        } else if isLarge {
            VStack(alignment: .leading, spacing: 10) {
                pageCount(plan)
                missingButton
                contactsButton
            }
        } else {
            HStack(alignment: .top, spacing: 20) {
                BinderCover(title: T("emergency.pdf.titlePlain"), household: household, plan: plan, width: 160)
                VStack(alignment: .leading, spacing: 0) {
                    pageCount(plan)
                    pages(plan).padding(.top, 14)
                    Spacer(minLength: 10)
                    missingButton
                    contactsButton.padding(.top, 8)
                }
                .frame(maxWidth: .infinity, minHeight: 160 * Paper.ratio, alignment: .topLeading)
            }
        }
    }

    private func pageCount(_ plan: EmergencyBinder.Plan) -> some View {
        Text("\(plan.totalPages) " + T("emergency.pages", count: plan.totalPages)).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Was noch nicht darin ist, steht gleich neben dem Titelblatt, mit dem Weg zum Scannen.
    @ViewBuilder private var missingButton: some View {
        let missing = store.missingKinds(in: folders).count
        if missing > 0 {
            Button { showMissing = true } label: {
                HStack(spacing: 6) {
                    Text(T("emergency.missing", count: missing)).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Chevron()
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("missingPapers")
        }
    }

    /// Was hinter dem Titelblatt kommt, in einer Reihe; was nicht hineinpasst, als „+8“.
    private func pages(_ plan: EmergencyBinder.Plan) -> some View {
        let docs = sections.flatMap(\.docs)
        let contacts = store.index.contacts
        let rest = plan.totalPages - plan.tocPages
        let slots = docs.count + (contacts.isEmpty ? 0 : 1)
        let fits = slots <= 5 && rest == slots
        let shown = Array(docs.prefix(fits ? 5 : 4))
        return HStack(spacing: 6) {
            ForEach(shown) { PageMini(url: store.pdfURL(for: $0), width: 28) }
            if fits, !contacts.isEmpty { ContactMini(contacts: contacts, width: 28) }
            if !fits {
                Text("+\(rest - shown.count)").font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub).fixedSize()
            }
        }
        .accessibilityHidden(true)
    }

    private var contactsButton: some View {
        let count = store.index.contacts.count
        return Button(count == 0 ? T("emergency.addContacts") : T("emergency.editContacts", count: count)) { editContacts = true }
            .buttonStyle(.pill)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("editContacts")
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
            optionRow(option(.family))
            Hairline()
            if hasFull {
                ForEach(Array(others.enumerated()), id: \.element.id) { i, item in
                    optionRow(item).overlay(alignment: .top) { if i > 0 { Hairline().padding(.leading, isLarge ? 0 : 38) } }
                }
            } else {
                lockedRow
            }
        }
    }

    /// Ohne „Voll“ stehen die weiteren Empfänger in einer Zeile, die zur Bezahlseite führt.
    private var lockedRow: some View {
        let title = T("emergency.moreWithFull", AppBrand.displayName)
        return Button { core.isPaywallPresented = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "lock").font(.system(size: isLarge ? 26 : 16, weight: .medium)).foregroundStyle(Palette.sub)
                    .frame(width: isLarge ? 34 : 24)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(Typo.fitting(title, 17, .medium, inset: isLarge ? 130 : 110)).foregroundStyle(Palette.ink)
                    Text(others.map(\.title).joined(separator: ", ")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Chevron()
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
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
            Button { dismiss() } label: {
                Text(T("common.close")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, 14)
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
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        store.setContacts(text.components(separatedBy: .newlines))
                        dismiss()
                    }
                }
            }
        }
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
