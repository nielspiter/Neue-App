import SwiftUI
import PhotoCore

// Bausteine aus den Entwürfen (Platz 1 je Bildschirm, `entwuerfe/rank.json`), gemeinsam für Karte und Münze.

/// Urteil als ein Satz direkt unter dem Preis (Blindtest Claude Runde 3 Nr. 2): keine Kapsel „Ein paar Euro“ und keine
/// zweite Zeile „Vermutlich …“ mehr, die nur den Preis wiederholten. VoiceOver nennt die Einstufung weiter (ohne Beleg
/// als Vermutung, Messlatte Nr. 38).
struct VerdictLine: View {
    let tier: Valuation.Tier
    let sentence: String
    /// Ohne belegten Preis ist das Urteil eine Vermutung und wird so vorgelesen.
    var presumed = false

    var body: some View {
        Text(sentence)
            .font(KWStyle.body(15, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(presumed ? T("tier.\(tier.rawValue).presumed") : tier.title)
            .accessibilityValue(sentence)
    }
}

/// Seltenheit als fünf feine Striche 4 pt mit 3 pt Lücke (nur Anzeige): gefüllt in Akzent, leer #E9EBEF (Blindtest 2 Nr. 3).
struct RarityMeter: View {
    /// 0…1
    let fraction: Double
    let caption: String
    /// Skala „häufig … sehr selten“ unter den Strichen; aus, wenn die Beschriftung schon ein solches Wort ist (Münze).
    var showsScale = true

    /// Gefüllte Felder (1…5).
    static func filledCells(_ fraction: Double) -> Int {
        min(5, max(1, Int((min(max(fraction, 0), 1) * 5).rounded(.up))))
    }

    var body: some View {
        let filled = Self.filledCells(fraction)
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                KWLabelHead(text: T("rarity.title"))
                Text(caption)
                    .font(KWStyle.body(12, weight: .medium, relativeTo: .caption))
                    .foregroundStyle(KWStyle.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            HStack(spacing: 3) {
                ForEach(0..<5, id: \.self) { index in
                    Capsule()
                        .fill(index < filled ? KWStyle.ac : KWStyle.barEmpty)
                        .frame(height: 4)
                }
            }
            if showsScale {
                HStack {
                    Text(T("rarity.common"))
                    Spacer()
                    Text(T("rarity.rare"))
                }
                .font(KWStyle.body(12, relativeTo: .caption2))
                .foregroundStyle(KWStyle.mute)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("rarity.title"))
        .accessibilityValue(caption)
    }
}

/// „Echte Verkäufe ansehen“ als schlichter Textlink, fast schwarz mit Pfeil (Blindtest Claude Runde 4 Nr. 1) (Blindtest Claude Runde 3 Nr. 4: kein zweiter Knopf neben
/// „In die Sammlung“): öffnet die Suche nach verkauften Stücken im Browser. Die App selbst sendet dabei nichts; das sagt
/// der Hinweis für VoiceOver und der aufklappbare Hinweis des Bildschirms.
struct SoldItemsButton: View {
    @Environment(\.openURL) private var openURL
    let url: URL?

    var body: some View {
        if let url {
            Button {
                Haptics.tap()
                openURL(url)
            } label: {
                HStack(spacing: 4) {
                    Text(T("sold.button"))
                        .multilineTextAlignment(.leading)
                    Image(systemName: "arrow.up.right")
                        .font(.footnote.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                // Fast schwarz mit Pfeil statt Akzent (Blindtest Claude Runde 4 Nr. 1: Akzent nur für Daten und Auswahl).
                .foregroundStyle(KWStyle.fg)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("sold.footnote"))
        }
    }
}

/// Umschalter Karte · Münze (Startseite), eckig mit Rahmen.
struct KindToggle: View {
    @Binding var kind: ItemKind

    var body: some View {
        KWSegmented(options: ItemKind.allCases.map { (value: $0, title: $0.title) }, selection: $kind)
            .frame(maxWidth: 190)
    }
}

/// Eine Ausgabe in der Auswahl „Welche Ausgabe liegt vor dir?“.
struct EditionOption: Identifiable {
    let id: Int
    /// Sprach-Kürzel („DE“) oder leer.
    let code: String
    let title: String
    let detail: String
    /// „Erkennst du an: …“ (aus vorhandenen Varianten-Texten) oder leer.
    let hint: String
    let action: () -> Void
}

/// Antwort auf eine Frage zur Ausgabe: „Weiß nicht“ überspringt die Frage, ohne die Ausgabe auszuschließen.
enum EditionAnswer: Equatable {
    case yes, no, unsure
}

/// Was der Ausgabe-Schritt gerade zeigt, nur aus den bisherigen Antworten abgeleitet (ohne Oberfläche testbar).
struct EditionQuiz: Equatable {
    /// Position in den erfragbaren Ausgaben, nach der gerade gefragt wird; `nil` = keine Frage mehr.
    var question: Int?
    /// Feststehende Ausgabe (id): dann nur diese Zeile und „Diese Ausgabe nehmen“.
    var decided: Int?
    /// Ausgaben (ids), die noch in Frage kommen; am Ende der Fragen als Liste zum Antippen.
    var remaining: [Int]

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
            case .yes:
                return EditionQuiz(question: nil, decided: id, remaining: [id])
            case .no:
                ruledOut.insert(id)
            case .unsure:
                break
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

/// Eine konkrete, sichtbare Sache je Frage (Blindtest Claude Runde 4, Ausgabe Nr. 4): aus dem Erkennungsmerkmal der Ausgabe
/// („1st Edition · Rare Holo“) wird „Ist auf der Karte das Zeichen „1. Auflage“ zu sehen?“ statt „Siehst du das: …?“.
enum EditionQuestion: Equatable {
    case firstEdition, unlimited, reverseHolo, holo
    case other(String)

    static func of(_ hint: String) -> EditionQuestion {
        let text = hint.lowercased()
        let firstEdition = ["1st edition", "1st ed.", "first edition", "1. auflage", "erste auflage", "1. edition", "1ère édition",
                            "1re édition", "primera edición", "1a edición", "prima edizione", "1ª edizione", "1ª edição",
                            "eerste editie", "1e editie", "1. edycja", "pierwsza edycja"]
        if firstEdition.contains(where: { text.contains($0) }) { return .firstEdition }
        if text.contains("unlimited") { return .unlimited }
        if text.contains("reverse") { return .reverseHolo }
        if ["holo", "foil", "glitzer"].contains(where: { text.contains($0) }) { return .holo }
        return .other(hint)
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

/// Foto zuerst (Blindtest Claude Runde 4, Ausgabe Nr. 1): dein Foto groß und mittig, darunter grau, was erkannt wurde.
/// Ein Vergleichsbild gibt es vor der Bestätigung nicht (die App fragt vorher keine Bilddatenbank ab).
struct EditionPhoto: View {
    let image: UIImage
    /// Münzen rund.
    var round = false
    let caption: String

    var body: some View {
        VStack(spacing: 10) {
            photo
                .shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1)
                .accessibilityLabel(T("choose.photo"))
            if !caption.isEmpty {
                Text(caption)
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var photo: some View {
        if round {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 168, height: 168)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(KWStyle.line, lineWidth: KWStyle.border) }
        } else {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 150, height: 210)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(KWStyle.line, lineWidth: KWStyle.border)
                }
        }
    }
}

/// Foto oben im Ergebnis (Blindtest Claude Runde 5 Nr. 1, Runde 6 Nr. 2): dein Foto ganz sichtbar (eingepasst), höchstens
/// 200 pt hoch, damit Preis und Begründung ohne Scrollen zu sehen sind; Ecken 20, weicher Schatten. Für Karte und Münze gleich.
struct ResultHeroPhoto: View {
    let image: UIImage

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous)
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .clipShape(shape)
            .overlay { shape.strokeBorder(KWStyle.line, lineWidth: KWStyle.border) }
            .shadow(color: .black.opacity(0.10), radius: 12, x: 0, y: 6)
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .accessibilityLabel(T("choose.photo"))
    }
}

/// Antwort-Karte Ja / Nein (Blindtest Claude Runde 6, Ausgabe Nr. 3): weiße Karte mit feinem Rand, Ecken 16, 56 pt hoch,
/// 17 pt halbfett; gedrückt mit Akzent-Rand und heller Akzent-Fläche. „Weiß nicht“ ist ein schlichter Textknopf.
struct KWAnswerButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return configuration.label
            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(configuration.isPressed ? KWStyle.acTint : KWStyle.card, in: shape)
            .overlay {
                shape.strokeBorder(configuration.isPressed ? KWStyle.ac : KWStyle.line, lineWidth: configuration.isPressed ? 1.5 : KWStyle.border)
            }
            .shadow(color: .black.opacity(0.04), radius: 1.5, x: 0, y: 1)
            .opacity(isEnabled ? 1 : 0.5)
    }
}

/// Ausgabe Frage für Frage (Astra-Abstimmung Runde 1, neu nach Blindtest Claude Runde 4, Ausgabe): immer nur eine konkrete
/// Frage mit drei großen Antworten Ja / Nein / Weiß nicht, darüber eine schlanke Fortschrittsleiste im Akzent. Steht die
/// Ausgabe fest, zeigt der Schritt nur ihre Zeile und den Akzent-Knopf „Diese Ausgabe nehmen“; erst der Knopf
/// übernimmt sie. Nach der letzten Frage ohne Ergebnis: Liste der übrigen Ausgaben ohne Vorauswahl. Kein Preis je Zeile
/// (Messlatte Nr. 37). Einziger Textknopf: „Keine passt? Selbst eintragen“.
struct EditionPicker: View {
    let options: [EditionOption]
    /// Münzen: Fragen nennen die Münze statt der Karte.
    var isCoin = false
    var onFix: (() -> Void)?
    @State private var answers: [EditionAnswer] = []
    /// Angetippte Zeile in der Liste am Ende der Fragen.
    @State private var selected: Int?

    /// Ausgaben mit Erkennungsmerkmal, nach denen einzeln gefragt werden kann.
    private var askable: [EditionOption] { options.filter { !$0.hint.isEmpty } }

    private var quiz: EditionQuiz {
        EditionQuiz.evaluate(optionIDs: options.map { $0.id }, askableIDs: askable.map { $0.id }, answers: answers)
    }

    var body: some View {
        let state = quiz
        VStack(alignment: .leading, spacing: 14) {
            if !askable.isEmpty || !answers.isEmpty { progressRow(state) }
            if let index = state.question, index < askable.count {
                question(askable[index])
            } else if let option = decidedOption(state) {
                heading(progressText(state))
                rowLabel(option, isOn: true)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isSelected)
                Spacer(minLength: 12)
                takeButton(option)
            } else {
                heading(progressText(state))
                ForEach(listOptions(state)) { option in
                    row(option)
                }
                Spacer(minLength: 12)
                takeButton(options.first(where: { $0.id == selected }))
            }
            if let onFix { fixButton(onFix) }
        }
        .foregroundStyle(KWStyle.fg)
    }

    /// Große Überschrift des Schritts (die Frage selbst bzw. „Ausgabe gefunden“), 22 pt halbfett.
    private func heading(_ text: String) -> some View {
        Text(text)
            .font(KWStyle.body(22, weight: .semibold, relativeTo: .title2))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Abschnitte des Fortschritts: je Frage einer; erledigt sind die beantworteten plus die gerade gestellte, nach den
    /// Fragen alle.
    private func doneSteps(_ state: EditionQuiz) -> Int {
        if let index = state.question { return index + 1 }
        return askable.count
    }

    private func decidedOption(_ state: EditionQuiz) -> EditionOption? {
        guard let id = state.decided else { return nil }
        return options.first(where: { $0.id == id })
    }

    private func listOptions(_ state: EditionQuiz) -> [EditionOption] {
        options.filter { state.remaining.contains($0.id) }
    }

    private func progressText(_ state: EditionQuiz) -> String {
        if let index = state.question { return T("choose.ask.step", index + 1, askable.count) }
        if state.decided != nil { return options.count > 1 ? T("choose.found") : T("choose.check") }
        return T("choose.pick")
    }

    /// Schlanke Fortschrittsleiste 4 pt im Akzent statt „Frage 1 von 3“ (Blindtest Claude Runde 5, Ausgabe Nr. 2; VoiceOver
    /// liest weiter „Frage 1 von 3“). Sobald eine Antwort gegeben ist, steht links davor ein deutlicher Zurück-Pfeil
    /// (Blindtest Claude Runde 6, Ausgabe Nr. 5). Ohne Fragen keine Leiste.
    private func progressRow(_ state: EditionQuiz) -> some View {
        HStack(alignment: .center, spacing: 12) {
            if !answers.isEmpty {
                Button {
                    Haptics.tick()
                    withAnimation(.easeOut(duration: 0.2)) {
                        answers.removeLast()
                        selected = nil
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(KWStyle.fg)
                        .frame(width: 36, height: 36)
                        .background(KWStyle.card, in: Circle())
                        .overlay { Circle().strokeBorder(KWStyle.line, lineWidth: KWStyle.border) }
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("choose.back"))
            }
            if !askable.isEmpty {
                KWStepBar(total: askable.count, done: doneSteps(state))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(progressText(state))
            } else {
                Spacer(minLength: 0)
            }
        }
        .frame(minHeight: 44)
    }

    /// Eine konkrete Frage als große Überschrift, darunter (unten in der Daumenzone) Ja und Nein als feine Karten mit
    /// Symbol nebeneinander und „Weiß nicht“ als schlichter Textknopf (Blindtest Claude Runde 6, Ausgabe Nr. 3).
    private func question(_ option: EditionOption) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            heading(EditionQuestion.of(option.hint).text(coin: isCoin))
            Spacer(minLength: 6)
            VStack(spacing: 10) {
                KWButtonPair(spacing: 10) {
                    answerButton(T("choose.yes"), symbol: "checkmark", answer: .yes)
                } second: {
                    answerButton(T("choose.no"), symbol: "xmark", answer: .no)
                }
                unsureButton
            }
        }
    }

    private func answerButton(_ title: String, symbol: String, answer: EditionAnswer) -> some View {
        Button {
            if answer == .yes { Haptics.success() } else { Haptics.tick() }
            withAnimation(.easeOut(duration: 0.2)) { answers.append(answer) }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(KWStyle.ac)
                    .accessibilityHidden(true)
                Text(title)
            }
        }
        .buttonStyle(KWAnswerButtonStyle())
    }

