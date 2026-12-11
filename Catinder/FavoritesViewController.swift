import UIKit

final class FavoritesViewController: UIViewController {
    private let store: FavoritesStore
    private let list = UIStackView()

    init(store: FavoritesStore) {
        self.store = store
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Favorites"
        view.backgroundColor = .systemBackground

        let discoveryItem = UIBarButtonItem(title: "Discovery", style: .plain, target: self, action: #selector(showDiscovery))
        discoveryItem.accessibilityIdentifier = "nav.discovery"
        navigationItem.leftBarButtonItem = discoveryItem

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        list.axis = .vertical
        list.spacing = 16
        list.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(list)

        let guide = view.safeAreaLayoutGuide
        let content = scrollView.contentLayoutGuide
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: guide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            list.topAnchor.constraint(equalTo: content.topAnchor, constant: 24),
            list.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -24),
            list.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 24),
            list.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -24),
            list.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48)
        ])

        render()
    }

    @objc private func showDiscovery() {
        navigationController?.popViewController(animated: true)
    }

    private func render() {
        for row in list.arrangedSubviews {
            row.removeFromSuperview()
        }

        if store.cats.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = "No favorites yet."
            emptyLabel.font = .preferredFont(forTextStyle: .body)
            emptyLabel.adjustsFontForContentSizeCategory = true
            emptyLabel.numberOfLines = 0
            emptyLabel.textAlignment = .center
            emptyLabel.accessibilityIdentifier = "favorites.empty"
            list.addArrangedSubview(emptyLabel)
            return
        }

        for cat in store.cats {
            list.addArrangedSubview(makeRow(for: cat))
        }
    }

    private func makeRow(for cat: Cat) -> UIView {
        let image = UIImageView(image: UIImage(systemName: cat.imageName))
        image.contentMode = .scaleAspectFit
        image.tintColor = .systemIndigo
        image.isAccessibilityElement = false
        NSLayoutConstraint.activate([
            image.widthAnchor.constraint(equalToConstant: 32),
            image.heightAnchor.constraint(equalToConstant: 32)
        ])

        let name = UILabel()
        name.text = cat.id.capitalized
        name.font = .preferredFont(forTextStyle: .headline)
        name.adjustsFontForContentSizeCategory = true
        name.numberOfLines = 0
        name.accessibilityIdentifier = "favorite.\(cat.id)"
        name.accessibilityValue = cat.id

        let remove = UIButton(configuration: .bordered())
        remove.configuration?.title = "Remove"
        remove.accessibilityLabel = "Remove \(cat.id.capitalized)"
        remove.accessibilityIdentifier = "favorite.remove.\(cat.id)"
        remove.setContentHuggingPriority(.required, for: .horizontal)
        remove.setContentCompressionResistancePriority(.required, for: .horizontal)
        remove.addAction(UIAction { [weak self] _ in
            self?.store.remove(id: cat.id)
            self?.render()
        }, for: .touchUpInside)

        let row = UIStackView(arrangedSubviews: [image, name, remove])
        row.alignment = .center
        row.spacing = 12
        return row
    }
}
