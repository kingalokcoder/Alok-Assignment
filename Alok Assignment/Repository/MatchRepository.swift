import Foundation
import CoreData

protocol MatchRepositoryProtocol {
    func getMatches() async throws -> [UserProfile]
    func updateMatchStatus(for userId: Int, status: MatchStatus) throws
}

final class MatchRepository: MatchRepositoryProtocol {
    private let networkService: NetworkServiceProtocol
    private let persistenceController: PersistenceController
    private let networkMonitor: NetworkMonitor

    init(
        networkService: NetworkServiceProtocol = NetworkService(),
        persistenceController: PersistenceController = .shared,
        networkMonitor: NetworkMonitor = .shared
    ) {
        self.networkService = networkService
        self.persistenceController = persistenceController
        self.networkMonitor = networkMonitor
    }

    // MARK: - Fetch Matches

    func getMatches() async throws -> [UserProfile] {
        let context = persistenceController.container.viewContext

        guard networkMonitor.isConnected else {
            return try loadCachedOrThrow(context: context, fallbackError: .noInternet)
        }

        do {
            let users = try await networkService.fetchUsers()
            let freshProfiles = users.map { $0.toUserProfile() }
            try mergeIntoCache(freshProfiles, context: context)
            return try fetchFromCache(context: context)
        } catch {
            let cached = try? fetchFromCache(context: context)
            if let cached, !cached.isEmpty { return cached }
            throw error
        }
    }

    // MARK: - Update Status

    func updateMatchStatus(for userId: Int, status: MatchStatus) throws {
        let context = persistenceController.container.viewContext
        let request = NSFetchRequest<CDUserProfile>(entityName: "CDUserProfile")
        request.predicate = NSPredicate(format: "id == %d", userId)

        guard let entity = try context.fetch(request).first else { return }
        entity.matchStatusRaw = status.rawValue
        try context.save()
    }

    // MARK: - Private Cache Helpers

    private func loadCachedOrThrow(
        context: NSManagedObjectContext,
        fallbackError: MatchMateError
    ) throws -> [UserProfile] {
        let cached = try fetchFromCache(context: context)
        guard !cached.isEmpty else { throw fallbackError }
        return cached
    }

    /// Batch-fetches existing profiles in a single query, then merges fresh data
    /// while preserving the user's local accept/decline decisions.
    private func mergeIntoCache(
        _ freshProfiles: [UserProfile],
        context: NSManagedObjectContext
    ) throws {
        let ids = freshProfiles.map { Int64($0.id) }
        let request = NSFetchRequest<CDUserProfile>(entityName: "CDUserProfile")
        request.predicate = NSPredicate(format: "id IN %@", ids)
        let existingEntities = try context.fetch(request)
        let existingByID = Dictionary(uniqueKeysWithValues: existingEntities.map { ($0.id, $0) })

        for profile in freshProfiles {
            if let existing = existingByID[Int64(profile.id)] {
                existing.name = profile.name
                existing.email = profile.email
                existing.phone = profile.phone
                existing.city = profile.city
                existing.company = profile.company
                existing.imageURL = profile.imageURL?.absoluteString
            } else {
                let entity = CDUserProfile(context: context)
                entity.update(from: profile)
            }
        }
        try context.save()
    }

    private func fetchFromCache(context: NSManagedObjectContext) throws -> [UserProfile] {
        let request = NSFetchRequest<CDUserProfile>(entityName: "CDUserProfile")
        request.sortDescriptors = [NSSortDescriptor(key: "id", ascending: true)]
        return try context.fetch(request).map { $0.toUserProfile() }
    }
}
