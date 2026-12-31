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

/// Ausgabe klären: konkrete Fragen mit Ja, Nein, Weiß nicht, oder „Wir lesen 12. Stimmt das?“ mit der Nummer groß
/// aus dem eigenen Foto und darunter den Ausgaben als Felder mit ihrer Nummer (Münzen und sehr große Schrift: als Zeilen).
/// Erst der Knopf „Diese Ausgabe nehmen“ übernimmt etwas; solange gibt es keinen Preis.
struct EditionPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let options: [EditionOption]
    let photo: UIImage?
    var isCoin = false
    /// Wie sicher die Auswertung ist; steht leise unter der Frage.
    var confidence: Confidence = .low
    let onFix: () -> Void
    @State private var answers: [EditionAnswer] = []
    /// Nichts ist vorausgewählt: Der Nutzer vergleicht mit seiner Karte.
    @State private var selected: Int? = ScreenshotSupport.sheet == "edition" ? 0 : nil
    /// Wo die gelesene Nummer auf dem Foto steht (0 bis 1); `nil`, solange oder wenn sie nicht gefunden ist.
    @State private var numberSpot: CGRect?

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
        .task(id: photo) { await findNumber() }
    }

    @MainActor
    private func findNumber() async {
        guard !isCoin, numbersDiffer, let photo, let number = options.first?.imprint else { return }
        #if DEBUG
        if ScreenshotSupport.sheet == "edition" {
            numberSpot = ScreenshotSupport.openNumberSpot
            return
        }
        #endif
        numberSpot = await CardCutout.numberSpot(number, in: photo)
    }

    private var numbersDiffer: Bool { Set(options.map(\.imprint)).count > 1 }

    /// Höhe des Bildes: Viele Ausgaben machen es flacher, damit alle mit auf die Seite passen.
    private var sizes: [CGFloat] {
        if typeSize.isAccessibilitySize { return [isCoin ? 130 : 196] }
        if isCoin { return [196, 170, 144, 118] }
        if showsCard { return [236, 220, 204, 188, 172, 156, 140, 124, 108, 92] }
        return numberSpot != nil ? [132, 118, 104, 92] : [196, 170, 144, 118, 92]
    }

    /// Neben der vergrößerten Nummer steht die ganze Karte: nur bei gefundener Nummer auf einem Foto, das genau die Karte zeigt.
    private var showsCard: Bool {
        !typeSize.isAccessibilitySize && numberSpot != nil && photo.map { EditionCards.isCardShaped($0.size) } == true
    }

    @ViewBuilder
    private func first(_ height: CGFloat, question: EditionQuestion?, decided: EditionOption?, remaining: [Int]) -> some View {
        picture(showsNumber: question == nil && !options.allSatisfy(\.imprint.isEmpty), height: height)
        VStack(alignment: .leading, spacing: 10) {
            if !answers.isEmpty { backButton }
            if let question {
                heading(question.text(coin: isCoin))
                sureText
            } else if let decided {
                heading(options.count > 1 ? T("choose.found") : T("choose.check"))
                sureText
                rowLabel(decided, isOn: true).accessibilityElement(children: .combine)
            } else {
                heading(pickTitle)
                sureText
                let shown = options.filter { remaining.contains($0.id) }
                if isCoin || typeSize.isAccessibilitySize {
                    VStack(spacing: 12) {
                        ForEach(shown) { row($0) }
                    }
                    .padding(.vertical, 2)
                } else {
                    EditionCards(options: shown, selected: $selected).padding(.vertical, 2)
                }
            }
            Button(T("choose.none"), action: onFix).buttonStyle(.kwCenteredLink)
        }
        .padding(.top, answers.isEmpty ? 24 : 12)
    }

    private var sureText: some View {
        Text(Self.sureText(confidence, options: options.count, isCoin: isCoin))
            .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, -8)
    }

    /// „Mittel sicher erkannt“. Gibt es keine andere Ausgabe zur Wahl, steht dabei, was zu vergleichen ist.
    static func sureText(_ confidence: Confidence, options: Int, isCoin: Bool) -> String {
        let sure = SureLine.text(confidence, isOwn: false)
        return options > 1 ? sure : sure + ". " + T(isCoin ? "choose.compare.coin" : "choose.compare.card")
    }

    private var pickTitle: String {
        guard numbersDiffer else { return T("choose.pick") }
        if isCoin { return T("choose.pick.year") }
        // Die erste Ausgabe ist die erkannte. Ohne gelesene Nummer bleibt die offene Frage.
        guard let read = options.first?.imprint, !read.isEmpty else { return T("choose.pick.number") }
        return T("choose.read", read)
    }

    // MARK: Foto

    /// Zum Vergleichen die eigene Karte und daneben ihre Nummer groß; ist sie auf dem Foto nicht zu finden, der untere Rand der Karte, sonst die ganze Karte; Münzen immer ganz.
    @ViewBuilder
    private func picture(showsNumber: Bool, height: CGFloat) -> some View {
        if isCoin {
            CoinFace(image: photo, size: height)
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("choose.photo"))
                .accessibilityAddTraits(.isImage)
        } else if showsNumber, showsCard, let photo, let numberSpot {
            HStack(spacing: 14) {
                CardFace(image: photo, name: T("choose.photo"), width: height * cardAspect)
                    .overlay { NumberFrame(spot: numberSpot) }
                    .background { RoundedRectangle(cornerRadius: height * cardAspect * 0.05, style: .continuous).fill(KWStyle.bg).kwShade(0.5) }
                NumberCloseUp(photo: photo, spot: numberSpot)
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
                    .clipShape(RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous))
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("choose.photo"))
            .accessibilityAddTraits(.isImage)
        } else if showsNumber, let photo, let numberSpot {
            NumberCloseUp(photo: photo, spot: numberSpot)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .clipShape(RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous))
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
                        .frame(minWidth: 46, alignment: .leading)
                        .layoutPriority(1)
                }
                Text([option.title, option.detail, CardFinish.shown(option.hint)].filter { !$0.isEmpty }.joined(separator: ", "))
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
        .kwPicked(isOn, radius: 18)
        .contentShape(Rectangle())
    }
}

