import SwiftUI
import PhotoCore

/// Die zwei Fragen nach der Begrüßung. Erste Frage: eine Fläche, in Stücke gebrochen, je Stück ein Allergen; alle 14 stehen ohne
/// Rollen da. Zweite Frage: Fläche und Krümel zeigen je Antwort, wie „Spuren von“ zählt.
struct QuestionsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Derselbe Merker wie im Kern: Wer die App zwischendurch schließt, macht bei seiner Frage weiter.
    @AppStorage("core.onboarding.index") private var savedIndex = 0
    let onFinish: () -> Void

    @State private var answers: OnboardingAnswers
    @State private var index: Int
    @State private var finished = false

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
        let defaults = UserDefaults.standard
        var stored = OnboardingStore.load()
        var start = defaults.integer(forKey: "core.onboarding.index")
        // Nur für Bildschirmfotos: `-shotQuestion 0|1` beginnt bei dieser Frage, mit einer Beispielauswahl.
        if defaults.object(forKey: "shotQuestion") != nil {
            start = defaults.integer(forKey: "shotQuestion")
            if stored["allergens"] == nil { stored["allergens"] = "peanuts,nuts,sesame" }
        }
        _answers = State(initialValue: stored)
        _index = State(initialValue: min(max(start, 0), 1))
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if index == 0 {
                AllergenQuestion(selected: selected, onToggle: toggle, onUnknown: chooseNone, onNext: showSeverity)
            } else {
                SeverityQuestion(chosen: answers["severity"], onChoose: choose)
            }
        }
        // Auf dem iPad bleibt alles in einer lesbaren Spalte.
        .frame(maxWidth: 600)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.page.ignoresSafeArea())
        .foregroundStyle(Palette.ink)
        .tint(Palette.ink)
    }

    private var header: some View {
        ZStack {
            Text(String(format: CoreText.current("onboarding.counter"), index + 1, 2))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.soft)
            HStack {
                if index > 0 {
                    Button {
                        Haptics.tap()
                        go(to: 0)
                    } label: {
                        Image(systemName: "chevron.left").font(.headline).frame(width: 44, height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(CoreText.current("common.back"))
                }
                Spacer(minLength: 0)
            }
        }
        .frame(minHeight: 44)
        .padding(.horizontal, sideMargin - 8)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private var selected: [Allergen] {
        let ids = answers.list("allergens")
        return Allergen.allCases.filter { ids.contains($0.rawValue) }
    }

    private func toggle(_ allergen: Allergen) {
        Haptics.tick()
        let now = selected.contains(allergen) ? selected.filter { $0 != allergen } : selected + [allergen]
        answers["allergens"] = now.isEmpty ? nil : now.map(\.rawValue).joined(separator: ",")
    }

    private func chooseNone() {
        answers["allergens"] = "none"
        showSeverity()
    }

    private func showSeverity() {
        Haptics.tap()
        OnboardingStore.save(answers)
        go(to: 1)
    }

    private func go(to next: Int) {
        savedIndex = next
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { index = next }
    }

    private func choose(_ severity: Severity) {
        guard !finished else { return }
        finished = true
        Haptics.tick()
        answers["severity"] = severity.rawValue
        OnboardingStore.save(answers)
        savedIndex = 0
        // Kurz stehen lassen, damit die eigene Wahl zu sehen ist.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { onFinish() }
    }
}

/// Überschrift und Erklärung einer Frage.
private struct QuestionHead: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Big(title, 34).accessibilityAddTraits(.isHeader)
            Text(text).font(.subheadline).foregroundStyle(Palette.soft)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Was meidest du?

private struct AllergenQuestion: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let selected: [Allergen]
    let onToggle: (Allergen) -> Void
    let onUnknown: () -> Void
    let onNext: () -> Void

    /// Zuletzt angetippt: Dazu stehen Beispiele unter der Fläche.
    @State private var touched: Allergen?

    var body: some View {
        if typeSize.isAccessibilitySize {
            // Größte Schrift: eine Spalte mit Beispielen, die Knöpfe rollen mit.
            Page {
                VStack(alignment: .leading, spacing: 16) {
                    head
                    VStack(spacing: 6) { ForEach(Allergen.allCases) { wideRow($0) } }
                    unknownButton
                }
                .padding(.horizontal, sideMargin)
            } actions: { nextButton }
        } else {
            // Die Stücke werden so hoch, wie Platz ist. Nur auf sehr kleinen iPhones wird gerollt.
            ViewThatFits(in: .vertical) {
                VStack(alignment: .leading, spacing: 0) {
                    choices
                    Spacer(minLength: 8)
                    nextButton.padding(.bottom, 12)
                }
                .padding(.horizontal, sideMargin)
                Page { choices.padding(.horizontal, sideMargin) } actions: { nextButton }
            }
        }
    }

    private var choices: some View {
        VStack(alignment: .leading, spacing: 0) {
            head.padding(.bottom, 16)
            BrokenPlane(selected: selected) { allergen in
                touched = allergen
                onToggle(allergen)
            }
            .layoutPriority(1)
            examples.padding(.top, 10)
            unknownButton
        }
        .layoutPriority(1)
    }

    private var head: some View { QuestionHead(title: T("q.allergens.title"), text: T("q.allergens.sub")) }

    private var examples: some View {
        Text(touched.map { T("q.allergens.example", $0.title, $0.examples) } ?? T("q.allergens.hint"))
            .font(.subheadline)
            .foregroundStyle(touched == nil ? Palette.soft : Palette.ink)
            .lineLimit(2, reservesSpace: true)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            // VoiceOver liest die Beispiele schon am Stück selbst.
            .accessibilityHidden(true)
    }

    private var unknownButton: some View {
        Button(T("q.allergens.none"), action: onUnknown).buttonStyle(.textLink)
    }

    private var nextButton: some View {
        Button(T("welcome.next"), action: onNext).buttonStyle(.ink).disabled(selected.isEmpty)
    }

    private func wideRow(_ allergen: Allergen) -> some View {
        let on = selected.contains(allergen)
        return Button { onToggle(allergen) } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(allergen.title).font(.body.weight(.semibold))
                Text(allergen.examples).font(.footnote)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(on ? Palette.onInk : Palette.ink)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(on ? Palette.ink : Palette.quiet)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Eine Fläche in 14 Bruchstücken, je Stück ein Allergen. Gewählte Stücke sind schwarz: Beere bleibt den Treffern vorbehalten.
private struct BrokenPlane: View {
    let selected: [Allergen]
    let onTap: (Allergen) -> Void

    private let rows = (Allergen.allCases.count + 1) / 2

    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: 0) {
                    piece(row: row, column: 0)
                    piece(row: row, column: 1)
                }
            }
        }
    }

    @ViewBuilder
    private func piece(row: Int, column: Int) -> some View {
        let all = Allergen.allCases
        let position = row * 2 + column
        if position < all.count {
            let allergen = all[position]
            let on = selected.contains(allergen)
            Button { onTap(allergen) } label: {
                Text(allergen.short)
                    .font(.body.weight(on ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(on ? Palette.onInk : Palette.ink)
                    .padding(.leading, column == 0 ? 16 : 34)
                    .padding(.trailing, column == 0 ? 26 : 8)
                    .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 58, alignment: .leading)
                    .background(Shard(row: row, column: column, rows: rows).fill(on ? Palette.ink : Palette.quiet))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(allergen.title)
            .accessibilityHint(allergen.examples)
            .accessibilityAddTraits(on ? .isSelected : [])
        } else {
            Color.clear
        }
    }
}

/// Ein Stück der gebrochenen Fläche. Nachbarn teilen sich dieselben verschobenen Ecken, darum bleibt die Fuge gleich breit.
private struct Shard: Shape {
    let row: Int
    let column: Int
    let rows: Int

    /// Verschiebung der Ecken auf einer Linie zwischen zwei Reihen: die Mitte seitlich, alle drei nach oben oder unten.
    private func shift(line: Int) -> (x: CGFloat, y: [CGFloat]) {
        var dice = Crumbs.Dice(state: UInt32(line * 97 + 6))
        let x = (dice.roll() - 0.5) * 40
        let y = (0..<3).map { _ in (dice.roll() - 0.5) * 16 }
        // Oben und unten bleibt die Fläche gerade.
        return line == 0 || line == rows ? (x, [0, 0, 0]) : (x, y)
    }

    func path(in rect: CGRect) -> Path {
        let top = shift(line: row)
        let bottom = shift(line: row + 1)
        let gap: CGFloat = 1.6
        let isLeft = column == 0
        let topLeft = CGPoint(x: rect.minX + (isLeft ? 0 : top.x + gap), y: rect.minY + top.y[column] + gap)
        let topRight = CGPoint(x: rect.maxX + (isLeft ? top.x - gap : 0), y: rect.minY + top.y[column + 1] + gap)
        let bottomRight = CGPoint(x: rect.maxX + (isLeft ? bottom.x - gap : 0), y: rect.maxY + bottom.y[column + 1] - gap)
        let bottomLeft = CGPoint(x: rect.minX + (isLeft ? 0 : bottom.x + gap), y: rect.maxY + bottom.y[column] - gap)
        var path = Path()
        path.addLines([topLeft, topRight, bottomRight, bottomLeft])
        path.closeSubpath()
        return path
    }
}

// MARK: - Wie stark?

private struct SeverityQuestion: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    let chosen: String?
    let onChoose: (Severity) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    QuestionHead(title: T("q.severity.title"), text: T("q.severity.sub")).padding(.bottom, 16)
                    ForEach(Severity.allCases) { row($0) }
                    if typeSize.isAccessibilitySize { price.padding(.top, 16) }
                }
                .padding(.horizontal, sideMargin)
                .padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            if !typeSize.isAccessibilitySize {
                price.padding(.horizontal, sideMargin).padding(.top, 8).padding(.bottom, 12)
            }
        }
    }

    private func row(_ severity: Severity) -> some View {
        VStack(spacing: 0) {
            HairLine()
            Button { onChoose(severity) } label: {
                HStack(spacing: 18) {
                    if !typeSize.isAccessibilitySize { SeveritySign(tracesCount: severity.tracesMatter) }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(severity.title).font(.title2.weight(.semibold))
                        Text(severity.subtitle).font(.subheadline).foregroundStyle(Palette.soft)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 18)
                .background(chosen == severity.rawValue ? Palette.quiet : Color.clear)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(chosen == severity.rawValue ? .isSelected : [])
        }
    }

    /// Der Preis steht schon hier, nicht erst nach dem Fragebogen (Messlatte A2). Wortlaut des Kerns.
    @ViewBuilder
    private var price: some View {
        if !core.purchases.hasAccess {
            Text(priceText)
                .font(.footnote)
                .foregroundStyle(Palette.soft)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var priceText: String {
        let purchases = core.purchases
        let free = core.gate.freeScans
        if let yearly = purchases.yearly {
            return offer(free, yearly.displayPrice, "period.year", purchases.trialDays(for: yearly))
        }
        if let monthly = purchases.monthly {
            return offer(free, monthly.displayPrice, "period.month", purchases.trialDays(for: monthly))
        }
        #if DEBUG
        // Bildschirmfotos: Apple liefert im Simulator keinen Preis, dann steht der geplante Beispielpreis da.
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let sample = purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR"))
            return offer(free, sample, "period.year", purchases.config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), free)
    }

    private func offer(_ free: Int, _ price: String, _ period: String, _ trial: Int) -> String {
        let name = CoreText.current(period)
        return trial > 0
            ? String(format: CoreText.current("onboarding.price.trial"), free, price, name, trial)
            : String(format: CoreText.current("onboarding.price"), free, price, name)
    }
}
