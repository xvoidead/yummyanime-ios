import Foundation

struct AnimeVideo: Decodable, Identifiable {
    let videoID: Int
    let number: FlexibleNumber?
    let index: Int?
    let iframeURL: String?
    let data: VideoData?

    var id: Int { videoID }
    var episodeLabel: String { number?.value ?? index.map(String.init) ?? "?" }
    var episodeSortValue: Double { Double(number?.value ?? "") ?? Double(index ?? 0) }
    var dubbing: String { data?.dubbing ?? data?.player ?? "Озвучка" }
    var playerName: String { data?.player ?? "Плеер" }
    var safePlayerURL: URL? {
        guard let iframeURL, let url = URL(string: iframeURL), url.scheme?.lowercased() == "https" else {
            return nil
        }
        return url
    }

    enum CodingKeys: String, CodingKey {
        case videoID = "video_id", number, index, iframeURL = "iframe_url", data
    }
}
