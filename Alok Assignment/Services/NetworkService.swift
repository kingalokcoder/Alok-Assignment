import Foundation

protocol NetworkServiceProtocol {
    func fetchUsers() async throws -> [User]
}

final class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    private let baseURL: URL

    init(session: URLSession = .shared, baseURL: URL = URL(string: "https://jsonplaceholder.typicode.com")!) {
        self.session = session
        self.baseURL = baseURL
    }

    func fetchUsers() async throws -> [User] {
        let url = baseURL.appendingPathComponent("users")

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(from: url)
        } catch let urlError as URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                throw MatchMateError.noInternet
            default:
                throw MatchMateError.serverError(statusCode: urlError.code.rawValue)
            }
        } catch {
            throw MatchMateError.serverError(statusCode: -1)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw MatchMateError.serverError(statusCode: -1)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw MatchMateError.serverError(statusCode: httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode([User].self, from: data)
        } catch {
            throw MatchMateError.decodingFailed
        }
    }
}
