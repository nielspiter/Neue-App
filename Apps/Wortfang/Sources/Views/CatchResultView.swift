import SwiftUI
import PhotoCore

/// Ergebnis nach dem Foto: das eigene Foto mit einem Schild an jedem Ding. Ist die KI unsicher, trägt das Schild ein Fragezeichen,
/// und darunter steht genau dieses Wort zur Klärung, wenn möglich als Wahl zwischen zwei Wörtern. Jedes andere Schild lässt sich
/// antippen, anhören und ändern. Weiter unten: alle Wörter, gelesener Text, Name der Szene.
struct CatchResultView: View {
    @Environment(WortSpeicher.self) private var store
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @AppStorage(Lernsprache.key) private var target = Lernsprache.standard

    let image: UIImage
    let result: CaptureResult
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; mit der gespeicherten Szene oder `nil` (verworfen).
    let onDone: (SceneEntry?) -> Void

    @State private var words: [CaughtWord]
    /// Wie die KI jedes Wort vorgeschlagen hat, damit die Wahl zwischen zwei Wörtern umkehrbar bleibt.
    private let vorschlaege: [CaughtWord]
    @State private var title: String
    @State private var fokus: UUID?
    @State private var editing: CaughtWord?
    /// Rückfrage, bevor das Ergebnis verworfen wird: Es hat ein Gratis-Foto gekostet.
    @State private var fragtNach = false
    /// Zweizeilige Titel nehmen dem Foto Platz, nicht den Antworten darunter.
    @State private var kopfHoehe: CGFloat = 77

    private static let listenAnker = "liste"

    /// Das Beispiel-Ergebnis ohne Netzdienst ist italienisch; echte Ergebnisse kommen in der Lernsprache.
    private var sprache: String { isDemo ? DemoDaten.sprache : target }
    private var gross: Bool { schriftgroesse.isAccessibilitySize }
    private var unsicher: Int { words.filter { $0.brauchtPruefung(sprache: sprache) }.count }
    /// Das Wort unter dem Foto: angetippt, sonst das erste unsichere, sonst das erste.
    private var gezeigt: CaughtWord? {
        words.first { $0.id == fokus } ?? words.first { $0.brauchtPruefung(sprache: sprache) } ?? words.first
    }

    init(image: UIImage, result: CaptureResult, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (SceneEntry?) -> Void) {
        self.image = image
        self.result = result
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        let erkannt = result.items.filter { !$0.lemma.isEmpty }
        vorschlaege = erkannt
        _words = State(initialValue: erkannt)
        _title = State(initialValue: result.sceneTitle)
    }

    var body: some View {
        GeometryReader { geo in
            ScrollViewReader { leser in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        kopf.padding(.horizontal, Stil.rand).padding(.top, 1).padding(.bottom, 12)
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { kopfHoehe = $0 }
                        foto.frame(height: gross ? 212 : max(geo.size.height - 179 - kopfHoehe, 240))
                        klaerung(leser).padding(.horizontal, Stil.rand).padding(.top, 16)
                        if gross { vorbehalt.padding(.horizontal, Stil.rand).padding(.top, 16) }
                        rest.padding(.horizontal, Stil.rand).padding(.top, 28).id(Self.listenAnker)
                    }
                    .padding(.bottom, 24)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            sichern
                .padding(.horizontal, Stil.rand)
                .padding(.top, 10)
                .padding(.bottom, gross ? 8 : 22)
                .background(Stil.papier.ignoresSafeArea(edges: .bottom))
        }
        .wortGrund()
        .unterUhr()
        .confirmationDialog(T("catch.discard.title"), isPresented: $fragtNach, titleVisibility: .visible) {
            Button(T("catch.retake")) { onRetake() }
            Button(T("catch.discard.confirm"), role: .destructive) { onDone(nil) }
            Button(T("catch.discard.keep"), role: .cancel) {}
        } message: {
            Text(T("catch.discard.body"))
        }
        .sheet(item: $editing) { word in
            CaughtEditSheet(word: word, language: sprache, onSave: { ersetze($0) }, onDelete: {
                words.removeAll { $0.id == word.id }
            })
        }
    }

