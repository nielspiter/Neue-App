import SwiftUI
import AVFoundation
import NaturalLanguage
import PhotoCore

/// Kopf eines Briefs: Absender, Betreff, Datum.
struct LetterHeader: View {
    let analysis: LetterAnalysis

    private var line: String {
        let sender = analysis.sender.name.isEmpty ? Letters.senderLabel(analysis.sender.kind) : analysis.sender.name
        guard let date = analysis.dateOfLetter else { return sender }
        return "\(sender), \(T("letter.dated", date.dayMonthYear))"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(analysis.subject.isEmpty ? Letters.letterTypeLabel(analysis.letterType) : analysis.subject)
                .font(.post(.title, strong: true))
                .foregroundStyle(Palette.ink)
            Text(line).font(.post(.subheadline)).foregroundStyle(Palette.soft)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// „In einfachen Worten“: Zusammenfassung und das Wichtigste.
struct PlainWords: View {
    static let detailedKey = "briefklar.detailed"
    @AppStorage(PlainWords.detailedKey) private var detailed = true
    @State private var reader = ReadAloud()
    let analysis: LetterAnalysis

    var body: some View {
        PlainSection(title: T("result.plain")) {
            Text(analysis.summary).font(.post(.body)).readingDirection(of: analysis.summary)
            if !analysis.ifIgnored.isEmpty {
                Text(T("result.ifIgnored", analysis.ifIgnored)).font(.post(.body)).readingDirection(of: analysis.ifIgnored)
            }
            if detailed {
                ForEach(Array(analysis.keyPoints.enumerated()), id: \.offset) { index, point in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("\(index + 1)").font(.post(.body, strong: true)).monospacedDigit().foregroundStyle(Palette.soft)
                        Text(point).font(.post(.body)).readingDirection(of: point)
                    }
                }
            }
            HStack(spacing: 24) {
                Button(reader.isSpeaking ? T("read.stop") : T("read.start")) { reader.toggle(spokenText) }
                if !analysis.keyPoints.isEmpty {
                    Button(detailed ? T("result.short") : T("result.detailed")) { detailed.toggle() }
                }
            }
            .buttonStyle(.textLink)
        }
        .onDisappear { reader.stop() }
    }

    private var spokenText: String {
        ([analysis.inOneSentence, analysis.summary, analysis.ifIgnored] + (detailed ? analysis.keyPoints : []))
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

/// Fahrplan zum Abhaken: der aktuelle Schritt mit Text und Taste, die anderen als Zeile.
struct StepsBlock: View {
    let steps: [LetterAnalysis.Step]
    let completed: Int
    let canComplete: Bool
    let onComplete: () -> Void
    let onUndo: () -> Void

    var body: some View {
        PlainSection(title: T("detail.plan")) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    marker(index).frame(width: 24, alignment: .leading)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title)
                            .font(.post(.body, strong: index == completed))
                            .foregroundStyle(index < completed ? Palette.soft : Palette.ink)
                            .readingDirection(of: step.title)
                        if index >= completed {
                            Text(step.detail).font(.post(.subheadline)).foregroundStyle(Palette.soft).readingDirection(of: step.detail)
                        }
                        if canComplete, index == completed {
                            Button(index == steps.count - 1 ? T("detail.step.finish") : T("detail.step.done"), action: onComplete)
                                .buttonStyle(.textLink)
                        }
                    }
                }
                .accessibilityElement(children: .contain)
            }
            if canComplete, completed > 0 {
                Button(T("detail.undo"), action: onUndo).buttonStyle(.textLink)
            }
        }
    }

    @ViewBuilder
    private func marker(_ index: Int) -> some View {
        if index < completed {
            Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(Palette.ink).accessibilityLabel(T("detail.step.done"))
        } else {
            Text("\(index + 1)").font(.post(.body, strong: true)).monospacedDigit().foregroundStyle(index == completed ? Palette.ink : Palette.soft)
        }
    }
}

/// Beträge und Nummern, die man zum Antworten oder Zahlen braucht. Antippen kopiert.
struct FactsBlock: View {
    @Environment(\.modelContext) private var context
    let amounts: [LetterAnalysis.Amount]
    let references: [LetterAnalysis.Reference]
    @Bindable var item: LetterCase
    @State private var copied: String?

