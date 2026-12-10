import SwiftUI
import PhotoCore

/// WW-0264 (O-4, Soll D der Prüfung „Verkauft und danach“, nur Vorschau „Einnahmen neu“): „Deine Verkäufe in Zahlen“.
/// Nur aus Daten, die es gibt: je Monat und je Börse Anzahl und Summe, dazu der Abstand zwischen deinen Eingaben „online“
/// und „verkauft“ (nur Sachen mit beiden Zeitpunkten, mit Anzahl). Keine Verkaufsdauer, keine Vorhersage, kein Vergleich
/// mit anderen, keine Gebühren. Jede Zeile fehlt, wenn ihre Daten fehlen.
struct EarningsNumbersCard: View {
    let months: [MonthEarning]
    let perBoerse: [EarningsLedger.PerBoerse]
    let gap: EarningsOne.EntryGap?
    let currency: EarningsOne.Currency

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("earn3.title")).textRole(.bodyStrong).accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
            if !months.isEmpty {
                Text(T("earn3.byMonth")).textRole(.note).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(months) { month in
                    Text(T("earn3.line", month.month.formatted(.dateTime.month(.wide).year()), month.sold,
                           EarningsOne.money(month.earned, currency: currency)))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if !perBoerse.isEmpty {
                Text(T("earn3.byBoerse")).textRole(.note).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(perBoerse, id: \.boerse) { row in
                    let name = Boerse.ID(rawValue: row.boerse).map { Boerse.find($0).name } ?? T("earn2.unknownBoerse")
                    Text(T("earn3.line", name, row.count, EarningsOne.money(row.revenue, currency: currency)))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let gap {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("earn3.gap.title")).textRole(.note).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("earn3.gap", gap.meanDays, gap.count))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
            Text(T("earn3.note")).textRole(.note).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

/// WW-0263 (N1, nur Vorschau „Einnahmen neu“): Sachen, die du als online bestätigt hast; Tippen öffnet den Fahrplan mit dem
/// Blatt „Für wie viel hast du verkauft?“ (derselbe Weg wie „Als verkauft eintragen“ im Stapel). Die Liste liest den Stand
/// jeder Sache beim Zeichnen, eine eben verkaufte Sache fällt also heraus.
struct SellableListView: View {
    let items: [ClosetItem]

    var body: some View {
        let sellable = EarningsOne.sellable(items)
        List {
            Section {
                Text(T("earn3.sell.lead")).fixedSize(horizontal: false, vertical: true)
            }
            if sellable.isEmpty {
                Text(T("earn3.sell.none")).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(sellable) { item in
                    NavigationLink { SellPlanView(item: item, asksSold: true) } label: {
                        HStack(spacing: 12) {
                            ItemThumb(data: item.photo, size: 40)
                                .accessibilityHidden(true)
                            Text(Selling.safeTitle(of: item)).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
        .navigationTitle(T("earn3.sell"))
    }
}
