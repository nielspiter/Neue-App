import SwiftUI
import PhotoCore

/// „Zeile ändern“ (lange auf eine Zeile drücken): Ausschnitt zurechtrücken und Abschrift, heutige Schreibweise und
/// Übersetzung von Hand berichtigen.
struct LineEditView: View {
    @Environment(\.dismiss) private var dismiss
    let line: ReadLine
    let page: PageText
    let language: String
    let photo: UIImage?
    /// Grund, warum sich „Zeile ändern“ von selbst geöffnet hat.
    let note: String?
    let onSave: (PageText) -> Void

    @State private var original: String
    @State private var modern: String
    @State private var translation: String
    @State private var offset: Double
    @State private var movesBelow = false
    @State private var asksToReset = false
    @State private var asksToDiscard = false
    /// „Übersetzung passt“ ist angetippt; gilt mit „Sichern“.
    @State private var isFitting = false
    /// Verschieben ist selten nötig und steht erst nach „Ausschnitt anpassen“ da.
    @State private var isAdjusting = false

    init(line: ReadLine, page: PageText, language: String, photo: UIImage?, note: String? = nil, onSave: @escaping (PageText) -> Void) {
        self.line = line; self.page = page; self.language = language; self.photo = photo; self.note = note; self.onSave = onSave
        let now = page.line(line, language: language)
        _original = State(initialValue: now.original)
        _modern = State(initialValue: now.modern)
        _translation = State(initialValue: now.translation)
        _offset = State(initialValue: LineGeometry.limited(offset: page.edits.offsets[line.id] ?? 0, top: line.top, bottom: line.bottom))
    }

    /// Wurde etwas getippt oder verschoben? Dann geht beim Schließen nichts still verloren.
    private var hasChanges: Bool {
        let before = page.line(line, language: language)
        let shift = LineGeometry.limited(offset: page.edits.offsets[line.id] ?? 0, top: line.top, bottom: line.bottom)
        return Self.isChanged(typed: [original, modern, translation], before: [before.original, before.modern, before.translation],
                              moved: offset != shift || isFitting)
    }