    var body: some View {
        if !amounts.isEmpty || !references.isEmpty {
            PlainSection(title: T("result.facts")) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(amounts.enumerated()), id: \.offset) { index, amount in
                        row(key: "a\(index):\(amount.value)", label: amount.label, value: Letters.money(amount), copy: nil, uncertain: amount.isUncertain)
                    }
                    ForEach(Array(references.enumerated()), id: \.offset) { index, reference in
                        row(key: "r\(index):\(reference.value)", label: reference.label, value: Letters.readable(reference.value),
                            copy: reference.value, uncertain: reference.isUncertain || isBrokenIBAN(reference.value))
                    }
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
                .font(.post(.body, strong: true))
                .monospacedDigit()
                .foregroundStyle(isOpen ? Palette.soft : Palette.ink)
                .lineLimit(IBANCheck.looksLikeIBAN(value) ? 1 : nil)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
            if isOpen {
                // Unsicher gelesen: nicht zum Kopieren anbieten, erst am Brief prüfen.
                Text(T("facts.check")).font(.post(.subheadline)).foregroundStyle(Palette.urgent).fixedSize(horizontal: false, vertical: true)
                Button(T("facts.check.ok")) {
                    Haptics.tick()
                    item.checkedValues.insert(key)
                    try? context.save()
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
        .overlay(alignment: .bottom) { Perforation() }
    }
}

/// Antwort: Entwurf zum Lesen, dazu „Als Brief schreiben“ mit festen Vorlagen und PDF.
struct ReplyBlock: View {
    @Bindable var item: LetterCase
    let analysis: LetterAnalysis
    var onUsed: () -> Void
    @State private var showWriter = false

    private var text: String {
        if let draft = item.draft { return draft.body }
        return analysis.reply.needed ? analysis.reply.body : ""
    }

    var body: some View {
        PlainSection(title: T("reply.title")) {
            if text.isEmpty {
                Text(T("reply.notNeeded")).font(.post(.body)).foregroundStyle(Palette.soft).fixedSize(horizontal: false, vertical: true)
            } else {
                Text(item.draft == nil ? T("reply.draft") : T("reply.saved")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                Text(text).font(.post(.body)).lineLimit(5).readingDirection(of: text)
            }
            Button(item.draft == nil ? T("reply.write") : T("reply.continue")) { showWriter = true }
                .buttonStyle(.textLink)
        }
        .sheet(isPresented: $showWriter) {
            ReplyWriterView(item: item, analysis: analysis, onUsed: onUsed)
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
                    Text(center.name).font(.post(.body)).foregroundStyle(center.url == nil ? Palette.ink : Palette.blue)
                    Text(center.detail).font(.post(.subheadline)).foregroundStyle(Palette.soft)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if center.url != nil {
                    Image(systemName: "arrow.up.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.blue).accessibilityHidden(true)
                }
            }
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(center.url != nil)
        .overlay(alignment: .bottom) { Perforation() }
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
    let signs: [String]

    var body: some View {
        if !signs.isEmpty {
            PlainSection(title: T("scam.title")) {
                ForEach(Array(signs.enumerated()), id: \.offset) { _, sign in
                    Text(sign).font(.post(.body, strong: true)).foregroundStyle(Palette.urgent).readingDirection(of: sign)
                }
                Text(T("scam.advice")).font(.post(.body)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Brief in einer Liste: links die Tage bis zur Frist, daneben Betreff und Absender.
struct LetterRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.today) private var today
    let item: LetterCase

    private var due: DueDate? { item.isClosed ? nil : item.nextDue(now: today) }
    private var days: Int? { due.map { Letters.daysLeft(until: $0.date, now: today) } }

    private var dateLine: String {
        if item.isClosed { return T("detail.closed.banner", (item.closedAt ?? .now).dayMonthShort) }
        if let text = Letters.deadlineText(item, now: today) { return text }
        return item.isUnclear ? T("deadline.unclear.short") : T("deadline.none.short")
    }

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 0) {
                Text(days.map { "\($0)" } ?? "–")
                    .font(.post(.title, strong: true))
                    .monospacedDigit()
                    .foregroundStyle(days == nil ? Palette.soft : Letters.tint(days: days))
                if let days {
                    Text(abs(days) == 1 ? T("unit.day") : T("unit.days")).font(.post(.footnote)).foregroundStyle(Palette.soft)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: typeSize.isAccessibilitySize ? nil : 56, alignment: .leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(days.map { Letters.countdownText($0, isAppointment: due?.isAppointment == true) } ?? "")
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title).font(.post(.body, strong: true)).foregroundStyle(Palette.ink).lineLimit(2)
                if item.title != item.sender {
                    Text(item.sender).font(.post(.subheadline)).foregroundStyle(Palette.soft).lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                }
                Text(dateLine)
                    .font(.post(.subheadline, strong: isUrgent))
                    .foregroundStyle(isUrgent ? Palette.urgent : Palette.soft)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var isUrgent: Bool { days.map { Letters.isUrgent(days: $0) } ?? false }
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
