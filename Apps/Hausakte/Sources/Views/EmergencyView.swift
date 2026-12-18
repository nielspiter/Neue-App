import SwiftUI
import PhotoCore

/// Datei zum Teilen (Notfallmappe), erst beim Tippen erstellt.
struct SharedFile: Identifiable {
    let id = UUID()
    let url: URL
}

/// „Notfallmappe“ im Stil „Klammer“: oben die Hauptkarte mit Inhaltsverzeichnis-Vorschau und der großen Zahl der
/// gewählten Mappen („0 Mappen gewählt · Nichts ist vorausgewählt“), darunter „Für wen?“ (fertige Zusammenstellungen
/// je Empfänger) oder selbst ankreuzen, dann Teilen (SOLL.md P7, V4). Keine Vorauswahl. Das PDF hat immer ein
/// Inhaltsverzeichnis. Gratis: die Mappe „Für die Familie“; weitere mit „Voll“.
struct EmergencyView: View {
    enum Choice: Hashable {
        case recipient(EmergencyBinder.Recipient)
        case custom
    }

    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    // Keine Vorauswahl (Astra-Sperrgrund, Runde 1): Empfänger und Mappen wählt der Nutzer selbst.
    @State private var choice: Choice?
    @State private var custom: Set<Folder> = []
    @State private var shared: SharedFile?
    @State private var editContacts = false

    private var folders: [Folder] {
        switch choice {
        case .recipient(let r)?: return r.folders
        case .custom?: return Folder.allCases.filter { custom.contains($0) }
        case nil: return []
        }
    }

    /// Gratis ist eine Notfallmappe (Für die Familie); alle anderen mit „Voll“ (SOLL.md 11).
    private var isLocked: Bool { choice != nil && choice != .recipient(.family) && !core.purchases.hasAccess }

    var body: some View {
        let plan = currentPlan
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(meta: T("emergency.meta"), title: T("tab.emergency"))

                hero(plan).padding(.horizontal, 20).padding(.top, 16)

                SectionLabel(title: T("emergency.forWhom")).padding(.top, 24)
                VStack(spacing: 0) {
                    ForEach(Array(EmergencyBinder.Recipient.allCases.enumerated()), id: \.element.id) { i, r in
                        optionRow(title: r.title, detail: detail(for: r.folders), selected: choice == .recipient(r),
                                  locked: r != .family && !core.purchases.hasAccess, divider: i > 0) {
                            choice = .recipient(r)
                        }
                    }
                    optionRow(title: T("emergency.custom"), detail: T("emergency.custom.detail"), selected: choice == .custom,
                              locked: !core.purchases.hasAccess, divider: true) {
                        choice = .custom
                    }
                }
                .surfaceBox()
                .padding(.horizontal, 20).padding(.top, 10)

                if choice == .custom {
                    SectionLabel(title: T("emergency.whatInside")).padding(.top, 22)
                    customPicker.padding(.horizontal, 20).padding(.top, 10)
                }

                Button { editContacts = true } label: {
                    Text(store.index.contacts.isEmpty ? T("emergency.addContacts") : T("emergency.editContacts", store.index.contacts.count))
                        .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.tab)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20).padding(.top, 16)

