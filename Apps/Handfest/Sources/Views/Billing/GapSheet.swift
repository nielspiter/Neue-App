import SwiftUI
import PhotoCore

/// Neue Gestaltung (`LookVariant.bold`): Überschrift mit der Zahl der fehlenden Angaben und das Blatt mit einer nummerierten Lücke an jeder
/// Stelle, an der noch etwas fehlt. Ein Tipp auf die Lücke öffnet das Feld, ein Tipp auf den übrigen Inhalt das ganze PDF.
struct GapSheet: View {
    let doc: BillingDocument
    let gaps: SendGaps
    /// Kleines iPhone: Vom Inhalt des Blatts bleiben Nummer, Empfänger und Betrag.
    let isCompact: Bool
    let reason: (ChecklistItem.Key) -> String
    let fix: (ChecklistItem.Key) -> Void
    let preview: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var badge: CGFloat = 24

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isShort: Bool { isCompact || isLarge }
    /// Leise Schrift auf dem immer weißen Papier.
    private static let paperMuted = Palette.onLime.opacity(0.66)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.appSize(isCompact ? 27 : 32, .semibold, relativeTo: .title))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let note = gaps.note {
                Text(note)
                    .font(.app(.body))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            paper.padding(.top, isCompact ? 12 : 18)
            Text(T("send.advice.short"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 10)
        }
        .padding(.top, 4)
    }

    /// Der feste Umbruch nach dem Komma nur, solange die Zeilen Platz haben.
    private var title: String {
        let text: String = gaps.title(isInvoice: doc.kind.isInvoice)
        return isLarge ? text.replacingOccurrences(of: "\n", with: " ") : text
    }

    /// Das Blatt: immer weiß, auch dunkel, wie im Auszug vor dem Senden.
    private var paper: some View {
        let shape = RoundedRectangle(cornerRadius: 6)
        return VStack(alignment: .leading, spacing: 0) {
            group(.letterhead).padding(.bottom, isCompact ? 14 : 18)
            if !isShort { recipient }
            group(.recipient).padding(.bottom, gaps.at(.recipient).isEmpty ? 0 : 14)
            content
            group(.below).padding(.top, gaps.at(.below).isEmpty ? 0 : 14)
            if !gaps.at(.foot).isEmpty {
                // Wie auf dem Blatt: Steuernummer und Konto stehen ganz unten.
                group(.foot).padding(.top, isLarge ? 20 : 56)
            }
        }
        .padding(.horizontal, isCompact ? 12 : 16)
        .padding(.vertical, isCompact ? 10 : 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: shape)
        .overlay { shape.strokeBorder(Palette.tick, lineWidth: 1) }
    }

    private func group(_ place: SendGaps.Place) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(gaps.at(place)) { gap in row(gap) }
        }
    }

    private func row(_ gap: SendGaps.Gap) -> some View {
        let shape = RoundedRectangle(cornerRadius: 8)
        let name: String = SendGaps.label(gap.key)
        return Button { fix(gap.key) } label: {
            HStack(spacing: 10) {
                Text(verbatim: "\(gap.number)")
                    .font(.app(.subheadline, .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: badge, height: badge)
                    .background(Palette.alertOnPaper, in: Circle())
                VStack(alignment: .leading, spacing: 1) {
                    Text(name.keepsHyphen).font(.app(.body, .medium)).foregroundStyle(Palette.alertOnPaper)
                    if gap.needsReason {
                        Text(reason(gap.key)).font(.app(.subheadline)).foregroundStyle(Self.paperMuted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.app(.subheadline, .semibold)).foregroundStyle(Palette.alertOnPaper)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .background(Palette.gapFill, in: shape)
            .overlay { shape.strokeBorder(Palette.alertOnPaper, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(T("send.gaps.spoken", gap.number, gaps.count) + ", " + T("send.missingItem", T("check.\(gap.key.rawValue)")))
        .accessibilityHint(reason(gap.key))
        .accessibilityAction { fix(gap.key) }
    }

    /// Name und Anschrift des Kunden, soweit sie da sind.
    @ViewBuilder
    private var recipient: some View {
        let lines: [String] = DocumentPDF.lines(doc.customer).components(separatedBy: "\n").filter { !$0.isEmpty }
        if let name = lines.first, FieldFormat.isFilled(doc.customer.name) {
            VStack(alignment: .leading, spacing: 0) {
                Text(name).foregroundStyle(Palette.onLime)
                if lines.count > 1 { Text(lines.dropFirst().joined(separator: ", ")).foregroundStyle(Self.paperMuted) }
            }
            .font(.app(.subheadline))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 18)
            .accessibilityElement(children: .combine)
        }
    }

    /// Nummer, Positionen und Summen aus genau dem Dokument, das verschickt wird.
    private var content: some View {
        let excerpt = SendExcerpt(doc)
        let heading: String = DocumentPDF.title(doc) + " " + doc.number
        return Button(action: preview) {
            VStack(alignment: .leading, spacing: 0) {
                Text(heading).font(.app(.body, .semibold)).monospacedDigit().fixedSize(horizontal: false, vertical: true)
                Rectangle().fill(Palette.onLime).frame(height: 1).padding(.top, 6).padding(.bottom, 8)
                if isShort {
                    if FieldFormat.isFilled(doc.customer.name) {
                        Text(T("send.to", doc.customer.name)).foregroundStyle(Self.paperMuted).fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    lines(excerpt)
                }
                SideBySide(alignment: .firstTextBaseline) {
                    Text(excerpt.total.title)
                } trailing: {
                    Text(excerpt.total.cents.euro).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                }
                .font(.app(.body, .semibold))
                .padding(.top, 4)
            }
            .font(.app(.subheadline))
            .foregroundStyle(Palette.onLime)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(heading)
        .accessibilityValue(excerpt.total.title + " " + excerpt.total.cents.euro)
        .accessibilityHint(T("send.preview.hint"))
        .accessibilityAction { preview() }
    }

    private func lines(_ excerpt: SendExcerpt) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(excerpt.lines.enumerated()), id: \.offset) { _, line in
                VStack(alignment: .leading, spacing: 0) {
                    amountRow(line.title, line.cents)
                    if !line.detail.isEmpty { Text(line.detail).monospacedDigit().foregroundStyle(Self.paperMuted) }
                }
            }
            if excerpt.hidden > 0 { Text(T("send.more", excerpt.hidden)).foregroundStyle(Self.paperMuted) }
            Rectangle().fill(Palette.onLime.opacity(0.2)).frame(height: 1).padding(.vertical, 6)
            ForEach(Array(excerpt.sums.enumerated()), id: \.offset) { _, row in
                amountRow(row.title, row.cents).foregroundStyle(row.strong ? Palette.onLime : Self.paperMuted)
            }
        }
    }

    private func amountRow(_ title: String, _ cents: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(cents.euro).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7).layoutPriority(1)
        }
    }
}
