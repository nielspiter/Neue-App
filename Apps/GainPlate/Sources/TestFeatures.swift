import Foundation

/// GP-0320 (Koordinator 9.12.): zweite, von Apple unabhängige Sperre für alles, was nur in Test-Fassungen erscheinen darf
/// (Seite „Vorschau“, Testkarte „Fassung 1/Stufe 2“, Testmodus Tiefe). Der Belegname „sandboxReceipt“ allein ist kein
/// sicherer Schutz gegenüber Apples Prüfung. VOR JEDER EINREICHUNG auf `false` stellen (STORE.md, „Offen vor dem
/// Einreichen“); dann erscheint nichts davon, egal welcher Beleg vorliegt.
enum TestFeatures {
    static let inThisBuild: Bool = true
}
