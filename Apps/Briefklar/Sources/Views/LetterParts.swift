import SwiftUI
import AVFoundation
import NaturalLanguage
import PhotoCore

/// Fahrplan zum Abhaken: ein Kästchen je Schritt, der aktuelle ist antippbar.
struct StepsBlock: View {
    let steps: [LetterAnalysis.Step]
    let completed: Int
    let canComplete: Bool
    let onComplete: () -> Void
    let onUndo: () -> Void

    /// Einzelne Blöcke ohne eigenen Stapel, damit `FoldColumn` zwischen zwei Schritten umbrechen kann.
    @ViewBuilder
    var body: some View {
        // Die Überschrift bleibt beim ersten Schritt.
        VStack(alignment: .leading, spacing: 10) {
            Text(T("detail.plan")).font(.post(.title3, strong: true)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            if let first = steps.first { button(0, first) }
        }
        .padding(.top, 24)
        ForEach(Array(steps.enumerated().dropFirst()), id: \.offset) { index, step in
            button(index, step)
        }
        VStack(alignment: .leading, spacing: 4) {
            Rule()
            if canComplete, completed > 0 {
                Button(T("detail.undo"), action: onUndo).buttonStyle(.textLink)
            }
        }
    }

    private func button(_ index: Int, _ step: LetterAnalysis.Step) -> some View {
        // Schritte werden der Reihe nach erledigt.
        let isCurrent = canComplete && index == completed
        let hint = index == steps.count - 1 ? T("detail.step.finish") : T("detail.step.hint")
        return Button(action: onComplete) { row(index, step) }
            .buttonStyle(.plain)
            .allowsHitTesting(isCurrent)
            .overlay(alignment: .top) { Rule() }
            .accessibilityLabel("\(step.title). \(step.detail)")
            .accessibilityValue(index < completed ? T("detail.step.done") : "")
            .accessibilityHint(isCurrent ? hint : "")
            .accessibilityRemoveTraits(isCurrent ? [] : .isButton)
    }

    private func row(_ index: Int, _ step: LetterAnalysis.Step) -> some View {
        let isDone = index < completed
        return HStack(alignment: .top, spacing: 14) {
            RoundedRectangle(cornerRadius: 7)
                .fill(isDone ? Palette.button : Color.clear)
                .overlay {
                    if isDone {
                        Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Palette.onInk)
                    } else {
                        RoundedRectangle(cornerRadius: 7).strokeBorder(index == completed && canComplete ? Palette.ink : Palette.ring, lineWidth: 1.6)
                    }
                }
                .frame(width: 26, height: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(step.title).font(.post(size: 17, strong: true)).foregroundStyle(isDone ? Palette.soft : Palette.ink)
                    .readingDirection(of: step.title)
                if !step.detail.isEmpty, !isDone {
                    Text(step.detail).font(.post(.subheadline)).foregroundStyle(Palette.soft).readingDirection(of: step.detail)
                }
                if canComplete, index == completed, index == steps.count - 1 {
                    Text(T("detail.step.finish")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 60, alignment: .topLeading)
        .contentShape(Rectangle())
    }
}

/// Beträge und Nummern, die man zum Antworten oder Zahlen braucht. Antippen kopiert.
struct FactsBlock: View {
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    let amounts: [LetterAnalysis.Amount]
    let references: [LetterAnalysis.Reference]
    @Bindable var item: LetterCase
    @State private var copied: String?

    var body: some View {
        if !amounts.isEmpty || !references.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(amounts.enumerated()), id: \.offset) { index, amount in
                    row(key: ReplyTemplates.key(index, amount), label: amount.label, value: Letters.money(amount), copy: nil, uncertain: amount.isUncertain)
                }
                ForEach(Array(references.enumerated()), id: \.offset) { index, reference in
                    row(key: ReplyTemplates.key(index, reference), label: reference.label, value: Letters.readable(reference.value),
                        copy: reference.value, uncertain: reference.isUncertain || isBrokenIBAN(reference.value))
                }
            }
        }
    }

    /// Eine Kontonummer mit falscher Prüfziffer nie ungeprüft zum Kopieren anbieten.
    private func isBrokenIBAN(_ value: String) -> Bool { IBANCheck.looksLikeIBAN(value) && !IBANCheck.isValid(value) }

