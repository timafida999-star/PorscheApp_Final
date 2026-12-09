import UIKit

final class ModelsViewController: UIViewController {

    // MARK: - Properties

    private let service: CarServicing = CarService()
    private var models: [CarModel] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        loadModels()
    }

    // MARK: - Loading

    private func loadModels() {
        service.fetchModels(year: 2022) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let models):
                    self.models = models
                    print(models.map { $0.displayName })
                case .failure(let error):
                    print(error)
                }
            }
        }
    }
}
