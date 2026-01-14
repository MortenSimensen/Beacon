

import SwiftData
import Foundation



@Model
class Rating {
    var id: UUID
    var placeId: String
    var stars: Int
    
    init(placeId: String, stars: Int) {
        self.id = UUID()
        self.placeId = placeId
        self.stars = stars
        
    }
}
