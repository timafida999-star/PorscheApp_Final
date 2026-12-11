import UIKit

final class DetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var recallsStackView: UIStackView!

    // MARK: - Properties

    private var model: CarModel?
    private var year = 2022

    // MARK: - Factory

    static func make(model: CarModel, year: Int) -> DetailViewController? {
        let storyboard = UIStoryboard(name: "Detail", bundle: nil)
        guard let controller = storyboard.instantiateInitialViewController() as? DetailViewController else {
            return nil
        }
        controller.model = model
        controller.year = year
        return controller
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        photoImageView.layer.cornerRadius = 16
        photoImageView.tintColor = .systemGray3
        favoriteButton.layer.cornerRadius = 12
        showModel()
    }

    // MARK: - Content

    private func showModel() {
        guard let model else { return }
        title = model.name
        titleLabel.text = model.displayName
        subtitleLabel.text = "Model year \(year)"
    }

    // MARK: - Actions

    @IBAction private func favoriteButtonTapped(_ sender: UIButton) {
        print("Favorite tapped")
    }
}
