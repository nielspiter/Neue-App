import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`), zwei schwache Zustände: gestellt ohne Sicherung (Startseite) und noch keine Nacht (Verlauf).

/// Leerer Platz einer Sonne: gestrichelter Kreis auf dem Himmel.
struct DashedSun: View {
    let radius: CGFloat
    let ink: Color
    var line: CGFloat = 2

    var body: some View {
        Circle().fill(Palette.skyPlate.opacity(0.35))
            .overlay { Circle().strokeBorder(ink, style: StrokeStyle(lineWidth: line, dash: [line * 3.6, line * 2.4])) }
            .frame(width: radius * 2, height: radius * 2)
    }
}

// MARK: Gestellt ohne Sicherung

/// Maße der Seite „Es klingelt nur, solange Tintono offen ist“: zwei gleich große Sonnen auf dem Kamm. Höhen ohne die Statusleiste.
struct OpenOnly: Equatable {
    let horizon: CGFloat
    let radius: CGFloat
    /// Höhe des Tals; darunter stehen die Unterschriften auf dem Grund.
    let hill: CGFloat
    let isShort: Bool

    /// Mitten der beiden Sonnen, Anteil der Breite. Jede Unterschrift ist `share` breit.
    static let centers: [CGFloat] = [0.27, 0.73]
    static let share: CGFloat = 0.46
    /// Luft über der Menüleiste.
    static let bottom: CGFloat = 12

    static func clock(height: CGFloat) -> CGFloat { height < 640 ? 92 : min(140, height * 0.175) }

    /// Brauchen Schrift und Inhalt mehr Platz, schrumpfen erst die Sonnen, dann rollt die Seite.
    static func make(size: CGSize, text: CGFloat, ground: CGFloat, isBig: Bool) -> OpenOnly {
        let isShort: Bool = size.height < 640
        let hill: CGFloat = isShort || isBig ? 52 : 94
        let gap: CGFloat = isShort || isBig ? 16 : 24
        let least: CGFloat = 40
        let most: CGFloat = isShort ? 46 : min(66, size.width * 0.15)
        let horizon: CGFloat = max(size.height - hill - ground - bottom, text + gap + 2 * least)
        let radius: CGFloat = min(most, (horizon - text - gap) / 2)
        return OpenOnly(horizon: horizon, radius: radius, hill: hill, isShort: isShort)
    }

    /// Steht der Wecker gerade ohne Sicherung? Während iOS neu gefragt wird, bleibt die Seite, wie sie ist: Sonst flackerte sie bei jeder Rückkehr.
    static func holds(_ safety: AlarmEngine.Safety, before: Bool) -> Bool { safety.checked ? safety.isEmpty : before }
}

/// Links die Sonne mit Glocke, rechts ein leerer Platz mit durchgestrichener Glocke.
struct OpenOnlyPicture: View {
    let plan: OpenOnly
    let width: CGFloat
    let top: CGFloat

    var body: some View {
        let horizon: CGFloat = top + plan.horizon
        let start: CGFloat = plan.hill * 0.35
        let length: CGFloat = plan.hill - start - 4
        let left = CGPoint(x: width * OpenOnly.centers[0], y: horizon - plan.radius + 2)
        let right = CGPoint(x: width * OpenOnly.centers[1], y: horizon - plan.radius)
        DawnPicture(width: width, horizon: horizon, fadeStart: start, fadeLength: length, isDusk: true) {
            DawnSun(center: left, radius: plan.radius)
            sign("bell", ink: Palette.onAccent).position(left)
            DashedSun(radius: plan.radius, ink: Palette.skyIdle).position(right)
            sign("bell.slash", ink: Palette.skyIdle).position(right)
        }
    }

    private func sign(_ symbol: String, ink: Color) -> some View {
        Image(systemName: symbol).font(.system(size: plan.radius * 0.42, weight: .medium)).foregroundStyle(ink)
    }
}

/// „Tintono offen: Klingelt“ und „Tintono beendet: Klingelt nicht“, jedes unter seiner Sonne.
struct OpenOnlyCaptions: View {
    let width: CGFloat

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            caption(T("only.open"), T("only.rings"))
            caption(T("facts.closed"), T("facts.not"))
        }
        .frame(width: width)
        .environment(\.layoutDirection, .leftToRight)
    }

    private func caption(_ title: String, _ detail: String) -> some View {
        VStack(spacing: 0) {
            Text(title).font(Typo.scaled(17, weight: .semibold, limit: 26)).foregroundStyle(Palette.ink)
            Text(detail).font(Typo.scaled(16, weight: .regular, limit: 25)).foregroundStyle(Palette.muted)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 4)
        .frame(width: width * OpenOnly.share)
        .accessibilityElement(children: .combine)
    }
}

/// Der Weg zur Sicherung und was bis dahin gilt. Noch nie gefragt: Der Knopf fragt. Abgelehnt: Er führt in die Einstellungen. Ist alles erlaubt und
/// iOS hat trotzdem nichts angenommen, hilft keins von beidem: Dann führt er zu „So klingelt der Wecker“.
struct BackupWay: View {
    let isShort: Bool
    let onFacts: () -> Void
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @State private var level: SafetyLevel?

    enum Way: Equatable { case ask, settings, facts }

    static func way(_ level: SafetyLevel) -> Way {
        switch level {
        case .open: return .ask
        case .missing: return .settings
        case .system, .notification: return .facts
        }
    }

    static func title(_ way: Way) -> String {
        switch way {
        case .ask: return T("facts.allow")
        case .settings: return T("facts.settings")
        case .facts: return T("facts.title")
        }
    }

    /// „Bis dahin“ nur, wenn der Knopf es wirklich ändern kann.
    static func keep(_ way: Way) -> String { way == .facts ? T("night.keep") : T("only.keep") }

    var body: some View {
        // Vor der Antwort von iOS bleibt nur der Platz frei: Ein falsches Wort am Knopf spränge sonst um.
        let way: Way = Self.way(level ?? .missing)
        VStack(spacing: 0) {
            Button(Self.title(way)) { go(way) }
                .buttonStyle(MainButtonStyle(height: isShort ? 52 : 56))
                .opacity(level == nil ? 0 : 1)
                .disabled(level == nil)
                .accessibilityHidden(level == nil)
            Text(Self.keep(way)).font(Typo.scaled(16, weight: .semibold, limit: 26)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, isShort ? 8 : 10)
        }
        .task(id: scenePhase) { level = await SafetyLevel.current() }
    }

    private func go(_ way: Way) {
        switch way {
        case .ask: Task { level = await SafetyLevel.request() }
        case .settings: if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        case .facts: onFacts()
        }
    }
}

// MARK: Noch keine Nacht

/// Was im leeren Verlauf steht. Nach Mitternacht heißt es „jetzt“ statt „heute Abend“, und der erste Morgen ist noch derselbe Tag.
struct FirstWeek: Equatable {
    let title: String
    /// Fett steht zwischen Sternchen.
    let steps: [String]
    /// Sieben Morgen, der nächste zuerst.
    let days: [Date]

    static func isLate(_ now: Date, calendar: Calendar) -> Bool { calendar.component(.hour, from: now) < 5 }

    static func make(hasNights: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> FirstWeek {
        let late: Bool = isLate(now, calendar: calendar)
        let title: String = hasNights ? T("trend.empty") : (late ? T("first.title.late") : T("first.title"))
        let steps: [String] = [late ? T("first.set.late") : T("first.set"), T("first.bed"), late ? T("first.word.late") : T("first.word")]
        let today = calendar.startOfDay(for: now), shift = late ? 0 : 1
        let days = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0 + shift, to: today) }
        return FirstWeek(title: title, steps: steps, days: days)
    }

    /// Abwechselnd normal und fett, getrennt durch Sternchen.
    static func parts(_ text: String) -> [(text: String, isBold: Bool)] {
        text.components(separatedBy: "*").enumerated()
            .map { (text: $0.element, isBold: $0.offset % 2 == 1) }
            .filter { !$0.text.isEmpty }
    }

    static func styled(_ text: String, size: CGFloat) -> Text {
        parts(text).reduce(Text(verbatim: "")) { line, part in
            line + Text(verbatim: part.text).font(Typo.scaled(size, weight: part.isBold ? .semibold : .regular))
        }
    }
}

/// Maße des leeren Verlaufs: sieben gleich verteilte Plätze knapp über dem Kamm. Höhen ohne die Statusleiste.
struct DawnFirst: Equatable {
    let horizon: CGFloat
    let hill: CGFloat
    /// Abstand der Plätze, Radius des nächsten und der übrigen.
    let step: CGFloat
    let next: CGFloat
    let rest: CGFloat
    /// Mitte der Plätze über dem Horizont.
    let lift: CGFloat
    let isCompact: Bool

    static let bottom: CGFloat = 8

    func x(_ index: Int) -> CGFloat { Metrics.side + step * (CGFloat(index) + 0.5) }

    static func make(size: CGSize, text: CGFloat, ground: CGFloat) -> DawnFirst {
        let isCompact: Bool = size.height < 640
        let step: CGFloat = (size.width - 2 * Metrics.side) / 7
        let next: CGFloat = min(27, step * 0.48), rest: CGFloat = min(21, step * 0.387)
        let lift: CGFloat = next + (isCompact ? 10 : 17)
        let hill: CGFloat = isCompact ? 50 : 82
        let least: CGFloat = text + (isCompact ? 14 : 28) + next + lift
        let horizon: CGFloat = max(size.height - hill - ground - bottom, least)
        return DawnFirst(horizon: horizon, hill: hill, step: step, next: next, rest: rest, lift: lift, isCompact: isCompact)
    }
}
