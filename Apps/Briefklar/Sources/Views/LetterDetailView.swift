import SwiftUI
import SwiftData
import PhotoCore

/// Ein gespeicherter Brief: Frist, Fahrplan zum Abhaken, Erklärung, Antwort, Notizen, Originalseiten.
struct LetterDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Bindable var item: LetterCase

    @State private var images: [UIImage] = []
    @State private var loaded = false
    @State private var confirmDelete = false
    /// Gelöscht wird erst, wenn die Seite zu ist: Sie darf den Brief beim Zugehen noch lesen.
    @State private var isDoomed = false
    @FocusState private var notesFocused: Bool

    /// An anderer Stelle gelöscht (z. B. in der Liste, während der Brief hier noch offen ist).
    private var isGone: Bool { item.modelContext == nil || item.isDeleted }

    var body: some View {
        Group {
            if isGone { Color.clear.onAppear { dismiss() } } else { letter }
        }
        .background(Palette.surface.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(Palette.surface, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onDisappear {
            guard isDoomed, !isGone else { return }
            context.delete(item)
            try? context.save()
        }
    }

    private var letter: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if loaded, let analysis = item.analysis {
                    LetterPage(item: item, analysis: analysis, images: images,
                               onCompleteStep: completeStep, onUndoStep: undoStep)
                    notes
                    closeButtons
                    LegalNote()
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) { notesFocused = false }
            }
        }
        .task {
            guard !loaded else { return }
            images = item.pages.compactMap { UIImage(data: $0) }
            loaded = true
        }
        .onChange(of: notesFocused) { _, focused in
            if !focused { try? context.save() }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive, action: delete)
        }
    }

    private var notes: some View {
        PlainSection(title: T("detail.notes")) {
            TextField(T("detail.notes.placeholder"), text: $item.notes, axis: .vertical)
                .font(.post(.body))
                .lineLimit(2...10)
                .focused($notesFocused)
                .frame(minHeight: 44)
        }
    }

    private var closeButtons: some View {
        VStack(alignment: .leading, spacing: 8) {
            if item.isClosed {
                Button(T("detail.reopen")) {
                    withAnimation(.easeInOut(duration: 0.4)) { item.reopen() }
                    try? context.save()
                }
                .buttonStyle(.ink)
            } else {
                Button(T("detail.close"), action: close).buttonStyle(.ink)
            }
            Button(T("detail.delete"), role: .destructive) { confirmDelete = true }
                .buttonStyle(.textLink)
        }
        .padding(.top, 20)
        .overlay(alignment: .top) { Perforation() }
    }

    private func completeStep() {
        Haptics.success()
        withAnimation(.easeIn(duration: 0.55)) { item.completeStep() }
        saveClosing()
    }

    private func undoStep() {
        withAnimation { item.undoStep() }
        try? context.save()
    }

    private func close() {
        Haptics.success()
        withAnimation(.easeIn(duration: 0.55)) { item.close() }
        saveClosing()
    }

    private func saveClosing() {
        try? context.save()
        guard item.isClosed else { return }
        ReminderPlan.remove(item.id)
        core.notePositiveMoment()
        Achievements.evaluate(cases: (try? context.fetch(FetchDescriptor<LetterCase>())) ?? [], badges: badges)
    }

    private func delete() {
        ReminderPlan.remove(item.id)
        item.remindersOn = false
        isDoomed = true
        dismiss()
    }
}

/// Frist oder Ankunftstag von Hand ändern.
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
                    Toggle(T("editor.has"), isOn: $hasDeadline).tint(Palette.blue)
                    if hasDeadline {
                        DatePicker(T("editor.date"), selection: $date, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .tint(Palette.blue)
                            .environment(\.locale, AppLang.locale)
                    }
                } footer: {
                    Text(T("editor.footer"))
                }
            }
            .deskBackground()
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
