import SwiftUI
import UIKit
import PDFKit
import PhotoCore

// Bildwelt der App: echtes Papier in Mappen aus Karton. Die violette Klammer hält die eine Stelle fest, auf die es ankommt.

/// Rückseite einer Mappe mit Reiter rechts oben; die Papiere stehen davor.
struct FolderBackShape: Shape {
    /// Breite des Reiters im Verhältnis zur Mappe.
    var tab: CGFloat = 0.36
    var step: CGFloat = 13

    func path(in rect: CGRect) -> Path {
        let r = min(10, rect.width / 4, rect.height / 4)
        let left = rect.maxX - rect.width * tab
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + step + r))
        p.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY + step), control: CGPoint(x: rect.minX, y: rect.minY + step))
        p.addLine(to: CGPoint(x: left - 12, y: rect.minY + step))
        p.addCurve(to: CGPoint(x: left + 8, y: rect.minY), control1: CGPoint(x: left - 2, y: rect.minY + step),
                   control2: CGPoint(x: left - 2, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r), control: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r), control: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// Mappe mit Papieren: oben schauen die Papiere heraus, vorn steht die Beschriftung. `papers` darf höher sein als
/// `visible`; der Rest steckt hinter der Vorderseite.
struct FolderStage<Papers: View, Front: View>: View {
    /// So viel Höhe ist über der Vorderseite zu sehen.
    let visible: CGFloat
    /// Ab hier beginnt die Rückseite der Mappe.
    var backTop: CGFloat = 26
    @ViewBuilder let papers: () -> Papers
    @ViewBuilder let front: () -> Front

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) { papers() }
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .frame(height: visible, alignment: .top)
            front()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background {
                    RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.folderFront)
                        .overlay(alignment: .top) { Rectangle().fill(Palette.folderEdge).frame(height: 1).padding(.horizontal, 9) }
                }
        }
        .background { FolderBackShape().fill(Palette.folderBack).padding(.top, backTop) }
    }
}

extension View {
    /// Papier: helle Fläche mit weichem Schatten statt Rahmen.
    func paperSheet(_ radius: CGFloat = 3) -> some View {
        clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: Color.black.opacity(0.14), radius: 1, x: 0, y: 1)
            .shadow(color: Color.black.opacity(0.09), radius: 8, x: 0, y: 4)
    }

    /// Zeilen ohne Karte: Der Einzug der Zeilen (16) und dieser Rand (4) ergeben den Seitenrand von 20.
    func openRows() -> some View { padding(.horizontal, 4) }

    /// Violette Klammer um eine Textstelle auf einem Papier. `closed: false` = noch offen, beim Setzen rastet sie ein.
    func bracketed(closed: Bool = true) -> some View {
        overlay {
            HStack {
                BracketShape(leading: true).stroke(Palette.mark, lineWidth: 3).frame(width: 9)
                Spacer(minLength: 0)
                BracketShape(leading: false).stroke(Palette.mark, lineWidth: 3).frame(width: 9)
            }
            .scaleEffect(x: closed ? 1 : 1.08, y: closed ? 1 : 1.2)
            .opacity(closed ? 1 : 0)
            .accessibilityHidden(true)
        }
    }
}

/// Ganze erste Seite eines abgelegten Papiers im Format A4. Ein Ausweis liegt als Karte da, nicht auf einem leeren Blatt.
struct PageSheet: View {
    let url: URL
    @State private var shot: HeadShot?

    var body: some View {
        Color.clear
            .aspectRatio(595.0 / 842.0, contentMode: .fit)
            .overlay {
                if let shot, shot.isLandscape {
                    Image(uiImage: shot.image).resizable().scaledToFit().paperSheet(7)
                } else {
                    ZStack(alignment: .top) {
                        Palette.sheet
                        if let shot { Image(uiImage: shot.image).resizable().scaledToFit() }
                    }
                    .paperSheet()
                }
            }
            .accessibilityHidden(true)
            .task(id: url) { shot = await PageThumbs.sheet(for: url) }
    }
}

/// Oberer Teil eines Papiers, wie er aus einer Mappe schaut.
struct PaperPeek: View {
    let url: URL
    let width: CGFloat
    let height: CGFloat
    @State private var head: HeadShot?

