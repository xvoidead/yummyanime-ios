import Foundation

struct Anime: Decodable, Identifiable, Hashable {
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

struct AnimePoster: Decodable, Hashable { let big: String?; let medium: String? }
struct AnimeRating: Decodable, Hashable { let average: Double? }
struct AnimeGenre: Decodable, Hashable { let title: String? }
struct AnimeType: Decodable, Hashable { let name: String?; let shortname: String? }
struct AnimeStatus: Decodable, Hashable { let title: String?; let alias: String? }
struct AnimeAge: Decodable, Hashable { let value: Int?; let title: String? }

struct AnimeVideo: Decodable, Identifiable {
    let videoID: Int
    let number: FlexibleNumber?
    let index: Int?
    let iframeURL: String?
    let data: VideoData?

    var id: Int { videoID }
    var episodeLabel: String { number?.value ?? index.map(String.init) ?? "?" }
    var dubbing: String { data?.dubbing ?? data?.player ?? "Озвучка" }
    var playerName: String { data?.player ?? "Плеер" }

    enum CodingKeys: String, CodingKey {
        case videoID = "video_id", number, index, iframeURL = "iframe_url", data
    }
}

struct VideoData: Decodable { let player: String?; let dubbing: String? }

struct FlexibleNumber: Decodable {
    let value: String
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let string = try? container.decode(String.self) { value = string }
        else if let int = try? container.decode(Int.self) { value = String(int) }
        else { value = "?" }
    }
}

struct APIEnvelope<Value: Decodable>: Decodable { let response: Value }

enum AnimeAPI {
    static let root = URL(string: "https://api.yani.tv")!

    static func popular() async throws -> [Anime] {
        var components = URLComponents(url: root.appending(path: "/anime"), resolvingAgainstBaseURL: false)!
        components.queryItems = [URLQueryItem(name: "limit", value: "48"), URLQueryItem(name: "sort", value: "views")]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        return try JSONDecoder().decode(APIEnvelope<[Anime]>.self, from: data).response
    }

    static func videos(for animeID: Int) async throws -> [AnimeVideo] {
        let url = root.appending(path: "/anime/\(animeID)/videos")
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(APIEnvelope<[AnimeVideo]>.self, from: data).response
    }
}

@MainActor
final class LibraryStore: ObservableObject {
    @Published private(set) var favorites: Set<Int> = []

    init() {
        favorites = Set(UserDefaults.standard.array(forKey: "mori.favorites") as? [Int] ?? [])
    }

    func contains(_ anime: Anime) -> Bool { favorites.contains(anime.id) }

    func toggle(_ anime: Anime) {
        if favorites.contains(anime.id) { favorites.remove(anime.id) }
        else { favorites.insert(anime.id) }
        UserDefaults.standard.set(Array(favorites), forKey: "mori.favorites")
    }
}
