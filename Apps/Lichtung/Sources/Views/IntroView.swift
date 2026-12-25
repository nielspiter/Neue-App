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

/// Begrüßung in der Formensprache der App: Seite 1 zeigt an einem Beispiel, wie ein Auszug aussieht, Seite 2 fragt nach dem Ziel (es
/// bestimmt den Hauptknopf des Starts). Ersetzt die Seiten des Kerns, deren Titelhöhe und Knopfform nicht zum Rest passen.
struct IntroView: View {
    @Environment(CoreServices.self) private var core
    @State private var page = UserDefaults.standard.integer(forKey: "shotQuestion")
    let onFinish: () -> Void

    private let goals = ["space", "screenshots", "series", "videos"]

    var body: some View {
        Group {
            if page == 0 { welcome } else { goal }
        }
        .task { await core.purchases.loadProducts() }
    }

    private var welcome: some View {
        let next = Button { withAnimation(.easeOut(duration: 0.2)) { page = 1 } } label: {
            Text(T("access.continue")).frame(maxWidth: .infinity)
        }
        .buttonStyle(LButtonStyle())
        .accessibilityIdentifier("intro.next")

        return StatementPage(title: T("q.welcome.title"), allowsBack: false, foot: AnyView(next)) {
            Text(T("q.welcome.sub")).textRole(.body).foregroundStyle(LStyle.sub).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            Text(T("intro.example")).textRole(.note).foregroundStyle(LStyle.mute).padding(.top, 28).padding(.bottom, 10)
            DashRule()
            example(DemoLook(head: "OS 211 VIE-BER"), T("demo.boarding"), T("why.boardingPass", Fmt.dayMonth(DemoLibrary.date(2026, 11, 3))), 2_100_000)
            example(DemoLook(palette: 5), AreaKind.series.title, T("intro.series"), 49_000_000)
            example(DemoLook(palette: 3), AreaKind.duplicates.title, T("dups.bar"), 13_900_000)
            DashRule().padding(.top, 6)
            TotalRow(title: T("intro.total"), value: Fmt.bytes(65_000_000), note: T("intro.confirm")).padding(.top, 14)
        }
    }

    private func example(_ look: DemoLook, _ title: String, _ why: String, _ bytes: Int64) -> some View {
        HStack(spacing: 12) {
            DemoThumb(look: look).frame(width: 50, height: 64).lEdge(radius: 6).accessibilityHidden(true)
            LedgerRow(title: title, value: Fmt.bytes(bytes), note: why, minHeight: 68)
        }
        .padding(.top, 6)
    }

    private var goal: some View {
        StatementPage(title: T("q.goal.title"), allowsBack: false, foot: AnyView(price)) {
            Text(T("intro.goal.sub")).textRole(.body).foregroundStyle(LStyle.sub).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            VStack(spacing: 0) {
                ForEach(goals, id: \.self) { id in
                    DashRule()
                    Button { choose(id) } label: {
                        HStack(spacing: 14) {
                            GoalPicture(goal: id).frame(width: 76, height: 60).accessibilityHidden(true)
                            Text(T("q.goal.\(id)")).textRole(.body).foregroundStyle(LStyle.fg).multilineTextAlignment(.leading)
                            Spacer(minLength: 8)
                            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(LStyle.chevron).accessibilityHidden(true)
                        }
                        .frame(minHeight: 84)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("intro.goal.\(id)")
                }
                DashRule()
            }
            .padding(.top, 20)
        }
    }

    /// Der Preis steht schon hier, nicht erst später (Messlatte A2), und nur, wenn Apple ihn geliefert hat.
    private var price: some View {
        Text(priceText).textRole(.note).foregroundStyle(LStyle.mute).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var priceText: String {
        guard let yearly = core.purchases.yearly else { return T("kern.price.unknown") }
        let year = CoreText.current("period.year"), days = core.purchases.trialDays(for: yearly)
        return days > 0 ? T("kern.price.trial", yearly.displayPrice, year, days) : T("kern.price", yearly.displayPrice, year)
    }

    private func choose(_ id: String) {
        var answers = OnboardingStore.load()
        answers["goal"] = id
        OnboardingStore.save(answers)
        onFinish()
    }
}

/// Zu jedem Ziel ein kleines Bild von dem, was stört.
private struct GoalPicture: View {
    let goal: String

    var body: some View {
        switch goal {
        case "space":
            // Der Balken des Starts, fast voll.
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 2) {
                    Rectangle().fill(LStyle.step(0)).frame(width: 34)
                    Rectangle().fill(LStyle.step(1)).frame(width: 22)
                    Rectangle().fill(LStyle.step(2)).frame(width: 11)
                    Rectangle().fill(LStyle.tint)
                }
                .frame(height: 14)
                .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
                DoubleRule()
            }
        case "screenshots":
            ZStack {
                tile(DemoLook(head: "WETTER"), 34, 52).offset(x: -21)
                tile(DemoLook(head: "KARTE"), 34, 52).offset(x: 21)
                tile(DemoLook(head: "OS 211 VIE-BER"), 40, 58)
            }
        case "series":
            HStack(spacing: 3) {
                tile(DemoLook(palette: 5), 36, 58)
                VStack(spacing: 3) {
                    tile(DemoLook(palette: 5, flaw: .blurry), 36, 27.5).fadedAway(true)
                    tile(DemoLook(palette: 5, flaw: .tooDark), 36, 27.5).fadedAway(true)
                }
            }
        default:
            tile(DemoLook(palette: 6), 76, 57)
                .overlay {
                    Image(systemName: "play.fill").font(.system(size: 15)).foregroundStyle(Color.white).shadow(radius: 3)
                }
        }
    }

    private func tile(_ look: DemoLook, _ width: CGFloat, _ height: CGFloat) -> some View {
        DemoThumb(look: look).frame(width: width, height: height).lEdge(radius: 5)
    }
}
