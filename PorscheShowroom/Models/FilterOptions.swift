import Foundation

enum SortOrder: Int {
    case ascending
    case descending
}

struct FilterOptions: Equatable {
    static let availableYears = [2022, 2023, 2024, 2025]

    var year = 2022
    var sortOrder: SortOrder = .ascending
    var onlyFavorites = false
}
