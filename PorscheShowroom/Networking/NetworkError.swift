import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case badStatus(Int)
    case noData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request address is invalid."
        case .invalidResponse:
            return "The server sent an unexpected response."
        case .badStatus(let code):
            return "The server returned an error (\(code))."
        case .noData:
            return "The server sent no data."
        }
    }
}