/// Weißer Rahmen auf der ganzen Karte: Diese Stelle ist daneben vergrößert.
private struct NumberFrame: View {
    /// Lage der Nummer auf der Karte, 0 bis 1.
    let spot: CGRect

    var body: some View {
        GeometryReader { proxy in
            let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
            shape.strokeBorder(.white, lineWidth: 2)
                .background { shape.strokeBorder(.black.opacity(0.35), lineWidth: 1).padding(-1) }
                .frame(width: spot.width * proxy.size.width + 8, height: spot.height * proxy.size.height + 6)
                .position(x: spot.midX * proxy.size.width, y: spot.midY * proxy.size.height)
        }
        .accessibilityHidden(true)
    }
}

/// Die gelesene Nummer aus dem eigenen Foto, stark vergrößert und in der Mitte, soweit der Kartenrand es zulässt.
struct NumberCloseUp: View {
    let photo: UIImage
    /// Lage der Nummer auf dem Foto, 0 bis 1.
    let spot: CGRect

    var body: some View {
        GeometryReader { proxy in
            let place = Self.place(spot, photo: photo.size, frame: proxy.size)
            Image(uiImage: photo).resizable().interpolation(.high)
                .frame(width: place.width, height: place.height)
                .offset(x: place.minX, y: place.minY)
        }
        .clipped()
    }

    /// Größe des ganzen Fotos und wohin es rückt, damit die Nummer etwa ein Viertel des Rahmens breit ist und das Foto ihn überall füllt.
    static func place(_ spot: CGRect, photo: CGSize, frame: CGSize) -> CGRect {
        guard photo.width > 0, photo.height > 0, frame.width > 0 else { return CGRect(origin: .zero, size: frame) }
        // Mindestens 30 % der Kartenbreite bleiben im Bild, sonst sähe man nur Druckpunkte; im schmalen Rahmen neben der Karte 19 %.
        let isNarrow = frame.width < 240
        let part = min(max(spot.width * (isNarrow ? 2.3 : 4), isNarrow ? 0.19 : 0.3), 1)
        let width = frame.width / part, height = max(width * photo.height / photo.width, frame.height)
        let x = min(max(spot.midX * width - frame.width / 2, 0), width - frame.width)
        let y = min(max(spot.midY * height - frame.height / 2, 0), height - frame.height)
        return CGRect(x: -x, y: -y, width: width, height: height)
    }
}

/// Die möglichen Ausgaben als Felder nebeneinander, groß darin nur das Merkmal, das sie unterscheidet, darunter Set und Ausführung.
/// Es gibt nur das eigene Foto, und das steht darüber: Als Bild anderer Ausgaben zeigte es eine falsche Nummer und die eigenen Knicke.
struct EditionCards: View {
    let options: [EditionOption]
    @Binding var selected: Int?

