

import SwiftUI
import MapKit
import SwiftData

struct MapView: View {
    
    @Environment(\.modelContext) private var modelContext
    
    @Query private var allRatings: [Rating]
    @Query private var allFavorites: [Favorite]
    
    @State private var selectedPlace: Place?
    @State private var placeDetails: Place?
    @State private var isShowingSheet = false
    
    @State private var searchText = ""
    @State private var searchTask: Task<Void, Never>?
    
    @State private var places: [Place] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var selectedLatitude = 59.9111
    @State private var selectedLongitude = 10.7503
    @State private var showList = false
    
    @State private var sortOption: SortOption = .distance
    @State private var showFavoritesOnly = false
    
    @AppStorage("selectedCategory") private var selectedCategory: String = "catering.restaurant"
    @AppStorage("savedLatitude") private var savedLatitude: Double = 59.9111
    @AppStorage("savedLongitude") private var savedLongitude: Double = 10.7503
    @AppStorage("searchRadius") private var radius: Double = 5.0
    
    
    
    @State private var region: MKCoordinateRegion
    
    init() {
        let lat = UserDefaults.standard.double(forKey: "savedLatitude")
        let lon = UserDefaults.standard.double(forKey: "savedLongitude")
        
        let initialLat = lat == 0 ? 59.9111 : lat
        let initialLon = lon == 0 ? 10.7503 : lon
        
        _region = State(initialValue: MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: initialLat, longitude: initialLon),
            span: MKCoordinateSpan(latitudeDelta: 0.002, longitudeDelta: 0.002)
        ))
    }
    
    var position: MapCameraPosition {
        .region(region)
    }
    
    var filteredAndSortedPlaces: [Place] {
        var result = places
        if !searchText.isEmpty {
            result = result.filter { place in
                 place.name.localizedCaseInsensitiveContains(searchText) ||
                 place.address.localizedCaseInsensitiveContains(searchText)
             }
         }
        if showFavoritesOnly {
                    result = result.filter { place in
                        allFavorites.contains(where: { $0.placeId == place.id })
                    }
                }
        
        switch sortOption {
               case .distance:
                    result.sort { calculateDistance($0) < calculateDistance($1) }
                case .rating:
                    result.sort {
                        let rating1 = RatingHelper.averageRating(for: $0.id, from: allRatings) ?? 0
                        let rating2 = RatingHelper.averageRating(for: $1.id, from: allRatings) ?? 0
                        return rating1 > rating2
                    }
                case .alphabetical:
                    result.sort { $0.name < $1.name }
                }
        
                return result
            }
    func calculateDistance(_ place: Place) -> Double {
              let placeLocation = CLLocation(
                 latitude: place.coordinates.lat,
                 longitude: place.coordinates.lon
             )
             let centerLocation = CLLocation(
                 latitude: region.center.latitude,
                 longitude: region.center.longitude
              )
             return centerLocation.distance(from: placeLocation)
         }
     
         func isFavorite(_ place: Place) -> Bool {
             allFavorites.contains(where: { $0.placeId == place.id })
         }
  
         func toggleFavorite(_ place: Place) {
            if let existing = allFavorites.first(where: { $0.placeId == place.id }) {
                modelContext.delete(existing)
            } else {
                let favorite = Favorite(placeId: place.id, name: place.name, address: place.address)
                modelContext.insert(favorite)
            }
            try? modelContext.save()
       }
    
    var body: some View {
        ZStack{
            
            if showList {
                listView
            } else {
                mapView
            }
        }
        .overlay {
            MapOverlayView(
                searchText: $searchText,
                region: $region,
                selectedCategory: $selectedCategory,
                radius: $radius,
                isLoading: $isLoading,
                sortOption: $sortOption,
                showFavoritesOnly: $showFavoritesOnly,
                places: filteredAndSortedPlaces,
                onFetchPlaces: { Task { await searchPlaces() } },
                onToggleList: { showList.toggle() },
                onClearSearch: clearSearch,
                onClearAll: clearAll
            )
        }
        .onChange(of: searchText){ oldValue, newValue in
            searchTask?.cancel()
            searchTask = Task {
                try? await Task.sleep(for: .milliseconds(300))
                if !Task.isCancelled {
                    print("Searching for: '\(newValue)'")
                    await searchPlaces()
                }
            }
        }
        .onChange(of: radius) { oldValue, newValue in
            Task {
                await searchPlaces()
            }
        }
        .onChange(of: region.center.latitude) { savedLatitude = $0 }
        .onChange(of: region.center.longitude) { savedLongitude = $0 }
        .onChange(of: selectedCategory) { _ in
            Task { await searchPlaces() }
        }
        .sheet(isPresented: $isShowingSheet) {
            if let details = placeDetails {
                SheetView(place: details)
                    .overlay(alignment: .topTrailing) {
                        Button {
                            toggleFavorite(details)
                        } label: {
                            Image(systemName: isFavorite(details) ? "heart.fill" : "heart")
                                .font(.title2)
                                .foregroundColor(isFavorite(details) ? .red : .gray)
                                .padding()
                        }
                    }
            }
        }
        .task {
            await searchPlaces()
        }
        .alert("Feil", isPresented: .constant(errorMessage != nil)) {
            Button("OK") {
                errorMessage = nil
            }
        } message: {
            Text(errorMessage ?? "")
        }
    }
    
    private var listView: some View {
        List(filteredAndSortedPlaces.prefix(10)) { place in
            PlaceListRow(
                place: place,
                averageRating: RatingHelper.averageRating(for: place.id, from: allRatings),
                isFavorite: isFavorite(place),
                onTap: {
                    selectedPlace = place
                    Task {
                        await fetchDetails(for: place)
                        isShowingSheet = true
                    }
                },
                onToggleFavorite: {
                    toggleFavorite(place)
                }
            )
        }
        .refreshable {
            await searchPlaces()
        }
    }
    
    private var mapView: some View {
        Map(coordinateRegion: $region, annotationItems: filteredAndSortedPlaces) { place in
            MapAnnotation(
                coordinate: CLLocationCoordinate2D(
                    latitude: place.coordinates.lat,
                    longitude: place.coordinates.lon
                )
            ) {
                PlaceAnnotationView(
                    place: place,
                    averageRating: RatingHelper.averageRating(for: place.id, from: allRatings),
                    isFavorite: isFavorite(place),
                    onTap: {
                        print("tapped", place.name)
                        print(place.openingHours)
                        selectedPlace = place
                        Task {
                            await fetchDetails(for: place)
                            isShowingSheet = true
                        }
                    }
                )
            }
        }
        .ignoresSafeArea()
    }
    
    func searchPlaces() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let lat = String(position.region?.center.latitude ?? 59.9111)
            let lon = String(position.region?.center.longitude ?? 10.7503)
            let radiusMeters = String(Int(radius * 1000))
            let limit = "50"
            let apiKey = "998acc02f5e44bc5b37f1c375c47696d"
            
            let category = selectedCategory
            var urlString =
            "https://api.geoapify.com/v2/places?categories=\(category)&filter=circle:\(lon),\(lat),\(radiusMeters)&bias=proximity:\(lon),\(lat)&limit=\(limit)&apiKey=\(apiKey)"
            
            if !searchText.isEmpty {
                let safeText = searchText.replacingOccurrences(of: " ", with: "%20")
                urlString += "&text=\(safeText)"
            }
            
            guard let url = URL(string: urlString) else {
                errorMessage = "ikke gyldig URL"
                isLoading = false
                return
            }
            
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(ApiResponse.self, from: data)
            
            places = response.features.map { feature in
                let props = feature.properties
                return Place(
                    id: props.place_id,
                    name: props.name,
                    address: props.formatted,
                    coordinates: Place.Coordinates(lon: props.lon, lat: props.lat)
                )
            }
            print(places.count)
            
        } catch {
            print(error)
        }
        isLoading = false
    }
    
    func clearSearch(){
        searchText = ""
        searchTask?.cancel()
        Task{
            await searchPlaces()
        }
    }
    
    func clearAll() {
        searchText = ""
        radius = 5.0
        selectedCategory = "catering.restaurant"
        sortOption = .distance
        showFavoritesOnly = false
        region.center = CLLocationCoordinate2D(latitude: 59.9111, longitude: 10.7503)
        Task {
            await searchPlaces()
        }
        print("Reset filters")
    }
    
    func fetchDetails(for place: Place) async {
        let apiKey = "998acc02f5e44bc5b37f1c375c47696d"
        let urlString =
        "https://api.geoapify.com/v2/place-details?id=\(place.id)&apiKey=\(apiKey)"
        
        guard let url = URL(string: urlString) else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(PlaceDetailsResponse.self, from: data)
            
            if let props = decoded.features.first?.properties {
                placeDetails = Place(
                    id: place.id,
                    name: place.name,
                    address: place.address,
                    coordinates: place.coordinates,
                    phone: props.contact?.phone,
                    openingHours: props.opening_hours?.weekday_text,
                    categories: props.categories
                )
            }
            
            
        } catch {
            print( error)
        }
    }
}

