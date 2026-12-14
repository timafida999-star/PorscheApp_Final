import UIKit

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

    // MARK: - Configure

    func configure(with model: CarModel, subtitle: String, isFavorite: Bool) {
        titleLabel.text = model.name
        subtitleLabel.text = subtitle
        photoImageView.image = UIImage(systemName: "car")
        favoriteImageView.isHidden = !isFavorite
    }
}