    // MARK: Kopf und Foto

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 0) {
            SeitenKopf(titel: TN("catch.caught", words.count), symbol: "xmark", ansage: T("common.close")) {
                if words.isEmpty { onDone(nil) } else { fragtNach = true }
            }
            // Ganz oben, bevor man das erste Wort liest: Das hier ist nicht das eigene Foto.
            if isDemo { DemoPill().padding(.bottom, 6) }
            if gross {
                // Größte Schrift: hier in einer Zeile, ganz unter dem gezeigten Wort; sonst bliebe für Foto und Frage kein Platz.
                Text(unsicher > 0 ? TN("catch.ai.unsure", unsicher) : T("catch.ai.short")).schrift(.notiz).foregroundStyle(Stil.leise)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                vorbehalt
            }
        }
    }

    private var vorbehalt: some View {
        Text(unsicher > 0 ? TN("catch.unsure", unsicher) : T("catch.suggestions.note"))
            .schrift(.notiz)
            .foregroundStyle(Stil.leise)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var foto: some View {
        // Größte Schrift: nur das gezeigte und die unsicheren Wörter tragen ein Schild. Die übrigen stehen in der Liste; Punkte ohne Wort
        // sagten nichts. Ihre Dinge bleiben trotzdem frei.
        let gezeigte = words.filter { !gross || $0.id == gezeigt?.id || $0.brauchtPruefung(sprache: sprache) }
        let nachbarn = words.filter { word in !gezeigte.contains { $0.id == word.id } }.compactMap { word -> CGRect? in
            guard let lage = word.lage else { return nil }
            let umfang = Dingmass.groesse(word.w, word.h)
            return CGRect(x: lage.x - umfang.width / 2, y: lage.y - umfang.height / 2, width: umfang.width, height: umfang.height)
        }
        let ohneDing = words.filter { $0.lage == nil }.count
        let teile = gezeigte.compactMap { word -> Schild? in
            guard let lage = word.lage else { return nil }
            let offen = word.brauchtPruefung(sprache: sprache)
            let zustand: SchildZustand = offen ? .unsicher : .wort
            return Schild(id: word.id, text: word.display.gesetzt, lage: lage, umfang: Dingmass.groesse(word.w, word.h), zustand: zustand)
        }
        // Das Wort, nach dem gefragt wird, ist im Bild, auch wenn wenig Höhe bleibt; was nicht zu sehen ist, wird gezählt.
        return SzenenFoto(bild: image, schilder: teile, ausschnitt: .alle, schrift: Schildschrift.groesse(schriftgroesse),
                          nachbarn: nachbarn, aussen: gross ? .keine : .alle, ohneDing: ohneDing, ansage: title, onTipp: { id in
            fokus = id
            if let word = words.first(where: { $0.id == id }) { Aussprache.shared.sprich(word.display, sprache: sprache) }
        })
    }

    // MARK: Ein Wort klären

    @ViewBuilder
    private func klaerung(_ leser: ScrollViewProxy) -> some View {
        if let word = gezeigt {
            let vorschlag = vorschlaege.first { $0.id == word.id } ?? word
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 12) {
                    if vorschlag.hatAlternative {
                        Text(T("catch.question")).schrift(.titel).foregroundStyle(Stil.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityAddTraits(.isHeader)
                    } else {
                        WortZeile(display: word.display, kurz: kurz(word), translation: word.translation, gross: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    TonKnopf(text: word.display, sprache: sprache)
                }
                if vorschlag.hatAlternative {
                    zweiWoerter(vorschlag, jetzt: word)
                } else if word.brauchtPruefung(sprache: sprache) {
                    Text(pruefText(word)).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("words.confirm")) {
                        Haptics.tick()
                        ersetze(word.alsGeprueft)
                        fokus = word.id
                    }
                    .buttonStyle(WortRandTaste())
                } else if !word.example.isEmpty {
                    Text(word.example.gesetzt).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        andere(word, hatWahl: vorschlag.hatAlternative)
                        Spacer(minLength: 0)
                        alle(leser)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        andere(word, hatWahl: vorschlag.hatAlternative)
                        alle(leser)
                    }
                }
            }
        } else {
            Text(T("words.empty")).schrift(.text).foregroundStyle(Stil.leise)
        }
    }

    private func andere(_ word: CaughtWord, hatWahl: Bool) -> some View {
        Button(hatWahl ? T("catch.other") : T("words.edit")) { editing = word }.buttonStyle(WortLinkTaste())
    }

    private func alle(_ leser: ScrollViewProxy) -> some View {
        Button {
            withAnimation(ruhig ? nil : .easeInOut(duration: 0.3)) { leser.scrollTo(Self.listenAnker, anchor: .top) }
        } label: {
            HStack(spacing: 6) {
                Text(T("catch.all"))
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).accessibilityHidden(true)
            }
        }
        .buttonStyle(WortLinkTaste())
    }

    @ViewBuilder
    private func zweiWoerter(_ vorschlag: CaughtWord, jetzt: CaughtWord) -> some View {
        let felder = Group {
            wahlFeld(vorschlag.alsGeprueft, aktiv: jetzt.geprueft && jetzt.lemma == vorschlag.lemma)
            wahlFeld(vorschlag.alsAlternative, aktiv: jetzt.geprueft && jetzt.lemma == vorschlag.altLemma)
        }
        if gross { VStack(spacing: 10) { felder } } else { HStack(spacing: 10) { felder } }
    }

    private func wahlFeld(_ word: CaughtWord, aktiv: Bool) -> some View {
        let form = RoundedRectangle(cornerRadius: Stil.radius, style: .continuous)
        return Button {
            Haptics.tick()
            ersetze(word)
            fokus = word.id
            Aussprache.shared.sprich(word.display, sprache: sprache)
        } label: {
            VStack(alignment: .leading, spacing: 1) {
                Text(word.display.gesetzt).schrift(.textStark).foregroundStyle(Stil.tinte)
                Text(word.translation.gesetzt).schrift(.klein).foregroundStyle(Stil.leise)
            }
            .multilineTextAlignment(.leading)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .background(form.fill(Stil.antwort))
            .overlay(form.strokeBorder(aktiv ? Stil.tinte : Stil.rahmen, lineWidth: aktiv ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(aktiv ? .isSelected : [])
    }

    private func ersetze(_ word: CaughtWord) {
        if let index = words.firstIndex(where: { $0.id == word.id }) { words[index] = word }
    }

    /// Warum nachgefragt wird: weil die KI unsicher ist oder weil ihre Angaben sich widersprechen.
    private func pruefText(_ word: CaughtWord) -> String {
        guard word.unsicher else { return T("catch.article.note") }
        return word.note.isEmpty ? T("catch.unsure.note") : word.note
    }

    private func kurz(_ word: CaughtWord) -> String? {
        Spickzettel.kurz(artikel: word.article, lemma: word.lemma, mehrzahl: word.plural, sprache: sprache, angabe: word.gender)
    }

    // MARK: Alle Wörter, Text, Name

    private var rest: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(TN("scene.words", words.count)).schrift(.zwischen).foregroundStyle(Stil.tinte)
                        .accessibilityAddTraits(.isHeader)
                    Text(Lernsprache.name(sprache)).schrift(.notiz).foregroundStyle(Stil.leise)
                }
                .padding(.bottom, 8)
                ForEach(words) { word in
                    Haarlinie()
                    zeile(word)
                }
                Haarlinie()
                Text(T("catch.review.note")).schrift(.klein).foregroundStyle(Stil.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(T("catch.scene")).schrift(.notizStark).foregroundStyle(Stil.tinte)
                TextField(T("catch.title.placeholder"), text: $title)
                    .schrift(.text)
                    .foregroundStyle(Stil.tinte)
                    .submitLabel(.done)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 50)
                    .overlay(RoundedRectangle(cornerRadius: Stil.radius, style: .continuous).strokeBorder(Stil.rahmen, lineWidth: 1))
            }
            if result.isText && !result.lines.isEmpty { TextZeilen(zeilen: result.lines) }
            SpickzettelBox(article: "", plural: "", language: sprache)
            VStack(alignment: .leading, spacing: 8) {
                if !result.tip.isEmpty {
                    Text(result.tip).schrift(.notiz).foregroundStyle(Stil.leise)
                        .fixedSize(horizontal: false, vertical: true)
                }
                SourceNote(.estimated, source: T("catch.source"))
            }
        }
    }

    private func zeile(_ word: CaughtWord) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Button { editing = word } label: {
                VStack(alignment: .leading, spacing: 2) {
                    WortZeile(display: word.display, kurz: kurz(word), translation: word.translation)
                    if !word.example.isEmpty {
                        Text(word.example.gesetzt).schrift(.klein).foregroundStyle(Stil.leise)
                    }
                    if word.brauchtPruefung(sprache: sprache) {
                        Text(T("word.review")).schrift(.kleinStark).foregroundStyle(Stil.tinte)
                    } else if word.geprueft {
                        Text(T("word.status.checked")).schrift(.klein).foregroundStyle(Stil.leise)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("catch.edit.hint"))
            TonKnopf(text: word.display, sprache: sprache)
        }
        .padding(.vertical, 10)
    }

    // MARK: Sichern

    private var sichern: some View {
        Button { save() } label: {
            VStack(spacing: 0) {
                Text(TN("catch.save.count", words.count))
                // Noch offene Wörter werden mitgesichert, kommen aber erst nach dem OK dran. Größte Schrift: Die Antworten darüber brauchen den Platz.
                if unsicher > 0, !schriftgroesse.isAccessibilitySize {
                    Text(TN("catch.save.open", unsicher))
                        .font(.footnote)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
            .buttonStyle(WortTaste(aktiv: !words.isEmpty))
            .disabled(words.isEmpty)
    }

    private func save() {
        let now = CoreClock.now
        let cards = words.map { $0.card(language: sprache, now: now) }
        let scene = store.addScene(title: title, language: sprache, words: cards, image: image,
                                   zeilen: result.isText ? result.lines : [], now: now)
        Haptics.success()
        onDone(scene)
    }
}

/// Gefangenes Wort vor dem Speichern ändern oder löschen; nach dem Ändern gilt es als geprüft.
struct CaughtEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CaughtWord
    /// Stand beim Öffnen: Daran erkennt die Korrektur, was der Nutzer geändert hat.
    private let vorher: CaughtWord
    let language: String
    let onSave: (CaughtWord) -> Void
    let onDelete: () -> Void

    init(word: CaughtWord, language: String, onSave: @escaping (CaughtWord) -> Void, onDelete: @escaping () -> Void) {
        _draft = State(initialValue: word)
        vorher = word
        self.language = language
        self.onSave = onSave
        self.onDelete = onDelete
    }

    var body: some View {
        NavigationStack {
            Form {
                WordFields(lemma: $draft.lemma, article: $draft.article, plural: $draft.plural, example: $draft.example,
                           exampleTranslation: $draft.exampleTranslation, translation: $draft.translation)
                Section {
                    SpickzettelBox(article: draft.article, lemma: draft.lemma, plural: draft.plural, language: language,
                                   gender: draft.berichtigt(aus: vorher, sprache: language).gender)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
                Section {
                    Button(T("edit.delete"), role: .destructive) {
                        onDelete()
                        dismiss()
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .wortGrund()
            .navigationTitle(T("edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        var word = draft.berichtigt(aus: vorher, sprache: language)
                        // Vom Nutzer geprüft: gilt als geprüft und darf in die Wiederholung.
                        word.geprueft = true
                        word.note = ""
                        onSave(word)
                        dismiss()
                    }
                    .disabled(draft.lemma.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
