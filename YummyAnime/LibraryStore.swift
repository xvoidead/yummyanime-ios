import Foundation
import SwiftUI

@MainActor
final class LibraryStore: ObservableObject {
    @Published private(set) var favorites: Set<Int> = []
    @Published private(set) var favoriteAnime: [Anime] = []

    init() {
        let defaults = UserDefaults.standard
        let savedIDs = defaults.array(forKey: "yummyanime.favorites") as? [Int]
            ?? defaults.array(forKey: "mori.favorites") as? [Int]
            ?? []
        favorites = Set(savedIDs)
        let savedData = defaults.data(forKey: "yummyanime.favoriteAnime")
            ?? defaults.data(forKey: "mori.favoriteAnime")
        if let data = savedData,
           let savedAnime = try? JSONDecoder().decode([Anime].self, from: data) {
            favoriteAnime = savedAnime
            favorites.formUnion(savedAnime.map(\.id))
        }
        defaults.set(Array(favorites), forKey: "yummyanime.favorites")
        if let data = try? JSONEncoder().encode(favoriteAnime) {
            defaults.set(data, forKey: "yummyanime.favoriteAnime")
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
        UserDefaults.standard.set(Array(favorites), forKey: "yummyanime.favorites")
        if let data = try? JSONEncoder().encode(favoriteAnime) {
            UserDefaults.standard.set(data, forKey: "yummyanime.favoriteAnime")
        }
    }
}
