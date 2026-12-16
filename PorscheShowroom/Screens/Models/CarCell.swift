import UIKit
import Kingfisher

final class CarCell: UITableViewCell {

    static let reuseIdentifier = "CarCell"

    // MARK: - Outlets

    @IBOutlet private weak var photoImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var favoriteImageView: UIImageView!

    // MARK: - Lifecycle

    override func awakeFromNib() {
        super.awakeFromNib()
        photoImageView.layer.cornerRadius = 8
        photoImageView.tintColor = .systemGray3
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        photoImageView.kf.cancelDownloadTask()
        showPlaceholder()
    }

    // MARK: - Configure

    func configure(with model: CarModel, subtitle: String, isFavorite: Bool, photoURL: URL? = nil) {
        titleLabel.text = model.name
        subtitleLabel.text = subtitle
        favoriteImageView.isHidden = !isFavorite
        guard let photoURL else {
            showPlaceholder()
            return
        }
        photoImageView.contentMode = .scaleAspectFill
        photoImageView.kf.setImage(
            with: photoURL,
            options: [
                .processor(DownsamplingImageProcessor(size: CGSize(width: 264, height: 180))),
                .transition(.fade(0.2))
            ]
        )
    }

    private func showPlaceholder() {
        photoImageView.contentMode = .scaleAspectFit
        photoImageView.image = UIImage(systemName: "car")
    }
}
