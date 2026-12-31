import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: das Bild groß, darunter zuerst der eine Rat, dann warum, dann die Teile für den Schrank.
struct OutfitResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query private var garments: [Garment]
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    let image: UIImage
    /// Alle Fotos der Auswertung (Hauptfoto plus Zusatzfotos), für „neu auswerten“.
    let images: [UIImage]
    let analysis: OutfitAnalysis
    /// Angaben der ursprünglichen Auswertung (Anlass, Wetter, Schrank), für „neu auswerten“.
    let requestContext: [String: String]
    let isDemo: Bool
    let mode: AppRecipe.Mode
    let occasion: Occasion
    let onRetake: () -> Void
    /// Schließen; optional mit Bereich, der danach offen sein soll.
    let onDone: (String?) -> Void

    private enum Leave { case close, retake }

    @State private var selected: Set<Int> = []
    @State private var saved = false
    @State private var saving = false
    @State private var prepared = false
    @State private var current: OutfitAnalysis?
    @State private var reruns = 0
    @State private var questions = 0
    @State private var showCorrect = false
    @State private var leaving: Leave?
    @State private var wholePhoto = false
    /// Teile, die dieses Ergebnis gerade in den Schrank gelegt hat.
    @State private var added: Set<UUID> = []
    /// „Ist das dein …?“: Antworten und offenes Fenster.
    @State private var own = OwnQuestions()
    /// Bisherige Korrekturen und Notizen zu diesem Ergebnis.
    @State private var memory = Corrections.Memory()

    /// Ergebnis nach Korrekturen, sonst das ursprüngliche.
    private var shown: OutfitAnalysis { current ?? analysis }
    private var isPiece: Bool { mode != .outfit }

    var body: some View {
        Group {
            if !shown.isUsable {
                if LookVariant.shown(lookRaw) == .bold { retake } else { notRecognised }
            } else if mode == .buy { buyContent } else { content }
        }
        .pageGround()
        .onAppear(perform: prepare)
        .sheet(isPresented: $showCorrect) {
            CorrectPiecesView(
                items: shown.items, garments: garments, rerunsLeft: Corrections.maxReruns - reruns, canRerun: !isDemo,
                onRerun: rerun, onApply: { edits in
                    memory = memory.adding(edits, original: shown.items, note: "")
                    adopt(Corrections.apply(edits, to: shown))
                }
            )
        }
        .confirmationDialog(T("result.leave.title"), isPresented: Binding { leaving != nil } set: { if !$0 { leaving = nil } },
                            titleVisibility: .visible) {
            Button(T("result.leave.yes"), role: .destructive) {
                let way = leaving
                leaving = nil
                if way == .retake { onRetake() } else { onDone(nil) }
            }
            Button(T("common.cancel"), role: .cancel) { leaving = nil }
        } message: { Text(T("result.leave.body")) }
        .confirmationDialog(own.asking.flatMap(question) ?? "", isPresented: Binding { own.asking != nil } set: { if !$0 { own.windowClosed() } },
                            titleVisibility: .visible) {
            if let index = own.asking {
                ForEach(guesses(index).prefix(3)) { garment in
                    Button(guesses(index).count > 1 ? garment.name : T("own.yes")) { answer(index, .existing(garment.uid), inWindow: true) }
                }
                Button(T("own.new")) { answer(index, .new, inWindow: true) }
            }
            Button(T("common.cancel"), role: .cancel) { own.cancel() }
        }
    }

    // MARK: Ist das dein …?

    /// Das eigene Teil hinter einem erkannten: erst die eigene Antwort, sonst sicher Wiedererkanntes.
    private func owner(_ index: Int) -> Garment? {
        guard shown.items.indices.contains(index) else { return nil }
        switch own.answers[index] {
        case .existing(let id): return garments.first { $0.uid == id }
        case .new: return nil
        case nil: return Wardrobe.match(shown.items[index], in: garments)
        }
    }

    /// Ähnliche eigene Teile, nach denen noch gefragt werden muss. Beim Kauf ist das Teil neu, da gibt es nichts zu fragen.
    private func guesses(_ index: Int) -> [Garment] {
        guard mode != .buy, !saved, own.answers[index] == nil, shown.items.indices.contains(index) else { return [] }
        return Wardrobe.guesses(shown.items[index], in: garments)
    }

    private func question(_ index: Int) -> String? {
        let list = guesses(index)
        guard let first = list.first else { return nil }
        return list.count > 1 ? T("own.ask.several", shown.items[index].name) : T("own.ask", first.name)
    }

    private func answer(_ index: Int, _ choice: OwnAnswer, inWindow: Bool = false) {
        Haptics.tick()
        var goesOn = false
        if inWindow { goesOn = own.answerInWindow(index, choice) } else { own.answerInRow(index, choice) }
        // Outfit: zählt als getragen. Einzelteil: nur ein wirklich neues kommt dazu.
        let isNew = choice == .new
        if isPiece && !isNew { selected.remove(index) } else { selected.insert(index) }
        // Weiter geht es nur, wenn vorher „Speichern“ getippt wurde.
        guard goesOn else { return }
        Task { @MainActor in
            // Erst die eine Frage schließen, dann die nächste zeigen oder speichern.
            try? await Task.sleep(nanoseconds: 400_000_000)
            if isPiece && selected.isEmpty { return }
            await save()
        }
    }

    private func ownQuestion(_ index: Int, _ list: [Garment]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                ForEach(list.prefix(1)) { garment in GarmentPiece(garment: garment).frame(width: 56, height: 64) }
                Text(question(index) ?? "").font(Face.strong).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            FlowLayout(spacing: 24) {
                if list.count == 1, let only = list.first {
                    Button(T("own.yes")) { answer(index, .existing(only.uid)) }
                } else {
                    Menu {
                        ForEach(list) { garment in Button(garment.name) { answer(index, .existing(garment.uid)) } }
                    } label: { Text(T("own.pick")).font(Face.body).foregroundStyle(Tone.ink).frame(minHeight: 44).contentShape(Rectangle()) }
                }
                Button(T("own.new")) { answer(index, .new) }
            }
            .buttonStyle(TextButtonStyle())
        }
        .padding(.top, 10).overlay(alignment: .bottom) { Hairline() }
    }

    /// Ein ausgewertetes Foto hat einen Check gekostet: nicht mit einem Tipp verlieren.
    private func leave(_ way: Leave) {
        if saved || !shown.isUsable {
            if way == .retake { onRetake() } else { onDone(saved && isPiece ? "closet" : nil) }
        } else {
            leaving = way
        }
    }

    // MARK: Nichts erkannt

    /// Neue Gestaltung.
    private var retake: some View {
        RetakeView(image: image, title: shown.noneTitle, note: shown.note, isPiece: isPiece, several: shown.severalPeople == true,
                   onClose: { leave(.close) }, onRetake: onRetake)
    }

    private var notRecognised: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack { Spacer(); closeButton }
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(height: 300).frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                Text(shown.noneTitle).font(Face.title).foregroundStyle(Tone.ink).padding(.top, 10)
                Text(shown.noneBody).font(Face.body).foregroundStyle(Tone.muted)
                Text(T("result.none.free")).font(Face.small).foregroundStyle(Tone.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("result.retake"), action: onRetake).buttonStyle(.ink)
                .padding(.horizontal, 24).padding(.vertical, 10).background(Tone.page).softEdge()
        }
    }

    // MARK: Ergebnis

    private var content: some View {
        GeometryReader { geo in page(geo.size, insets: geo.safeAreaInsets) }
            .overlay(alignment: .top) { if isFitted { Color.clear.frame(height: 1).underClock() } else { clockVeil } }
            .overlay(alignment: .top) { topBar }
            .safeAreaInset(edge: .bottom) { actions }
    }

    /// Heller, im Dunkeln dunkler Verlauf unter der Uhr: Uhrzeit und Akku bleiben auf jedem Foto lesbar.
    private var clockVeil: some View {
        // Der Verlauf reicht als Ganzes vom oberen Rand bis hinter die Knöpfe, sonst endet er unter der Uhr mit einer sichtbaren Kante.
        let stops = [Gradient.Stop(color: Tone.page.opacity(0.6), location: 0), Gradient.Stop(color: Tone.page.opacity(0.44), location: 0.4),
                     Gradient.Stop(color: Tone.page.opacity(0.14), location: 0.75), Gradient.Stop(color: Tone.page.opacity(0), location: 1)]
        return LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom).ignoresSafeArea(edges: .top).frame(height: 64)
            .allowsHitTesting(false).accessibilityHidden(true)
    }

    /// Das Foto nimmt ein Drittel der Höhe, damit Rat und Tausch im ersten Bild stehen. Antippen zeigt es ganz.
    private func page(_ size: CGSize, insets: EdgeInsets) -> some View {
        let big = typeSize.isAccessibilitySize
        let screen = size.height + insets.top + insets.bottom
        let height = wholePhoto ? wholeHeight(width: size.width) : (screen / (big ? 4 : 3)).rounded()
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    photo(height: height, top: insets.top)
                    VStack(alignment: .leading, spacing: 0) {
                        if isDemo { Text(T("result.demo")).font(Face.smallStrong).foregroundStyle(Tone.warn).padding(.bottom, 10) }
                        LookLead(analysis: shown, isPiece: isPiece)
                    }
                    .padding(.horizontal, 24).padding(.top, 24)
                }
                // Größte Schrift: Der Rat füllt den ersten Bildschirm, sonst schaute vom Tausch nur ein Streifen Hosenbund hervor.
                .frame(minHeight: big ? size.height + insets.top : 0, alignment: .top)
                VStack(alignment: .leading, spacing: 0) {
                    LookReport(analysis: shown, isPiece: isPiece, garments: garments, titled: false)
                    further
                }
                .padding(.horizontal, 24).padding(.bottom, 24)
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    /// Hochkant: Quer beschnitten bliebe vom Outfit nur die Hüfte, darum steht das Foto ganz zwischen den Knöpfen.
    private var isTall: Bool { image.size.width < image.size.height * 1.2 }

    /// Das hohe Foto steht gerade klein und ganz auf der Seite.
    private var isFitted: Bool { isTall && !wholePhoto }

    private func wholeHeight(width: CGFloat) -> CGFloat {
        guard image.size.width > 0 else { return width }
        return width * image.size.height / image.size.width
    }

    /// Vor dem Kauf: kein randloses Foto, sondern das Teil selbst am Faden mit den Kombis von zu Hause.
    private var buyContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let item = shown.items.first {
                    BuyReport(item: item, photo: image, match: ClosetMatch.check(item.piece, closet: before.map(\.piece)), garments: before,
                              isDemo: isDemo)
                        .padding(.top, 10)
                }
                further
            }
            .padding(.horizontal, 24).padding(.bottom, 24)
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar.padding(.bottom, 6).background(Tone.page) }
        .safeAreaInset(edge: .bottom) { actions }
    }

    /// Der Schrank ohne das eben gekaufte Teil, sonst hieße es nach dem Speichern „So etwas hast du schon“.
    private var before: [Garment] { garments.filter { !added.contains($0.uid) } }

    /// Unter dem eigentlichen Ergebnis: Teile speichern, korrigieren, nachfragen, Hinweis zur KI.
    @ViewBuilder
    private var further: some View {
        pieces.padding(.top, 32)
        if !isDemo && shown.isRated {
            FollowUpSection(isPiece: isPiece, questionsLeft: Corrections.maxQuestions - questions, ask: askFollowUp)
                .padding(.top, 32)
        }
        if mode == .buy || isTall {
            Button { leave(.retake) } label: { TapRow(title: T("result.retake"), symbol: "camera") }.buttonStyle(.plain).padding(.top, 12)
        }
        if mode == .buy {
            Text(T("buy.footer", before.count)).font(Face.small).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 28)
        }
        Text(T("result.only.clothes")).font(Face.small).foregroundStyle(Tone.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.top, mode == .buy ? 12 : 28)
    }

    @ViewBuilder
    private func picture(top: CGFloat) -> some View {
        if isFitted {
            Image(uiImage: image).resizable().scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.top, top + 6)
        } else {
            Image(uiImage: image).resizable().scaledToFill()
        }
    }

    private func photo(height: CGFloat, top: CGFloat) -> some View {
        Color.clear.frame(height: height)
            .overlay { picture(top: top) }
            .clipped()
            .contentShape(Rectangle())
            .onTapGesture { withAnimation(Moves.snappy) { wholePhoto.toggle() } }
            .accessibilityLabel(isPiece ? T("result.photo.piece") : T("result.photo"))
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            closeButton
            Spacer(minLength: 0)
            if mode != .buy && !isTall {
                Button(T("result.retake")) { leave(.retake) }.buttonStyle(PillButtonStyle(fill: barFill))
            }
            ShareLink(item: Image(uiImage: image), message: Text(ShareSummary.text(shown)),
                      preview: SharePreview(shown.rating.verdict, image: Image(uiImage: image))) {
                Image(systemName: "square.and.arrow.up").font(.system(size: 16, weight: .medium)).foregroundStyle(Tone.ink)
                    .frame(width: 44, height: 44).background(barFill, in: Circle()).contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("result.share"))
        }
        // Schließen links und Teilen rechts stehen auf den Kanten des Textes darunter.
        .padding(.horizontal, 24).padding(.top, 6)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Auf dem Foto heben sich die Knöpfe in Seitenfarbe ab, auf der Seite selbst in ruhigem Grau.
    private var barFill: Color { mode == .buy || !shown.isUsable || isFitted ? Tone.soft : Tone.page }

    private var closeButton: some View {
        Button { leave(.close) } label: {
            Image(systemName: "xmark").font(.system(size: 16, weight: .medium)).foregroundStyle(Tone.ink)
                .frame(width: 44, height: 44).background(barFill, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.close"))
    }

    // MARK: Teile

    private var pieces: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(isPiece ? T("result.pieces.piece") : T("result.pieces"))
            Text(piecesHint).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4).padding(.bottom, 8)
            ForEach(Array(shown.items.enumerated()), id: \.offset) { index, item in
                pieceRow(index, item)
                let list = guesses(index)
                if !list.isEmpty { ownQuestion(index, list) }
            }
            if !saved {
                Button { showCorrect = true } label: { TapRow(title: T("correct.open"), detail: T("correct.open.sub")) }.buttonStyle(.plain)
            }
        }
    }

    private var piecesHint: String {
        if mode == .buy { return T("result.pieces.hint.buy") }
        return isPiece ? T("result.pieces.hint.piece") : T("result.pieces.hint")
    }

    private func pieceRow(_ index: Int, _ item: DetectedItem) -> some View {
        let match = owner(index)
        let on = selected.contains(index)
        let isOpen = !guesses(index).isEmpty
        return Button {
            guard !saved, !saving else { return }
            // Erst klären, ob es das eigene Teil ist: Sonst entstünde ein doppeltes.
            if isOpen { own.openFromRow(index); return }
            Haptics.tick()
            if on { selected.remove(index) } else { selected.insert(index) }
        } label: {
            HStack(spacing: 14) {
                Group {
                    if let match { GarmentPiece(garment: match) } else { GarmentFigure(cut: item.cut, hex: item.colorHex) }
                }
                .frame(width: 56, height: 64)
                VStack(alignment: .leading, spacing: 3) {
                    Text(match?.name ?? item.name).font(Face.body).foregroundStyle(Tone.ink)
                    Text(pieceNote(item, match: match, on: on)).font(Face.small)
                        .foregroundStyle(Unconfirmed.needsCheck(item) ? Tone.warn : Tone.muted)
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: on ? "checkmark.circle.fill" : isOpen ? "questionmark.circle" : "circle").font(.title2)
                    .foregroundStyle(on ? Tone.ink : Tone.muted)
            }
            .padding(.vertical, 10).contentShape(Rectangle())
            .overlay(alignment: .bottom) { if !isOpen { Hairline() } }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func pieceNote(_ item: DetectedItem, match: Garment?, on: Bool) -> String {
        if match != nil {
            if isPiece { return on ? T("result.piece.second") : T("result.piece.have") }
            return T("result.piece.owned")
        }
        if Unconfirmed.needsCheck(item) { return T("item.conf.unsure") }
        return item.garmentCategory.title + ", " + item.colorName
    }

    private var actions: some View {
        VStack(spacing: 0) {
            if saved {
                Button(isPiece ? T("result.saved.piece") : T("result.saved")) { onDone(isPiece ? "closet" : "today") }.buttonStyle(.ink)
            } else {
                Button { Task { await save() } } label: {
                    if saving { ProgressView().tint(Tone.ink) } else { Text(saveTitle) }
                }
                .buttonStyle(.ink)
                .disabled(saving || (isPiece && selected.isEmpty && !shown.items.indices.contains { !guesses($0).isEmpty }))
            }
        }
        .padding(.horizontal, 24).padding(.vertical, 10)
        .background(Tone.page).softEdge()
    }

    private var saveTitle: String {
        switch mode {
        case .buy: return T("result.save.bought")
        case .piece: return T("result.save.piece")
        case .outfit: return T("result.save")
        }
    }

    // MARK: Neu auswerten und nachfragen

    /// Mit den Korrekturen noch einmal auswerten (gleiches Foto, zählt nicht als neue Auswertung).
    private func rerun(_ edits: [PieceEdit], _ note: String) async -> String? {
        let jpegs = (images.isEmpty ? [image] : images).compactMap { ImagePrep.uploadJPEG($0) }
        guard reruns < Corrections.maxReruns, !jpegs.isEmpty else { return T("correct.failed") }
        let request = Corrections.rerunRequest(requestContext, analysis: shown, edits: edits, note: note, memory: memory)
        do {
            let fresh = try await core.analysis.analyze(OutfitAnalysis.self, imagesJPEG: jpegs, context: request)
            guard fresh.isUsable else { return T("correct.failed") }
            reruns += 1
            memory = memory.adding(edits, original: shown.items, note: note)
            adopt(fresh)
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    /// Nachfrage mit demselben Foto; zählt nicht als neue Auswertung, höchstens `Corrections.maxQuestions`-mal.
    private func askFollowUp(_ question: String) async -> Result<String, FollowUpSection.FollowUpError> {
        let jpegs = (images.isEmpty ? [image] : images).compactMap { ImagePrep.uploadJPEG($0) }
        guard questions < Corrections.maxQuestions, !jpegs.isEmpty else { return .failure(.init(message: T("ask.failed"))) }
        let request = Corrections.questionRequest(requestContext, analysis: shown, question: question, memory: memory)
        do {
            let reply = try await core.analysis.analyze(OutfitAnalysis.self, imagesJPEG: jpegs, context: request)
            let answer = (reply.answer ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !answer.isEmpty else { return .failure(.init(message: T("ask.failed"))) }
            questions += 1
            return .success(answer)
        } catch {
            return .failure(.init(message: error.localizedDescription))
        }
    }

    private func adopt(_ fresh: OutfitAnalysis) {
        Haptics.success()
        withAnimation(Moves.snappy) { current = fresh }
        own.reset()
        prepared = false
        prepare()
    }

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        let open = Set(shown.items.indices.filter { !guesses($0).isEmpty })
        selected = SavePlan.preselected(shown.items, known: shown.items.map { Wardrobe.match($0, in: garments) != nil }, isPiece: isPiece, open: open)
    }

    // MARK: Speichern

    private func save() async {
        guard !saving, !saved else { return }
        // Nichts still doppelt anlegen und nichts still weglassen: Offene Fragen kommen zuerst.
        guard own.pressSave(firstOpen: shown.items.indices.first { !guesses($0).isEmpty }) else { return }
        saving = true
        // Ein einzelnes Teil kommt freigestellt in den Schrank; ein Foto mit mehreren Teilen taugt nicht als Bild eines Teils.
        let single = isPiece && shown.items.count == 1
        let prepared = single ? await Cutout.prepare(image) : nil
        let pieceImage = prepared?.photo
        var worn: [Garment] = []
        var names = garments.map(\.name)
        for (index, item) in shown.items.enumerated() where selected.contains(index) {
            if !isPiece, let existing = owner(index) {
                if !worn.contains(where: { $0.uid == existing.uid }) { worn.append(existing) }
                continue
            }
            let garment = Garment(item: item, photo: pieceImage)
            // Mensch im Bild: Das Foto blieb ganz, also bitte ansehen.
            if prepared?.person == true { garment.needsCheck = true }
            garment.name = Wardrobe.freeName(item.name, taken: names)
            names.append(garment.name)
            context.insert(garment)
            added.insert(garment.uid)
            if !isPiece { worn.append(garment) }
        }
        if !isPiece {
            let small = Cutout.shrink(image, to: 900).jpegData(compressionQuality: 0.75)
            context.insert(Look(analysis: shown, occasion: occasion, isPiece: false, photo: small))
        }
        // Nicht gespeichert: Das Ergebnis bleibt offen, und „Speichern“ steht weiter da.
        guard context.keep() else {
            added = []
            saving = false
            return
        }
        if worn.isEmpty {
            Wardrobe.evaluate(context: context, badges: badges)
            Haptics.success()
        } else {
            Wardrobe.wear(worn, occasion: occasion, context: context, badges: badges)
        }
        core.notePositiveMoment()
        saving = false
        withAnimation(Moves.snappy) { saved = true }
    }
}

/// Was beim Speichern vorausgewählt ist.
enum SavePlan {
    /// Outfit: alles sicher Erkannte (Bekanntes zählt dann als heute getragen). Einzelteil: nur was noch nicht im
    /// Schrank ist. Unsicheres nie: erst ansehen oder korrigieren (Messlatte Nr. 37).
    /// `open`: Stellen, an denen ein eigenes Teil sehr ähnlich ist. Danach wird erst gefragt.
    static func preselected(_ items: [DetectedItem], known: [Bool], isPiece: Bool, open: Set<Int> = []) -> Set<Int> {
        Set(items.indices.filter { index in
            if open.contains(index) { return false }
            let isKnown = known.indices.contains(index) && known[index]
            if isPiece && isKnown { return false }
            return isKnown || !Unconfirmed.needsCheck(items[index])
        })
    }
}

// MARK: - Auswertung

/// Der eine Rat, der oben steht: eine Änderung, sonst das Urteil.
struct LookLead: View {
    let analysis: OutfitAnalysis
    let isPiece: Bool

    var body: some View {
        let tip = isPiece || !analysis.isRated ? nil : analysis.improvements.first?.tip
        Text(tip ?? analysis.rating.verdict).font(Face.title).tracking(-0.4).foregroundStyle(Tone.ink)
            .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
    }
}

/// Die eigentliche Auswertung; auch im Verlauf wiederverwendet.
struct LookReport: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.colorScheme) private var scheme
    let analysis: OutfitAnalysis
    let isPiece: Bool
    let garments: [Garment]
    /// Nach dem Foto steht der Rat schon darüber.
    var titled = true

    /// Der eine Rat, der oben steht: eine Änderung, sonst das Urteil.
    private var lead: Improvement? { isPiece || !analysis.isRated ? nil : analysis.improvements.first }
    private var further: [Improvement] { lead == nil ? analysis.improvements : Array(analysis.improvements.dropFirst()) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if titled { LookLead(analysis: analysis, isPiece: isPiece) }
            if analysis.isRated {
                rated
            } else {
                Text(T("result.not.rated")).font(Face.body).foregroundStyle(Tone.muted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            }
        }
    }

    @ViewBuilder
    private var rated: some View {
        // Erst der Rat, dann sein Bild, dann die Begründung.
        if let lead { swap(lead) }
        Text(analysis.rating.summary).font(Face.body).foregroundStyle(Tone.muted)
            .fixedSize(horizontal: false, vertical: true).padding(.top, lead == nil ? 10 : 16)
        SectionTitle(T("result.why")).padding(.top, 32).padding(.bottom, 4)
        aspect(T("result.colors"), analysis.rating.colors, analysis.rating.colorsWhy)
        aspect(T("result.coherence"), analysis.rating.coherence, analysis.rating.coherenceWhy)
        aspect(T("result.occasion"), analysis.rating.occasionMatch, analysis.rating.occasionWhy)
        // Was schon passt, steht vor allem Weiteren: Man soll auch wissen, was so bleiben kann.
        if !analysis.strengths.isEmpty {
            SectionTitle(T("result.good")).padding(.top, 32).padding(.bottom, 4)
            ForEach(analysis.strengths, id: \.self) { item in line(item, "") }
        }
        if analysis.rating.confidence == "low" {
            Text(T("result.conf.low")).font(Face.small).foregroundStyle(Tone.warn)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 12)
        }
        if !further.isEmpty {
            SectionTitle(T("result.improve")).padding(.top, 32).padding(.bottom, 4)
            ForEach(further, id: \.self) { item in line(item.tip, item.swapTo) }
        }
        if !analysis.pairings.isEmpty {
            SectionTitle(T("result.pairings")).padding(.top, 32).padding(.bottom, 4)
            ForEach(analysis.pairings, id: \.self) { item in line(item.idea, item.ownedPiece) }
        }
        if !analysis.careTip.isEmpty {
            SectionTitle(T("result.care")).padding(.top, 32).padding(.bottom, 6)
            Text(analysis.careTip).font(Face.body).foregroundStyle(Tone.ink).fixedSize(horizontal: false, vertical: true)
        }
        if !analysis.note.isEmpty {
            Text(analysis.note).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
        }
    }

    /// Der Tausch als Bild: Der Faden führt vom Teil, das bleibt, zum neuen. Das alte liegt blass daneben, ohne Faden. Nur wenn das
    /// neue wirklich im Schrank liegt.
    @ViewBuilder
    private func swap(_ item: Improvement) -> some View {
        if let new = Wardrobe.owned(item.swapTo, in: garments) {
            let kept = keptItem(for: new, without: item.swapFrom)
            let big = typeSize.isAccessibilitySize
            let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
            layout {
                HStack(alignment: .top, spacing: 0) {
                    if let kept { swapPiece(picture(of: kept), name: Wardrobe.match(kept, in: garments)?.name ?? kept.name) }
                    swapPiece(GarmentPiece(garment: new), name: new.name)
                }
                .frame(maxWidth: .infinity)
                .overlay(alignment: .top) {
                    GeometryReader { geo in
                        let line = Self.thread(from: kept?.garmentCategory, to: new.category, in: geo.size.width)
                        Twine(line: ThreadPath(line: line), width: 3, ends: kept == nil ? .finish : .both)
                    }
                    .frame(height: 128)
                }
                instead(item.swapFrom).frame(width: big ? nil : 96)
            }
            .padding(.top, 18)
        }
    }

    /// Das Teil vom Foto, das zum neuen anbehalten wird.
    private func keptItem(for new: Garment, without old: String) -> DetectedItem? {
        let order: [GarmentCategory] = [.top, .bottom, .dress, .outerwear, .shoes]
        let rest = analysis.items.filter { $0.name.lowercased() != old.lowercased() && $0.garmentCategory != new.category }
        for category in order {
            if let found = rest.first(where: { $0.garmentCategory == category }) { return found }
        }
        return nil
    }

    @ViewBuilder
    private func picture(of item: DetectedItem) -> some View {
        if let match = Wardrobe.match(item, in: garments) {
            GarmentPiece(garment: match)
        } else {
            GarmentFigure(cut: item.cut, hex: item.colorHex)
        }
    }

    /// Das alte Teil: blass, mit „statt“ über dem Namen.
    @ViewBuilder
    private func instead(_ name: String) -> some View {
        let old = Wardrobe.owned(name, in: garments)
        let detected = analysis.items.first { $0.name.lowercased() == name.lowercased() }
        if old != nil || detected != nil {
            VStack(spacing: 8) {
                Group {
                    if let old { GarmentPiece(garment: old) } else if let detected { picture(of: detected) }
                }
                .frame(height: 128)
                // Auf Schwarz bliebe Helles bei 45 % dunkelgrau: Dort nur wenig zurücknehmen.
                .opacity(scheme == .dark ? 0.7 : 0.45)
                VStack(spacing: 0) {
                    Text(T("result.instead")).font(Face.smallStrong)
                    Text(old?.name ?? detected?.name ?? name).font(Face.small).lineLimit(3)
                }
                .foregroundStyle(Tone.muted).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
        }
    }

    /// Von der Schulter oder Hüfte des bleibenden Teils zur Seite des neuen; ohne bleibendes Teil vom Rand herein.
    private static func thread(from kept: GarmentCategory?, to new: GarmentCategory, in width: CGFloat) -> Path {
        let goal = side(of: new)
        guard let kept else { return ThreadRow.link(from: CGPoint(x: -40, y: goal.height + 10), to: CGPoint(x: width / 2 - goal.width, y: goal.height), sag: 12) }
        let begin = side(of: kept)
        let start = CGPoint(x: width * 0.25 + begin.width, y: begin.height)
        let end = CGPoint(x: width * 0.75 - goal.width, y: goal.height)
        return ThreadRow.link(from: start, to: end, sag: 16)
    }

    /// Wo der Faden in einem 128 hohen Bild steckt: Abstand von der Mitte und Höhe.
    private static func side(of category: GarmentCategory) -> CGSize {
        switch category {
        case .top, .outerwear: return CGSize(width: 37, height: 32)
        case .bottom: return CGSize(width: 19, height: 34)
        case .dress: return CGSize(width: 11, height: 34)
        case .shoes: return CGSize(width: 26, height: 66)
        case .bag: return CGSize(width: 32, height: 84)
        case .accessory: return CGSize(width: 8, height: 40)
        }
    }

    private func swapPiece<Picture: View>(_ picture: Picture, name: String) -> some View {
        VStack(spacing: 8) {
            picture.frame(height: 128)
            Text(name).font(Face.small).foregroundStyle(Tone.muted).multilineTextAlignment(.center).lineLimit(3)
                .padding(.horizontal, 6)
        }
        .frame(maxWidth: .infinity)
    }

    private func aspect(_ title: String, _ level: Level, _ why: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title + ": " + level.title).font(Face.strong).foregroundStyle(Tone.ink)
            if !why.isEmpty { Text(why).font(Face.body).foregroundStyle(Tone.muted) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Hairline() }
        .accessibilityElement(children: .combine)
    }

    private func line(_ text: String, _ pieceName: String) -> some View {
        let owned = Wardrobe.owned(pieceName, in: garments)
        return HStack(spacing: 14) {
            if let owned {
                GarmentPiece(garment: owned).frame(width: 56, height: 64)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(text).font(Face.body).foregroundStyle(Tone.ink)
                if !pieceName.isEmpty {
                    Text(owned == nil ? pieceName : T("result.inCloset", pieceName)).font(Face.small).foregroundStyle(Tone.muted)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Hairline() }
        .accessibilityElement(children: .combine)
    }
}

/// Kauf-Check: Was bringt das Teil dem eigenen Schrank? Das neue Teil hängt am Faden, der zu den Kombis führt, die damit
/// entstehen. Gerechnet auf dem iPhone mit allen eigenen Teilen.
struct BuyReport: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let item: DetectedItem
    let photo: UIImage
    let match: ClosetMatch
    let garments: [Garment]
    let isDemo: Bool
    @State private var cutout: UIImage?

    private struct Branch: Identifiable {
        let id: Int
        let pieces: [Garment]
        var name: String { pieces.map(\.name).joined(separator: " + ") }
    }

    private func owned(_ ids: [UUID]) -> [Garment] { ids.compactMap { id in garments.first { $0.uid == id } } }

    /// Wohin der Faden führt: zum ähnlichsten eigenen Teil, sonst zu höchstens drei neuen Kombis.
    private var branches: [Branch] {
        let lists: [[UUID]]
        if match.verdict == .similarOwned {
            lists = match.similar.prefix(1).map { [$0] }
        } else if match.verdict == .tooFewPieces {
            lists = []
        } else {
            lists = ClosetMatch.varied(match.outfits, count: 3)
        }
        return lists.enumerated().map { Branch(id: $0.offset, pieces: owned($0.element)) }.filter { !$0.pieces.isEmpty }
    }

    private var more: Int { match.verdict == .similarOwned || match.verdict == .tooFewPieces ? 0 : max(match.outfits.count - 3, 0) }

    var body: some View {
        let branches = self.branches
        let big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            if isDemo { Text(T("result.demo")).font(Face.smallStrong).foregroundStyle(Tone.warn).padding(.bottom, 6) }
            Text(headline).font(big ? Face.title : Face.hero).tracking(-0.6).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            if match.verdict != .worthIt {
                Text(detail).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
            newPiece.padding(.top, 14)
            if !branches.isEmpty {
                BuyThreads(count: big ? 1 : branches.count).frame(height: 84).padding(.top, -10).padding(.bottom, -12)
                    // Über den Kombis, damit man den Einstich in der Schulter sieht.
                    .zIndex(1)
                let layout = big ? AnyLayout(VStackLayout(spacing: 24)) : AnyLayout(HStackLayout(alignment: .top, spacing: BuyThreads.gap))
                layout { ForEach(branches) { branch($0) } }
                if more > 0 {
                    Text(T("buy.more", more)).font(.subheadline).foregroundStyle(Tone.muted)
                        .frame(maxWidth: .infinity).padding(.top, 12)
                }
            }
            let similar = owned(match.similar)
            if similar.count > 1 {
                SectionTitle(T("buy.similar")).padding(.top, 32).padding(.bottom, 12)
                row(similar)
            }
            let alike = owned(match.alike)
            if !alike.isEmpty {
                SectionTitle(T("buy.alike")).padding(.top, 32)
                Text(T("buy.alike.sub")).font(Face.small).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4).padding(.bottom, 12)
                row(alike)
            }
            let partners = owned(match.combines)
            if !partners.isEmpty {
                SectionTitle(T("buy.combines")).padding(.top, 40).padding(.bottom, 12)
                row(partners)
            }
            // Erst beim Rollen: Über dem festen Knopf stand der Satz sonst halb ausgeblendet.
            if match.verdict == .worthIt {
                Text(detail).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, partners.isEmpty ? 48 : 24)
            }
        }
        .task { if cutout == nil { cutout = await Self.cut(photo) } }
    }

    /// Das fotografierte Teil, sobald es geht freigestellt.
    private var newPiece: some View {
        let picture = cutout ?? photo
        return Image(uiImage: picture).resizable().scaledToFit()
            .clipShape(RoundedRectangle(cornerRadius: PhotoCache.isCutout(picture) ? 0 : 16, style: .continuous))
            .rimmedInDark()
            .frame(maxWidth: .infinity).frame(height: picture.size.width > picture.size.height ? 130 : 162)
            .accessibilityLabel(item.name)
    }

    private static func cut(_ image: UIImage) async -> UIImage? {
        // Schon freigestellt (Beispiel): nichts zu tun.
        if PhotoCache.isCutout(image) { return image }
        return await Cutout.prepare(image).photo.flatMap(UIImage.init(data:))
    }

    private func branch(_ branch: Branch) -> some View {
        let single = branch.pieces.count == 1 ? branch.pieces.first : nil
        return VStack(spacing: 10) {
            if let single {
                GarmentPiece(garment: single).frame(height: 152)
            } else {
                OutfitFigure(pieces: branch.pieces.map { FigurePiece($0, side: 420) }, height: 168, showsShoes: false)
            }
            Text(branch.name).font(.subheadline).foregroundStyle(Tone.muted).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var headline: String {
        switch match.verdict {
        case .worthIt:
            guard match.newOutfits > 0 else { return T("buy.worth.plain") }
            // Nur bei Schuhen passt der Satz in jeder Sprache zur Mehrzahl.
            return item.garmentCategory == .shoes ? T("buy.worth.shoes", match.newOutfits) : T("buy.worth", match.newOutfits)
        case .similarOwned: return T("buy.similar.title")
        case .fewMatches: return match.newOutfits > 0 ? T("buy.few", match.newOutfits) : T("buy.none")
        case .tooFewPieces: return T("buy.unsure")
        }
    }

    private var detail: String {
        switch match.verdict {
        case .worthIt: return T("buy.worth.sub")
        case .similarOwned: return match.newOutfits > 0 ? T("buy.similar.sub", match.newOutfits) : T("buy.similar.sub.none")
        case .fewMatches: return T("buy.few.sub")
        case .tooFewPieces: return T("buy.unsure.sub")
        }
    }

    private func row(_ list: [Garment]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 10) {
                ForEach(list.prefix(20), id: \.uid) { garment in ClosetCell(garment: garment).frame(width: 104) }
            }
        }
        .scrollClipDisabled()
    }
}

