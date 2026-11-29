import SwiftUI
import PhotoCore

/// Praxis-Bericht als PDF: alle Checks eines Tiers mit Foto, Stufe, Beobachtungen und den Antworten der
/// Kurz-Abfrage. Entsteht auf dem iPhone und wird nirgends hochgeladen; immer frei teilbar.
struct PetReportButton: View {
    @Environment(\.theme) private var theme
    let pet: Pet
    let checks: [HealthCheck]

    @State private var fileURL: URL?

    var body: some View {
        Group {
            if let fileURL {
                ShareLink(item: fileURL) {
                    Label(T("history.pdf.share"), systemImage: "square.and.arrow.up")
                }
            } else {
                Button {
                    fileURL = PetReportPDF.make(pet: pet, checks: checks)
                } label: {
                    Label(T("history.pdf", pet.name), systemImage: "doc.richtext.fill")
                }
            }
        }
        .buttonStyle(.secondary)
        .disabled(checks.isEmpty)
        .onChange(of: checks.count) { _, _ in fileURL = nil }
    }
}

@MainActor
enum PetReportPDF {
    static func make(pet: Pet, checks: [HealthCheck]) -> URL? {
        let page = PetReportPage(pet: pet, checks: checks.sorted { $0.date > $1.date })
            .frame(width: 595)
            .environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: page)
        renderer.proposedSize = ProposedViewSize(width: 595, height: nil)
        let safeName = pet.name.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }.joined(separator: "-")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Pfotencheck-\(safeName.isEmpty ? "Akte" : safeName).pdf")
        var ok = false
        renderer.render { size, draw in
            var box = CGRect(origin: .zero, size: size)
            guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return }
            pdf.beginPDFPage(nil)
            draw(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
            ok = true
        }
        return ok ? url : nil
    }
}

struct PetReportPage: View {
    let pet: Pet
    let checks: [HealthCheck]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("report.title", pet.name, T("species.\(pet.speciesRaw)"))).font(.title2.bold())
            VStack(alignment: .leading, spacing: 3) {
                Text(T("age.\(pet.ageGroupRaw)")).font(.callout)
                if pet.weightKg > 0 { Text(T("report.weight", pet.weightKg.formatted(.number.precision(.fractionLength(0...1))))).font(.callout) }
                if !pet.conditions.isEmpty { Text(T("report.conditions", pet.conditions)).font(.callout) }
            }
            ForEach(checks) { check in
                HStack(alignment: .top, spacing: 14) {
                    if let data = check.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 110, height: 110)
                            .clipped()
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(check.date.formatted(date: .abbreviated, time: .omitted)) · \(T("area.\(check.areaRaw)")) · \(T("urgency.\(check.urgencyRaw).short"))")
                            .font(.footnote.weight(.semibold))
                        Text(check.headline).font(.callout.weight(.semibold))
                        let answers = Triage.answersText(since: check.sinceRaw, general: check.generalRaw, flags: check.flagsRaw)
                        if !answers.isEmpty { Text(answers).font(.caption) }
                        ForEach(check.analysis?.observations ?? [], id: \.self) { Text("– " + $0).font(.caption) }
                        if check.bodyScore > 0 { Text(T("report.body", check.bodyScore)).font(.caption) }
                        if !check.note.isEmpty { Text(T("report.note", check.note)).font(.caption) }
                    }
                }
                Divider()
            }
            Text(T("report.footer")).font(.caption).foregroundStyle(.secondary)
        }
        .padding(40)
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(.black)
        .background(Color.white)
    }
}
