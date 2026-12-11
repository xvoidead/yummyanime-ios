import Foundation

struct ScheduledAnime: Decodable, Identifiable {
    let animeID: Int
    let title: String
    let description: String?
    let poster: AnimePoster?
    let animeURL: String?
    let episodes: ScheduledEpisodes?

    var id: Int { animeID }
    var posterURL: URL? {
        guard let raw = poster?.big ?? poster?.medium else { return nil }
        return URL(string: raw.hasPrefix("//") ? "https:\(raw)" : raw)
    }
    var nextDate: Date? {
        guard let timestamp = episodes?.nextDate, timestamp > 0 else { return nil }
        return Date(timeIntervalSince1970: TimeInterval(timestamp))
    }

    enum CodingKeys: String, CodingKey {
        case animeID = "anime_id", title, description, poster, animeURL = "anime_url", episodes
    }
}
