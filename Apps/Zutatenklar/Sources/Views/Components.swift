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

/// Zeichen der Stufe: Fragezeichen auf Gelb, Kreuz auf Rot, Haken ohne Farbe. Unvollständig: drei Punkte auf Gelb, weil noch offen.
struct VerdictGlyph: View {
    let verdict: Verdict
    var size: CGFloat = 18
    /// Eigenes Zeichen statt dem der Stufe.
    var symbol: String?
    /// Auf einem Produktfoto wächst das Zeichen nicht mit der Schrift, sonst verdeckt es das Produkt.
    var grows = true

    var body: some View {
        Image(systemName: symbol ?? verdict.symbol)
            .symbolRenderingMode(.palette)
            .foregroundStyle(verdict == .fits ? ZKStyle.ink : ZKStyle.onMark, verdict == .fits ? ZKStyle.soft : verdict.stroke)
            .font(.system(size: (grows ? ZKStyle.scaled(size) : size) * 0.92))
            .accessibilityHidden(true)
    }
}

/// Zeichen und Wort einer Stufe. Der günstige Fall heißt „nichts Fragliches“, nie pauschal „passt“ (A12).
struct VerdictMark: View {
    let verdict: Verdict
    var text: String?
    var size: CGFloat = 15
    var symbol: String?

    var body: some View {
        HStack(spacing: 6) {
            VerdictGlyph(verdict: verdict, size: size + 3, symbol: symbol)
            Text(text ?? verdict.word).font(ZKStyle.text(size, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Zustand eines Produkts in Listen; überall dasselbe Zeichen und Wort.
struct StatusMark: View {
    let status: CheckStatus
    /// Zusatz hinter dem Wort, z. B. „gefragt“.
    var extra: String?
    var size: CGFloat = 15

    var body: some View {
        let word = [status.shortWord, extra].compactMap { $0 }.joined(separator: ", ")
        VerdictMark(verdict: status.tone, text: word, size: size, symbol: status.symbol)
    }
}

/// Einstufung je Ernährungsweise in einer Erklärung.
struct DietMark: View {
    let diet: Diet
    let verdict: Verdict

    var body: some View { VerdictMark(verdict: verdict, text: T("mark.pair", diet.title, verdict.word)) }
}

/// Zeile „Siegel gesehen“ (P5): nie eine eigene Bestätigung.
struct SealRow: View {
    let seal: Seal

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("seal.seen", seal.label)).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.ink)
            Text(T("seal.hint")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink)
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
                // Der Zustand steht immer unter dem Namen, egal wie lang dieser ist.
                name.lineLimit(2).multilineTextAlignment(.leading)
                StatusMark(status: status, extra: extra(status))
                if !results.isEmpty { MarkedText(short: results, incomplete: status == .incomplete, budget: 44) }
                TracesText(reading: reading)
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
        parts += results.filter { $0.worst != .fits }.map(\.listLabel)
        if let traces = TraceLine.short(check.reading) { parts.append(traces) }
        return parts.joined(separator: ", ")
    }
}

/// „Kann Spuren enthalten: Milch“, klein unter dem Urteil. Leer, wenn nichts dergleichen auf der Packung steht.
struct TracesText: View {
    let reading: LabelReading?
    var size: CGFloat = 13

    var body: some View {
        if let line = TraceLine.short(reading) {
            Text(line).font(ZKStyle.text(size)).foregroundStyle(ZKStyle.mute).multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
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
