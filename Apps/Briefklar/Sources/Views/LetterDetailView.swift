import SwiftUI
import SwiftData
import PhotoCore

/// Ein gespeicherter Brief mit Notizen und Abschluss. Unterseiten liegen auf dem Pfad der Seite, die ihn geöffnet hat.
struct LetterDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Environment(\.today) private var today
    @Bindable var item: LetterCase
    @Binding var path: [Stop]

    @State private var images: [UIImage] = []
    @State private var loaded = false
    @State private var reminder: ReminderState?
    @State private var confirmDelete = false
    /// Gelöscht wird erst, wenn die Seite zu ist: Sie darf den Brief beim Zugehen noch lesen.
    @State private var isDoomed = false
    @FocusState private var notesFocused: Bool

    /// An anderer Stelle gelöscht (z. B. in der Liste, während der Brief hier noch offen ist).
    private var isGone: Bool { item.modelContext == nil || item.isDeleted }

    var body: some View {
        Group {
            if isGone {
                Color.clear.onAppear { path = [] }
            } else if loaded, let analysis = item.analysis {
                letter(analysis)
            } else {
                Color.clear
            }
        }
        .background(Palette.surface.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task {
            guard !loaded, !isGone else { return }
            images = item.pages.compactMap { UIImage(data: $0) }
            arrange()
            loaded = true
        }
        .onDisappear {
            guard isDoomed, !isGone else { return }
            keep.delete(item, in: context)
        }
    }

    private func letter(_ analysis: LetterAnalysis) -> some View {
        LetterPage(
            item: item, analysis: analysis, images: images, barTitle: item.sender.isEmpty ? Letters.senderLabel(item.senderKind) : item.sender,
            barSubtitle: item.title == item.sender ? "" : item.title, barSymbol: "chevron.left", onBack: goBack,
            reminder: reminder, onOpen: { path.append($0) }
        ) {
            notes.padding(.top, 24)
            closing.padding(.top, 20)
        } foot: {
            if item.isClosed {
                Button(T("detail.reopen")) {
                    item.reopen()
                    keep(context)
                }
                .buttonStyle(.ink)
            } else {
                MainButton(item: item, analysis: analysis, reminder: $reminder, finishTitle: T("detail.close"),
                           onOpen: { path.append($0) }, onFinish: close)
            }
        }
        // Steht eine andere Frist vorn, gehört auch ein anderer Ausschnitt aus dem Foto dazu.
        .id(analysis.deadline.kind + analysis.deadline.quote)
        .task(id: "\(item.modelContext == nil ? "" : item.reminderKey)|\(path.count)|\(Letters.dayString(today))") {
            guard !isGone, !isDoomed else { return }
            // Nur solange keine Unterseite offen ist: Sie zählt die weiteren Fristen.
            if path.count <= 1 { arrange() }
            let state = await ReminderPlan.sync(item)
            if !Task.isCancelled { reminder = state }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) { notesFocused = false }
            }
        }
        .onChange(of: notesFocused) { _, focused in
            if !focused { keep(context) }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive, action: delete)
        }
    }

    /// Die Frist nach vorn, um die es heute geht: Eine verstrichene verdrängt nie eine kommende.
    private func arrange() {
        if item.arrange(now: today) { try? context.save() }
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("detail.notes")).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            TextField(T("detail.notes.placeholder"), text: $item.notes, axis: .vertical)
                .font(.post(.body))
                .lineLimit(2...10)
                .focused($notesFocused)
                .padding(14)
                .background(Palette.field, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private var closing: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Sagt der Hauptknopf schon „erledigt“, steht es hier nicht noch einmal.
            if !item.isClosed, item.analysis.map({ NextMove.pick(for: item, $0, asksReminder: reminder == .ask) }) != .finish {
                Button(T("detail.close"), action: close).buttonStyle(.textLink)
            }
            Button(T("detail.delete"), role: .destructive) { confirmDelete = true }.buttonStyle(.textLink)
        }
    }

    private func goBack() {
        if !path.isEmpty { path.removeLast() }
    }

    private func close() {
        Haptics.success()
        item.close()
        LetterClosing.save(item, context: context, keep: keep, core: core, badges: badges)
    }

    private func delete() {
        isDoomed = true
        goBack()
    }
}

