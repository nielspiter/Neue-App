import SwiftUI
import PhotoCore

/// Erste Seite der App: ein Beispielzimmer in drei Etappen und ein Satz, dann geht es weiter. Liegt vor dem Fragebogen des Kerns.
struct EinstiegView: View {
    let onNext: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Nur vor der ersten Frage und nur, solange der Einstieg nicht gesehen wurde.
    nonisolated static let storageKey = "wohnidee.intro"
    nonisolated static func isDue(stage: Int, isSeen: Bool) -> Bool { stage == 0 && !isSeen }

    var body: some View {
        FotoSeite(height: typeSize.isAccessibilitySize ? .fixed(300) : .fills(least: 230, most: 620)) { height in
            VStack(spacing: 0) {
                stages(height: height - Self.band - 2)
                bands(photo: height - Self.band - 2).frame(height: Self.band).padding(.top, 2)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("intro.caption") + ": " + [T("room.before.label"), T("intro.step"), T("room.after.label")].joined(separator: ", "))
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("intro.caption")).font(Grundriss.small).foregroundStyle(Grundriss.mute)
                    .accessibilityHidden(true)
                GrundrissTitle(title: T("intro.title")).padding(.top, 24)
                Text(T("intro.d")).font(Grundriss.body).padding(.top, 10)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .festerFuss {
            Button(T("intro.next"), action: onNext)
                .buttonStyle(.grundriss)
                .accessibilityIdentifier("intro.next")
        }
        .grundrissScreen()
    }

    // MARK: Drei Etappen

    private static let band: CGFloat = 14
    private static let anchor = CGPoint(x: 0.53, y: 0.5)
    /// Alle drei Bilder haben diese Größe.
    private static let photo = CGSize(width: 1536, height: 1152)

    /// Schnitte zwischen den drei Streifen, in Anteilen der Breite. Sie hängen am Bild: Alter und neuer Couchtisch liegen auf jedem iPhone
    /// ganz im zweiten Streifen, Lampe und Pflanze im dritten.
    private static func cuts(_ frame: CGSize) -> [CGFloat] {
        let area = SpotMap.fill(photo, frame, anchor)
        let width = max(frame.width, 1)
        let first = (area.minX + area.width * 0.347) / width
        let second = (area.minX + area.width * 0.5785) / width
        return [0, min(max(first, 0.16), 0.4), min(max(second, 0.5), 0.7), 1]
    }
    private static let stages: [(image: String, done: Int)] = [("DemoBefore", 0), ("DemoStep3", 3), ("DemoRoom", 5)]

    private func label(_ index: Int) -> String {
        switch index {
        case 0: return T("room.before.label")
        case 1: return T("intro.step")
        default: return T("room.after.label")
        }
    }

    private func stages(height: CGFloat) -> some View {
        GeometryReader { geo in
            let width = geo.size.width
            let cuts = Self.cuts(geo.size)
            ZStack(alignment: .topLeading) {
                ForEach(Self.stages.indices, id: \.self) { index in
                    let left = width * cuts[index]
                    let right = width * cuts[index + 1]
                    picture(Self.stages[index].image, frame: geo.size)
                        .mask(alignment: .leading) { Rectangle().frame(width: right - left).offset(x: left) }
                }
                UhrSchleier()
                ForEach(1..<3, id: \.self) { index in
                    Rectangle().fill(Color.white).frame(width: 2).offset(x: width * cuts[index] - 1)
                }
                ForEach(Self.stages.indices, id: \.self) { index in
                    let left = width * cuts[index]
                    FotoSchild(text: label(index))
                        .padding(.leading, index == 0 ? 12 : 9)
                        .padding(.trailing, 6)
                        .frame(width: width * cuts[index + 1] - left, height: geo.size.height - 14, alignment: .bottomLeading)
                        .offset(x: left)
                }
            }
        }
        .frame(height: max(height, 1))
        .clipped()
    }

    private func picture(_ name: String, frame: CGSize) -> some View {
        let image = UIImage(named: name) ?? UIImage()
        let area = SpotMap.fill(image.size, frame, Self.anchor)
        return Image(uiImage: image).resizable()
            .frame(width: area.width, height: area.height)
            .offset(x: area.minX, y: area.minY)
            .frame(width: frame.width, height: frame.height, alignment: .topLeading)
            .clipped()
    }

    /// Unter jedem Streifen, wie viele der fünf Schritte dort erledigt sind.
    private func bands(photo height: CGFloat) -> some View {
        GeometryReader { geo in
            let cuts = Self.cuts(CGSize(width: geo.size.width, height: max(height, 1)))
            HStack(spacing: 2) {
                ForEach(Self.stages.indices, id: \.self) { stage in
                    HStack(spacing: 2) {
                        ForEach(0..<5, id: \.self) { step in
                            Rectangle().fill(step < Self.stages[stage].done ? Grundriss.done : Grundriss.later)
                        }
                    }
                    .frame(width: max(geo.size.width * (cuts[stage + 1] - cuts[stage]) - (stage < 2 ? 2 : 0), 1))
                }
            }
        }
    }
}
