import SwiftUI
import UIKit
import PhotosUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`), zwei schwache Zustände: kein Code im gewählten Foto und gelandet, aber der Anschluss ist weg.

// MARK: Kein Code im Foto

/// Zeigt am Bild, was auf dem nächsten Foto sein muss: am Handy das Punktfeld, auf Papier das Strichfeld.
struct NoCodeHelp: View {
    let problem: BoardingPassScanView.Problem
    @Binding var photo: PhotosPickerItem?
    /// `nil`: Die Kamera ist hier kein Weg.
    let onCamera: (() -> Void)?
    /// Zurück zu „Neu“, dort steht das Feld für die Flugnummer.
    let onManual: () -> Void
    let onCancel: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    static func title(_ problem: BoardingPassScanView.Problem) -> String {
        switch problem {
        case .noCode: return T("scan.help.none")
        case .notPass: return T("scan.help.other")
        case .noPhoto: return T("scan.noPhoto")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                PageTitle(text: Self.title(problem)).accessibilityIdentifier("scanMessage")
                BarButton(T("action.cancel"), action: onCancel).padding(.vertical, -5)
            }
            .titlePlace().rand()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("scan.help.whole")).schrift(.t17).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(spacing: Screen.isSmall ? 10 : 12) {
                        card(T("scan.help.phone"), T("scan.help.phone.d")) { screenCode }
                        card(T("scan.help.paper"), T("scan.help.paper.d")) { paperCode }
                    }
                    .padding(.top, 16)
                    Note(text: T("scan.privacy"), top: 16)
                    // Größte Schrift: Unten bleibt nur der eine volle Knopf stehen, sonst wäre kein Platz zum Lesen.
                    if big { others.padding(.top, 8) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .rand().padding(.top, 6).padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            Foot(line: big) {
                PhotosPicker(selection: $photo, matching: .images) { Text(T("scan.help.again")) }
                    .buttonStyle(BlockButtonStyle())
                    .accessibilityIdentifier("scanPhoto")
                if !big { others }
            }
        }
    }

    private var others: some View {
        VStack(spacing: 0) {
            if let onCamera {
                Button(T("scan.help.camera"), action: onCamera)
                    .buttonStyle(BlockButtonStyle(outlined: true, follows: true)).accessibilityIdentifier("scanCamera")
            }
            Button(T("add.manual"), action: onManual)
                .buttonStyle(BlockButtonStyle(outlined: true, follows: true)).accessibilityIdentifier("scanManual")
        }
    }

    private func card<Art: View>(_ name: String, _ text: String, @ViewBuilder art: () -> Art) -> some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 18))
        return layout {
            art().frame(width: 148)
            VStack(alignment: .leading, spacing: 2) {
                Text(name).schrift(.t17b).foregroundStyle(Palette.ink)
                Text(text).schrift(.t15).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14).padding(.vertical, big ? 16 : 8)
        .frame(maxWidth: .infinity, minHeight: Screen.isSmall ? 138 : 172, alignment: .leading)
        .background { CardGround() }
        .accessibilityElement(children: .combine)
    }

    private var screenCode: some View {
        CodeArt(scans: false)
            .frame(width: CodeArt.size).scaleEffect(92 / CodeArt.size).frame(width: 92, height: 92)
            .padding(14)
            .overlay { corners }
    }

    private var paperCode: some View {
        StripeArt().frame(width: 120, height: 54).padding(14).overlay { corners }
    }

    private var corners: some View {
        ScanFrame(arm: 20, bend: 8)
            .stroke(Palette.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
            .padding(1.5)
            .accessibilityHidden(true)
    }
}

/// Gestapelte Striche wie auf Papier-Bordkarten, nur gezeichnet: kein lesbarer Code. Feste Muster, nie neu gewürfelt.
struct StripeArt: View {
    /// Abwechselnd Strich und Lücke, in Einheiten.
    static let rows = [
        "21131221311212311221", "13212113122121132112", "31121221113212212131",
        "12213112212113112213", "22111321121231121122", "11312212131112213112"
    ]

    var body: some View {
        Canvas { ctx, size in
            let height: CGFloat = size.height / CGFloat(Self.rows.count)
            for (y, row) in Self.rows.enumerated() {
                let widths: [CGFloat] = row.compactMap(\.wholeNumberValue).map { CGFloat($0) }
                let unit: CGFloat = size.width / max(widths.reduce(0, +), 1)
                var x: CGFloat = 0
                for (i, width) in widths.enumerated() {
                    if i.isMultiple(of: 2) {
                        let bar = CGRect(x: x, y: CGFloat(y) * height, width: width * unit, height: height - 1.5)
                        ctx.fill(Path(bar), with: .color(Palette.ink))
                    }
                    x += width * unit
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: Gelandet, Anschluss weg

/// Was das Bild sagt: um wie viel es nicht reichte, und die beiden Uhrzeiten.
@MainActor
struct LostLink {
    let first: Flight
    let next: Flight

    private var zone: TimeZone? { next.originAirport?.timeZone }
    var leaves: String { next.departure.clock(in: zone) }
    var arrives: String { first.arrival.clock(in: zone) }
    var leavesLabel: String { T("detail.departure") + " " + next.displayNumber.unbroken }
    var arrivesLabel: String { ConnectionStrip.arrivalLabel(first, next: next.departure, in: zone) }

    /// Nur wenn die Ankunft wirklich nach dem Abflug liegt; sonst nennt das Bild nur die Uhrzeiten.
    nonisolated static func lateMinutes(arrival: Date, departure: Date) -> Int? {
        let minutes = Int(arrival.timeIntervalSince(departure) / 60)
        return minutes > 0 ? minutes : nil
    }

    var late: String? { Self.lateMinutes(arrival: first.arrival, departure: next.departure).map { T("conn.tooLate", $0.hoursMinutes) } }

    /// „2 h 10 min zu spät, Abflug LH 400 10:05, Ankunft geschätzt 12:15“.
    var spoken: String { [late ?? "", leavesLabel + " " + leaves, arrivesLabel + " " + arrives].filter { !$0.isEmpty }.joined(separator: ", ") }
}

/// Links der Anschluss, schon weg; rechts man selbst; dazwischen, was fehlte.
struct LostLinkPicture: View {
    let link: LostLink
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize { stacked } else { drawn }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(link.spoken)
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let late = link.late {
                Text(late).schrift(.event).foregroundStyle(Palette.danger).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            Text(link.leavesLabel + " " + link.leaves).schrift(.t15).foregroundStyle(Palette.ink)
            Text(link.arrivesLabel + " " + link.arrives).schrift(.t15).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var drawn: some View {
        VStack(spacing: 0) {
            if let late = link.late {
                Text(late).schrift(.event).foregroundStyle(Palette.danger).lineLimit(1).minimumScaleFactor(0.7)
            }
            HStack(spacing: 12) {
                Icon(.plane, size: 34).foregroundStyle(Palette.ghost).rotationEffect(.degrees(-20))
                Dash().stroke(Palette.danger, style: StrokeStyle(lineWidth: 3, dash: [7, 4])).frame(height: 3)
                Icon(.plane, size: 34).foregroundStyle(Palette.ink)
            }
            HStack(alignment: .top, spacing: 12) {
                end(link.leaves, link.leavesLabel, .leading)
                Spacer(minLength: 0)
                end(link.arrives, link.arrivesLabel, .trailing)
            }
            .padding(.top, 4)
        }
    }

    private func end(_ clock: String, _ label: String, _ side: HorizontalAlignment) -> some View {
        VStack(alignment: side, spacing: 0) {
            Text(clock).schrift(.t15b).foregroundStyle(Palette.ink)
            Text(label).schrift(.t13).foregroundStyle(Palette.muted)
                .multilineTextAlignment(side == .leading ? .leading : .trailing)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private struct Dash: Shape {
        func path(in r: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: r.minX, y: r.midY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
            return p
        }
    }
}

/// Die drei Schritte in der Reihenfolge, in der sie zählen: erst die Airline, dann der neue Flug, dann das Geld.
struct LostSteps: View {
    let first: Flight
    let next: Flight
    let onNew: () -> Void
    let onRights: () -> Void
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 14) {
                number(1)
                VStack(alignment: .leading, spacing: 0) {
                    words(T("steps.rebook"), T("conn.goneAskNow")).accessibilityElement(children: .combine)
                    Button(T(copied ? "steps.copied" : "steps.copy"), action: copy).buttonStyle(BlockButtonStyle())
                        .padding(.top, 12).accessibilityIdentifier("stepCopy")
                }
            }
            .padding(.bottom, 18)
            row(2, T("steps.new"), T("steps.newText", next.displayNumber.unbroken), id: "stepNew", action: onNew)
            row(3, T("flights.claim"), T("steps.rightsText", first.destinationAirport?.city ?? first.destination), id: "stepRights", action: onRights)
        }
    }

    private func number(_ n: Int) -> some View {
        Text(verbatim: "\(n)").schrift(.light(28, 26)).foregroundStyle(Palette.accent).fixedSize().frame(minWidth: 18, alignment: .leading)
    }

    private func words(_ name: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name).schrift(.t17b).foregroundStyle(Palette.ink)
            Text(text).schrift(.t15).foregroundStyle(Palette.muted)
        }
        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ n: Int, _ name: String, _ text: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Row {
                HStack(spacing: 14) {
                    number(n)
                    words(name, text)
                }
            } value: { Arrow() }
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }

    private func copy() {
        LetterView.put(NextSteps.letter(.gone, first: first, next: next))
        Haptics.success()
        UIAccessibility.post(notification: .announcement, argument: T("steps.copied"))
        copied = true
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            copied = false
        }
    }
}
