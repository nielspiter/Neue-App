import SwiftUI
import PhotoCore

/// Datei zum Teilen (Notfallmappe), erst beim Tippen erstellt.
struct SharedFile: Identifiable {
    let id = UUID()
    let url: URL
}

/// „Notfallmappe“: oben das Titelblatt der Mappe, wie es im PDF aussieht, daneben Seitenzahl, Inhalt und Kontaktblatt.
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
    @State private var isBuilding = false
    @Environment(\.dynamicTypeSize) private var typeSize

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

                overview(plan).padding(.horizontal, 20).padding(.top, 18)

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

                Text(T("emergency.note")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20).padding(.top, 12)
            }
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(action: share) {
                Text(isLocked ? T("emergency.unlock") : isBuilding ? T("emergency.creating") : T("emergency.create")).lineLimit(1).minimumScaleFactor(0.7)
            }
            .buttonStyle(.slab)
            .disabled(isBuilding || (sections.isEmpty && !isLocked))
            .accessibilityIdentifier("shareEmergency")
            .footerBar()
        }
        .background(Palette.paper.ignoresSafeArea())
        .sheet(item: $shared, onDismiss: EmergencyBinder.clear) { file in ActivitySheet(items: [file.url]).ignoresSafeArea() }
        .sheet(isPresented: $editContacts) { ContactsEditor() }
        .alert(T("emergency.failed"), isPresented: $failed) { Button(T("common.close"), role: .cancel) {} }
    }

    /// Links das Titelblatt, rechts Seitenzahl, Mappen mit Inhalt und das Kontaktblatt.
    private func overview(_ plan: EmergencyBinder.Plan) -> some View {
        HStack(alignment: .top, spacing: 20) {
            if !typeSize.isAccessibilitySize { titlePage(plan) }
            VStack(alignment: .leading, spacing: 4) {
                if sections.isEmpty {
                    Text(T("emergency.nothing")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                } else {
                    Text(T("emergency.pages", plan.totalPages)).font(Typo.hero(38)).foregroundStyle(Palette.ink)
                        .lineLimit(1).minimumScaleFactor(0.5)
                    Text(sections.map(\.folder.title).joined(separator: ", "))
                        .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet)
                }
                Spacer(minLength: 4)
                Button { editContacts = true } label: {
                    HStack(spacing: 6) {
                        Text(store.index.contacts.isEmpty ? T("emergency.addContacts") : T("emergency.editContacts", store.index.contacts.count))
                            .multilineTextAlignment(.leading)
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).accessibilityHidden(true)
                    }
                    .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.ink)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .fixedSize(horizontal: false, vertical: typeSize.isAccessibilitySize)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: typeSize.isAccessibilitySize ? nil : 156)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Titelblatt der Mappe, 156 pt hoch: Name, Stand und Inhalt mit den echten Seitenzahlen.
    private func titlePage(_ plan: EmergencyBinder.Plan) -> some View {
        let entries = Array(plan.entries.filter(\.isSection).prefix(5))
        return VStack(alignment: .leading, spacing: 4) {
            Text(binderTitle).font(Typo.fixed(12, .semibold)).foregroundStyle(Color.black).lineLimit(2)
            Text(T("emergency.pdf.asof", Date.now.numeric)).font(Typo.fixed(8)).foregroundStyle(Color(white: 0.4))
            Rectangle().fill(Color.black).frame(height: 1).padding(.vertical, 3)
            ForEach(Array(entries.enumerated()), id: \.offset) { _, e in
                HStack(spacing: 4) {
                    Text(e.title).lineLimit(1).minimumScaleFactor(0.7)
                    Spacer(minLength: 2)
                    Text("\(e.page)").monospacedDigit()
                }
                .font(Typo.fixed(9))
                .foregroundStyle(Color(white: 0.15))
            }
            Spacer(minLength: 0)
        }
        .padding(11)
        .frame(width: 114, height: 156, alignment: .topLeading)
        .clipped()
        .background(Color.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Palette.hair, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 5)
        .accessibilityHidden(true)
    }

    private var currentPlan: EmergencyBinder.Plan {
        let contacts = store.index.contacts
        return EmergencyBinder.plan(sections: sections, hasContacts: !contacts.isEmpty,
                                    contactPages: EmergencyBinder.contactPages(contacts).count) { $0.pageCount }
    }

    private func optionRow(title: String, detail: String, selected: Bool, locked: Bool, divider: Bool,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(title).font(Typo.fitting(title, 17, selected ? .semibold : .regular, inset: 130)).foregroundStyle(Palette.ink)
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
                            Text(folder.title).font(Typo.fitting(folder.title, 17, inset: 160)).foregroundStyle(Palette.ink)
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
        let title = binderTitle, sections = self.sections, contacts = store.index.contacts, root = store.root
        isBuilding = true
        Task {
            let url = await Task.detached(priority: .userInitiated) {
                try? EmergencyBinder.write(title: title, sections: sections, contacts: contacts) { root.appendingPathComponent($0.fileName) }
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
