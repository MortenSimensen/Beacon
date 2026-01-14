

import Foundation
import SwiftData

@Model
class Favorite {
    var id: UUID
    var placeId: String
    var name: String
    var address: String
    var dateAdded: Date
    
    init(placeId: String, name: String, address: String) {
        self.id = UUID()
        self.placeId = placeId
        self.name = name
        self.address = address
        self.dateAdded = Date()
    }
}