/// Ziele auf dem Pfad von Start und Liste: der Brief und seine Unterseiten.
struct StopView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    let stop: Stop
    @Binding var path: [Stop]

    private var item: LetterCase? {
        for case .letter(let found) in path { return found.modelContext == nil || found.isDeleted ? nil : found }
        return nil
    }

    var body: some View {
        if case .letter(let letter) = stop {
            LetterDetailView(item: letter, path: $path)
        } else if let item, let analysis = item.analysis {
            LetterPartView(item: item, analysis: analysis, hasPhoto: item.pagesData != nil && !item.pages.isEmpty, stop: stop,
                           onOpen: { path.append($0) }, onBack: { if !path.isEmpty { path.removeLast() } },
                           onCompleteStep: {
                               Haptics.success()
                               withAnimation { item.completeStep() }
                               LetterClosing.save(item, context: context, keep: keep, core: core, badges: badges)
                           },
                           onUndoStep: {
                               withAnimation { item.undoStep() }
                               keep(context)
                           })
        } else {
            Color.clear
        }
    }
}

/// Sichert und räumt auf, wenn ein Brief damit erledigt ist: Mitteilungen weg, Abzeichen prüfen.
@MainActor
enum LetterClosing {
    static func save(_ item: LetterCase, context: ModelContext, keep: SaveAction, core: CoreServices, badges: BadgeStore) {
        // Nicht gesichert ist nicht erledigt.
        guard keep(context), item.isClosed else { return }
        ReminderPlan.remove(item.id)
        core.notePositiveMoment()
        Achievements.evaluate(cases: (try? context.fetch(FetchDescriptor<LetterCase>())) ?? [], badges: badges)
    }
}

/// Frist von Hand ändern oder eintragen.
struct DeadlineEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var item: LetterCase
    let onSave: () -> Void

    @State private var hasDeadline = false
    @State private var date = Date.now

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(T("editor.has"), isOn: $hasDeadline).tint(Palette.ring)
                    if hasDeadline {
                        DatePicker(T("editor.date"), selection: $date, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .tint(Palette.ink)
                            .environment(\.locale, AppLang.locale)
                            .environment(\.calendar, TextLanguage.calendar)
                    }
                } footer: {
                    Text(T("editor.footer"))
                }
            }
            .navigationTitle(T("editor.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("editor.save")) {
                        item.setDeadline(hasDeadline ? Letters.noon(date) : nil)
                        onSave()
                        dismiss()
                    }
                }
            }
            .onAppear {
                // Ohne Frist bleibt der Schalter aus: „Sichern“ darf kein Datum erfinden.
                hasDeadline = item.deadline != nil
                date = item.deadline ?? .now
            }
        }
    }
}

/// Datum, das oben auf dem Brief steht. Damit gilt wieder das sichere Datum statt der eigenen Angabe zum Ankunftstag.
struct LetterDateEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var item: LetterCase
    let onSave: () -> Void

    @State private var date = Date.now
    /// Vorher ist nichts gewählt: Der Kalender steht nur auf einem Tag, den niemand angetippt hat.
    @State private var isPicked = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(T("letterdate.title"), selection: Binding(get: { date }, set: { date = $0; isPicked = true }),
                               in: ...item.createdAt, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .tint(Palette.ink)
                        .environment(\.locale, AppLang.locale)
                        .environment(\.calendar, TextLanguage.calendar)
                } header: {
                    Text(T("letterdate.title")).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink).textCase(nil)
                } footer: {
                    Text(T("letterdate.body"))
                }
            }
            .navigationTitle(T("letterdate.move"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("editor.save")) {
                        item.setLetterDate(Letters.noon(date))
                        onSave()
                        dismiss()
                    }
                    .disabled(!isPicked)
                }
            }
            .onAppear {
                date = item.ownLetterDate ?? item.createdAt
                isPicked = item.ownLetterDate != nil
            }
        }
    }
}

/// Originalseiten zum Durchblättern.
struct PagesViewer: View {
    let pages: [UIImage]
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(T("common.close"), action: onClose)
                    .font(.post(.body, strong: true))
                    .foregroundStyle(.white)
                    .frame(minHeight: 52)
                Spacer()
            }
            .padding(.horizontal, 20)
            TabView {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, image in
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .padding(.horizontal, 12)
                        .accessibilityLabel(T("detail.page", index + 1))
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
        .background(Color.black.ignoresSafeArea())
    }
}
