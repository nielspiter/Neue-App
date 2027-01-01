import SwiftUI
import PhotoCore

/// Bericht als PDF (A4, mehrere Seiten) zum Mitnehmen in die Praxis. Immer frei, auch ohne Abo.
/// Wird nur auf dem iPhone erzeugt und nur über das Teilen-Menü weitergegeben.
enum HairReport {
    static let pageSize = CGSize(width: 595, height: 842)
    private static let folderPrefix = "haar-bericht-"

    /// Inhalt einer Seite. Die Aufteilung ist ohne Zeichnen prüfbar.
    struct Page: Equatable {
        var isFirst = false
        var treatments: Range<Int> = 0..<0
        var checks: Range<Int> = 0..<0
    }

    static let checksPerPage = 4
    static let checksOnFirstPage = 2
    static let treatmentsOnFirstPage = 10
    static let treatmentsPerPage = 36

    /// Erste Seite: Kopf, bis zu zehn Einträge und zwei Checks. Danach weitere Einträge, dann je vier Checks.
    static func pages(checks: Int, treatments: Int) -> [Page] {
        let firstTreatments = min(treatments, treatmentsOnFirstPage)
        var pages = [Page(isFirst: true, treatments: 0..<firstTreatments, checks: 0..<min(checks, checksOnFirstPage))]
        var next = firstTreatments
        while next < treatments {
            let end = min(next + treatmentsPerPage, treatments)
            pages.append(Page(treatments: next..<end))
            next = end
        }
        next = min(checks, checksOnFirstPage)
        while next < checks {
            let end = min(next + checksPerPage, checks)
            pages.append(Page(checks: next..<end))
            next = end
        }
        return pages
    }

    /// `checks` und `treatments` in zeitlicher Folge, älteste zuerst.
    @MainActor
    static func makePDF(checks: [HairCheck], treatments: [Treatment]) -> URL? {
        guard !checks.isEmpty else { return nil }
        removeOldFiles()
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(folderPrefix + UUID().uuidString, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        } catch { return nil }
        let url = folder.appendingPathComponent(T("report.file") + ".pdf")
        var box = CGRect(origin: .zero, size: pageSize)
        guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return nil }
        let pages = Self.pages(checks: checks.count, treatments: treatments.count)
        for (index, page) in pages.enumerated() {
            autoreleasepool {
                let view = HairReportPage(page: page, number: index + 1, count: pages.count, checks: checks, treatments: treatments)
                    .frame(width: pageSize.width, height: pageSize.height)
                    .environment(\.colorScheme, .light)
                    .environment(\.dynamicTypeSize, .large)
                    .environment(\.locale, AppLang.locale)
                let renderer = ImageRenderer(content: view)
                renderer.proposedSize = ProposedViewSize(pageSize)
                renderer.render { _, draw in
                    pdf.beginPDFPage(nil)
                    draw(pdf)
                    pdf.endPDFPage()
                }
            }
        }
        pdf.closePDF()
        // Bei vollem Speicher liegt eine angefangene Datei da: kein halber Bericht für die Praxis.
        return isComplete(url, pages: pages.count) ? url : nil
    }

    /// Lässt sich das PDF öffnen und hat es alle Seiten?
    static func isComplete(_ url: URL, pages: Int) -> Bool {
        CGPDFDocument(url as CFURL)?.numberOfPages == pages
    }

    /// Berichte enthalten Fotos: beim Start, vor jedem neuen Bericht und bei „Alle Daten löschen“ aufräumen.
    static func removeOldFiles(in folder: URL = FileManager.default.temporaryDirectory) {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        for file in files where file.lastPathComponent.hasPrefix(folderPrefix) {
            try? FileManager.default.removeItem(at: file)
        }
    }
}

/// Eine Seite des Berichts.
struct HairReportPage: View {
    let page: HairReport.Page
    let number: Int
    let count: Int
    /// Alle Checks: Die gezeigte Stufe hängt vom ganzen Verlauf ab (gleiches Wort wie in der App).
    let checks: [HairCheck]
    let treatments: [Treatment]

