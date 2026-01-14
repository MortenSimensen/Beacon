
import SwiftUI

struct RatingStarView: View {
    let averageRating: Double
    let size: CGFloat
    
    // Convert rating (1-5) to fill percentage (0.0-1.0)
    private var fillPercentage: Double {
        return averageRating / 5.0
    }
    
    var body: some View {
        ZStack {
            // Background star (empty)
            Image(systemName: "star.fill")
                .font(.system(size: size))
                .foregroundColor(.beaconDark)
            
            // Filled star (clipped to show percentage from bottom)
            Image(systemName: "star.fill")
                .font(.system(size: size))
                .foregroundColor(.highlightOrange)
                .clipShape(
                    Rectangle()
                        .offset(y: size * (1 - CGFloat(fillPercentage)))
                )
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        HStack {
            Text("1 star (20%):")
            RatingStarView(averageRating: 1.0, size: 30)
        }
        HStack {
            Text("2 stars (40%):")
            RatingStarView(averageRating: 2.0, size: 30)
        }
        HStack {
            Text("3 stars (60%):")
            RatingStarView(averageRating: 3.0, size: 30)
        }
        HStack {
            Text("4 stars (80%):")
            RatingStarView(averageRating: 4.0, size: 30)
        }
        HStack {
            Text("5 stars (100%):")
            RatingStarView(averageRating: 5.0, size: 30)
        }
      
    }
    .padding()
}
