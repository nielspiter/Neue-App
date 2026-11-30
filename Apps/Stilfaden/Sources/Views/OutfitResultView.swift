import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: Stil-Note, drei Fäden (Farben, Stimmigkeit, Anlass), Teile für den Schrank, Kombis.
struct OutfitResultView: View {
    @Environment(\.theme) private var theme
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
    let isPiece: Bool
    let occasion: Occasion
    let onRetake: () -> Void
    /// Kauf-Check: Teil im Laden fotografiert, Abgleich mit dem eigenen Schrank.
    var isBuy = false
    /// Schließen; optional mit Bereich, der danach offen sein soll.
    let onDone: (String?) -> Void

    @State private var selected: Set<Int> = []
    @State private var saved = false
    @State private var prepared = false
    @State private var current: OutfitAnalysis?
    @State private var reruns = 0
    @State private var questions = 0
    @State private var showCorrect = false

    /// Ergebnis nach Korrekturen, sonst das ursprüngliche.
    private var shown: OutfitAnalysis { current ?? analysis }

    var body: some View {
        NavigationStack {
            Group {
                if shown.isUsable { content } else { notRecognised }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved ? (isPiece ? "closet" : nil) : nil) }
                }
                if shown.isUsable {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: Image(uiImage: image), message: Text(shareText),
                                  preview: SharePreview(shown.rating.verdict, image: Image(uiImage: image))) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel(T("result.share"))
                    }
                }
            }
            .onAppear(perform: prepare)
            .sheet(isPresented: $showCorrect) {
                CorrectPiecesView(
                    items: shown.items, rerunsLeft: Corrections.maxReruns - reruns, canRerun: !isDemo,
                    onRerun: rerun, onApply: { edits in adopt(Corrections.apply(edits, to: shown)) }
                )
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 150, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(shown.note.isEmpty ? T("result.none.body") : shown.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                hero
                if isDemo { DemoPill() }
                if isBuy, let check = shown.buyCheck, check.isAsked {
                    BuyCheckCard(check: check.onlyOwned(Set(garments.map { $0.name.lowercased() })), closetCount: garments.count)
                }
                LookReport(analysis: shown, isPiece: isPiece, ownedNames: Set(garments.map { $0.name.lowercased() }))
                piecesCard
                if !isDemo {
                    FollowUpSection(isPiece: isPiece, questionsLeft: Corrections.maxQuestions - questions, ask: askFollowUp)
                }
                Text(T("result.only.clothes")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var hero: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.clear.overlay { Image(uiImage: image).resizable().scaledToFill() }.clipped()
                .frame(maxWidth: .infinity)
                .frame(height: 320)
                .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                .stitched(.white, inset: 8)
            Label(isPiece ? T("result.badge.piece") : T("result.badge"), systemImage: "hanger")
                .font(theme.font(.footnote, weight: .semibold))
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(.regularMaterial, in: Capsule())
                .padding(16)
        }
        .padding(.top, 4)
    }

    private var piecesCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                SectionHeader(isPiece ? T("result.pieces.piece") : T("result.pieces"))
                Spacer()
                if !saved {
                    Button { showCorrect = true } label: {
                        Label(T("correct.open"), systemImage: "pencil")
                            .font(theme.font(.footnote, weight: .semibold))
                    }
                    .foregroundStyle(theme.accent)
                }
            }
            Card(padding: 14) {
                VStack(spacing: 12) {
                    ForEach(Array(shown.items.enumerated()), id: \.offset) { index, item in
                        let match = Wardrobe.match(item, in: garments)
                        let owned = match != nil
                        Button {
                            guard !saved else { return }
                            Haptics.tick()
                            if selected.contains(index) { selected.remove(index) } else { selected.insert(index) }
                        } label: {
                            HStack(spacing: 12) {
                                Swatch(hex: item.colorHex, category: item.garmentCategory, size: 40)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                                    Text(match.map { T("result.piece.owned", $0.name) } ?? "\(item.garmentCategory.title) · \(item.colorName)")
                                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                                    Label(confidenceText(item.confidence), systemImage: item.confidence == "unsure" ? "questionmark.circle" : "scope")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(item.confidence == "unsure" ? Color.orange : theme.accent.opacity(0.8))
                                }
                                Spacer()
                                Image(systemName: selected.contains(index) ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(selected.contains(index) ? theme.accent : Color.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                        .disabled(owned && !isPiece && saved)
                        .accessibilityAddTraits(selected.contains(index) ? .isSelected : [])
                        if index < shown.items.count - 1 { SeamDivider() }
                    }
                }
            }
            Text(isPiece ? T("result.pieces.hint.piece") : T("result.pieces.hint"))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
            if !saved && shown.items.contains(where: Unconfirmed.needsCheck) {
                Label(T("result.unsure.hint"), systemImage: "questionmark.circle.fill")
                    .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.orange)
            }
        }
    }

    private var actions: some View {
        VStack(spacing: 8) {
            if saved {
                Button { onDone(isPiece ? "closet" : nil) } label: {
                    Label(isPiece ? T("result.saved.piece") : T("result.saved"), systemImage: "checkmark")
                }
                .buttonStyle(.primary)
            } else {
                Button(action: save) {
                    Label(isBuy ? T("result.save.bought") : isPiece ? T("result.save.piece") : T("result.save"), systemImage: isPiece ? "plus" : "hanger")
                }
                .buttonStyle(.primary)
                .disabled(isPiece && selected.isEmpty)
            }
            Button(T("result.retake"), action: onRetake).buttonStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    /// Kurzfassung zum Teilen (z. B. an Freunde vor dem Abend): Urteil, drei Fäden, ein Tipp.
    private var shareText: String { ShareSummary.text(shown) }

    private func confidenceText(_ value: String) -> String {
        switch value {
        case "sure": return T("item.conf.sure")
        case "unsure": return T("item.conf.unsure")
        default: return T("item.conf.medium")
        }
    }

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
        withAnimation(.spring) { current = fresh }
        prepared = false
        prepare()
    }

    /// Neue Teile sind vorausgewählt, vorhandene nicht.
    private func prepare() {
        guard !prepared else { return }
        prepared = true
        // Unsicher Erkanntes ist nicht vorausgewählt: erst bestätigen oder korrigieren (Messlatte Nr. 37).
        selected = Set(shown.items.indices.filter {
            Wardrobe.match(shown.items[$0], in: garments) == nil && !Unconfirmed.needsCheck(shown.items[$0])
        })
    }

    private func save() {
        let photo = image.jpegData(compressionQuality: 0.7)
        let thumb = image.preparingThumbnail(of: CGSize(width: 480, height: 640))?.jpegData(compressionQuality: 0.75)
        // Einzelteil im Schrank freigestellt auf ruhigem Grund (auf dem Gerät); klappt das nicht, bleibt das Foto.
        let pieceSource = isPiece && shown.items.count == 1 ? (Cutout.make(from: image) ?? image) : image
        let pieceThumb = pieceSource.preparingThumbnail(of: CGSize(width: 480, height: 640))?.jpegData(compressionQuality: 0.8) ?? thumb
        var worn: [Garment] = []
        for (index, item) in shown.items.enumerated() {
            if let existing = Wardrobe.match(item, in: garments) {
                if !isPiece { worn.append(existing) }
                continue
            }
            guard selected.contains(index) else { continue }
            // Einzelteil-Fotos zeigen nur dieses Teil und taugen als Bild im Schrank.
            let garment = Garment(item: item, photo: isPiece && shown.items.count == 1 ? pieceThumb : nil)
            context.insert(garment)
            if !isPiece { worn.append(garment) }
        }
        if !isPiece {
            context.insert(Look(analysis: shown, occasion: occasion, isPiece: false, photo: thumb ?? photo))
        }
        try? context.save()
        if !worn.isEmpty {
            Wardrobe.wear(worn, occasion: occasion, context: context, badges: badges)
        } else {
            Wardrobe.evaluate(context: context, badges: badges)
            Haptics.success()
        }
        core.notePositiveMoment()
        withAnimation(.spring) { saved = true }
    }
}

