import Foundation

final class FavoritesStore {
    static let shared = FavoritesStore()

    private let defaults: UserDefaults
    private let key = "favoriteModels"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Reading

    var all: [CarModel] {
        guard let data = defaults.data(forKey: key),
              let models = try? JSONDecoder().decode([CarModel].self, from: data) else {
            return []
        }
        return models
    }

    func contains(_ model: CarModel) -> Bool {
        all.contains { $0.id == model.id }
    }

    // MARK: - Writing

    func toggle(_ model: CarModel) {
        if contains(model) {
            remove(model)
        } else {
            add(model)
        }
    }

    func add(_ model: CarModel) {
        guard !contains(model) else { return }
        save(all + [model])
    }

    func remove(_ model: CarModel) {
        save(all.filter { $0.id != model.id })
    }

    private func save(_ models: [CarModel]) {
        guard let data = try? JSONEncoder().encode(models) else { return }
        defaults.set(data, forKey: key)
    }
}
