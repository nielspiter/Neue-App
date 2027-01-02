import SwiftUI

// Kleine Bausteine: Farben des Urteils, Schritte an der Schnur, Nummern, Hinweis-Fläche, Listenzeilen.
// Alle Maße und Farben aus `Look` (Style.swift).

extension ScamVerdict {
    /// Farbe des Urteils. Die Bedeutung steht immer auch als Wort da.
    var color: Color {
        switch self {
        case .caution: return Look.caution
        case .likelyHarmless: return Look.harmless
        case .unclear, .none: return Look.unclear
        }
    }

    /// Schnur an den Schritten: dieselbe Bedeutung wie das Urteil, nie Grün.
    var cordTone: CordTone {
        switch self {
        case .caution: return .red
        case .likelyHarmless: return .gray
        case .unclear, .none: return .amber
        }
    }

    /// Ohne Fund hängt nichts an der Schnur: Schritte ohne Schnur und mit hohlen Kreisen, damit es nie wie „Vorsicht“ aussieht.
    var hasCord: Bool { self != .likelyHarmless }
}

extension View {
    /// Markiert das Stück, das gerade vorgelesen wird.
    func spokenMark(_ isOn: Bool) -> some View {
        background {
            if isOn {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Look.highlight)
                    .padding(.horizontal, -6)
                    .padding(.vertical, -3)
            }
        }
    }
}

/// Nummer im Kreis: weiß mit grünem Rand, gefüllt beim Schritt, der gerade vorgelesen wird.
struct NumberCircle: View {
    let number: Int
    let isActive: Bool
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 27

    init(_ number: Int, isActive: Bool = false) {
        self.number = number
        self.isActive = isActive
    }

    var body: some View {
        // Nie breiter als die Spalte der Schnur.
        let side = min(size, CordColumn.center * 2)
        Text(verbatim: String(number))
            .font(.system(size: side * 0.56, weight: .semibold))
            .foregroundStyle(isActive ? Look.onAccent : Look.accentText)
            .frame(width: side, height: side)
            .background(isActive ? Look.accent : Look.paper, in: Circle())
            .overlay(Circle().strokeBorder(Look.accent, lineWidth: 2.5))
            .accessibilityHidden(true)
    }
}

/// Schritte an der geraden Schnur: Jeder Schritt sitzt an seiner Nummer. `current` markiert die Zeile, die gerade vorgelesen wird („step.2“).
struct CordSteps: View {
    let items: [String]
    let prefix: String
    let current: String?

    init(_ items: [String], prefix: String = "", current: String? = nil) {
        self.items = items
        self.prefix = prefix
        self.current = current
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                row(index, item)
            }
        }
        .coordinateSpace(.named(CordColumn.space))
    }

    private func row(_ index: Int, _ item: String) -> some View {
        let isActive = current == "\(prefix).\(index)"
        let isFirst = index == 0
        let isLast = index == items.count - 1
        return HStack(alignment: .top, spacing: 12) {
            NumberCircle(index + 1, isActive: isActive).frame(width: CordColumn.center * 2)
            Text(item)
                .font(Look.lead)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 2)
        }
        .padding(.vertical, 9)
        .padding(.top, isFirst ? 9 : 0)
        .padding(.bottom, isLast ? 9 : 0)
        .background(alignment: .leading) { CordColumn(startsHere: isFirst, endsHere: isLast) }
        .background {
            if isActive {
                RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Look.highlight).padding(.horizontal, -10)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(index + 1). \(item)")
    }
}

/// Nummerierte Liste ohne Schnur. `start`: erste Nummer.
struct NumberedList: View {
    let items: [String]
    let start: Int
    let prefix: String
    let current: String?

