import PhotoCore

extension CoreServices {
    /// Vergleich mit der Bestzeit und Bilanz sind frei: mit Plus, oder mit den Beispieldaten der Bildschirmfotos.
    var comparesBest: Bool { purchases.hasAccess || DemoData.unlocked }
}
