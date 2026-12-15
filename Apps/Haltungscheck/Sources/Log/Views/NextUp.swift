import SwiftUI
import PhotoCore

/// Schrift für große Zahlen im Grunddesign „Nachtstudio“: kräftig und schmal (entwuerfe/empfehlung.json).
extension Theme {
    func number(_ style: Font.TextStyle) -> Font {
        Brand.number(style)
    }
}

/// Nächste fällige Routine (Entwürfe Verlauf-3 und Leiste-3): nach der zuletzt trainierten Routine kommt die nächste
/// im selben Ordner, sonst die erste Routine. Trainings ohne Routinen-Kennung zählen über den gleichen Titel.
struct NextUp {
    let routine: Routine
    /// Platz in der Gruppe (1 = erste) und Größe der Gruppe (Routinen im selben Ordner).
    let position: Int
    let groupCount: Int
    let folder: String
    /// Wann diese Routine zuletzt trainiert wurde.
    let lastDone: Date?
    /// Mittlere Dauer früherer Trainings dieser Routine in Minuten, sonst `nil` (keine Schätzung ohne Daten).
    let typicalMinutes: Int?

    /// Zeile über dem Routinen-Namen: „Als Nächstes · 2 von 3 in Push/Pull“.
    var positionText: String {
        guard groupCount > 1 else { return T("next.title") }
        if folder.isEmpty { return T("next.position", position, groupCount) }
        return T("next.position.folder", position, groupCount, folder)
    }

    /// „5 Übungen · ca. 55 min · zuletzt vor 4 Tagen“ (nur was bekannt ist).
    var detailText: String {
        var parts = [T("starter.count", routine.items.count)]
        if let typicalMinutes { parts.append(T("next.minutes", typicalMinutes)) }
        if let lastDone { parts.append(T("next.last", lastDone.formatted(.relative(presentation: .named)))) }
        return parts.joined(separator: " · ")
    }

    static func find(routines: [Routine], workouts: [Workout]) -> NextUp? {
        guard let first = routines.first else { return nil }
        let recent = workouts.sorted { $0.start > $1.start }

        func belongs(_ workout: Workout, to routine: Routine) -> Bool {
            if let id = workout.routineID { return id == routine.id }
            return workout.title == routine.name
        }

        var next = first
        if let last = recent.first(where: { workout in routines.contains { belongs(workout, to: $0) } }),
           let lastRoutine = routines.first(where: { belongs(last, to: $0) }) {
            let group = routines.filter { $0.folder == lastRoutine.folder }
            if let index = group.firstIndex(where: { $0.id == lastRoutine.id }) {
                next = group[(index + 1) % group.count]
            }
        }
        let group = routines.filter { $0.folder == next.folder }
        let position = (group.firstIndex(where: { $0.id == next.id }) ?? 0) + 1
        let done = recent.filter { belongs($0, to: next) }
        var minutes: Int?
        if !done.isEmpty {
            let sample = Array(done.prefix(5))
            let seconds: TimeInterval = sample.reduce(0.0) { $0 + $1.duration }
            let average = Int((seconds / Double(sample.count) / 60).rounded())
            if average > 0 { minutes = average }
        }
        return NextUp(routine: next, position: position, groupCount: group.count, folder: next.folder,
                      lastDone: done.first?.start, typicalMinutes: minutes)
    }

    /// Startet die Routine mit den Vorwerten aus dem Verlauf.
    static func start(_ routine: Routine, session: WorkoutSession, workouts: [Workout]) {
        Haptics.tap()
        session.start(title: routine.name, routineID: routine.id, items: routine.items) { liftID in
            LogMath.previousSets(liftID: liftID, before: .now, in: workouts)
        }
    }
}

/// Wochenziel (Entwurf Ich-3): Trainings pro Woche aus dem Fragebogen, sonst eigener Wert (Standard 3).
enum WeeklyGoal {
    static let storageKey = "satzbuch.weeklyGoal"

    static func value(plan: TechniquePlan?, stored: Int) -> Int {
        min(max(plan?.sessionsPerWeek ?? stored, 1), 7)
    }

    /// Trainings in der laufenden Kalenderwoche.
    static func doneThisWeek(_ workouts: [Workout], now: Date = .now, calendar: Calendar = .current) -> Int {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return 0 }
        return workouts.filter { week.contains($0.start) }.count
    }
}

/// Fläche in Akzentfarbe mit Kartenecken (Band oben auf Verlauf und Training).
struct AccentBand<Content: View>: View {
    @Environment(\.theme) private var theme
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12, content: content)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(.primary)
            // Leicht (SOLL.md 22:55): helle Karte mit Haarlinie und weichem Schatten statt farbigem Band.
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).stroke(Brand.line, lineWidth: 1))
            .shadow(color: .black.opacity(0.05), radius: 12, y: 4)
    }
}

/// Schwarzer Kapsel-Knopf auf der hellen Karte („Starten“; im Dunkelmodus weiß).
struct OnAccentButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    var fullWidth = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Brand.font(.headline, weight: .semibold))
            .foregroundStyle(Color(.systemBackground))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 18)
            .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: fullWidth ? 52 : 44)
            .background(Color.primary.opacity(isEnabled ? 1 : 0.4), in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Kleiner eckiger Chip (4–6 pt Ecken) für Zahlen wie „Satz 3 von 4“ oder „2 Rekorde“.
struct SmallChip: View {
    @Environment(\.theme) private var theme
    let text: String
    var systemImage: String?
    var highlighted = true

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage).font(.caption2.weight(.bold))
            }
            Text(text).font(Brand.font(.caption, weight: .bold)).lineLimit(1)
        }
        .foregroundStyle(highlighted ? Brand.accentText : Color.secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background((highlighted ? theme.accent : Color.secondary).opacity(0.16), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}
