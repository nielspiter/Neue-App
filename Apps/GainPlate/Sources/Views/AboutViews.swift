import SwiftUI
import AppIntents
import PhotoCore

/// „Quellen und Methoden“: wie jede Zahl in GainPlate zustande kommt, ehrlich und in einfachen Worten.
/// Die Zahlen hier stehen genauso im Code (`GainPlan.make`, `MealEstimate`, `WeeklyCheck`).
struct SourcesMethodsView: View {
    @Environment(PlanStore.self) private var planStore

    var body: some View {
        List {
            Section {
                Text(T("sources.intro"))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            entry(T("sources.photo.title"), "camera", T("sources.photo.body"), SourceNote(.estimated))
            entry(T("sources.barcode.title"), "barcode.viewfinder", T("sources.barcode.body"),
                  SourceNote(.verified, source: "Open Food Facts (ODbL)"))
            entry(T("sources.label.title"), "doc.text.viewfinder", T("sources.label.body"),
                  SourceNote(.verified, source: T("sources.label.source")))
            entry(T("sources.own.title"), "pencil", T("sources.own.body"), nil)
            entry(T("sources.week.title"), "calendar", T("sources.week.body"),
                  SourceNote(.calculated, source: USDATables.source ?? "USDA FoodData Central"))
            // GP-0355 (Video 10.12., G24, nur Stufe 2): die USDA-Quelle steht nicht mehr im Lebensmittel-Blatt, sondern hier;
            // dazu die eingebauten Gerichte der Suche (Mengen aus dem Rezept, Werte aus derselben Liste).
            if Z2Dishes.isOn() {
                entry(T("gp355b.sources.basic.title"), "leaf", T("gp355b.sources.basic.body"),
                      SourceNote(.verified, source: BasicFoods.sourceName ?? "USDA FoodData Central"))
                entry(T("gp355b.sources.dishes.title"), "fork.knife", T("gp355b.sources.dishes.body"),
                      SourceNote(.calculated, source: BasicFoods.sourceName ?? "USDA FoodData Central"))
            }
            entry(T("sources.goal.title"), "target", T("sources.goal.body"),
                  SourceNote(.calculated, source: T("plan.source")))
            entry(T("sources.protein.title"), "bolt.heart", T("sources.protein.body"), SourceNote(.calculated))
            // Messlatte Nr. 38: Quelle für 2,0 g/kg (Trainingserfahrung „mehr als 2 Jahre“ und Körperumbau).
            entry(T("recomp.q.title"), "figure.strengthtraining.traditional", T("sources.protein.recomp"),
                  SourceNote(.calculated, source: RecompGoal.proteinSources))
            // Messlatte Nr. 38 (4.12.2026): Quellen oder „eigene Festlegung“ für 1,6/1,8 g/kg, −75/+50 kcal und
            // ±0,05 kg je Woche, 28 % Fett und die BMI-Schwellen 17,5/18,5 (`NumberSources`).
            numberSources
            entry(T("nutrx.sources.methods.title"), "leaf", T("nutrx.sources.methods.body"),
                  SourceNote(.calculated, source: "DGE (D-A-CH) · EFSA · Open Food Facts (ODbL)"))
            // Schutzfall (G-14): nur neutral, dass die Waage gezeigt wird; kein Wort von Vorschlägen für ein neues Ziel.
            if Protection.allowsGoalSuggestion(plan: planStore.plan) {
                entry(T("sources.weekly.title"), "arrow.triangle.2.circlepath", T("sources.weekly.body"),
                      SourceNote(.calculated, source: T("weekly.source")))
            } else {
                entry(T("sources.weekly.title"), "scalemass", T("sources.weekly.protected"), SourceNote(.calculated))
            }
            Section {
                Text(T("sources.footer"))
                    .font(.footnote)
                    .foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .navigationTitle(T("sources.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Messlatte Nr. 38 (4.12.2026): Eiweiß je kg, Überschuss und Tempo nach Trainingserfahrung, Fettanteil, BMI-Schutz.
    @ViewBuilder private var numberSources: some View {
        entry(T("sources.n38.protein.title"), "scalemass.fill", T("sources.n38.protein.body"),
              SourceNote(.calculated, source: NumberSources.protein))
        entry(T("sources.n38.training.title"), "dumbbell", T("sources.n38.training.body"),
              SourceNote(.calculated, source: NumberSources.training))
        entry(T("sources.n38.fat.title"), "drop", T("sources.n38.fat.body"),
              SourceNote(.calculated, source: NumberSources.fat))
        // Schutzfall: ohne Zahlen zu Gewichtsgrenzen (keine Schwelle, an der man sich messen könnte).
        if Protection(plan: planStore.plan).isActive {
            entry(T("sources.n38.bmi.title"), "heart.text.square", T("sources.n38.bmi.protected"),
                  SourceNote(.calculated, source: NumberSources.bmiProtected))
        } else {
            entry(T("sources.n38.bmi.title"), "heart.text.square", T("sources.n38.bmi.body"),
                  SourceNote(.calculated, source: NumberSources.bmi))
        }
    }

    private func entry(_ title: String, _ symbol: String, _ body: String, _ note: SourceNote?) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text(body)
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                if let note { note }
            }
            .padding(.vertical, 2)
        } header: {
            Label(title, systemImage: symbol)
        }
    }
}

/// Karte „Widgets“ im Profil: gezeichnete Vorschau wie das echte Widget (`Widget/GainPlateWidget.swift`) und eine
/// kurze Anleitung. Die Vorschau zeigt Beispielzahlen, keine echten Werte.
struct WidgetShowcase: View {
    @Environment(\.theme) private var theme
    @State private var showSteps = false

    /// Gleiche Beispielwerte wie die Vorschau des Widgets in der Widget-Galerie.
    private let sample = GainWidgetValues(target: 3100, eaten: 2100, low: 1800, high: 2400, hasEstimates: true,
                                          protein: 110, proteinTarget: 150, proteinLow: 85, proteinHigh: 135)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("widgets.text") + " " + T("devsync.choice"))
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .top, spacing: 14) {
                smallPreview
                VStack(alignment: .leading, spacing: 10) {
                    rectangularPreview
                    circularPreview
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("widgets.preview.a11y"))
            Text(T("widgets.example"))
                .font(.caption)
                .foregroundStyle(Color.surfaceSecondary)
            Button {
                showSteps = true
            } label: {
                Label(T("widgets.how"), systemImage: "questionmark.circle")
                    .font(.subheadline.weight(.semibold))
            }
            .buttonStyle(.borderless)
            .tint(theme.accent)
        }
        .padding(.vertical, 6)
        .sheet(isPresented: $showSteps) {
            WidgetSetupSteps()
        }
    }

