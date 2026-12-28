import SwiftUI
import PhotoCore

/// Hinweis „Vor dem Verkauf klären“ statt Verkaufsrat und Anzeigentext: bei der zuständigen Behörde fragen, mit Leitfaden.
/// Mit `freigabe` kann der Mensch ihn aufheben; dann bleibt er klein stehen und lässt sich zurücknehmen.
struct KlaerungBlock: View {
    let gefunden: [Klaerung.Befund]
    /// Leer = nur lesen (in der vollständigen Einschätzung).
    var freigabe: Binding<String>?
    @State private var showGuide = false

    init(gefunden: [Klaerung.Befund], freigabe: Binding<String>? = nil) {
        self.gefunden = gefunden
        self.freigabe = freigabe
    }

    init(arten: [Klaerung]) { self.init(gefunden: arten.map { Klaerung.Befund(art: $0) }) }

    private var offen: [Klaerung] { Klaerung.offen(gefunden, freigabe?.wrappedValue ?? "") }

    @ViewBuilder
    var body: some View {
        if !offen.isEmpty {
            hinweis(offen)
        } else if !gefunden.isEmpty, let freigabe, let antwort = Klaerung.antwort(freigabe.wrappedValue) {
            VStack(alignment: .leading, spacing: 2) {
                Text(antwort.text).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
                InvLink(title: T("clear.undo")) { freigabe.wrappedValue = "" }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .contain)
        }
    }

    private func hinweis(_ arten: [Klaerung]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            StatusPunkt(text: T("clear.title"), color: Inv.warn, size: 17)
            Text(T("clear.lead")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(arten) { art in
                Text(art.text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            InvLink(title: T("clear.guide")) { showGuide = true }
            if let freigabe {
                KnopfPaar {
                    Button(T("clear.no")) { freigabe.wrappedValue = Klaerung.freigabe(.nein, gefunden) }.buttonStyle(.leise)
                    Button(T("clear.asked")) { freigabe.wrappedValue = Klaerung.freigabe(.gefragt, gefunden) }.buttonStyle(.leise)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Inv.card, in: RoundedRectangle.invCard)
        .accessibilityElement(children: .contain)
        .klaerungsLeitfaden($showGuide)
    }
}

/// Fester Satz an jedem Verkaufsweg und über jedem Anzeigentext, auch wenn weder Wortliste noch KI etwas gemeldet haben.
struct VerkaufHinweis: View {
    @State private var showGuide = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("clear.always")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
            InvLink(title: T("clear.guide")) { showGuide = true }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .klaerungsLeitfaden($showGuide)
    }
}

private extension View {
    func klaerungsLeitfaden(_ zeigen: Binding<Bool>) -> some View {
        sheet(isPresented: zeigen) {
            NavigationStack {
                AntiqueGuideDetail(guide: .clear)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { zeigen.wrappedValue = false } } }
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
