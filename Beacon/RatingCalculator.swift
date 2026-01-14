
import Foundation

struct RatingHelper {
    
    static func averageRating(for placeId: String, from allRatings: [Rating]) -> Double? {
        var placeRatings: [Rating] = []
        
        for rating in allRatings {
            if rating.placeId == placeId {
                placeRatings.append(rating)
            }
        }
        if placeRatings.isEmpty {
            return nil
        }
        var sum = 0
        for rating in placeRatings {
            sum = sum + rating.stars
        }
        let average = Double(sum) / Double(placeRatings.count)
        let rounded = round(average)
        
        return rounded
    }
}
