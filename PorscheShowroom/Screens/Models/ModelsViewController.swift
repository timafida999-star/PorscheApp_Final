import UIKit

final class ModelsViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var searchTextField: UITextField!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var stateStackView: UIStackView!
    @IBOutlet private weak var stateImageView: UIImageView!
    @IBOutlet private weak var stateTitleLabel: UILabel!
    @IBOutlet private weak var stateMessageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    // MARK: - Properties

    private let service: CarServicing = CarService()
    private let favoritesStore = FavoritesStore.shared
    private var allModels: [CarModel] = []
    private var models: [CarModel] = []
    private var filters = FilterOptions()
    private var photoURLs: [Int: URL] = [:]
    private var requestedPhotos: Set<Int> = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        retryButton.layer.cornerRadius = 12
        loadModels()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard !allModels.isEmpty else { return }
        applySearch()
    }

    // MARK: - Loading

    private func loadModels() {
        render(.loading)
        service.fetchModels(year: filters.year) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let models):
                    self.allModels = models
                    self.applySearch()
                case .failure(let error):
                    self.render(.error(message: error.localizedDescription))
                }
            }
        }
    }

    // MARK: - Search and Filters

    private func applySearch() {
        let query = searchTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        var result = allModels
        if filters.onlyFavorites {
            result = result.filter { favoritesStore.contains($0) }
        }
        if !query.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(query) }
        }
        models = sorted(result)
        render(models.isEmpty ? .empty(query: query) : .loaded)
    }

    private func sorted(_ models: [CarModel]) -> [CarModel] {
        switch filters.sortOrder {
        case .ascending:
            return models.sorted { $0.name < $1.name }
        case .descending:
            return models.sorted { $0.name > $1.name }
        }
    }

    // MARK: - Photos

    private func loadPhoto(for model: CarModel) {
        guard !requestedPhotos.contains(model.id) else { return }
        requestedPhotos.insert(model.id)
        service.fetchSummary(for: model) { [weak self] result in
            DispatchQueue.main.async {
                guard let self,
                      case .success(let summary) = result,
                      let url = summary.thumbnail?.source ?? summary.imageURL else { return }
                self.photoURLs[model.id] = url
                guard let row = self.models.firstIndex(of: model) else { return }
                self.tableView.reloadRows(at: [IndexPath(row: row, section: 0)], with: .none)
            }
        }
    }

    // MARK: - State

    private func render(_ state: ViewState) {
        activityIndicator.stopAnimating()
        tableView.isHidden = true
        stateStackView.isHidden = true

        switch state {
        case .loading:
            activityIndicator.startAnimating()
        case .loaded:
            tableView.isHidden = false
            tableView.reloadData()
        case .empty(let query):
            let title = query.isEmpty ? "No models found" : "No results for “\(query)”"
            showMessage(symbol: "magnifyingglass", title: title, message: "Try another model name or change the filters.", showsRetry: false)
        case .error(let message):
            showMessage(symbol: "exclamationmark.triangle", title: "Couldn't load models", message: message, showsRetry: true)
        }
    }

    private func showMessage(symbol: String, title: String, message: String, showsRetry: Bool) {
        stateImageView.image = UIImage(systemName: symbol)
        stateTitleLabel.text = title
        stateMessageLabel.text = message
        retryButton.isHidden = !showsRetry
        stateStackView.isHidden = false
    }

    // MARK: - Actions

    @IBAction private func searchTextChanged(_ sender: UITextField) {
        guard !allModels.isEmpty else { return }
        applySearch()
    }

    @IBAction private func retryButtonTapped(_ sender: UIButton) {
        loadModels()
    }

    @IBAction private func filterTapped(_ sender: UIBarButtonItem) {
        guard let filtersScreen = FiltersViewController.make(options: filters, delegate: self) else { return }
        present(filtersScreen, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension ModelsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        models.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CarCell.reuseIdentifier, for: indexPath) as! CarCell
        let model = models[indexPath.row]
        cell.configure(
            with: model,
            subtitle: "Porsche · \(filters.year)",
            isFavorite: favoritesStore.contains(model),
            photoURL: photoURLs[model.id]
        )
        if photoURLs[model.id] == nil {
            loadPhoto(for: model)
        }
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ModelsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let detail = DetailViewController.make(model: models[indexPath.row], year: filters.year) else { return }
        navigationController?.pushViewController(detail, animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension ModelsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - FiltersViewControllerDelegate

extension ModelsViewController: FiltersViewControllerDelegate {
    func filtersViewController(_ controller: FiltersViewController, didApply options: FilterOptions) {
        let yearChanged = options.year != filters.year
        filters = options
        if yearChanged {
            loadModels()
        } else {
            applySearch()
        }
    }
}
