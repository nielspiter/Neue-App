import SwiftUI
import PhotoCore

/// Vor dem Fragebogen: der Teller, um den sich alles dreht, mit einem leeren Platz. Danach übernimmt der Kern.
struct AppEntry<Content: View>: View {
    /// Schlüssel des Kerns: 0 = Fragebogen, 1 = Ziele, 2 = fertig.
    @AppStorage("core.stage") private var stage = 0
    @AppStorage("gruen.welcomeSeen") private var seen = false
    @ViewBuilder var content: () -> Content

    /// Wer schon mitten im Fragebogen war oder eine bestimmte Frage fotografiert, landet dort und nicht wieder am Anfang.
    private var isMidway: Bool {
        UserDefaults.standard.integer(forKey: "core.onboarding.index") > 0 || UserDefaults.standard.object(forKey: "shotQuestion") != nil
    }

    var body: some View {
        Group {
            if stage == 0, !seen, !isMidway {
                WelcomeView { withAnimation(.easeInOut) { seen = true } }
            } else {
                content()
                    // Der Teller begleitet die Fragen: Jede Antwort bestimmt ein Feld.
                    .safeAreaInset(edge: .top, spacing: 0) {
                        if stage == 0 { AnswerPlate() }
                    }
            }
        }
        .onChange(of: stage, initial: true) { _, new in
            // „Fragebogen neu beantworten“ und „Alles löschen“ beginnen wieder hier.
            if new != 0 { seen = false }
        }
    }
}

/// Über den Fragen: ein kleiner Teller. Dunkel = der Richtwert steht, grau = hängt noch an einer Antwort, grün = deckst du mit
/// einer Ergänzung.
struct AnswerPlate: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Schlüssel des Kerns; er speichert nach jeder Frage zuerst die Antworten, dann die Stelle.
    @AppStorage("core.onboarding.index") private var index = 0

    /// Felder, deren Richtwert schon feststeht. B12 und Jod gelten für alle gleich.
    nonisolated static func settled(_ answers: OnboardingAnswers) -> Set<Nutrient> {
        var out: Set<Nutrient> = [.b12, .iodine]
        let hasAge = answers["birthYear"] != nil
        // Wer das Geschlecht überspringt, bekommt den mittleren Wert.
        if answers["sex"] != nil || hasAge { out.insert(.omega3) }
        if hasAge { out.formUnion([.iron, .calcium]) }
        if answers["weight"] != nil { out.insert(.protein) }
        return out
    }

    nonisolated static func caption(open: Int, covered: Bool, language: String = Bundle.main.preferredLocalizations.first ?? "de") -> String {
        switch open {
        case 0: return T(covered ? "answer.done.green" : "answer.done")
        case 1: return T("answer.one")
        case 4...: return T("answer.start")
        default: return T("answer.many", PlateStory.number(open, language: language).lowercased())
        }
    }

    var body: some View {
        if !typeSize.isAccessibilitySize { strip(after: index) }
    }

    private func strip(after _: Int) -> some View {
        let answers = OnboardingStore.load()
        let settled = Self.settled(answers)
        let covered = Set(answers.list("supplements").compactMap(Supplement.init(rawValue:)).map(\.covers))
        return HStack(spacing: 12) {
            plate(settled: settled, covered: covered)
            Text(Self.caption(open: Nutrient.allCases.count - settled.count, covered: !covered.isEmpty))
                .font(.footnote)
                .foregroundStyle(Gruen.mute)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .padding(.top, 6)
        .background(Gruen.page, ignoresSafeAreaEdges: .top)
        .accessibilityElement(children: .combine)
    }

    private func plate(settled: Set<Nutrient>, covered: Set<Nutrient>) -> some View {
        ZStack {
            Circle().fill(Gruen.soft)
            Circle().strokeBorder(Gruen.quiet, lineWidth: 1.3)
            ForEach(Array(Nutrient.plateOrder.enumerated()), id: \.element) { place, nutrient in
                PlateWedge(index: place, gap: 2, corner: 2)
                    .fill(covered.contains(nutrient) ? Gruen.green : settled.contains(nutrient) ? Gruen.ink : Gruen.hole)
            }
            .padding(4)
        }
        .frame(width: 44, height: 44)
        .accessibilityHidden(true)
    }
}

struct WelcomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onContinue: () -> Void

    private static let fields: [Nutrient: PlateField] = {
        let photo = PlateField(level: 2, source: .photo(UUID()))
        return [
            .iron: photo, .protein: photo, .calcium: PlateField(level: 1, source: .photo(UUID())),
            .b12: PlateField(level: 2, source: .own), .omega3: PlateField(level: 2, source: .own), .iodine: .empty
        ]
    }()

    private var pictures: [Nutrient: UIImage] {
        var out: [Nutrient: UIImage] = [:]
        out[.iron] = PlatePhotos.sample("demo-bowl")
        out[.protein] = PlatePhotos.sample("demo-tofu")
        out[.calcium] = out[.protein]
        return out
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if typeSize.isAccessibilitySize {
                    texts
                    plate(150).frame(maxWidth: .infinity).padding(.vertical, 28)
                } else {
                    // Der Teller ist größer als der Bildschirm und läuft oben und seitlich hinaus.
                    Color.clear
                        .frame(height: 440)
                        .overlay(alignment: .bottom) { plate(262) }
                    texts.padding(.top, 38)
                }
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar {
                Button(T("welcome.next"), action: onContinue).buttonStyle(PlateButtonStyle())
            }
        }
        .background(Gruen.page.ignoresSafeArea())
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 9) {
            PageTitle(T("welcome.title"))
            Text(T("welcome.sub")).foregroundStyle(Gruen.ink).fixedSize(horizontal: false, vertical: true)
            SmallPrint(T("welcome.note"))
        }
    }

    private func plate(_ radius: CGFloat) -> some View {
        PlateView(radius: radius, fields: Self.fields, pictures: pictures, gap: radius > 200 ? 7 : 5, plus: [.iodine],
                  plusRadius: radius * 0.1, plusAt: 0.54)
            .overlay {
                Text(Nutrient.iodine.title)
                    .font(.system(size: radius * 0.084, weight: .semibold))
                    .foregroundStyle(Gruen.ink)
                    .offset(x: radius * 0.4, y: radius * 0.43)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("welcome.plate"))
            .accessibilityAddTraits(.isImage)
    }
}
