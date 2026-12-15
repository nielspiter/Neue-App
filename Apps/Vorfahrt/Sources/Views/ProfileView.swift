import SwiftUI
import StoreKit
import PhotoCore

/// Ich (Platz 1 „Termin groß, Kauf ehrlich“): Prüfungstermin groß, Einstellungen als Zeilen, ehrlicher Einmalkauf
/// mit „was gratis bleibt“, Datenhinweis, Hinweis „Übungsfragen, nicht der amtliche Katalog“.
struct ProfileView: View {
    @Environment(LearningStore.self) private var store
    @Environment(CoreServices.self) private var core
    @AppStorage(AppLang.key) private var language = ""
    @State private var editDate = false
    @State private var draftDate = Calendar.current.date(byAdding: .day, value: 30, to: .now)!
    @State private var showLanguages = false
    @State private var showSettings = false
    @State private var buying = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("me.yourExam")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 8)
                HStack(alignment: .lastTextBaseline) {
                    Text(store.data.examDate.map { $0.formatted(.dateTime.day().month(.twoDigits).locale(AppLang.locale)) } ?? T("me.noDate"))
                        .font(AppFont.hero).foregroundStyle(Palette.ink).minimumScaleFactor(0.5).lineLimit(1)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 0) {
                        if let d = store.daysLeft { Text(T("me.daysLeft", d)).font(AppFont.body).foregroundStyle(Palette.ink) }
                        UnderlineButton(title: T("me.change")) { draftDate = store.data.examDate ?? draftDate; editDate = true }
                    }
                }
                StopLine().padding(.top, 6)
                row(T("me.classCountry"), T("me.classCountryValue")) {}
                row(T("me.language"), language.isEmpty ? T("me.language.device") : AppLang.nativeName(language)) { showLanguages = true }
                row(T("me.settings"), "") { showSettings = true }
                purchaseBox.padding(.top, 22)
                Text(T("me.local")).font(AppFont.small).foregroundStyle(Palette.ink)
                    .padding(.leading, 12).padding(.vertical, 4)
                    .overlay(alignment: .leading) { Rectangle().fill(Palette.ok).frame(width: 3) }
                    .padding(.top, 20)
                Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 12)
            }
            .padding(.horizontal, 20).padding(.bottom, 24)
        }
        .sheet(isPresented: $editDate) { dateSheet.presentationDetents([.medium]) }
        .confirmationDialog(T("me.language"), isPresented: $showLanguages) {
            Button(T("me.language.device")) { language = "" }
            ForEach(AppLang.codes, id: \.self) { c in Button(AppLang.nativeName(c)) { language = c } }
        }
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                CoreSettingsView(onDeleteAllData: { store.deleteAll() }) {
                    Section { Text(T("legal.practice")).font(AppFont.small) }
                }
            }
        }
    }

    private func row(_ title: String, _ value: String, action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack {
                    Text(title).font(AppFont.body).foregroundStyle(Palette.ink)
                    Spacer()
                    Text(value).font(AppFont.body).foregroundStyle(Palette.muted)
                    Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(Palette.muted).accessibilityHidden(true)
                }
                .frame(minHeight: 52).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Rectangle().fill(Palette.line).frame(height: 1)
        }
    }

    private var purchaseBox: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("buy.title")).font(AppFont.head(24)).foregroundStyle(Palette.ink)
                Spacer()
                Text(core.purchases.lifetime?.displayPrice ?? T("buy.samplePrice")).font(AppFont.head(26)).foregroundStyle(Palette.ink)
            }
            if core.purchases.hasAccess {
                Text(T("buy.owned")).font(AppFont.bodyBold).foregroundStyle(Palette.ok)
            } else {
                Text(T("buy.terms")).font(AppFont.small).foregroundStyle(Palette.muted)
                Text(T("buy.what")).font(AppFont.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                Text(T("buy.free", FreeLimits.legQuestions, FreeLimits.examsPerDay, FreeLimits.signPhotos))
                    .font(AppFont.small).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                LaneButton(title: T("buy.button", core.purchases.lifetime?.displayPrice ?? T("buy.samplePrice"))) { buy() }
                    .disabled(buying)
                HStack { Spacer(); UnderlineButton(title: T("buy.restore")) { Task { _ = await core.purchases.restore() } }; Spacer() }
            }
        }
        .padding(18)
        .overlay(RoundedRectangle(cornerRadius: Radius.card).stroke(Palette.line, lineWidth: 1))
    }

    private var dateSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("me.yourExam")).font(AppFont.section).foregroundStyle(Palette.ink)
            DatePicker("", selection: $draftDate, in: Date()..., displayedComponents: .date)
                .datePickerStyle(.wheel).labelsHidden().environment(\.locale, AppLang.locale)
            LaneButton(title: T("common.save"), systemImage: "checkmark") { store.setExamDate(draftDate); editDate = false }
            UnderlineButton(title: T("me.noDateYet")) { store.setExamDate(nil); editDate = false }
        }
        .padding(20)
        .asphalt()
        .preferredColorScheme(.light)
    }

    private func buy() {
        guard let p = core.purchases.lifetime else { core.isPaywallPresented = true; return }
        buying = true
        Task { defer { buying = false }; _ = try? await core.purchases.purchase(p) }
    }
}
