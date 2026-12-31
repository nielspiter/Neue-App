import SwiftUI
import UIKit
import PhotoCore

/// Neue Gestaltung (`LookVariant.bold`), noch kein Brief: ein Blatt im Rahmen der Kamera. Darauf stehen statt der Behördensprache
/// die drei Fragen, die Briefklar beantwortet. Antippen öffnet die Kamera wie der Hauptknopf.
struct ErsterBriefStart: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// „Gratis-Briefe übrig: 3“; `nil` mit Abo.
    let freeText: String?
    let onScan: () -> Void
    let onImport: () -> Void

    var body: some View {
        let isTight: Bool = KalenderStart.isTight
        let isLarge: Bool = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            Text(T("home.empty.title"))
                .font(.post(size: isTight ? 27 : 34, strong: true, like: .title))
                .foregroundStyle(Palette.ink).lineSpacing(2)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityAddTraits(.isHeader)
            Button {
                Haptics.tap()
                onScan()
            } label: {
                FragenBlatt(isTight: isTight || isLarge)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(T("scan.title"))
            .padding(.top, isTight ? 12 : 22)
            Button(T("scan.title"), action: onScan).buttonStyle(.ink).padding(.top, isTight ? 14 : 20)
            Button(T("pdf.open"), action: onImport).buttonStyle(.textLink).frame(maxWidth: .infinity).padding(.top, 2)
            Text(T("home.privacy")).font(.post(.subheadline)).foregroundStyle(Palette.soft).lineSpacing(3).padding(.top, 10)
            KalenderFooter(freeText: freeText).padding(.top, 16)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, isTight ? 4 : 12)
    }
}

/// „Was steht drin? Bis wann? Was kannst du tun?“ als Zeilen eines Briefs. Gelb ist wie überall nur „bis wann“.
struct FragenBlatt: View {
    @Environment(\.colorScheme) private var colorScheme
    /// Kleines iPhone oder sehr große Schrift: nur die Fragen, ohne die grauen Zeilen dazwischen.
    let isTight: Bool

    static var questions: [String] { [T("first.q.what"), T("first.q.when"), T("first.q.do")] }

    var body: some View {
        let sheet = RoundedRectangle(cornerRadius: 6, style: .continuous)
        let questions: [String] = Self.questions
        VStack(alignment: .leading, spacing: 0) {
            if !isTight {
                bar(120)
                bar(76).padding(.top, 8).padding(.bottom, 20)
            }
            question(questions[0])
            gap(250)
            question(questions[1]).marked(lead: 60, tail: 20, extra: 3, seed: 4)
            gap(200)
            question(questions[2])
        }
        // Außen gesetzt: Auf dem Marker bleibt die Schrift auch im dunklen Modus dunkel.
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 22)
        .padding(.vertical, isTight ? 16 : 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(colorScheme == .dark ? Palette.field : Palette.surface, in: sheet)
        .clipShape(sheet)
        .overlay { sheet.strokeBorder(Palette.line, lineWidth: 1) }
        .padding(14)
        .overlay { CameraCorners(arm: 28, radius: 12).stroke(Palette.ink, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)) }
        .padding(2)
        .contentShape(Rectangle())
    }

    private func question(_ text: String) -> some View {
        Text(text)
            .font(.post(size: isTight ? 23 : 28, strong: true, like: .title2))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func bar(_ width: CGFloat) -> some View {
        Capsule().fill(Palette.line).frame(maxWidth: width, minHeight: 7, maxHeight: 7).accessibilityHidden(true)
    }

    @ViewBuilder
    private func gap(_ width: CGFloat) -> some View {
        if isTight {
            Color.clear.frame(height: 13).accessibilityHidden(true)
        } else {
            bar(width).padding(.vertical, 13)
        }
    }
}

/// Die vier Ecken des Kamerarahmens.
struct CameraCorners: Shape {
    var arm: CGFloat = 28
    var radius: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        let long: CGFloat = min(arm, rect.width / 2, rect.height / 2)
        let bend: CGFloat = min(radius, long)
        var path = Path()
        func corner(_ x: CGFloat, _ y: CGFloat, _ toRight: CGFloat, _ down: CGFloat) {
            path.move(to: CGPoint(x: x, y: y + down * long))
            path.addLine(to: CGPoint(x: x, y: y + down * bend))
            path.addQuadCurve(to: CGPoint(x: x + toRight * bend, y: y), control: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x + toRight * long, y: y))
        }
        corner(rect.minX, rect.minY, 1, 1)
        corner(rect.maxX, rect.minY, -1, 1)
        corner(rect.minX, rect.maxY, 1, -1)
        corner(rect.maxX, rect.maxY, -1, -1)
        return path
    }
}

