import SwiftUI
import PhotoCore

/// Bericht als PDF zum Mitnehmen zur Hautärztin oder zum Hautarzt. Immer frei, auch ohne Abo.
/// Wird nur auf dem iPhone erzeugt und nur über das Teilen-Menü weitergegeben.
@MainActor
enum HairReport {
    static func makePDF(checks: [HairCheck], treatments: [Treatment]) -> URL? {
        guard !checks.isEmpty else { return nil }
        let page = HairReportPage(checks: Array(checks.suffix(8)), allChecks: checks, treatments: treatments)
            .frame(width: 595)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: page)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(T("report.file") + ".pdf")
        var written = false
        renderer.render { size, draw in
            var box = CGRect(origin: .zero, size: size)
            guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return }
            pdf.beginPDFPage(nil)
            draw(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
            written = true
        }
        return written ? url : nil
    }
}

/// Sicherheit der Schätzung in Worten, gleiche Texte wie im Ergebnis.
func conf(_ value: String) -> String {
    switch value {
    case "high": return T("conf.high")
    case "low": return T("conf.low")
    default: return T("conf.medium")
    }
}

/// Inhalt des Berichts: Checks mit Fotos je Zone, Stufen in Worten, Muster, Behandlungen.
struct HairReportPage: View {
    let checks: [HairCheck]
    /// Alle Checks: die gezeigte Stufe hängt vom ganzen Verlauf ab (gleiches Wort wie in der App).
    let allChecks: [HairCheck]
    let treatments: [Treatment]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("report.title")).font(.system(size: 22, weight: .semibold, design: .serif))
            if let first = checks.first, let last = checks.last {
                Text(T("report.range", first.date.formatted(date: .long, time: .omitted), last.date.formatted(date: .long, time: .omitted)))
                    .font(.system(size: 11))
            }
            Text(T("report.note")).font(.system(size: 10)).foregroundStyle(.gray)

            if !treatments.isEmpty {
                Text(T("treat.title")).font(.system(size: 13, weight: .semibold))
                ForEach(treatments) { item in
                    Text("• \(item.name): \(item.start.formatted(date: .abbreviated, time: .omitted))"
                         + (item.end.map { " – " + $0.formatted(date: .abbreviated, time: .omitted) } ?? " – " + T("report.ongoing")))
                        .font(.system(size: 11))
                }
            }

            ForEach(checks) { check in
                VStack(alignment: .leading, spacing: 6) {
                    Divider()
                    Text(check.date.formatted(date: .long, time: .omitted)).font(.system(size: 13, weight: .semibold))
                    HStack(alignment: .top, spacing: 8) {
                        ForEach(HairZone.allCases) { zone in
                            VStack(alignment: .leading, spacing: 3) {
                                if let data = check.zonePhoto(zone), let image = UIImage(data: data) {
                                    Image(uiImage: image).resizable().scaledToFill()
                                        .frame(width: 120, height: 150).clipped()
                                } else {
                                    Rectangle().fill(Color.gray.opacity(0.15)).frame(width: 120, height: 150)
                                }
                                Text(zone.title).font(.system(size: 10, weight: .semibold))
                                Text(HairMath.heldLevels(of: check, in: allChecks)[zone]?.title ?? T("zone.notVisible")).font(.system(size: 10))
                            }
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            if let analysis = check.analysis {
                                Text(analysis.hasStage ? T("today.stage", analysis.hairScale.title, analysis.stageText) : T("scale.none"))
                                    .font(.system(size: 10, weight: .semibold))
                                if !analysis.pattern.isEmpty { Text(analysis.pattern).font(.system(size: 9)) }
                                if analysis.weakComparison { Text(T("result.compare.partly")).font(.system(size: 9)).foregroundStyle(.orange) }
                                Text(conf(analysis.confidence)).font(.system(size: 9)).foregroundStyle(.gray)
                            }
                            if let reason = check.trendExclusion {
                                Text(T("report.notCounted", reason)).font(.system(size: 9, weight: .semibold)).foregroundStyle(.orange)
                            }
                        }
                    }
                }
            }
            Text(T("disclaimer")).font(.system(size: 9)).foregroundStyle(.gray).padding(.top, 8)
        }
        .padding(32)
        .background(Color.white)
        .foregroundStyle(.black)
    }
}
