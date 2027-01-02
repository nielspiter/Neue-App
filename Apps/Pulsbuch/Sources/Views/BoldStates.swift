import SwiftUI
import PhotoCore

// Zwei besondere Zustände der neuen Gestaltung (`LookVariant.bold`): „Heute“ nach einem sehr hohen Wert und das Ziel aus der Praxis.

/// Reine Rechnung zur Seite nach einem sehr hohen Wert.
enum VeryHighSteps {
    /// „nach etwa 30 Minuten“ aus dem Hinweis.
    static let pause: TimeInterval = 30 * 60

    /// Wie viel der Wartezeit vorbei ist (0 bis 1). `nil`: Die Uhrzeit sagt nichts mehr, weil schon noch einmal gemessen wurde oder der
    /// Wert von einem anderen Tag ist.
    static func share(_ reading: ReadingValue, all: [ReadingValue], now: Date, calendar: Calendar = TextLanguage.calendar) -> Double? {
        let passed = now.timeIntervalSince(reading.instant)
        guard passed >= 0, passed < pause || calendar.isDate(reading.date, inSameDayAs: now) else { return nil }
        let isRepeated = all.contains { $0.instant.timeIntervalSince(reading.instant) >= Insights.repeatAfter }
        return isRepeated ? nil : min(passed / pause, 1)
    }

    /// Welche der zwei Zahlen betroffen ist: selbst sehr hoch oder nicht im eigenen Ziel.
    static func check(_ reading: ReadingValue, target: TargetRange?) -> TargetCheck {
        let own = target?.check(systolic: reading.systolic, diastolic: reading.diastolic) ?? TargetCheck()
        let isUpper = own.isUpperOver || Insights.isVeryHigh(systolic: reading.systolic, diastolic: 0)
        let isLower = own.isLowerOver || Insights.isVeryHigh(systolic: 0, diastolic: reading.diastolic)
        return TargetCheck(isUpperOver: isUpper, isLowerOver: isLower)
    }
}

/// „Heute“, solange der Hinweis zu einem sehr hohen Wert offen ist: die Messung, der Notruf, dann drei Schritte.
/// Derselbe Inhalt wie `VeryHighNotice`, nur gegliedert. „Wert eintragen“ steht immer fest unten.
/// Größte Schrift: Der Notruf steht vor der Zahl, damit er ohne Rollen beginnt.
struct BoldVeryHighPage: View {
    let reading: ReadingValue
    /// Alle Messungen der Person.
    let all: [ReadingValue]
    let target: TargetRange?
    let now: Date
    let onAdd: () -> Void
    let onClose: () -> Void
    let onSettings: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private static let digits: CGFloat = 88
    private static let smallDigits: CGFloat = 50

    var body: some View {
        GeometryReader { geo in
            // Kleines iPhone oder größte Schrift: „Sehr hoher Wert“ steht statt „Heute“ im Kopf der Seite.
            let isCompact = isLarge || geo.size.height < 640
            let width = max(geo.size.width - 2 * Praxis.gutter, 1)
            VStack(spacing: 0) {
                PageHead(title: T(isCompact ? "veryhigh.title" : "tab.today"), size: isCompact ? 24 : 32) {
                    RoundButton(symbol: "gearshape", label: T("settings.open"), action: onSettings)
                        .accessibilityIdentifier("settings.open")
                }
                .overlay(alignment: .bottom) { if isLarge { edge } }
                if isLarge {
                    ScrollView { page(isCompact: true, showsTitle: false, closes: false, width: width) }.overlay(alignment: .bottom) { edge }
                } else {
                    ViewThatFits(in: .vertical) {
                        page(isCompact: isCompact, showsTitle: !isCompact, closes: !isCompact, width: width).frame(maxHeight: .infinity, alignment: .top)
                        // Passt es so nicht, rückt erst alles enger zusammen.
                        page(isCompact: true, showsTitle: !isCompact, closes: !isCompact, width: width).frame(maxHeight: .infinity, alignment: .top)
                        // Nur wo die Seite rollt, trennt eine Linie sie von den festen Knöpfen.
                        ScrollView { page(isCompact: true, showsTitle: !isCompact, closes: !isCompact, width: width) }.overlay(alignment: .bottom) { edge }
                    }
                }
                foot(closes: !isCompact)
            }
        }
        .background(Praxis.paper)
    }