/// Fäden vom Teil oben, jeder aus seinem eigenen Einstich, zu einer bis drei Spalten unten.
struct BuyThreads: View {
    /// Abstand der Spalten darunter.
    static let gap: CGFloat = 8
    /// Abstand der Einstiche oben, damit die Fäden nicht zu einem Fleck zusammenlaufen.
    static let spread: CGFloat = 20
    let count: Int

    var body: some View {
        GeometryReader { geo in
            Twine(line: ThreadPath(line: Self.path(count, in: geo.size)), width: 3.4, ends: .both)
        }
        .accessibilityHidden(true)
    }

    static func path(_ count: Int, in size: CGSize) -> Path {
        var path = Path()
        let h = size.height, first = size.width / 2 - spread * CGFloat(max(count, 1) - 1) / 2
        let column = (size.width - gap * CGFloat(max(count, 1) - 1)) / CGFloat(max(count, 1))
        for index in 0..<max(count, 0) {
            let start = CGPoint(x: first + spread * CGFloat(index), y: 0)
            // Der Faden endet links neben dem Hals auf der Schulter: In der Mitte stäche er in den offenen Kragen.
            let end = CGPoint(x: column * (CGFloat(index) + 0.5) + gap * CGFloat(index) - 13, y: h)
            let side = end.x - start.x
            path.move(to: start)
            if abs(side) < 20 {
                path.addCurve(to: end, control1: CGPoint(x: start.x + 6, y: h * 0.38), control2: CGPoint(x: end.x, y: h * 0.6))
            } else {
                path.addCurve(to: end, control1: CGPoint(x: start.x + side * 0.04, y: h * 0.66), control2: CGPoint(x: end.x, y: h * 0.3))
            }
        }
        return path
    }
}

