import Foundation

// MARK: - Match Status

enum MatchStatus: String, Sendable, CaseIterable {
    case pending
    case accepted
    case declined
}

// MARK: - Domain Model

struct UserProfile: Identifiable, Sendable {
    let id: Int
    let name: String
    let email: String
    let phone: String
    let city: String
    let company: String
    var matchStatus: MatchStatus
    let imageURL: URL?
}

// MARK: - Repository Errors

enum MatchMateError: LocalizedError {
    case noData
    case noInternet
    case serverError(statusCode: Int)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .noData:
            return "No profiles available at this time."
        case .noInternet:
            return "No internet connection available."
        case .serverError(let code):
            return "Server returned an error (HTTP \(code))."
        case .decodingFailed:
            return "Failed to process server response."
        }
    }
}

// MARK: - Presentation Error

enum AppError: Equatable {
    case noInternet
    case serverError
    case noData

    var title: String {
        switch self {
        case .noInternet:  return "No Internet Connection"
        case .serverError: return "Something Went Wrong"
        case .noData:      return "No Matches Found"
        }
    }

    var message: String {
        switch self {
        case .noInternet:
            return "Please check your Wi-Fi or mobile data and try again."
        case .serverError:
            return "We couldn't reach our servers right now. Please try again in a moment."
        case .noData:
            return "We couldn't find any matches at the moment. Pull down to refresh."
        }
    }

    var systemImage: String {
        switch self {
        case .noInternet:  return "wifi.slash"
        case .serverError: return "exclamationmark.icloud.fill"
        case .noData:      return "heart.slash"
        }
    }

    static func from(_ error: Error) -> AppError {
        if let matchError = error as? MatchMateError {
            switch matchError {
            case .noData:                return .noData
            case .noInternet:            return .noInternet
            case .serverError, .decodingFailed: return .serverError
            }
        }
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                return .noInternet
            case .timedOut:
                return .serverError
            default:
                return .serverError
            }
        }
        return .serverError
    }
}
