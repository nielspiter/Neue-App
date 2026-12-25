import SwiftUI
import AVFoundation
import NaturalLanguage
import PhotoCore

/// Symbol des Absenders im runden Quadrat.
struct SenderIcon: View {
    @Environment(\.theme) private var theme
    let kind: String
    var size: CGFloat = 44

    var body: some View {
        Image(systemName: Letters.symbol(forSender: kind))
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(theme.accent)
            .frame(width: size, height: size)
            .background(theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Kopf eines Briefs: Absender, Art, Betreff.
struct LetterHeader: View {
    @Environment(\.theme) private var theme
    let analysis: LetterAnalysis

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            SenderIcon(kind: analysis.sender.kind, size: 52)
            VStack(alignment: .leading, spacing: 6) {
                Text(analysis.sender.name.isEmpty ? Letters.senderLabel(analysis.sender.kind) : analysis.sender.name)
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(analysis.subject)
                    .font(theme.heading(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    Chip(Letters.letterTypeLabel(analysis.letterType))
                    if let date = analysis.dateOfLetter {
                        Text(T("letter.dated", date.formatted(date: .abbreviated, time: .omitted)))
                            .font(theme.font(.caption))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Die wichtigste Aussage groß: bis wann, was zu tun ist.
/// Solange der Ankunftstag nicht bestätigt ist, bleibt die Frist sichtbar offen: „voraussichtlich“ und in neutraler Farbe
/// (Messlatte Nr. 37). Ohne wörtliche Stelle im Brief zeigt die Karte keine gerechnete Zahl (Nr. 38).
struct DeadlineBanner: View {
    @Environment(\.theme) private var theme
    let deadline: Date?
    let description: String
    let urgency: Urgency
    let isEstimated: Bool
    var onEdit: (() -> Void)?
    /// Wie die App die Frist gerechnet hat.
    var calculation: String = ""
    /// Die Stelle im Brief, wörtlich.
    var quote: String = ""
    /// In den Kalender eintragen.
    var onCalendar: (() -> Void)?
    /// Art der Frist, z. B. „Zahlung“ oder „Einspruch“, wenn der Brief mehrere nennt.
    var kindLabel: String? = nil
    /// Der Brief nennt eine Frist, die Stelle wurde aber nicht gefunden.
    var missingQuote: Bool = false
    /// Antwort vorbereiten (springt zum Antwort-Entwurf).
    var onReply: (() -> Void)? = nil

    private var days: Int? { deadline.map { Letters.daysLeft(until: $0) } }
    private var tint: Color {
        if missingQuote { return .orange }
        return isEstimated && deadline != nil ? Letters.openTint : Letters.tint(days: days, urgency: urgency)
    }
    private var title: String {
        if missingQuote { return T("deadline.notFound.title") }
        if deadline == nil { return T("deadline.none.title") }
        let base = isEstimated ? T("deadline.title.estimated") : T("deadline.title")
        return kindLabel.map { "\(base) · \($0)" } ?? base
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Label(title, systemImage: missingQuote ? "questionmark.circle.fill" : (deadline == nil ? "checkmark.circle.fill" : "calendar.badge.clock"))
                    .font(theme.font(.caption, weight: .bold))
                    .textCase(.uppercase)
                    .foregroundStyle(tint)
                Spacer()
                if let onEdit {
                    Button(T("deadline.edit"), action: onEdit)
                        .font(theme.font(.footnote, weight: .semibold))
                        .tint(theme.accent)
                }
            }
            if missingQuote {
                Text(T("deadline.notFound.body"))
                    .font(theme.font(.headline, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            } else if let deadline, let days {
                // Frist wie ein Aktenstempel: eigene Schrift, umrandet; offen gestrichelt und grau.
                VStack(alignment: .leading, spacing: 2) {
                    if isEstimated {
                        Text(T("deadline.probably")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(deadline.formatted(.dateTime.day().month(.wide)))
                            .font(.system(size: 32, weight: .bold, design: .serif))
                            .foregroundStyle(isEstimated ? Color.secondary : Color.primary)
                        Text(Letters.countdownText(days))
                            .font(theme.font(.subheadline, weight: .bold))
                            .foregroundStyle(tint)
                    }
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(tint.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: isEstimated ? [5, 4] : []))
                )
            } else {
                Text(T("deadline.none.body"))
                    .font(theme.font(.headline, weight: .semibold))
            }
            if !description.isEmpty && !missingQuote {
                Text(description)
                    .font(theme.font(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !quote.isEmpty {
                Text("„\(quote)“")
                    .font(.system(.footnote, design: .serif).italic())
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !calculation.isEmpty && deadline != nil {
                Label(calculation, systemImage: "function")
                    .font(theme.font(.footnote, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isEstimated && deadline != nil {
                Label(T("deadline.estimated"), systemImage: "info.circle")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if deadline != nil {
                Text(T("deadline.rule", DeadlineRules.asOf))
                    .font(theme.font(.caption2))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Der nächste Schritt gleich unter der Frist.
            if deadline != nil, onCalendar != nil || onReply != nil {
                HStack(spacing: 10) {
                    if let onCalendar {
                        Button(action: onCalendar) {
                            Label(T("deadline.calendar"), systemImage: "calendar.badge.plus").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                    if let onReply {
                        Button(action: onReply) {
                            Label(T("deadline.reply"), systemImage: "square.and.pencil").frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .font(theme.font(.footnote, weight: .semibold))
                .tint(theme.accent)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.08), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .overlay(alignment: .leading) {
            UnevenRoundedRectangle(topLeadingRadius: theme.cornerRadius, bottomLeadingRadius: theme.cornerRadius)
                .fill(tint)
                .frame(width: 5)
        }
        .accessibilityElement(children: .contain)
    }
}

/// Der eine Satz ganz oben: was zu tun ist und bis wann.
struct OneSentenceCard: View {
    @Environment(\.theme) private var theme
    let sentence: String

    var body: some View {
        if !sentence.isEmpty {
            Text(sentence)
                .font(theme.heading(.title3))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
        }
    }
}

/// "In einfachen Worten": Zusammenfassung und das Wichtigste.
struct PlainWordsCard: View {
    @Environment(\.theme) private var theme
    @AppStorage("briefklar.detailed") private var detailed = true
    @State private var reader = ReadAloud()
    let analysis: LetterAnalysis
    /// Im Ergebnis steht der Satz schon ganz oben.
    var showsSentence = true

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(T("result.plain"), systemImage: "text.bubble.fill")
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(theme.accent)
                    Spacer()
                    Button {
                        reader.toggle(spokenText)
                    } label: {
                        Image(systemName: reader.isSpeaking ? "stop.circle.fill" : "speaker.wave.2.fill")
                    }
                    .tint(theme.accent)
                    .accessibilityLabel(reader.isSpeaking ? T("read.stop") : T("read.start"))
                }
                if showsSentence && !analysis.inOneSentence.isEmpty {
                    Text(analysis.inOneSentence)
                        .font(theme.font(.headline, weight: .bold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Picker(T("result.depth"), selection: $detailed) {
                    Text(T("result.short")).tag(false)
                    Text(T("result.detailed")).tag(true)
                }
                .pickerStyle(.segmented)
                Text(analysis.summary)
                    .font(theme.font(.body))
                    .fixedSize(horizontal: false, vertical: true)
                if !analysis.ifIgnored.isEmpty {
                    Label(T("result.ifIgnored", analysis.ifIgnored), systemImage: "exclamationmark.circle")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if detailed && !analysis.keyPoints.isEmpty {
                    Divider()
                    ForEach(Array(analysis.keyPoints.enumerated()), id: \.offset) { index, point in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(index + 1)")
                                .font(theme.font(.caption, weight: .bold))
                                .foregroundStyle(theme.onAccent)
                                .frame(width: 22, height: 22)
                                .background(theme.accent, in: Circle())
                            Text(point)
                                .font(theme.font(.subheadline))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    private var spokenText: String {
        ([analysis.inOneSentence, analysis.summary, analysis.ifIgnored] + (detailed ? analysis.keyPoints : []))
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

/// Beträge und Nummern, die man zum Antworten oder Zahlen braucht. Antippen kopiert.
struct FactsCard: View {
    @Environment(\.theme) private var theme
    let amounts: [LetterAnalysis.Amount]
    let references: [LetterAnalysis.Reference]
    @State private var copied: String?
    /// Unsicher gelesene Werte, die der Nutzer am Brief bestätigt hat (nur für diese Ansicht).
    @State private var checked: Set<String> = []

    private func isOpen(_ key: String, uncertain: Bool) -> Bool { uncertain && !checked.contains(key) }

    var body: some View {
        if !amounts.isEmpty || !references.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Label(T("result.facts"), systemImage: "number")
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(theme.accent)
                    ForEach(amounts, id: \.self) { amount in
                        let key = "a:\(amount.label)"
                        VStack(alignment: .trailing, spacing: 4) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(amount.label).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                Spacer(minLength: 8)
                                Text(Letters.money(amount)).font(theme.font(.headline, weight: .bold)).monospacedDigit()
                                    .foregroundStyle(isOpen(key, uncertain: amount.isUncertain) ? Color.secondary : Color.primary)
                            }
                            if isOpen(key, uncertain: amount.isUncertain) { checkRow(key) }
                        }
                        .accessibilityElement(children: .combine)
                    }
                    if !amounts.isEmpty && !references.isEmpty { Divider() }
                    ForEach(references, id: \.self) { reference in
                        let key = "r:\(reference.label)"
                        if isOpen(key, uncertain: reference.isUncertain) {
                            // Unsicher gelesen: nicht zum Kopieren anbieten, erst am Brief prüfen.
                            VStack(alignment: .trailing, spacing: 4) {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(reference.label).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                    Spacer(minLength: 8)
                                    Text(reference.value)
                                        .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.trailing)
                                }
                                checkRow(key)
                            }
                        } else {
                            Button {
                                UIPasteboard.general.string = reference.value
                                Haptics.tap()
                                copied = reference.value
                            } label: {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(reference.label).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                    Spacer(minLength: 8)
                                    Text(reference.value)
                                        .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                                        .foregroundStyle(.primary)
                                        .multilineTextAlignment(.trailing)
                                    Image(systemName: copied == reference.value ? "checkmark" : "doc.on.doc")
                                        .font(.caption)
                                        .foregroundStyle(theme.accent)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint(T("result.copyHint"))
                        }
                    }
                }
            }
        }
    }

    /// „Bitte am Brief prüfen“ mit „Stimmt“ zum Bestätigen.
    private func checkRow(_ key: String) -> some View {
        HStack(spacing: 8) {
            Label(T("facts.check"), systemImage: "exclamationmark.triangle.fill")
                .font(theme.font(.caption, weight: .semibold))
                .foregroundStyle(.orange)
            Button(T("facts.check.ok")) {
                Haptics.tick()
                checked.insert(key)
            }
            .font(theme.font(.caption, weight: .bold))
            .buttonStyle(.bordered)
            .tint(theme.accent)
        }
    }
}

/// Antwort: Entwurf der KI zum Lesen, dazu „Als Brief schreiben“ mit festen Bausteinen und PDF.
struct ReplyCard: View {
    @Environment(\.theme) private var theme
    let analysis: LetterAnalysis
    var onUsed: (() -> Void)?
    @State private var expanded = false
    @State private var showWriter = false

    private var reply: LetterAnalysis.Reply { analysis.reply }

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(T("reply.title"), systemImage: "square.and.pencil")
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(theme.accent)
                    Spacer()
                    if reply.needed { Text(T("reply.draft")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary) }
                }
                if reply.needed && !reply.body.isEmpty {
                    if !reply.subject.isEmpty {
                        Text(reply.subject).font(theme.font(.subheadline, weight: .semibold))
                    }
                    Text(reply.body)
                        .font(.system(.callout, design: .serif))
                        .lineLimit(expanded ? nil : 6)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.secondary.opacity(0.07), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    Button(expanded ? T("reply.less") : T("reply.more")) {
                        withAnimation { expanded.toggle() }
                    }
                    .font(theme.font(.footnote, weight: .semibold))
                    .tint(theme.accent)
                } else {
                    Text(T("reply.notNeeded")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button {
                    showWriter = true
                } label: {
                    Label(T("reply.write"), systemImage: "doc.richtext")
                }
                .buttonStyle(.secondary)
            }
        }
        .sheet(isPresented: $showWriter) {
            ReplyWriterView(analysis: analysis, onUsed: onUsed)
        }
    }
}

/// Schwierige Wörter aus dem Brief.
struct TermsCard: View {
    @Environment(\.theme) private var theme
    let terms: [LetterAnalysis.Term]

    var body: some View {
        if !terms.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Label(T("result.terms"), systemImage: "character.book.closed.fill")
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(theme.accent)
                    ForEach(terms, id: \.self) { term in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(term.term).font(theme.font(.subheadline, weight: .semibold))
                            Text(term.meaning).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }
}

/// Hinweis auf Beratung, wenn die Sache ernst ist. Immer mit dem Satz "keine Rechtsberatung".
struct HelpCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    let help: LetterAnalysis.HelpAdvice

    private var centers: [AdviceCenter] {
        AdviceCenters.list(topic: help.topic, level: help.level, country: Letters.country)
    }

    var body: some View {
        if help.level != "none" {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Label(help.level == "lawyer" ? T("help.card.lawyer") : T("help.card.advice"),
                          systemImage: help.level == "lawyer" ? "scalemass.fill" : "person.2.wave.2.fill")
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(help.level == "lawyer" ? Color.red : theme.accent)
                    if !help.reason.isEmpty {
                        Text(help.reason).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(centers) { center in
                        AdviceRow(center: center)
                    }
                    Text(T("help.asof", AdviceCenters.asOf)).font(theme.font(.caption2)).foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct AdviceRow: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    let center: AdviceCenter

    var body: some View {
        Button {
            if let url = center.url { openURL(url) }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(center.name).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.primary)
                    Text(center.detail).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                if center.url != nil {
                    Image(systemName: "arrow.up.right.square").foregroundStyle(theme.accent)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(center.url == nil)
    }
}

/// Fester Hinweis unter jeder Erklärung.
struct LegalNote: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Label(T("legal.note"), systemImage: "info.circle")
            .font(theme.font(.caption))
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Kleines Vorschaubild einer Seite.
struct PageThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var width: CGFloat = 44

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Image(systemName: "doc.text").font(.title3).foregroundStyle(.secondary)
            }
        }
        .frame(width: width, height: width * 1.35)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Color.secondary.opacity(0.2)))
    }
}

/// Zeile eines Briefs in Listen: Absender, Betreff, Frist.
struct LetterRow: View {
    @Environment(\.theme) private var theme
    let item: LetterCase

    private var days: Int? { item.deadline.map { Letters.daysLeft(until: $0) } }

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 12) {
                SenderIcon(kind: item.senderKind, size: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.title).font(theme.font(.headline, weight: .semibold)).lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(item.sender).font(theme.font(.footnote)).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 3) {
                    if item.isClosed {
                        Label(T("letters.closed"), systemImage: "checkmark.circle.fill")
                            .font(theme.font(.caption, weight: .semibold))
                            .foregroundStyle(.green)
                    } else if let days {
                        Text(Letters.countdownText(days))
                            .font(theme.font(.caption, weight: .bold))
                            .foregroundStyle(item.deadlineIsOpen ? Letters.openTint : Letters.tint(days: days, urgency: item.urgency))
                        if let text = Letters.deadlineText(item) {
                            Text(text).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    } else {
                        Text(T("deadline.none.short")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    if !item.isClosed, !item.steps.isEmpty {
                        Text(Letters.stepsLeftText(item))
                            .font(theme.font(.caption2)).foregroundStyle(.secondary).monospacedDigit()
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Warnzeichen für einen gefälschten Brief. Sagt nie "gefälscht", nur was auffällt und wie man es prüft.
struct ScamCard: View {
    @Environment(\.theme) private var theme
    let signs: [String]

    var body: some View {
        if !signs.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 10) {
                    Label(T("scam.title"), systemImage: "exclamationmark.shield.fill")
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(.orange)
                    ForEach(signs, id: \.self) { sign in
                        Label(sign, systemImage: "exclamationmark.triangle")
                            .font(theme.font(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(T("scam.advice")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
        }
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
            synthesizer.stopSpeaking(at: .immediate)
            isSpeaking = false
            return
        }
        let utterance = AVSpeechUtterance(string: text)
        if let language = NLLanguageRecognizer.dominantLanguage(for: text)?.rawValue {
            utterance.voice = AVSpeechSynthesisVoice(language: language)
        }
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        isSpeaking = false
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        isSpeaking = false
    }
}
