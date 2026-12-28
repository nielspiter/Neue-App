import SwiftUI
import PhotoCore

/// Fester Hinweis „Vor dem Verkauf klären“ statt Verkaufsrat und Anzeigentext: bei der zuständigen Behörde fragen, mit Leitfaden.
struct KlaerungBlock: View {
    let arten: [Klaerung]
    @State private var showGuide = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            StatusPunkt(text: T("clear.title"), color: Inv.warn, size: 17)
            Text(T("clear.lead")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(arten) { art in
                Text(art.text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            InvLink(title: T("clear.guide")) { showGuide = true }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Inv.card, in: RoundedRectangle.invCard)
        .accessibilityElement(children: .contain)
        .sheet(isPresented: $showGuide) {
            NavigationStack {
                AntiqueGuideDetail(guide: .clear)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { showGuide = false } } }
            }
        }
    }
}

/// Gesichertes Beispiel einer früheren Fassung: Was es ist und wie daraus eine echte Einschätzung wird.
struct BeispielHinweis: View {
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            StatusPunkt(text: T("row.example"), color: Inv.warn, size: 17)
            Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Inv.card, in: RoundedRectangle.invCard)
    }
}

/// Weitere Fotos der ersten Einschätzung (Marke, Unterseite, Schaden), einzeln zu entfernen.
struct WeitereFotos: View {
    @Binding var fotos: [Data]
    let onChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(fotos.enumerated()), id: \.offset) { index, data in
                if let image = UIImage(data: data) {
                    HStack(spacing: 12) {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: 96, height: 96)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .accessibilityLabel(T("photos.more"))
                        Button(role: .destructive) {
                            guard fotos.indices.contains(index) else { return }
                            fotos.remove(at: index)
                            onChange()
                        } label: {
                            Text(T("check.photo.remove")).font(InvFont.text(15, relativeTo: .subheadline))
                                .multilineTextAlignment(.leading).frame(minHeight: 44)
                        }
                        Spacer(minLength: 0)
                    }
                }
            }
        }
    }
}