/// Ergebnis des Kauf-Checks: Entscheidung bleibt beim Nutzer, die App zeigt nur den Abgleich mit dem Schrank.
struct BuyCheckCard: View {
    @Environment(\.theme) private var theme
    let check: BuyCheck
    let closetCount: Int

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Label(title, systemImage: symbol)
                    .font(theme.heading(.title3))
                    .foregroundStyle(check.verdict == .worthIt ? theme.accent : theme.accentSecondary)
                if !check.why.isEmpty {
                    Text(check.why).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                if !check.combinesWith.isEmpty {
                    Text(T("buy.combines", check.combinesWith.count)).font(theme.font(.footnote, weight: .semibold))
                    FlowLayout(spacing: 6) {
                        ForEach(check.combinesWith, id: \.self) { InfoPill($0, systemImage: "link", tint: theme.accent) }
                    }
                }
                if !check.similarOwned.isEmpty {
                    Text(T("buy.similar")).font(theme.font(.footnote, weight: .semibold))
                    FlowLayout(spacing: 6) {
                        ForEach(check.similarOwned, id: \.self) { InfoPill($0, systemImage: "square.on.square", tint: theme.accentSecondary) }
                    }
                }
                if closetCount < 10 {
                    Text(T("buy.small.closet")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                Text(T("buy.footer")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
        .stitched()
    }

    private var title: String {
        switch check.verdict {
        case .worthIt: return T("buy.worth")
        case .similarOwned: return T("buy.similar.title")
        case .fewMatches: return T("buy.few")
        default: return T("buy.unsure")
        }
    }

    private var symbol: String {
        switch check.verdict {
        case .worthIt: return "checkmark.seal.fill"
        case .similarOwned: return "square.on.square"
        case .fewMatches: return "puzzlepiece"
        default: return "questionmark.circle"
        }
    }
}

/// Die eigentliche Auswertung; auch im Verlauf wiederverwendet.
struct LookReport: View {
    @Environment(\.theme) private var theme
    let analysis: OutfitAnalysis
    let isPiece: Bool
    let ownedNames: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(analysis.rating.verdict).font(theme.heading(.title))
                Text(analysis.rating.summary).font(theme.font(.body)).foregroundStyle(.secondary)
                FlowLayout(spacing: 6) {
                    if let occ = Occasion(rawValue: analysis.detectedOccasion) {
                        InfoPill(T("result.detected", occ.title), systemImage: occ.symbol, tint: theme.accent)
                    }
                    InfoPill(confidenceText, systemImage: "scope", tint: analysis.rating.confidence == "low" ? .orange : theme.accentSecondary)
                }
            }
            Card {
                VStack(spacing: 16) {
                    ThreadMeter(title: T("result.colors"), value: analysis.rating.colors, systemImage: "paintpalette.fill", why: analysis.rating.colorsWhy)
                    ThreadMeter(title: T("result.coherence"), value: analysis.rating.coherence, systemImage: "link", why: analysis.rating.coherenceWhy)
                    ThreadMeter(title: T("result.occasion"), value: analysis.rating.occasionMatch, systemImage: "calendar", why: analysis.rating.occasionWhy)
                }
            }
            .stitched()

            if !analysis.strengths.isEmpty {
                SectionHeader(T("result.strengths"))
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(analysis.strengths, id: \.self) { text in
                            Label { Text(text) } icon: { Image(systemName: "checkmark").foregroundStyle(theme.accent) }
                                .font(theme.font(.subheadline))
                        }
                    }
                }
            }

