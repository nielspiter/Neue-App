import SwiftUI
import PhotoCore

/// Erste Seite: Was am Boden lag, verschwindet gerade aus dem Foto, der Boden ist frei. Danach folgen die zwei Fragen.
struct WelcomePage: View {
    static let key = "leichtraum.welcomed"

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onNext: () -> Void
    /// 0 = volles Foto, 1 = Boden aufgeräumt.
    @State private var tidied: Double = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let image = Demo.image(.cornerBefore) {
                    PhotoSlice(image: image)
                        .overlay { if let tidy = Demo.floorDone { TidySlice(before: image, tidy: tidy).opacity(tidied) } }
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
            if reduceMotion { tidied = 1 } else { withAnimation(.easeInOut(duration: 0.9).delay(0.7)) { tidied = 1 } }
        }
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
                step(T("intro.s1"), T("intro.s1.d")) { slice }
                step(T("intro.s2"), T("intro.s2.d")) { ItemThumb(image: photo, box: Self.carton, side: 72, cutout: UIImage(named: "ding-karton")) }
                step(T("intro.s3", TimeText.spoken(minutes)), T("intro.s3.d")) { ItemThumb(image: photo, box: Self.floor, side: 72, corner: 0) }
                step(T("intro.s4"), T("intro.s4.d")) { doneCorner }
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

    // MARK: Die Beispiel-Ecke zeigt jeden Schritt

    private static let carton = PhotoBox(left: 0.539, top: 0.629, width: 0.403, height: 0.357)
    private static let floor = PhotoBox(left: 0.12, top: 0.63, width: 0.4, height: 0.3)

    private var photo: UIImage? { Demo.image(.cornerBefore) }

    @ViewBuilder private var slice: some View {
        if let photo { PhotoSlice(image: photo).frame(width: 72) }
    }

    /// Dieselbe Ecke, der Boden ist schon aufgeräumt.
    private var doneCorner: some View {
        slice
            .overlay { if let photo, let tidy = Demo.floorDone { TidySlice(before: photo, tidy: tidy) } }
            .overlay(alignment: .bottom) {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(Style.onYellow)
                    .frame(width: 22, height: 22)
                    .background(.white, in: Circle())
                    .padding(.bottom, 6)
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
