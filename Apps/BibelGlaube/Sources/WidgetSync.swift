import Foundation
import PhotoCoreShared

/// Legt die Tagesverse für das Widget bereit. Geschrieben wird nur, wenn sich etwas geändert hat (Übersetzung oder Sprache).
@MainActor
enum WidgetSync {
    static func data(in translation: Translation) -> VerseWidgetData {
        let bible = Bible.text(translation)
        return VerseWidgetData(title: T("today.verse"), edition: translation.title, verses: DailyVerse.list.map { ref in
            // Wortgleich mit „Heute“.
            VerseWidgetData.Verse(text: Bible.quote(bible?.text(ref) ?? ""), place: ref.label(in: translation))
        })
    }

    static func refresh(_ translation: Translation = Prefs.translation, store: SharedSnapshot = VerseWidgetData.store) {
        guard store.isAvailable, let new = data(in: translation).encoded, store.string(VerseWidgetData.key) != new else { return }
        store.update { $0.set(new, for: VerseWidgetData.key) }
    }
}
