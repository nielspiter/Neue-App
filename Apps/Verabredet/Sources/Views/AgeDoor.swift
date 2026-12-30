import SwiftUI
import PhotoCore

/// Vor dem Hauptbereich, nur wenn das Geburtsjahr nicht reicht: Wer in diesem Jahr 18 wird, nennt das genaue Datum. Unter 18 bleibt die App
/// bis zum Geburtstag zu (`AgeRule.door`). Alle anderen sehen diese Seite nie.
struct AgeDoor<Content: View>: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    private let content: Content

    init(@ViewBuilder content: () -> Content) { self.content = content() }

    private var door: AgeRule.Door {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotAgeDoor") { return .askDate }
        #endif
        return AgeRule.door(toldYear: OnboardingStore.load().int("birthYear"), birthDate: dating.me.birthDate, now: nav.now)
    }

    var body: some View {
        switch door {
        case .open: content
        case .askDate: AgeQuestion()
        case .locked: AgeLocked()
        }
    }
}

/// Das genaue Geburtsdatum, mit Rückfrage gegen Vertippen: Danach gilt es.
private struct AgeQuestion: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @State private var birth: Date?
    @State private var asking = false

    private var suggested: Date { AgeRule.suggestedBirthDate(year: OnboardingStore.load().int("birthYear"), now: nav.now) }
    private var chosen: Date { birth ?? suggested }

    var body: some View {
        FootPage {
            Txt(T("age.door.title"), .title).padding(.top, 34).accessibilityAddTraits(.isHeader)
            Txt(T("age.door.body")).padding(.top, 8)
            DatePicker(T("edit.birth"), selection: Binding(get: { chosen }, set: { birth = $0 }), in: ...Date.now, displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .environment(\.locale, AppLang.locale)
                .environment(\.calendar, TextLanguage.calendar)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
        } foot: {
            Pill(C("common.continue")) { asking = true }.accessibilityIdentifier("ageContinue")
            FootLine(text: T("edit.birth.footer"), centered: true)
        }
        .paperBackground()
        .alert(T("edit.birth"), isPresented: $asking) {
            Button(T("edit.birth.askYes")) {
                var me = dating.me
                me.birthDate = chosen
                dating.saveProfile(me)
            }
            Button(T("edit.birth.askNo"), role: .cancel) {}
        } message: {
            Text(T("edit.birth.ask", chosen.numericDay))
        }
    }
}

/// Noch keine 18.
private struct AgeLocked: View {
    var body: some View {
        FootPage {
            Txt(T("edit.birth.minor"), .title).padding(.top, 34).accessibilityAddTraits(.isHeader)
            Txt(T("age.locked.body")).padding(.top, 8)
        } foot: {
            EmptyView()
        }
        .paperBackground()
    }
}
