import SwiftUI
import PhotoCore

/// Hinweis „Vor dem Verkauf klären“ statt Verkaufsrat und Anzeigentext: bei der zuständigen Behörde fragen, mit Leitfaden.
/// Mit `freigabe` kann der Mensch ihn aufheben; dann bleibt er klein stehen und lässt sich zurücknehmen.
struct KlaerungBlock: View {
    let gefunden: [Klaerung.Befund]
    /// Leer = nur lesen (in der vollständigen Einschätzung).
    var freigabe: Binding<String>?
    /// Neue Gestaltung des Ergebnisses: mit Warnzeichen auf eigener Fläche, eine Textgröße und jeder Satz für sich.
    private let gegliedert: Bool
    @State private var showGuide = false
    /// Zugeklappt stehen Titel, Grund und Bitte da; aufgeklappt auch die zuständige Stelle, der Leitfaden und die Antworten. In der neuen
    /// Gestaltung stehen die Antworten immer da: Erst mit ihnen zeigt die Seite einen Preis.
    @State private var auf: Bool

    init(gefunden: [Klaerung.Befund], freigabe: Binding<String>? = nil, startsOpen: Bool = true, gegliedert: Bool = false) {
        self.gefunden = gefunden
        self.gegliedert = gegliedert
        self.freigabe = freigabe
        _auf = State(initialValue: startsOpen)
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
            Button { withAnimation(.easeOut(duration: 0.2)) { auf.toggle() } } label: { if gegliedert { absaetze(arten) } else { kopf(arten) } }
                .buttonStyle(.plain)
                .accessibilityValue(auf ? T("inv.section.open") : T("inv.section.closed"))
            if auf {
                ForEach(arten) { art in
                    Text(art.text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(gegliedert ? Inv.ink : Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                }
                InvLink(title: T("clear.guide")) { showGuide = true }
            }
            if gegliedert, let freigabe {
                Antwortpaar(nein: { freigabe.wrappedValue = Klaerung.freigabe(.nein, gefunden) },
                            gefragt: { freigabe.wrappedValue = Klaerung.freigabe(.gefragt, gefunden) })
                    .padding(.top, 4)
            } else if auf, let freigabe {
                KnopfPaar {
                    Button(T("clear.no")) { freigabe.wrappedValue = Klaerung.freigabe(.nein, gefunden) }.buttonStyle(.leise)
                    Button(T("clear.asked")) { freigabe.wrappedValue = Klaerung.freigabe(.gefragt, gefunden) }.buttonStyle(.leise)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .padding(.horizontal, gegliedert ? 12 : 0)
        .background {
            if gegliedert { RoundedRectangle.invCard.fill(Inv.warn.opacity(0.16)).overlay { RoundedRectangle.invCard.strokeBorder(Inv.warn, lineWidth: 1) } }
        }
        .overlay(alignment: .top) { if !gegliedert { Rectangle().fill(Inv.line).frame(height: 1) } }
        .overlay(alignment: .bottom) { if !gegliedert { Rectangle().fill(Inv.line).frame(height: 1) } }
        .accessibilityElement(children: .contain)
        .klaerungsLeitfaden($showGuide)
    }
}

extension KlaerungBlock {
    /// Immer zu sehen: worum es geht und dass vor einem Verkauf die Behörde zu fragen ist.
    fileprivate func kopf(_ arten: [Klaerung]) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().fill(Inv.warn).frame(width: 9, height: 9).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("clear.title")).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                Text(arten.map(\.name).joined(separator: " · ")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.ink)
                Text(T("clear.lead")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue)
                .rotationEffect(.degrees(auf ? 180 : 0)).accessibilityHidden(true)
        }
        .contentShape(Rectangle())
    }

    /// Überschrift, darunter worum es geht und was zu tun ist, mit Abstand was bis dahin fehlt: Auf dieser Seite auch der Preis.
    /// Alles unter der Überschrift hat eine Größe.
    fileprivate func absaetze(_ arten: [Klaerung]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill").font(InvFont.begrenzt(17, bis: 28)).foregroundStyle(Inv.warn)
                    .accessibilityHidden(true)
                Text(T("clear.title")).font(InvFont.begrenzt(19, bis: 30, weight: .semibold))
                Spacer(minLength: 4)
                Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue)
                    .rotationEffect(.degrees(auf ? 180 : 0)).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 1) {
                absatz(arten.map(\.name).joined(separator: " · "), .semibold)
                absatz(Self.bitte[0])
            }
            absatz(Self.bitte[1])
        }
        .foregroundStyle(Inv.ink)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func absatz(_ text: String, _ weight: Font.Weight = .regular) -> some View {
        Text(text).font(InvFont.begrenzt(15, bis: 24, relativeTo: .subheadline, weight: weight))
    }

    /// Immer zwei Sätze: was zu tun ist und was bis dahin fehlt.
    static var bitte: [String] { Array(saetze(T("clear.lead")).prefix(1)) + [T("clear.until")] }

    /// Einzelne Sätze, jeder mit seinem Punkt; kein Wort geht verloren.
    static func saetze(_ text: String) -> [String] {
        let teile: [String] = text.components(separatedBy: ". ")
        return teile.enumerated().map { index, teil in index < teile.count - 1 ? teil + "." : teil }
    }
}

/// Die beiden Antworten im gegliederten Hinweis: gleich breit, gleich hoch und einzeilig; passt das nicht, untereinander.
struct Antwortpaar: View {
    let nein: () -> Void
    let gefragt: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { beide }
            VStack(spacing: 8) { beide }
        }
    }

    @ViewBuilder
    private var beide: some View {
        knopf(T("clear.no"), nein)
        knopf(T("clear.asked"), gefragt)
    }

    private func knopf(_ titel: String, _ tun: @escaping () -> Void) -> some View {
        Button(action: tun) {
            ZStack {
                // Beide Wörter messen mit: So sind die Knöpfe gleich breit, und es zeigt sich, ob sie nebeneinander passen.
                wort(T("clear.no")).hidden()
                wort(T("clear.asked")).hidden()
                wort(titel)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(Inv.paper, in: Capsule())
            .overlay { Capsule().strokeBorder(Inv.warn, lineWidth: 1) }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(titel)
    }

    private func wort(_ text: String) -> some View {
        Text(text).font(InvFont.begrenzt(15, bis: 24, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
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
