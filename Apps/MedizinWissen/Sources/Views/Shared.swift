import SwiftUI
import SwiftData
import PhotoCore

/// Quelle einer Karte: Symbol, Zitat mit Textmarker; antippen zeigt das Foto mit der markierten Stelle.
struct SourceEdge: View {
    let card: StudyCard
    @State private var showSource = false

    var body: some View {
        if !card.isOwn {
            Button { showSource = true } label: { label }
                .buttonStyle(.plain)
                .accessibilityHint(T("learn.source.hint"))
                .sheet(isPresented: $showSource) { SourceSheet(card: card) }
        }
    }

    private var label: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: card.fromMaterial ? "doc.text.image" : "books.vertical")
                .font(.title3)
                .foregroundStyle(Palette.muted)
                .frame(width: 40, height: 52)
                .background(Palette.paper, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(card.fromMaterial ? T("learn.source", card.sourcePhoto, card.sourceHint) : T("learn.source.general"))
                    .font(.caption)
                    .foregroundStyle(Palette.muted)
                if !card.sourceQuote.isEmpty {
                    Text(T("quote", card.sourceQuote))
                        .font(.footnote)
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, 3)
                        .background(Palette.blueSoft, in: RoundedRectangle(cornerRadius: 4))
                }
                if card.needsCheck {
                    Label(T("learn.check"), systemImage: "exclamationmark.circle.fill")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Palette.redText)
                }
            }
            Spacer(minLength: 0)
        }
        .bogenFeld(padding: 14)
        .contentShape(Rectangle())
    }
}

/// Foto der Quelle. Die zitierte Stelle wird auf dem iPhone gesucht und markiert.
struct SourceSheet: View {
    let card: StudyCard
    @Environment(\.dismiss) private var dismiss
    @State private var marks: [CGRect] = []
    @State private var searched = false

    private var photo: Data? {
        guard let photos = card.deck?.photos, card.sourcePhoto >= 1, card.sourcePhoto <= photos.count else { return nil }
        return photos[card.sourcePhoto - 1]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if !card.sourceQuote.isEmpty {
                        Fundklammer(quote: card.sourceQuote, caption: T("learn.source", card.sourcePhoto, card.sourceHint))
                    }
                    if let photo, let image = UIImage(data: photo) {
                        if searched, marks.isEmpty, card.fromMaterial {
                            Text(T("source.notfound")).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                        Image(uiImage: image).resizable().scaledToFit()
                            .overlay { markLayer }
                            .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.line, lineWidth: 1))
                            .accessibilityLabel(T("source.photo.a11y", card.sourcePhoto))
                    } else {
                        Text(T("source.nophoto")).foregroundStyle(Palette.muted)
                    }
                }
                .padding(20)
            }
            .bogenHintergrund()
            .navigationTitle(T("source.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
            .task {
                guard card.fromMaterial, let photo else { return }
                let found = await SourceFinder.find(card.sourceQuote, in: photo)
                withAnimation(.easeOut(duration: 0.25)) { marks = found }
                searched = true
            }
        }
    }

    private var markLayer: some View {
        GeometryReader { geo in
            ForEach(Array(marks.enumerated()), id: \.offset) { _, box in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color(hex: 0x34D27A, opacity: 0.35))
                    .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Color(hex: 0x0B7F3E), lineWidth: 2))
                    .frame(width: box.width * geo.size.width + 8, height: box.height * geo.size.height + 6)
                    .offset(x: box.minX * geo.size.width - 4, y: box.minY * geo.size.height - 3)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Buchstaben-Kreis vor jeder Antwort: hell (offen), Tinte (ausgewählt), Grün (richtig) oder Rot (falsch).
struct LetterDot: View {
    let letter: String
    var state: Kaestchen.Mark = .empty
    var isSelected = false

    private var fill: Color {
        switch state {
        case .crossed: return Palette.accentText
        case .wrong: return Palette.redText
        case .empty: return isSelected ? Palette.ink : Palette.paper
        }
    }

    var body: some View {
        Text(letter)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(state == .empty && !isSelected ? Palette.muted : Palette.onInk)
            .frame(width: 28, height: 28)
            .background(fill, in: Circle())
            .accessibilityHidden(true)
    }

    static func name(_ index: Int) -> String { ["A", "B", "C", "D", "E"][min(max(index, 0), 4)] }
}

/// Karte schreiben oder ändern: Karteikarte mit zwei Feldern, Fallfrage mit fünf Antworten.
struct CardEditor: View {
    let title: String
    let onSave: (CardFields) -> Void
    @State private var fields: CardFields
    private let original: CardFields
    @State private var confirmClose = false
    @Environment(\.dismiss) private var dismiss