    init(_ items: [String], start: Int = 1, prefix: String = "", current: String? = nil) {
        self.items = items
        self.start = start
        self.prefix = prefix
        self.current = current
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                let number = index + start
                HStack(alignment: .top, spacing: 12) {
                    NumberCircle(number)
                    Text(item)
                        .font(Look.lead)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .spokenMark(current == "\(prefix).\(number - 1)")
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(number). \(item)")
            }
        }
    }
}

/// Ruhige Hinweis-Fläche.
struct HintBox<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Look.card, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
    }
}

/// Listenzeile zum Antippen: Symbol, Wort, Pfeil; feine Linie darunter.
struct ActionRow: View {
    let symbol: String
    let title: String
    var showsLine = true
    var arrow = "chevron.right"
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Bei sehr großer Schrift gehört die Breite dem Wort.
                if !typeSize.isAccessibilitySize {
                    Image(systemName: symbol)
                        .font(Look.body)
                        .foregroundStyle(isEnabled ? Look.ink : Look.mute)
                        .frame(minWidth: 32)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(Look.body)
                    .foregroundStyle(isEnabled ? Look.ink : Look.mute)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: arrow)
                    .smallText()
                    .foregroundStyle(Look.mute)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 58)
            .overlay(alignment: .bottom) {
                if showsLine { Rectangle().fill(Look.rule).frame(height: Look.hairline) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Knopf, der eine Nummer wählt. Kann das Gerät nicht telefonieren, bleibt die Nummer sichtbar und ein Hinweis erscheint.
struct CallButton: View {
    let title: String
    let url: URL?
    var kind: WordButtonStyle.Kind = .filled
    let showsPhone: Bool
    var minHeight: CGFloat?
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var failed = false

    init(title: String, url: URL?, kind: WordButtonStyle.Kind = .filled, showsPhone: Bool = false, minHeight: CGFloat? = nil) {
        self.title = title
        self.url = url
        self.kind = kind
        self.showsPhone = showsPhone
        self.minHeight = minHeight
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                guard let url else { failed = true; return }
                openURL(url) { accepted in failed = !accepted }
            } label: {
                HStack(spacing: 10) {
                    if showsPhone, !typeSize.isAccessibilitySize { Image(systemName: "phone").accessibilityHidden(true) }
                    Text(title)
                }
            }
            .buttonStyle(WordButtonStyle(kind: kind, minHeight: minHeight))
            if failed {
                Text(T("call.failed"))
                    .smallText()
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Seelische Krise: ruhige Worte, Krisentelefon des Landes, Notruf und die Vertrauensperson. Funktioniert ohne KI und ohne Internet.
struct CrisisBox: View {
    @AppStorage(Prefs.trustedName) private var trustedName = ""
    @AppStorage(Prefs.trustedPhone) private var trustedPhone = ""
    @Environment(\.openURL) private var openURL

    var body: some View {
        let person = TrustedPerson(name: trustedName, phone: trustedPhone)
        VStack(alignment: .leading, spacing: 12) {
            Text(T("crisis.title"))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("crisis.text"))
                .font(Look.lead)
                .foregroundStyle(Look.ink)
            if let line = CrisisLine.current {
                CallButton(title: T("crisis.call", line.display), url: line.dialURL)
                Text(line.text)
                    .font(Look.body)
                    .foregroundStyle(Look.mute)
            } else {
                Button(T("crisis.directory")) { openURL(CrisisLine.directory) }
                    .buttonStyle(.word)
            }
            if let call = person.callURL {
                CallButton(title: T("scam.callTrusted", person.displayName), url: call, kind: .outlined)
            }
            Text(T("crisis.danger"))
                .font(Look.body)
                .foregroundStyle(Look.ink)
            EmergencyCall(kind: .outlined)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Look.highlight, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
    }
}

/// Lebensgefahr: der Notruf des Landes als großer Knopf. Ohne belegte Nummer der „örtliche Notruf“. Funktioniert ohne KI und Internet.
struct EmergencyBox: View {
    var isReading = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("emergency.title"))
                .font(Look.sectionTitle)
                .foregroundStyle(Look.caution)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            EmergencyCall(kind: .danger)
        }
        .boxed(color: Look.caution)
        .spokenMark(isReading)
    }
}

/// Der feste Rat des Betrugs-Checks: bei jedem Ergebnis und bei jeder Meldung ohne Ergebnis derselbe Satz. Nach einer gewöhnlichen
/// Frage ohne Antwort steht davor, wann er gilt: Die App erkennt nicht jede Betrugsfrage.
struct FixedAdvice: View {
    var after: AskMode = .scam

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if after == .question {
                Text(T("ask.fraudHint"))
                    .font(Look.body)
                    .foregroundStyle(Look.ink)
            }
            Text(T("scam.fixed"))
                .font((after == .question ? Look.body : Look.lead).weight(.semibold))
                .foregroundStyle(Look.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Der feste Rat auf dem Ergebnis, Satz für Satz mit Nummer. Die Schnur kommt aus der Karte mit der Nachricht und endet im Knopf darunter.
/// Ohne Fund gibt es keine Schnur. Bei sehr großer Schrift gehört die Breite dem Wort: Dort steht die Nummer im Text, ohne Schnur.
struct FixedSteps: View {
    let verdict: ScamVerdict
    let isReading: Bool
    /// Steht keine Karte darüber, beginnt die Schnur mit einem umwickelten Ende.
    var startsHere = false
    /// Neue Gestaltung (`LookVariant.bold`): Die Schritte stehen ohne Schnur, mit Kreisen am linken Rand.
    var showsCord = true
    var gap: CGFloat = 10
    /// Neue Gestaltung: der Rat zu diesem Urteil (`ScamWords.advice`); sonst überall `scam.fixed`.
    var advice: String?
    /// Neue Gestaltung: Breite der Liste. Dann bricht kein Schritt mitten im Wort um („antip-pen“).
    var width: CGFloat?
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var circle: CGFloat = 26
    /// Kreis ohne Schnur: so hoch wie eine Zeile der Werkseinstellung.
    nonisolated static let plainSide: CGFloat = 28
    /// So weit läuft die Schnur hinter Karte und Knopf, damit an den runden Ecken keine Lücke bleibt.
    private static let overlap: CGFloat = 8

    /// Derselbe Wortlaut wie `scam.fixed`, in einzelnen Sätzen.
    nonisolated static var items: [String] { PlainText.sentencesWithMarks(T("scam.fixed")) }

    private var shownItems: [String] { advice.map(PlainText.sentencesWithMarks) ?? Self.items }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: isLarge ? 14 : gap) {
            ForEach(Array(shownItems.enumerated()), id: \.offset) { index, item in
                row(index + 1, item)
            }
        }
        .padding(.vertical, showsCord ? 14 : 0)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .leading) {
            if !isLarge, showsCord, verdict.hasCord {
                CordColumn(tone: verdict.cordTone, startsHere: startsHere)
                    .padding(.top, startsHere ? -4 : -Self.overlap)
                    .padding(.bottom, -Self.overlap)
            }
        }
        .coordinateSpace(.named(CordColumn.space))
    }

    private func row(_ number: Int, _ item: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            if !isLarge { badge(number).frame(width: showsCord ? CordColumn.center * 2 : Self.plainSide) }
            Text(verbatim: isLarge ? "\(number). \(item)" : wrapped(item))
                .font(Look.lead.weight(.semibold))
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
                .spokenMark(isReading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(number). \(item)")
    }

    private func wrapped(_ item: String) -> String {
        guard let width else { return item }
        return TextFit.wholeWords(item, style: .body, weight: .semibold, width: width - Self.plainSide - 12, typeSize: typeSize)
    }

    private func badge(_ number: Int) -> some View {
        let side: CGFloat = min(circle, showsCord ? CordColumn.center * 2 - 6 : Self.plainSide)
        return Text(verbatim: String(number))
            .font(.system(size: side * 0.58, weight: .semibold))
            .foregroundStyle(verdict.hasCord ? Look.paper : verdict.color)
            .frame(width: side, height: side)
            .background(verdict.hasCord ? verdict.color : Look.paper, in: Circle())
            .overlay { if !verdict.hasCord { Circle().strokeBorder(verdict.color, lineWidth: 2) } }
            // Schmaler Ring in Grundfarbe: Die Zahl löst sich von der Schnur.
            .background { Circle().fill(Look.paper).padding(-3) }
    }
}

private extension View {
    /// Das Gerät kann nicht telefonieren: Überschrift ist der getippte Text mit der Nummer, darunter, was jetzt hilft.
    func callFailedAlert(_ title: Binding<String?>) -> some View {
        alert(title.wrappedValue ?? "", isPresented: Binding(get: { title.wrappedValue != nil }, set: { if !$0 { title.wrappedValue = nil } })) {
            Button(coreText("common.ok"), role: .cancel) {}
        } message: {
            Text(T("call.failed"))
        }
    }
}

/// „In Not? 112 anrufen“ als kurzer roter Verweis neben „Vorlesen“. Ohne belegte Nummer der Satz „örtlicher Notruf“.
struct EmergencyLink: View {
    var minHeight: CGFloat = 48
    /// Neue Gestaltung: eigene leise Zeile über die ganze Breite unter den beiden Knöpfen, weit weg von „Vorlesen“.
    var isRow = false
    @Environment(\.openURL) private var openURL
    @State private var failedCall: String?

    var body: some View {
        if let number = EmergencyNumber.current {
            Button {
                let title = T("need.call", number)
                guard let url = EmergencyNumber.dialURL(number) else { failedCall = title; return }
                openURL(url) { accepted in if !accepted { failedCall = title } }
            } label: {
                words(T("need.call", number))
                    .font(isRow ? Look.quietLink : Look.linkFont)
                    .foregroundStyle(Look.alarmInk)
                    .frame(maxWidth: isRow ? .infinity : nil, minHeight: minHeight)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .callFailedAlert($failedCall)
        } else {
            NeedLine(part: .emergency)
        }
    }

    /// Mit Hörer, wenn alles in eine Zeile passt; lange Sätze (Polnisch auf dem iPhone SE) ohne ihn, notfalls auf zwei Zeilen.
    @ViewBuilder
    private func words(_ title: String) -> some View {
        if isRow {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    Image(systemName: "phone").accessibilityHidden(true)
                    Text(title)
                }
                .fixedSize()
                Text(title).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
        } else {
            Text(title).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// „In Not? 112 anrufen“ und das Krisentelefon des Landes: überall, wo jemand wartet, zustimmen soll oder eine Antwort liest, in der
/// weder App noch KI etwas gemerkt haben. Ruhige Zeilen; `isStrong` macht den Notruf zum Knopf (Meldungen, Bezahlseite).
struct NeedLine: View {
    enum Part { case both, emergency, crisis }

    var isStrong = false
    /// Nur eine der beiden Zeilen, wo beide auf dem kleinen iPhone nicht zusammenstehen können.
    var part = Part.both
    @Environment(\.openURL) private var openURL
    @State private var failedCall: String?

    var body: some View {
        VStack(alignment: .leading, spacing: isStrong ? 6 : 0) {
            if part != .crisis { emergency }
            if part != .emergency { crisis }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .callFailedAlert($failedCall)
    }

    @ViewBuilder
    private var emergency: some View {
        if let number = EmergencyNumber.current {
            if isStrong {
                CallButton(title: T("need.call", number), url: EmergencyNumber.dialURL(number), kind: .outlined, showsPhone: true)
            } else {
                link(T("need.call", number), url: EmergencyNumber.dialURL(number))
            }
        } else {
            Text(T("need.local"))
                .font(Look.bodyStrong)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var crisis: some View {
        if let line = CrisisLine.current {
            link(line.needText, url: line.dialURL)
        } else {
            link(T("crisis.directory"), url: CrisisLine.directory)
        }
    }

    private func link(_ title: String, url: URL?) -> some View {
        Button {
            guard let url else { failedCall = title; return }
            // Nur beim Telefonieren: Die Liste der Krisentelefone ist eine Seite im Internet.
            openURL(url) { accepted in if !accepted, url.scheme == "tel" { failedCall = title } }
        } label: {
            Text(title)
                .font(Look.bodyStrong)
                .foregroundStyle(Look.accentText)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Meldung der letzten Frage. Kam keine Antwort, stehen der feste Rat und die Notruf-Zeilen dabei.
struct NoAnswerNotice: View {
    /// Auf einem Ergebnis steht der feste Rat schon.
    var showsAdvice = true
    @Environment(Asker.self) private var asker

    var body: some View {
        if let message = asker.errorMessage ?? ScreenshotSupport.noAnswer.flatMap({ _ in ScreenshotSupport.offlineMessage }) {
            VStack(alignment: .leading, spacing: 12) {
                NoticeLine(text: message)
                if showsAdvice, let mode = asker.unanswered ?? ScreenshotSupport.noAnswer { FixedAdvice(after: mode) }
                if asker.showsNeedLine || ScreenshotSupport.noAnswer != nil { NeedLine(isStrong: true) }
            }
        }
    }
}

/// Knopf mit der Notrufnummer, sonst der Satz „örtlicher Notruf“ ohne Knopf.
struct EmergencyCall: View {
    let kind: WordButtonStyle.Kind

    var body: some View {
        if let number = EmergencyNumber.current {
            CallButton(title: T("emergency.call", number), url: EmergencyNumber.dialURL(number), kind: kind)
        } else {
            Text(T("emergency.local"))
                .font(Look.bodyStrong)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Notruf und Krisentelefon zu dem, was gerade im Schreibfeld steht oder gefragt wurde.
struct AlertBoxes: View {
    let text: String
    let mode: AskMode
    let onAnyway: () -> Void
    @Environment(Asker.self) private var asker

    var body: some View {
        let alerts = Asker.alerts(in: text, mode: mode)
        let emergency = alerts.emergency || asker.showsEmergencyHelp || ScreenshotSupport.showsEmergency
        let crisis = alerts.crisis || asker.showsCrisisHelp || ScreenshotSupport.showsCrisis
        if emergency || crisis {
            VStack(alignment: .leading, spacing: 12) {
                if emergency { EmergencyBox() }
                if crisis { CrisisBox() }
                if asker.waitsForWish {
                    Button(T("ask.anyway"), action: onAnyway).buttonStyle(.wordOutlined)
                }
            }
        }
    }
}

/// Zwei gleich breite Knöpfe nebeneinander; reicht der Platz nicht (große Schrift), untereinander.
struct ButtonPair<First: View, Second: View>: View {
    let first: First
    let second: Second

    init(@ViewBuilder first: () -> First, @ViewBuilder second: () -> Second) {
        self.first = first()
        self.second = second()
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                first
                second
            }
            VStack(spacing: Look.tight) {
                first
                second
            }
        }
    }
}

/// Zwei Wort-Schalter als ruhige Umschalt-Leiste („Alle | Prüfungen“). `selected`: 0 links, 1 rechts.
struct SegmentPair: View {
    let left: String
    let right: String
    let selected: Int
    let onLeft: () -> Void
    let onRight: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            segment(left, isOn: selected == 0, action: onLeft)
            segment(right, isOn: selected == 1, action: onRight)
        }
        .padding(4)
        .background(Look.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func segment(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Look.quietButton)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isOn ? Look.accentText : Look.ink)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(isOn ? Look.highlight : Color.clear, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