    /// „Weiß nicht“: schlichter Textknopf, 44 pt Tippfläche, überspringt die Frage.
    private var unsureButton: some View {
        Button {
            Haptics.tick()
            withAnimation(.easeOut(duration: 0.2)) { answers.append(.unsure) }
        } label: {
            Text(T("choose.unsure"))
                .font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.mute)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func takeButton(_ option: EditionOption?) -> some View {
        Button {
            Haptics.success()
            option?.action()
        } label: {
            Text(T("choose.take"))
        }
        // Bestätigen im Akzent (Blindtest Claude Runde 5 Nr. 2: feste Aufgabe des Akzents).
        .buttonStyle(.kwAccent)
        .disabled(option == nil)
    }

    /// „Keine passt? Selbst eintragen“: zentriert, in Akzentfarbe mit Stift-Symbol, 44 pt Tippfläche (Blindtest Claude
    /// Runde 6, Ausgabe Nr. 4: Akzent-Link statt vergessen wirkender Zeile).
    private func fixButton(_ onFix: @escaping () -> Void) -> some View {
        Button(action: onFix) {
            HStack(spacing: 6) {
                Image(systemName: "pencil")
                    .font(.footnote.weight(.semibold))
                    .accessibilityHidden(true)
                Text(T("choose.none"))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.ac)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Zeile der Liste zum Antippen.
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

    /// Ausgabe als feine Karte: Sprach-Kürzel, Name, Set · Nummer, „Erkennst du an: …“; gewählt mit Akzent-Rand und Haken.
    private func rowLabel(_ option: EditionOption, isOn: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous)
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(isOn ? KWStyle.ac : KWStyle.fg)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    if !option.code.isEmpty {
                        Text(option.code)
                            .font(KWStyle.body(14, weight: .medium, relativeTo: .subheadline))
                            .foregroundStyle(KWStyle.mute)
                    }
                    Text(option.title)
                        .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                        .multilineTextAlignment(.leading)
                }
                if !option.detail.isEmpty {
                    Text(option.detail)
                        .font(KWStyle.body(13, relativeTo: .footnote))
                        .foregroundStyle(KWStyle.mute)
                        .multilineTextAlignment(.leading)
                }
                if !option.hint.isEmpty {
                    KWHairline().padding(.vertical, 4)
                    (Text(T("choose.hint")).bold() + Text(" " + option.hint))
                        .font(KWStyle.body(13, relativeTo: .footnote))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(KWStyle.fg)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Gewählt: helle Akzent-Fläche mit Akzent-Rand (Blindtest Claude Runde 5 Nr. 2).
        .background(isOn ? KWStyle.acTint : KWStyle.card, in: shape)
        .overlay { shape.strokeBorder(isOn ? KWStyle.ac : KWStyle.line, lineWidth: isOn ? 1.5 : KWStyle.border) }
        .contentShape(Rectangle())
    }
}

extension Valuation {
    /// Seltenheit einer Karte aus der gedruckten Seltenheit und Variante, grob auf 0…1 (nur für den Regler).
    static func rarityFraction(rarity: String, variant: String) -> Double {
        let text = (rarity + " " + variant).lowercased()
        let steps: [(String, Double)] = [
            ("secret", 0.95), ("hyper", 0.95), ("special illustration", 0.9), ("gold", 0.9), ("1st edition", 0.85),
            ("ultra", 0.8), ("full art", 0.75), ("mythic", 0.75), ("illustration", 0.7), ("double rare", 0.65),
            ("holo", 0.55), ("foil", 0.5), ("rare", 0.45), ("uncommon", 0.25), ("common", 0.1)
        ]
        return steps.first { text.contains($0.0) }?.1 ?? 0.3
    }

    /// Wort zur Seltenheit (Beschriftung des Reglers).
    static func rarityWord(_ fraction: Double) -> String {
        switch fraction {
        case ..<0.2: return T("rarity.word.1")
        case ..<0.4: return T("rarity.word.2")
        case ..<0.6: return T("rarity.word.3")
        case ..<0.8: return T("rarity.word.4")
        default: return T("rarity.word.5")
        }
    }
}