    init(title: String, fields: CardFields, onSave: @escaping (CardFields) -> Void) {
        self.title = title
        self.original = fields
        self.onSave = onSave
        _fields = State(initialValue: fields)
    }

    var body: some View {
        NavigationStack {
            Form {
                if fields.isQuestion {
                    Section(T("edit.vignette")) { TextField(T("edit.vignette"), text: $fields.vignette, axis: .vertical) }
                }
                Section(T("result.edit.front")) { TextField(T("result.edit.front"), text: $fields.front, axis: .vertical) }
                if fields.isQuestion {
                    Section {
                        ForEach(fields.options.indices, id: \.self) { i in
                            HStack(alignment: .top, spacing: 12) {
                                Button { fields.correct = i } label: {
                                    LetterDot(letter: LetterDot.name(i), state: fields.correct == i ? .crossed : .empty)
                                        .frame(minWidth: 44, minHeight: 44)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(T("edit.correct", LetterDot.name(i)))
                                .accessibilityAddTraits(fields.correct == i ? .isSelected : [])
                                TextField(LetterDot.name(i), text: $fields.options[i], axis: .vertical)
                                    .frame(minHeight: 44)
                            }
                        }
                    } header: {
                        Text(T("edit.options"))
                    } footer: {
                        Text(T("edit.options.footer"))
                    }
                }
                Section(fields.isQuestion ? T("edit.explanation") : T("result.edit.back")) {
                    TextField(fields.isQuestion ? T("edit.explanation") : T("result.edit.back"), text: $fields.back, axis: .vertical)
                }
            }
            .scrollContentBackground(.hidden)
            .bogenHintergrund()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(fields != original)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) {
                        if fields == original { dismiss() } else { confirmClose = true }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        onSave(fields)
                        dismiss()
                    }
                    .disabled(!fields.isComplete)
                }
            }
            .confirmationDialog(T("edit.discard"), isPresented: $confirmClose, titleVisibility: .visible) {
                Button(T("edit.discard.confirm"), role: .destructive) { dismiss() }
            }
        }
    }
}

/// Eine gespeicherte Karte ganz ansehen, ändern, als geprüft markieren oder löschen.
struct CardDetailSheet: View {
    let card: StudyCard
    let onDelete: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var editing = false
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    content.bogenFeld(padding: 18)
                    SourceEdge(card: card)
                    if card.needsCheck {
                        Button(T("card.checked")) {
                            card.needsCheck = false
                            try? context.save()
                            Haptics.success()
                        }
                        .buttonStyle(.ink)
                    }
                    if card.lastSeen != nil {
                        Text(card.due <= .now ? T("card.due.now") : T("card.due", card.due.local(date: .long, time: .omitted)))
                            .font(.footnote)
                            .foregroundStyle(Palette.muted)
                    }
                    Button(T("card.delete"), role: .destructive) { confirmDelete = true }
                        .foregroundStyle(Palette.redText)
                        .frame(minHeight: 44)
                }
                .padding(20)
            }
            .bogenHintergrund()
            .navigationTitle(card.isQuestion ? T("learn.question") : T("learn.card"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
                ToolbarItem(placement: .primaryAction) { Button(T("result.edit")) { editing = true } }
            }
            .sheet(isPresented: $editing) {
                CardEditor(title: T("result.edit"), fields: CardFields(card)) { fields in
                    fields.write(to: card)
                    try? context.save()
                }
            }
            .confirmationDialog(T("card.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("card.delete"), role: .destructive, action: onDelete)
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 14) {
            if !card.vignette.isEmpty { Text(card.vignette).font(.subheadline).foregroundStyle(Palette.muted) }
            Text(card.front).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink)
            if card.isQuestion {
                ForEach(card.options.indices, id: \.self) { i in
                    HStack(alignment: .top, spacing: 10) {
                        LetterDot(letter: LetterDot.name(i), state: i == card.correctIndex ? .crossed : .empty)
                        Text(card.options[i]).foregroundStyle(i == card.correctIndex ? Palette.ink : Palette.muted)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(i == card.correctIndex ? .isSelected : [])
                }
            }
            Rectangle().fill(Palette.line).frame(height: 1)
            Text(card.back).foregroundStyle(Palette.ink)
        }
    }
}

/// Gibt der Seite etwas Zeit zu schließen, bevor gelöschte Daten verschwinden: Ein Blatt, das noch eine schon gelöschte
/// Karte zeichnet, stürzt ab.
@MainActor
func afterDismissal(_ action: @escaping @MainActor () -> Void) {
    Task { @MainActor in
        try? await Task.sleep(for: .milliseconds(600))
        action()
    }
}