struct PlaceListRow: View {
    let place: Place
    let averageRating: Double?
    let isFavorite: Bool
    let onTap: () -> Void
    let onToggleFavorite: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(place.name)
                    .font(.headline)
                
                Text(place.address)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                if let avgRating = averageRating {
                    RatingStarView(averageRating: avgRating, size: 20)
                }
            }
            
            Spacer()
            
            Button(action: onToggleFavorite) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .foregroundColor(isFavorite ? .red : .gray)
                    .font(.title3)
            }
            .buttonStyle(.plain)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

struct PlaceAnnotationView: View {
    let place: Place
    let averageRating: Double?
    let isFavorite: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                Image("pin-.")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .shadow(color: .black, radius: 5)
                
                if let avgRating = averageRating {
                    RatingStarView(averageRating: avgRating, size: 20)
                        .offset(y: 30)
                        .shadow(color: .black.opacity(0.3), radius: 2)
                } else {
                    Image(systemName: "star.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.gray)
                        .offset(y: 30)
                }
                
                if isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.red)
                        .offset(y: 10)
                }
            }
            .onTapGesture(perform: onTap)
            
            Text(place.name)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(.ultraThinMaterial)
                .cornerRadius(6)
                .shadow(radius: 2)
                .offset(y: -20)
        }
    }
}

#Preview {
    MapView()
        .modelContainer(for: [Rating.self, Favorite.self])
}
