import SwiftUI
import SwiftData
import PhotoCore

/// Start "Am Tisch": Hunger einstellen, Speisekarte fotografieren, offene Entscheidung, letzte Restaurants.
struct TableView: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]
    @AppStorage(Hunger.storageKey) private var hungerRaw = Hunger.normal.rawValue
    let onScan: () -> Void
    let onShowPlaces: () -> Void

    private var profile: DinerProfile { DinerProfile(answers: OnboardingStore.load()) }

    /// Letzte Karte der letzten Stunden, bei der noch nichts gewählt wurde.
    private var openDecision: Visit? {
        guard let last = visits.first, last.chosenRank == nil, last.analysis?.isUsable == true,
              last.date > Date.now.addingTimeInterval(-6 * 3600) else { return nil }
        return last
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    scanCard
                    if let openDecision { openCard(openDecision) }
                    goalCard
                    if !visits.isEmpty { recent }
                    tipCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)   // Kamera-Knopf ist hier ausgeblendet, die Hunger-Knöpfe starten die Kamera
            }
            .screenBackground()
            .navigationTitle(greeting)
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<11: return T("table.morning")
        case 11..<15: return T("table.lunch")
        case 15..<18: return T("table.afternoon")
        default: return T("table.evening")
        }
    }

    // MARK: Speisekarte fotografieren

    private var scanCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("table.scan.title")).font(theme.heading(.title2))
                    Text(T("table.scan.sub")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("table.hunger")).font(theme.font(.footnote, weight: .semibold)).foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        ForEach(Hunger.allCases) { hunger in
                            hungerButton(hunger)
                        }
                    }
                }
                if !core.purchases.hasAccess {
                    InfoPill(T("table.free", core.gate.freeScansLeft), systemImage: "camera", tint: theme.accent)
                }
            }
        }
    }

    private func hungerButton(_ hunger: Hunger) -> some View {
        let selected = hungerRaw == hunger.rawValue
        return Button {
            Haptics.tick()
            hungerRaw = hunger.rawValue
            onScan()   // Ein Tipper: Hunger wählen öffnet sofort die Kamera.
        } label: {
            VStack(spacing: 6) {
                Image(systemName: hunger.symbol).font(.title3)
                Text(hunger.title).font(theme.font(.caption, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .foregroundStyle(selected ? theme.onAccent : .primary)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.08)))
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityHint(T("table.hunger.hint"))
    }

    // MARK: Offene Entscheidung

    private func openCard(_ visit: Visit) -> some View {
        NavigationLink { VisitDetailView(visit: visit) } label: {
            Card {
                HStack(spacing: 14) {
                    Image(systemName: "hourglass")
                        .font(.title2)
                        .foregroundStyle(theme.accent)
                        .frame(width: 40)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("table.open.title")).font(theme.font(.headline, weight: .semibold))
                        Text(T("table.open.sub", visit.displayName)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Ziel

    private var goalCard: some View {
        Card {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: profile.goal.symbol)
                    .font(.title2)
                    .foregroundStyle(theme.accent)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(theme.accent.opacity(0.12)))
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("table.goal", profile.goal.title)).font(theme.font(.headline, weight: .semibold))
                    Text(profile.goal.subtitle).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    if !profile.restrictions.isEmpty {
                        FlowLayout(spacing: 6) {
                            ForEach(profile.restrictions) { Chip($0.title, systemImage: $0.symbol) }
                        }
                    }
                    Text(T("table.goal.change")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: Zuletzt

    private var recent: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("table.recent"))
            ForEach(visits.prefix(2)) { visit in
                NavigationLink { VisitDetailView(visit: visit) } label: { VisitRow(visit: visit) }
                    .buttonStyle(.plain)
            }
            Button(T("table.recent.all"), action: onShowPlaces)
                .font(theme.font(.subheadline, weight: .semibold))
        }
    }

    // MARK: Tipp des Tages

    private var tipCard: some View {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 1
        return Label(T("tip.\(day % 7)"), systemImage: "lightbulb.fill")
            .font(theme.font(.footnote))
            .foregroundStyle(.secondary)
            .padding(.top, 4)
    }
}

/// Zeile für einen Besuch.
struct VisitRow: View {
    @Environment(\.theme) private var theme
    let visit: Visit

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                Group {
                    if let data = visit.photo, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        ZStack { theme.accent.opacity(0.12); Image(systemName: "menucard").foregroundStyle(theme.accent) }
                    }
                }
                .frame(width: 48, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(visit.displayName).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    Text(visit.chosenRank == nil ? T("visit.notChosen") : visit.chosenDish)
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                    Text(visit.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.tertiary)
                }
                Spacer()
                if visit.chosenRank != nil {
                    let unsure = visit.chosenCertainty == .low
                    let word = unsure ? T("certainty.low") : MenuInsights.fitWord(visit.chosenFit)
                    Text(word)
                        .font(theme.font(.caption, weight: .bold))
                        .foregroundStyle(unsure ? AnyShapeStyle(.secondary) : AnyShapeStyle(theme.accent))
                        .multilineTextAlignment(.trailing)
                        .accessibilityLabel(unsure ? word : T("dish.fit.a11y", word))
                }
            }
        }
    }
}
