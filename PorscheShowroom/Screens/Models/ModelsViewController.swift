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
    private var allModels: [CarModel] = []
    private var models: [CarModel] = []
    private let year = 2022

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        retryButton.layer.cornerRadius = 12
        loadModels()
    }

    // MARK: - Loading

    private func loadModels() {
        render(.loading)
        service.fetchModels(year: year) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let models):
                    self.allModels = models.sorted { $0.name < $1.name }
                    self.applySearch()
                case .failure(let error):
                    self.render(.error(message: error.localizedDescription))
                }
            }
        }
    }

    // MARK: - Search

    private func applySearch() {
        let query = searchTextField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        models = query.isEmpty ? allModels : allModels.filter { $0.name.localizedCaseInsensitiveContains(query) }
        render(models.isEmpty ? .empty(query: query) : .loaded)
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
            showMessage(symbol: "magnifyingglass", title: title, message: "Try another model name.", showsRetry: false)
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

// MARK: - UITextFieldDelegate

extension ModelsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
