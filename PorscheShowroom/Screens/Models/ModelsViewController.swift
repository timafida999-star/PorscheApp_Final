import UIKit

final class ModelsViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var tableView: UITableView!

    // MARK: - Properties

    private let service: CarServicing = CarService()
    private var models: [CarModel] = []
    private let year = 2022

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        loadModels()
    }

    // MARK: - Loading

    private func loadModels() {
        service.fetchModels(year: year) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let models):
                    self.models = models.sorted { $0.name < $1.name }
                    self.tableView.reloadData()
                case .failure(let error):
                    print(error)
                }
            }
        }
    }
}

// MARK: - UITableViewDataSource

extension ModelsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        models.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CarCell.reuseIdentifier, for: indexPath) as! CarCell
        cell.configure(with: models[indexPath.row], year: year)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ModelsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let detail = DetailViewController.make(model: models[indexPath.row], year: year) else { return }
        navigationController?.pushViewController(detail, animated: true)
    }
}
