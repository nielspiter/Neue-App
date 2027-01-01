import SwiftUI
import PhotoCore

/// Bericht für die Praxis: PDF mit Fotos oder reiner Text. Entsteht auf dem iPhone, wird nirgends hochgeladen, immer frei.
struct ReportButtons: View {
    let pet: Pet
    let checks: [HealthCheck]
    @State private var file: ReportFile?
    @State private var failed = false

    var body: some View {
        TextSection(title: T("history.report")) {
            Text(T("history.report.d")).font(AppFont.body).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            // Jedes Mal frisch erzeugt: Ein alter Bericht mit fehlenden Checks wäre in der Praxis schlimmer als keiner.
            Button(T("history.pdf")) {
                let url = PetReportPDF.make(pet: pet, checks: checks)
                // Klappt es beim zweiten Mal, darf der alte Hinweis nicht stehen bleiben.
                failed = url == nil
                if let url { file = ReportFile(url: url) } else { Haptics.warning() }
            }
            .buttonStyle(.secondary)
            .padding(.top, 6)
            ShareLink(item: Triage.vetReport(pet: pet, checks: checks)) { Text(T("history.text")) }
                .buttonStyle(QuietButtonStyle())
            if failed {
                Text(T("history.pdf.failed")).font(AppFont.small).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .sheet(item: $file) { ShareSheet(url: $0.url).presentationDetents([.medium, .large]) }
    }
}

struct ReportFile: Identifiable {
    let url: URL
    var id: String { url.path }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

@MainActor
enum PetReportPDF {
    /// A4 in Punkten.
    static let page = CGSize(width: 595, height: 842)
    private static let margin: CGFloat = 42
    private static let gap: CGFloat = 16
    private static let folder = FileManager.default.temporaryDirectory.appendingPathComponent("Pfotencheck-Berichte", isDirectory: true)

    static func make(pet: Pet, checks: [HealthCheck]) -> URL? {
        var blocks: [AnyView] = [AnyView(ReportHead(pet: pet))]
        blocks += checks.sorted { $0.date > $1.date }.map { AnyView(ReportCheck(check: $0, species: pet.species)) }
        if !pet.checkIns.isEmpty { blocks.append(AnyView(ReportMonthly(entries: Array(pet.checkIns.suffix(12).reversed())))) }

        if !pet.careDates.isEmpty { blocks.append(AnyView(ReportDates(entries: pet.careDates))) }

        let width = page.width - 2 * margin
        // Als Bild mit doppelter Auflösung: Jeder Block bleibt ganz auf einer Seite.
        let images = blocks.compactMap { block -> UIImage? in
            let renderer = ImageRenderer(content: block.frame(width: width, alignment: .leading).environment(\.colorScheme, .light)
                .environment(\.dynamicTypeSize, .large).environment(\.locale, AppLang.locale))
            renderer.scale = 2.5
            return renderer.uiImage
        }
        guard images.count == blocks.count else { return nil }
        let room = page.height - 2 * margin - 20
        let sizes = images.map { image -> CGSize in
            // Sehr lange Blöcke (viel Text in der Notiz) werden auf eine Seite verkleinert statt abgeschnitten.
            let factor = min(1, room / max(image.size.height, 1))
            return CGSize(width: image.size.width * factor, height: image.size.height * factor)
        }
        let pages = paginate(heights: sizes.map(\.height), room: room, gap: gap)

        let data = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: page)).pdfData { pdf in
            for (number, indices) in pages.enumerated() {
                pdf.beginPage()
                var y = margin
                for index in indices {
                    images[index].draw(in: CGRect(origin: CGPoint(x: margin, y: y), size: sizes[index]))
                    y += sizes[index].height + gap
                }
                footer(number + 1, of: pages.count, width: width)
            }
        }
        let safeName = pet.displayName.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator: "-")
        let url = folder.appendingPathComponent("Pfotencheck-\(safeName.isEmpty ? "1" : safeName).pdf")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            return url
        } catch {
            return nil
        }
    }

    /// Verteilt Blöcke auf Seiten, ohne einen zu zerschneiden.
    nonisolated static func paginate(heights: [CGFloat], room: CGFloat, gap: CGFloat) -> [[Int]] {
        var pages: [[Int]] = []
        var used: CGFloat = 0
        for (index, height) in heights.enumerated() {
            if let last = pages.indices.last, used + gap + height <= room {
                pages[last].append(index)
                used += gap + height
            } else {
                pages.append([index])
                used = height
            }
        }
        return pages
    }

    static func removeFiles() { try? FileManager.default.removeItem(at: folder) }

    private static func footer(_ number: Int, of count: Int, width: CGFloat) {
        let style: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 8), .foregroundColor: UIColor.darkGray]
        let y = page.height - margin + 6
        let text = T("report.footer") as NSString
        text.draw(in: CGRect(x: margin, y: y, width: width - 50, height: 24), withAttributes: style)
        let numberText = "\(number)/\(count)" as NSString
        let size = numberText.size(withAttributes: style)
        numberText.draw(at: CGPoint(x: page.width - margin - size.width, y: y), withAttributes: style)
    }
}

