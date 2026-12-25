import SwiftUI
import UIKit

/// GP-0374 („Dein Tag auf einem Teller“): die eine große Zahl, ein Satz, darunter der Teller. Gleich in jeder Schriftgröße;
/// bei Bedienungshilfen-Schriftgrößen wachsen Zahl und Teller. Regeln in `Z2Intake`; Farben und Maße nur aus `SurfaceStyle`.
/// Antippen öffnet die Tagesübersicht, ein Stück des Tellers seine Mahlzeit. Nur dort, wo `NewTodayView` Zahlen zeigt
/// (nie im Schutzfall).
struct Z2IntakeCard: View {
    let values: Z2Intake.Values
    /// GP-0371 (P18): mit dem Zielbereich; bis zu dessen Ende heißt es „im Zielbereich“, nicht „über dem Tagesziel“.
    private var shown: Z2Intake.Values { Z2Intake.values(values, range: range) }
    var plate: Z2PlateDay? = nil
    var range: Z2TargetRange.Range? = nil
    var photos: [UUID: UIImage] = [:]
    var planned: [(kcal: Double, kind: TodayTimeGroups.Kind)] = []
    /// Erster Tag ohne Eintrag: Satz, was als Nächstes geschieht, und ein Kamerazeichen auf dem leeren Teller.
    var isFirstDay: Bool = false
    var onOpenMeal: ((UUID) -> Void)? = nil
    var onCamera: (() -> Void)? = nil
    var onOpenDay: (() -> Void)? = nil
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.sectionSpacing) {
            VStack(alignment: .leading, spacing: 2) {
                Z2BigNumber(number: Z2Intake.secondNumber(shown).map { Z2Units.energyNumber($0) } ?? "–",
                            words: Z2Units.sentence(Z2Intake.plateLabelKey(shown)))
                sentence
            }
            .contentShape(Rectangle())
            .onTapGesture { onOpenDay?() }
            if let plate {
                Group {
                    if isFirstDay, let onCamera { firstPlate(plate, action: onCamera) } else { dayPlate(plate) }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(onOpenDay == nil ? [] : .isButton)
        .accessibilityAction { onOpenDay?() }
        .accessibilityActions {
            if isFirstDay, let onCamera { Button(T("gp374.first.plate")) { onCamera() } }
            ForEach(plate?.segments ?? []) { segment in
                Button(T("gp370.plate.open", segment.name)) { onOpenMeal?(segment.id) }
            }
        }
    }

    private func dayPlate(_ plate: Z2PlateDay) -> some View {
        Z2PlateDayView(plate: plate, photos: photos, onOpenMeal: { onOpenMeal?($0) }, onOpenDay: { onOpenDay?() })
    }

    /// Leerer Teller, der ganz angetippt werden kann.
    private func firstPlate(_ plate: Z2PlateDay, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Z2PlateRing(plate: plate, side: Z2PlateDayView.side(isAccessibilitySize: false), showsWords: true)
                VStack(spacing: style.spacing.s) {
                    Image(systemName: "camera")
                        .font(.largeTitle.weight(.light))
                        .imageScale(.large)
                        .dynamicTypeSize(.large) // feste Größe auf dem Teller, wie der Teller selbst
                        .frame(height: 44)
                    Text(T("gp374.first.plate"))
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 200)
                }
                .foregroundColor(style.accentTint.color)
            }
        }
        .buttonStyle(.borderless)
    }

    @ViewBuilder private var sentence: some View {
        if isFirstDay {
            line(T("gp374.first.sentence"))
        } else {
            switch Z2Intake.sentence(shown, planned: planned) {
            case .reached(let key)?: line(T(key))
            case .inside(let low, let high)?:
                line(Z2Units.sentence("gp374.range.inside", Z2Units.energyNumber(low), Z2Units.energyNumber(high)),
                     isGood: true)
            case .band(let low, let high)?:
                line(Z2Units.sentence("gp300.range.band", Z2Units.energyNumber(low), Z2Units.energyNumber(high)))
            case nil: EmptyView()
            }
        }
    }

    private func line(_ text: String, isGood: Bool = false) -> some View {
        Text(text)
            .font(.callout.weight(isGood ? .semibold : .regular))
            .foregroundColor(isGood ? style.balanceGood.color : style.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Vorlesetext: Gegessenes und Rest, danach derselbe Satz wie auf dem Bild.
    private var spoken: String {
        let base: String = Z2Intake.accessibilityText(shown)
        if isFirstDay { return base + ". " + T("gp374.first.sentence") }
        switch Z2Intake.sentence(shown, planned: planned) {
        case .reached(let key)?: return base + ". " + T(key)
        case .band(let low, let high)?:
            return base + ". " + Z2Units.sentence("gp300.range.band", Z2Units.energyNumber(low), Z2Units.energyNumber(high))
        default: return base
        }
    }
}
