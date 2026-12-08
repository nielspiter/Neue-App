import Foundation

/// WW-0100: Leitung zu eBay mit dem Zeichen des Nutzers (Sell Inventory und Media API). UNGEPRÜFT BIS SANDBOX.
/// Zweiter eigener Netzweg der App neben `EbayProxyExchange`: nur zu eBay, nur auf Tipp „Bei eBay veröffentlichen“,
/// Inhalt nur das Inserat dieses Teils und seine Fotos. Im Datenblatt (APP.md) genannt, in `DataSheetTests` zugelassen.
struct EbayHTTPLine: EbaySell.Line, EbayImageUploader {
    static let apiBase = URL(string: "https://api.ebay.com")!
    static let mediaURL = URL(string: "https://apim.ebay.com/commerce/media/v1_beta/image/create_image_from_file")!
    var session: URLSession = .shared

    func send(_ request: EbaySell.Request, token: String) async throws -> (status: Int, body: Data) {
        var http = URLRequest(url: Self.apiBase.appendingPathComponent(request.path))
        http.httpMethod = request.method
        http.httpBody = request.body
        for (name, value) in request.headers { http.setValue(value, forHTTPHeaderField: name) }
        http.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await session.data(for: http)
        return ((response as? HTTPURLResponse)?.statusCode ?? 0, data)
    }

    func hostImage(_ jpeg: Data, token: String) async throws -> String {
        let boundary = "WW-\(UUID().uuidString)"
        var http = URLRequest(url: Self.mediaURL)
        http.httpMethod = "POST"
        http.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        http.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        http.httpBody = Self.multipart(jpeg, boundary: boundary)
        let (data, response) = try await session.data(for: http)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status), let url = Self.imageURL(from: data) else { throw URLError(.badServerResponse) }
        return url
    }

    /// Ein Teil „image“ mit dem JPEG (ohne Dateinamen des Nutzers).
    static func multipart(_ jpeg: Data, boundary: String) -> Data {
        var body = Data()
        body.append(Data("--\(boundary)\r\n".utf8))
        body.append(Data("Content-Disposition: form-data; name=\"image\"; filename=\"foto.jpg\"\r\n".utf8))
        body.append(Data("Content-Type: image/jpeg\r\n\r\n".utf8))
        body.append(jpeg)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))
        return body
    }

    /// Bild-Adresse aus der Antwort (`imageUrl`).
    static func imageURL(from data: Data) -> String? {
        (try? JSONSerialization.jsonObject(with: data) as? [String: Any])?["imageUrl"] as? String
    }
}
