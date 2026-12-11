import Foundation

@MainActor
final class DiscoveryViewModel {
    enum BreedFilter: String, CaseIterable {
        case all
        case tabby
        case siamese

        var breedID: String? { self == .all ? nil : rawValue }
        var title: String { rawValue.capitalized }
    }

    enum State {
        case idle
        case loading
        case loaded(Cat)
        case failed
    }

    private let service: CatService
    private let defaults: UserDefaults
    private let filterKey = "catinder.breedFilter"
    var onStateChange: ((State) -> Void)?
    private(set) var filter: BreedFilter

    private(set) var state: State = .idle {
        didSet { onStateChange?(state) }
    }

    var isLoading: Bool {
        if case .loading = state { return true }
        return false
    }

    init(service: CatService, defaults: UserDefaults = .standard, resetFilter: Bool = false) {
        self.service = service
        self.defaults = defaults
        if resetFilter {
            defaults.removeObject(forKey: filterKey)
        }
        filter = defaults.string(forKey: filterKey).flatMap(BreedFilter.init(rawValue:)) ?? .all
    }

    func selectFilter(_ filter: BreedFilter) {
        guard !isLoading else { return }
        self.filter = filter
        defaults.set(filter.rawValue, forKey: filterKey)
        requestCat()
    }

    func requestCat() {
        guard !isLoading else { return }
        let breedID = filter.breedID
        state = .loading
        Task { [service, weak self] in
            do {
                let cat = try await service.nextCat(breedID: breedID)
                self?.state = .loaded(cat)
            } catch {
                self?.state = .failed
            }
        }
    }
}
