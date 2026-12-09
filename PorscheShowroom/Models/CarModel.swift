import Foundation

struct ModelsResponse: Decodable {
    let count: Int
    let results: [CarModel]

    enum CodingKeys: String, CodingKey {
        case count = "Count"
        case results = "Results"
    }
}

struct CarModel: Decodable, Hashable {
    let id: Int
    let name: String
    let makeName: String

    var displayName: String {
        "Porsche \(name)"
    }

    enum CodingKeys: String, CodingKey {
        case id = "Model_ID"
        case name = "Model_Name"
        case makeName = "Make_Name"
    }
}

extension CarModel {
    static let samples: [CarModel] = [
        CarModel(id: 7832, name: "911", makeName: "PORSCHE"),
        CarModel(id: 8031, name: "Macan", makeName: "PORSCHE"),
        CarModel(id: 28090, name: "Taycan", makeName: "PORSCHE")
    ]
}
