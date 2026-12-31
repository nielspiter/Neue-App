import SwiftUI
import PhotoCore

/// Eine Auszug-Datei, die sich nicht lesen ließ, und was dann hilft. Ohne Ansicht, damit es prüfbar ist.
struct UnreadStatement {
    let name: String
    let error: Error

    private var failure: StatementReader.Failure? { error as? StatementReader.Failure }

    /// Falsche Art von Datei: Dann hilft nur ein neuer Download. Bei allem anderen sagt der Satz selbst, was zu tun ist.
    var needsOtherKind: Bool {
        switch failure {
        case .pdf, .noTable, .empty: return true
        case .zip, .cut, .tooLarge, nil: return false
        }
    }

    var title: String {
        switch failure {
        case .pdf: return T("unread.pdf")
        case .noTable, .empty: return T("unread.table")
        case .zip, .cut, .tooLarge, nil: return T("statement.error.title")
        }
    }

    /// Immer dabei: Gebucht ist nichts.
    var text: String {
        needsOtherKind ? T("unread.nothing") : StatementDraft.text(for: error) + " " + T("unread.nothing")
    }

    /// „PDF“, wie es auf dem Blatt steht; leer ohne Endung.
    var kind: String { String((name as NSString).pathExtension.uppercased().prefix(4)) }

    /// Auf dem zweiten Blatt nie dieselbe Endung wie auf dem ersten.
    var goodKind: String { kind == "CSV" ? "XML" : "CSV" }
}

/// Neue Gestaltung (`LookVariant.bold`) statt der Meldung „Datei nicht gelesen“: was mit der Datei ist, welche geht, wie man sie bekommt, und
/// gleich darunter die nächste Datei oder das Tippen.
struct StatementUnreadView: View {
    let file: UnreadStatement
    let choose: (MRPlusChoice) -> Void
    let onClose: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    MRCloseHead(title: file.title, onClose: onClose)
                    Text(file.text).mr(.text).foregroundStyle(MR.sub).mrWrap().padding(.top, 8)
                    if file.needsOtherKind {
                        if !typeSize.isAccessibilitySize { pictures.padding(.top, MRGrid.isSmall ? 12 : 26) }
                        steps.padding(.top, MRGrid.isSmall ? 8 : 26)
                    }
                }
                .padding(.horizontal, MRGrid.margin)
                .padding(.top, MRGrid.top)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            MRFoot {
                Button { choose(.statement) } label: { Text(T("unread.again")) }
                    .buttonStyle(MRButtonStyle())
                    .accessibilityIdentifier("otherFile")
                Button { choose(.expense) } label: { MRLink(T("plus.expense")).frame(maxWidth: .infinity) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("typeInstead")
            }
        }
        .mrScreen()
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRStep(number: 1, title: T("unread.step1"), detail: T("unread.step1.sub"))
            MRRule()
            MRStep(number: 2, title: T("unread.step2"), detail: T("unread.step2.sub"))
            MRRule()
            MRStep(number: 3, title: T("unread.step3"), detail: T("unread.step3.sub"))
        }
    }

    /// Links die gewählte Datei, rechts eine, die geht.
    private var pictures: some View {
        HStack(alignment: .top, spacing: 0) {
            FileSheet(kind: file.kind, caption: file.name, isGood: false)
            MRArrow().stroke(MR.sub, style: StrokeStyle(lineWidth: 1.7, lineCap: .round, lineJoin: .round))
                .frame(width: 28, height: 16)
                .padding(.top, FileSheet.height / 2 - 8)
            FileSheet(kind: file.goodKind, caption: T("unread.good"), isGood: true)
        }
        .frame(maxWidth: .infinity)
        // Titel und Schritt 2 sagen dasselbe.
        .accessibilityHidden(true)
    }
}

/// Ein Blatt mit umgeknickter Ecke, Endung, angedeuteten Zeilen und dem Zeichen, ob es geht.
private struct FileSheet: View {
    let kind: String
    let caption: String
    let isGood: Bool

    static let width: CGFloat = 112
    @MainActor static var height: CGFloat { MRGrid.isSmall ? 104 : 134 }

    var body: some View {
        let edge: Color = isGood ? MR.ac : MR.bar
        VStack(spacing: 8) {
            ZStack(alignment: .topLeading) {
                SheetOutline().fill(isGood ? MR.tint : MR.bg)
                SheetOutline().stroke(edge, style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
                SheetFold().stroke(edge, style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
                Text(verbatim: kind).font(MRFace.textMedium.font(15)).foregroundStyle(isGood ? MR.ac : MR.sub)
                    .padding(.leading, 14).padding(.top, 16)
                lines.padding(.leading, 14).padding(.top, 48)
            }
            .frame(width: Self.width, height: Self.height)
            .overlay(alignment: .bottomTrailing) { sign.offset(x: 11, y: 7) }
            Text(verbatim: caption).mr(.note).foregroundStyle(MR.sub).lineLimit(1).truncationMode(.middle).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: 150)
    }

    private var lines: some View {
        let count: Int = MRGrid.isSmall ? 3 : 4
        return VStack(alignment: .leading, spacing: 11) {
            ForEach(0..<count, id: \.self) { _ in
                HStack(spacing: 14) {
                    // Eine Tabelle hat Spalten, das PDF nur Zeilen.
                    Capsule().fill(isGood ? MR.stairFront : MR.hair).frame(width: isGood ? 40 : 82, height: 6)
                    if isGood { Capsule().fill(MR.stairFront).frame(width: 28, height: 6) }
                }
            }
        }
    }

    private var sign: some View {
        MRIcon(glyph: isGood ? .check : .close, size: isGood ? 20 : 16, lineWidth: 2.6).foregroundStyle(MR.bg)
            .frame(width: 28, height: 28)
            .background(isGood ? MR.ac : MR.over, in: Circle())
            .background { Circle().fill(MR.bg).padding(-3) }
    }
}

private struct SheetOutline: Shape {
    static let fold: CGFloat = 24

    func path(in rect: CGRect) -> Path {
        let r: CGFloat = 8
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + r, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - Self.fold, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + Self.fold))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - r, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - r), control: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        p.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

private struct SheetFold: Shape {
    func path(in rect: CGRect) -> Path {
        let x: CGFloat = rect.maxX - SheetOutline.fold
        var p = Path()
        p.move(to: CGPoint(x: x, y: rect.minY))
        p.addLine(to: CGPoint(x: x, y: rect.minY + SheetOutline.fold))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + SheetOutline.fold))
        return p
    }
}

/// Pfeil nach rechts.
private struct MRArrow: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.move(to: CGPoint(x: rect.maxX - 8, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.maxX - 8, y: rect.maxY))
        return p
    }
}