    static func isChanged(typed: [String], before: [String], moved: Bool) -> Bool { moved || typed != before }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    if let note { Text(note).font(Typo.body).foregroundStyle(Ink.unsureText).fixedSize(horizontal: false, vertical: true) }
                    if let photo { position(photo) }
                    field(T("layer.original"), $original)
                    field(ShownText.modern.name(of: page), $modern)
                    if String(page.reading.sourceLanguage.prefix(2)).lowercased() != language {
                        VStack(alignment: .leading, spacing: 10) {
                            field(T("translation.in", AppLang.name(language)), $translation)
                            if isOutdated { fitting }
                            if let sentence { whole(sentence) }
                        }
                    }
                    if page.isChanged(line) {
                        Button(T("line.reset")) { asksToReset = true }
                            .font(Typo.medium(17)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
                    }
                }
                .padding(.horizontal, StyleMetrics.margin)
                .padding(.vertical, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .deskBackground()
            .confirmationDialog(T("line.reset.confirm"), isPresented: $asksToReset, titleVisibility: .visible) {
                Button(T("line.reset"), role: .destructive) { reset() }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .navigationTitle(T("line.number", line.line))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { cancelButton }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save")) { save() }.disabled(modern.trimmingCharacters(in: .whitespaces).isEmpty && original.trimmingCharacters(in: .whitespaces).isEmpty) }
            }
        }
        .interactiveDismissDisabled(hasChanges)
    }

    private var cancelButton: some View {
        Button(T("common.cancel")) {
            if hasChanges { asksToDiscard = true } else { dismiss() }
        }
        .confirmationDialog(T("line.discard.title"), isPresented: $asksToDiscard, titleVisibility: .visible) {
            Button(T("result.close.discard"), role: .destructive) { dismiss() }
            Button(T("line.keep"), role: .cancel) {}
        }
    }

    // MARK: Ausschnitt

    private var step: Double { max(0.004, (line.bottom - line.top) / 8) }

    @ViewBuilder private func position(_ photo: UIImage) -> some View {
        if isAdjusting {
            positioner(photo)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                StripPositioner(photo: photo, top: line.top, bottom: line.bottom, offset: $offset, isFixed: true)
                Button(T("line.adjust")) { isAdjusting = true }
                    .font(Typo.medium(17)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
            }
        }
    }

    private func positioner(_ photo: UIImage) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            StripPositioner(photo: photo, top: line.top, bottom: line.bottom, offset: $offset)
            HStack(spacing: 12) {
                Text(T("line.move.hint")).font(Typo.small).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                nudge("chevron.up", T("line.move.up"), -step)
                nudge("chevron.down", T("line.move.down"), step)
            }
            if page.reading.lines.drop(while: { $0.id != line.id }).dropFirst().contains(where: { $0.page == line.page }) {
                Toggle(isOn: $movesBelow) { Text(T("line.move.below")).font(Typo.body).foregroundStyle(Ink.text) }.tint(Ink.accent)
                    // Der Schalter zeichnet etwas breiter, als er sich meldet: Platz bis zum Seitenrand.
                    .padding(.trailing, 6)
            }
        }
    }

    private func nudge(_ symbol: String, _ label: String, _ by: Double) -> some View {
        Button {
            offset = LineGeometry.limited(offset: offset + by, top: line.top, bottom: line.bottom)
            Haptics.tick()
        } label: {
            Image(systemName: symbol).font(.system(size: 17, weight: .semibold)).foregroundStyle(Ink.text)
                .frame(width: 44, height: 44).background(Ink.hair, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: Übersetzung passt noch

    /// Die unveränderte Übersetzung gehört zu einem älteren Wortlaut der Zeile.
    private var isOutdated: Bool {
        let now = page.line(line, language: language)
        guard !now.translation.isEmpty, translation == now.translation else { return false }
        return now.translationIsStale || modern.trimmingCharacters(in: .whitespacesAndNewlines) != now.modern
    }

    private var fitting: some View {
        VStack(alignment: .leading, spacing: 2) {
            if !isFitting { Text(T("translation.stale")).font(Typo.small).foregroundStyle(Ink.unsureText) }
            Button { isFitting.toggle(); Haptics.tick() } label: {
                Label(T("translation.fits"), systemImage: isFitting ? "checkmark.circle.fill" : "circle")
                    .font(Typo.medium(17)).foregroundStyle(Ink.accentText).frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isFitting ? .isSelected : [])
        }
    }

    // MARK: Ganzer Satz

    /// Übersetzung des ganzen Satzes, wenn er über die Zeile hinausgeht: Für sich allein ist ein Stück davon oft nicht zu verstehen.
    private var sentence: String? {
        guard !translation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let passage = Passage.find(at: line, in: page.reading.lines) { other in
            other.id == line.id ? translation : page.line(other, language: language).translation
        }
        return passage.window.count > 1 ? passage.text : nil
    }

    private func whole(_ sentence: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("line.sentence")).font(Typo.small).foregroundStyle(Ink.muted)
            Text(sentence).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Felder

    private func field(_ title: String, _ text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(Typo.bold(15, .subheadline)).foregroundStyle(Ink.muted)
            TextField(title, text: text, axis: .vertical)
                .font(Typo.sans(19)).foregroundStyle(Ink.text)
                .autocorrectionDisabled()
                .padding(.horizontal, 16).padding(.vertical, 14)
                .frame(minHeight: StyleMetrics.pill)
                .background(Ink.hair, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityLabel(title)
        }
    }

    private func reset() {
        var edited = page
        edited.reset(line)
        onSave(edited)
        dismiss()
    }

    private func save() {
        var edited = page
        edited.move(line, to: offset, withLinesBelow: movesBelow)
        // Eine Zeile bleibt eine Zeile: Umbrüche aus der Tastatur werden Leerzeichen.
        func flat(_ text: String) -> String { text.replacingOccurrences(of: "\n", with: " ") }
        edited.correct(line, original: flat(original), modern: flat(modern), translation: flat(translation), language: language)
        if isFitting, isOutdated { edited.confirmTranslation(line, language: language) }
        onSave(edited)
        dismiss()
    }
}

/// Stück der Originalseite mit festem Rahmen in der Mitte; das Foto wird darunter nach oben oder unten geschoben.
struct StripPositioner: View {
    let photo: UIImage
    let top: Double
    let bottom: Double
    @Binding var offset: Double
    /// Nur ansehen: die Zeile mit etwas Rand, ohne Rahmen und Verschieben.
    var isFixed = false
    @State private var start: Double?

    private var width: CGFloat { StyleMetrics.contentWidth }
    private var full: CGFloat { width * photo.size.height / max(1, photo.size.width) }
    private var frameHeight: CGFloat { min(150, max(26, CGFloat(bottom - top) * full)) }

    var body: some View {
        if isFixed {
            picture(shown: frameHeight * 1.5)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityHidden(true)
        } else {
            movable
        }
    }

    private func picture(shown: CGFloat) -> some View {
        let middle = CGFloat((top + bottom) / 2 + offset) * full
        return Image(uiImage: photo).resizable()
            .frame(width: width, height: full)
            .offset(y: shown / 2 - middle)
            .frame(width: width, height: shown, alignment: .top)
            .clipped()
    }

    private var movable: some View {
        picture(shown: frameHeight + 88)
            .overlay {
                VStack(spacing: 0) {
                    Ink.desk.opacity(0.55)
                    Color.clear.frame(height: frameHeight)
                        .overlay { Rectangle().stroke(Ink.accent, lineWidth: 2) }
                    Ink.desk.opacity(0.55)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(Rectangle())
            .highPriorityGesture(
                DragGesture(minimumDistance: 4)
                    .onChanged { value in
                        let from = start ?? offset
                        start = from
                        // Foto nach oben schieben heißt: Der Ausschnitt rückt auf der Seite nach unten.
                        offset = LineGeometry.limited(offset: from - Double(value.translation.height / max(1, full)), top: top, bottom: bottom)
                    }
                    .onEnded { _ in start = nil }
            )
            .accessibilityElement()
            .accessibilityLabel(T("line.move.hint"))
            .accessibilityAdjustableAction { direction in
                let by = (bottom - top) / 8
                offset = LineGeometry.limited(offset: offset + (direction == .increment ? -by : by), top: top, bottom: bottom)
            }
    }
}

/// Das Originalfoto mit echtem Papier: ganzer Bildschirm, mit zwei Fingern vergrößern, bei mehreren Seiten blättern.
struct OriginalPhotoView: View {
    @Environment(\.dismiss) private var dismiss
    let images: [UIImage]

    var body: some View {
        VStack(spacing: 0) {
            // Kopf wie in der Lesung: schließen links, Titel in der Mitte.
            HStack(spacing: 12) {
                Button { dismiss() } label: { RoundSymbol(symbol: "xmark") }.buttonStyle(.plain).accessibilityLabel(T("common.close"))
                Text(T("photo.original")).font(Typo.bold(17, .headline)).foregroundStyle(Ink.text).lineLimit(1).minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
                    .accessibilityAddTraits(.isHeader)
                Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
            }
            .padding(.horizontal, StyleMetrics.margin)
            .padding(.vertical, 6)
            TabView {
                ForEach(images.indices, id: \.self) { index in
                    ZoomableImage(image: images[index])
                        .accessibilityLabel(T("reading.page", index + 1, images.count))
                }
            }
            .tabViewStyle(.page(indexDisplayMode: images.count > 1 ? .always : .never))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .ignoresSafeArea(edges: .bottom)
        }
        .background(Ink.desk.ignoresSafeArea())
    }
}

struct ZoomableImage: UIViewRepresentable {
    let image: UIImage

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIScrollView {
        let scroll = UIScrollView()
        scroll.maximumZoomScale = 6
        scroll.showsHorizontalScrollIndicator = false
        scroll.showsVerticalScrollIndicator = false
        scroll.delegate = context.coordinator
        let view = UIImageView(image: image)
        view.contentMode = .scaleAspectFit
        view.isAccessibilityElement = false
        view.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(view)
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            view.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            view.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            view.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
            view.heightAnchor.constraint(equalTo: scroll.frameLayoutGuide.heightAnchor)
        ])
        context.coordinator.view = view
        return scroll
    }

    func updateUIView(_ scroll: UIScrollView, context: Context) {}

    final class Coordinator: NSObject, UIScrollViewDelegate {
        weak var view: UIImageView?
        func viewForZooming(in scrollView: UIScrollView) -> UIView? { view }
    }
}
