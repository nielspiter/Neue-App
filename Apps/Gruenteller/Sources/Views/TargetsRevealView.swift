import SwiftUI
import SwiftData
import PhotoCore

/// Nach dem Fragebogen: der noch leere Teller bekommt nacheinander deine sechs Richtwerte, darunter Hinweise zu B12.
struct TargetsRevealView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    let onContinue: () -> Void

    @State private var shown = 0

    private var targets: NutrientTargets { targetsStore.current }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("me.title"))
                Text(T("me.sub")).font(.subheadline).foregroundStyle(Gruen.mute).padding(.top, 4)
                    .fixedSize(horizontal: false, vertical: true)
                if !typeSize.isAccessibilitySize {
                    TargetPlate(targets: targets, shown: shown).padding(.top, 10)
                }
                VStack(alignment: .leading, spacing: 14) {
                    note(T(targets.supplements.contains(.b12) ? "plan.b12.ok" : "plan.b12.missing"), strong: !targets.supplements.contains(.b12))
                    if targets.pregnancyCaution { note(T("plan.pregnant"), strong: true) }
                    if targets.newToVegan { note(T("plan.newVegan")) }
                }
                .padding(.top, 20)
                VStack(spacing: 0) {
                    ForEach(Nutrient.plateOrder) { nutrient in
                        targetRow(nutrient)
                        Rule()
                    }
                }
                .padding(.top, 20)
                VStack(alignment: .leading, spacing: 8) {
                    SmallPrint(T("plan.source"))
                    SmallPrint(T("disclaimer"))
                }
                .padding(.top, 16)
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.top, 12)
            .padding(.bottom, Gruen.tail)
        }
        .background(Gruen.page.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar {
                VStack(spacing: 8) {
                    // Einstieg ohne Bezahlseite: erst ausprobieren, das Angebot kommt erst nach den Gratis-Fotos.
                    Text(T("plan.free", core.gate.freeScans))
                        .font(.footnote)
                        .foregroundStyle(Gruen.mute)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("plan.cta"), action: onContinue).buttonStyle(PlateButtonStyle())
                }
            }
        }
        .task { await fill() }
    }

    private func fill() async {
        ScreenshotSupport.seedIfRequested(context: context, targetsStore: targetsStore, badges: badges)
        // Für Bildschirmfotos und bei „Bewegung reduzieren“ gleich fertig.
        if reduceMotion || UserDefaults.standard.object(forKey: "shotStage") != nil {
            shown = Nutrient.allCases.count
            return
        }
        for step in 1...Nutrient.allCases.count {
            try? await Task.sleep(nanoseconds: 220_000_000)
            withAnimation(.easeOut(duration: 0.3)) { shown = step }
            Haptics.tick()
        }
    }

    private func note(_ text: String, strong: Bool = false) -> some View {
        Text(text)
            .foregroundStyle(Gruen.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Gruen.soft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                if strong { RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Gruen.ink, lineWidth: 1.5) }
            }
    }

    private func targetRow(_ nutrient: Nutrient) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            FlexRow(minHeight: 30) {
                Text(nutrient.title).font(.body.weight(.semibold)).foregroundStyle(Gruen.ink)
            } trailing: {
                // Sonst steht die Zahl schon auf dem Teller darüber.
                if typeSize.isAccessibilitySize {
                    Text(T("plan.perDay", nutrient.format(targets.daily[nutrient]))).monospacedDigit().foregroundStyle(Gruen.ink)
                }
            }
            Text(nutrient.why).font(.footnote).foregroundStyle(Gruen.mute).fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
    }
}
