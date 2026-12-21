import SwiftUI
import PhotoCore

/// Datei zum Teilen (Notfallmappe), erst beim Tippen erstellt.
struct SharedFile: Identifiable {
    let id = UUID()
    let url: URL
}

/// „Notfallmappe“: oben das Titelblatt der Mappe, wie es im PDF aussieht, darunter in einer Zeile, was darin liegt.
/// „Für die Familie“ ist vorgewählt (design/Hausakte.md D5); geteilt wird trotzdem erst, wenn der Nutzer das PDF
/// erstellt und selbst wählt, wohin. Gratis: die Mappe „Für die Familie“; weitere mit „Voll“ (kleines Schloss).
struct EmergencyView: View {
    enum Choice: Hashable {
        case recipient(EmergencyBinder.Recipient)
        case custom
    }

    @Environment(DocStore.self) private var store
    @Environment(CoreServices.self) private var core
    @State private var choice: Choice = .recipient(.family)
    @State private var custom: Set<Folder> = []
    @State private var shared: SharedFile?
    @State private var editContacts = false
    @State private var failed = false

    private var folders: [Folder] {
        switch choice {
        case .recipient(let r): return r.folders
        case .custom: return Folder.allCases.filter { custom.contains($0) }
        }
    }

    /// Mappen der Auswahl, in denen wirklich etwas liegt.
    private var sections: [EmergencyBinder.Section] { EmergencyBinder.sections(for: folders, in: store.docs) }

    /// Gratis ist eine Notfallmappe (Für die Familie); alle anderen mit „Voll“ (SOLL.md 11).
    private var isLocked: Bool { choice != .recipient(.family) && !core.purchases.hasAccess }

    var body: some View {
        let plan = currentPlan
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(meta: T("emergency.meta"), title: T("tab.emergency"))

                VStack(spacing: 12) {
                    titlePage(plan)
                    Text(summary(plan))
                        .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20).padding(.top, 18)
                .accessibilityElement(children: .combine)

                SectionLabel(title: T("emergency.forWhom")).padding(.top, 22)
                VStack(spacing: 0) {
                    ForEach(Array(EmergencyBinder.Recipient.allCases.enumerated()), id: \.element.id) { i, r in
                        optionRow(title: r.title, detail: r.folders.map(\.title).joined(separator: ", "),
                                  selected: choice == .recipient(r),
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
                        .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20).padding(.top, 8)

                Text(T("emergency.note")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20).padding(.top, 4)
            }
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(action: share) {
                Text(isLocked ? T("emergency.unlock") : T("emergency.create")).lineLimit(1).minimumScaleFactor(0.7)
            }
            .buttonStyle(.slab)
            .disabled(sections.isEmpty && !isLocked)
            .accessibilityIdentifier("shareEmergency")
            .padding(.horizontal, 20).padding(.vertical, 10)
            .background(Palette.paper)
        }
        .background(Palette.paper.ignoresSafeArea())
        .sheet(item: $shared) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
        .sheet(isPresented: $editContacts) { ContactsEditor() }
        .alert(T("filing.saveFailed"), isPresented: $failed) { Button(T("common.close"), role: .cancel) {} }
    }

    /// „6 Seiten: Ausweise, Gesundheit, Versicherung“ – nur Mappen, in denen etwas liegt.
    private func summary(_ plan: EmergencyBinder.Plan) -> String {
        guard !sections.isEmpty else { return T("emergency.nothing") }
        return T("emergency.pages", plan.totalPages) + ": " + sections.map(\.folder.title).joined(separator: ", ")
    }

    /// Titelblatt der Mappe, 180 pt hoch: Name, Stand und Inhalt mit den echten Seitenzahlen.
    private func titlePage(_ plan: EmergencyBinder.Plan) -> some View {
        let entries = Array(plan.entries.filter(\.isSection).prefix(8))
        return VStack(alignment: .leading, spacing: 4) {
            Text(binderTitle).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.black).lineLimit(2)
            Text(T("emergency.pdf.asof", Date.now.numeric)).font(.system(size: 8)).foregroundStyle(Color(white: 0.4))
            Rectangle().fill(Color.black).frame(height: 1).padding(.vertical, 5)
            ForEach(Array(entries.enumerated()), id: \.offset) { _, e in
                HStack(spacing: 4) {
                    Text(e.title).lineLimit(1).minimumScaleFactor(0.7)
                    Spacer(minLength: 2)
                    Text("\(e.page)").monospacedDigit()
                }
                .font(.system(size: 9))
                .foregroundStyle(Color(white: 0.15))
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(width: 127, height: 180, alignment: .topLeading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Palette.hair, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 5)
        .accessibilityHidden(true)
    }

    private var currentPlan: EmergencyBinder.Plan {
        EmergencyBinder.plan(sections: sections,
                             hasContacts: !store.index.contacts.isEmpty) { $0.pageCount }
    }

    private func optionRow(title: String, detail: String, selected: Bool, locked: Bool, divider: Bool,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(title).font(Typo.text(17, selected ? .semibold : .regular)).foregroundStyle(Palette.ink)
                        if locked {
                            Image(systemName: "lock.fill").font(.caption).foregroundStyle(Palette.sub)
                                .accessibilityLabel(T("emergency.voll"))
                        }
                    }
                    Text(detail).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                if selected {
                    Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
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

    private var binderTitle: String {
        store.index.household.isEmpty ? T("emergency.pdf.titlePlain") : T("emergency.pdf.title", store.index.household)
    }

    /// Erstellt das PDF erst jetzt, legt es kurz in den Zwischenspeicher der App und öffnet das Teilen-Menü.
    private func share() {
        guard !isLocked else {
            core.isPaywallPresented = true
            return
        }
        let data = EmergencyBinder.build(title: binderTitle, date: .now, sections: sections,
                                         contacts: store.index.contacts) { store.pdfURL(for: $0) }
        let name = binderTitle.replacingOccurrences(of: "/", with: "-") + ".pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            shared = SharedFile(url: url)
            core.notePositiveMoment()
        } catch {
            failed = true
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