            if !analysis.improvements.isEmpty {
                SectionHeader(T("result.improve"))
                VStack(spacing: 10) {
                    ForEach(analysis.improvements, id: \.self) { item in
                        Card(padding: 14) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(item.tip).font(theme.font(.subheadline, weight: .semibold))
                                if !item.swapTo.isEmpty {
                                    HStack(spacing: 8) {
                                        Text(item.swapFrom.isEmpty ? T("result.add") : item.swapFrom)
                                            .strikethrough(!item.swapFrom.isEmpty)
                                            .foregroundStyle(.secondary)
                                        Image(systemName: "arrow.right").foregroundStyle(theme.accentSecondary)
                                        Text(item.swapTo).fontWeight(.semibold)
                                        if ownedNames.contains(item.swapTo.lowercased()) {
                                            Image(systemName: "hanger").foregroundStyle(theme.accent)
                                                .accessibilityLabel(T("result.inCloset"))
                                        }
                                    }
                                    .font(theme.font(.footnote))
                                }
                            }
                        }
                    }
                }
            }

            if !analysis.pairings.isEmpty {
                SectionHeader(T("result.pairings"))
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(analysis.pairings.enumerated()), id: \.offset) { index, pairing in
                            VStack(alignment: .leading, spacing: 3) {
                                HStack(spacing: 6) {
                                    Text(pairing.ownedPiece).font(theme.font(.subheadline, weight: .semibold))
                                    if ownedNames.contains(pairing.ownedPiece.lowercased()) {
                                        Text(T("result.inCloset"))
                                            .font(.caption2.weight(.bold))
                                            .padding(.horizontal, 6).padding(.vertical, 2)
                                            .background(theme.accent.opacity(0.12), in: Capsule())
                                            .foregroundStyle(theme.accent)
                                    }
                                }
                                Text(pairing.idea).font(theme.font(.footnote)).foregroundStyle(.secondary)
                            }
                            if index < analysis.pairings.count - 1 { SeamDivider() }
                        }
                    }
                }
            }

            if !analysis.careTip.isEmpty {
                KeyValueRow(T("result.care"), value: analysis.careTip, systemImage: "drop.fill")
            }
            if !analysis.note.isEmpty {
                Label(analysis.note, systemImage: "info.circle").font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }
}

