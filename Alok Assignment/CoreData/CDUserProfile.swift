import CoreData

@objc(CDUserProfile)
public class CDUserProfile: NSManagedObject {
    @NSManaged public var id: Int64
    @NSManaged public var name: String?
    @NSManaged public var email: String?
    @NSManaged public var phone: String?
    @NSManaged public var city: String?
    @NSManaged public var company: String?
    @NSManaged public var matchStatusRaw: String?
    @NSManaged public var imageURL: String?
}

extension CDUserProfile {
    var matchStatus: MatchStatus {
        get { MatchStatus(rawValue: matchStatusRaw ?? "pending") ?? .pending }
        set { matchStatusRaw = newValue.rawValue }
    }

    func toUserProfile() -> UserProfile {
        UserProfile(
            id: Int(id),
            name: name ?? "",
            email: email ?? "",
            phone: phone ?? "",
            city: city ?? "",
            company: company ?? "",
            matchStatus: matchStatus,
            imageURL: imageURL.flatMap(URL.init(string:))
        )
    }

    func update(from profile: UserProfile) {
        id = Int64(profile.id)
        name = profile.name
        email = profile.email
        phone = profile.phone
        city = profile.city
        company = profile.company
        matchStatusRaw = profile.matchStatus.rawValue
        imageURL = profile.imageURL?.absoluteString
    }
}