    var body: some View {
        Group {
            if let head, head.isLandscape {
                Image(uiImage: head.image).resizable().scaledToFit().frame(width: width).paperSheet(6)
            } else {
                ZStack(alignment: .top) {
                    Palette.sheet
                    if let head { Image(uiImage: head.image).resizable().scaledToFill() }
                }
                .frame(width: width, height: height, alignment: .top)
                .paperSheet()
            }
        }
        .frame(width: width, height: height, alignment: .top)
        .accessibilityHidden(true)
        .task(id: url) { head = await PageThumbs.head(for: url) }
    }
}

/// Ein abgelegtes Papier in der aufgeschlagenen Mappe: die echte Seite, darunter Titel und Frist.
struct SheetTile: View {
    let doc: Doc
    /// Spalten nebeneinander; bestimmt nur, wie groß lange Titel werden dürfen.
    let columns: Int
    var showsDetail = true
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            PageSheet(url: store.pdfURL(for: doc)).frame(maxWidth: columns == 1 ? 220 : .infinity).padding(.bottom, 8)
            Text(doc.title).font(Typo.inColumn(doc.title, columns > 2 ? 14 : 16, columns: columns)).foregroundStyle(Palette.ink)
                .lineLimit(columns > 2 ? 2 : 4)
            if showsDetail {
                Text(detail).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                deadline
            } else {
                Text(doc.created.dayMonth).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var detail: String {
        let person: String = store.person(doc.personID)?.name ?? T("person.household")
        return person + " · " + T("doc.pages", doc.pageCount)
    }

    @ViewBuilder private var deadline: some View {
        if let d = doc.deadline {
            Text(d.kind.label.capitalizedFirst + " " + d.date.numeric).font(Typo.text(14, .semibold, .subheadline))
                .foregroundStyle(!d.isDone && daysUntil(d.date, from: nav.today) <= 30 ? Palette.warn : Palette.quiet)
        } else if doc.missingDeadline {
            Text(T("deadline.enterRow")).font(Typo.text(14, .semibold, .subheadline)).foregroundStyle(Palette.warn)
        }
    }
}

/// Beispielblatt mit der einen Stelle, um die es geht. Graue Zeilen statt Blindtext.
struct SamplePaper: View {
    let quote: String
    var closed = true

    private func bar(_ width: CGFloat) -> some View {
        Capsule().fill(Palette.sheetLine).frame(maxWidth: .infinity).frame(height: 6)
            .scaleEffect(x: width, y: 1, anchor: .leading)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            bar(0.92)
            bar(0.6)
            Text(quote)
                .font(Typo.text(17, .semibold)).foregroundStyle(Palette.sheetInk)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 15).padding(.vertical, 9)
                .bracketed(closed: closed)
                .padding(.horizontal, -6).padding(.vertical, 5)
            bar(0.88)
            bar(0.4)
            Spacer(minLength: 0)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Palette.sheet)
        .paperSheet()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(quote)
    }
}

/// Gezeichnete Papierarten für die Begrüßung, ohne Worte und deshalb in jeder Sprache gleich.
struct PaperSketch: View {
    enum Style { case card, policy, lease, receipt }
    let style: Style

    var body: some View {
        switch style {
        case .card:
            canvas(card).aspectRatio(1.58, contentMode: .fit).background(Color(red: 0.83, green: 0.91, blue: 0.93)).paperSheet(9)
        case .policy:
            canvas(policy).background(Palette.sheet).paperSheet()
        case .lease:
            canvas(lease).background(Palette.sheet).paperSheet()
        case .receipt:
            canvas(receipt).background(Palette.sheet).paperSheet().padding(.horizontal, 26)
        }
    }

    private func canvas(_ draw: @escaping (inout GraphicsContext, CGFloat) -> Void) -> some View {
        Canvas { context, size in
            // Gezeichnet wird auf 160 Einheiten Breite.
            context.scaleBy(x: size.width / 160, y: size.width / 160)
            var inner = context
            draw(&inner, size.height * 160 / max(size.width, 1))
        }
        .accessibilityHidden(true)
    }