    var body: some View {
        let perRow = Self.perRow(options.count)
        let marks = Self.marks(options.map { (imprint: $0.imprint, hint: $0.hint, detail: $0.detail) })
        VStack(spacing: 14) {
            ForEach(Array(stride(from: 0, to: options.count, by: perRow)), id: \.self) { start in
                HStack(spacing: options.count == 3 ? 10 : 14) {
                    ForEach(start..<min(start + perRow, options.count), id: \.self) { index in
                        field(options[index], mark: marks[index])
                    }
                }
                // Alle Felder einer Reihe sind so hoch wie das höchste.
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Zwei oder drei in einer Reihe, vier als zwei Paare.
    static func perRow(_ count: Int) -> Int { count == 3 ? 3 : 2 }

    /// Was die Ausgaben unterscheidet: die aufgedruckte Nummer, sonst die Ausführung, sonst das Set.
    static func marks(_ options: [(imprint: String, hint: String, detail: String)]) -> [String] {
        if Set(options.map(\.imprint)).count > 1 { return options.map(\.imprint) }
        if Set(options.map(\.hint)).count > 1 { return options.map(\.hint) }
        return options.map(\.detail)
    }

    private func field(_ option: EditionOption, mark: String) -> some View {
        let isOn = option.id == selected
        let shownMark = CardFinish.shown(mark)
        let named = EditionOption(id: option.id, title: option.title, detail: option.detail, imprint: option.imprint,
                                  hint: CardFinish.shown(option.hint), action: option.action)
        let words = Self.caption(named, mark: shownMark, showsTitle: Set(options.map(\.title)).count > 1)
        let spoken = [shownMark, option.title, words].filter { !$0.isEmpty }.joined(separator: ", ")
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        return Button {
            Haptics.tick()
            selected = option.id
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                if !shownMark.isEmpty { markText(shownMark, isOn: isOn) }
                if !words.isEmpty {
                    Text(words)
                        .font(KWStyle.body(15, weight: isOn ? .semibold : .regular, relativeTo: .subheadline))
                        .foregroundStyle(isOn ? KWStyle.fg : KWStyle.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, options.count == 3 ? 12 : 18)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 104, maxHeight: .infinity, alignment: .topLeading)
            .background(isOn ? KWStyle.soft : KWStyle.bg, in: shape)
            .overlay { shape.strokeBorder(KWStyle.line, lineWidth: KWStyle.hairline).opacity(isOn ? 0 : 1) }
            .kwPicked(isOn, radius: 20)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Nummern groß, damit man sie mit einem Blick vergleicht; Wörter („Reverse Holo“) in Textgröße.
    private func markText(_ mark: String, isOn: Bool) -> some View {
        let isNumber = Self.isNumber(mark)
        return Text(mark)
            .font(isNumber ? Font.system(size: 52, weight: isOn ? .regular : .light).monospacedDigit() : KWStyle.body(17, weight: .semibold))
            .lineLimit(isNumber ? 1 : 3)
            .minimumScaleFactor(0.4)
    }

    /// „12“ oder „110/180“, nicht „Reverse Holo“ oder „1st Edition“.
    static func isNumber(_ mark: String) -> Bool { mark.contains { $0.isNumber } && mark.count <= 9 }

    /// Set und Ausführung; der Name nur, wenn die Ausgaben verschieden heißen. Was schon groß im Feld steht, folgt nicht noch einmal.
    static func caption(_ option: EditionOption, mark: String, showsTitle: Bool) -> String {
        [showsTitle ? option.title : "", option.detail, option.hint].filter { !$0.isEmpty && $0 != mark }.joined(separator: ", ")
    }

    /// Nur auf einem Foto, das genau die Karte zeigt, liegt die Nummer im Kartenbild an derselben Stelle.
    static func isCardShaped(_ size: CGSize) -> Bool {
        size.height > 0 && abs(size.width / size.height - cardAspect) < 0.06
    }
}

/// Wie sicher die Ausgabe ist. Unsicheres steht direkt unter dem Namen, sonst steht die Zeile unter „Mehr“.
struct SureLine: View {
    @Environment(\.kwOnColor) private var isOnColor
    let confidence: Confidence
    /// Vom Nutzer bestätigt, gewählt oder eingetragen.
    let isOwn: Bool

    var body: some View {
        let text = Self.text(confidence, isOwn: isOwn)
        Text(text)
            .font(KWStyle.body(15, relativeTo: .subheadline, fitting: text)).foregroundStyle(KWStyle.quiet(isOnColor))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Unsicher und nicht bestätigt: Das muss man sehen, ohne zu rollen.
    static func isUrgent(_ sure: (confidence: Confidence, isOwn: Bool)) -> Bool { !sure.isOwn && sure.confidence != .high }

    static func text(_ confidence: Confidence, isOwn: Bool) -> String {
        if isOwn { return T("sure.own") }
        switch confidence {
        case .high: return T("sure.high")
        case .medium: return T("sure.medium")
        case .low: return T("sure.low")
        }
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
