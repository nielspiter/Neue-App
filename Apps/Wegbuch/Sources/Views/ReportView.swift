import SwiftUI
import PhotoCore

/// „Bericht“ (Entwurf Bericht A1): Zeitraum wählen, Aufteilung, PDF mit Änderungsprotokoll teilen, Tabelle als Zusatz.
/// Lesen und Exportieren gespeicherter Fahrten geht immer, auch ohne Abo.
struct ReportView: View {
    @Environment(LogbookStore.self) private var store
    @State private var choice = 0
    @State private var pdfURL: URL?
    @State private var csvURL: URL?

    private var periods: [ReportBuilder.Period] {
        let now = Date()
        let last = Calendar.current.date(byAdding: .month, value: -1, to: now) ?? now
        let before = Calendar.current.date(byAdding: .month, value: -2, to: now) ?? now
        return [ReportBuilder.month(containing: now), ReportBuilder.month(containing: last),
                ReportBuilder.month(containing: before), ReportBuilder.year(containing: now)]
    }

    var body: some View {
        let period = periods[min(choice, periods.count - 1)]
        let vehicle = store.activeVehicle ?? Vehicle(name: T("vehicle.default"), plate: "")
        let list = ReportBuilder.trips(store.trips, vehicleID: vehicle.id, period: period)
        let totals = Rules.totals(list, in: period.interval)
        let sum = totals.values.reduce(0, +)
        let open = list.filter(\.isOpen).count
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(Array(periods.enumerated()), id: \.offset) { index, p in
                                Button(p.title) {
                                    choice = index
                                    pdfURL = nil
                                    csvURL = nil
                                }
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(index == choice ? Palette.accent : Palette.chip, in: RoundedRectangle(cornerRadius: 6))
                                .foregroundStyle(index == choice ? Palette.onAccent : Palette.ink)
                            }
                        }
                    }
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .firstTextBaseline) {
                                Text("\(sum.km) km").textRole(.figure)
                                Spacer()
                                Text(T("report.trips", list.filter { !$0.deleted }.count)).textRole(.note).foregroundStyle(Palette.muted)
                            }
                            SplitBar(totals: totals, sum: sum)
                            ForEach(Purpose.allCases) { purpose in
                                KeyValueRow(T(purpose.titleKey), value: "\(totals[purpose, default: 0].km) km", systemImage: purpose.symbol)
                            }
                            if open > 0 {
                                Label(T("report.openWarning", open), systemImage: "exclamationmark.triangle.fill")
                                    .font(.footnote)
                                    .foregroundStyle(Palette.signalText)
                            }
                        }
                    }
                    Card {
                        VStack(alignment: .leading, spacing: 6) {
                            Label(T("report.pdf.title"), systemImage: "doc.richtext").textRole(.bodyStrong)
                            Text(T("report.pdf.detail", vehicle.name)).textRole(.note).foregroundStyle(Palette.muted)
                            chainLine
                        }
                    }
                    if let pdfURL {
                        ShareLink(item: pdfURL) {
                            Label(T("report.share.pdf"), systemImage: "square.and.arrow.up")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity, minHeight: 46)
                                .foregroundStyle(Palette.onAccent)
                                .background(Palette.accent, in: RoundedRectangle(cornerRadius: 8))
                        }
                    } else {
                        BlockButton(title: T("report.make.pdf"), systemImage: "doc.richtext") {
                            let data = ReportBuilder.pdf(store: store, vehicle: vehicle, period: period)
                            pdfURL = ReportBuilder.file(data, name: fileName(period, "pdf"))
                        }
                    }
                    if let csvURL {
                        ShareLink(item: csvURL) {
                            Label(T("report.share.csv"), systemImage: "tablecells")
                                .frame(maxWidth: .infinity, minHeight: 46)
                                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Palette.accent, lineWidth: 1.5))
                        }
                    } else {
                        BlockButton(title: T("report.make.csv"), systemImage: "tablecells", outlined: true) {
                            csvURL = ReportBuilder.file(Data(ReportBuilder.csv(trips: list).utf8), name: fileName(period, "csv"))
                        }
                    }
                    Text(T("report.disclaimer")).font(.caption).foregroundStyle(Palette.muted)
                }
                .padding(16)
                .padding(.bottom, 80)
            }
            .screenBackground()
            .navigationTitle(T("tab.report"))
        }
    }

    @ViewBuilder
    private var chainLine: some View {
        if store.chainProblem == nil {
            Label(T("report.chain.ok", String(store.headHash.prefix(12))), systemImage: "checkmark.seal")
                .font(.caption.monospacedDigit())
                .foregroundStyle(Palette.muted)
        } else {
            Label(T("error.chain"), systemImage: "exclamationmark.octagon.fill").font(.caption).foregroundStyle(.red)
        }
    }

    private func fileName(_ period: ReportBuilder.Period, _ ext: String) -> String {
        let safe = period.title.replacingOccurrences(of: " ", with: "-")
        return "\(T("report.file"))-\(safe).\(ext)"
    }
}

/// Aufteilung geschäftlich / Arbeitsweg / privat als Balken.
struct SplitBar: View {
    let totals: [Purpose: Double]
    let sum: Double

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 0) {
                ForEach(Purpose.allCases) { purpose in
                    let share = sum > 0 ? totals[purpose, default: 0] / sum : 0
                    Rectangle()
                        .fill(color(purpose))
                        .frame(width: geo.size.width * share)
                }
            }
        }
        .frame(height: 10)
        .background(Palette.chip)
        .clipShape(RoundedRectangle(cornerRadius: 3))
        .accessibilityHidden(true)
    }

    private func color(_ purpose: Purpose) -> Color {
        switch purpose {
        case .business: return Palette.accent
        case .commute: return Palette.accent.opacity(0.55)
        case .privat: return Palette.muted.opacity(0.35)
        }
    }
}
