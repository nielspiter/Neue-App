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

/// Nach den Fragen: so läuft es ab, dazu der Satz, was übertragen wird.
struct PlanIntroView: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    private var minutes: Int { answers.int("minutes") ?? 15 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(text: T("intro.title")).padding(.top, 20)
                Text(T("intro.sub", minutes)).font(.body).foregroundStyle(Style.mute).padding(.top, 8).padding(.bottom, 16)
                step(1, T("intro.s1"), T("intro.s1.d"))
                Hairline()
                step(2, T("intro.s2"), T("intro.s2.d"))
                Hairline()
                step(3, T("intro.s3", minutes), T("intro.s3.d"))
                Hairline()
                step(4, T("intro.s4"), T("intro.s4.d"))
                Text(T("intro.note")).font(.footnote).foregroundStyle(Style.mute).padding(.vertical, 20)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Style.gutter)
        }
        .leichtPage()
        .bottomArea { Button(T("intro.cta"), action: onContinue).buttonStyle(.yellow) }
    }

    private func step(_ number: Int, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text("\(number)").font(.body.weight(.semibold)).foregroundStyle(Style.mute).monospacedDigit()
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                Text(detail).font(.subheadline).foregroundStyle(Style.mute)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }
}
