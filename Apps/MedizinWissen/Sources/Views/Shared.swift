import SwiftUI
import SwiftData
import PhotoCore

/// Woher die Antwort stammt, ruhig unter dem Text; antippen zeigt die ganze Seite.
struct SourceNote: View {
    let card: StudyCard
    /// Neue Gestaltung: eine umrandete Zeile mit Zeichen und Pfeil statt eines unterstrichenen grauen Satzes.
    var isClear = false
    let onOpen: () -> Void

    private var hasPhoto: Bool { card.page != nil }

    /// Aus einem PDF steht die Seitennummer des PDFs da, sonst die Nummer des Fotos.
    private var title: String { Self.title(card) }

    private static func title(_ card: StudyCard) -> String {
        if card.pdfPage > 0 {
            return card.place == nil ? T("learn.source.pdf.photo", card.pdfPage) : T("learn.source.pdf", card.pdfPage, card.sourceHint)
        }
        return card.place == nil ? T("learn.source.photo", card.sourcePhoto) : T("learn.source", card.sourcePhoto, card.sourceHint)
    }

    var body: some View {
        if !card.isOwn {
            VStack(alignment: .leading, spacing: 6) {
                // Ein Zitat, das auf dem Foto nicht zu finden war, steht hier nie wie eine Fundstelle.
                if card.isQuoteMissing { Text(T("source.missing")).font(.subheadline).foregroundStyle(Palette.muted) }
                if card.needsCheck {
                    Label(T("learn.check"), systemImage: "exclamationmark.circle")
                        .font(.subheadline)
                        .foregroundStyle(Palette.redText)
                }
                if hasPhoto {
                    Button(action: onOpen) {
                        if isClear { clearLabel } else { quietLabel }
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("learn.source.hint"))
                } else if !card.fromMaterial {
                    Text(T("learn.source.general")).font(.subheadline).foregroundStyle(Palette.muted)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var quietLabel: some View {
        Text(title)
            .font(.subheadline)
            .foregroundStyle(Palette.muted)
            .underline()
            .multilineTextAlignment(.leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }

    private var clearLabel: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return HStack(spacing: 10) {
            Image(systemName: "doc.text").font(.system(size: 17, weight: .medium)).frame(width: 20).accessibilityHidden(true)
            Text(title).font(.callout.weight(.medium)).multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).frame(width: 10).accessibilityHidden(true)
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(Palette.paper, in: shape)
        .overlay(shape.stroke(Palette.line, lineWidth: 1))
        .contentShape(shape)
    }

    /// Höhe der umrandeten Zeile, für die Platzrechnung des großen Fotos.
    @MainActor
    static func height(_ card: StudyCard, width: CGFloat) -> CGFloat {
        // Ränder 28, Zeichen und Pfeil 30, Abstände 20; die etwas breitere Schrift braucht 4 % mehr.
        let room: CGFloat = max(1, (width - 78) / 1.04)
        let text: CGFloat = QuestionFit.height(title(card), font: .preferredFont(forTextStyle: .callout), width: room)
        return max(48, text + 20)
    }
}

/// Die ganze Seite mit der markierten Stelle. Ältere Karten ohne gespeicherte Stelle suchen sie hier auf dem iPhone.
struct SourceSheet: View {
    let card: StudyCard
    /// Stellen, die in der laufenden Runde noch drankommen: Sie bleiben auch hier verdeckt.
    var covered: [PageMark] = []
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var searched = false
    @State private var zoomed = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !card.sourceQuote.isEmpty {
                        if let place = card.place {
                            // Der Wortlaut der Zeile verriete sonst, was in ihr noch verdeckt ist.
                            if !place.sharesLine(with: covered) { Text(T("quote", card.sourceQuote).glued).font(.title3.weight(.semibold)).foregroundStyle(Palette.ink) }
                        } else if searched {
                            Text(T("source.claimed", card.sourceQuote).glued).foregroundStyle(Palette.ink)
                        }
                    }
                    if let page = card.page {
                        if searched, card.place == nil {
                            Text(T("source.notfound")).font(.subheadline).foregroundStyle(Palette.muted)
                        }
                        photo(page)
                    } else {
                        Text(T("source.nophoto")).foregroundStyle(Palette.muted)
                    }
                }
                .padding(Palette.margin)
            }
            .bogenHintergrund()
            .navigationTitle(T("source.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
            .task {
                if !card.isGone, let deck = card.deck { await PlaceSearch.run(deck, in: context) }
                searched = true
            }
        }
    }

    /// Antippen vergrößert auf das Doppelte, dann lässt sich die Seite seitlich schieben.
    private func photo(_ page: PageRef) -> some View {
        let marks = covered + (card.place.map { [PageMark(id: "answer", rects: $0.answer, look: .known)] } ?? [])
        return PageLoader(page: page) { image in
            GeometryReader { geo in
                ScrollView(.horizontal, showsIndicators: false) {
                    ScriptPage(image: image, marks: marks, width: geo.size.width * (zoomed ? 2 : 1))
                }
            }
            .aspectRatio(image.size.width / max(image.size.height, 1) / (zoomed ? 2 : 1), contentMode: .fit)
        }
        .contentShape(Rectangle())
        .onTapGesture { zoomed.toggle() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("source.photo.a11y", card.sourcePhoto))
        .accessibilityAddTraits(.isImage)
    }
}

/// Buchstabe einer Antwort im Ring, überall gleich: beim Lernen, in der Prüfung, in der Auswertung und beim Schreiben einer Fallfrage.
struct LetterDot: View {
    let letter: String
    let isSelected: Bool
    /// Ausgeschlossen: blass wie der durchgestrichene Text daneben.
    let isStruck: Bool
    /// Falsch gewählt: rot wie Text und Kreuz daneben.
    let isWrong: Bool
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    init(letter: String, isSelected: Bool = false, isStruck: Bool = false, isWrong: Bool = false) {
        self.letter = letter
        self.isSelected = isSelected
        self.isStruck = isStruck
        self.isWrong = isWrong
    }

    private var isFilled: Bool { isSelected || isWrong }
    private var fill: Color { isWrong ? Palette.redText : Palette.ink }
    private var side: CGFloat { 28 * min(max(scale, 1), 1.6) }

    var body: some View {
        Text(letter)
            .font(.system(size: side / 2, weight: .semibold))
            .foregroundStyle(isFilled ? Palette.onInk : Palette.ink)
            .frame(width: side, height: side)
            .background(isFilled ? fill : Palette.card, in: Circle())
            .overlay(Circle().stroke(isFilled ? fill : Palette.line, lineWidth: 1))
            .opacity(isStruck ? 0.5 : 1)
            .accessibilityHidden(true)
    }

    static func name(_ index: Int) -> String { ["A", "B", "C", "D", "E"][min(max(index, 0), 4)] }
}

/// Schaltet um, ob ein Tipp eine Antwort wählt oder durchstreicht. Der sichtbare Weg neben dem Wisch zur Seite.
struct StrikeButton: View {
    @Binding var isOn: Bool

    var body: some View {
        Button {
            Haptics.tick()
            isOn.toggle()
        } label: {
            Label(T(isOn ? "strike.mode.done" : "strike.mode"), systemImage: isOn ? "checkmark" : "strikethrough")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Nach dem Löschen einer Karte: „Rückgängig“ statt Nachfrage. Bleibt stehen, bis man es nutzt oder schließt.
struct CardUndoBar: View {
    let onUndo: () -> Void
    let onClose: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                label.lineLimit(1)
                Spacer(minLength: 0)
                undoButton
                closeButton
            }
            VStack(alignment: .leading, spacing: 0) {
                label
                HStack(spacing: 12) {
                    undoButton
                    Spacer(minLength: 0)
                    closeButton
                }
            }
        }
        .onAppear { AccessibilityNotification.Announcement("\(T("undo.card")). \(T("undo.action"))").post() }
    }

    private var label: some View { Text(T("undo.card")).foregroundStyle(Palette.ink) }

    private var undoButton: some View {
        Button {
            Haptics.tick()
            onUndo()
        } label: {
            Text(T("undo.action")).font(.body.weight(.semibold)).foregroundStyle(Palette.ink).underline()
                .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark").font(.body.weight(.semibold)).foregroundStyle(Palette.muted)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }
}

extension View {
    /// Etwas Getipptes ließ sich nicht speichern: Das muss man wissen.
    func saveFailedAlert(_ isPresented: Binding<Bool>, text: String? = nil) -> some View {
        background {
            Color.clear.alert(text ?? T("result.saveFailed"), isPresented: isPresented) {
                Button(T("common.done"), role: .cancel) {}
            }
        }
    }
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
                                Button { fields.choose(i, original: original) } label: {
                                    LetterDot(letter: LetterDot.name(i), isSelected: fields.correct == i)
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
    @State private var showSource = false
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    content
                    SourceLine(card: card) { showSource = true }
                    SourceNote(card: card) { showSource = true }
                    if card.needsCheck {
                        Button(T("card.checked")) {
                            card.needsCheck = false
                            if StudyStore.keep(context) { Haptics.success() } else { saveFailed = true }
                        }
                        .buttonStyle(.ink)
                    }
                    if card.lastSeen != nil {
                        Text(card.isDue() ? T("card.due.now") : T("card.due", card.dueDay().local(date: .long, time: .omitted)))
                            .font(.footnote)
                            .foregroundStyle(Palette.muted)
                    }
                    Button(T("card.delete"), role: .destructive, action: onDelete)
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
            .sheet(isPresented: $showSource) { SourceSheet(card: card) }
            .sheet(isPresented: $editing) {
                CardEditor(title: T("result.edit"), fields: CardFields(card)) { fields in
                    fields.write(to: card)
                    if !StudyStore.keep(context) { afterDismissal { saveFailed = true } }
                    if card.needsSearch, let deck = card.deck { Task { await PlaceSearch.run(deck, in: context) } }
                }
            }
            .saveFailedAlert($saveFailed)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 14) {
            if !card.vignette.isEmpty { Text(card.vignette.glued).foregroundStyle(Palette.ink) }
            Text(card.front.glued).font(.title2.weight(.semibold)).foregroundStyle(Palette.ink)
            if card.isQuestion {
                ForEach(card.options.indices, id: \.self) { i in
                    AnswerLine(letter: LetterDot.name(i), text: card.options[i], mark: i == card.correctIndex ? .known : nil)
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(i == card.correctIndex ? .isSelected : [])
                }
            }
            if !card.back.isEmpty { Text(card.back.glued).foregroundStyle(Palette.ink) }
        }
    }
}

/// Eine Antwort als Zeile: Buchstabe, Text, richtig mit Marker und Haken, falsch in Rot mit Kreuz.
struct AnswerLine: View {
    let letter: String
    let text: String
    let mark: MiniStrip.Mark?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            LetterDot(letter: letter, isWrong: mark == .wrong)
            Text(AttributedString.marked(text, mark == .known))
                .fontWeight(mark == .known ? .semibold : .regular)
            Spacer(minLength: 0)
            if mark == .known { Image(systemName: "checkmark").font(.body.weight(.semibold)) }
            if mark == .wrong { Image(systemName: "xmark").font(.body.weight(.semibold)) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(mark == .known ? Palette.ink : (mark == .wrong ? Palette.redText : Palette.muted))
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
