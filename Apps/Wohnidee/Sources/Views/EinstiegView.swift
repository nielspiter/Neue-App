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
                bands.frame(height: Self.band).padding(.top, 2)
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
    /// Schnitte zwischen den drei Streifen, in Anteilen der Breite: Der neue Tisch liegt ganz im zweiten, Lampe und Pflanze im dritten.
    private static let cuts: [CGFloat] = [0, 0.234, 0.58, 1]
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
            ZStack(alignment: .topLeading) {
                ForEach(Self.stages.indices, id: \.self) { index in
                    let left = width * Self.cuts[index]
                    let right = width * Self.cuts[index + 1]
                    picture(Self.stages[index].image, frame: geo.size)
                        .mask(alignment: .leading) { Rectangle().frame(width: right - left).offset(x: left) }
                }
                UhrSchleier()
                ForEach(1..<3, id: \.self) { index in
                    Rectangle().fill(Color.white).frame(width: 2).offset(x: width * Self.cuts[index] - 1)
                }
                ForEach(Self.stages.indices, id: \.self) { index in
                    let left = width * Self.cuts[index]
                    FotoSchild(text: label(index))
                        .padding(.leading, index == 0 ? 12 : 9)
                        .padding(.trailing, 6)
                        .frame(width: width * Self.cuts[index + 1] - left, height: geo.size.height - 14, alignment: .bottomLeading)
                        .offset(x: left)
                }
            }
        }
        .frame(height: max(height, 1))
        .clipped()
    }

    private func picture(_ name: String, frame: CGSize) -> some View {
        let image = UIImage(named: name) ?? UIImage()
        let area = SpotMap.fill(image.size, frame, CGPoint(x: 0.53, y: 0.5))
        return Image(uiImage: image).resizable()
            .frame(width: area.width, height: area.height)
            .offset(x: area.minX, y: area.minY)
            .frame(width: frame.width, height: frame.height, alignment: .topLeading)
            .clipped()
    }

    /// Unter jedem Streifen, wie viele der fünf Schritte dort erledigt sind.
    private var bands: some View {
        GeometryReader { geo in
            HStack(spacing: 2) {
                ForEach(Self.stages.indices, id: \.self) { stage in
                    HStack(spacing: 2) {
                        ForEach(0..<5, id: \.self) { step in
                            Rectangle().fill(step < Self.stages[stage].done ? Grundriss.done : Grundriss.later)
                        }
                    }
                    .frame(width: max(geo.size.width * (Self.cuts[stage + 1] - Self.cuts[stage]) - (stage < 2 ? 2 : 0), 1))
                }
            }
        }
    }
}