    private let ink = Color(red: 0.09, green: 0.094, blue: 0.11)
    private let gray = Color(red: 0.36, green: 0.384, blue: 0.42)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if page.isFirst { header }
            if !page.treatments.isEmpty { treatmentList }
            ForEach(Array(page.checks), id: \.self) { index in
                if checks.indices.contains(index) { row(checks[index]) }
            }
            Spacer(minLength: 0)
            HStack(alignment: .bottom) {
                Text(T("disclaimer")).lineLimit(3)
                Spacer(minLength: 24)
                Text("\(number)/\(count)")
            }
            .font(.system(size: 8)).foregroundStyle(gray)
        }
        .padding(36)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.white)
        .foregroundStyle(ink)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("report.title")).font(.system(size: 24))
            if let first = checks.first, let last = checks.last {
                Text(T("report.range", first.date.fullDay, last.date.fullDay)).font(.system(size: 11))
            }
            Text(T("report.note")).font(.system(size: 10)).foregroundStyle(gray)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.bottom, 6)
    }

    private var treatmentList: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("treat.title")).font(.system(size: 13, weight: .semibold))
            ForEach(treatments[page.treatments]) { item in
                Text("\(item.name): \(item.start.mediumDay) – \(item.end?.mediumDay ?? T("report.ongoing"))")
                    .font(.system(size: 11)).lineLimit(1)
            }
        }
        .padding(.bottom, 6)
    }

    private func row(_ check: HairCheck) -> some View {
        let story = HairMath.story(of: check, in: checks)
        let levels = story?.levels ?? [:]
        return VStack(alignment: .leading, spacing: 6) {
            Rectangle().fill(gray.opacity(0.4)).frame(height: 0.5)
            HStack(alignment: .top, spacing: 8) {
                ForEach(HairZone.allCases) { zone in
                    VStack(alignment: .leading, spacing: 2) {
                        if let data = check.zonePhoto(zone), let image = ImagePrep.downsampled(data: data, maxSide: 700) {
                            Image(uiImage: image).resizable().scaledToFill().frame(width: 96, height: 124).clipped()
                        } else {
                            Rectangle().fill(gray.opacity(0.12)).frame(width: 96, height: 124)
                        }
                        Text(zone.title).font(.system(size: 9)).foregroundStyle(gray)
                        Text(check.isImported ? "–" : levels[zone]?.title ?? T("zone.notVisible")).font(.system(size: 10, weight: .semibold))
                    }
                    .frame(width: 96, alignment: .leading)
                }
                details(check, story)
            }
        }
        .frame(height: 162, alignment: .top)
        .clipped()
    }

    /// Urteil wie in der App, damit Stufe und Satz nie auseinanderlaufen.
    static func verdict(_ check: HairCheck, _ story: HairMath.Story?) -> String? {
        guard check.countsForTrend, let story else { return nil }
        if story.isInterrupted { return story.title }
        guard story.verdict != .first, let start = story.startCheck ?? story.previousCheck else { return story.title }
        return story.title + " (" + T("report.since", start.date.shortDay) + ")"
    }

    /// „Selbst angegeben“ steht nur bei dem, was angetippt wurde, nie bei etwas aus einem Text.
    static func stated(_ check: HairCheck) -> String? { check.hasLoss ? T("report.typed", T("symptom.loss")) : nil }

    private func details(_ check: HairCheck, _ story: HairMath.Story?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(check.date.fullDay).font(.system(size: 12, weight: .semibold))
            if let analysis = check.analysis {
                if let verdict = Self.verdict(check, story) {
                    Text(verdict).font(.system(size: 10, weight: .semibold)).lineLimit(2)
                }
                Text(analysis.stageLine).font(.system(size: 10)).lineLimit(2)
                if !analysis.pattern.isEmpty { Text(analysis.pattern).font(.system(size: 9)).lineLimit(check.weakReason == nil && !check.hasLoss ? 2 : 1) }
                if let reason = check.weakReason {
                    Text(reason).font(.system(size: 9, weight: .semibold)).lineLimit(2)
                }
                if let stated = Self.stated(check) {
                    Text(stated).font(.system(size: 9)).lineLimit(2)
                }
                Text(conf(analysis.confidence)).font(.system(size: 9)).foregroundStyle(gray)
            }
            if let reason = check.trendExclusion {
                Text(reason).font(.system(size: 9, weight: .semibold)).lineLimit(3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