/// Geprüftes Outfit aus dem Verlauf.
struct LookDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var garments: [Garment]
    let look: Look

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let data = look.photo, let image = UIImage(data: data) {
                    // Ganz, nicht beschnitten: Aus der Mitte gezeigt bliebe vom Outfit nur die Hüfte.
                    Image(uiImage: image).resizable().scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .frame(maxWidth: .infinity, maxHeight: 400).padding(.top, 8)
                }
                VStack(alignment: .leading, spacing: 0) {
                    if let analysis = look.analysis {
                        LookReport(analysis: analysis, isPiece: look.isPiece, garments: garments)
                    }
                    Button(action: remove) { TapRow(title: T("look.delete"), symbol: "") }
                        .buttonStyle(.plain).padding(.top, 28)
                }
                .padding(.horizontal, 24).padding(.vertical, 24)
            }
        }
        .pageGround()
        .navigationTitle(look.date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).inAppCalendar.locale(AppLang.locale)))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Erst zurück, dann löschen: Die Seite darf kein gelöschtes Ergebnis mehr zeichnen. Auf „Heute“ steht danach „Zurücknehmen“.
    private func remove() {
        let store = context, gone = look
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 450_000_000)
            if let restore = Wardrobe.remove(gone, context: store) { UndoCenter.shared.propose(T("undo.look"), restore: restore) }
        }
    }
}

/// Teilen-Text eines Ergebnisses. Nr. 38: nur Worte aus der Auswertung, keine geschätzten Zahlen; Unsicheres wird genannt (Nr. 37).
enum ShareSummary {
    static func text(_ analysis: OutfitAnalysis) -> String {
        guard analysis.isRated else { return [analysis.rating.verdict, T("result.share.footer")].joined(separator: "\n") }
        var lines = [analysis.rating.verdict, analysis.rating.summary]
        let aspects = [(T("result.colors"), analysis.rating.colors), (T("result.coherence"), analysis.rating.coherence),
                       (T("result.occasion"), analysis.rating.occasionMatch)]
        lines.append(aspects.map { $0.0 + ": " + $0.1.title }.joined(separator: " · "))
        if let tip = analysis.improvements.first?.tip { lines.append(T("result.share.tip", tip)) }
        if let note = Unconfirmed.shareNote(analysis) { lines.append(note) }
        lines.append(T("result.share.footer"))
        return lines.joined(separator: "\n")
    }
}
