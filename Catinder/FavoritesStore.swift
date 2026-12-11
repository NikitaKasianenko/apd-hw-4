import Foundation

@MainActor
final class FavoritesStore {
    private let defaults: UserDefaults
    private let storageKey = "catinder.favorites"
    private(set) var cats: [Cat] = []

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([Cat].self, from: data) {
            cats = saved
        }
    }

    func add(_ cat: Cat) {
        guard !cats.contains(where: { $0.id == cat.id }) else { return }
        save(cats + [cat])
    }

    func remove(id: Cat.ID) {
        save(cats.filter { $0.id != id })
    }

    func reset() {
        defaults.removeObject(forKey: storageKey)
        cats = []
    }

    private func save(_ updated: [Cat]) {
        guard let data = try? JSONEncoder().encode(updated) else { return }
        defaults.set(data, forKey: storageKey)
        cats = updated
    }
}
