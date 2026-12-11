import UIKit

final class DiscoveryViewController: UIViewController {
    private let model: DiscoveryViewModel
    private let favorites: FavoritesStore
    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let loadingLabel = UILabel()
    private let errorLabel = UILabel()
    private let nextButton = UIButton(configuration: .filled())
    private let favoriteButton = UIButton(configuration: .bordered())
    private let retryButton = UIButton(configuration: .bordered())
    private let filterLabel = UILabel()
    private var filterButtons: [DiscoveryViewModel.BreedFilter: UIButton] = [:]

    init(model: DiscoveryViewModel, favorites: FavoritesStore) {
        self.model = model
        self.favorites = favorites
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Discovery"
        view.backgroundColor = .systemBackground
        let favoritesItem = UIBarButtonItem(title: "Favorites", style: .plain, target: self, action: #selector(showFavorites))
        favoritesItem.accessibilityIdentifier = "nav.favorites"
        navigationItem.rightBarButtonItem = favoritesItem
        configureContent()

        model.onStateChange = { [weak self] state in
            self?.render(state)
        }
        render(model.state)
        model.requestCat()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        render(model.state)
    }

    @objc private func showFavorites() {
        navigationController?.pushViewController(FavoritesViewController(store: favorites), animated: true)
    }

    private func configureContent() {
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemIndigo
        imageView.isAccessibilityElement = true
        imageView.accessibilityTraits = .image
        imageView.accessibilityIdentifier = "cat.image"

        nameLabel.font = .preferredFont(forTextStyle: .largeTitle)
        nameLabel.accessibilityIdentifier = "cat.name"
        loadingLabel.text = "Loading cat…"
        loadingLabel.accessibilityIdentifier = "cat.loading"
        errorLabel.text = "Couldn’t load a cat."
        errorLabel.accessibilityIdentifier = "cat.error"
        for label in [nameLabel, loadingLabel, errorLabel] {
            label.adjustsFontForContentSizeCategory = true
            label.numberOfLines = 0
            label.textAlignment = .center
        }

        nextButton.configuration?.title = "Next cat"
        nextButton.accessibilityIdentifier = "cat.next"
        retryButton.configuration?.title = "Retry"
        retryButton.accessibilityIdentifier = "cat.retry"
        for button in [nextButton, retryButton] {
            button.addAction(UIAction { [weak self] _ in
                self?.model.requestCat()
            }, for: .touchUpInside)
        }
        favoriteButton.accessibilityIdentifier = "cat.favorite"
        favoriteButton.addAction(UIAction { [weak self] _ in
            guard let self, case .loaded(let cat) = model.state else { return }
            favorites.add(cat)
            render(model.state)
        }, for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            imageView, nameLabel, loadingLabel, errorLabel, nextButton, favoriteButton, retryButton
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        let filters = makeFilterControls()
        view.addSubview(filters)

        let guide = view.safeAreaLayoutGuide
        let imageHeight = imageView.heightAnchor.constraint(equalTo: guide.heightAnchor, multiplier: 0.25)
        imageHeight.priority = .defaultHigh
        let contentCenter = stack.centerYAnchor.constraint(equalTo: guide.centerYAnchor, constant: 24)
        contentCenter.priority = .defaultHigh
        NSLayoutConstraint.activate([
            filters.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),
            filters.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 24),
            filters.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(greaterThanOrEqualTo: filters.bottomAnchor, constant: 16),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: guide.bottomAnchor, constant: -16),
            contentCenter,
            imageHeight
        ])
    }

    private func makeFilterControls() -> UIStackView {
        filterLabel.text = "Breed"
        filterLabel.font = .preferredFont(forTextStyle: .subheadline)
        filterLabel.adjustsFontForContentSizeCategory = true
        filterLabel.accessibilityIdentifier = "breed.selection"

        let buttons = UIStackView()
        buttons.distribution = .fillEqually
        buttons.spacing = 8
        for filter in DiscoveryViewModel.BreedFilter.allCases {
            let button = UIButton(configuration: .bordered())
            button.accessibilityIdentifier = "breed.\(filter.rawValue)"
            button.addAction(UIAction { [weak self] _ in
                self?.model.selectFilter(filter)
            }, for: .touchUpInside)
            buttons.addArrangedSubview(button)
            filterButtons[filter] = button
        }

        let controls = UIStackView(arrangedSubviews: [filterLabel, buttons])
        controls.axis = .vertical
        controls.spacing = 8
        controls.translatesAutoresizingMaskIntoConstraints = false
        return controls
    }

    private func render(_ state: DiscoveryViewModel.State) {
        filterLabel.accessibilityValue = model.filter.rawValue
        for (filter, button) in filterButtons {
            let isSelected = filter == model.filter
            var configuration: UIButton.Configuration = isSelected ? .filled() : .bordered()
            configuration.title = filter.title
            button.configuration = configuration
            button.isSelected = isSelected
            button.isEnabled = !model.isLoading
        }

        imageView.isHidden = true
        nameLabel.isHidden = true
        loadingLabel.isHidden = true
        errorLabel.isHidden = true
        nextButton.isEnabled = false
        nextButton.isHidden = true
        favoriteButton.isEnabled = false
        favoriteButton.isHidden = true
        retryButton.isHidden = true

        switch state {
        case .idle:
            break
        case .loading:
            loadingLabel.isHidden = false
        case .loaded(let cat):
            nameLabel.text = cat.id.capitalized
            nameLabel.accessibilityValue = cat.id
            nameLabel.isHidden = false
            imageView.image = UIImage(systemName: cat.imageName)
            imageView.accessibilityLabel = cat.breedName
            imageView.isHidden = false
            nextButton.isEnabled = true
            nextButton.isHidden = false
            let isSaved = favorites.cats.contains { $0.id == cat.id }
            favoriteButton.configuration?.title = isSaved ? "Saved to favorites" : "Save to favorites"
            favoriteButton.isEnabled = true
            favoriteButton.isHidden = false
        case .failed:
            errorLabel.isHidden = false
            retryButton.isHidden = false
        }
    }
}
