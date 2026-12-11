import Foundation

enum AnimeAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpStatus(Int, String?)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Не получилось подготовить запрос."
        case .invalidResponse:
            return "Сервис вернул неожиданный ответ."
        case let .httpStatus(code, message):
            if code == 401 || code == 403 { return "Сервис отклонил запрос приложения. Попробуй позже." }
            if code == 429 { return "Слишком много запросов. Подожди немного и попробуй снова." }
            if code == 420 { return "Сервис просит подтвердить запрос. Попробуй позже." }
            return message ?? "Сервис временно недоступен (\(code)). Попробуй ещё раз."
        }
    }
}
