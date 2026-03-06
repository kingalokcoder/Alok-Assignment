import Foundation
import Observation

@Observable
final class MatchListViewModel {

    // MARK: - View State

    enum ViewState: Equatable {
        case loading
        case loaded
        case error(AppError)
    }

    // MARK: - Published State

    private(set) var profiles: [UserProfile] = []
    private(set) var viewState: ViewState = .loading

    // MARK: - Dependencies

    private let repository: MatchRepositoryProtocol

    init(repository: MatchRepositoryProtocol = MatchRepository()) {
        self.repository = repository
    }

    // MARK: - Actions

    func loadMatches() async {
        if profiles.isEmpty {
            viewState = .loading
        }

        do {
            profiles = try await repository.getMatches()
            viewState = .loaded
        } catch {
            if profiles.isEmpty {
                viewState = .error(AppError.from(error))
            }
        }
    }

    func acceptMatch(_ profile: UserProfile) {
        updateStatus(for: profile, to: .accepted)
    }

    func declineMatch(_ profile: UserProfile) {
        updateStatus(for: profile, to: .declined)
    }

    // MARK: - Private

    private func updateStatus(for profile: UserProfile, to status: MatchStatus) {
        do {
            try repository.updateMatchStatus(for: profile.id, status: status)
            if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
                profiles[index].matchStatus = status
            }
        } catch {
            viewState = .error(AppError.from(error))
        }
    }
}
