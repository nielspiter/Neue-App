import SwiftUI
import PhotoCore

/// Fristmarke: Signalgelb nur, wenn die Frist bald endet oder abgelaufen ist.
struct DueBadge: View {
    let trip: Trip

    var body: some View {
        let days = Rules.daysLeft(trip, now: .now)
        let text: String = {
            if days < 0 { return T("due.over") }
            if days == 0 { return T("due.today") }
            return days == 1 ? T("due.one") : T("due.days", days)
        }()
        let urgent = days <= 2
        Text(text)
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(urgent ? Palette.signal : Palette.chip, in: RoundedRectangle(cornerRadius: 5))
            .foregroundStyle(urgent ? Color.black : Palette.ink)
            .accessibilityLabel(text)
    }
}

/// Zweck als kleine Marke.
struct PurposeTag: View {
    let purpose: Purpose
    var selected = true

    var body: some View {
        Label(T(purpose.titleKey), systemImage: purpose.symbol)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(selected ? Palette.accent : Palette.chip, in: RoundedRectangle(cornerRadius: 5))
            .foregroundStyle(selected ? Palette.onAccent : Palette.ink)
    }
}

/// Eine Fahrt als Karte (Eingang, Fahrten).
struct TripCard: View {
    let trip: Trip
    var showDue = false
    var suggested: Purpose?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(routeText)
                    .textRole(.bodyStrong)
                    .lineLimit(2)
                Spacer(minLength: 8)
                Text(trip.distance > 0 ? "\(trip.distance.km) km" : "– km")
                    .font(.headline.monospacedDigit())
            }
            HStack {
                Text("\(trip.start.dayShort) · \(trip.start.timeShort)–\(trip.end.timeShort)")
                    .textRole(.note)
                    .foregroundStyle(Palette.muted)
                Spacer()
                if showDue { DueBadge(trip: trip) }
            }
            if let a = trip.odoStart {
                Text(T("trip.odo", a.odo, trip.odoEnd?.odo ?? "–"))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Palette.muted)
            }
            HStack(spacing: 6) {
                if let purpose = trip.purpose {
                    PurposeTag(purpose: purpose)
                } else if let suggested {
                    Text(T("inbox.suggestion", T(suggested.titleKey)))
                        .font(.caption)
                        .foregroundStyle(Palette.muted)
                }
                if trip.deleted { Text(T("trip.deleted")).font(.caption.weight(.semibold)).foregroundStyle(.red) }
                if Rules.classifiedLate(trip) { Text(T("trip.late")).font(.caption).foregroundStyle(Palette.signalText) }
                if !Rules.missing(trip).isEmpty && trip.purpose != nil && !trip.deleted {
                    Label(T("trip.incomplete"), systemImage: "exclamationmark.triangle.fill")
                        .font(.caption)
                        .foregroundStyle(Palette.signalText)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
    }

    private var routeText: String {
        let parts = [trip.from, trip.to].filter { !$0.trimmed.isEmpty }
        return parts.isEmpty ? T("trip.noRoute") : parts.joined(separator: " → ")
    }
}

/// Gelbe gestrichelte Zeile für eine Lücke in der Kilometerfolge (A6).
struct GapRow: View {
    let gap: OdometerGap

    var body: some View {
        Text(T("gap.text", gap.fromKm.odo, gap.toKm.odo, gap.km.km))
            .font(.caption)
            .foregroundStyle(Palette.signalText)
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.signalSoft, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Palette.signal, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])))
    }
}

/// Großer Knopf im Stil „block, solid“.
struct BlockButton: View {
    let title: String
    var systemImage: String?
    var outlined = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity, minHeight: 46)
            .foregroundStyle(outlined ? Palette.accent : Palette.onAccent)
            .background(outlined ? Color.clear : Palette.accent, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Palette.accent, lineWidth: outlined ? 1.5 : 0))
        }
        .buttonStyle(.plain)
    }
}

/// Zahl-Eingabe für Tachostände (ganze Kilometer).
struct OdometerField: View {
    let title: String
    @Binding var value: Double?

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", value: $value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .font(.body.monospacedDigit())
                .frame(maxWidth: 140)
        }
    }
}
