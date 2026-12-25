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
            }
        }
        .onChange(of: stage, initial: true) { _, new in
            // „Fragebogen neu beantworten“ und „Alles löschen“ beginnen wieder hier.
            if new != 0 { seen = false }
        }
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
        out[.iron] = PlatePhotos.sample("demo-curry")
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
