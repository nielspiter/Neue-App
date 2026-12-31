import SwiftUI
import PhotoCore

/// Die eine Frage vor dem Grundriss: „Welche Räume hast du?“. In üblicher Schrift stehen die Räume in zwei Spalten, damit alle auch auf dem
/// kleinen iPhone über dem Knopf zu sehen sind; bei großer Schrift untereinander, gleich nach der Frage. Über dem Knopf endet das erste Bild
/// immer mit einem ganzen Raum. Der Knopf geht auch ohne Wahl weiter (`Household.chosenRooms`).
struct RoomsQuestion: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    let question: OnboardingQuestion
    let onFinish: (OnboardingAnswers) -> Void
    @State private var answers = OnboardingStore.load()

    private var big: Bool { typeSize.isAccessibilitySize }
    /// Ab hier wären die Namen in zwei Spalten zu eng.
    private var isSingle: Bool { typeSize >= .xxLarge }
    private var rooms: [RoomKind] { AppRecipe.roomChoices }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                FoldStack(fold: geo.size.height, maxGap: .greatestFiniteMagnitude, edge: 20) {
                    PageTitle(question.title)
                        .padding(.horizontal, PageGrid.side)
                        .padding(.top, big ? PageGrid.top : 16)
                    if !big { sub.padding(.top, 8) }
                    Color.clear.frame(height: big ? 12 : 18)
                    if isSingle {
                        ForEach(rooms) { choice($0).padding(.horizontal, PageGrid.side).padding(.bottom, 8) }
                    } else {
                        ForEach(Array(stride(from: 0, to: rooms.count, by: 2)), id: \.self) { start in
                            pair(start).padding(.horizontal, PageGrid.side).padding(.bottom, 7)
                        }
                    }
                    if big {
                        sub.padding(.top, 12)
                        price.padding(.horizontal, PageGrid.side).padding(.top, 10)
                    }
                }
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .bottomAction {
            VStack(spacing: 8) {
                Button(T("q.finish")) {
                    Haptics.tap()
                    onFinish(answers)
                }
                .buttonStyle(MainButton())
                // In größter Schrift nur so groß, dass für die Räume darüber Platz bleibt; der Preis rollt dann mit dem Text.
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityIdentifier("rooms.next")
                if !big { price }
            }
        }
        .planPage()
    }

    private var sub: some View {
        Text(question.subtitle ?? "").font(.body).foregroundStyle(Tone.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, PageGrid.side)
    }

    private func pair(_ start: Int) -> some View {
        HStack(spacing: 8) {
            choice(rooms[start])
            if start + 1 < rooms.count { choice(rooms[start + 1]) } else { Color.clear.frame(maxWidth: .infinity, maxHeight: 1) }
        }
    }

    private func choice(_ room: RoomKind) -> some View {
        let isOn = answers.list(question.id).contains(room.rawValue)
        return Button {
            Haptics.tick()
            answers[question.id] = Self.toggled(room, in: answers.list(question.id))
        } label: {
            HStack(spacing: 8) {
                Text(room.title).font(.body.weight(.medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: 0)
                Image(systemName: isOn ? "checkmark.square.fill" : "square")
                    .font(.system(size: big ? 28 : 20))
                    .foregroundStyle(isOn ? Tone.onLine : Tone.mute)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(isOn ? Tone.onLine : Tone.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .background(isOn ? Tone.line : Tone.page, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                if !isOn { RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Tone.rule, lineWidth: 1) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressDim())
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("rooms.\(room.rawValue)")
    }

    /// An- und abwählen, in der Reihenfolge des Antippens; `nil` = nichts gewählt (reine Logik, getestet).
    nonisolated static func toggled(_ room: RoomKind, in chosen: [String]) -> String? {
        var ids = chosen
        if let position = ids.firstIndex(of: room.rawValue) { ids.remove(at: position) } else { ids.append(room.rawValue) }
        return ids.isEmpty ? nil : ids.joined(separator: ",")
    }

    // MARK: Preis

    /// Was gratis ist und was Premium kostet, steht schon hier; Wortlaut wie im Kern.
    @ViewBuilder private var price: some View {
        if !core.purchases.hasAccess {
            Text(priceHint).font(.footnote).foregroundStyle(Tone.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var priceHint: String {
        let free: Int = core.gate.freeScans
        let purchases = core.purchases
        if let product = purchases.yearly ?? purchases.monthly {
            let period: String = CoreText.current(product.id == purchases.config.yearlyID ? "period.year" : "period.month")
            return Self.priceText(free: free, price: product.textPrice, period: period, trial: purchases.trialDays(for: product))
        }
        #if DEBUG
        if UserDefaults.standard.object(forKey: "shotStage") != nil {
            let sample: String = purchases.config.sampleYearlyPrice.formatted(.currency(code: "EUR").locale(AppLang.locale))
            return Self.priceText(free: free, price: sample, period: CoreText.current("period.year"), trial: purchases.config.trialDays)
        }
        #endif
        return String(format: CoreText.current("onboarding.price.free"), free)
    }

    private static func priceText(free: Int, price: String, period: String, trial: Int) -> String {
        if trial > 0 { return String(format: CoreText.current("onboarding.price.trial"), free, price, period, trial) }
        return String(format: CoreText.current("onboarding.price"), free, price, period)
    }
}