    private func number(_ value: Double) -> String { value.whole }

    /// Wie `DayWidgetView.small`: Rest in groß mit „ca.“, Hinweis auf Schätzungen, Eiweiß.
    private var smallPreview: some View {
        let restShown: String = ApproxDisplay.kcalNumber(sample.remaining)
        let proteinShown: Double = ApproxDisplay.protein(sample.proteinRemaining)
        return VStack(alignment: .leading, spacing: 4) {
            Label(AppName.display, systemImage: "fork.knife")
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.accent)
            Spacer(minLength: 0)
            Text(restShown)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(T("widgets.preview.kcalLeft")).font(.caption2).foregroundStyle(Color.surfaceSecondary)
            Text(T("one.widgets.estimates"))
                .font(.caption2).foregroundStyle(Color.surfaceSecondary)
            Spacer(minLength: 0)
            Text(T("widgets.preview.approx", number(proteinShown)))
                .font(.caption2.weight(.medium))
                .lineLimit(2)
        }
        .padding(12)
        .frame(width: 150, height: 150, alignment: .leading)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.secondary.opacity(0.25)))
        .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
    }

    /// Wie `DayWidgetView.rectangular` auf dem Sperrbildschirm.
    private var rectangularPreview: some View {
        VStack(alignment: .leading, spacing: 1) {
            Label(AppName.display, systemImage: "fork.knife").font(.caption2.weight(.semibold))
            Text(T("widgets.preview.inline", ApproxDisplay.kcalNumber(sample.remaining)))
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(T("widgets.preview.approx", number(sample.proteinRemaining)))
                .font(.caption2)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    /// Wie `DayWidgetView.circular`: Ring mit dem Anteil des Gegessenen, Rest in der Mitte.
    private var circularPreview: some View {
        let share = min(sample.eaten / max(sample.target, 1), 1)
        return ZStack {
            Circle().fill(Color.black.opacity(0.75))
            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 5)
                .padding(6)
            Circle()
                .trim(from: 0, to: share)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(6)
            Text(number(sample.remaining))
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .foregroundStyle(.white)
                .padding(10)
        }
        .frame(width: 58, height: 58)
    }
}

/// Drei Schritte zum Widget auf dem Home-Bildschirm, dazu ein Satz zum Sperrbildschirm.
struct WidgetSetupSteps: View {
    @Environment(\.dismiss) private var dismiss

    private var steps: [String] { [T("widgets.step.1"), T("widgets.step.2"), T("widgets.step.3"), T("devsync.step.edit")] }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(Array(steps.enumerated()), id: \.offset) { item in
                        Label {
                            Text(item.element)
                                .fixedSize(horizontal: false, vertical: true)
                        } icon: {
                            Image(systemName: "\(item.offset + 1).circle.fill")
                        }
                    }
                } footer: {
                    Text(T("widgets.lock") + (WatchDelivery.isIncluded ? "\n\n" + T("devsync.watch") : ""))
                }
            }
            .navigationTitle(T("widgets.how"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("weekly.how.close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Siri und Kurzbefehle: welche Sätze es gibt, dazu der Knopf in die Kurzbefehle-App.
struct ShortcutsInfo: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("siri.text"))
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            Label(T("siri.scan"), systemImage: "camera")
                .font(.subheadline.weight(.semibold))
            Label(T("siri.today"), systemImage: "house")
                .font(.subheadline.weight(.semibold))
            ShortcutsLink()
                .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 6)
    }
}
