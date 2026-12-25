import SwiftUI
import PhotoCore

// GP-0040 (D211, Stufe 2 Nr. 19): ruhige Wochenrückblick-Karte auf Fortschritt. Keine Mitteilung, kein Pop-up.
// Die Rechnung kommt aus `WeeklyDigest.summary` / `reportRange` (eine Quelle); hier nur: wann zeigen, was zeigen.
// Schutzfall und zahlenarme Ansicht: ein ruhiger Satz, keine Zahl. Keine Wertung der Gewichtsänderung.

enum WeekReview {
    /// Inhalt der Karte. `showsNumbers` false ⇒ nur `sentence`.
    struct Content: Equatable {
        var showsNumbers: Bool
        var loggedDays: Int
        var averageKcal: Double
        var hasEstimates: Bool
        var weightChangeKg: Double?
        var sentence: String
        /// GP-0352 (Bündel 11, Punkt 2): neue Zählung: gezählte Tage wie „Fortschritt“ und Wochenbericht (der Schnitt
        /// rechnet nur mit ihnen); nil = bisher (Tage mit Einträgen).
        var countedDays: Int? = nil
    }

    /// Wochenende (Sonntag oder Montag): dann steht der Rückblick auf der letzten vollen Woche (Mo bis So) da.
    static func shows(now: Date, calendar: Calendar = .current) -> Bool {
        let weekday: Int = calendar.component(.weekday, from: now)
        return weekday == 1 || weekday == 2
    }

    /// Letzte sieben Tage vor heute (wie beim Wochenbericht).
    static func range(now: Date, calendar: Calendar = .current) -> (from: Date, to: Date) {
        WeeklyDigest.reportRange(fire: now, calendar: calendar)
    }

    /// Ein neutraler Satz nach Anzahl der Tage mit Einträgen; kein Lob, kein Versprechen, keine Zahl.
    static func sentence(loggedDays: Int) -> String {
        switch loggedDays {
        case ...0: return T(Z2EmptyStates.weekReviewEmptyKey)
        case 1...4: return T("s2.weekReview.few")
        default: return T("s2.weekReview.most")
        }
    }

    /// GP-0350 (Bündel 9, Punkt 3): Schutztage (`Z2OneCount.protectionDays`) zählen hier so wenig wie in Fortschritt und
    /// Wochenbericht, ebenso unvollständige Tage.
    /// GP-0350c (R3): nur Stufe 2 (`isAvailable`), darum immer der Schnitt der gezeigten Zahlen wie auf „Fortschritt“.
    /// GP-0352 (Bündel 11, Punkt 2): `mode` (neue Zählung, `Z2OneCount.mode`) zählt dieselben Tage wie „Fortschritt“
    /// und Wochenbericht (`Z2OneCount.counted`): Schnitt und Zahl der Tage nur aus gezählten Tagen. nil = bisher.
    static func content(meals: [Meal], weights: [(date: Date, kg: Double)], plan: GainPlan?, state: GateState,
                        mode: Z2OneCount.Mode? = nil, targetRange: Z2TargetRange.Range? = nil,
                        history: [Z2RangeHistory.Entry] = [], dayTargets: Z2DayTargets.Book? = nil,
                        incompleteDays: Set<String> = [], protectionDays: Set<String> = [], now: Date,
                        calendar: Calendar = .current) -> Content {
        if state.numberFree {
            return Content(showsNumbers: false, loggedDays: 0, averageKcal: 0, hasEstimates: false,
                           weightChangeKg: nil, sentence: T("p5.report.neutral"))
        }
        let r = range(now: now, calendar: calendar)
        let s = WeeklyDigest.summary(meals: meals, weights: weights, plan: plan, from: r.from, to: r.to,
                                     incompleteDays: incompleteDays.union(protectionDays),
                                     range: mode == .range ? targetRange : nil, history: history, zone: mode == .target,
                                     dayTargets: mode == nil ? nil : (dayTargets ?? .empty), rangeOn: mode == .range,
                                     shownRounding: true, calendar: calendar)
        let counted: Int? = s.daysRated
        return Content(showsNumbers: (counted ?? s.loggedDays) > 0, loggedDays: s.loggedDays, averageKcal: s.averageKcal,
                       hasEstimates: s.hasEstimates, weightChangeKg: s.trendChangeKg,
                       sentence: counted == 0 && s.loggedDays > 0 ? T("gp352.report.noneCounted")
                           : sentence(loggedDays: s.loggedDays),
                       countedDays: counted)
    }

    /// Nur Stufe 2 (gleiche Regel wie `SurfaceStyle.current`, kennt den Ab-Werk-Wert).
    static func isAvailable(defaults: UserDefaults = .standard) -> Bool {
        SurfaceStyle.isStage2(defaults: defaults)
    }
}

struct WeekReviewCard: View {
    let content: WeekReview.Content
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("p5.report.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            if content.showsNumbers {
                let avg: Double = content.averageKcal.insightStep(50)
                // GP-0054: „≈“ wird sonst als „ungefähr gleich“ vorgelesen; Vorlesetext „etwa …“.
                line(T("s2.weekReview.average"), (content.hasEstimates ? "≈ " : "") + Units.energyText(avg),
                     spoken: content.hasEstimates ? T("s2.weekReview.approxSpoken", Units.energyText(avg)) : nil)
                // GP-0352: neue Zählung: gezählte Tage (wie „Fortschritt“), sonst Tage mit Einträgen.
                line(T(content.countedDays == nil ? "s2.weekReview.days" : "gp352.weekReview.counted"),
                     T("s2.weekReview.daysValue", content.countedDays ?? content.loggedDays))
            }
            // GP-0352d: die Gewichtsänderung hängt nicht an gezählten Tagen; neue Zählung zeigt sie auch ohne gezählten Tag.
            if content.showsNumbers || content.countedDays != nil, let change = content.weightChangeKg {
                line(T("s2.weekReview.weight"), Units.massText(change, signed: true))
            }
            Text(content.sentence)
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private func line(_ label: String, _ value: String, spoken: String? = nil) -> some View {
        HStack {
            Text(label).foregroundColor(style.secondaryText.color)
            Spacer(minLength: style.spacing.s)
            Text(value).monospacedDigit().foregroundColor(style.primaryText.color)
                .accessibilityLabel(spoken ?? value)
        }
        .font(.subheadline)
    }
}
