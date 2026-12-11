import Foundation

enum AnimeAPI {
    static func popular(limit: Int = 48, offset: Int = 0) async throws -> [Anime] {
        try await requestEnvelope(
            path: "/anime",
            query: [
                URLQueryItem(name: "limit", value: String(limit)),
                URLQueryItem(name: "offset", value: String(offset)),
                URLQueryItem(name: "sort", value: "top")
            ]
        )
    }

    static func search(_ query: String) async throws -> [Anime] {
        try await requestEnvelope(path: "/anime", query: [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: "48"),
            URLQueryItem(name: "sort", value: "top")
        ])
    }

    static func anime(id: Int) async throws -> Anime {
        try await requestEnvelope(path: "/anime/\(id)")
    }

    static func videos(for animeID: Int) async throws -> [AnimeVideo] {
        try await requestEnvelope(path: "/anime/\(animeID)/videos")
    }

    static func schedule() async throws -> [ScheduledAnime] {
        try await requestEnvelope(path: "/anime/schedule")
    }

    private static func requestEnvelope<Value: Decodable>(
        path: String,
        query: [URLQueryItem] = []
    ) async throws -> Value {
        let envelope: APIEnvelope<Value> = try await request(path: path, query: query)
        return envelope.response
    }

    private static func request<Value: Decodable>(
        path: String,
        query: [URLQueryItem]
    ) async throws -> Value {
        var components = URLComponents(string: "https://api.yani.tv\(path)")
        components?.queryItems = query.isEmpty ? nil : query
        guard let url = components?.url else { throw AnimeAPIError.invalidURL }

        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        request.setValue("application/json, image/avif, image/webp", forHTTPHeaderField: "Accept")
        request.setValue("ru", forHTTPHeaderField: "Lang")
        if let appToken = Bundle.main.object(forInfoDictionaryKey: "YaniApplicationToken") as? String,
           !appToken.isEmpty {
            request.setValue(appToken, forHTTPHeaderField: "X-Application")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse else { throw AnimeAPIError.invalidResponse }
        guard (200..<300).contains(response.statusCode) else {
            let apiMessage = try? JSONDecoder().decode(APIErrorResponse.self, from: data).errorTitle
            throw AnimeAPIError.httpStatus(response.statusCode, apiMessage)
        }
        return try JSONDecoder().decode(Value.self, from: data)
    }
}
