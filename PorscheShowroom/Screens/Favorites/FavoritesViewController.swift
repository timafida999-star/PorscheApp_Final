import UIKit

final class FavoritesViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyLabel: UILabel!

    // MARK: - Properties

    private let favoritesStore = FavoritesStore.shared
    private var favorites: [CarModel] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadFavorites()
    }

    // MARK: - Content

    private func reloadFavorites() {
        favorites = favoritesStore.all.sorted { $0.name < $1.name }
        emptyLabel.isHidden = !favorites.isEmpty
        tableView.isHidden = favorites.isEmpty
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource

extension FavoritesViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        favorites.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CarCell.reuseIdentifier, for: indexPath) as! CarCell
        cell.configure(with: favorites[indexPath.row], subtitle: "Saved to favorites", isFavorite: true)
        return cell
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        favoritesStore.remove(favorites[indexPath.row])
        reloadFavorites()
    }
}

// MARK: - UITableViewDelegate

extension FavoritesViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let detail = DetailViewController.make(model: favorites[indexPath.row], year: FilterOptions().year) else { return }
        navigationController?.pushViewController(detail, animated: true)
    }
}