    private var edge: some View { Rectangle().fill(Praxis.line).frame(height: 1).accessibilityHidden(true) }

    /// Auf dem kleinen iPhone steht „Hinweis schließen“ unter Schritt 3, sonst verdeckt der Fuß „rufen Sie Ihre Arztpraxis an“.
    private func foot(closes: Bool) -> some View {
        VStack(spacing: 2) {
            Button(action: onAdd) { Text(T(isLarge ? "entry.add.short" : "entry.add")) }
                .buttonStyle(ActionButtonStyle(isPrimary: false, isShort: isLarge))
                .accessibilityLabel(T("entry.add"))
                .accessibilityIdentifier("today.add")
            if closes { closeButton }
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.top, 10)
        .padding(.bottom, closes ? 4 : 12)
    }

    private var closeButton: some View {
        Button(T("veryhigh.close"), action: onClose)
            .buttonStyle(QuietButtonStyle())
            .accessibilityIdentifier("veryhigh.close")
    }

    private func page(isCompact: Bool, showsTitle: Bool, closes: Bool, width: CGFloat) -> some View {
        let gap: CGFloat = isCompact ? 10 : 16
        return VStack(alignment: .leading, spacing: 0) {
            if isLarge {
                emergency.padding(.top, 12)
                figure(size: Self.smallDigits, width: width).padding(.top, 24)
            } else {
                if showsTitle {
                    Text(T("veryhigh.title")).font(Praxis.text(28, .semibold, relativeTo: .title2, max: 38))
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, isCompact ? 0 : 8)
                }
                figure(size: isCompact ? Self.smallDigits : Self.digits, width: width).padding(.top, showsTitle ? (isCompact ? 12 : 18) : 4)
                emergency.padding(.top, isCompact ? 14 : 20)
            }
            Text(T("veryhigh.pregnancy")).font(Praxis.text(17, .semibold))
                .padding(.top, isLarge ? 24 : gap)
                .padding(.bottom, isCompact ? 0 : 6)
            step(1, isCompact: isCompact)
            edge
            step(2, isCompact: isCompact)
            wait
            edge
            step(3, isCompact: isCompact)
            if !closes { closeButton.padding(.vertical, isLarge ? 12 : 2) }
        }
        .foregroundStyle(Praxis.ink)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Die Messung

    private var facts: [String] {
        let pulse = reading.hasPulse ? "mmHg, " + T("today.pulse", reading.pulse) : "mmHg"
        return [pulse, TodayView.when(reading.date, now: now)]
    }

