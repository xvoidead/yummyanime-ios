import Foundation

struct Anime: Codable, Identifiable, Hashable {
    let animeID: Int
    let title: String?
    let year: Int?
    let description: String?
    let poster: AnimePoster?
    let rating: AnimeRating?
    let genres: [AnimeGenre]?
    let type: AnimeType?
    let status: AnimeStatus?
    let minAge: AnimeAge?

    var id: Int { animeID }
    var displayTitle: String { title ?? "Без названия" }
    var posterURL: URL? {
        guard let raw = poster?.big ?? poster?.medium else { return nil }
        return URL(string: raw.hasPrefix("//") ? "https:\(raw)" : raw)
    }
    var genreNames: [String] { genres?.compactMap(\.title) ?? [] }
    var ratingValue: Double { rating?.average ?? 0 }
    var ageValue: Int { minAge?.value ?? 99 }

    enum CodingKeys: String, CodingKey {
        case animeID = "anime_id", title, year, description, poster, rating, genres, type
        case status = "anime_status", minAge = "min_age"
    }

    static func == (lhs: Anime, rhs: Anime) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
