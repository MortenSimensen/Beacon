
import SwiftUI
import SwiftData

struct SheetView: View {
    
    @Query private var allRatings: [Rating]
    @Environment(\.modelContext) private var modelContext
    
    let place: Place
    
    @State private var rotationAngle: Double = 0
    @State private var steamOffset1: CGFloat = 0
    @State private var steamOffset2: CGFloat = 0
    @State private var steamOffset3: CGFloat = 0
    @State private var steamOpacity1: Double = 1.0
    @State private var steamOpacity2: Double = 1.0
    @State private var steamOpacity3: Double = 1.0
    @State private var hotelScale: CGFloat = 0.5
    
    @State private var selectedRating: Int = 0
    
    var averageRating: Double? {
        RatingHelper.averageRating(for: place.id, from: allRatings)
    }
    
    var body: some View {
        VStack {
            
            ZStack {
                if matchesCategory("restaurant") {
                    Text("🍽️")
                        .font(.system(size: 60))
                        .rotationEffect(.degrees(rotationAngle))
                        .onAppear {
                            withAnimation(.easeInOut(duration: 1.0)) {
                                rotationAngle = 360
                            }
                        }
                }
                
                if matchesCategory("cafe") {
                    ZStack {
                        Text("☕")
                            .font(.system(size: 60))
                        Text("💨")
                            .font(.system(size: 20))
                            .opacity(steamOpacity1)
                            .offset(x: -10, y: steamOffset1)
                        Text("💨")
                            .font(.system(size: 20))
                            .opacity(steamOpacity2)
                            .offset(x: 0, y: steamOffset2)
                        Text("💨")
                            .font(.system(size: 20))
                            .opacity(steamOpacity3)
                            .offset(x: 10, y: steamOffset3)
                    }
                    .onAppear {
                        startSteamAnimation()
                    }
                }
                
                if matchesCategory("hotel") || matchesCategory("accommodation") {
                    Text("🏨")
                        .font(.system(size: 60))
                        .scaleEffect(hotelScale)
                        .onAppear {
                            hotelScale = 0.5
                            withAnimation(.spring(duration: 0.6, bounce: 0.5)) {
                                hotelScale = 1.0
                            }
                        }
                }
            }
            .frame(height: 80)
            
            Text(place.name)
                .font(.title2)
                .bold()
            
            if let avgRating = averageRating {
                HStack(spacing: 8) {
                    Text("Gjennomsnittlig vurdering:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    RatingStarView(averageRating: avgRating, size: 24)
                    Text("\(Int(avgRating))/5")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.bottom, 8)
            }
            
            VStack{
                Text("Gi en rating")
                HStack(spacing: 13){
                    ForEach( 1...5, id: \.self ){ star in
                        Button{
                            selectedRating = star
                            saveRating(stars: star)
                        } label: {
                            if selectedRating >= star {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 30))
                            }else{
                                Image(systemName: "star")
                                    .font(.system(size: 30))
                                
                            }
                            
                        }
                    }
                }
            }
            
            if !place.address.isEmpty {
                Label(place.address, systemImage: "map")
            }
            if let phone = place.phone {
                Label(phone, systemImage: "phone")
            }
            if let hours = place.openingHours {
                VStack {
                    Text("Åpningstider:")
                    ForEach(hours, id: \.self) { line in
                        Text(line)
                    }
                }
            }
            if let categories = place.categories {
                VStack {
                    Text("Kategorier:")
                        .font(.headline)
                    Text(categories.joined(separator: ", "))
                        .foregroundStyle(.secondary)
                }
                
            }
            Spacer()
        }
        .padding()
    }
    
    private func saveRating(stars: Int){
        let rating = Rating(placeId: place.id, stars: stars)
        modelContext.insert(rating)
        
        do{
            try modelContext.save()
            print(stars)
        }catch{
            print(error)
        }
    }
    
    private func matchesCategory(_ keyword: String) -> Bool {
        place.categories?.contains(where: { $0.contains(keyword) }) ?? false
    }
    
    private func startSteamAnimation() {
        withAnimation(.easeOut(duration: 2.0).repeatForever(autoreverses: false)) {
            steamOffset1 = -50
            steamOpacity1 = 0.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeOut(duration: 2.0).repeatForever(autoreverses: false)) {
                steamOffset2 = -50
                steamOpacity2 = 0.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation(.easeOut(duration: 2.0).repeatForever(autoreverses: false)) {
                steamOffset3 = -50
                steamOpacity3 = 0.0
            }
        }
    }
}
