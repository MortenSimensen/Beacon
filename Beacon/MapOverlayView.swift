import SwiftUI
import MapKit
import CoreLocationUI

struct MapOverlayView: View {
    @State private var locationManager = CLLocationManager()
    @State private var showAdvancedControls = false
    
    @Binding var searchText: String
    @Binding var region: MKCoordinateRegion
    @Binding var selectedCategory: String
    @Binding var radius: Double
    @Binding var isLoading: Bool
    @Binding var sortOption: SortOption
    @Binding var showFavoritesOnly: Bool
    
    var places: [Place]
    
    var onFetchPlaces: () -> Void
    var onToggleList: () -> Void
    var onClearSearch: () -> Void
    var onClearAll: () -> Void
    
    
    var body: some View {
        ZStack {
            VStack {
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Picker("Kategori", selection: $selectedCategory) {
                            Text("Rest.").tag("catering.restaurant")
                            Text("Kafe").tag("catering.cafe")
                            Text("Hotell").tag("accommodation.hotel")
                        }
                        .pickerStyle(.segmented)
                        
                        
                        Button(action: onFetchPlaces) {
                            if isLoading {
                                ProgressView()
                            } else {
                                Image(systemName: "arrow.down.circle.fill")
                            }
                        }
                        .foregroundColor(.white)
                        .frame(width: 44, height: 36)
                        .background(Color(.beaconOrange))
                        .cornerRadius(8)
                        
                        Button(action: onToggleList) {
                            Image(systemName: "list.bullet")
                                .font(.title3)
                        }
                        .foregroundColor(.white)
                        .frame(width: 44, height: 36)
                        .background(Color(.beaconOrange))
                        .cornerRadius(8)
                    }
                    .padding(.horizontal)

                    
                    Button(action: {
                        withAnimation {
                            showAdvancedControls.toggle()
                        }
                        
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: showAdvancedControls ? "chevron.up" : "chevron.down")
                            Text(showAdvancedControls ? "Skjul filtre" : "Vis filtre")
                        }
                        .foregroundStyle(Color(.white))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.beaconOrange)
                        .cornerRadius(8)
                    }
                    .padding(.horizontal)

                    
                    if showAdvancedControls {
                        VStack(spacing: 12) {
                            Divider()
                            
                            // Search bar
                            HStack(spacing: 8) {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.gray)
                                
                                TextField("Søk etter steder...", text: $searchText)
                                
                                if !searchText.isEmpty {
                                    Button(action: onClearSearch) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(Color.beaconOrange)
                                    }
                                }
                            }
                            .padding(10)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("Søkeradius:")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(String(format: "%.1f", radius)) km")
                                        .foregroundColor(Color.beaconOrange)
                                }
                                
                                Slider(value: $radius, in: 1...10, step: 0.5)
                                    .tint(Color.beaconOrange)
                            }
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Sorter etter:")
                                Picker("Sortering", selection: $sortOption) {
                                    Text("Avstand").tag(SortOption.distance)
                                    Text("Rating").tag(SortOption.rating)
                                    Text("Alfabetisk").tag(SortOption.alphabetical)
                                }
                                .pickerStyle(.segmented)
                                
                            }
                            
                            Toggle("Kun favoritter", isOn: $showFavoritesOnly)
                                .tint(Color("HighlightOrange"))
                            
                            if places.isEmpty && !isLoading {
                                VStack(spacing: 8) {
                                    Image(systemName: showFavoritesOnly ? "heart.slash" : "magnifyingglass")
                                        .font(.largeTitle)
                                        .foregroundColor(.gray)
                                    
                                    Text(showFavoritesOnly ? "Ingen favoritter" : "Ingen treff")
                                        .font(.headline)
                                    
                                    Text(showFavoritesOnly ?
                                        "Legg til favoritter ved å trykke på hjertet" :
                                        "Prøv å endre søkeord eller radius")
                                        .font(.caption)
                                        .multilineTextAlignment(.center)
                                }
                                .padding()
                                .cornerRadius(8)
                            }
                            
                            HStack(spacing: 10) {
                                Button(action: onFetchPlaces) {
                                    Label("Oppdater", systemImage: "arrow.clockwise")
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.beaconOrange)
                                        .cornerRadius(8)
                                }
                                
                                Button(action: onClearAll) {
                                    Label("Nullstill", systemImage: "xmark.circle.fill")
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.red)
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .padding(.top, 8)
                .background(.ultraThinMaterial)
                
                
                Spacer()
            }
            
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    LocationButton(.currentLocation) {
                        if let coordinate = locationManager.location?.coordinate {
                            withAnimation {
                                region.center = coordinate
                            }
                            onFetchPlaces()
                        }
                    }
                    .labelStyle(.iconOnly)
                    .symbolVariant(.fill)
                    .tint(Color.beaconOrange)
                    .cornerRadius(10)
                    .shadow(radius: 4)
                    .padding(20)
                    
                }
            }
        }
    }
}

#Preview {
    MapOverlayView(
        searchText: .constant(""),
        region: .constant(
            MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 59.9111, longitude: 10.7503),
                span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
            )
        ),
        selectedCategory: .constant("catering.restaurant"),
        radius: .constant(5.0),
        isLoading: .constant(false),
        sortOption: .constant(.distance),
        showFavoritesOnly: .constant(false),
        places: [],
        onFetchPlaces: { print("fetch") },
        onToggleList: { print("toggle") },
        onClearSearch: { print("clear") },
        onClearAll: { print("clear all") }
    )
}
