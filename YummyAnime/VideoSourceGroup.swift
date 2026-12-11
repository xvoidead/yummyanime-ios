import Foundation

struct VideoSourceGroup: Identifiable {
    let dubbing: String
    let player: String
    let episodes: [AnimeVideo]

    var id: String { "\(dubbing)|\(player)" }
}
