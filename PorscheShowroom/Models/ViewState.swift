import Foundation

enum ViewState {
    case loading
    case loaded
    case empty(query: String)
    case error(message: String)
}
