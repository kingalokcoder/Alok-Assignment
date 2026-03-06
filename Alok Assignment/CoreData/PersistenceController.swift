import CoreData

final class PersistenceController {
    static let shared = PersistenceController()
    static let preview = PersistenceController(inMemory: true)

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        let model = Self.createModel()
        container = NSPersistentContainer(name: "MatchMate", managedObjectModel: model)

        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    private static func createModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let entity = NSEntityDescription()
        entity.name = "CDUserProfile"
        entity.managedObjectClassName = NSStringFromClass(CDUserProfile.self)

        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .integer64AttributeType
        idAttr.isOptional = false
        idAttr.defaultValue = Int64(0)

        let nameAttr = NSAttributeDescription()
        nameAttr.name = "name"
        nameAttr.attributeType = .stringAttributeType
        nameAttr.isOptional = true

        let emailAttr = NSAttributeDescription()
        emailAttr.name = "email"
        emailAttr.attributeType = .stringAttributeType
        emailAttr.isOptional = true

        let phoneAttr = NSAttributeDescription()
        phoneAttr.name = "phone"
        phoneAttr.attributeType = .stringAttributeType
        phoneAttr.isOptional = true

        let cityAttr = NSAttributeDescription()
        cityAttr.name = "city"
        cityAttr.attributeType = .stringAttributeType
        cityAttr.isOptional = true

        let companyAttr = NSAttributeDescription()
        companyAttr.name = "company"
        companyAttr.attributeType = .stringAttributeType
        companyAttr.isOptional = true

        let matchStatusAttr = NSAttributeDescription()
        matchStatusAttr.name = "matchStatusRaw"
        matchStatusAttr.attributeType = .stringAttributeType
        matchStatusAttr.isOptional = true
        matchStatusAttr.defaultValue = "pending"

        let imageURLAttr = NSAttributeDescription()
        imageURLAttr.name = "imageURL"
        imageURLAttr.attributeType = .stringAttributeType
        imageURLAttr.isOptional = true

        entity.properties = [
            idAttr, nameAttr, emailAttr, phoneAttr,
            cityAttr, companyAttr, matchStatusAttr, imageURLAttr
        ]
        entity.uniquenessConstraints = [[idAttr]]
        model.entities = [entity]

        return model
    }
}
