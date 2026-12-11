import Foundation
import SwiftUI

@MainActor
final class LibraryStore: ObservableObject {
    @Published private(set) var favorites: Set<Int> = []
    @Published private(set) var favoriteAnime: [Anime] = []

    init() {
        favorites = Set(UserDefaults.standard.array(forKey: "mori.favorites") as? [Int] ?? [])
        if let data = UserDefaults.standard.data(forKey: "mori.favoriteAnime"),
           let savedAnime = try? JSONDecoder().decode([Anime].self, from: data) {
            favoriteAnime = savedAnime
            favorites.formUnion(savedAnime.map(\.id))
        }
    }

    func contains(_ anime: Anime) -> Bool { favorites.contains(anime.id) }

    func toggle(_ anime: Anime) {
        if favorites.contains(anime.id) {
            favorites.remove(anime.id)
            favoriteAnime.removeAll { $0.id == anime.id }
        } else {
            favorites.insert(anime.id)
            favoriteAnime.append(anime)
        }
        UserDefaults.standard.set(Array(favorites), forKey: "mori.favorites")
        if let data = try? JSONEncoder().encode(favoriteAnime) {
            UserDefaults.standard.set(data, forKey: "mori.favoriteAnime")
        }
    }
}
