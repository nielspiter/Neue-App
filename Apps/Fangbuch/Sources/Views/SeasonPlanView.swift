import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: zuerst, was heute laut Tabelle geschont ist, darunter das Jahr der Zielfische als Bahnen. Ablauf und Datenschutz
/// folgen beim Weiterlesen. Ohne Tabelle liegt das Lineal bereit und wartet auf den ersten Fisch.
struct SeasonPlanView: View {
    let profile: AnglerProfile
    let onContinue: () -> Void
    @State private var now = FangClock.now

    var body: some View {
        FangActionPage(moreTitle: T("plan.how")) {
            VStack(alignment: .leading, spacing: 24) {
                if profile.region.hasTable {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("plan.title"))
                            .font(FangStyle.font(28, .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        if !today.isEmpty {
                            Text(T("calendar.today", CatchTable.dayText(now, calendar: RuleCheck.calendar)))
                                .font(FangStyle.font(15))
                                .foregroundStyle(FangStyle.sub)
                                .padding(.top, 4)
                        }
                        Text(today.isEmpty ? T("plan.subtitle", profile.region.title) : today)
                            .font(FangStyle.font(17, today.isEmpty ? .regular : .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 20)
                    VStack(alignment: .leading, spacing: 20) {
                        SeasonBandTable(region: profile.region, targets: profile.targets, now: now)
                        // Den Schalter gibt es nur, wo belegte Schonzeiten einen Termin hergeben. Sonst verspräche er etwas, das nie kommt.
                        if !profile.targets.isEmpty, profile.region.hasProvenRules { SeasonReminderToggle(profile: profile) }
                    }
                } else {
                    EmptyTape(title: T("plan.title"),
                              message: profile.region == .other ? T("plan.subtitle.other") : T("plan.subtitle", profile.region.title))
                        .padding(.horizontal, -FangStyle.gutter)
                        .padding(.top, 8)
                    Text(T("rules.notVerified", profile.region.phrase) + "\n" + T("plan.unverified.still"))
                        .font(FangStyle.font(17))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .foregroundStyle(FangStyle.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.bottom, 8)
        } actions: {
            Button(T("plan.cta"), action: onContinue).buttonStyle(FangPrimaryButtonStyle())
        } more: {
            steps.padding(.horizontal, FangStyle.gutter)
        }
        .fangTopBar(line: false)
        .keepsFresh($now)
    }

    private var today: String {
        SeasonToday.statements(targets: profile.targets, region: profile.region, now: now).joined(separator: "\n")
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("plan.how"))
                .font(FangStyle.font(20, .semibold))
                .foregroundStyle(FangStyle.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(Self.steps(for: profile.region).enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(verbatim: String(index + 1))
                        .font(FangStyle.font(20, .semibold))
                        .foregroundStyle(FangStyle.sub)
                        .monospacedDigit()
                    Text(step)
                        .font(FangStyle.font(17))
                        .foregroundStyle(FangStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
            Text(T("plan.privacy"))
                .font(FangStyle.font(13))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Den Satz über die amtliche Tabelle gibt es nur, wo wir eine haben.
    static func steps(for region: FishingRegion) -> [String] {
        [T("plan.how.1"), region.hasTable ? T("plan.how.2") : "", T("plan.how.3")].filter { !$0.isEmpty }
    }
}
