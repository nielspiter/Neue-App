import SwiftUI
import PhotoCore

/// Neue Gestaltung von „Am Tisch“ (`LookVariant.bold`), wenn die Karte schon fotografiert und noch nichts gewählt ist: die passenden
/// Gerichte mit Preis und Passung auf einem Tuch, darüber die Nachfrage zur Allergie, darunter „Gericht auswählen“ und „Andere Speisekarte“.
struct OffeneKarte: View {
    @Environment(\.heute) private var heute
    let visit: Visit
    let analysis: MenuAnalysis
    let profile: DinerProfile
    let onScan: () -> Void
    /// Besuch öffnen, mit diesem Vorschlag ausgewählt.
    let onOpen: (Int) -> Void

    /// So lange nach dem Foto gilt die Karte noch als offen.
    static let frist: TimeInterval = 6 * 3600

    /// Letzte Karte der letzten Stunden, bei der noch nichts gewählt wurde.
    static func offen(_ letzter: Visit?, now: Date) -> Visit? {
        guard let letzter, letzter.chosenRank == nil, letzter.analysis?.isUsable == true,
              letzter.date > now.addingTimeInterval(-frist) else { return nil }
        return letzter
    }

    /// Maße: Auf kleinen iPhones stehen Titel, drei Gerichte und beide Knöpfe ohne Rollen im Bild.
    struct Masse: Equatable {
        let titel: CGFloat
        /// Breite des Tuchs mit den Tellern.
        let tuch: CGFloat
        let ersterTeller: CGFloat
        let teller: CGFloat
        let ersteZeile: CGFloat
        let zeile: CGFloat
        let luft: CGFloat

        static func fuer(hoehe: CGFloat) -> Masse {
            if hoehe < 830 { return Masse(titel: 28, tuch: 138, ersterTeller: 108, teller: 80, ersteZeile: 120, zeile: 92, luft: 8) }
            return Masse(titel: 30, tuch: 184, ersterTeller: 164, teller: 112, ersteZeile: 184, zeile: 126, luft: 14)
        }
    }

    private var masse: Masse { Masse.fuer(hoehe: UIScreen.main.bounds.height) }
    private var person: DinerProfile { visit.person(profile) }

    private var ort: String {
        let tag = MenuInsights.dayText(visit.date, now: max(heute ?? .distantPast, CoreClock.now))
        return visit.displayName + ", " + tag.lowercasedFirst
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            kopf.padding(.horizontal, 24)
            liste.padding(.vertical, masse.luft)
            knoepfe.padding(.horizontal, 24)
            if analysis.top.contains(where: { $0.beispielbild(person) != nil }) {
                Text(T("bild.hinweis"))
                    .font(.footnote)
                    .foregroundStyle(Farbe.neben)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24)
                    .padding(.top, 12)
            }
        }
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("table.open.none"))
                .schrift(masse.titel, .semibold, .largeTitle)
                .foregroundStyle(Farbe.tinte)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Text(ort).font(.body).foregroundStyle(Farbe.angabe).lineLimit(2)
            // Ohne Angaben im Profil bleibt der allgemeine Satz: Die Nachfrage fehlt nie.
            if let warnung = analysis.warnung(person) {
                Warnzeile(text: warnung).padding(.top, 2)
            } else {
                Allergiesatz()
            }
        }
        .padding(.top, 4)
    }

    private var liste: some View {
        VStack(spacing: 0) {
            ForEach(analysis.top.indices, id: \.self) { index in
                Button { onOpen(analysis.top[index].rank) } label: {
                    zeile(analysis.top[index], istErstes: index == 0)
                }
                .buttonStyle(.plain)
            }
        }
        .background(alignment: .leading) { Tischtuch().frame(width: masse.tuch).clipped() }
    }

    private func zeile(_ dish: TopDish, istErstes: Bool) -> some View {
        let teller: CGFloat = istErstes ? masse.ersterTeller : masse.teller
        return HStack(spacing: 0) {
            Speiseteller(bild: dish.beispielbild(person), durchmesser: teller, worte: dish.lesbareZutaten)
                .frame(width: masse.tuch)
            VStack(alignment: .leading, spacing: 2) {
                Text(dish.buttonName ?? dish.dish)
                    .font(istErstes ? .title3.weight(.semibold) : .body.weight(.semibold))
                    .foregroundStyle(Farbe.tinte)
                    .lineLimit(3)
                if dish.showsOriginal {
                    Text(dish.originalName).font(.subheadline).foregroundStyle(Farbe.neben).lineLimit(2)
                }
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    passung(dish)
                    Spacer(minLength: 0)
                    if let preis = MenuInsights.priceText(dish.price, currency: analysis.currency) {
                        Text(preis).font(.body.weight(.semibold)).monospacedDigit().fixedSize()
                    }
                }
                .foregroundStyle(Farbe.tinte)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 16)
            .padding(.trailing, 20)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: istErstes ? masse.ersteZeile : masse.zeile, alignment: .leading)
            .overlay(alignment: .top) { if !istErstes { Haarlinie() } }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// „Passt super, erst fragen“. Widerspricht das Gericht den heutigen Angaben, steht das statt der Passung da.
    @ViewBuilder private func passung(_ dish: TopDish) -> some View {
        if let einwand = analysis.objection(to: dish, profile: person) {
            Text(einwand).font(.subheadline.weight(.semibold))
        } else {
            Text(dish.shortReason(analysis.person(person, fuer: dish))).font(.subheadline)
        }
    }

    private var knoepfe: some View {
        VStack(spacing: 8) {
            Button(T("table.open.choose")) { onOpen(analysis.top.first?.rank ?? 1) }
                .buttonStyle(.primary)
                .accessibilityIdentifier("table.open.choose")
            Button {
                Haptics.tap()
                onScan()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "camera").accessibilityHidden(true)
                    Text(T("table.open.other"))
                }
            }
            .buttonStyle(.secondary)
            .accessibilityIdentifier("table.scan")
        }
    }
}

/// „Bei Allergien immer das Personal fragen.“ auf der Hauptseite.
struct Allergiesatz: View {
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Image(systemName: "exclamationmark.triangle").accessibilityHidden(true)
            Text(T("profile.ask")).fixedSize(horizontal: false, vertical: true)
        }
        .font(.subheadline)
        .foregroundStyle(Farbe.tinte)
        .accessibilityElement(children: .combine)
    }
}
