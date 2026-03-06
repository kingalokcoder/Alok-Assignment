import Foundation

struct User: Codable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let address: Address
    let phone: String
    let website: String
    let company: Company
}

extension User {
    struct Address: Codable, Sendable {
        let street: String
        let suite: String
        let city: String
        let zipcode: String
        let geo: Geo

        struct Geo: Codable, Sendable {
            let lat: String
            let lng: String
        }
    }

    struct Company: Codable, Sendable {
        let name: String
        let catchPhrase: String
        let bs: String
    }
}

extension User {
    func toUserProfile() -> UserProfile {
        let gender = id % 2 == 0 ? "women" : "men"
        let portraitID = (id * 7 + 3) % 80
        let imageURL = URL(string: "https://randomuser.me/api/portraits/\(gender)/\(portraitID).jpg")

        return UserProfile(
            id: id,
            name: name,
            email: email,
            phone: phone,
            city: address.city,
            company: company.name,
            matchStatus: .pending,
            imageURL: imageURL
        )
    }
}