    private static let gray = Color(red: 0.86, green: 0.87, blue: 0.90)
    private static let dark = Color(red: 0.30, green: 0.32, blue: 0.37)

    private func bar(_ c: inout GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat = 4, _ color: Color = PaperSketch.gray) {
        c.fill(Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: h / 2), with: .color(color))
    }

    private func card(_ c: inout GraphicsContext, _ height: CGFloat) {
        let blue = Color(red: 0.10, green: 0.31, blue: 0.45)
        for i in 0..<6 {
            let ring = CGRect(x: 74 + CGFloat(i) * 9, y: 16, width: 78, height: 78)
            c.stroke(Path(ellipseIn: ring), with: .color(Color(red: 0.62, green: 0.77, blue: 0.84).opacity(0.6)), lineWidth: 0.8)
        }
        bar(&c, 12, 11, 62, 7, blue)
        let face = CGRect(x: 12, y: 27, width: 44, height: 58)
        c.fill(Path(roundedRect: face, cornerRadius: 3), with: .color(Color(red: 0.74, green: 0.80, blue: 0.85)))
        var portrait = c
        portrait.clip(to: Path(roundedRect: face, cornerRadius: 3))
        let shade = Color(red: 0.42, green: 0.48, blue: 0.54)
        portrait.fill(Path(ellipseIn: CGRect(x: 24, y: 36, width: 20, height: 24)), with: .color(shade))
        portrait.fill(Path(ellipseIn: CGRect(x: 16, y: 64, width: 36, height: 40)), with: .color(shade))
        bar(&c, 66, 32, 60, 6, Self.dark)
        bar(&c, 66, 46, 42, 4, blue.opacity(0.35))
        bar(&c, 66, 66, 52, 5, Self.dark)
    }

    private func policy(_ c: inout GraphicsContext, _ height: CGFloat) {
        let blue = Color(red: 0.05, green: 0.27, blue: 0.55)
        // Schirm als Zeichen der Versicherung, als einfache Fläche.
        var umbrella = Path()
        umbrella.addArc(center: CGPoint(x: 26, y: 28), radius: 11, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        umbrella.closeSubpath()
        c.fill(umbrella, with: .color(blue))
        var handle = Path()
        handle.move(to: CGPoint(x: 26, y: 28))
        handle.addLine(to: CGPoint(x: 26, y: 38))
        c.stroke(handle, with: .color(blue), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        bar(&c, 44, 23, 72, 6, blue)
        bar(&c, 14, 46, 132, 2, blue)
        bar(&c, 14, 60, 84, 7, Self.dark)
        for i in 0..<5 { bar(&c, 14, 80 + CGFloat(i) * 12, [128, 116, 124, 70, 120][i]) }
    }

    private func lease(_ c: inout GraphicsContext, _ height: CGFloat) {
        bar(&c, 14, 18, 100, 9, Self.dark)
        bar(&c, 14, 36, 132, 1.5, Self.dark)
        for i in 0..<4 {
            let y = 50 + CGFloat(i) * 32
            c.draw(Text(verbatim: "§").font(Typo.fixed(15, .semibold)).foregroundColor(Self.dark), at: CGPoint(x: 20, y: y + 5))
            bar(&c, 36, y, 108)
            bar(&c, 36, y + 11, [92, 104, 60, 96][i])
        }
    }

    private func receipt(_ c: inout GraphicsContext, _ height: CGFloat) {
        bar(&c, 34, 20, 92, 9, Self.dark)
        for i in 0..<4 {
            let y = 46 + CGFloat(i) * 17
            bar(&c, 18, y, [74, 58, 66, 48][i], 6)
            bar(&c, 118, y, 24, 6)
        }
        bar(&c, 18, 118, 124, 1.5, Self.dark)
        bar(&c, 18, 130, 46, 9, Self.dark)
        bar(&c, 102, 130, 40, 9, Self.dark)
        var x: CGFloat = 20
        for i in 0..<26 {
            let w: CGFloat = [1.6, 3.2, 2.2, 4][(i * 7) % 4]
            c.fill(Path(CGRect(x: x, y: 154, width: w, height: 34)), with: .color(Self.dark))
            x += w + 2.1
        }
    }
}
