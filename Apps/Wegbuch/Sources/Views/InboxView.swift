import SwiftUI
import PhotoCore

/// Startseite „Eingang“ (Entwurf Eingang A1, Einordnen A1): offene Fahrten nach Frist, Wisch zum Einordnen,
/// „Alle bestätigen“ wie beim Leitbild („Alle prüfen“).
struct InboxView: View {
    @Environment(LogbookStore.self) private var store
    @Binding var sheet: Sheet?
    @State private var confirmedCount: Int?

    var body: some View {
        let open = store.openTrips
        NavigationStack {
            List {
                Section {
                    header(open)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 4, trailing: 16))
                }
                if let running = store.running {
                    Section {
                        Button { sheet = .record } label: {
                            Label(T("inbox.running", running.start.timeShort), systemImage: "record.circle")
                                .foregroundStyle(Palette.accent)
                        }
                    }
                }
                if open.isEmpty {
                    Section {
                        EmptyStateView(systemImage: "checkmark.circle", title: T("inbox.empty.title"),
                                       message: T("inbox.empty.message"), actionTitle: T("plus.manual")) { sheet = .newTrip }
                            .listRowBackground(Color.clear)
                    }
                } else {
                    Section {
                        ForEach(open) { trip in
                            let suggestion = store.suggestion(for: trip)
                            Button { sheet = .edit(trip) } label: {
                                TripCard(trip: trip, showDue: true, suggested: suggestion.purpose)
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button { classify(trip, .privat) } label: { Label(T("purpose.privat"), systemImage: Purpose.privat.symbol) }
                                    .tint(.gray)
                                Button { classify(trip, .commute) } label: { Label(T("purpose.commute"), systemImage: Purpose.commute.symbol) }
                                    .tint(Palette.muted)
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button { classify(trip, .business) } label: { Label(T("purpose.business"), systemImage: Purpose.business.symbol) }
                                    .tint(Palette.accent)
                            }
                        }
                    } footer: {
                        Text(T("inbox.swipeHint")).font(.caption).foregroundStyle(Palette.muted)
                    }
                    Section {
                        BlockButton(title: open.count == 1 ? T("inbox.confirmOne") : T("inbox.confirmAll", open.count),
                                    systemImage: "checkmark") {
                            confirmedCount = store.confirmAll()
                            Haptics.success()
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12))
                    }
                }
                if let error = store.lastError {
                    Section { Label(error, systemImage: "exclamationmark.octagon").foregroundStyle(.red) }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle(T("tab.inbox"))
        }
    }

    @ViewBuilder
    private func header(_ open: [Trip]) -> some View {
        if let oldest = open.first {
            let days = Rules.daysLeft(oldest, now: .now)
            Text(open.count == 1 ? T("inbox.header.one", dueText(days)) : T("inbox.header", open.count, dueText(days)))
                .textRole(.note)
                .foregroundStyle(days <= 2 ? Palette.signalText : Palette.muted)
        } else if let count = confirmedCount, count > 0 {
            Text(T("inbox.confirmed", count)).textRole(.note).foregroundStyle(Palette.muted)
        }
    }

    private func dueText(_ days: Int) -> String {
        if days < 0 { return T("due.over") }
        if days == 0 { return T("due.today") }
        return days == 1 ? T("due.one") : T("due.days", days)
    }

    private func classify(_ trip: Trip, _ purpose: Purpose) {
        if store.classify(trip, as: purpose) { Haptics.tick() }
    }
}
