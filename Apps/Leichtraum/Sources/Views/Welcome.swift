import SwiftUI
import PhotoCore

/// Erste Seite: Der geschaffte Schrankboden verblasst gerade aus dem Foto. Danach folgen die zwei Fragen.
struct WelcomePage: View {
    static let key = "leichtraum.welcomed"

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onNext: () -> Void
    @State private var floor: Double = 1

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let image = Demo.image(.wardrobeBefore) {
                    VStack(spacing: 0) {
                        PhotoSlice(image: image, top: 0, height: 0.757)
                        PhotoSlice(image: image, top: 0.757, height: 0.243).opacity(floor)
                    }
                    .overlay(alignment: .topTrailing) { PhotoTag(text: T("example")).padding(12) }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("welcome.photo.a11y"))
                }
                PageTitle(text: T("q.welcome.title")).padding(.horizontal, Style.gutter).padding(.top, 14)
                Text(T("q.welcome.sub")).font(.body).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 10)
                    .padding(.bottom, 28)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .leichtPage()
        .bottomArea {
            Button(CoreText.current("common.continue"), action: onNext).buttonStyle(.yellow)
        }
        .onAppear {
            if reduceMotion { floor = 0.2 } else { withAnimation(.easeInOut(duration: 0.9).delay(0.7)) { floor = 0.2 } }
        }
    }
}

/// Unter den Fragen: der Weg zum ersten Plan als drei blasse Fächer. Beantwortetes trägt Haken und die eigene Antwort.
struct QuestionShelves: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Stand des Kerns: bei welcher Frage der Mensch ist und was er geantwortet hat.
    @AppStorage("core.onboarding.index") private var index = 0
    @AppStorage("core.onboarding.answers") private var stored = Data()

    /// Auf kleinen iPhones und in größter Schrift gehört der Platz den Antworten.
    private var fits: Bool { !typeSize.isAccessibilitySize && UIScreen.main.bounds.height >= 800 }

    var body: some View {
        let goal = answeredGoal
        if fits {
            VStack(spacing: 2) {
                PaleShelf(name: T("me.why"), value: goal, isDone: goal != nil)
                PaleShelf(name: T("profile.session"))
                PaleShelf(name: T("progress.j.photo"))
            }
            .padding(.bottom, 8)
            .background(Style.page, ignoresSafeAreaEdges: .bottom)
        }
    }

    private var answeredGoal: String? {
        #if DEBUG
        // Nur für Bildschirmfotos: `-shotQuestion 1` überspringt die erste Antwort.
        if UserDefaults.standard.integer(forKey: "shotQuestion") > 0 { return AppRecipe.goalText("space") }
        #endif
        guard index > 0, !stored.isEmpty, let goal = OnboardingStore.load()["goal"] else { return nil }
        return AppRecipe.goalText(goal)
    }
}

/// Nach den Fragen: so läuft es ab, dazu der Satz, was übertragen wird.
struct PlanIntroView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    @State private var showsPrivacy = false

    private var minutes: Int { answers.int("minutes") ?? 15 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("intro.title")).padding(.top, 20)
                Text(T("intro.example")).font(.body).foregroundStyle(Style.mute).padding(.top, 8).padding(.bottom, 12)
                step(T("intro.s1"), T("intro.s1.d")) { slice(height: 1) }
                step(T("intro.s2"), T("intro.s2.d")) { ItemThumb(image: photo, box: Self.bag, side: 72, highlights: true) }
                step(T("intro.s3", minutes), T("intro.s3.d")) { ItemThumb(image: photo, box: Self.floor, side: 72) }
                step(T("intro.s4"), T("intro.s4.d")) { doneCloset }
                Text(T("intro.note")).font(.footnote).foregroundStyle(Style.mute).padding(.top, 16)
                // Der volle Wortlaut steht einen Tipp tiefer und noch einmal vor dem ersten Foto.
                Button { showsPrivacy = true } label: {
                    Text(T("intro.note.more")).font(.footnote.weight(.semibold)).foregroundStyle(Style.ink).underline()
                        .multilineTextAlignment(.leading)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.bottom, 12)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Style.gutter)
        }
        .leichtPage()
        .bottomArea { Button(T("intro.cta"), action: onContinue).buttonStyle(.yellow) }
        .sheet(isPresented: $showsPrivacy) { NavigationStack { ConsentPage(isSheet: true) }.tint(Style.ink) }
    }

    // MARK: Der Beispiel-Schrank zeigt jeden Schritt

    private static let bag = PhotoBox(left: 0.35, top: 0.763, width: 0.108, height: 0.177)
    private static let floor = PhotoBox(left: 0.02, top: 0.76, width: 0.6, height: 0.22)

    private var photo: UIImage? { Demo.image(.wardrobeBefore) }

    @ViewBuilder
    private func slice(height: Double) -> some View {
        if let photo { PhotoSlice(image: photo, height: height).frame(width: 72) }
    }

    /// Derselbe Schrank, der Boden ist schon ein leeres Fach.
    private var doneCloset: some View {
        VStack(spacing: 1) {
            slice(height: 0.757)
            Image(systemName: "checkmark").font(.system(size: 11, weight: .semibold)).foregroundStyle(Style.ink)
                .frame(width: 72, height: 21)
                .background(Style.soft)
        }
    }

    private func step<Picture: View>(_ title: String, _ detail: String, @ViewBuilder picture: () -> Picture) -> some View {
        let shape = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 16))
        return shape {
            picture().accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                Text(detail).font(.subheadline).foregroundStyle(Style.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
