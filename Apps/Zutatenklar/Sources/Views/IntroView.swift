import SwiftUI
import PhotoCore

/// Erste Seite der App: die Frage, um die es geht, und ein echtes Beispiel im Leuchtstift. Liegt vor den Fragen des Kerns.
struct IntroView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let onNext: () -> Void

    nonisolated static let storageKey = "zutatenklar.intro"
    /// Nur vor der ersten Frage und nur, solange der Einstieg nicht gesehen wurde.
    nonisolated static func isDue(stage: Int, seen: Bool) -> Bool { stage == 0 && !seen }

    /// Das Beispiel gilt für Halal in üblicher Auslegung und kommt aus derselben Rechnung wie jedes Ergebnis.
    static let exampleProfile = DietProfile(diets: [.halal], strictness: .normal)

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile): Titel, Foto und Wort etwas kleiner, damit nichts angeschnitten ist.
            if !big && geo.size.height < 700 { smallPage } else { page }
        }
        .background(ZKStyle.page.ignoresSafeArea())
    }

    private var smallPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                title(34).padding(.horizontal, ZKStyle.margin).padding(.top, 12)
                text.padding(.horizontal, ZKStyle.margin).padding(.top, 10)
                example(small: true).padding(.horizontal, ZKStyle.margin).padding(.top, 14)
            }
            footer.padding(.horizontal, ZKStyle.margin).padding(.vertical, 8)
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                title(40)
                text.padding(.top, 14)
                example(small: false).padding(.top, 24)
                // Größte Schrift: Der Preis läuft mit, der Knopf bleibt unten stehen.
                if big { price.padding(.top, 24) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .padding(.horizontal, ZKStyle.margin)
            .padding(.top, 24)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            footer.padding(.horizontal, ZKStyle.margin).padding(.top, 8).padding(.bottom, 8).background(ZKStyle.page)
        }
    }

    private func title(_ size: CGFloat) -> some View {
        Text(T("intro.title")).font(.system(size: ZKStyle.fitting(T("intro.title"), size: size, largest: 60, width: ZKStyle.contentWidth), weight: .semibold))
            .tracking(-1).foregroundStyle(ZKStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var text: some View {
        Text(T("intro.text")).font(ZKStyle.text(19)).foregroundStyle(ZKStyle.ink).lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 14) {
            if !big { price }
            Button(T("common.next"), action: onNext)
                .buttonStyle(ZKBlockButtonStyle())
                .accessibilityIdentifier("intro.next")
        }
    }

    private var price: some View {
        Text(T("plan.price.line", AppRecipe.freeScans)).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private func example(small: Bool) -> some View {
        if let demo = DemoData.reading() {
            let results = Rules.results(for: demo, overrides: [:], profile: Self.exampleProfile)
            if let main = HomeSpot.bigItem(results) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("mark.example", demo.product.name, Self.exampleProfile.diets.map(\.title).joined(separator: ", ")))
                        .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).fixedSize(horizontal: false, vertical: true)
                    if !big {
                        LabelPhoto(verdict: main.worst, spoken: spoken(results, main: main),
                                   lines: small ? 5 : nil).padding(.top, 10)
                    }
                    MarkerHero(title: main.ingredient.printed, field: main.field, verdict: main.worst, size: big ? 62 : small ? 46 : 54).padding(.top, 12)
                }
            }
        }
    }

    private func spoken(_ results: [IngredientResult], main: IngredientResult) -> String {
        let shown = [main] + Self.others(results, besides: main)
        return shown.map(\.ingredient.printed).joined(separator: ", ")
    }

    /// Ein paar weitere Zutaten derselben Packung: drei unauffällige und die, bei der die Auslegungen auseinandergehen.
    static func others(_ results: [IngredientResult], besides main: IngredientResult) -> [IngredientResult] {
        let plain = results.filter { $0.worst == .fits }
        let disputed = results.first { $0.worst != .fits && $0.disputed && $0.index != main.index }
        return Array(plain.prefix(3)) + [disputed].compactMap { $0 }
    }
}

/// Die Zutatenliste auf der Beispiel-Packung, der Strich genau auf dem gedruckten Wort „Gelatine“ (Einstieg, Prüfprofil, Bezahlseite).
struct LabelPhoto: View {
    /// Stufe der Gelatine; ohne Auffälligkeit bleibt das Foto ohne Strich.
    let verdict: Verdict
    /// Für VoiceOver; `nil`, wenn dieselben Zutaten direkt darunter als Text stehen.
    var spoken: String?
    /// Zeigt nur einen Teil des Fotos rund um die markierte Zeile, die in jeder Sprache in der Mitte liegt; `nil` = ganz.
    var lines: Int?

    /// Höhe für so viele ganze Zeilen um die markierte. Das Foto zeigt neun, beides mit etwas Luft (`ROWS` in `tools/make_demo_photos.py`).
    private var height: CGFloat? {
        guard let lines, let size = DemoData.labelPhoto()?.image.size, size.width > 0 else { return nil }
        let full = ZKStyle.contentWidth * size.height / size.width
        return full * (CGFloat(lines) + 0.48) / 9.05
    }

    /// So viel rückt das Foto im gekürzten Ausschnitt nach unten: Der Produktname steht etwas abgesetzt und bleibt ganz im Bild.
    /// Bei drei Zeilen steht er nicht im Bild.
    private var lift: CGFloat { lines == 5 ? (height ?? 0) * 0.16 / 5.48 : 0 }

    var body: some View {
        if let photo = DemoData.labelPhoto() {
            Image(uiImage: photo.image).resizable().scaledToFit()
                .overlay {
                    GeometryReader { geo in
                        if verdict != .fits { stroke(photo.mark, angle: photo.angle, size: geo.size) }
                    }
                }
                .compositingGroup()
                .fixedSize(horizontal: false, vertical: true)
                .offset(y: lift)
                .frame(height: height, alignment: .center)
                .clipShape(RoundedRectangle(cornerRadius: ZKStyle.corner, style: .continuous))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken ?? "")
                .accessibilityAddTraits(.isImage)
                .accessibilityHidden(spoken == nil)
        }
    }

    private func stroke(_ mark: CGRect, angle: Double, size: CGSize) -> some View {
        let height = mark.height * size.height
        let printed = CGRect(x: mark.minX * size.width, y: mark.minY * size.height, width: mark.width * size.width, height: height)
        let word = printed.insetBy(dx: -height * 0.18, dy: -height * 0.16)
        return MarkerBand(verdict: verdict)
            .frame(width: word.width, height: word.height)
            .rotationEffect(.degrees(angle))
            .offset(x: word.minX, y: word.minY)
            .compositingGroup()
            .blendMode(.multiply)
    }
}