    /// Größte Schrift: die Angaben unter der Zahl.
    private func figure(size: CGFloat, width: CGFloat) -> some View {
        let mean = Average(systolic: reading.systolic, diastolic: reading.diastolic)
        let shown = mean.shown(nil)
        let fitted = InkMetrics.fitting([shown.text], size: size, width: width * 0.66)
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .bottom, spacing: 12))
        return layout {
            InkNumber(shown, size: fitted, check: VeryHighSteps.check(reading, target: target))
            Text(facts.joined(separator: "\n")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Spoken.mean(mean, target: target, meta: facts.joined(separator: ", ")))
        .accessibilityIdentifier("today.value")
    }

    // MARK: Notruf

    private var emergency: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            // Größte Schrift: Der Text braucht die ganze Breite.
            if !isLarge { Image(systemName: "phone.fill").font(Praxis.text(17, .semibold)).accessibilityHidden(true) }
            VStack(alignment: .leading, spacing: 6) {
                Text(EmergencyCall.text()).font(Praxis.text(17, .semibold))
                if let place = EmergencyCall.place() { Text(place).font(Praxis.text(15, relativeTo: .footnote)) }
            }
        }
        .foregroundStyle(Praxis.paper)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Praxis.ink, in: RoundedRectangle(cornerRadius: Praxis.radius))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("veryhigh.emergency")
    }

    // MARK: Schritte

    private func step(_ number: Int, isCompact: Bool) -> some View {
        BoldStep(number: number, text: T("veryhigh.step.\(number)"), space: isCompact ? 9 : 13)
    }

    /// Von der Messung bis zur nächsten: Der Balken füllt sich mit der Zeit.
    @ViewBuilder
    private var wait: some View {
        if let share = VeryHighSteps.share(reading, all: all, now: now) {
            let start = T("veryhigh.measured", Self.time(reading.date))
            let end = T("veryhigh.from", Self.time(reading.date.addingTimeInterval(VeryHighSteps.pause)))
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
            VStack(alignment: .leading, spacing: 8) {
                WaitBar(share: share)
                layout {
                    Text(start)
                    if !isLarge { Spacer(minLength: 0) }
                    Text(end).fontWeight(.semibold)
                }
                .font(Praxis.text(15, relativeTo: .footnote))
            }
            .padding(.bottom, 12)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(start), \(end)")
            .accessibilityIdentifier("veryhigh.wait")
        }
    }

    private static func time(_ date: Date) -> String { date.shown(date: .omitted, time: .shortened) }
}

/// Verlauf, solange der Hinweis zu einem sehr hohen Wert offen ist: die Messung groß, die Anzeichen für den Notruf mit dem Knopf zum
/// Anrufen, dann Schritt für Schritt der Rest. Derselbe Inhalt wie `VeryHighNotice`, eine Fläche ohne Rahmen, nichts eingeklappt.
/// Größte Schrift: Der Notruf steht vor der Zahl.
struct BoldVeryHighCard: View {
    let reading: ReadingValue
    let target: TargetRange?
    let now: Date
    let onClose: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.openURL) private var openURL

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    /// iPhone SE: enger, damit die ganze Karte samt „Hinweis schließen“ in den ersten Blick passt.
    private var isSmall: Bool { UIScreen.main.bounds.height < 740 }
    private var when: String { TodayView.when(reading.date, now: now) }

    var body: some View {
        VStack(alignment: .leading, spacing: isSmall ? 10 : 14) {
            if isLarge {
                emergency
                figure
            } else {
                figure
                emergency
            }
            Rectangle().fill(Praxis.line).frame(height: 1).accessibilityHidden(true)
            steps
            closeButton
        }
        .foregroundStyle(Praxis.ink)
        .padding(.horizontal, 16)
        .padding(.vertical, isSmall ? 12 : 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Praxis.card, in: RoundedRectangle(cornerRadius: Praxis.radius))
    }

    /// „184/100“ groß, daneben „Sehr hoher Wert“ und wann.
    private var figure: some View {
        let value = Average(systolic: reading.systolic, diastolic: reading.diastolic)
        let shown = value.shown(nil)
        let size: CGFloat = InkMetrics.fitting([shown.text], size: 40, width: 150)
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14)) : AnyLayout(HStackLayout(alignment: .center, spacing: 14))
        return layout {
            InkNumber(shown, size: size, check: VeryHighSteps.check(reading, target: target))
            VStack(alignment: .leading, spacing: 1) {
                Text(T("veryhigh.title")).font(Praxis.text(17, .semibold))
                Text(when).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isHeader)
        .accessibilityLabel(T("veryhigh.title") + ". " + Spoken.mean(value, target: target, meta: when))
        .accessibilityIdentifier("veryhigh.value")
    }

    private var emergency: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Der kräftigste Satz der Karte; auf dem iPhone SE so groß wie bisher, damit sie ganz in den ersten Blick passt.
            line(EmergencyCall.text(), size: isSmall ? 17 : 19, .semibold).accessibilityIdentifier("veryhigh.emergency")
            if let number = EmergencyCall.number(region: Locale.current.region?.identifier), let url = EmergencyCall.url() {
                Button { openURL(url) } label: { callLabel(number) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("veryhigh.call")
            }
            if let place = EmergencyCall.place() {
                Text(place).font(Praxis.text(15, relativeTo: .footnote)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func callLabel(_ number: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: "phone.fill").font(Praxis.text(17, .semibold, max: 28)).accessibilityHidden(true)
            Text(T("veryhigh.call", number)).font(Praxis.text(18, .semibold, max: 30)).lineLimit(1).minimumScaleFactor(0.6)
        }
        .foregroundStyle(Praxis.paper)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(Praxis.ink, in: Capsule())
        .contentShape(Capsule())
    }

    /// Rangfolge nach dem Notruf: erst sitzen und neu messen als ein Absatz, darunter gleichrangig und kleiner Arztpraxis und Schwangerschaft.
    private var steps: some View {
        VStack(alignment: .leading, spacing: isSmall ? 8 : 12) {
            line(T("veryhigh.step.1") + " " + T("veryhigh.step.2"), size: 17, .medium)
            VStack(alignment: .leading, spacing: isSmall ? 5 : 8) {
                line(T("veryhigh.step.3"), size: 15, .regular)
                line(T("veryhigh.pregnancy"), size: 15, .regular)
            }
        }
    }

    private func line(_ text: String, size: CGFloat, _ weight: Praxis.Weight) -> some View {
        Text(text).font(Praxis.text(size, weight)).fixedSize(horizontal: false, vertical: true)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Text(T("veryhigh.close")).font(Praxis.text(17, .semibold, max: 30))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Praxis.soft, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("veryhigh.close")
    }
}

