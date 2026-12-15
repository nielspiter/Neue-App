import SwiftUI
import PhotoCore

/// Datei zum Teilen (Notfallmappe), erst beim Tippen erstellt.
struct SharedFile: Identifiable {
    let id = UUID()
    let url: URL
}

/// „Notfallmappe“ als „Für wen?“ (Bewertung Claude + Zweitbewerter): fertige Zusammenstellungen je Empfänger mit Inhalt
/// und Umfang, ein Teilen-Knopf (SOLL.md P7, V4: Reiter · Empfänger · Teilen = 3 Tipps). Zweiter Weg: Mappen selbst
/// ankreuzen; das PDF hat immer ein Inhaltsverzeichnis. Gratis: die Mappe „Für die Familie“; weitere mit „Voll“.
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
                Text(T("emergency.forWhom")).font(Typo.text(20, .bold, .title3)).foregroundStyle(Palette.ink)
                    .padding(.horizontal, 20).padding(.top, 10)

                VStack(spacing: 0) {
                    ForEach(EmergencyBinder.Recipient.allCases) { r in
                        optionRow(title: r.title, detail: detail(for: r.folders), selected: choice == .recipient(r),
                                  locked: r != .family && !core.purchases.hasAccess) {
                            choice = .recipient(r)
                        }
                    }
                    optionRow(title: T("emergency.custom"), detail: T("emergency.custom.detail"), selected: choice == .custom,
                              locked: !core.purchases.hasAccess) {
                        choice = .custom
                    }
                }
                .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
                .padding(.horizontal, 20).padding(.top, 10)

                if choice == .custom { customPicker }

                HStack(alignment: .top, spacing: 12) {
                    tocPreview(plan)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("emergency.pages", plan.totalPages)).font(Typo.text(17, .bold)).foregroundStyle(Palette.ink)
                        Text(T("emergency.withToc")).font(Typo.text(14)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Button { editContacts = true } label: {
                            Text(store.index.contacts.isEmpty ? T("emergency.addContacts") : T("emergency.editContacts", store.index.contacts.count))
                                .font(Typo.text(14, .semibold)).foregroundStyle(Palette.ink).underline()
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20).padding(.top, 16)

                Button(action: share) {
                    HStack(spacing: 10) {
                        GlyphView(glyph: .share, size: 20, weight: 2)
                        Text(isLocked ? T("emergency.unlock") : T("emergency.share", plan.totalPages))
                    }
                }
                .buttonStyle(.slab)
                .disabled(folders.isEmpty || store.docs.isEmpty)
                .padding(.horizontal, 20).padding(.top, 16)
                .accessibilityIdentifier("shareEmergency")

                Text(T("emergency.note")).font(Typo.text(14)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20).padding(.top, 10)
            }
            .padding(.bottom, 24)
        }
        .background(Palette.paper.ignoresSafeArea())
        .sheet(item: $shared) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
        .sheet(isPresented: $editContacts) { ContactsEditor() }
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

    private func optionRow(title: String, detail: String, selected: Bool, locked: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(selected ? "✓" : "")
                    .font(Typo.text(15, .bold))
                    .foregroundStyle(Palette.onInk)
                    .frame(width: 24, height: 24)
                    .background(selected ? Palette.ink : Color.clear)
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.text(17, .bold)).foregroundStyle(Palette.ink)
                    Text(detail).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                if locked {
                    Text(T("emergency.voll")).font(Typo.mono(11)).foregroundStyle(Palette.sub)
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .overlay(Rectangle().stroke(Palette.sub, lineWidth: 1))
                }
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
            .hairline()
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var customPicker: some View {
        VStack(spacing: 0) {
            ForEach(Folder.allCases) { folder in
                let on = custom.contains(folder)
                Button {
                    if on { custom.remove(folder) } else { custom.insert(folder) }
                } label: {
                    HStack(spacing: 12) {
                        Text(on ? "✓" : "").font(Typo.text(13, .bold)).foregroundStyle(Palette.onInk)
                            .frame(width: 20, height: 20)
                            .background(on ? Palette.ink : Color.clear)
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.hair, lineWidth: 1))
                        Rectangle().fill(Palette.tab).frame(width: 6, height: 22)
                        Text(folder.title).font(Typo.text(16)).foregroundStyle(Palette.ink)
                        Spacer()
                        Text(T("emergency.papers", store.docs(in: folder).count)).font(Typo.mono(12.5)).foregroundStyle(Palette.sub)
                    }
                    .padding(.vertical, 7)
                    .contentShape(Rectangle())
                    .hairline()
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.leading, 56).padding(.trailing, 20).padding(.top, 4)
    }

    /// Papier-Vorschau des Inhaltsverzeichnisses.
    private func tocPreview(_ plan: EmergencyBinder.Plan) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(binderTitle).font(Typo.head(14, .footnote)).foregroundStyle(Palette.ink).lineLimit(2)
            Text(T("emergency.pdf.asof", Date.now.numeric)).font(.system(size: 8)).foregroundStyle(Palette.sub)
                .padding(.bottom, 4)
            ForEach(Array(plan.entries.filter(\.isSection).prefix(7).enumerated()), id: \.offset) { _, e in
                HStack {
                    Text(e.title).lineLimit(1)
                    Spacer(minLength: 2)
                    Text("\(e.page)")
                }
                .font(.system(size: 9.5))
                .foregroundStyle(Palette.ink)
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.sub).frame(height: 0.5) }
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(width: 140, height: 186, alignment: .topLeading)
        .background(Palette.card)
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.hair, lineWidth: 1))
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
                    .padding(6)
                    .ruled()
            }
            .padding(20)
            .background(Palette.paper.ignoresSafeArea())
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
