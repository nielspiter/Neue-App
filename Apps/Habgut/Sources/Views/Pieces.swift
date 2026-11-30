import SwiftUI
import PDFKit
import PhotoCore

/// Datei, die über das Teilen-Menü weitergegeben wird.
struct SharedFile: Identifiable {
    let id = UUID()
    let url: URL
}

/// PDF-Ansicht des Systems.
struct PDFPreview: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.backgroundColor = .secondarySystemBackground
        view.document = PDFDocument(url: url)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {}
}

/// Teilen-Menü des Systems (Dateien sichern, Mail, AirDrop ...).
struct ActivitySheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

extension View {
    /// Öffnet das Teilen-Menü, sobald `file` gesetzt ist.
    /// PDF erst ansehen, dann teilen: zeigt, was der Versicherer bekommt.
    func pdfPreview(_ file: Binding<SharedFile?>) -> some View {
        sheet(item: file) { shared in
            NavigationStack {
                PDFPreview(url: shared.url)
                    .ignoresSafeArea(edges: .bottom)
                    .navigationTitle(shared.url.deletingPathExtension().lastPathComponent)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(T("common.close")) { file.wrappedValue = nil }
                        }
                        ToolbarItem(placement: .primaryAction) {
                            ShareLink(item: shared.url) { Label(T("preview.share"), systemImage: "square.and.arrow.up") }
                        }
                    }
            }
        }
    }

    func shareSheet(_ file: Binding<SharedFile?>) -> some View {
        sheet(item: file) { shared in
            ActivitySheet(items: [shared.url])
                .presentationDetents([.medium, .large])
        }
    }
}

/// Kleines Etikett "KI-Schätzung" / "eigene Angabe" / "nur Kaufpreis": steht an jedem Wert.
struct SourceTag: View {
    @Environment(\.theme) private var theme
    let source: ValueSource

    var body: some View {
        // Eigene Zeile statt Label: In Listen zeigte das Label sonst nur das Zeichen oder brach mitten im Wort um.
        HStack(spacing: 3) {
            Image(systemName: source.symbol)
            Text(source.title).lineLimit(1).fixedSize(horizontal: true, vertical: false)
        }
            .font(theme.font(.caption2, weight: .semibold))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .foregroundStyle(color)
            .overlay(Capsule().stroke(color.opacity(0.6), lineWidth: 1))
            .accessibilityLabel(source.title)
    }

    private var color: Color {
        switch source {
        case .own: return theme.accent
        case .estimated, .purchase: return theme.accentSecondary
        case .none: return .secondary
        }
    }
}

/// Sicherheitsstufe der KI.
struct ConfidenceTag: View {
    @Environment(\.theme) private var theme
    let level: Certainty

    var body: some View {
        Label(level.title, systemImage: level.symbol)
            .font(theme.font(.caption2))
            .foregroundStyle(.secondary)
    }
}

/// Quadratisches Vorschaubild oder Symbol der Warengruppe.
struct ItemThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    let category: ItemCategory
    var size: CGFloat = 48

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                Image(systemName: category.symbol)
                    .font(.system(size: size * 0.42))
                    .foregroundStyle(theme.accent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(theme.accent.opacity(0.08))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.secondary.opacity(0.2), lineWidth: 1))
        .accessibilityHidden(true)
    }
}

/// Große Wertspanne mit Aufteilung nach Herkunft; Kaufpreise und Belege getrennt darunter.
struct TotalsBlock: View {
    @Environment(\.theme) private var theme
    let totals: Totals
    /// Überschrift, z. B. „Wohnzimmer, heutiger Neuwert“; sonst „Dein Hausrat, heutiger Neuwert“.
    var title: String = T("totals.title")

    var body: some View {
        VStack(alignment: .center, spacing: 6) {
            Text(title).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            // Mit Schätzanteil gerundet und mit „etwa“ (Messlatte Nr. 38); genau nur bei eigenen Angaben und Kaufpreisen.
            if totals.isApproximate, !totals.all.isZero {
                Text(T("approx.label")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
            }
            Text(totals.all.isZero ? Euro.euro(0) : totals.all.short(approximate: totals.isApproximate))
                .font(theme.heading(.largeTitle))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(T("totals.count", "\(totals.itemCount)", "\(totals.pieceCount)"))
                .font(theme.font(.footnote)).foregroundStyle(.secondary)
            HStack(spacing: 10) {
                part(T("totals.own"), Euro.euro(totals.own), .own)
                part(T("totals.estimated"), totals.estimated.isZero ? Euro.euro(0) : totals.estimated.short(approximate: true), .estimated)
                if totals.purchaseOnly > 0 {
                    part(T("totals.purchaseonly"), Euro.euro(totals.purchaseOnly), .purchase)
                }
            }
            .padding(.top, 4)
            // Kaufpreise und Belege sind Nachweise, kein heutiger Wert: eigene Zeile.
            Text(T("totals.purchases", Euro.euro(totals.purchaseSum), "\(totals.receiptCount)"))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
            if let open = totals.openNote {
                Text(open)
                    .font(theme.font(.caption, weight: .semibold)).foregroundStyle(.orange)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func part(_ title: String, _ value: String, _ source: ValueSource) -> some View {
        VStack(spacing: 4) {
            SourceTag(source: source)
            Text(value).font(theme.font(.subheadline, weight: .semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(title).font(theme.font(.caption2)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Fortschrittsbalken in der Akzentfarbe.
struct ShareBar: View {
    @Environment(\.theme) private var theme
    let value: Double
    var tint: Color?

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.secondary.opacity(0.15))
                Capsule().fill(tint ?? theme.accent).frame(width: proxy.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}

/// Aufnahme-Knopf oben in der Leiste: fest an seinem Platz, liegt nie über Inhalt.
struct ScanToolbarButton: View {
    @Environment(\.theme) private var theme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(T("scan.button"), systemImage: "camera.viewfinder")
                .labelStyle(.titleAndIcon)
                .font(theme.font(.subheadline, weight: .semibold))
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .tint(theme.accent)
    }
}
