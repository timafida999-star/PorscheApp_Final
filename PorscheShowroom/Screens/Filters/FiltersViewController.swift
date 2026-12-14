import UIKit

protocol FiltersViewControllerDelegate: AnyObject {
    func filtersViewController(_ controller: FiltersViewController, didApply options: FilterOptions)
}

final class FiltersViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var yearSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var sortSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var favoritesSwitch: UISwitch!

    // MARK: - Properties

    weak var delegate: FiltersViewControllerDelegate?
    private var options = FilterOptions()

    // MARK: - Factory

    static func make(options: FilterOptions, delegate: FiltersViewControllerDelegate) -> UINavigationController? {
        let storyboard = UIStoryboard(name: "Filters", bundle: nil)
        guard let navigation = storyboard.instantiateInitialViewController() as? UINavigationController,
              let controller = navigation.topViewController as? FiltersViewController else {
            return nil
        }
        controller.options = options
        controller.delegate = delegate
        return navigation
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        showOptions()
    }

    // MARK: - Content

    private func showOptions() {
        yearSegmentedControl.selectedSegmentIndex = FilterOptions.availableYears.firstIndex(of: options.year) ?? 0
        sortSegmentedControl.selectedSegmentIndex = options.sortOrder.rawValue
        favoritesSwitch.isOn = options.onlyFavorites
    }

    private func readOptions() {
        let yearIndex = yearSegmentedControl.selectedSegmentIndex
        if FilterOptions.availableYears.indices.contains(yearIndex) {
            options.year = FilterOptions.availableYears[yearIndex]
        }
        options.sortOrder = SortOrder(rawValue: sortSegmentedControl.selectedSegmentIndex) ?? .ascending
        options.onlyFavorites = favoritesSwitch.isOn
    }

    // MARK: - Actions

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func applyTapped(_ sender: UIBarButtonItem) {
        readOptions()
        delegate?.filtersViewController(self, didApply: options)
        dismiss(animated: true)
    }

    @IBAction private func resetTapped(_ sender: UIButton) {
        options = FilterOptions()
        showOptions()
    }
}