    private func row(key: String, label: String, value: String, copy: String?, uncertain: Bool) -> some View {
        let isOpen = uncertain && !item.checkedValues.contains(key)
        return VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.post(.subheadline)).foregroundStyle(Palette.soft)
            Text(value)
                .font(.post(size: 20, strong: true, like: .title3))
                .monospacedDigit()
                .foregroundStyle(isOpen ? Palette.soft : Palette.ink)
                .lineLimit(IBANCheck.looksLikeIBAN(value) ? 1 : nil)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
            if isOpen {
                // Unsicher gelesen: nicht zum Kopieren anbieten, erst am Brief prüfen.
                Text(T("facts.check")).font(.post(.subheadline, strong: true)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                Button(T("facts.check.ok")) {
                    Haptics.tick()
                    item.checkedValues.insert(key)
                    keep(context)
                }
                .buttonStyle(.textLink)
            } else if let copy {
                Button(copied == key ? T("reply.copied") : T("reply.copy")) {
                    UIPasteboard.general.string = copy
                    Haptics.tap()
                    copied = key
                }
                .buttonStyle(.textLink)
                .accessibilityLabel(T("facts.copy", label))
            }
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Rule() }
    }
}

/// Antwort: Entwurf zum Lesen.
struct ReplyBlock: View {
    let item: LetterCase
    let analysis: LetterAnalysis

    private var text: String {
        if let draft = item.draft { return draft.body }
        guard let reply = ReplyTemplates.aiReply(for: analysis, country: item.rulesCountry) else { return "" }
        return ReplyTemplates.withoutUncertain(reply.body, analysis: analysis, checked: item.checkedValues)
    }

