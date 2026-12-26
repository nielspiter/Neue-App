import SwiftUI
import PhotoCore

extension CheckStatus {
    /// Wort am Satzanfang („Fraglich“).
    var headline: String { shortWord.prefix(1).uppercased() + shortWord.dropFirst() }
}

extension Check {
    /// Hersteller gefragt, Antwort noch nicht eingetragen.
    var waitsForAnswer: Bool { askedMakerAt != nil && !makerAnswered }
    /// Nur der Produktname, für enge Zeilen.
    var shortName: String { productName.isEmpty ? T("product.unknown") : productName }
}

/// Zeichen der Stufe: Fragezeichen auf Gelb, Kreuz auf Rot, Haken ohne Farbe.
struct VerdictGlyph: View {
    let verdict: Verdict
    var size: CGFloat = 18

    var body: some View {
        Image(systemName: verdict.symbol)
            .symbolRenderingMode(.palette)
            .foregroundStyle(verdict == .fits ? ZKStyle.ink : ZKStyle.onMark, verdict == .fits ? ZKStyle.soft : verdict.stroke)
            .font(.system(size: ZKStyle.scaled(size) * 0.92))
            .accessibilityHidden(true)
    }
}

/// Zeichen und Wort einer Stufe. Der günstige Fall heißt „nichts Fragliches“, nie pauschal „passt“ (A12).
struct VerdictMark: View {
    let verdict: Verdict
    var text: String?
    var size: CGFloat = 15

    var body: some View {
        HStack(spacing: 6) {
            VerdictGlyph(verdict: verdict, size: size + 3)
            Text(text ?? verdict.word).font(ZKStyle.text(size, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Zustand eines Produkts in Listen; überall dasselbe Wort. „Unvollständig“ hat kein Zeichen, weil es kein Urteil ist.
struct StatusMark: View {
    let status: CheckStatus
    /// Zusatz hinter dem Wort, z. B. „gefragt“.
    var extra: String?
    var size: CGFloat = 15

    var body: some View {
        let word = [status.shortWord, extra].compactMap { $0 }.joined(separator: ", ")
        if status == .incomplete {
            Text(word).font(ZKStyle.text(size, weight: .semibold)).foregroundStyle(ZKStyle.ink)
        } else {
            VerdictMark(verdict: status.tone, text: word, size: size)
        }
    }
}

/// Einstufung je Ernährungsweise in einer Erklärung.
struct DietMark: View {
    let diet: Diet
    let verdict: Verdict

    var body: some View { VerdictMark(verdict: verdict, text: "\(diet.title): \(verdict.word)") }
}

/// Zeile „Siegel gesehen“ (P5): nie eine eigene Bestätigung.
struct SealRow: View {
    let seal: Seal

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("seal.seen", seal.label)).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.ink)
            Text(T("seal.hint")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Eine Zeile für ein geprüftes Produkt (Start und Verlauf): links das eigene Foto, daneben Name und Zustand, darunter die Liste mit
/// dem Auffälligen zuerst.
struct CheckLine: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let check: Check
    let profile: DietProfile

    var body: some View {
        let status = Rules.status(check, profile: profile)
        let reading = check.reading ?? LabelReading.empty
        let results = Rules.results(for: reading, overrides: check.overrides, profile: profile)
        // Größte Schrift: Das Foto steht über dem Namen, damit der Text die ganze Breite behält.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        layout {
            ProductThumb(data: check.photo, size: 60)
            VStack(alignment: .leading, spacing: 4) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        name.lineLimit(1).fixedSize()
                        Spacer(minLength: 0)
                        StatusMark(status: status, extra: extra(status)).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        name.lineLimit(2).multilineTextAlignment(.leading)
                        StatusMark(status: status, extra: extra(status))
                    }
                }
                if !results.isEmpty { MarkedText(short: results, incomplete: status == .incomplete, budget: 44) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(status, results))
        .accessibilityAddTraits(.isButton)
    }

    private var name: some View {
        Text(check.shortName).font(ZKStyle.text(17, weight: .semibold)).foregroundStyle(ZKStyle.ink)
    }

    private func extra(_ status: CheckStatus) -> String? {
        status == .unclear && check.waitsForAnswer ? T("shelf.asked") : nil
    }

    private func spoken(_ status: CheckStatus, _ results: [IngredientResult]) -> String {
        var parts = [check.displayName, status.word, check.date.dayMonth]
        if check.waitsForAnswer { parts.append(T("shelf.asked")) }
        if check.makerAnswered { parts.append(T("shelf.answered")) }
        if check.onShelf { parts.append(T("shelf.kept")) }
        return (parts + results.filter { $0.worst != .fits }.map(\.listLabel)).joined(separator: ", ")
    }
}

/// Abschnittstitel in ruhiger, normaler Schreibweise.
struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(ZKStyle.text(20, weight: .semibold)).foregroundStyle(ZKStyle.ink)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kopf jeder Hauptseite: Der Titel steht überall auf derselben Höhe und am selben Rand, rechts höchstens zwei Knöpfe.
struct ZKPageHead<Trailing: View>: View {
    let title: String
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 8) {
            Text(title).font(ZKStyle.head(34)).foregroundStyle(ZKStyle.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            trailing()
        }
        .frame(minHeight: 44)
        .padding(.horizontal, ZKStyle.margin)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(ZKStyle.page, ignoresSafeAreaEdges: .top)
    }
}

extension View {
    /// Setzt den Seitenkopf fest über den rollenden Inhalt; die Navigationsleiste der Seite bleibt dafür ausgeblendet.
    func zkPageHead<Trailing: View>(_ title: String, @ViewBuilder trailing: @escaping () -> Trailing) -> some View {
        safeAreaInset(edge: .top, spacing: 0) { ZKPageHead(title: title, trailing: trailing) }
    }

    func zkPageHead(_ title: String) -> some View { zkPageHead(title) { EmptyView() } }
}

/// Vorschaubild eines geprüften Produkts.
struct ProductThumb: View {
    let data: Data?
    var size: CGFloat = 52

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill().background(ZKStyle.tile)
            } else {
                ZStack {
                    ZKStyle.soft
                    Image(systemName: "text.alignleft").foregroundStyle(ZKStyle.mute)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        // Fotos auf weißem Grund behalten so ihre Kante.
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(ZKStyle.line, lineWidth: 1))
        .accessibilityHidden(true)
    }
}
