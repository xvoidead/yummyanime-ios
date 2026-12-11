import Foundation

struct ScheduledEpisodes: Decodable {
    let aired: Int?
    let nextDate: Int?
    let count: Int?

    enum CodingKeys: String, CodingKey {
        case aired, count, nextDate = "next_date"
    }
}