/// Neue Gestaltung (`LookVariant.bold`): Auf dem Foto war kein Brief zu erkennen. Das eigene Bild steht neben einem, das gelingt;
/// darunter drei Handgriffe und beide Wege weiter.
struct KeinBriefPage: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage?
    /// Was die Auswertung zum Bild sagt; leer = nichts.
    let note: String
    let onRetake: () -> Void
    let onPDF: () -> Void
    let onClose: () -> Void

    private static let sample = UIImage(named: "demo-scan.jpg")
    /// Dieselben drei Tipps wie an der Kamera.
    static var steps: [String] { [T("scan.tip.1"), T("scan.tip.2"), T("scan.tip.3")] }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isTight: Bool { KalenderStart.isTight }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("result.none.title"))
                    .font(.post(size: isTight ? 27 : 32, strong: true, like: .title)).foregroundStyle(Palette.ink).lineSpacing(2)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .accessibilityAddTraits(.isHeader)
                if !note.isEmpty {
                    Text(note).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(3)
                        .readingDirection(of: note)
                        .padding(.top, 10)
                }
                if isLarge {
                    // Größte Schrift: erst die Worte, dann die Bilder.
                    stepList.padding(.top, 18)
                    freeNote.padding(.top, 14)
                    pdfButton
                    pictures.padding(.top, 14)
                } else {
                    pictures.padding(.top, isTight ? 12 : 22)
                    stepList.padding(.top, isTight ? 8 : 18)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Post.margin)
            .padding(.top, isTight ? 4 : 14)
            .padding(.bottom, 32)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            TopBar(symbol: "xmark", label: T("common.close"), action: onClose)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FootBar {
                VStack(spacing: 0) {
                    if !isLarge { freeNote.multilineTextAlignment(.center).padding(.bottom, 8) }
                    Button(T("result.none.retake"), action: onRetake).buttonStyle(.ink)
                    if !isLarge { pdfButton }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var freeNote: some View {
        Text(T("result.none.free")).font(.post(.subheadline)).foregroundStyle(Palette.soft)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var pdfButton: some View { Button(T("pdf.open"), action: onPDF).buttonStyle(.textLink) }

    private var stepList: some View {
        VStack(alignment: .leading, spacing: isTight ? 8 : 13) {
            ForEach(Array(Self.steps.enumerated()), id: \.offset) { index, text in
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(verbatim: String(index + 1)).font(.post(size: 17, strong: true)).frame(minWidth: 14, alignment: .leading)
                    Text(text).font(.post(size: 17)).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(Palette.ink)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var pictures: some View {
        HStack(alignment: .top, spacing: 16) {
            if let image {
                VStack(alignment: .leading, spacing: 10) {
                    picture {
                        Color.clear
                            .overlay { Image(uiImage: image).resizable().scaledToFill() }
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay { RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Palette.line, lineWidth: 1) }
                    }
                    caption(T("result.none.yours"), symbol: "xmark.circle")
                }
            }
            if let sample = Self.sample {
                VStack(alignment: .leading, spacing: 10) {
                    picture {
                        Image(uiImage: sample).resizable().scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            .padding(9)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .overlay {
                                CameraCorners(arm: 24, radius: 10)
                                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                                    .padding(2)
                            }
                    }
                    caption(T("result.none.good"), symbol: "checkmark.circle.fill")
                }
            }
            if isTight { Spacer(minLength: 0) }
        }
    }

    /// Beide Bilder gleich groß, im Format des Beispielbriefs samt Rahmen.
    private func picture<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .aspectRatio(0.69, contentMode: .fit)
            .frame(maxWidth: isTight ? 138 : .infinity)
            .accessibilityHidden(true)
    }

    private func caption(_ text: String, symbol: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: symbol).font(.system(size: 17, weight: .medium)).accessibilityHidden(true)
            Text(text).font(.post(size: 17, strong: true)).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Palette.ink)
        .frame(maxWidth: isTight && !isLarge ? 150 : .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
