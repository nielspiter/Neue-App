import PhotoCore
import SwiftUI

/// Die leere Mappe in der neuen Gestaltung (`LookVariant.bold`): wie die erste Seite hineinkommt, an einem echten Beispiel gezeigt. Die
/// Beispiele stehen darunter als Liste, damit sie nicht aussehen, als lägen sie schon in der Mappe.
struct FolderStart: View {
    let samples: [PageSource]
    let onOpen: (PageSource) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("folder.start.title")).font(Typo.screenTitle).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, StyleMetrics.margin)
            Text(T("folder.start.sub")).font(Typo.body).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, StyleMetrics.margin).padding(.top, 4)
            steps.padding(.top, 24)
            if !samples.isEmpty { list.padding(.top, 36) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var steps: some View {
        let first = samples.first
        let line = first?.page.reading.lines.first
        return VStack(alignment: .leading, spacing: 0) {
            StartStep(number: 1, title: T("scan.title"), text: T("folder.start.photo"))
            if let first, let line {
                SourceBand(source: first, lines: [line])
                    .accessibilityHidden(true)
                    .padding(.top, 12)
            }
            StartStep(number: 2, title: T("folder.start.read"), text: first == nil ? "" : T("folder.start.read.text")).padding(.top, 22)
            if let first {
                Text(Self.sentence(of: first)).font(Typo.medium(22, .title2)).foregroundStyle(Ink.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, StartStep.indent).padding(.trailing, StyleMetrics.margin).padding(.top, 6)
            }
            StartStep(number: 3, title: T("folder.start.save"), text: T("folder.start.save.text")).padding(.top, 22)
        }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("folder.start.samples")).font(Typo.bold(20, .title3)).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            Text(samples.count == 1 ? T("folder.samples.one") : T("folder.samples", samples.count)).font(Typo.small).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 2).padding(.bottom, 6)
            ForEach(samples) { source in
                Button { onOpen(source) } label: { ListRow(title: source.title, value: source.year) }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, StyleMetrics.margin)
    }

    /// Der erste Satz des Beispiels, so wie die App ihn beim Öffnen zeigt.
    static func sentence(of source: PageSource) -> String {
        let own = String(source.page.reading.sourceLanguage.prefix(2)).lowercased()
        return Samples.firstSentence(of: source, in: source.shown.language ?? own)
    }
}

/// Ein nummerierter Schritt.
private struct StartStep: View {
    static let indent: CGFloat = StyleMetrics.margin + 28 + 14
    let number: Int
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text(verbatim: "\(number)").font(.system(size: 15, weight: .bold)).foregroundStyle(Ink.text)
                .frame(width: 28, height: 28).background(Ink.hair, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.bold(17, .headline)).foregroundStyle(Ink.text)
                if !text.isEmpty { Text(text).font(Typo.small).foregroundStyle(Ink.muted) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 3)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, StyleMetrics.margin)
        .accessibilityElement(children: .combine)
    }
}
