import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: das Bild groß, darunter zuerst der eine Rat, dann warum, dann die Teile für den Schrank.
struct OutfitResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query private var garments: [Garment]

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

    /// Ergebnis nach Korrekturen, sonst das ursprüngliche.
    private var shown: OutfitAnalysis { current ?? analysis }
    private var isPiece: Bool { mode != .outfit }

    var body: some View {
        Group {
            if shown.isUsable { content } else { notRecognised }
        }
        .page()
        .onAppear(perform: prepare)
        .sheet(isPresented: $showCorrect) {
            CorrectPiecesView(
                items: shown.items, rerunsLeft: Corrections.maxReruns - reruns, canRerun: !isDemo,
                onRerun: rerun, onApply: { edits in adopt(Corrections.apply(edits, to: shown)) }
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

    private var notRecognised: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack { Spacer(); closeButton }
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(height: 300).frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                Text(T("result.none.title")).font(Face.title).foregroundStyle(Tone.ink).padding(.top, 10)
                Text(shown.note.isEmpty ? T("result.none.body") : shown.note).font(Face.body).foregroundStyle(Tone.muted)
                Text(T("result.none.free")).font(Face.small).foregroundStyle(Tone.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("result.retake"), action: onRetake).buttonStyle(.ink)
                .padding(.horizontal, 24).padding(.vertical, 10).background(Tone.page)
        }
    }

    // MARK: Ergebnis

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                photo
                VStack(alignment: .leading, spacing: 0) {
                    if isDemo { Text(T("result.demo")).font(Face.smallStrong).foregroundStyle(Tone.warn).padding(.bottom, 10) }
                    if mode == .buy, let item = shown.items.first {
                        BuyReport(item: item, match: ClosetMatch.check(item.piece, closet: garments.map(\.piece)), garments: garments)
                    } else {
                        LookReport(analysis: shown, isPiece: isPiece, garments: garments)
                    }
                    pieces.padding(.top, 32)
                    if !isDemo {
                        FollowUpSection(isPiece: isPiece, questionsLeft: Corrections.maxQuestions - questions, ask: askFollowUp)
                            .padding(.top, 32)
                    }
                    Text(T("result.only.clothes")).font(Face.small).foregroundStyle(Tone.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 28)
                }
                .padding(.horizontal, 24).padding(.top, 24).padding(.bottom, 24)
            }
        }
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .top) { topBar }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var photo: some View {
        Color.clear.frame(height: 430)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipped()
            .accessibilityLabel(isPiece ? T("result.photo.piece") : T("result.photo"))
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            closeButton
            Spacer(minLength: 0)
            Button(T("result.retake")) { leave(.retake) }
                .buttonStyle(PillButtonStyle())
            ShareLink(item: Image(uiImage: image), message: Text(ShareSummary.text(shown)),
                      preview: SharePreview(shown.rating.verdict, image: Image(uiImage: image))) {
                Image(systemName: "square.and.arrow.up").font(.system(size: 16, weight: .medium)).foregroundStyle(Tone.ink)
                    .frame(width: 44, height: 44).background(Tone.page, in: Circle())
            }
            .accessibilityLabel(T("result.share"))
        }
        .padding(.horizontal, 16).padding(.top, 6)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var closeButton: some View {
        Button { leave(.close) } label: {
            Image(systemName: "xmark").font(.system(size: 16, weight: .medium)).foregroundStyle(Tone.ink)
                .frame(width: 44, height: 44).background(Tone.page, in: Circle())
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
            ForEach(Array(shown.items.enumerated()), id: \.offset) { index, item in pieceRow(index, item) }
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
        let match = Wardrobe.match(item, in: garments)
        let on = selected.contains(index)
        return Button {
            guard !saved, !saving else { return }
            Haptics.tick()
            if on { selected.remove(index) } else { selected.insert(index) }
        } label: {
            HStack(spacing: 14) {
                Group {
                    if let match { GarmentPiece(garment: match) } else { GarmentFigure(cut: item.cut, hex: item.colorHex) }
                }
                .padding(6).frame(width: 56, height: 64)
                .background(Tone.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(match?.name ?? item.name).font(Face.body).foregroundStyle(Tone.ink)
                    Text(pieceNote(item, match: match, on: on)).font(Face.small)
                        .foregroundStyle(Unconfirmed.needsCheck(item) ? Tone.warn : Tone.muted)
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: on ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(on ? Tone.ink : Tone.muted)
            }
            .padding(.vertical, 10).contentShape(Rectangle())
            .overlay(alignment: .bottom) { Hairline() }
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
                .disabled(saving || (isPiece && selected.isEmpty))
            }
        }
        .padding(.horizontal, 24).padding(.vertical, 10)
        .background(Tone.page)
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
        var request = requestContext
        request["corrections"] = Corrections.summary(edits, original: shown.items, note: note)
        do {
            let fresh = try await core.analysis.analyze(OutfitAnalysis.self, imagesJPEG: jpegs, context: request)
            guard fresh.isUsable else { return T("correct.failed") }
            reruns += 1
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
        var request = requestContext
        request["question"] = question
        request["previous"] = String((shown.rating.verdict + ". " + shown.rating.summary).prefix(290))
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
        withAnimation(.snappy) { current = fresh }
        prepared = false
        prepare()
    }

    private func prepare() {
        guard !prepared else { return }
        prepared = true
        selected = SavePlan.preselected(shown.items, known: shown.items.map { Wardrobe.match($0, in: garments) != nil }, isPiece: isPiece)
    }

    // MARK: Speichern

    private func save() async {
        guard !saving, !saved else { return }
        saving = true
        // Ein einzelnes Teil kommt freigestellt in den Schrank; ein Foto mit mehreren Teilen taugt nicht als Bild eines Teils.
        let single = isPiece && shown.items.count == 1
        let pieceImage = single ? await Cutout.prepare(image).photo : nil
        var worn: [Garment] = []
        var names = garments.map(\.name)
        for (index, item) in shown.items.enumerated() where selected.contains(index) {
            if !isPiece, let existing = Wardrobe.match(item, in: garments) {
                if !worn.contains(where: { $0.uid == existing.uid }) { worn.append(existing) }
                continue
            }
            let garment = Garment(item: item, photo: pieceImage)
            garment.name = Wardrobe.freeName(item.name, taken: names)
            names.append(garment.name)
            context.insert(garment)
            if !isPiece { worn.append(garment) }
        }
        if !isPiece {
            let small = Cutout.shrink(image, to: 900).jpegData(compressionQuality: 0.75)
            context.insert(Look(analysis: shown, occasion: occasion, isPiece: false, photo: small))
        }
        try? context.save()
        if worn.isEmpty {
            Wardrobe.evaluate(context: context, badges: badges)
            Haptics.success()
        } else {
            Wardrobe.wear(worn, occasion: occasion, context: context, badges: badges)
        }
        core.notePositiveMoment()
        saving = false
        withAnimation(.snappy) { saved = true }
    }
}

/// Was beim Speichern vorausgewählt ist.
enum SavePlan {
    /// Outfit: alles sicher Erkannte (Bekanntes zählt dann als heute getragen). Einzelteil: nur was noch nicht im
    /// Schrank ist. Unsicheres nie: erst ansehen oder korrigieren (Messlatte Nr. 37).
    static func preselected(_ items: [DetectedItem], known: [Bool], isPiece: Bool) -> Set<Int> {
        Set(items.indices.filter { index in
            let isKnown = known.indices.contains(index) && known[index]
            if isPiece && isKnown { return false }
            return isKnown || !Unconfirmed.needsCheck(items[index])
        })
    }
}

// MARK: - Auswertung

/// Die eigentliche Auswertung; auch im Verlauf wiederverwendet.
struct LookReport: View {
    let analysis: OutfitAnalysis
    let isPiece: Bool
    let garments: [Garment]

    /// Der eine Rat, der oben steht: eine Änderung, sonst das Urteil.
    private var lead: Improvement? { isPiece ? nil : analysis.improvements.first }
    private var further: [Improvement] { lead == nil ? analysis.improvements : Array(analysis.improvements.dropFirst()) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(lead?.tip ?? analysis.rating.verdict).font(Face.title).tracking(-0.4).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(analysis.rating.summary).font(Face.body).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            if let lead { swap(lead) }
            SectionTitle(T("result.why")).padding(.top, 32).padding(.bottom, 4)
            aspect(T("result.colors"), analysis.rating.colors, analysis.rating.colorsWhy)
            aspect(T("result.coherence"), analysis.rating.coherence, analysis.rating.coherenceWhy)
            aspect(T("result.occasion"), analysis.rating.occasionMatch, analysis.rating.occasionWhy)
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
    }

    /// Der Tausch als Bild: altes und neues Teil auf dem Faden, nur wenn das neue wirklich im Schrank liegt.
    @ViewBuilder
    private func swap(_ item: Improvement) -> some View {
        if let new = Wardrobe.owned(item.swapTo, in: garments) {
            let old = Wardrobe.owned(item.swapFrom, in: garments)
            let detected = analysis.items.first { $0.name.lowercased() == item.swapFrom.lowercased() }
            HStack(alignment: .bottom, spacing: 0) {
                if let old {
                    swapPiece(GarmentPiece(garment: old), name: old.name, tilt: -4)
                } else if let detected {
                    swapPiece(GarmentFigure(cut: detected.cut, hex: detected.colorHex), name: detected.name, tilt: -4)
                }
                swapPiece(GarmentPiece(garment: new), name: new.name, tilt: 3)
            }
            .background {
                ThreadLine(points: old == nil && detected == nil
                    ? [CGPoint(x: -0.1, y: 0.5), CGPoint(x: 0.5, y: 0.4), CGPoint(x: 1.1, y: 0.5)]
                    : [CGPoint(x: -0.1, y: 0.55), CGPoint(x: 0.25, y: 0.35), CGPoint(x: 0.5, y: 0.6), CGPoint(x: 0.75, y: 0.35), CGPoint(x: 1.1, y: 0.4)],
                           endsUpright: false)
            }
            .padding(.top, 24)
        }
    }

    private func swapPiece<Picture: View>(_ picture: Picture, name: String, tilt: Double) -> some View {
        VStack(spacing: 8) {
            picture.frame(height: 128).rotationEffect(.degrees(tilt))
            Text(name).font(Face.small).foregroundStyle(Tone.muted).multilineTextAlignment(.center).lineLimit(3)
                .padding(.horizontal, 6).background(Tone.page)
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
                GarmentPiece(garment: owned).padding(6).frame(width: 56, height: 64)
                    .background(Tone.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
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

/// Kauf-Check: Was bringt das Teil dem eigenen Schrank? Gerechnet auf dem iPhone mit allen eigenen Teilen.
struct BuyReport: View {
    let item: DetectedItem
    let match: ClosetMatch
    let garments: [Garment]

    private func owned(_ ids: [UUID]) -> [Garment] { ids.compactMap { id in garments.first { $0.uid == id } } }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(headline).font(Face.title).tracking(-0.4).foregroundStyle(Tone.ink)
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(detail).font(Face.body).foregroundStyle(Tone.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            let similar = owned(match.similar)
            if !similar.isEmpty {
                SectionTitle(T("buy.similar")).padding(.top, 32).padding(.bottom, 12)
                row(similar)
            }
            let partners = owned(match.combines)
            if !partners.isEmpty {
                SectionTitle(T("buy.combines")).padding(.top, 32).padding(.bottom, 12)
                row(partners)
            }
            Text(T("buy.footer", garments.count)).font(Face.small).foregroundStyle(Tone.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 16)
        }
    }

    private var headline: String {
        switch match.verdict {
        case .worthIt: return match.newOutfits > 0 ? T("buy.worth", match.newOutfits) : T("buy.worth.plain")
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

/// Geprüftes Outfit aus dem Verlauf.
struct LookDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var garments: [Garment]
    let look: Look
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let data = look.photo, let image = UIImage(data: data) {
                    Color.clear.frame(height: 400).overlay { Image(uiImage: image).resizable().scaledToFill() }.clipped()
                }
                VStack(alignment: .leading, spacing: 0) {
                    if let analysis = look.analysis {
                        LookReport(analysis: analysis, isPiece: look.isPiece, garments: garments)
                    }
                    Button { confirmDelete = true } label: { TapRow(title: T("look.delete"), symbol: "") }
                        .buttonStyle(.plain).padding(.top, 28)
                }
                .padding(.horizontal, 24).padding(.vertical, 24)
            }
        }
        .page()
        .navigationTitle(look.date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).locale(AppLang.locale)))
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(T("look.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("look.delete"), role: .destructive) {
                dismiss()
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 450_000_000)
                    context.delete(look)
                    try? context.save()
                }
            }
        }
    }
}

/// Teilen-Text eines Ergebnisses. Nr. 38: nur Worte aus der Auswertung, keine geschätzten Zahlen; Unsicheres wird genannt (Nr. 37).
enum ShareSummary {
    static func text(_ analysis: OutfitAnalysis) -> String {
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
