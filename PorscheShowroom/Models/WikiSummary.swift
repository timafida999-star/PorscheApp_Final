import Foundation

struct WikiSummary: Decodable {
    let title: String
    let extract: String
    let thumbnail: WikiImage?
    let originalImage: WikiImage?

    var imageURL: URL? {
        originalImage?.source ?? thumbnail?.source
    }

    enum CodingKeys: String, CodingKey {
        case title
        case extract
        case thumbnail
        case originalImage = "originalimage"
    }
}

struct WikiImage: Decodable {
    let source: URL
}

extension WikiSummary {
    static let sample = WikiSummary(
        title: "Porsche Taycan",
        extract: "The Porsche Taycan is a battery electric sports car produced by Porsche.",
        thumbnail: nil,
        originalImage: nil
    )
}

extension CarModel {
    var wikipediaTitle: String {
        "Porsche_" + name.replacingOccurrences(of: " ", with: "_")
    }
}