private struct WaitBar: View {
    let share: Double

    var body: some View {
        GeometryReader { geo in
            let filled = max(geo.size.width * CGFloat(share), 26)
            ZStack(alignment: .leading) {
                Capsule().fill(Praxis.line).frame(height: 14)
                Capsule().fill(Praxis.over).frame(width: min(filled, geo.size.width), height: 14)
                Capsule().fill(Praxis.ink).frame(width: 14, height: 24)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .frame(height: 24)
    }
}

/// „1  Bleiben Sie ruhig sitzen.“ Größte Schrift: die Ziffer über dem Satz, er braucht die ganze Breite.
struct BoldStep: View {
    let number: Int
    let text: String
    var space: CGFloat = 13
    var isStrong = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 0))
        layout {
            Text(verbatim: "\(number)").font(Praxis.text(20, .semibold, max: 34).monospacedDigit())
                .frame(minWidth: 34, alignment: .leading)
            Text(text).font(Praxis.text(17, isStrong ? .semibold : .regular))
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Praxis.ink)
        .padding(.vertical, space)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Neue Gestaltung: Das gewählte Ziel ist für die Praxis gedacht und lässt sich zu Hause nicht vergleichen. Beide Grenzen als Stufe
/// nebeneinander, dann, was die App damit macht.
struct BoldPracticePage: View {
    let target: TargetRange
    let onOther: () -> Void
    let onContinue: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var limit: TargetRange { TargetRange.homeLimit }

    /// Nur Ziele, die sich auch mit Bestätigung nicht vergleichen lassen. Bis 145/85 steht die Bestätigung direkt bei der Wahl.
    static func isNeeded(_ target: TargetRange?) -> Bool {
        guard let target else { return false }
        return target.isAboveHomeLimit && !target.canConfirm
    }

    var body: some View {
        FittingPage(sizes: [112, 96, 82]) { row in
            VStack(alignment: .leading, spacing: 0) {
                Text(T("goal.page.title", target.numbers)).font(Praxis.title(row > 90 ? 28 : 24)).kerning(-0.5)
                    .accessibilityAddTraits(.isHeader)
                Text(T("goal.home.raised")).font(Praxis.text(17)).padding(.top, 6)
                comparison(row: row).padding(.top, row > 90 ? 22 : 12)
                BoldStep(number: 1, text: T("goal.page.1", target.numbers), space: row > 90 ? 13 : 9)
                edge
                BoldStep(number: 2, text: T("goal.page.2"), space: row > 90 ? 13 : 9)
                edge
                BoldStep(number: 3, text: T("goal.page.3"), space: row > 90 ? 13 : 9, isStrong: true)
                if isLarge { otherButton }
            }
            .foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Praxis.gutter)
            .padding(.top, 8)
            .padding(.bottom, 4)
        } foot: {
            VStack(spacing: 2) {
                Button(action: onContinue) { Text(T("goal.page.continue")) }
                    .buttonStyle(ActionButtonStyle())
                    .accessibilityIdentifier("goal.page.continue")
                if !isLarge { otherButton }
            }
            .padding(.horizontal, Praxis.gutter)
            .padding(.top, 10)
            .padding(.bottom, isLarge ? 12 : 4)
        }
    }