    /// Warum es keinen Entwurf gibt: beim Gericht ein anderer Weg, sonst nicht nötig.
    private var emptyText: String {
        if let remedy = Remedy.find(for: analysis), !remedy.hasTemplate {
            return remedy.whereText + " " + remedy.helpText(country: item.rulesCountry)
        }
        return T("reply.notNeeded")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !ScamCheck.evidence(for: analysis, country: item.rulesCountry, checked: item.checkedValues).isEmpty { WarningText(T("scam.advice")) }
            if let open = analysis.allDeadlines.first(where: { $0.kind == "objection" }) { RemedyChoice(item: item, deadline: open) }
            if text.isEmpty {
                Text(emptyText).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(item.draft == nil ? T("reply.draft") : T("reply.saved")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                Text(text).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3).readingDirection(of: text)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Öffnet „Als Brief schreiben“ mit festen Vorlagen und PDF.
struct ReplyButton: View {
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    var onUsed: () -> Void
    @State private var showWriter = false

    var body: some View {
        Button(item.draft == nil ? T("reply.write") : T("reply.continue")) { showWriter = true }
            .buttonStyle(.ink)
            .onAppear { if ScreenshotSupport.opensWriter { showWriter = true } }
            .sheet(isPresented: $showWriter) {
                ReplyWriterView(item: item, analysis: analysis, onUsed: onUsed)
            }
    }
}

/// Bei fremdsprachiger Erklärung: Frist und Absender zusätzlich so, wie sie auf Deutsch im Brief stehen,
/// damit man die Stelle im Brief oder am Amt wiederfindet.
struct OriginalBlock: View {
    let analysis: LetterAnalysis
    var language: String = Letters.explainLanguage
    let onOpenDeadline: () -> Void

    static func isNeeded(for language: String) -> Bool { language != "German" && language != "simple_german" }

    /// Der Fristsatz wörtlich; leer, wenn er fehlt oder verdeckt ist.
    static func sentence(_ analysis: LetterAnalysis) -> String {
        analysis.deadline.hasQuote ? analysis.deadline.quote.trimmingCharacters(in: .whitespacesAndNewlines) : ""
    }

    static func sender(_ analysis: LetterAnalysis) -> String {
        analysis.sender.name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        let quote: String = Self.sentence(analysis)
        let name: String = Self.sender(analysis)
        if Self.isNeeded(for: language), !(quote.isEmpty && name.isEmpty) {
            PlainSection(title: T("original.title")) {
                if !name.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("original.sender")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                        Text(name).font(.letter(size: 18)).foregroundStyle(Palette.ink).textSelection(.enabled)
                            .readingDirection(of: name)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                }
                if !quote.isEmpty {
                    PostRow(title: T("original.deadline"), detail: "„\(quote)“", action: onOpenDeadline)
                }
            }
        }
    }
}

/// Schwierige Wörter aus dem Brief.
struct TermsBlock: View {
    let terms: [LetterAnalysis.Term]

    var body: some View {
        if !terms.isEmpty {
            PlainSection(title: T("result.terms")) {
                ForEach(Array(terms.enumerated()), id: \.offset) { _, term in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(term.term).font(.post(.body, strong: true))
                        Text(term.meaning).font(.post(.body)).foregroundStyle(Palette.soft).readingDirection(of: term.meaning)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}

/// Hinweis auf Beratung, wenn die Sache ernst ist.
struct HelpBlock: View {
    let help: LetterAnalysis.HelpAdvice
    let country: String

    var body: some View {
        if help.level != "none" {
            PlainSection(title: help.level == "lawyer" ? T("help.card.lawyer") : T("help.card.advice")) {
                if !help.reason.isEmpty {
                    Text(help.reason).font(.post(.body)).readingDirection(of: help.reason)
                }
                VStack(spacing: 0) {
                    ForEach(AdviceCenters.list(topic: help.topic, level: help.level, country: country)) { AdviceRow(center: $0) }
                }
                Text(T("help.asof", AdviceCenters.asOf)).font(.post(.subheadline)).foregroundStyle(Palette.soft)
            }
        }
    }
}

/// Beratungsstelle als Zeile; mit Internetseite antippbar.
struct AdviceRow: View {
    @Environment(\.openURL) private var openURL
    let center: AdviceCenter

    var body: some View {
        Button {
            if let url = center.url { openURL(url) }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(center.name).font(.post(.body)).foregroundStyle(Palette.ink)
                    Text(center.detail).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if center.url != nil {
                    Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.soft).accessibilityHidden(true)
                }
            }
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(center.url != nil)
        .overlay(alignment: .bottom) { Rule() }
    }
}

/// Fester Hinweis unter jeder Erklärung.
struct LegalNote: View {
    var body: some View {
        Text(T("legal.note"))
            .font(.post(.subheadline))
            .foregroundStyle(Palette.soft)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Warnzeichen für einen gefälschten Brief. Sagt nie „gefälscht“, nur was auffällt und wie man es prüft.
struct ScamBlock: View {
    @Environment(\.modelContext) private var context
    @Environment(\.keep) private var keep
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis

    var body: some View {
        let signs = ScamCheck.warnings(for: analysis, country: item.rulesCountry, checked: item.checkedValues)
        // Eine falsch gelesene Kontonummer ist nur ein Hinweis zum Vergleichen.
        ForEach(ScamCheck.hints(for: analysis, country: item.rulesCountry, checked: item.checkedValues), id: \.self) { WarningText($0) }
        if !signs.isEmpty {
            PlainSection(title: T("scam.title")) {
                ForEach(Array(signs.enumerated()), id: \.offset) { _, sign in
                    WarningText(sign)
                }
                Text(T("scam.advice")).font(.post(.body)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                Button(T("scam.clear")) {
                    Haptics.tick()
                    item.clearSuspicion()
                    keep(context)
                }
                .buttonStyle(.textLink)
            }
            .padding(.bottom, 8)
        } else if !ScamCheck.warnings(for: analysis, country: item.rulesCountry).isEmpty {
            // Ein Tipp daneben darf die Warnung nicht für immer löschen.
            VStack(alignment: .leading, spacing: 4) {
                Text(T("scam.cleared")).font(.post(.body)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                Button(T("scam.undo")) {
                    Haptics.tick()
                    item.restoreSuspicion()
                    keep(context)
                }
                .buttonStyle(.textLink)
            }
            .padding(.bottom, 8)
        }
    }
}

/// Brief in der Liste: links, bis wann; daneben Betreff und Absender. Voll markiert ist nur die nächste Frist.
struct LetterRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.today) private var today
    @ScaledMetric(relativeTo: .body) private var tagSize: CGFloat = 18
    let item: LetterCase
    /// Läuft diese Frist als Nächstes ab?
    var isNext = false

    private var due: DueDate? { item.isClosed ? nil : item.nextDue(now: today) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .center, spacing: 10))
        HStack(spacing: 10) {
            layout {
                VStack(alignment: .leading, spacing: 9) { tag }
                    .frame(width: isLarge ? nil : 128, alignment: .leading)
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.title.softHyphenated).font(.post(size: 17, strong: !item.isClosed)).foregroundStyle(Palette.ink)
                        .accessibilityLabel(item.title)
                    if item.title != item.sender {
                        Text(item.sender).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                    }
                    if asksHere { Text(T("termination.ask.short")).font(.post(.subheadline, strong: true)).foregroundStyle(Palette.ink) }
                    if let line = statusLine { Text(line).font(.post(.subheadline, strong: isOverdue)).foregroundStyle(isOverdue ? Palette.ink : Palette.soft) }
                }
                .lineLimit(isLarge ? 3 : 2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Chevron()
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder
    private var tag: some View {
        let size: CGFloat = min(tagSize, 34)
        if item.isClosed {
            Image(systemName: "checkmark").font(.system(size: 19, weight: .medium)).foregroundStyle(Palette.ink)
                .accessibilityLabel(T("letters.done"))
        } else if let due {
            let seed = CGFloat(item.id.uuid.0 % 7) + 1
            let date = Text(Headline.tag(due)).font(.post(fixed: size)).lineLimit(1).minimumScaleFactor(0.7)
            if isNext {
                date.marked(tail: 13, extra: 6, seed: seed)
            } else {
                date.underMarked(seed: seed)
            }
            if due.isOpen || due.isOwnWord {
                Text(T(due.isOpen ? "list.estimated" : "list.own")).font(.post(size: 14, like: .footnote)).foregroundStyle(Palette.soft)
            }
        } else {
            Text(item.noDayShort)
                .font(.post(fixed: min(tagSize, 34) - 1, strong: item.needsLook)).foregroundStyle(item.needsLook ? Palette.ink : Palette.soft)
                .lineLimit(2).minimumScaleFactor(0.8)
        }
    }

    /// „Kündigung? Bitte prüfen“ steht in der Liste, bis der Nutzer geantwortet hat; ohne Frist schon in der linken Spalte.
    private var asksHere: Bool { item.wantsTerminationCheck && !(due == nil && item.noDayShort == T("termination.ask.short")) }

    private var isOverdue: Bool { due.map { Letters.daysLeft(until: $0.date, now: today) < 0 } ?? false }

    /// Nur, was die linke Spalte nicht schon sagt: vorbei, heute, morgen oder wann erledigt.
    private var statusLine: String? {
        if item.isClosed { return T("detail.closed.banner", (item.closedAt ?? .now).dayMonthShort) }
        guard let due else { return nil }
        let days = Letters.daysLeft(until: due.date, now: today)
        return days < 2 ? Letters.countdownText(days, isAppointment: due.isAppointment, isSafe: due.isSafe && !due.isOpen).sentenceStart : nil
    }
}

/// Vorlesen auf dem iPhone (ohne Internet). Die Stimme passt sich der Sprache der Erklärung an.
@Observable
final class ReadAloud: NSObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    var isSpeaking = false

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func toggle(_ text: String) {
        if synthesizer.isSpeaking {
            stop()
            return
        }
        // Auch bei stumm geschaltetem iPhone hörbar: Wer „Vorlesen“ tippt, will es hören.
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
        try? session.setActive(true)
        let utterance = AVSpeechUtterance(string: text)
        if let language = NLLanguageRecognizer.dominantLanguage(for: text)?.rawValue {
            utterance.voice = AVSpeechSynthesisVoice(language: language)
        }
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func stop() {
        guard isSpeaking else { return }
        synthesizer.stopSpeaking(at: .immediate)
        finish()
    }

    /// Andere Musik darf wieder laut werden.
    private func finish() {
        isSpeaking = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        finish()
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        isSpeaking = false
    }
}

extension String {
    /// Sehr lange Wörter (Betreffzeilen sind meist deutsch) bekommen weiche Trennstellen; sonst brechen sie mitten in der Silbe um.
    var softHyphenated: String {
        let german = Locale(identifier: "de") as CFLocale
        return components(separatedBy: " ").map { word in
            guard word.count > 18 else { return word }
            let text = word as NSString
            let out = NSMutableString(string: word)
            var end = text.length - 2
            while end > 3 {
                let spot = CFStringGetHyphenationLocationBeforeIndex(text, end, CFRange(location: 0, length: text.length), 0, german, nil)
                guard spot != kCFNotFound, spot > 2 else { break }
                out.insert("\u{00AD}", at: spot)
                end = spot
            }
            return out as String
        }.joined(separator: " ")
    }
}