private struct ReportHead: View {
    let pet: Pet

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("report.title", pet.displayName, T("species.\(pet.speciesRaw)")))
                .font(.system(size: 20, weight: .bold))
            Group {
                Text(T("age.\(pet.ageGroupRaw)") + " · " + Dates.medium(.now))
                if pet.weightKg > 0 { Text(T("report.weight", Weight.text(pet.weightKg))) }
                if !pet.conditions.isEmpty { Text(T("report.conditions", pet.conditions)) }
            }
            .font(.system(size: 11))
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Color.black)
    }
}

private struct ReportCheck: View {
    let check: HealthCheck
    let species: Species

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Rectangle().fill(Color.black.opacity(0.2)).frame(height: 0.7)
            HStack(alignment: .top, spacing: 14) {
                if let data = check.photo, let image = UIImage(data: data) {
                    Color.clear.frame(width: 150, height: 150)
                        .overlay { Image(uiImage: image).resizable().scaledToFill() }
                        .clipped()
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(head).font(.system(size: 10.5, weight: .semibold))
                    Text(check.headline).font(.system(size: 13, weight: .semibold))
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        Text(line).font(.system(size: 10.5))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
        }
        .foregroundStyle(Color.black)
    }

    private var head: String {
        let place = Spots.name(check, species: species)
        return "\(Dates.medium(check.date)) · \(place) · \(check.urgency.short)"
    }

    private var lines: [String] {
        var out: [String] = []
        let answers = Triage.answersText(since: check.sinceRaw, general: check.generalRaw, flags: check.flagsRaw, species: species)
        if !answers.isEmpty { out.append(answers) }
        out += (check.analysis?.observations ?? []).map { "– " + $0 }
        if check.bodyScore > 0 { out.append(T("report.body", check.bodyScore)) }
        if !check.ownNote.isEmpty { out.append(T("report.ownNote", check.ownNote)) }
        if !check.note.isEmpty { out.append(T("report.note", check.note)) }
        return out
    }
}

private struct ReportDates: View {
    let entries: [CareDate]

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Rectangle().fill(Color.black.opacity(0.2)).frame(height: 0.7).padding(.bottom, 6)
            Text(T("care.title")).font(.system(size: 13, weight: .semibold))
            ForEach(entries) { entry in
                Text(entry.line).font(.system(size: 10.5))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Color.black)
    }
}

private struct ReportMonthly: View {
    let entries: [CheckIn]

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Rectangle().fill(Color.black.opacity(0.2)).frame(height: 0.7).padding(.bottom, 6)
            Text(T("report.monthly")).font(.system(size: 13, weight: .semibold))
            ForEach(Array(entries.enumerated()), id: \.offset) { _, entry in
                Text(Triage.checkInText(entry)).font(.system(size: 10.5))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Color.black)
    }
}
