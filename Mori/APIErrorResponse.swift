import Foundation

struct APIErrorResponse: Decodable {
    let errorTitle: String?

    enum CodingKeys: String, CodingKey {
        case errorTitle = "error_title"
    }
}
