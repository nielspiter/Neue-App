import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis-Karte nach dem Foto: Bild oben, große Zahl, Details, nächster Schritt.
struct MealResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    let image: UIImage
    let analysis: MealAnalysis
    let isDemo: Bool
    let onDone: () -> Void
    let onRetake: () -> Void

    @State private var portion: Double = 1
    @State private var name: String = ""
    @State private var saved = false
    @State private var celebrate = false
    @State private var shareImage: Image?

    private var scaled: Nutrients {
        Nutrients(
            kcal: analysis.total.kcal * portion,
            protein: analysis.total.protein * portion,
            carbs: analysis.total.carbs * portion,
            fat: analysis.total.fat * portion
        )
    }

    var body: some View {
        ZStack {
            if analysis.isFood {
                content
            } else {
                notFood
            }
            if celebrate { ConfettiView() }
        }
        .screenBackground()
        .onAppear { name = analysis.mealName }
    }

    private var notFood: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            Text(T("result.notFood.title")).font(theme.font(.title2, weight: .bold))
            Text(T("result.notFood.body")).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.notFood.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.notFood.retake"), action: onRetake).buttonStyle(.primary)
            Button(T("common.close"), action: onDone).buttonStyle(.secondary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 18) {
                photoHeader
                VStack(spacing: 6) {
                    TextField(T("result.name"), text: $name)
                        .font(theme.font(.title3, weight: .bold))
                        .multilineTextAlignment(.center)
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        CountUp(scaled.kcal, font: .system(size: 64, weight: .heavy, design: theme.fontDesign))
                            .foregroundStyle(theme.gradient)
                        Text("kcal").font(theme.font(.title3, weight: .semibold)).foregroundStyle(.secondary)
                    }
                    confidence
                }
                macroChips
                portionCard
                if !analysis.gainTip.isEmpty { tipCard }
                itemsCard
                if isDemo { DemoPill() }
                MedicalDisclaimer()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var photoHeader: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(height: 240)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius + 6, style: .continuous))
            .overlay(alignment: .topLeading) {
                Button(action: onDone) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(.black.opacity(0.35), in: Circle())
                }
                .padding(12)
                .accessibilityLabel(T("common.close"))
            }
            .padding(.top, 8)
    }

    private var confidence: some View {
        let (text, icon, tint): (String, String, Color) = {
            switch analysis.confidence {
            case "high": return (T("result.conf.high"), "checkmark.shield.fill", .green)
            case "low": return (T("result.conf.low"), "questionmark.circle.fill", .orange)
            default: return (T("result.conf.medium"), "shield.lefthalf.filled", .blue)
            }
        }()
        return VStack(spacing: 6) {
            InfoPill(text, systemImage: icon, tint: tint)
            if !analysis.note.isEmpty {
                Text(analysis.note).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }
        }
    }

    private var macroChips: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(scaled.protein.whole) g", label: T("macro.protein"), systemImage: "bolt.fill")
            StatTile(value: "\(scaled.carbs.whole) g", label: T("macro.carbs"), systemImage: "leaf.fill")
            StatTile(value: "\(scaled.fat.whole) g", label: T("macro.fat"), systemImage: "drop.fill")
        }
    }

    private var portionCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(T("result.portion")).font(theme.font(.subheadline, weight: .semibold))
                    Spacer()
                    Text(portion.formatted(.percent.precision(.fractionLength(0))))
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(theme.accent)
                }
                Slider(value: $portion, in: 0.25...2.5, step: 0.25, onEditingChanged: { _ in Haptics.tick() })
                    .tint(theme.accent)
                Text(T("result.portion.hint")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var tipCard: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 36, height: 36)
                    .background(theme.gradient, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("result.tip")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                    Text(analysis.gainTip).font(theme.font(.subheadline))
                }
            }
        }
    }

    private var itemsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("result.items")).font(theme.font(.subheadline, weight: .semibold))
                ForEach(analysis.items) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name).font(.subheadline)
                            Text("\((item.grams * portion).whole) g").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\((item.kcal * portion).whole) kcal").font(.subheadline.monospacedDigit())
                    }
                    Divider()
                }
            }
        }
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button {
                save()
            } label: {
                Label(saved ? T("result.saved") : T("result.save"), systemImage: saved ? "checkmark" : "plus")
            }
            .buttonStyle(.primary)
            .disabled(saved)

            HStack(spacing: 10) {
                if let shareImage {
                    ShareLink(item: shareImage, preview: SharePreview(name, image: shareImage)) {
                        Label(T("result.share"), systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.secondary)
                }
                if saved {
                    Button(T("result.done"), action: onDone).buttonStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
        .task(id: portion) { renderShare() }
    }

    private func renderShare() {
        let card = ShareCardView(image: image, title: name.isEmpty ? analysis.mealName : name, kcal: scaled.kcal, protein: scaled.protein, theme: theme)
        if let uiImage = ShareImage.render(card) {
            shareImage = Image(uiImage: uiImage)
        }
    }

    private func save() {
        let before = meals.on(.now).totals
        let meal = Meal(
            name: name.isEmpty ? analysis.mealName : name,
            kcal: scaled.kcal, protein: scaled.protein, carbs: scaled.carbs, fat: scaled.fat,
            confidence: analysis.confidence,
            photo: ImagePrep.thumbnailJPEG(image),
            items: analysis.items.map { item in
                MealItem(name: item.name, grams: item.grams * portion, kcal: item.kcal * portion,
                         protein: item.protein * portion, carbs: item.carbs * portion, fat: item.fat * portion)
            }
        )
        context.insert(meal)
        try? context.save()
        Haptics.success()
        withAnimation(.spring) { saved = true }

        if let plan = planStore.plan, before.kcal < plan.kcalTarget, before.kcal + scaled.kcal >= plan.kcalTarget {
            celebrate = true
        }
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        Task {
            try? await Task.sleep(nanoseconds: celebrate ? 2_200_000_000 : 900_000_000)
            onDone()
        }
    }
}

/// Teilen-Karte im Hochformat für Instagram und TikTok.
struct ShareCardView: View {
    let image: UIImage
    let title: String
    let kcal: Double
    let protein: Double
    let theme: Theme

    var body: some View {
        VStack(spacing: 14) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 300, height: 300)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            Text(title)
                .font(.system(.title3, design: theme.fontDesign, weight: .bold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
            HStack(spacing: 18) {
                VStack {
                    Text(kcal.whole).font(.system(size: 40, weight: .heavy, design: theme.fontDesign))
                    Text("kcal").font(.caption.weight(.semibold))
                }
                VStack {
                    Text("\(protein.whole) g").font(.system(size: 40, weight: .heavy, design: theme.fontDesign))
                    Text(T("macro.protein")).font(.caption.weight(.semibold))
                }
            }
            Text("GainPlate").font(.system(.footnote, design: theme.fontDesign, weight: .bold)).opacity(0.8)
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(width: 360, height: 640)
        .background(theme.gradient)
        .environment(\.colorScheme, .light)
    }
}
