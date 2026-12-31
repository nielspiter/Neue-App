import SwiftUI
import PhotoCore

/// Stand des Einstiegs, wie ihn der Kern speichert (0 Begrüßung, 1 Fotozugriff, 2 fertig). Der Kern gibt den Schlüssel nicht heraus;
/// `EinstiegTests` prüft, dass er noch stimmt. Ändert er sich, erscheint wieder der Fragebogen des Kerns, verloren geht nichts.
enum IntroStage {
    static let key = "core.stage"
    static let questions = 0
    static let access = 1
    static let done = 2
}

/// Begrüßung: Seite 1 zeigt an drei Beispielen, was gehen kann und warum, mit denselben Zeichen wie überall. Seite 2 fragt nach dem Ziel
/// (es bestimmt den Hauptknopf des Starts).
struct IntroView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var page = UserDefaults.standard.integer(forKey: "shotQuestion")
    let onFinish: () -> Void

    private let goals = ["space", "screenshots", "series", "videos"]
    private var large: Bool { typeSize.isAccessibilitySize }
    /// Die drei Bilder teilen sich den Platz, den der Bildschirm lässt.
    /// Bei Bedienhilfen-Schrift ist das Zeichen größer: Dann braucht auch das kleinste Bild etwas mehr Höhe.
    private var side: CGFloat { LStyle.fitted(118, least: large ? 104 : 84) }

    var body: some View {
        Group {
            if page == 0 { welcome } else { goal }
        }
        .task { await core.purchases.loadProducts() }
    }

    private var welcome: some View {
        let next = VStack(spacing: 12) {
            if !large {
                Text(T("intro.yes")).lFont(.small).foregroundStyle(LStyle.mute).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            Button { withAnimation(.easeOut(duration: 0.2)) { page = 1 } } label: { Text(T("access.continue")).frame(maxWidth: .infinity) }
                .buttonStyle(LButtonStyle())
                .accessibilityIdentifier("intro.next")
        }
        return LPage(title: "", head: .bare, foot: AnyView(next), footRolls: false) {
            Text(T("q.welcome.title")).lFont(.welcome).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("q.welcome.sub")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8).padding(.bottom, 24)
            VStack(alignment: .leading, spacing: large ? 28 : 14) {
                example(T("kind.boardingPass"), T("why.boardingPass", Fmt.dayMonth(DemoLibrary.date(2026, 12, 3))), [.goes]) {
                    if BoardingStub.fits(side) {
                        BoardingStub().pictureEdge(LStyle.thumbRadius, strong: true).verdict(.goes)
                    } else {
                        signed(DemoLook(head: "OS 211 VIE-BER"), .goes)
                    }
                }
                example(T("intro.series.title"), T("intro.series"), [PassMark.stays] + [PassMark](repeating: .goes, count: 6)) {
                    HStack(spacing: 3) {
                        signed(DemoLook(palette: DemoMotif.cake), .stays).frame(width: 112)
                        VStack(spacing: 3) {
                            small(DemoLook(palette: DemoMotif.cake, flaw: .blurry))
                            small(DemoLook(palette: DemoMotif.cake, flaw: .tooDark))
                            small(DemoLook(palette: DemoMotif.cake, flaw: .tooBright))
                        }
                    }
                }
                example(T("intro.copy.title"), T("intro.copy"), [.stays, .goes]) {
                    HStack(spacing: 3) {
                        signed(DemoLook(palette: DemoMotif.bread), .stays)
                        signed(DemoLook(palette: DemoMotif.bread), .goes)
                    }
                }
            }
            // Bei Bedienhilfen-Schrift bleibt nur der Knopf fest stehen, der Satz rollt mit.
            if large { Hint(T("intro.yes")).padding(.top, 28) }
        }
    }

    private func signed(_ look: DemoLook, _ kind: Sign.Kind, variant: Int = 0) -> some View {
        DemoThumb(look: look, variant: variant).pictureEdge(LStyle.thumbRadius, strong: !look.head.isEmpty)
            .verdict(kind)
    }

    private func small(_ look: DemoLook) -> some View {
        DemoThumb(look: look).pictureEdge(5).verdict(.goes, size: 20)
    }

    /// Unter jedem Beispiel sein Strichband: So lernt man es hier, ohne Erklärung.
    private func example<Picture: View>(_ title: String, _ why: String, _ marks: [PassMark], @ViewBuilder picture: () -> Picture) -> some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 18))
        return layout {
            picture().frame(width: 168, height: side).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).lFont(.strong).foregroundStyle(LStyle.fg)
                Text(why).lFont(.small).foregroundStyle(LStyle.mute)
                StrokeBar.small(marks).padding(.top, 6)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var goal: some View {
        LPage(title: "", head: .bare, foot: AnyView(price)) {
            Text(T("q.goal.title")).lFont(.title).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(T("intro.goal.sub")).lFont(.body).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8).padding(.bottom, 20)
            ForEach(goals, id: \.self) { id in
                ThinRule()
                Button { choose(id) } label: { PictureRow(text: T("q.goal.\(id)"), opens: true) { GoalPicture(goal: id) } }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("intro.goal.\(id)")
            }
            ThinRule()
        }
    }

    /// Der Preis steht schon hier, nicht erst später (Messlatte A2), und nur, wenn Apple ihn geliefert hat.
    private var price: some View { Hint(priceText).frame(maxWidth: .infinity, alignment: .leading) }

    private var priceText: String {
        guard let yearly = core.purchases.yearly else { return T("kern.price.unknown") }
        let year = CoreText.current("period.year"), days = core.purchases.trialDays(for: yearly)
        return days > 0 ? T("kern.price.trial", yearly.textPrice, year, days) : T("kern.price", yearly.textPrice, year)
    }

    private func choose(_ id: String) {
        var answers = OnboardingStore.load()
        answers["goal"] = id
        OnboardingStore.save(answers)
        onFinish()
    }
}

