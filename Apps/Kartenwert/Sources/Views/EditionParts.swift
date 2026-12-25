import SwiftUI
import PhotoCore

/// Eine Ausgabe in der Auswahl „Welche Ausgabe liegt vor dir?“.
struct EditionOption: Identifiable {
    let id: Int
    let title: String
    let detail: String
    /// Was fest aufgedruckt ist: Sammlernummer der Karte bzw. Jahr und Prägezeichen der Münze.
    let imprint: String
    /// Merkmal der Ausgabe („1st Edition“, „Holo“) oder leer.
    let hint: String
    let action: () -> Void
}

enum EditionAnswer: Equatable {
    case yes, no, unsure
}

/// Was der Ausgabe-Schritt gerade zeigt, nur aus den bisherigen Antworten abgeleitet (ohne Oberfläche testbar).
struct EditionQuiz: Equatable {
    /// Position in den Fragen; `nil` = keine Frage mehr.
    var question: Int?
    /// Feststehende Ausgabe (id).
    var decided: Int?
    /// Ausgaben (ids), die noch in Frage kommen; am Ende der Fragen als Liste zum Antippen.
    var remaining: [Int]

    /// Eine Frage gehört zu genau einer Ausgabe.
    struct Ask: Equatable {
        var optionID: Int
        var question: EditionQuestion
    }

    /// Fragen, deren „Ja“ wirklich nur zu einer Ausgabe passt. Unterscheiden sich die aufgedruckten Nummern, wird gar nicht
    /// gefragt: Dann ist die Nummer das sicherste Merkmal, und die Liste zeigt sie.
    static func asks(_ options: [(id: Int, imprint: String, hint: String)]) -> [Ask] {
        guard options.count > 1, Set(options.map(\.imprint)).count == 1 else { return [] }
        let features = options.map { (id: $0.id, set: EditionQuestion.features(of: $0.hint)) }
        return features.compactMap { option in
            let others = features.filter { $0.id != option.id }
            let own = option.set.first { feature in
                // „Fehlt das Zeichen 1. Auflage?“ trennt nur, wenn alle anderen es sicher tragen.
                if feature == .unlimited { return others.allSatisfy { $0.set.contains(.firstEdition) } }
                return others.allSatisfy { !$0.set.contains(feature) }
            }
            return own.map { Ask(optionID: option.id, question: $0) }
        }
    }

    /// Ja nimmt die erfragte Ausgabe; Nein schließt sie aus (bleibt nur eine übrig, steht sie fest); Weiß nicht geht ohne
    /// Ausschluss zur nächsten Frage. Nach der letzten Frage: Liste der übrigen Ausgaben (alle, wenn keine übrig ist).
    static func evaluate(optionIDs: [Int], askableIDs: [Int], answers: [EditionAnswer]) -> EditionQuiz {
        guard optionIDs.count > 1 else {
            return EditionQuiz(question: nil, decided: optionIDs.first, remaining: optionIDs)
        }
        var ruledOut = Set<Int>()
        for (index, answer) in answers.enumerated() where index < askableIDs.count {
            let id = askableIDs[index]
            switch answer {
            case .yes: return EditionQuiz(question: nil, decided: id, remaining: [id])
            case .no: ruledOut.insert(id)
            case .unsure: break
            }
        }
        let remaining = optionIDs.filter { !ruledOut.contains($0) }
        if remaining.count == 1, !ruledOut.isEmpty {
            return EditionQuiz(question: nil, decided: remaining[0], remaining: remaining)
        }
        if answers.count < askableIDs.count {
            return EditionQuiz(question: answers.count, decided: nil, remaining: remaining)
        }
        return EditionQuiz(question: nil, decided: nil, remaining: remaining.isEmpty ? optionIDs : remaining)
    }
}

/// Eine konkrete, sichtbare Sache je Frage.
enum EditionQuestion: Hashable {
    case firstEdition, unlimited, reverseHolo, holo
    case other(String)

    /// Alle Merkmale einer Ausgabe, das aussagekräftigste zuerst.
    static func features(of hint: String) -> [EditionQuestion] {
        let text = hint.lowercased()
        var found: [EditionQuestion] = []
        let firstEdition = ["1st edition", "1st ed.", "first edition", "1. auflage", "erste auflage", "1. edition", "1ère édition",
                            "1re édition", "primera edición", "1a edición", "prima edizione", "1ª edizione", "1ª edição",
                            "eerste editie", "1e editie", "1. edycja", "pierwsza edycja"]
        if firstEdition.contains(where: { text.contains($0) }) { found.append(.firstEdition) }
        if text.contains("unlimited") { found.append(.unlimited) }
        switch CardFinish.of(hint) {
        case .reverse: found.append(.reverseHolo)
        case .foil, .etched: found.append(.holo)
        case .normal: break
        }
        let trimmed = hint.trimmingCharacters(in: .whitespaces)
        if found.isEmpty, !trimmed.isEmpty { found.append(.other(trimmed)) }
        return found
    }