extension LookReport {
    var confidenceText: String {
        switch analysis.rating.confidence {
        case "high": return T("result.conf.high")
        case "low": return T("result.conf.low")
        default: return T("result.conf.medium")
        }
    }
}

/// Gespeicherter Look aus dem Verlauf.
struct LookDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var garments: [Garment]
    let look: Look

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let data = look.photo, let image = UIImage(data: data) {
                    Color.clear.overlay { Image(uiImage: image).resizable().scaledToFill() }.clipped()
                        .frame(maxWidth: .infinity).frame(height: 300)
                        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                        .stitched(.white, inset: 8)
                }
                HStack {
                    InfoPill(look.occasion.title, systemImage: look.occasion.symbol, tint: theme.accentSecondary)
                }
                if let analysis = look.analysis {
                    LookReport(analysis: analysis, isPiece: look.isPiece, ownedNames: Set(garments.map { $0.name.lowercased() }))
                }
                Button(role: .destructive) {
                    context.delete(look)
                    try? context.save()
                    dismiss()
                } label: {
                    Label(T("look.delete"), systemImage: "trash")
                }
                .buttonStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(look.date.formatted(date: .abbreviated, time: .omitted))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Teilen-Text eines Ergebnisses. Nr. 38: nur Worte aus der Auswertung, keine geschätzten Zahlen; Unsicheres wird genannt (Nr. 37).
enum ShareSummary {
    static func text(_ analysis: OutfitAnalysis) -> String {
        var lines = [analysis.rating.verdict, analysis.rating.summary]
        lines.append("\(T("result.colors")): \(analysis.rating.colors.title) · \(T("result.coherence")): \(analysis.rating.coherence.title) · \(T("result.occasion")): \(analysis.rating.occasionMatch.title)")
        if let tip = analysis.improvements.first?.tip { lines.append(T("result.share.tip", tip)) }
        if let note = Unconfirmed.shareNote(analysis) { lines.append(note) }
        lines.append(T("result.share.footer"))
        return lines.joined(separator: "\n")
    }
}
