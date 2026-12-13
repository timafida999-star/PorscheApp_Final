import Foundation

struct RecallsResponse: Decodable {
    let count: Int
    let results: [Recall]

    enum CodingKeys: String, CodingKey {
        case count = "Count"
        case results
    }
}

struct Recall: Decodable, Hashable {
    let campaignNumber: String
    let reportDate: String
    let component: String
    let summary: String
    let consequence: String?
    let remedy: String?

    var displayDate: String {
        reportDate.replacingOccurrences(of: "/", with: ".")
    }

    enum CodingKeys: String, CodingKey {
        case campaignNumber = "NHTSACampaignNumber"
        case reportDate = "ReportReceivedDate"
        case component = "Component"
        case summary = "Summary"
        case consequence = "Consequence"
        case remedy = "Remedy"
    }
}

extension Recall {
    static let samples: [Recall] = [
        Recall(
            campaignNumber: "23V347000",
            reportDate: "16/05/2023",
            component: "SERVICE BRAKES, HYDRAULIC",
            summary: "The worn brake pad warning may appear in the wrong color on the instrument cluster.",
            consequence: nil,
            remedy: nil
        )
    ]
}