    /// Fragetext; bei Münzen heißt es „auf der Münze“.
    func text(coin: Bool) -> String {
        switch self {
        case .firstEdition: return T("choose.q.first")
        case .unlimited: return T("choose.q.unlimited")
        case .reverseHolo: return T("choose.q.reverse")
        case .holo: return T("choose.q.holo")
        case .other(let hint): return coin ? T("choose.q.coin", hint) : T("choose.q.card", hint)
        }
    }
}

/// Ausgabe klären: konkrete Fragen mit Ja, Nein, Weiß nicht, oder eine Liste mit den aufgedruckten Nummern, darüber die
/// passende Stelle des eigenen Fotos. Erst der Knopf „Diese Ausgabe nehmen“ übernimmt etwas; solange gibt es keinen Preis.
struct EditionPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let options: [EditionOption]
    let photo: UIImage?
    var isCoin = false
    let onFix: () -> Void
    /// Ein Stück der Sammlung entfernen; `nil` = noch nicht abgelegt.
    var onDelete: (() -> Void)?
    @State private var answers: [EditionAnswer] = []
    /// Nichts ist vorausgewählt: Der Nutzer vergleicht mit seiner Karte.
    @State private var selected: Int? = ScreenshotSupport.sheet == "edition" ? 0 : nil

    private var asks: [EditionQuiz.Ask] {
        EditionQuiz.asks(options.map { (id: $0.id, imprint: $0.imprint, hint: $0.hint) })
    }

    var body: some View {
        let asks = self.asks
        let state = EditionQuiz.evaluate(optionIDs: options.map(\.id), askableIDs: asks.map(\.optionID), answers: answers)
        let question = state.question.flatMap { $0 < asks.count ? asks[$0].question : nil }
        let decided = state.decided.flatMap { id in options.first { $0.id == id } }
        KWPage(top: 10) {
            KWFirstScreen(sizes: sizes) { height in
                first(height, question: question, decided: decided, remaining: state.remaining)
            }
        } dock: {
            if question != nil {
                VStack(spacing: 4) {
                    KWButtonPair {
                        Button(T("choose.yes")) { answer(.yes) }.buttonStyle(.kwSoft)
                    } second: {
                        Button(T("choose.no")) { answer(.no) }.buttonStyle(.kwSoft)
                    }
                    Button(T("choose.unsure")) { answer(.unsure) }.buttonStyle(.kwCenteredLink)
                }
            } else {
                let option = decided ?? options.first { $0.id == selected }
                Button(T("choose.take")) {
                    Haptics.success()
                    option?.action()
                }
                .buttonStyle(.kwFilled)
                .disabled(option == nil)
            }
        }
    }

    /// Höhe des Bildes: Viele Ausgaben machen es flacher, damit alle mit auf die Seite passen.
    private var sizes: [CGFloat] {
        if typeSize.isAccessibilitySize { return [isCoin ? 130 : 196] }
        return isCoin ? [196, 170, 144, 118] : [196, 170, 144, 118, 92]
    }

    @ViewBuilder
    private func first(_ height: CGFloat, question: EditionQuestion?, decided: EditionOption?, remaining: [Int]) -> some View {
        picture(showsNumber: question == nil && !options.allSatisfy(\.imprint.isEmpty), height: height)
        VStack(alignment: .leading, spacing: 10) {
            if !answers.isEmpty { backButton }
            if let question {
                heading(question.text(coin: isCoin))
            } else if let decided {
                heading(options.count > 1 ? T("choose.found") : T("choose.check"))
                rowLabel(decided, isOn: true).accessibilityElement(children: .combine)
            } else {
                heading(pickTitle)
                // Platz für die Striche der Auswahl.
                VStack(spacing: 18) {
                    ForEach(options.filter { remaining.contains($0.id) }) { row($0) }
                }
                .padding(.vertical, 2)
            }
            Button(T("choose.none"), action: onFix).buttonStyle(.kwCenteredLink)
            if let onDelete { deleteLink(onDelete) }
        }
        .padding(.top, answers.isEmpty ? 24 : 12)
    }

    private var pickTitle: String {
        guard Set(options.map(\.imprint)).count > 1 else { return T("choose.pick") }
        return isCoin ? T("choose.pick.year") : T("choose.pick.number")
    }

    private func deleteLink(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(T("detail.delete"))
                .font(KWStyle.body(15, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.red)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, -10)
    }

    // MARK: Foto

    /// Zum Vergleichen der Nummer der untere Rand der Karte, sonst die ganze Karte; Münzen immer ganz.
    @ViewBuilder
    private func picture(showsNumber: Bool, height: CGFloat) -> some View {
        if isCoin {
            CoinFace(image: photo, size: height)
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("choose.photo"))
                .accessibilityAddTraits(.isImage)
        } else if showsNumber, let photo {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .overlay(alignment: .bottom) {
                    Image(uiImage: photo).resizable().interpolation(.high).scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                }
                .clipShape(RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("choose.photo"))
                .accessibilityAddTraits(.isImage)
            Text(T("choose.edge")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        } else {
            CardFace(image: photo, name: T("choose.photo"), width: min(height * 0.87, 170)).frame(maxWidth: .infinity)
        }
    }

    // MARK: Zeilen

    private func row(_ option: EditionOption) -> some View {
        let isOn = option.id == selected
        return Button {
            Haptics.tick()
            selected = option.id
        } label: {
            rowLabel(option, isOn: isOn)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func answer(_ value: EditionAnswer) {
        Haptics.tick()
        withAnimation(.easeOut(duration: 0.2)) { answers.append(value) }
    }

    private var backButton: some View {
        Button {
            Haptics.tick()
            withAnimation(.easeOut(duration: 0.2)) {
                answers.removeLast()
                selected = nil
            }
        } label: {
            Label(T("choose.back"), systemImage: "chevron.left")
        }
        .buttonStyle(.kwLink)
    }

    private func heading(_ text: String) -> some View {
        Text(text)
            .font(KWStyle.head(22, relativeTo: .title2))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .padding(.bottom, 6)
    }

    private func rowLabel(_ option: EditionOption, isOn: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 16))
        return HStack(spacing: 12) {
            layout {
                if !option.imprint.isEmpty {
                    Text(option.imprint)
                        .font(KWStyle.number(32, relativeTo: .title))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .foregroundStyle(isOn ? KWStyle.ac : KWStyle.fg)
                        .frame(minWidth: 46, alignment: .leading)
                        .layoutPriority(1)
                }
                Text([option.title, option.detail, option.hint].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(KWStyle.body(15, weight: isOn ? .semibold : .regular, relativeTo: .subheadline))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .background(isOn ? KWStyle.soft : KWStyle.bg, in: shape)
        .overlay { shape.strokeBorder(KWStyle.line, lineWidth: KWStyle.hairline).opacity(isOn ? 0 : 1) }
        .kwPicked(isOn)
        .contentShape(Rectangle())
    }
}

extension EditionOption {
    /// Erkannte Karte zuerst, dahinter höchstens drei weitere mögliche Ausgaben.
    static func cards(_ analysis: CardAnalysis, onConfirm: @escaping () -> Void, onChoose: @escaping (CardCandidate) -> Void) -> [EditionOption] {
        let card = analysis.card
        let main = EditionOption(id: 0, title: card.name, detail: card.setName, imprint: card.number, hint: card.variant, action: onConfirm)
        let others = (analysis.alternatives ?? []).filter { !$0.label.isEmpty }.prefix(3).enumerated().map { offset, candidate in
            EditionOption(id: offset + 1, title: candidate.name.isEmpty ? card.name : candidate.name, detail: candidate.setName,
                          imprint: candidate.number, hint: candidate.variant, action: { onChoose(candidate) })
        }
        return [main] + others
    }

    static func coins(_ analysis: CoinAnalysis, onConfirm: @escaping () -> Void, onChoose: @escaping (CoinCandidate) -> Void) -> [EditionOption] {
        func imprint(_ year: String, _ mint: String) -> String { [year, mint].filter { !$0.isEmpty }.joined(separator: " ") }
        let coin = analysis.coin
        let main = EditionOption(id: 0, title: coin.name, detail: coin.country, imprint: imprint(coin.year, coin.mintMark), hint: coin.variant, action: onConfirm)
        let others = (analysis.alternatives ?? []).filter { !$0.label.isEmpty }.prefix(3).enumerated().map { offset, candidate in
            EditionOption(id: offset + 1, title: candidate.name.isEmpty ? coin.name : candidate.name, detail: "",
                          imprint: imprint(candidate.year, candidate.mintMark), hint: candidate.variant, action: { onChoose(candidate) })
        }
        return [main] + others
    }
}
