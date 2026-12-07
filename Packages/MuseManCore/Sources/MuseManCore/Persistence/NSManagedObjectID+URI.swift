import CoreData

extension NSManagedObjectID {
    var uri: URL {
        uriRepresentation()
    }
}
