import SwiftUI
import PhotoCore

/// Nach dem Übernehmen: Die Sachen vom Foto kommen in ihren Raum. Danach wählt der Nutzer: nächster Raum oder Grundriss.
struct RoomDoneView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let room: Room
    /// Gibt es noch einen Raum ohne Sachen?
    let hasNext: Bool
    let onNext: () -> Void
    let onHome: () -> Void

    @State private var arrived: Set<String> = []
    @State private var item: Item?

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            let screen = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    picture(top: geo.safeAreaInsets.top, height: screen * (big ? 0.42 : 0.48), width: geo.size.width)
                    text
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
            .overlay(alignment: .topTrailing) {
                RoundButton(symbol: "xmark", label: T("common.close"), fill: Tone.page, action: onHome)
                    .padding(.trailing, 20)
                    .padding(.top, 8)
                    .accessibilityIdentifier("done.close")
            }
        }
        .bottomAction(isShown: !big) { buttons }
        .background(Tone.page.ignoresSafeArea())
        .sheet(item: $item) { item in ItemPager(items: [item], start: item) }
        .task { await arrive() }
    }

    private var text: some View {
        let totals = room.totals
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("done.title", room.name)).font(.largeTitle.weight(.semibold)).foregroundStyle(Tone.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("done.title")
            HeadNumber(above: T(totals.isApproximate ? "sum.about" : "sum.exact", T("n.things", totals.itemCount)),
                       number: totals.all.isZero ? T("value.none") : totals.headline)
                .padding(.top, 14)
            if let missing = NextStep.receiptItems(room.items).first {
                LineRow(title: T("done.receipt"), detail: missing.shortName) { item = missing }
                    .padding(.top, 18)
                    .accessibilityIdentifier("done.receipt")
            }
            if big { buttons.padding(.top, 20) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 24)
    }

    private var buttons: some View {
        VStack(spacing: 4) {
            if hasNext {
                Button(action: onNext) { ActionLabel(text: T("done.next"), symbol: "camera") }
                    .buttonStyle(MainButton())
                    .accessibilityIdentifier("done.next")
                Button(action: onHome) {
                    Text(T("done.home")).font(.body.weight(.semibold)).foregroundStyle(Tone.line)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressDim())
                .accessibilityIdentifier("done.home")
            } else {
                Button(T("done.home"), action: onHome).buttonStyle(MainButton())
                    .accessibilityIdentifier("done.home")
            }
        }
    }

    /// Ist zu wenig Höhe da, wird der Raum breiter und alles darin kleiner; Teppich und Tisch bleiben ganz.
    private func picture(top: CGFloat, height: CGFloat, width: CGFloat) -> some View {
        let wall: CGFloat = 2.1
        let strip = max(top, 20) + (big ? 40 : 48)
        let free = max(height - strip, 120)
        let needed = width * Projection.pictureHeight(wall: wall) / free
        let metres = max(PlanLayout.width(room.kind), needed)
        let pieces = RoomPlacement.place(RoomPiece.list(room.items, in: room.kind), width: metres)
        return VStack(spacing: 0) {
            Rectangle().fill(Tone.wall).frame(height: strip)
            RoomStage(pieces: pieces, metres: metres, wallHeight: wall, arrived: arrived)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, maxHeight: height, alignment: .top)
        .clipped()
        .accessibilityHidden(true)
    }

    /// Abstand zwischen zwei Möbeln in Sekunden: Auch ein voller Raum steht nach höchstens einer Sekunde.
    nonisolated static func arrivalStep(count: Int) -> Double { min(0.18, 0.68 / Double(max(count - 1, 1))) }

    /// Stück für Stück, die wertvollsten zuerst; bei „Bewegung reduzieren“ blendet alles auf einmal ein.
    @MainActor private func arrive() async {
        let order = RoomPiece.list(room.items, in: room.kind).map(\.id)
        guard !reduceMotion else {
            withAnimation(.easeInOut(duration: 0.25)) { arrived = Set(order) }
            return
        }
        let pause = UInt64(Self.arrivalStep(count: order.count) * 1_000_000_000)
        for id in order {
            withAnimation(.easeOut(duration: 0.32)) { _ = arrived.insert(id) }
            try? await Task.sleep(nanoseconds: pause)
        }
        arrived = Set(order)
    }
}
