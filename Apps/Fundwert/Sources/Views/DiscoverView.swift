import SwiftUI
import SwiftData
import PhotoCore

/// Start (D2): oben das letzte Stück groß, darunter der geschätzte Wert der Sammlung, ein Knopf, dann die Werkzeuge als Zeilen.
struct DiscoverView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    let onScan: () -> Void
    let onFlea: () -> Void
    let onCollection: () -> Void
    var onFurniture: () -> Void = {}
    var onMark: () -> Void = {}
    var onSplit: () -> Void = {}

    private var collection: [Find] { finds.filter(\.inCollection) }
    private var totals: Valuation.Totals { Valuation.totals(of: finds) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let latest = collection.first ?? finds.first { cabinet(latest) } else { firstStart }
                    VStack(alignment: .leading, spacing: 10) {
                        Button(T("inv.start.capture"), action: onScan).buttonStyle(.primary)
                        if !core.purchases.hasAccess {
                            Text(TZ("home.free.line", core.gate.freeScansLeft, core.gate.freeScansLeft))
                                .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                                .multilineTextAlignment(.center).frame(maxWidth: .infinity)
                        }
                    }
                    VStack(spacing: 0) {
                        Rectangle().fill(Inv.line).frame(height: 1)
                        tool(T("inv.start.flea"), onFlea)
                        tool(T("collection.furniture"), onFurniture)
                        tool(T("home.mode.mark"), onMark)
                        tool(T("split.row"), onSplit)
                    }
                }
                .padding(.horizontal, Inv.edge)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle("Estimaro")
            .navigationBarTitleDisplayMode(.inline)
            .solidHeader()
        }
    }

    private func tool(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) { InvZeile(title: title) }.buttonStyle(.plain)
    }

    /// Letztes Stück und darunter die Summe der Sammlung.
    private func cabinet(_ latest: Find) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            NavigationLink { FindDetailView(find: latest) } label: {
                StueckFoto(image: latest.photo.flatMap(UIImage.init(data:)), height: 280, key: latest.id.uuidString)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(latest.title)
            Button(action: onCollection) {
                VStack(alignment: .leading, spacing: 2) {
                    if totals.count > 0 { WertZahl(estimate: totals.estimate, size: 48) }
                    Text(Valuation.countLine(pieces: collection.count, totals: totals))
                        .font(InvFont.text(17)).foregroundStyle(Inv.blue)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("home.cabinet.hint"))
        }
    }

    /// Erster Start ohne Funde: ein Beispielfoto (gekennzeichnet) und die Frage, die die App beantwortet. Keine erfundenen Werte.
    private var firstStart: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let data = ScreenshotSupport.demoData("demo-scan-frei", "png"), let vase = UIImage(data: data)?.cgImage.flatMap(Freisteller.cropped)?.image {
                Image(uiImage: vase).resizable().scaledToFit()
                    .frame(maxWidth: .infinity).frame(height: 236)
                    .accessibilityHidden(true)
                Text(T("home.example")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .frame(maxWidth: .infinity)
            }
            Text(T("inv.start.title")).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("next.first.body")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

extension Valuation {
    /// „3 Stücke, geschätzt“ mit geschütztem Leerzeichen, damit die Zahl nie allein in einer Zeile steht.
    static func countLine(pieces: Int, totals: Totals) -> String {
        let count = pieces == 1 ? T("count.piece") : T("count.pieces", pieces)
        let text = totals.count > 0 && totals.appraisedCount < totals.count ? T("count.estimated", count) : count
        return text.replacingOccurrences(of: "\(pieces) ", with: "\(pieces)\u{00A0}")
    }
}
