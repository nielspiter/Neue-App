import SwiftUI
import SwiftData
import PhotoCore

/// "Deine sechs Nährstoff-Ziele": Lichter gehen nacheinander an, dann Ziele, Ergänzungen und Hinweise.
struct TargetsRevealView: View {
    @Environment(\.theme) private var theme
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    let onContinue: () -> Void

    @State private var litCount = 0
    @State private var revealed = false

    private var targets: NutrientTargets { targetsStore.current }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text(revealed ? T("plan.title") : T("plan.building"))
                        .font(theme.font(.largeTitle, weight: .bold))
                        .multilineTextAlignment(.center)
                        .contentTransition(.opacity)
                    Text(T("plan.subtitle")).font(theme.font(.subheadline)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                .padding(.top, 28)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 14) {
                    ForEach(Array(Nutrient.allCases.enumerated()), id: \.element) { index, nutrient in
                        VStack(spacing: 6) {
                            Circle()
                                .fill(index < litCount ? AnyShapeStyle(nutrient.tint.gradient) : AnyShapeStyle(Color.secondary.opacity(0.15)))
                                .frame(width: 54, height: 54)
                                .overlay(Image(systemName: nutrient.systemImage).foregroundStyle(.white).font(.title3.weight(.bold)))
                                .scaleEffect(index < litCount ? 1 : 0.85)
                            Text(nutrient.title).font(theme.font(.caption, weight: .semibold))
                        }
                    }
                }

                if revealed {
                    VStack(spacing: 10) {
                        ForEach(Nutrient.allCases) { nutrient in
                            targetRow(nutrient)
                        }
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))

                    supplementCard
                    if targets.pregnancyCaution { cautionCard(T("plan.pregnant")) }
                    if targets.newToVegan { cautionCard(T("plan.newVegan"), icon: "sparkle", tint: theme.accent) }
                    Text(T("plan.source")).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    MedicalDisclaimer(text: T("disclaimer"))
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            if revealed {
                VStack(spacing: 8) {
                    // Einstieg ohne Bezahlseite: erst ausprobieren, das Angebot kommt erst nach den Gratis-Fotos.
                    Label(T("plan.free", core.gate.freeScansLeft), systemImage: "gift")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Button(T("plan.cta"), action: onContinue)
                        .buttonStyle(.primary)
                }
                    .padding(.horizontal, 22)
                    .padding(.vertical, 10)
                    .background(.bar)
            }
        }
        .task {
            // Für Bildschirmfotos gleich das fertige Ergebnis zeigen (der langsame Simulator hielt sonst mitten im Aufbau an).
            if UserDefaults.standard.object(forKey: "shotStage") != nil {
                litCount = Nutrient.allCases.count
                revealed = true
                ScreenshotSupport.seedIfRequested(context: context, targetsStore: targetsStore, badges: badges)
                return
            }
            ScreenshotSupport.seedIfRequested(context: context, targetsStore: targetsStore, badges: badges)
            for step in 1...Nutrient.allCases.count {
                try? await Task.sleep(nanoseconds: 320_000_000)
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { litCount = step }
                Haptics.tick()
            }
            try? await Task.sleep(nanoseconds: 350_000_000)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { revealed = true }
            Haptics.success()
        }
    }

    private func targetRow(_ nutrient: Nutrient) -> some View {
        Card(padding: 14) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: nutrient.systemImage)
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(nutrient.tint, in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(nutrient.title).font(theme.font(.subheadline, weight: .bold))
                        Spacer()
                        Text(T("plan.perDay", nutrient.format(targets.daily[nutrient])))
                            .font(theme.font(.subheadline, weight: .semibold)).monospacedDigit()
                            .foregroundStyle(nutrient.tint)
                    }
                    Text(nutrient.why).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private var supplementCard: some View {
        if targets.supplements.contains(.b12) {
            cautionCard(T("plan.b12.ok"), icon: "checkmark.seal.fill", tint: theme.accent)
        } else {
            cautionCard(T("plan.b12.missing"), icon: "pills.fill", tint: .orange)
        }
    }

    private func cautionCard(_ text: String, icon: String = "heart.fill", tint: Color = .orange) -> some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: icon).font(.title3).foregroundStyle(tint)
                Text(text).font(theme.font(.subheadline))
                Spacer(minLength: 0)
            }
        }
    }
}