                Button(action: share) {
                    HStack(spacing: 10) {
                        if !folders.isEmpty { GlyphView(glyph: .share, size: 20, weight: 2) }
                        Text(folders.isEmpty ? T("emergency.pickFirst")
                             : isLocked ? T("emergency.unlock") : T("emergency.share", plan.totalPages))
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                }
                .buttonStyle(.slab)
                .disabled(folders.isEmpty || store.docs.isEmpty)
                .padding(.horizontal, 20).padding(.top, 16)
                .accessibilityIdentifier("shareEmergency")

                Text(T("emergency.note")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20).padding(.top, 10)
            }
            .padding(.bottom, 24)
        }
        .background(Palette.paper.ignoresSafeArea())
        .sheet(item: $shared) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
        .sheet(isPresented: $editContacts) { ContactsEditor() }
    }

    /// Hauptkarte: Vorschau des Inhaltsverzeichnisses und die große Zahl der gewählten Mappen.
    private func hero(_ plan: EmergencyBinder.Plan) -> some View {
        HStack(alignment: .center, spacing: 16) {
            tocPreview(plan)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(folders.count)")
                    .font(Typo.hero(64))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                Text(folders.count == 1 ? T("emergency.chosenOne") : T("emergency.chosen"))
                    .font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                Text(folders.isEmpty ? T("emergency.noPreselect")
                     : T("emergency.pages", plan.totalPages) + ", " + T("emergency.withToc"))
                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .heroCard()
        .accessibilityElement(children: .combine)
    }

    private var currentPlan: EmergencyBinder.Plan {
        EmergencyBinder.plan(sections: EmergencyBinder.sections(for: folders, in: store.docs),
                             hasContacts: !store.index.contacts.isEmpty) { $0.pageCount }
    }

    private func detail(for folders: [Folder]) -> String {
        let plan = EmergencyBinder.plan(sections: EmergencyBinder.sections(for: folders, in: store.docs),
                                        hasContacts: !store.index.contacts.isEmpty) { $0.pageCount }
        return folders.map(\.title).joined(separator: ", ") + " · " + T("emergency.pagesShort", plan.totalPages)
    }

    private func optionRow(title: String, detail: String, selected: Bool, locked: Bool, divider: Bool,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                CheckSquare(on: selected, round: true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                    Text(detail).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                if locked {
                    TagChip(text: T("emergency.voll"), color: Palette.tab, fill: Palette.card)
                        .lineLimit(1).fixedSize()
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
            .contentShape(Rectangle())
            .overlay(alignment: .top) {
                if divider { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    /// Mappen selbst ankreuzen: Kästchen, Mappe, die ersten Papiere darin, Anzahl.
    private var customPicker: some View {
        VStack(spacing: 0) {
            ForEach(Array(Folder.allCases.enumerated()), id: \.element.id) { i, folder in
                let on = custom.contains(folder)
                let docs = store.docs(in: folder)
                Button {
                    if on { custom.remove(folder) } else { custom.insert(folder) }
                } label: {
                    HStack(spacing: 12) {
                        CheckSquare(on: on)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(folder.title).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                            if !docs.isEmpty {
                                Text(docs.prefix(2).map(\.title).joined(separator: ", "))
                                    .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                                    .lineLimit(1)
                            }
                        }
                        Spacer()
                        Text("\(docs.count)").font(Typo.text(15).monospacedDigit()).foregroundStyle(Palette.sub)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .contentShape(Rectangle())
                    .overlay(alignment: .top) {
                        if i > 0 { Rectangle().fill(Palette.hair).frame(height: 1).padding(.horizontal, 16) }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(folder.title + ", " + T("emergency.papers", docs.count))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .surfaceBox()
    }

    /// Papier-Vorschau des Inhaltsverzeichnisses (leer: gestrichelter Platzhalter).
    private func tocPreview(_ plan: EmergencyBinder.Plan) -> some View {
        let entries = Array(plan.entries.filter(\.isSection).prefix(6))
        return VStack(alignment: .leading, spacing: 3) {
            Text(binderTitle).font(.system(size: 10, weight: .semibold)).foregroundStyle(Color.black).lineLimit(2)
            Text(T("emergency.pdf.toc")).font(.system(size: 7)).foregroundStyle(Color.gray)
                .padding(.bottom, 4)
            if entries.isEmpty || folders.isEmpty {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(Color.gray.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ForEach(Array(entries.enumerated()), id: \.offset) { _, e in
                    HStack {
                        Text(e.title).lineLimit(1)
                        Spacer(minLength: 2)
                        Text("\(e.page)")
                    }
                    .font(.system(size: 8))
                    .foregroundStyle(Color.black)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(9)
        .frame(width: 96, height: 128, alignment: .topLeading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 4)
        .accessibilityHidden(true)
    }

    private var binderTitle: String {
        store.index.household.isEmpty ? T("emergency.pdf.titlePlain") : T("emergency.pdf.title", store.index.household)
    }

    /// Erstellt das PDF erst jetzt, legt es kurz in den Zwischenspeicher der App und öffnet das Teilen-Menü.
    private func share() {
        guard !isLocked else {
            core.isPaywallPresented = true
            return
        }
        let sections = EmergencyBinder.sections(for: folders, in: store.docs)
        let data = EmergencyBinder.build(title: binderTitle, date: .now, sections: sections,
                                         contacts: store.index.contacts) { store.pdfURL(for: $0) }
        let name = binderTitle.replacingOccurrences(of: "/", with: "-") + ".pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            shared = SharedFile(url: url)
            core.notePositiveMoment()
        } catch {
            shared = nil
        }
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
            .tint(Palette.tab)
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
