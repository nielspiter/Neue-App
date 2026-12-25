import SwiftUI
import PhotoCore

/// Nach dem Fragebogen: Das Band liegt bereit und wartet auf den ersten Fisch. Darunter die Schonzeiten der Zielfische, der Schalter für
/// Erinnerungen und der Ablauf in drei Sätzen. Danach geht es direkt in die App (Bezahlseite erst nach den Gratis-Fängen).
struct SeasonPlanView: View {
    let profile: AnglerProfile
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                EmptyWater(title: T("plan.title"),
                           message: profile.region == .other ? T("plan.subtitle.other") : T("plan.subtitle", profile.region.title))
                    .padding(.horizontal, -FangStyle.gutter)
                VStack(alignment: .leading, spacing: 20) {
                    SeasonBandTable(region: profile.region, targets: profile.targets)
                    // Den Schalter gibt es nur, wo belegte Schonzeiten einen Termin hergeben. Sonst verspräche er etwas, das nie kommt.
                    if profile.region.hasTable {
                        if !profile.targets.isEmpty, profile.region.hasProvenRules { SeasonReminderToggle(profile: profile) }
                    } else {
                        Text(T("plan.unverified.still"))
                            .font(FangStyle.text(.body))
                            .foregroundStyle(FangStyle.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                VStack(alignment: .leading, spacing: 14) {
                    Text(T("plan.how"))
                        .font(FangStyle.display(20, relativeTo: .title3))
                        .foregroundStyle(FangStyle.ink)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(Self.steps(for: profile.region).enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .firstTextBaseline, spacing: 14) {
                            Text(verbatim: String(index + 1))
                                .font(FangStyle.display(22, relativeTo: .title3))
                                .foregroundStyle(FangStyle.petrol)
                                .monospacedDigit()
                            Text(step)
                                .font(FangStyle.text(.body))
                                .foregroundStyle(FangStyle.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                Text(T("plan.privacy"))
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .fangBackground()
        .fangTopBar(line: false)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button(T("plan.cta"), action: onContinue)
                .buttonStyle(FangPrimaryButtonStyle())
                .padding(.horizontal, FangStyle.gutter)
                .padding(.vertical, 10)
                .background(FangStyle.paper.ignoresSafeArea(edges: .bottom))
        }
    }

    /// Den Satz über die amtliche Tabelle gibt es nur, wo wir eine haben.
    static func steps(for region: FishingRegion) -> [String] {
        [T("plan.how.1"), region.hasTable ? T("plan.how.2") : "", T("plan.how.3")].filter { !$0.isEmpty }
    }
}