    private var edge: some View { Rectangle().fill(Praxis.line).frame(height: 1).accessibilityHidden(true) }

    private var otherButton: some View {
        Button(T("goal.page.other"), action: onOther)
            .buttonStyle(QuietButtonStyle())
            .accessibilityIdentifier("goal.page.other")
    }

    private func comparison(row: CGFloat) -> some View {
        Group {
            if isLarge { stacked } else { stairs(row: row) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(T("goal.page.yours")): \(target.text). \(T("goal.page.home")): \(limit.numbers)")
        .accessibilityIdentifier("goal.page.compare")
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("goal.page.yours")).font(Praxis.text(17, .semibold))
            InkNumber(target.numbers, size: 56)
            Text(T("goal.page.home")).font(Praxis.text(17, .semibold)).padding(.top, 12)
            InkNumber(limit.numbers, size: 56)
        }
        .padding(.bottom, 12)
    }

    private func stairs(row: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom, spacing: 12) {
                Text(T("goal.page.yours")).frame(maxWidth: .infinity, alignment: .leading)
                Text(T("goal.page.home")).frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(Praxis.text(17, .semibold))
            VStack(spacing: 0) {
                GoalStep(own: target.systolicBelow, limit: limit.systolicBelow, name: T("value.top"), height: row)
                GoalStep(own: target.diastolicBelow, limit: limit.diastolicBelow, name: T("value.bottom"), height: row)
            }
        }
    }
}

/// Eine Stufe: links die eigene Grenze mit ihrer Zielfläche, rechts die Grenze für zu Hause. Die niedrigere liegt tiefer.
struct GoalStep: View {
    let own: Int
    let limit: Int
    let name: String
    let height: CGFloat

    /// Oberkanten links und rechts. Gleiche Werte liegen auf einer Linie.
    static func edges(own: Int, limit: Int, drop: CGFloat) -> (own: CGFloat, limit: CGFloat) {
        (own < limit ? drop : 0, limit < own ? drop : 0)
    }

    var body: some View {
        let edges = Self.edges(own: own, limit: limit, drop: (height * 0.22).rounded())
        let digits = min(height * 0.48, 48)
        GeometryReader { geo in
            let middle = (geo.size.width / 2).rounded()
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [Praxis.zone, Praxis.zone.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(width: middle, height: height * 0.66)
                    .offset(y: edges.own + 1)
                Path { path in
                    path.move(to: CGPoint(x: 0, y: edges.own + 1))
                    path.addLine(to: CGPoint(x: middle, y: edges.own + 1))
                    path.addLine(to: CGPoint(x: middle, y: edges.limit + 1))
                    path.addLine(to: CGPoint(x: geo.size.width, y: edges.limit + 1))
                }
                .stroke(Praxis.ink, lineWidth: 2)
                HStack(alignment: .bottom, spacing: 8) {
                    InkNumber(own, size: digits)
                    Spacer(minLength: 0)
                    Text(name).font(Praxis.text(15, relativeTo: .footnote, max: 20)).foregroundStyle(Praxis.mute)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .alignmentGuide(.bottom) { $0[.lastTextBaseline] }
                }
                .padding(.leading, 12)
                .padding(.trailing, 10)
                .frame(width: middle)
                .offset(y: edges.own + 18)
                InkNumber(limit, size: digits)
                    .offset(x: middle + 12, y: edges.limit + 18)
            }
        }
        .frame(height: height)
    }
}
