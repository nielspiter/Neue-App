import SwiftUI
import PhotoCore

/// „Vergleich“ ohne zwei Fotos in der neuen Gestaltung (`LookVariant.bold`): zwei Plätze auf einer Zeitachse. Links fehlt das ältere Foto,
/// rechts steht die eigene Linie; der leere Platz lässt sich antippen.
struct BoldCompareEmpty: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Schutzhinweis; dann verspricht die Seite keinen Vergleich.
    let care: Care?
    /// Eigene Linie; `nil` = kein Foto oder keine Linie darauf.
    let newest: [CGPoint]?
    /// Tag des einen Fotos; `nil` = noch keins.
    let day: Date?
    /// Nächster Foto-Termin; `nil` = heute.
    let next: Date?
    /// Sichtbare Höhe der Seite.
    let pageHeight: CGFloat
    let onImport: () -> Void
    let onCheckIn: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Titel, Satz und Knöpfe bleiben im ersten Bild; die Figuren nehmen den Rest.
    static func figureHeight(page: CGFloat, hasPhoto: Bool) -> CGFloat {
        let texts: CGFloat = hasPhoto ? 390 : 430
        return min(max(page - texts, 170), 360)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let care { CareNote(text: care.text).padding(.bottom, 16) }
            PageTitle(T("compare.empty.title"))
            if care == nil {
                Text(day == nil ? T("compare.empty.none") : T("compare.empty.one")).font(.body).foregroundStyle(Ink.sub).padding(.top, 8)
            }
            if isLarge { actions.padding(.top, 20) }
            HStack(alignment: .top, spacing: 0) {
                Button(action: onImport) { slot(nil, label: T("compare.slot.old"), isLeft: true) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("import.open"))
                if let day {
                    slot(newest ?? [], label: day.shortDay, isLeft: false)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(day.fullDay)
                } else {
                    Button(action: onCheckIn) { slot(nil, label: T("result.retake"), isLeft: false) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("home.photo.take"))
                }
            }
            .padding(.top, 16)
            if !isLarge { actions.padding(.top, 16) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var actions: some View {
        VStack(spacing: 8) {
            Button(T("import.open"), action: onImport).buttonStyle(.formMain)
            Text(T("import.open.d")).font(.footnote).foregroundStyle(Ink.sub).multilineTextAlignment(.center)
            if day == nil {
                Button(T("home.photo.take"), action: onCheckIn).buttonStyle(.formSoft)
            } else if let next {
                Text(T("compare.next", next.longDay)).font(.subheadline).foregroundStyle(Ink.text).multilineTextAlignment(.center)
            } else {
                Button(T("home.photo.take"), action: onCheckIn).buttonStyle(.formSoft)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// - Parameter points: `nil` = freier Platz mit Plus; leer = Foto ohne gefundene Linie.
    private func slot(_ points: [CGPoint]?, label: String, isLeft: Bool) -> some View {
        let height: CGFloat = isLarge ? 260 : Self.figureHeight(page: pageHeight, hasPhoto: day != nil)
        return VStack(spacing: 6) {
            GeometryReader { geo in
                let place = FigurePlace(height: geo.size.height - 8, axisX: geo.size.width / 2, crownY: 4)
                if let points, !points.isEmpty {
                    GapFigure(newest: points, place: place)
                } else {
                    TemplateFigure(place: place)
                }
            }
            .frame(height: height)
            .overlay {
                // Auf Brusthöhe.
                if points == nil { plus.offset(y: -height * 0.17) }
            }
            axis(isOpen: points == nil, isLeft: isLeft)
            Text(label).font(.subheadline.weight(.semibold)).foregroundStyle(Ink.text)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }

    private var plus: some View {
        Image(systemName: "plus").font(.system(size: 18, weight: .semibold)).foregroundStyle(Ink.text)
            .frame(width: 44, height: 44)
            .background(Ink.ground, in: Circle())
            .overlay { Circle().strokeBorder(Ink.text, lineWidth: 1.8) }
            .accessibilityHidden(true)
    }

    /// Punkt auf der Zeitachse; die gestrichelte Linie läuft zur Mitte und trifft dort die des Nachbarn.
    private func axis(isOpen: Bool, isLeft: Bool) -> some View {
        GeometryReader { geo in
            let middle: CGFloat = geo.size.width / 2
            Path { path in
                path.move(to: CGPoint(x: isLeft ? middle + 8 : 0, y: 7))
                path.addLine(to: CGPoint(x: isLeft ? geo.size.width : middle - 8, y: 7))
            }
            .stroke(Ink.lineOld, style: StrokeStyle(lineWidth: 1.6, dash: [3, 5]))
        }
        .frame(height: 14)
        .overlay {
            Circle().fill(isOpen ? Ink.ground : Ink.text)
                .overlay { Circle().strokeBorder(isOpen ? Ink.lineOld : Ink.text, lineWidth: 1.8) }
                .frame(width: 12, height: 12)
        }
        .accessibilityHidden(true)
    }
}
