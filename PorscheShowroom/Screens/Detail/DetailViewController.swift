import UIKit
import Kingfisher
import QuickLook
import ARKit

final class DetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var favoriteButton: UIButton!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var recallsStackView: UIStackView!
    @IBOutlet private weak var arButton: UIButton!

    // MARK: - Properties

    private let service: CarServicing = CarService()
    private let favoritesStore = FavoritesStore.shared
    private var model: CarModel?
    private var year = 2022
    private var arDataSource: ARPreviewDataSource?

    private var arModelURL: URL? {
        guard let model else { return nil }
        return Bundle.main.url(forResource: model.name, withExtension: "usdz")
    }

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
        arButton.layer.cornerRadius = 12
        arButton.isHidden = arModelURL == nil || !ARWorldTrackingConfiguration.isSupported
        showModel()
        updateFavoriteButton()
        loadSummary()
        loadRecalls()
    }

    // MARK: - Content

    private func showModel() {
        guard let model else { return }
        title = model.name
        titleLabel.text = model.displayName
        subtitleLabel.text = "Model year \(year)"
    }

    // MARK: - Favorites

    private func updateFavoriteButton() {
        guard let model else { return }
        let isFavorite = favoritesStore.contains(model)
        favoriteButton.setTitle(isFavorite ? "In Favorites" : "Add to Favorites", for: .normal)
        favoriteButton.backgroundColor = isFavorite ? .tertiarySystemFill : UIColor(named: "AccentColor")
        favoriteButton.setTitleColor(isFavorite ? .label : .systemBackground, for: .normal)
    }

    // MARK: - Wikipedia

    private func loadSummary() {
        guard let model else { return }
        descriptionLabel.text = "Loading description…"
        service.fetchSummary(for: model) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let summary):
                    self.showSummary(summary)
                case .failure:
                    self.descriptionLabel.text = "No description available for this model."
                }
            }
        }
    }

    private func showSummary(_ summary: WikiSummary) {
        descriptionLabel.text = summary.extract
        guard let url = summary.imageURL else { return }
        photoImageView.contentMode = .scaleAspectFill
        photoImageView.kf.indicatorType = .activity
        photoImageView.kf.setImage(
            with: url,
            options: [.processor(DownsamplingImageProcessor(size: CGSize(width: 800, height: 450)))]
        )
    }

    // MARK: - Recalls

    private func loadRecalls() {
        guard let model else { return }
        showRecallsMessage("Loading recalls…")
        service.fetchRecalls(model: model.name, year: year) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let recalls):
                    self.showRecalls(recalls)
                case .failure:
                    self.showRecallsMessage("Couldn't load recalls. Check your connection and open the model again.")
                }
            }
        }
    }

    private func showRecalls(_ recalls: [Recall]) {
        guard !recalls.isEmpty else {
            showRecallsMessage("No recalls found for this model year.")
            return
        }
        clearRecalls()
        recalls.forEach { recallsStackView.addArrangedSubview(makeRecallView(for: $0)) }
    }

    private func showRecallsMessage(_ text: String) {
        clearRecalls()
        recallsStackView.addArrangedSubview(makeLabel(text, style: .subheadline, color: .secondaryLabel))
    }

    private func clearRecalls() {
        recallsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
    }

    // MARK: - Views

    private func makeRecallView(for recall: Recall) -> UIView {
        let card = UIStackView(arrangedSubviews: [
            makeLabel(recall.component, style: .caption1, color: .tintColor),
            makeLabel(recall.summary, style: .subheadline, color: .label),
            makeLabel("\(recall.displayDate) · Campaign \(recall.campaignNumber)", style: .caption1, color: .secondaryLabel)
        ])
        card.axis = .vertical
        card.spacing = 6
        card.isLayoutMarginsRelativeArrangement = true
        card.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 12, leading: 14, bottom: 12, trailing: 14)
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 12
        return card
    }

    private func makeLabel(_ text: String, style: UIFont.TextStyle, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: style)
        label.textColor = color
        label.numberOfLines = 0
        label.adjustsFontForContentSizeCategory = true
        return label
    }

    // MARK: - Actions

    @IBAction private func arButtonTapped(_ sender: UIButton) {
        guard let url = arModelURL else { return }
        let dataSource = ARPreviewDataSource(url: url)
        arDataSource = dataSource
        let preview = QLPreviewController()
        preview.dataSource = dataSource
        present(preview, animated: true)
    }

    @IBAction private func favoriteButtonTapped(_ sender: UIButton) {
        guard let model else { return }
        favoritesStore.toggle(model)
        updateFavoriteButton()
    }
}