/// Die Bordkarte als Kurzfassung für kleine iPhones: Kopf mit Flugnummer, Strecke und Zeiten. Aus der hohen Karte ausgeschnitten wären
/// oben und unten Zeilen halbiert (Gestaltung 28.12.2026, E3).
struct BoardingStub: View {
    /// Unter dieser Höhe passt die hohe Karte nicht mehr bis zu den Zeiten.
    static func fits(_ side: CGFloat) -> Bool { side < 110 }

    @Environment(\.dynamicTypeSize) private var typeSize
    /// Der Papierkorb liegt ganz im blauen Kopf, nie auf „BER“: In großer Schrift ist er 38 Punkt groß und beginnt 7,6 unter der Kante.
    private var header: CGFloat { typeSize.isAccessibilitySize ? 50 : 32 }

    private let ink = Color(red: 0x12 / 255, green: 0x15 / 255, blue: 0x1B / 255)
    private let quiet = Color(red: 0x5E / 255, green: 0x66 / 255, blue: 0x73 / 255)

    var body: some View {
        VStack(spacing: 0) {
            Text("211").font(.custom(LType.strong, fixedSize: 15)).foregroundStyle(Color.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .frame(height: header)
                .background(Color(red: 0x1F / 255, green: 0x3A / 255, blue: 0x5F / 255))
            VStack(spacing: 0) {
                HStack(spacing: 6) {
                    Text("VIE").font(.custom(LType.strong, fixedSize: 19))
                    Spacer(minLength: 0)
                    Image(systemName: "airplane").font(.system(size: 12)).foregroundStyle(quiet)
                    Spacer(minLength: 0)
                    Text("BER").font(.custom(LType.strong, fixedSize: 19))
                }
                .foregroundStyle(ink)
                HStack {
                    Text("06:55")
                    Spacer(minLength: 0)
                    Text("08:10")
                }
                .font(.custom(LType.regular, fixedSize: 12)).foregroundStyle(quiet)
            }
            .lineLimit(1)
            .padding(.horizontal, 12)
            .frame(maxHeight: .infinity)
            .background(Color.white)
        }
    }
}

/// Zu jedem Ziel ein kleines Bild von dem, was stört.
private struct GoalPicture: View {
    let goal: String

    var body: some View {
        switch goal {
        case "space":
            // Das Feld im Kleinen, fast voll.
            HStack(spacing: 2) {
                DemoThumb(look: DemoLook(palette: DemoMotif.beach))
                VStack(spacing: 2) {
                    DemoThumb(look: DemoLook(palette: DemoMotif.market))
                    HStack(spacing: 2) {
                        DemoThumb(look: DemoLook(palette: DemoMotif.snow))
                        LStyle.line
                    }
                }
            }
        case "screenshots":
            HStack(spacing: 2) {
                DemoThumb(look: DemoLook(head: "CHAT"))
                DemoThumb(look: DemoLook(head: "KARTE"))
                DemoThumb(look: DemoLook(head: "NOTIZ"))
            }
        case "series":
            HStack(spacing: 2) {
                DemoThumb(look: DemoLook(palette: DemoMotif.boat)).verdict(.stays, size: 18)
                DemoThumb(look: DemoLook(palette: DemoMotif.boat), variant: 1).verdict(.goes, size: 18)
            }
        default:
            DemoThumb(look: DemoLook(palette: DemoMotif.concert))
                .overlay { Image(systemName: "play.fill").font(.system(size: 17)).foregroundStyle(Color.white).shadow(radius: 3) }
        }
    }
}
